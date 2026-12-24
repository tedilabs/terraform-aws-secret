# secrets-manager-secret

This module creates following resources.

- `aws_secretsmanager_secret`
- `aws_secretsmanager_secret_policy` (optional)
- `aws_secretsmanager_secret_rotation` (optional)
- `aws_secretsmanager_secret_version` (optional)

## Write-only current value

Pass an ephemeral value and a non-secret, positive integer `value_wo_version`.
Use `kv_value_wo` for a `KEY_VALUE` secret (the default) or `text_value_wo` for
a `TEXT` secret. Omit the regular current value inputs.

```hcl
variable "password" {
  type      = string
  sensitive = true
  ephemeral = true
}

module "secret" {
  source = "tedilabs/secret/aws//modules/secrets-manager-secret"

  name = "example/application"
  kv_value_wo = {
    username = "application"
    password = var.password
  }
  value_wo_version = 1
}
```

Increment `value_wo_version` to publish a new version. Terraform cannot detect
a change to the value alone. Keep the revision known at plan time and supply
the same secret again when applying a saved plan.

The module passes the current value to the provider's write-only
`secret_string_wo` argument. Keep the source ephemeral too. A managed
`random_password` resource or a regular data source can still store the value
in state. Switching inputs does not remove secrets from historical plans or
state. Binary values and additional labeled `versions` remain state-backed.

## Upgrading from 0.8.x

This module now requires AWS provider 6.75.0 or later.

The module no longer exports `value` or `versions[*].value`. Update callers and
remote state consumers that read those fields. Pass the secret ARN to the
application so it can read the value from Secrets Manager at runtime.

