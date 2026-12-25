output "user_names" {
  description = "Map of key to IAM user name."
  value       = { for k, u in aws_iam_user.this : k => u.name }
}

output "user_arns" {
  description = "Map of key to IAM user ARN, e.g. for trust policies."
  value       = { for k, u in aws_iam_user.this : k => u.arn }
}

output "initial_passwords" {
  description = "First-sign-in passwords for users with console access (only valid until changed). Read with `terraform output -json initial_passwords` and hand over out of band."
  value       = { for k, p in aws_iam_user_login_profile.this : k => p.password }
  sensitive   = true
}

output "encrypted_initial_passwords" {
  description = "PGP-encrypted first passwords, when pgp_key is set."
  value       = { for k, p in aws_iam_user_login_profile.this : k => p.encrypted_password }
}
