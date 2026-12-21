# Mocked provider: no credentials, nothing created. See docs/TESTING.md.
mock_provider "aws" {}

variables {
  name_prefix = "acme"
}

run "free_analyzer_only_by_default" {
  command = plan

  assert {
    condition     = aws_accessanalyzer_analyzer.external.type == "ACCOUNT"
    error_message = "The default is the free, account-scoped external-access analyzer."
  }
  assert {
    condition     = length(aws_accessanalyzer_analyzer.unused) == 0
    error_message = "The unused-access analyzer costs money per principal and must be opt-in."
  }
}

run "organization_scope" {
  command = plan

  variables {
    scope                = "organization"
    enable_unused_access = true
  }

  assert {
    condition     = aws_accessanalyzer_analyzer.external.type == "ORGANIZATION" && aws_accessanalyzer_analyzer.unused[0].type == "ORGANIZATION_UNUSED_ACCESS"
    error_message = "Organization scope applies to both analyzers."
  }
}

run "rejects_unknown_scope" {
  command = plan

  variables {
    scope = "global"
  }

  expect_failures = [var.scope]
}
