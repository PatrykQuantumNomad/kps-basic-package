<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| additional\_annotations | Additional annotations to be merged with the default ones | `map(string)` | `{}` | no |
| init\_containers | List of init containers to run before the main Job container. | <pre>list(object({<br>      name          = string<br>      image         = string<br>      command       = list(string)<br>      args          = list(string)<br>      volume_mounts = list(object({<br>        name      = string<br>        mountPath = string<br>      }))<br>    }))</pre> | `[]` | no |
| job\_args\_additional | The additional args that will be added to the job script name args. | `list(string)` | `[]` | no |
| kube\_job\_image | Docker image to use to execute Kube job. | `string` | n/a | yes |
| name\_prefix | Prefix for resource names to ensure uniqueness. | `string` | n/a | yes |
| namespace | The namespace to deploy the ConfigMap and Job. | `string` | n/a | yes |
| script\_args | Additional script arguments. | `map(string)` | n/a | yes |
| script\_path | Local path to the script template that will be saved in the config map as a bash script. | `string` | n/a | yes |
| use\_linkerd\_await | Whether to use linkerd-await utility to gracefully shutdown the Linkerd proxy. | `bool` | `false` | no |
| vault\_inject\_secrets | List of Vault secrets to inject | `map(string)` | `{}` | no |
| vault\_inject\_templates | List of Vault inject templates | `map(string)` | `{}` | no |
| vault\_kubernetes\_auth\_role | The Vault Kubernetes auth role name used by Vault Agent. | `string` | n/a | yes |
| vault\_tls\_secret\_name | The Vault TLS Kubernetes secret name to be used by Vault Agent. | `string` | n/a | yes |
| vault\_url | The Vault URL to the Vault service deployed in Kubernetes. | `string` | n/a | yes |

## Outputs

No outputs.

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->