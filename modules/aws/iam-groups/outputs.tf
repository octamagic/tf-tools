output "group_names" {
  description = "Map of group key (`admins`, `powerusers`, `readonly`, custom suffixes) to IAM group name, for aws/iam-users."
  value       = { for k, g in aws_iam_group.this : k => g.name }
}

output "group_arns" {
  description = "Map of group key to IAM group ARN."
  value       = { for k, g in aws_iam_group.this : k => g.arn }
}

output "mfa_policy_arn" {
  description = "ARN of the MFA-enforcement policy, when enforce_mfa is on — attach it to any group created outside this module."
  value       = try(aws_iam_policy.mfa[0].arn, null)
}
