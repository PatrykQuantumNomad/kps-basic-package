<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cert\_subject | Certificate subject | <pre>object({<br>    organizations = list(string)<br>    organizationalUnits = list(string)<br>  })</pre> | n/a | yes |
| chart\_release\_name | Helm chart release name | `string` | n/a | yes |
| chart\_version | Helm chart version to deploy. | `string` | n/a | yes |
| cluster\_location | Cluster zone or region. | `string` | n/a | yes |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| configure\_langflow\_database | Flag to control the Langflow database configuration. | `bool` | `false` | no |
| configure\_sso\_database | Flag to control the SSO database configuration. | `bool` | `false` | no |
| data\_atlantis\_bucket | The GCS bucket where the Atlantis configuration is stored. | `string` | n/a | yes |
| data\_atlantis\_bucket\_prefix | The GCS bucket prefix where the Atlantis configuration is stored. | `string` | n/a | yes |
| data\_certs\_bucket | The GCS bucket where the Certs configuration is stored. | `string` | n/a | yes |
| data\_certs\_bucket\_prefix | The GCS bucket prefix where the Certs configuration is stored. | `string` | n/a | yes |
| data\_external\_secret\_management\_bucket | The GCS bucket where the External Secret management configuration is stored. | `string` | n/a | yes |
| data\_external\_secret\_management\_bucket\_prefix | The GCS bucket prefix where the External Secret management configuration is stored. | `string` | n/a | yes |
| data\_gke\_man\_bucket | TF state GCS bucket for GKE management | `string` | n/a | yes |
| data\_gke\_man\_bucket\_prefix | Folder for the GCS bucket for GKE management | `string` | n/a | yes |
| data\_ingress\_bucket | The GCS bucket where the Ingress configuration is stored. | `string` | n/a | yes |
| data\_ingress\_bucket\_prefix | The GCS bucket prefix where the Ingress configuration is stored. | `string` | n/a | yes |
| data\_kms\_bucket | The GCS bucket where the KMS configuration is stored. | `string` | n/a | yes |
| data\_kms\_bucket\_prefix | The GCS bucket prefix where the KMS configuration is stored. | `string` | n/a | yes |
| data\_prom\_stack\_bucket | TF state GCS bucket for Prom Stack deployment. | `string` | n/a | yes |
| data\_prom\_stack\_bucket\_prefix | Folder for the GCS bucket for Prom Stack deployment. | `string` | n/a | yes |
| data\_vpc\_bucket | The GCS bucket where the VPC configuration is stored. | `string` | n/a | yes |
| data\_vpc\_bucket\_prefix | The GCS bucket prefix where the VPC configuration is stored. | `string` | n/a | yes |
| database\_langflow\_volume\_mount\_path | Volume mount path for database Langflow secret. | `string` | n/a | yes |
| database\_sso\_volume\_mount\_path | Volume mount path for database SSO secret. | `string` | n/a | yes |
| enable\_metrics | Flag to metrics resource creation | `bool` | `false` | no |
| environment | The deployment environment. | `string` | n/a | yes |
| fullname\_override | Name used to overrid the consul kube asset names. | `string` | n/a | yes |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| injector\_resources | Compute Resources required by the container. CPU/RAM requests/limits | <pre>object({<br>    requests = object({<br>      cpu    = string<br>      memory = string<br>    })<br>    limits = object({<br>      cpu    = string<br>      memory = string<br>    })<br>  })</pre> | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |
| prometheus\_retention\_time | Specifies the amount of time that Prometheus metrics are retained in memory. | `string` | n/a | yes |
| region | Project default region. | `string` | n/a | yes |
| server\_resources | Compute Resources required by the container. CPU/RAM requests/limits | <pre>object({<br>    requests = object({<br>      cpu    = string<br>      memory = string<br>    })<br>    limits = object({<br>      cpu    = string<br>      memory = string<br>    })<br>  })</pre> | n/a | yes |
| vault\_cert\_namespace\_label\_selector | Label key/value to used for Namespaces and Namespace selectors to allow replication of Vault certs. | <pre>object({<br>    key   = string<br>    value = string<br>  })</pre> | n/a | yes |
| vault\_client\_cert\_duration | Vault client cert duration before it expires. | `string` | n/a | yes |
| vault\_client\_cert\_name | Name of the Vault client cert. | `string` | n/a | yes |
| vault\_client\_cert\_renew\_before | When to renew the Vault client cert before duration elapses. | `string` | n/a | yes |
| vault\_client\_cert\_secret\_name | Name of the Valut client cert secret name. | `string` | n/a | yes |
| vault\_data\_mount\_path | Mounth path on Vault server to the data dir. | `string` | n/a | yes |
| vault\_injector\_cert\_duration | Vault injector cert duration before it expires. | `string` | n/a | yes |
| vault\_injector\_cert\_name | Name of the Vault injector cert. | `string` | n/a | yes |
| vault\_injector\_cert\_renew\_before | When to renew the Vault server cert before duration elapses. | `string` | n/a | yes |
| vault\_injector\_cert\_secret\_name | Name of the Valut injector cert secret name. | `string` | n/a | yes |
| vault\_injector\_namespace\_label\_selector | Label key/value to used for Namespaces and Namespace selectors to allow injection of Cert Manager cert. | <pre>object({<br>    key   = string<br>    value = string<br>  })</pre> | n/a | yes |
| vault\_root\_token\_secret\_name | Name of the secret in secert manager that stores the root token for Vault. | `string` | n/a | yes |
| vault\_server\_cert\_duration | Vault server cert duration before it expires. | `string` | n/a | yes |
| vault\_server\_cert\_name | Name of the Vault server cert. | `string` | n/a | yes |
| vault\_server\_cert\_renew\_before | When to renew the Vault server cert before duration elapses. | `string` | n/a | yes |
| vault\_server\_cert\_secret\_name | Name of the Valut server cert secret name. | `string` | n/a | yes |
| vault\_service\_account\_name | Name of the SA used to unseal Vault | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| vault\_active\_domain | Vault domain for the active service in the cluster |
| vault\_cert\_namespace\_label\_selector\_key | Namespace label key used to replicate the Vault client certificate |
| vault\_cert\_namespace\_label\_selector\_value | Namespace label value used to replicate the Vault client certificate |
| vault\_client\_tls\_secret\_name | Vault Client TLS secret name. |
| vault\_domain | Vault domain in the cluster |
| vault\_injector\_namespace\_label\_selector\_key | Namespace lable key to allow Vault injector. |
| vault\_injector\_namespace\_label\_selector\_value | Namespace lable value to allow Vault injector. |
| vault\_internal\_ingress\_url | Vault URL for the internal load balancer. |
| vault\_mount\_path\_database\_langflow\_secret | Mount path for the database Langflow secret. |
| vault\_mount\_path\_database\_sso\_secret | Mount path for the database SSO secret. |
| vault\_root\_token\_secret\_name | Name of the secret in secert manager that stores the root token for Vault. |
| vault\_target | Vault URL in the cluster without HTTP schema |
| vault\_target\_active | Vault Active URL in the cluster without HTTP schema |
| vault\_url | Vault URL in the cluster |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->