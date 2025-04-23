<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cert\_country | Specifies the C (Country) values in the subject field of the resulting certificate. | `string` | n/a | yes |
| cert\_locality | Specifies the L (Locality) values in the subject field of the resulting certificate. | `string` | n/a | yes |
| cert\_organization | Specifies the O (Organization) values in the subject field of the resulting certificate. | `string` | n/a | yes |
| cert\_ou | Specifies the OU (OrganizationalUnit) values in the subject field of the resulting certificate. | `string` | n/a | yes |
| cert\_province | Specifies the ST (Province) values in the subject field of the resulting certificate. | `string` | n/a | yes |
| cluster\_location | Cluster zone or region. | `string` | n/a | yes |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| configure\_langflow\_database | Flag to control the Langflow database configuration. | `bool` | `false` | no |
| configure\_sso\_database | Flag to control the SSO database configuration. | `bool` | `false` | no |
| data\_gke\_man\_after\_bucket | TF state GCS bucket for GKE management after Vault deployment. | `string` | n/a | yes |
| data\_gke\_man\_after\_bucket\_prefix | Folder for the GCS bucket for GKE management after Vault deployment. | `string` | n/a | yes |
| data\_gke\_man\_bucket | TF state GCS bucket for GKE management. | `string` | n/a | yes |
| data\_gke\_man\_bucket\_prefix | Folder for the GCS bucket for GKE management. | `string` | n/a | yes |
| data\_postgresql\_bucket | TF state GCS bucket for PostgreSQL deployment. | `string` | n/a | yes |
| data\_postgresql\_bucket\_prefix | Folder for the GCS bucket for PostgreSQL deployment. | `string` | n/a | yes |
| data\_postgresql\_langflow\_bucket | TF state GCS bucket for Langflow PostgreSQL deployment. | `string` | n/a | yes |
| data\_postgresql\_langflow\_bucket\_prefix | Folder for the GCS bucket for Langflow PostgreSQL deployment. | `string` | n/a | yes |
| data\_vault\_bootstrap\_bucket | TF state GCS bucket for Vault bootstrap config. | `string` | n/a | yes |
| data\_vault\_bootstrap\_bucket\_prefix | Folder for the GCS bucket for Vault bootstrap config. | `string` | n/a | yes |
| data\_vault\_bucket | TF state GCS bucket for Vault deployment. | `string` | n/a | yes |
| data\_vault\_bucket\_prefix | Folder for the GCS bucket for Vault deployment. | `string` | n/a | yes |
| database\_langflow\_ide\_static\_role | Name of the Langflow IDE static role | `string` | n/a | yes |
| database\_langflow\_metrics\_static\_role | Name of the Metrics static role for Langflow Database. | `string` | n/a | yes |
| database\_langflow\_role\_default\_ttl | LangFlow PostgreSQL dynamic role time to live. | `number` | n/a | yes |
| database\_langflow\_role\_max\_ttl | LangFlow PostgreSQL dynamic role max time to live. | `number` | n/a | yes |
| database\_langflow\_role\_name | Vault Langflow database role name. | `string` | n/a | yes |
| database\_langflow\_static\_role\_rotation\_period | LangFlow PostgreSQL keycloak static role rotation period. | `number` | n/a | yes |
| database\_path | Vault database mount path. | `string` | n/a | yes |
| database\_sso\_keycloak\_static\_role | Name of the Keycloak static role | `string` | n/a | yes |
| database\_sso\_metrics\_static\_role | Name of the Metrics static role | `string` | n/a | yes |
| database\_sso\_role\_default\_ttl | PostgreSQL dynamic role time to live. | `number` | n/a | yes |
| database\_sso\_role\_max\_ttl | PostgreSQL dynamic role max time to live. | `number` | n/a | yes |
| database\_sso\_role\_name | Vault SSO database role name. | `string` | n/a | yes |
| database\_sso\_static\_role\_rotation\_period | PostgreSQL keycloak static role rotation period. | `number` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| google\_oauth\_client\_id | Google Oauth client id | `string` | n/a | yes |
| google\_oauth\_client\_path | Google Oauth KV path | `string` | n/a | yes |
| google\_oauth\_client\_secret | Google Oauth client secret | `string` | n/a | yes |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| kube\_auth\_token\_ttl | Time to live for Kube auth token in seconds. | `number` | n/a | yes |
| kube\_job\_image | Docker image to use to execute Kube job. | `string` | n/a | yes |
| kube\_vault\_auth\_role\_name | Generic Vault kubernetes auth role name | `string` | n/a | yes |
| kv\_2\_path | Key/Value 2 path | `string` | n/a | yes |
| kv\_lobechat\_access\_key | KV path for Lobe chat access key | `string` | n/a | yes |
| kv\_lobechat\_anthropic\_api\_key | KV path for Anthropic Lobe chat API Key | `string` | n/a | yes |
| kv\_lobechat\_openai\_api\_key | KV path for OpenAI Lobe chat API Key | `string` | n/a | yes |
| kv\_slack\_api\_critical | KV path for Slack CRITICAL webhook | `string` | n/a | yes |
| kv\_slack\_api\_info | KV path for Slack INFO webhook | `string` | n/a | yes |
| kv\_slack\_api\_warning | KV path for Slack WARNING webhook | `string` | n/a | yes |
| lobechat\_anthropic\_api\_key | Anthropic API Key for Lobe chat | `string` | n/a | yes |
| lobechat\_openai\_api\_key | OpenAI API Key for Lobe chat | `string` | n/a | yes |
| password\_policy | Vault password policy. | `string` | n/a | yes |
| pki\_database\_key\_bits | Specifies the number of bits to use. This must be changed to a valid value if the key\_type is ec, e.g., 224, 256, 384 or 521. | `string` | n/a | yes |
| pki\_database\_key\_type | Specifies the desired key type; must be rsa, ed25519 or ec. | `string` | n/a | yes |
| pki\_database\_langflow\_cert\_role | Langflow databases backend role name for PKI intermediate cert. | `string` | n/a | yes |
| pki\_database\_langflow\_service\_name | Langflow database service name used for cert allow domain. | `string` | n/a | yes |
| pki\_database\_max\_ttl\_seconds | Databases intermediate PKI max time to live in seconds. | `number` | n/a | yes |
| pki\_database\_sso\_cert\_role | SSO databases backend role name for PKI intermediate cert. | `string` | n/a | yes |
| pki\_database\_sso\_service\_name | SSO database service name used for cert allow domain. | `string` | n/a | yes |
| pki\_database\_ttl\_seconds | Databases intermediate PKI time to live in seconds. | `number` | n/a | yes |
| pki\_intermediate\_cert\_signed\_ttl\_seconds | TTL for the signed intermediate certificate | `number` | n/a | yes |
| pki\_key\_bits | Specifies the number of bits to use. This must be changed to a valid value if the key\_type is ec, e.g., 224, 256, 384 or 521. | `string` | n/a | yes |
| pki\_key\_type | Specifies the desired key type; must be rsa, ed25519 or ec. | `string` | n/a | yes |
| pki\_max\_ttl\_seconds | Root PKI max time to live in seconds. | `number` | n/a | yes |
| pki\_recreation\_id | Change this value to force recreation of PKI certificates | `string` | `"recreation-2025-04-23"` | no |
| pki\_ttl\_seconds | Root PKI time to live in seconds. | `number` | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |
| region | Project default region. | `string` | n/a | yes |
| slack\_api\_critical | Slack Webhook URL for CRITICAL messages. | `string` | n/a | yes |
| slack\_api\_info | Slack Webhook URL for INFO messages. | `string` | n/a | yes |
| slack\_api\_warning | Slack Webhook URL for WARNING messages. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| generic\_kubernetes\_vault\_auth\_role\_name | Name of Vault Kubernetes Auth role. |
| kv\_grafana\_admin\_cred | Name of the Grafana Admin credentials in KV secret engine. |
| kv\_keycloak\_admin\_cred | Name of the Keycloak Admin credentials in KV secret engine. |
| kv\_langflow\_admin\_cred | Name of the Langflow Admin credentials in KV secret engine. |
| kv\_lobechat\_admin\_cred | Name of the Lobe chat access key in KV secret engine. |
| kv\_lobechat\_anthropic\_api\_key | KV secret engine path for Lobe chat Anthropic API Key. |
| kv\_path\_google\_oauth | KV secret engine path for Google Oauth credentials. |
| kv\_path\_lobechat\_openai\_key | KV secret engine path for Lobe chat OpenAi API Key. |
| kv\_path\_slack\_webhook\_critical | KV secret engine path for Slack webhook CRITICAL. |
| kv\_path\_slack\_webhook\_info | KV secret engine path for Slack webhook INFO. |
| kv\_path\_slack\_webhook\_warning | KV secret engine path for Slack webhook WARNING. |
| pki\_database\_langflow\_service\_name | Database Langflow service name |
| pki\_database\_sso\_service\_name | Database SSO service name |
| vault\_database\_langflow\_ide\_static\_role\_path | Database Langflow IDE static role REST path. |
| vault\_database\_langflow\_metrics\_static\_role\_path | Database Langflow Metrics static role REST path. |
| vault\_database\_sso\_keycloak\_static\_role\_path | Database Keycloak static role REST path. |
| vault\_database\_sso\_metrics\_static\_role\_path | Database Metrics static role REST path. |
| vault\_kubernetes\_path | Vault Kubernetes auth mount path. |
| vault\_kv\_2\_path | Vault Key/Value 2 path. |
| vault\_pki\_database\_langflow\_issuer\_role\_path | PKI database Langflow intermediate certificate issuer role REST path. |
| vault\_pki\_database\_sso\_issuer\_role\_path | PKI database SSO intermediate certificate issuer role REST path. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