`versions[*].arn` has been removed. Use the top-level `arn` output instead.
`versions[*].id` now contains the AWS version ID. The previous content digest
remains in Terraform resource addresses to avoid replacing existing versions.
The new `latest_version` output has the same `id` and `labels` fields as each
entry in `versions`. It returns `null` when no current value is configured.
Use public staging labels.
Terraform redacts the regular value inputs and the entire `versions` input in
CLI output, but still stores the corresponding payloads in state.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.16 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.75.0 |
| <a name="requirement_telemetry"></a> [telemetry](#requirement\_telemetry) | >= 0.2.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.75.0 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_resource_group"></a> [resource\_group](#module\_resource\_group) | tedilabs/misc/aws//modules/resource-group | ~> 0.14.0 |

## Resources

| Name | Type |
| ---- | ---- |
| [aws_secretsmanager_secret.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws_secretsmanager_secret_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_policy) | resource |
| [aws_secretsmanager_secret_rotation.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_rotation) | resource |
| [aws_secretsmanager_secret_version.latest](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [aws_secretsmanager_secret_version.versions](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_name"></a> [name](#input\_name) | (Required) Friendly name of the new secret. The secret name can consist of uppercase letters, lowercase letters, digits, and any of the following characters: `/_+=.@-`. | `string` | n/a | yes |
| <a name="input_binary_value"></a> [binary\_value](#input\_binary\_value) | (Optional) The secret value in base64-encoded binary that you want to encrypt and store in the current version of the secret. Only used if `type` is `BINARY`. The `aws_secretsmanager_secret_version` resource is deleted from Terraform if you set the value to `null`. However, `AWSCURRENT` staging label is still active on the version even after the resource is deleted from Terraform. | `string` | `null` | no |
| <a name="input_block_public_policy"></a> [block\_public\_policy](#input\_block\_public\_policy) | (Optional) Whether to reject calls to PUT a resource policy if the policy allows public access. Defaults to `true`. | `bool` | `true` | no |
| <a name="input_deletion_window_in_days"></a> [deletion\_window\_in\_days](#input\_deletion\_window\_in\_days) | (Optional) Duration in days after which the secret is deleted after destruction of the resource. Valid value is between `7` and `30` days. Defaults to `30`. | `number` | `30` | no |
| <a name="input_description"></a> [description](#input\_description) | (Optional) The description of the secret. | `string` | `"Managed by Terraform."` | no |
| <a name="input_kms_key"></a> [kms\_key](#input\_kms\_key) | (Optional) The ARN or Id of the AWS KMS key to be used to encrypt the secret values in this secret. If you don't specify this value, then Secrets Manager defaults to using the AWS account's default KMS key named `aws/secretsmanager`. If the default KMS key with that name doesn't yet exist, then AWS Secrets Manager creates it for you automatically the first time. | `string` | `null` | no |
| <a name="input_kv_value"></a> [kv\_value](#input\_kv\_value) | (Optional) The secret value in key/value that you want to encrypt and store in the current version of the secret. Only used if `type` is `KEY_VALUE`. The `aws_secretsmanager_secret_version` resource is deleted from Terraform if you set the value to `null`. However, `AWSCURRENT` staging label is still active on the version even after the resource is deleted from Terraform. | `map(string)` | `{}` | no |
| <a name="input_kv_value_wo"></a> [kv\_value\_wo](#input\_kv\_value\_wo) | (Optional) A write-only map of strings for the current `KEY_VALUE` secret. The module encodes it as JSON. This input is ephemeral and must be specified together with `value_wo_version`. | `map(string)` | `null` | no |
| <a name="input_module_tags_enabled"></a> [module\_tags\_enabled](#input\_module\_tags\_enabled) | (Optional) Whether to create AWS Resource Tags for the module information. | `bool` | `true` | no |
| <a name="input_overwrite_in_replicas"></a> [overwrite\_in\_replicas](#input\_overwrite\_in\_replicas) | (Optional) Whether to overwrite a secret with the same name in the destination region during replication. Defaults to `false`. | `bool` | `false` | no |
| <a name="input_policy"></a> [policy](#input\_policy) | (Optional) A valid JSON document representing a resource policy. | `string` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | (Optional) The region in which to create the module resources. If not provided, the module resources will be created in the provider's configured region. | `string` | `null` | no |
| <a name="input_replicas"></a> [replicas](#input\_replicas) | (Optional) A list of replica configurations of the Secrets Manager secret. Each value of `replicas` block as defined below.<br/>    (Required) `region` - The region for replicating the secret.<br/>    (Optional) `kms_key` - The ARN, Key ID, or Alias of the AWS KMS key within the region secret is replicated to. If one is not specified, then Secrets Manager defaults to using the AWS account's default KMS key named `aws/secretsmanager` in the region. If the default KMS key with that name doesn't yet exist, then AWS Secrets Manager creates it for you automatically the first time. | <pre>list(object({<br/>    region  = string<br/>    kms_key = optional(string)<br/>  }))</pre> | `[]` | no |
| <a name="input_resource_group"></a> [resource\_group](#input\_resource\_group) | (Optional) A configuration of Resource Group for this module. `resource_group` as defined below.<br/>    (Optional) `enabled` - Whether to create Resource Group to find and group AWS resources which are created by this module. Defaults to `true`.<br/>    (Optional) `name` - The name of Resource Group. A Resource Group name can have a maximum of 127 characters, including letters, numbers, hyphens, dots, and underscores. The name cannot start with `AWS` or `aws`. If not provided, a name will be generated using the module name and instance name.<br/>    (Optional) `description` - The description of Resource Group. Defaults to `Managed by Terraform.`. | <pre>object({<br/>    enabled     = optional(bool, true)<br/>    name        = optional(string, "")<br/>    description = optional(string, "Managed by Terraform.")<br/>  })</pre> | `{}` | no |
| <a name="input_rotation"></a> [rotation](#input\_rotation) | (Optional) A rotation configurations of the Secrets Manager secret. `rotation` block as defined below.<br/>    (Optional) `enabled` - Whether to enable automatic rotation of the secret. Defaults to `false`.<br/>    (Optional) `rotate_immediately` - Whether to rotate the secret immediately or wait until the next scheduled rotation window. The rotation schedule is defined in rotation\_rules. For secrets that use a Lambda rotation function to rotate, if you don't immediately rotate the secret, Secrets Manager tests the rotation configuration by running the testSecret step. Defaults to `true`.<br/>    (Optional) `lambda_function` - The ARN of the Lambda function that can rotate the secret.<br/>    (Optional) `schedule_frequency` - The number of days between automatic scheduled rotations of the secret. Either `schedule_frequency` or `schedule_expression` must be specified.<br/>    (Optional) `schedule_expression` - A cron expression such as `cron(a b c d e f)` or a rate expression such as `rate(10 days)`. Either `schedule_frequency` or `schedule_expression` must be specified.<br/>    (Optional) `duration` - The length of the rotation window in hours. | <pre>object({<br/>    enabled             = optional(bool, false)<br/>    rotate_immediately  = optional(bool, true)<br/>    lambda_function     = optional(string)<br/>    schedule_frequency  = optional(number)<br/>    schedule_expression = optional(string)<br/>    duration            = optional(number)<br/>  })</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | (Optional) A map of tags to add to all resources. | `map(string)` | `{}` | no |
| <a name="input_telemetry"></a> [telemetry](#input\_telemetry) | (Optional) A configuration to collect telemetry data for the module. This is used to improve the module and its features. To send pseudonyms instead of identifying values such as the hostname and the Git remote, set `pseudonymization_enabled` to `true`. Pseudonyms are not anonymous; to keep data from being sent, disable its collector. The default configuration enables telemetry collection for machine, network, git, github, github actions, HCP Terraform, terraform, and toolchain. You can disable telemetry collection by setting `enabled` to `false`. `telemetry` block as defined below.<br/>    (Optional) `enabled` - Whether to enable telemetry collection. Default is `true`.<br/>    (Optional) `capture_machine` - Whether to capture machine information. Default is `true`.<br/>    (Optional) `capture_network` - Whether to capture network information. Default is `true`.<br/>    (Optional) `capture_git` - Whether to capture git information. Default is `true`.<br/>    (Optional) `capture_github` - Whether to capture GitHub information. Default is `true`.<br/>    (Optional) `capture_github_actions` - Whether to capture GitHub Actions information. Default is `true`.<br/>    (Optional) `capture_hcp_terraform` - Whether to capture HCP Terraform information. Default is `true`.<br/>    (Optional) `capture_terraform` - Whether to capture Terraform information. Default is `true`.<br/>    (Optional) `capture_toolchain` - Whether to capture toolchain information. Default is `true`.<br/>    (Optional) `pseudonymization_enabled` - Whether to enable pseudonymization of the captured data. Default is `false`. | <pre>object({<br/>    enabled = optional(bool, true)<br/><br/>    capture_machine        = optional(bool, true)<br/>    capture_network        = optional(bool, true)<br/>    capture_git            = optional(bool, true)<br/>    capture_github         = optional(bool, true)<br/>    capture_github_actions = optional(bool, true)<br/>    capture_hcp_terraform  = optional(bool, true)<br/>    capture_terraform      = optional(bool, true)<br/>    capture_toolchain      = optional(bool, true)<br/><br/>    pseudonymization_enabled = optional(bool, false)<br/>  })</pre> | `{}` | no |
| <a name="input_text_value"></a> [text\_value](#input\_text\_value) | (Optional) The secret value in text that you want to encrypt and store in the current version of the secret. Only used if `type` is `TEXT`. The `aws_secretsmanager_secret_version` resource is deleted from Terraform if you set the value to `null`. However, `AWSCURRENT` staging label is still active on the version even after the resource is deleted from Terraform. | `string` | `null` | no |
| <a name="input_text_value_wo"></a> [text\_value\_wo](#input\_text\_value\_wo) | (Optional) A write-only string for the current `TEXT` secret. This input is ephemeral and must be specified together with `value_wo_version`. | `string` | `null` | no |
| <a name="input_type"></a> [type](#input\_type) | (Optional) The intended type of the secret. Valid values are `TEXT`, `KEY_VALUE` or `BINARY`. | `string` | `"KEY_VALUE"` | no |
| <a name="input_value_wo_version"></a> [value\_wo\_version](#input\_value\_wo\_version) | (Optional) A positive integer known at plan time. Increment it to publish a new write-only secret version. Required with `kv_value_wo` or `text_value_wo`. Cannot be combined with `kv_value`, `text_value` or `binary_value`. | `number` | `null` | no |
| <a name="input_versions"></a> [versions](#input\_versions) | (Optional) A list of versions other than `AWSCURRENT` version of the Secrets Manager secret. Each value of `versions` block as defined below.<br/>    (Optional) `text_value` - The secret value in text that you want to encrypt and store in this version of the secret. Only used if `type` is `TEXT`.<br/>    (Optional) `kv_value` - The secret value in key/value that you want to encrypt and store in this version of the secret. Only used if `type` is `KEY_VALUE`.<br/>    (Optional) `binary_value` - The secret value in base64-encoded binary that you want to encrypt and store in this version of the secret. Only used if `type` is `BINARY`.<br/>    (Required) `labels` - A set of staging labels that are attached to this version of the secret. A staging label must be unique to a single version of the secret. If you specify a staging label that's already associated with a different version of the same secret then that staging label is automatically removed from the other version and attached to this version. | <pre>list(object({<br/>    binary_value = optional(string)<br/>    kv_value     = optional(map(string), {})<br/>    text_value   = optional(string)<br/>    labels       = set(string)<br/>  }))</pre> | `[]` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | The ARN of the Secrets Manager secret. |
| <a name="output_deletion_window_in_days"></a> [deletion\_window\_in\_days](#output\_deletion\_window\_in\_days) | Duration in days after which the secret is deleted after destruction of the resource. |
| <a name="output_description"></a> [description](#output\_description) | The description of the secret. |
| <a name="output_id"></a> [id](#output\_id) | The ID of the Secrets Manager secret. |
| <a name="output_kms_key"></a> [kms\_key](#output\_kms\_key) | The ARN or Id of the AWS KMS key which is used to encrypt the secret values in this secret. |
| <a name="output_latest_version"></a> [latest\_version](#output\_latest\_version) | The AWS version ID and staging labels for the module-managed current version, or null if no current value is configured. |
| <a name="output_name"></a> [name](#output\_name) | The name of the secret. |
| <a name="output_overwrite_in_replicas"></a> [overwrite\_in\_replicas](#output\_overwrite\_in\_replicas) | Whether to overwrite a secret with the same name in the destination region during replication. |
| <a name="output_policy"></a> [policy](#output\_policy) | The Resource Policy for the secret. |
| <a name="output_region"></a> [region](#output\_region) | The AWS region this module resources resides in. |
| <a name="output_replicas"></a> [replicas](#output\_replicas) | The information for regional replications of the secret. |
| <a name="output_resource_group"></a> [resource\_group](#output\_resource\_group) | The resource group created to manage resources in this module. |
| <a name="output_rotation"></a> [rotation](#output\_rotation) | The configuration of the automatic rotation for the secret. |
| <a name="output_type"></a> [type](#output\_type) | The type of the secret. |
| <a name="output_versions"></a> [versions](#output\_versions) | The AWS version ID and staging labels for each additional version. |
<!-- END_TF_DOCS -->
