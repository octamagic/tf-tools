# aws/iam-groups

Permission tiers for human IAM users — `<prefix>-admins`, `<prefix>-powerusers`,
`<prefix>-readonly`, each optional, plus custom groups — with **MFA enforced** and a strong
account password policy. Users join through [`aws/iam-users`](../iam-users).

## Usage

```hcl
module "groups" {
  source      = "git::https://github.com/octamagic/tf-tools.git//modules/aws/iam-groups?ref=v0.3.0"
  name_prefix = "acme"
}
```

## What matters

**MFA is on by default, and it changes a new user's first day.** Until a session carries MFA,
a group member can only change their password and enrol an MFA device. Tell new users, or
their first hour is an `AccessDenied` mystery. The deny uses `BoolIfExists` so it also covers
requests signed with access keys, and removing an MFA device is *not* exempt — a user who
loses theirs needs an admin.

**The password policy is account-wide.** Turn `manage_password_policy` off if something else
owns it.

**Is IAM the right tool?** For one or two accounts and a handful of people, yes. Beyond that,
IAM Identity Center gives one login and short-lived credentials across accounts.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.6.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.40 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.40 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_iam_account_password_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_account_password_policy) | resource |
| [aws_iam_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group) | resource |
| [aws_iam_group_policy_attachment.mfa](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group_policy_attachment) | resource |
| [aws_iam_group_policy_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group_policy_attachment) | resource |
| [aws_iam_policy.mfa](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy_document.mfa](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_create_admin_group"></a> [create\_admin\_group](#input\_create\_admin\_group) | Create `<prefix>-admins` with AdministratorAccess. | `bool` | `true` | no |
| <a name="input_create_poweruser_group"></a> [create\_poweruser\_group](#input\_create\_poweruser\_group) | Create `<prefix>-powerusers` with PowerUserAccess (everything except IAM and Organizations). | `bool` | `true` | no |
| <a name="input_create_readonly_group"></a> [create\_readonly\_group](#input\_create\_readonly\_group) | Create `<prefix>-readonly` with ReadOnlyAccess. | `bool` | `true` | no |
| <a name="input_custom_groups"></a> [custom\_groups](#input\_custom\_groups) | Extra groups: map of group suffix to the managed policy ARNs it carries, e.g. `{ billing = ["arn:aws:iam::aws:policy/job-function/Billing"] }`. | `map(list(string))` | `{}` | no |
| <a name="input_enforce_mfa"></a> [enforce\_mfa](#input\_enforce\_mfa) | Attach a policy to every group that denies everything except MFA self-enrolment until the session has MFA. Turning this off lets a stolen password or access key act alone. | `bool` | `true` | no |
| <a name="input_manage_password_policy"></a> [manage\_password\_policy](#input\_manage\_password\_policy) | Set the account password policy (16+ characters, all classes, no reuse of the last 12). The policy is account-wide; turn this off if something else manages it. | `bool` | `true` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prefix for every group and policy name, e.g. `acme` gives `acme-admins`. | `string` | n/a | yes |
| <a name="input_path"></a> [path](#input\_path) | IAM path for the groups and policy. | `string` | `"/"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags for taggable resources (the MFA policy). IAM groups cannot be tagged. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_group_arns"></a> [group\_arns](#output\_group\_arns) | Map of group key to IAM group ARN. |
| <a name="output_group_names"></a> [group\_names](#output\_group\_names) | Map of group key (`admins`, `powerusers`, `readonly`, custom suffixes) to IAM group name, for aws/iam-users. |
| <a name="output_mfa_policy_arn"></a> [mfa\_policy\_arn](#output\_mfa\_policy\_arn) | ARN of the MFA-enforcement policy, when enforce\_mfa is on — attach it to any group created outside this module. |
<!-- END_TF_DOCS -->
