# Standing permission tiers for human IAM users — admins, powerusers, readonly — plus any
# custom groups, each optional. Users join them through the aws/iam-users module.
#
# MFA is enforced by default: every group gets a policy that denies everything except
# self-service MFA enrolment until the session carries MFA, so a new user's first sign-in
# can do exactly one thing — add a device. Two details matter:
#
#   * The deny uses BoolIfExists, not Bool. Requests signed with long-lived access keys
#     carry no aws:MultiFactorAuthPresent key at all; a plain Bool would not match them,
#     and the deny would silently skip exactly the credential type most likely to leak.
#   * Deactivating or deleting an MFA device is NOT exempt: stolen access keys must not be
#     enough to remove the second factor. A user who loses a device needs an admin.
#
# For several accounts and more than a handful of people, IAM Identity Center is the
# better tool; IAM groups and users are the right size for one or two accounts.

locals {
  builtin = {
    admins     = { enabled = var.create_admin_group, policy_arns = ["arn:${data.aws_partition.current.partition}:iam::aws:policy/AdministratorAccess"] }
    powerusers = { enabled = var.create_poweruser_group, policy_arns = ["arn:${data.aws_partition.current.partition}:iam::aws:policy/PowerUserAccess"] }
    readonly   = { enabled = var.create_readonly_group, policy_arns = ["arn:${data.aws_partition.current.partition}:iam::aws:policy/ReadOnlyAccess"] }
  }
  groups = merge(
    { for k, g in local.builtin : k => g.policy_arns if g.enabled },
    var.custom_groups,
  )
  attachments = merge([
    for group, arns in local.groups : { for arn in arns : "${group}|${arn}" => { group = group, arn = arn } }
  ]...)
}

data "aws_partition" "current" {}

resource "aws_iam_group" "this" {
  for_each = local.groups
  name     = "${var.name_prefix}-${each.key}"
  path     = var.path
}

resource "aws_iam_group_policy_attachment" "this" {
  for_each   = local.attachments
  group      = aws_iam_group.this[each.value.group].name
  policy_arn = each.value.arn
}

data "aws_iam_policy_document" "mfa" {
  # What a signed-in user may do before MFA: see and manage their own password and MFA device.
  statement {
    sid = "AllowSelfServiceBeforeMfa"
    actions = [
      "iam:GetUser",
      "iam:ChangePassword",
      "iam:GetAccountPasswordPolicy",
      "iam:ListMFADevices",
      "iam:ListVirtualMFADevices",
      "iam:CreateVirtualMFADevice",
      "iam:EnableMFADevice",
      "iam:ResyncMFADevice",
    ]
    resources = [
      "arn:${data.aws_partition.current.partition}:iam::*:user/$${aws:username}",
      "arn:${data.aws_partition.current.partition}:iam::*:mfa/*",
    ]
  }
  statement {
    sid    = "DenyEverythingElseWithoutMfa"
    effect = "Deny"
    not_actions = [
      "iam:GetUser",
      "iam:ChangePassword",
      "iam:GetAccountPasswordPolicy",
      "iam:ListMFADevices",
      "iam:ListVirtualMFADevices",
      "iam:CreateVirtualMFADevice",
      "iam:EnableMFADevice",
      "iam:ResyncMFADevice",
      "sts:GetSessionToken",
    ]
    resources = ["*"]
    condition {
      test     = "BoolIfExists"
      variable = "aws:MultiFactorAuthPresent"
      values   = ["false"]
    }
  }
}

resource "aws_iam_policy" "mfa" {
  count       = var.enforce_mfa ? 1 : 0
  name        = "${var.name_prefix}-enforce-mfa"
  path        = var.path
  description = "Denies everything except MFA self-enrolment until the session has MFA."
  policy      = data.aws_iam_policy_document.mfa.json
  tags        = var.tags
}

resource "aws_iam_group_policy_attachment" "mfa" {
  for_each   = var.enforce_mfa ? local.groups : {}
  group      = aws_iam_group.this[each.key].name
  policy_arn = aws_iam_policy.mfa[0].arn
}

resource "aws_iam_account_password_policy" "this" {
  count                          = var.manage_password_policy ? 1 : 0
  minimum_password_length        = 16
  require_lowercase_characters   = true
  require_uppercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  allow_users_to_change_password = true
  password_reuse_prevention      = 12
}
