# Mocked provider: no credentials, nothing created. See docs/TESTING.md.
mock_provider "aws" {}

variables {
  users = {
    alice = { groups = ["acme-admins"] }
    ci    = { console_access = false }
  }
}

# 1. Secure defaults
run "console_passwords_are_single_use" {
  command = plan

  assert {
    condition     = aws_iam_user_login_profile.this["alice"].password_reset_required == true
    error_message = "A generated first password must be changed at first sign-in, so the copy in state stops working."
  }
  assert {
    condition     = aws_iam_user_login_profile.this["alice"].password_length >= 20
    error_message = "Generated passwords must be long."
  }
}

run "offboarding_removes_every_credential" {
  command = plan

  assert {
    condition     = aws_iam_user.this["alice"].force_destroy == true
    error_message = "force_destroy must be on, or removing a person who enrolled MFA fails and leaves the user behind."
  }
}

# 2. Conditional wiring
run "console_access_is_per_user" {
  command = plan

  assert {
    condition     = toset(keys(aws_iam_user_login_profile.this)) == toset(["alice"])
    error_message = "Only users with console_access get a password."
  }
  assert {
    condition     = toset(keys(aws_iam_user_group_membership.this)) == toset(["alice"])
    error_message = "A user with no groups needs no membership resource."
  }
}

# 3. Pass-through
run "groups_and_prefix_are_wired" {
  command = plan

  variables {
    name_prefix = "acme-"
  }

  assert {
    condition     = aws_iam_user.this["alice"].name == "acme-alice"
    error_message = "name_prefix is prepended verbatim."
  }
  assert {
    condition     = aws_iam_user_group_membership.this["alice"].groups == toset(["acme-admins"])
    error_message = "Groups must reach the membership unchanged."
  }
}

# 4. Interface
run "rejects_invalid_user_names" {
  command = plan

  variables {
    users = { "bad name" = {} }
  }

  expect_failures = [var.users]
}
