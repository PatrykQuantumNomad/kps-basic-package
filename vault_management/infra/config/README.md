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
| data\_gke\_man\_bucket | TF state GCS bucket for GKE management. | `string` | n/a | yes |
| data\_gke\_man\_bucket\_prefix | Folder for the GCS bucket for GKE management. | `string` | n/a | yes |
| data\_vault\_bucket | TF state GCS bucket for Vault deployment. | `string` | n/a | yes |
| data\_vault\_bucket\_prefix | Folder for the GCS bucket for Vault deployment. | `string` | n/a | yes |
| environment | The deployment environment. | `string` | n/a | yes |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| kube\_auth\_token\_ttl | Time to live for Kube auth token in seconds. | `number` | n/a | yes |
| kube\_vault\_auth\_role\_name | Generic Vault kubernetes auth role name | `string` | n/a | yes |
| kv\_2\_path | Key/Value 2 path | `string` | n/a | yes |
| pki\_linkerd\_int\_cert\_role | Backend role name for PKI intermediate cert. | `string` | n/a | yes |
| pki\_linkerd\_int\_max\_ttl\_seconds | Intermediate PKI max time to live in seconds. | `number` | n/a | yes |
| pki\_linkerd\_int\_ttl\_seconds | Intermediate PKI time to live in seconds. | `number` | n/a | yes |
| pki\_linkerd\_key\_bits | Specifies the number of bits to use. This must be changed to a valid value if the key\_type is ec, e.g., 224, 256, 384 or 521. | `string` | n/a | yes |
| pki\_linkerd\_key\_type | Specifies the desired key type; must be rsa, ed25519 or ec. | `string` | n/a | yes |
| pki\_linkerd\_max\_ttl\_seconds | Root PKI max time to live in seconds. | `number` | n/a | yes |
| pki\_linkerd\_private\_key\_format | Specifies the format for marshaling the private key. Defaults to der which will return either base64-encoded DER or PEM-encoded DER, depending on the value of format. The other option is pkcs8 which will return the key marshalled as PEM-encoded PKCS8. | `string` | n/a | yes |
| pki\_linkerd\_root\_cert\_role | Backend role name for PKI root cert. | `string` | n/a | yes |
| pki\_linkerd\_ttl\_seconds | Root PKI time to live in seconds. | `number` | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |
| region | Project default region. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| generic\_kubernetes\_vault\_auth\_role\_name | Name of Vault Kubernetes Auth role. |
| vault\_kubernetes\_path | Vault Kubernetes auth mount path. |
| vault\_kv\_2\_path | Vault Key/Value 2 path. |
| vault\_pki\_linkerd\_intermediate\_role\_path | PKI Linkerd intermediate certificate signed role path. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->