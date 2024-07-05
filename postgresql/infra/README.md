<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| audit\_config | Audit logs configuration. | <pre>object({<br>    logHostname       = bool<br>    logConnections    = bool<br>    logDisconnections = bool<br>    clientMinMessages = string<br>    logTimezone       = string<br>  })</pre> | n/a | yes |
| auth\_config | Initial database configuration. | <pre>object({<br>    postgresPassword = string<br>    username = string<br>    password = string<br>    database = string<br>  })</pre> | n/a | yes |
| chart\_release\_name | Helm chart release name | `string` | n/a | yes |
| chart\_version | Helm chart version to deploy. | `string` | n/a | yes |
| cluster\_location | Cluster zone or region. | `string` | n/a | yes |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| data\_external\_secret\_management\_bucket | TF state GCS bucket for External Secret management. | `string` | n/a | yes |
| data\_external\_secret\_management\_bucket\_prefix | Folder for the GCS bucket for External Secret management. | `string` | n/a | yes |
| data\_gke\_man\_after\_bucket | TF state GCS bucket for GKE management after Vault deployment. | `string` | n/a | yes |
| data\_gke\_man\_after\_bucket\_prefix | Folder for the GCS bucket for GKE management after Vault deployment. | `string` | n/a | yes |
| data\_gke\_man\_bucket | TF state GCS bucket for GKE management | `string` | n/a | yes |
| data\_gke\_man\_bucket\_prefix | Folder for the GCS bucket for GKE management | `string` | n/a | yes |
| data\_vault\_bucket | TF state GCS bucket for Vault deployment. | `string` | n/a | yes |
| data\_vault\_bucket\_prefix | Folder for the GCS bucket for Vault deployment. | `string` | n/a | yes |
| data\_vault\_config\_bucket | TF state GCS bucket for Vault configuration. | `string` | n/a | yes |
| data\_vault\_config\_bucket\_prefix | Folder for the GCS bucket for Vault configuration. | `string` | n/a | yes |
| database\_metrics\_user\_password | PostgreSQl temp password for user that access metrics. | `string` | n/a | yes |
| database\_metrics\_user\_username | PostgreSQl username for user that access metrics. | `string` | n/a | yes |
| database\_port | PostgreSQL port to access the database. | `number` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| primary\_resources | Compute Resources required by the container. CPU/RAM requests/limits | <pre>object({<br>    requests = object({<br>      cpu    = string<br>      memory = string<br>    })<br>    limits = object({<br>      cpu    = string<br>      memory = string<br>    })<br>  })</pre> | n/a | yes |
| primary\_storage\_size | Size of the disk for the primary database. | `string` | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |
| tls\_config | TLS file names in the TLS secret. | <pre>object({<br>    tls_key = string<br>    tls_crt = string<br>    tls_ca  = string<br>  })</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| database\_name | Name of the Keycloak database. |
| database\_port | Database port number. |
| database\_username | Name of the Keycloak user in the Keycloak database. |
| database\_username\_metrics | Username of the Metrics user. |
| temp\_password | Temporary root password for postgresql. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->