# aws/access-analyzer

IAM Access Analyzer: flags any resource in the account (or organization) reachable from
outside it. The external-access analyzer is free and always on; the unused-access analyzer
(~$0.20 per role or user per month) is opt-in.

## Usage

```hcl
module "access_analyzer" {
  source      = "git::https://github.com/octamagic/tf-tools.git//modules/aws/access-analyzer?ref=v0.3.0"
  name_prefix = "acme"
}
```

Findings appear under IAM → Access Analyzer within about 30 minutes. Review them once,
archive the intentional ones; from then on a new finding means something changed. Use
`scope = "organization"` only from the management or delegated-admin account.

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
| [aws_accessanalyzer_analyzer.external](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/accessanalyzer_analyzer) | resource |
| [aws_accessanalyzer_analyzer.unused](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/accessanalyzer_analyzer) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_enable_unused_access"></a> [enable\_unused\_access](#input\_enable\_unused\_access) | Also create the paid unused-access analyzer (~$0.20 per IAM role or user per month). | `bool` | `false` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | Prefix for the analyzer names. | `string` | n/a | yes |
| <a name="input_scope"></a> [scope](#input\_scope) | `account`, or `organization` when deployed in the management (or delegated admin) account to cover every member account. | `string` | `"account"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags for the analyzers. | `map(string)` | `{}` | no |
| <a name="input_unused_access_age_days"></a> [unused\_access\_age\_days](#input\_unused\_access\_age\_days) | Days without use before a permission is reported as unused. | `number` | `90` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_external_access_analyzer_arn"></a> [external\_access\_analyzer\_arn](#output\_external\_access\_analyzer\_arn) | ARN of the external-access analyzer. |
| <a name="output_unused_access_analyzer_arn"></a> [unused\_access\_analyzer\_arn](#output\_unused\_access\_analyzer\_arn) | ARN of the unused-access analyzer, when enabled. |
<!-- END_TF_DOCS -->
