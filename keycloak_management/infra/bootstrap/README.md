<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster\_location | Cluster zone or region. | `string` | n/a | yes |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| data\_gke\_man\_after\_bucket | TF state GCS bucket for GKE management after Vault deployment. | `string` | n/a | yes |
| data\_gke\_man\_after\_bucket\_prefix | Folder for the GCS bucket for GKE management after Vault deployment. | `string` | n/a | yes |
| data\_gke\_man\_bucket | TF state GCS bucket for GKE management. | `string` | n/a | yes |
| data\_gke\_man\_bucket\_prefix | Folder for the GCS bucket for GKE management. | `string` | n/a | yes |
| data\_keycloak\_bucket | TF state GCS bucket for Keycloak deployment. | `string` | n/a | yes |
| data\_keycloak\_bucket\_prefix | Folder for the GCS bucket for Keycloak deployment. | `string` | n/a | yes |
| data\_vault\_bucket | TF state GCS bucket for Vault deployment. | `string` | n/a | yes |
| data\_vault\_bucket\_prefix | Folder for the GCS bucket for Vault deployment. | `string` | n/a | yes |
| data\_vault\_config\_bucket | TF state GCS bucket for Vault configuration. | `string` | n/a | yes |
| data\_vault\_config\_bucket\_prefix | Folder for the GCS bucket for Vault configuration. | `string` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| keycloak\_client\_terraform\_path | Vault KV path for Keycloak Terraform client secret. | `string` | n/a | yes |
| kube\_job\_image | Docker image to use to execute Kube job. | `string` | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |
| region | Project default region. | `string` | n/a | yes |
| terraform\_client\_id | Keycloak Terraform client Id | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| kc\_kv\_terraform\_client\_path | Vault KV path to Terraform admin client credentials |
| kc\_terraform\_client\_name | Keycloak client name for the Terraform admin client. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->