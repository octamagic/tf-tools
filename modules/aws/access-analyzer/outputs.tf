output "external_access_analyzer_arn" {
  description = "ARN of the external-access analyzer."
  value       = aws_accessanalyzer_analyzer.external.arn
}

output "unused_access_analyzer_arn" {
  description = "ARN of the unused-access analyzer, when enabled."
  value       = try(aws_accessanalyzer_analyzer.unused[0].arn, null)
}
