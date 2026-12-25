# Mocked provider: no credentials, nothing created. See docs/TESTING.md.
mock_provider "aws" {
  mock_data "aws_partition" {
    defaults = { partition = "aws" }
  }
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{}" }
  }
}

variables {
  name_prefix = "acme"
}

# 1. Secure defaults
run "mfa_is_enforced_on_every_group_by_default" {
  command = plan

  assert {
    condition     = length(aws_iam_policy.mfa) == 1
    error_message = "MFA enforcement must be on by default: without it a stolen password or access key acts alone."
  }
  assert {
    condition     = toset(keys(aws_iam_group_policy_attachment.mfa)) == toset(["admins", "powerusers", "readonly"])
    error_message = "Every group the module creates must carry the MFA policy."
  }
  assert {
    condition     = aws_iam_account_password_policy.this[0].minimum_password_length >= 16
    error_message = "The account password policy must require at least 16 characters by default."
  }
}

run "mfa_deny_covers_access_keys" {
  command = plan

  assert {
    condition = anytrue([
      for s in data.aws_iam_policy_document.mfa.statement :
      s.effect == "Deny" && anytrue([for c in s.condition : c.test == "BoolIfExists" && c.variable == "aws:MultiFactorAuthPresent"])
    ])
    error_message = "The MFA deny must use BoolIfExists: access-key requests carry no MFA key, and a plain Bool would let them through."
  }
  assert {
    condition = alltrue([
      for s in data.aws_iam_policy_document.mfa.statement :
      !contains(coalesce(s.not_actions, []), "iam:DeactivateMFADevice") && !contains(coalesce(s.not_actions, []), "iam:DeleteVirtualMFADevice")
    ])
    error_message = "Removing an MFA device must stay behind MFA, or stolen keys could strip the second factor."
  }
}

# 2. Conditional wiring
run "groups_are_individually_optional" {
  command = plan

  variables {
    create_poweruser_group = false
    custom_groups          = { billing = ["arn:aws:iam::aws:policy/job-function/Billing"] }
  }

  assert {
    condition     = toset(keys(aws_iam_group.this)) == toset(["admins", "readonly", "billing"])
    error_message = "Disabled tiers must not be created, and custom groups must be."
  }
  assert {
    condition     = contains(keys(aws_iam_group_policy_attachment.mfa), "billing")
    error_message = "Custom groups get MFA enforcement too."
  }
}

run "mfa_can_be_turned_off" {
  command = plan

  variables {
    enforce_mfa = false
  }

  assert {
    condition     = length(aws_iam_policy.mfa) == 0 && length(aws_iam_group_policy_attachment.mfa) == 0
    error_message = "With enforce_mfa = false there is no MFA policy and no attachment."
  }
}

# 3. Pass-through
run "names_derive_from_prefix" {
  command = plan

  assert {
    condition     = aws_iam_group.this["admins"].name == "acme-admins"
    error_message = "Group names must be <name_prefix>-<tier>."
  }
}
