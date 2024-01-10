<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| admin\_policy | Admin policy used with Terraform user | `string` | n/a | yes |
| cluster\_location | Cluster zone or region. | `string` | n/a | yes |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| data\_gke\_man\_bucket | TF state GCS bucket for GKE management. | `string` | n/a | yes |
| data\_gke\_man\_bucket\_prefix | Folder for the GCS bucket for GKE management. | `string` | n/a | yes |
| data\_vault\_bucket | TF state GCS bucket for Vault deployment. | `string` | n/a | yes |
| data\_vault\_bucket\_prefix | Folder for the GCS bucket for Vault deployment. | `string` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| kube\_job\_image | Docker image to use to execute Kube job. | `string` | n/a | yes |
| password\_policy | Vault password policy. | `string` | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |
| region | Project default region. | `string` | n/a | yes |
| terraform\_password\_secret\_name | Terraform user password secret name for Google Secret Manager. | `string` | n/a | yes |
| terraform\_user | Vault terraform user. | `string` | n/a | yes |
| terraform\_user\_secret\_name | Terraform user secret name for Google Secret Manager. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| password\_policy | Vault password policy. |
| terraform\_user | Vault terrafrom user. |
| terraform\_user\_sm | Vault terraform user secret manager name. |
| terrafrom\_user\_password\_sm | Vault terraform user password secret manager name. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->