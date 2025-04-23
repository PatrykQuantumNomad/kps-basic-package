<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| admin\_users | List of admin usernames | `list(string)` | n/a | yes |
| client\_am\_client\_id | The Client ID for this client, referenced in the URI during authentication and in issued tokens. | `string` | n/a | yes |
| client\_am\_description | The description of this client in the GUI. | `string` | n/a | yes |
| client\_am\_name | The display name of this client in the GUI. | `string` | n/a | yes |
| client\_am\_redirect\_url | Redirect URL | `string` | n/a | yes |
| client\_am\_role\_admin | Admin Alertmanager role | `string` | n/a | yes |
| client\_am\_vault\_client\_path | KV secret path to Alertmanager client in Vault. | `string` | n/a | yes |
| client\_grafana\_client\_id | The Client ID for this client, referenced in the URI during authentication and in issued tokens. | `string` | n/a | yes |
| client\_grafana\_description | The description of this client in the GUI. | `string` | n/a | yes |
| client\_grafana\_name | The display name of this client in the GUI. | `string` | n/a | yes |
| client\_grafana\_redirect\_url | Redirect URL to Grafana after login. | `string` | n/a | yes |
| client\_grafana\_role\_admin | Admin Grafana role | `string` | n/a | yes |
| client\_grafana\_role\_claim\_name | The name of the claim to insert into a token. | `string` | n/a | yes |
| client\_grafana\_role\_editor | Editor Grafana role | `string` | n/a | yes |
| client\_grafana\_role\_viewer | Viewer Grafana role | `string` | n/a | yes |
| client\_grafana\_vault\_client\_path | KV secret path to Grafana client in Vault. | `string` | n/a | yes |
| client\_hl\_client\_id | The Client ID for Headlamp, referenced in the URI during authentication and in issued tokens. | `string` | n/a | yes |
| client\_hl\_description | The description of Headlamp client in the GUI. | `string` | n/a | yes |
| client\_hl\_name | The display name of Headlamp client in the GUI. | `string` | n/a | yes |
| client\_hl\_redirect\_url | Headlamp Redirect URL | `string` | n/a | yes |
| client\_hl\_role\_admin | Admin Headlamp role | `string` | n/a | yes |
| client\_hl\_vault\_client\_path | KV secret path to Headlamp client in Vault. | `string` | n/a | yes |
| client\_id\_key | Client Id key use to store the Client Id | `string` | n/a | yes |
| client\_lc\_client\_id | The Client ID for Lobechat, referenced in the URI during authentication and in issued tokens. | `string` | n/a | yes |
| client\_lc\_description | The description of Lobechat client in the GUI. | `string` | n/a | yes |
| client\_lc\_name | The display name of Lobechat client in the GUI. | `string` | n/a | yes |
| client\_lc\_redirect\_urls | Lobechat Redirect URLs | `list(string)` | n/a | yes |
| client\_lc\_vault\_client\_path | KV secret path to Lobechat client in Vault. | `string` | n/a | yes |
| client\_lg\_client\_id | The Client ID for LangFlow, referenced in the URI during authentication and in issued tokens. | `string` | n/a | yes |
| client\_lg\_description | The description of LangFlow client in the GUI. | `string` | n/a | yes |
| client\_lg\_name | The display name of LangFlow client in the GUI. | `string` | n/a | yes |
| client\_lg\_redirect\_urls | LangFlow Redirect URLs | `list(string)` | n/a | yes |
| client\_lg\_vault\_client\_path | KV secret path to LangFlow client in Vault. | `string` | n/a | yes |
| client\_oc\_client\_id | The Client ID for OpenCost client, referenced in the URI during authentication and in issued tokens. | `string` | n/a | yes |
| client\_oc\_description | The description of OpenCost client in the GUI. | `string` | n/a | yes |
| client\_oc\_name | The display name of OpenCost client in the GUI. | `string` | n/a | yes |
| client\_oc\_redirect\_url | Redirect URL for OpenCost | `string` | n/a | yes |
| client\_oc\_role\_admin | Admin OpenCost role | `string` | n/a | yes |
| client\_oc\_vault\_client\_path | KV secret path to OpenCost client in Vault. | `string` | n/a | yes |
| client\_ol\_client\_id | The Client ID for Ollama client, referenced in the URI during authentication and in issued tokens. | `string` | n/a | yes |
| client\_ol\_description | The description of Ollama client in the GUI. | `string` | n/a | yes |
| client\_ol\_name | The display name of Ollama client in the GUI. | `string` | n/a | yes |
| client\_ol\_redirect\_url | Redirect URL for Ollama | `string` | n/a | yes |
| client\_ol\_role\_admin | Admin Ollama role | `string` | n/a | yes |
| client\_ol\_vault\_client\_path | KV secret path to Ollama client in Vault. | `string` | n/a | yes |
| client\_secret\_key | Client Secret key use to store the Client Secret | `string` | n/a | yes |
| cluster\_location | Cluster zone or region. | `string` | n/a | yes |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| data\_gke\_man\_bucket | TF state GCS bucket for GKE management. | `string` | n/a | yes |
| data\_gke\_man\_bucket\_prefix | Folder for the GCS bucket for GKE management. | `string` | n/a | yes |
| data\_keycloak\_bucket | TF state GCS bucket for Keycloak deployment. | `string` | n/a | yes |
| data\_keycloak\_bucket\_prefix | Folder for the GCS bucket for Keycloak deployment. | `string` | n/a | yes |
| data\_vault\_bucket | TF state GCS bucket for Vault deployment. | `string` | n/a | yes |
| data\_vault\_bucket\_prefix | Folder for the GCS bucket for Vault deployment. | `string` | n/a | yes |
| data\_vault\_config\_bucket | TF state GCS bucket for Vault configuration. | `string` | n/a | yes |
| data\_vault\_config\_bucket\_prefix | Folder for the GCS bucket for Vault configuration. | `string` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| group\_ops\_name | Name of Ops group | `string` | n/a | yes |
| hosted\_domain | Domain that Google will only list accounts for. | `string` | n/a | yes |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| langflow\_admin\_user\_password | LangFlow admin user password | `string` | n/a | yes |
| langflow\_admin\_users | List of admin user emails who will have the LangFlow admin role | `list(string)` | n/a | yes |
| langflow\_admin\_users\_username | LangFlow admin user username | `string` | n/a | yes |
| langflow\_regular\_user\_password | LangFlow regular user password | `string` | n/a | yes |
| langflow\_regular\_users\_username | LangFlow regular user username | `string` | n/a | yes |
| langflow\_superuser\_role | LangFlow superuser role name | `string` | n/a | yes |
| lobe\_chat\_admin\_user\_password | Password for Lobe chat assistant admin user. | `string` | n/a | yes |
| lobe\_chat\_admin\_users | List of admin user emails who will have the kubert-assistant-admin role | `list(string)` | n/a | yes |
| lobe\_chat\_roles | Keycloak role names for Lobe chat | <pre>object({<br>    kubert_assistant_opencost      = string<br>    kubert_assistant_popeye        = string<br>    kubert_assistant_helm_view     = string<br>    kubert_assistant_kubectl_view  = string<br>    kubert_assistant_helm_admin    = string<br>    kubert_assistant_kubectl_admin = string<br>    kubert_assistant_admin         = string<br>    kubert_assistant_view          = string<br>    kubert_assistant_sql_server_view = string<br>    kubert_assistant_sql_server_admin  = string<br>  })</pre> | n/a | yes |
| lobe\_chat\_view\_user\_password | Password for Lobe chat assistant view user. | `string` | n/a | yes |
| lobe\_chat\_view\_users | List of view only user emails who will have the kubert-assistant-admin role | `list(string)` | n/a | yes |
| ops\_users | List of Ops usernames | `list(string)` | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |
| realm\_ops | Name of Ops realm | `string` | n/a | yes |
| realm\_ops\_access\_token\_lifespan | The amount of time an access token can be used before it expires. | `string` | n/a | yes |
| realm\_ops\_access\_token\_lifespan\_for\_implicit\_flow | The amount of time an access token issued with the OpenID Connect Implicit Flow can be used before it expires. | `string` | n/a | yes |
| realm\_ops\_display\_name | Realm Ops name of the realm that is shown when logging into admin console. | `string` | n/a | yes |
| realm\_ops\_display\_name\_html | Realm Ops name of the realm that is rendered as HTML when logging into admin console. | `string` | n/a | yes |
| realm\_ops\_sso\_session\_idle\_timeout | The amount of time a session can be idle before it expires. | `string` | n/a | yes |
| realm\_ops\_sso\_session\_max\_lifespan | The maximum amount of time before a session expires regardless of activity. | `string` | n/a | yes |
| region | Project default region. | `string` | n/a | yes |
| role\_ops\_description | Description of Ops role | `string` | n/a | yes |
| role\_ops\_name | Name of Ops role | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| client\_alertmanager\_client\_id | AM Client ID |
| client\_alertmanager\_role\_admin | AM Client Admin role |
| client\_alertmanager\_vault\_kv\_path | Alertmanager Vault KV path to credentials |
| client\_grafana\_role\_admin | Grafana Admin role name |
| client\_grafana\_role\_editor | Grafana Editor role name |
| client\_grafana\_role\_viewer | Grafana Viewer role name |
| client\_grafana\_token\_role\_claim\_name | Grafana JSON JWT field for roles. |
| client\_grafana\_vault\_kv\_path | Grafana Vault KV path to credentials |
| client\_langflow\_client\_id | LangFlow Client ID |
| client\_langflow\_role\_admin | LangFlow Superuser Role |
| client\_langflow\_vault\_kv\_path | LangFlow Vault KV path to credentials |
| client\_lobechat\_client\_id | Lobechat Client ID |
| client\_lobechat\_vault\_kv\_path | Lobechat Vault KV path to credentials |
| client\_ollama\_client\_id | Ollama Client ID |
| client\_ollama\_role\_admin | Ollama Client Admin role |
| client\_ollama\_vault\_kv\_path | Ollama Vault KV path to credentials |
| client\_opencost\_client\_id | OpenCost Client ID |
| client\_opencost\_role\_admin | OpenCost Client Admin role |
| client\_opencost\_vault\_kv\_path | OpenCost Vault KV path to credentials |
| kc\_client\_client\_id\_key | Keycloak client's client Id key |
| kc\_client\_client\_secret\_key | Keycloak client's client secret key |
| keycloak\_ops\_realm | Keycloak Ops realm name |
| kubert\_assistant\_admin\_role | Name of the Lobe Chat kubert-assistant-admin role |
| kubert\_assistant\_helm\_admin\_role | Name of the Lobe Chat kubert-assistant-helm-admin role |
| kubert\_assistant\_helm\_view\_role | Name of the Lobe Chat kubert-assistant-helm-view role |
| kubert\_assistant\_kubectl\_admin\_role | Name of the Lobe Chat kubert-assistant-kubectl-admin role |
| kubert\_assistant\_kubectl\_view\_role | Name of the Lobe Chat kubert-assistant-kubectl-view role |
| kubert\_assistant\_opencost\_role | Name of the Lobe Chat kubert-assistant-opencost role |
| kubert\_assistant\_popeye\_role | Name of the Lobe Chat kubert-assistant-popeye role |
| kubert\_assistant\_sql\_server\_admin\_role | Name of the Lobe Chat kubert assistant SQL Server admin role |
| kubert\_assistant\_sql\_server\_view\_role | Name of the Lobe Chat kubert assistant SQL Server view role |
| kubert\_assistant\_view\_role | Name of the Lobe Chat kubert-assistant-view role |
| langflow\_test\_admin\_user\_password | LangFlow test admin user password |
| langflow\_test\_admin\_user\_username | LangFlow admin user username |
| langflow\_test\_regular\_user\_password | LangFlow test regular user password |
| langflow\_test\_regular\_user\_username | LangFlow regular user username |
| trusted\_domain | Keycloak domain trusted for Google provider. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
