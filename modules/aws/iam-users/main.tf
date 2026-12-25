# Human IAM users as data: one map entry per person, permissions only through group
# membership (see aws/iam-groups). Onboarding is adding an entry; offboarding is removing it.
#
# Console access gets a generated first password with password_reset_required, so the copy
# Terraform knows stops working the moment the person signs in. It lives in state (or, with
# pgp_key, only as ciphertext), which is why the state bucket must be private and encrypted.
#
# Access keys are deliberately not offered. Humans use the console and `aws login` / SSO,
# which give short-lived credentials; a long-lived key for a person is the credential most
# often leaked. Machines get roles (aws/iam-role).

locals {
  users = { for name, u in var.users : name => merge(u, { name = "${var.name_prefix}${name}" }) }
}

resource "aws_iam_user" "this" {
  for_each = local.users
  name     = each.value.name
  path     = var.path
  # Offboarding must work even when the person enrolled MFA devices or a console password:
  # removing the map entry removes the user and every credential attached to it.
  force_destroy = true
  tags          = merge(var.tags, each.value.tags)
}

resource "aws_iam_user_group_membership" "this" {
  for_each = { for k, u in local.users : k => u if length(u.groups) > 0 }
  user     = aws_iam_user.this[each.key].name
  groups   = each.value.groups
}

resource "aws_iam_user_login_profile" "this" {
  for_each                = { for k, u in local.users : k => u if u.console_access }
  user                    = aws_iam_user.this[each.key].name
  password_length         = 24
  password_reset_required = true
  pgp_key                 = var.pgp_key

  # The person changes the password at first sign-in; Terraform must never reset it back.
  lifecycle {
    ignore_changes = [password_length, password_reset_required, pgp_key]
  }
}
