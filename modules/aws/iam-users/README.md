# aws/iam-users

Human IAM users from one map. Permissions come only from groups (see
[`aws/iam-groups`](../iam-groups)); console users get a generated, single-use first password;
access keys are deliberately not offered.

## Usage

```hcl
module "users" {
  source = "git::https://github.com/octamagic/tf-tools.git//modules/aws/iam-users?ref=v0.3.0"
  users = {
    alice = { groups = [module.groups.group_names["admins"]] }
    bob   = { groups = [module.groups.group_names["readonly"]] }
  }
}
```

Onboarding is adding an entry and applying; read the first password with
`terraform output -json initial_passwords` and hand it over out of band. Offboarding is
removing the entry: `force_destroy` removes the person's MFA devices and password with them.

## What matters

**First passwords live in state** unless you pass `pgp_key`. They stop working at first sign-in
(`password_reset_required`), but keep the state bucket private, encrypted and versioned.

**No access keys for people.** Use the console, `aws login`, or SSO for short-lived
credentials; give machines roles via [`aws/iam-role`](../iam-role).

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
| [aws_iam_user.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user) | resource |
| [aws_iam_user_group_membership.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user_group_membership) | resource |
| [aws_iam_user_login_profile.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user_login_profile) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prepended verbatim to every user name, e.g. `acme-`. Empty by default, so a user signs in with just their name. | `string` | `""` | no |
| <a name="input_path"></a> [path](#input\_path) | IAM path for the users. | `string` | `"/"` | no |
| <a name="input_pgp_key"></a> [pgp\_key](#input\_pgp\_key) | Base64 public PGP key (or `keybase:<user>`) to encrypt first passwords with, so state holds only ciphertext. Null stores them in state as sensitive values. | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to every user, merged with each user's own tags. | `map(string)` | `{}` | no |
| <a name="input_users"></a> [users](#input\_users) | The people, keyed by user name (without prefix):<br/>  groups         IAM group names to join (e.g. from aws/iam-groups' group\_names)<br/>  console\_access give them a console password (default true)<br/>  tags           extra tags for this user | <pre>map(object({<br/>    groups         = optional(list(string), [])<br/>    console_access = optional(bool, true)<br/>    tags           = optional(map(string), {})<br/>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_encrypted_initial_passwords"></a> [encrypted\_initial\_passwords](#output\_encrypted\_initial\_passwords) | PGP-encrypted first passwords, when pgp\_key is set. |
| <a name="output_initial_passwords"></a> [initial\_passwords](#output\_initial\_passwords) | First-sign-in passwords for users with console access (only valid until changed). Read with `terraform output -json initial_passwords` and hand over out of band. |
| <a name="output_user_arns"></a> [user\_arns](#output\_user\_arns) | Map of key to IAM user ARN, e.g. for trust policies. |
| <a name="output_user_names"></a> [user\_names](#output\_user\_names) | Map of key to IAM user name. |
<!-- END_TF_DOCS -->
