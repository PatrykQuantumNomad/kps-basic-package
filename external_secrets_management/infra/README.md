<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster\_location | Cluster zone or region. | `string` | n/a | yes |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| data\_gke\_man\_bucket | TF state GCS bucket for GKE management | `string` | n/a | yes |
| data\_gke\_man\_bucket\_prefix | Folder for the GCS bucket for GKE management | `string` | n/a | yes |
| data\_vault\_bucket | TF state GCS bucket for Vault deployment. | `string` | n/a | yes |
| data\_vault\_bucket\_prefix | Folder for the GCS bucket for Vault deployment. | `string` | n/a | yes |
| data\_vault\_config\_bucket | TF state GCS bucket for Vault configuration. | `string` | n/a | yes |
| data\_vault\_config\_bucket\_prefix | Folder for the GCS bucket for Vault configuration. | `string` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |
| vault\_database\_sso\_tls\_secret\_name | Name of the secret where the Vault certificated is stored. | `string` | n/a | yes |
| vault\_database\_sso\_tls\_ttl | The time after which this certificate will no longer be valid. | `string` | n/a | yes |
| vault\_keycloak\_database\_secret\_name | The name of the Kubernetes secret where Keycloak database data is stored. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| database\_sso\_tls\_secret\_name | Name of the secret that contians the TLS for PostgreSQL in SSO namespace. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->