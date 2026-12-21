# IAM Access Analyzer: continuously flags any resource — bucket, key, role trust policy,
# secret — reachable from outside the account (or organization). The external-access
# analyzer is free; the unused-access analyzer (permissions nobody has exercised) is paid,
# roughly $0.20 per role or user per month, so it is opt-in.
#
# Findings land in the console and EventBridge. An analyzer whose findings nobody reads is a
# dashboard, not a control: route `aws.access-analyzer` events to a notification.

resource "aws_accessanalyzer_analyzer" "external" {
  analyzer_name = "${var.name_prefix}-external-access"
  type          = var.scope == "organization" ? "ORGANIZATION" : "ACCOUNT"
  tags          = var.tags
}

resource "aws_accessanalyzer_analyzer" "unused" {
  count         = var.enable_unused_access ? 1 : 0
  analyzer_name = "${var.name_prefix}-unused-access"
  type          = var.scope == "organization" ? "ORGANIZATION_UNUSED_ACCESS" : "ACCOUNT_UNUSED_ACCESS"
  tags          = var.tags

  configuration {
    unused_access {
      unused_access_age = var.unused_access_age_days
    }
  }
}
