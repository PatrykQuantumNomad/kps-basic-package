<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| chart\_release\_name\_control\_plane | Helm chart release name control plane. | `string` | n/a | yes |
| chart\_release\_name\_crd | Helm chart release name CRDs | `string` | n/a | yes |
| chart\_version\_control\_plane | Helm chart version to deploy control plane. | `string` | n/a | yes |
| chart\_version\_crd | Helm chart version to deploy CRDs. | `string` | n/a | yes |
| cluster\_location | Cluster zone or region. | `string` | n/a | yes |
| cluster\_name | Cluster name. | `string` | n/a | yes |
| cp\_replicas | Replicas of the control plane pods. | `number` | n/a | yes |
| data\_gke\_man\_bucket | TF state GCS bucket for GKE management | `string` | n/a | yes |
| data\_gke\_man\_bucket\_prefix | Folder for the GCS bucket for GKE management | `string` | n/a | yes |
| data\_prom\_stack\_bucket | TF state GCS bucket for Prom Stack deployment. | `string` | n/a | yes |
| data\_prom\_stack\_bucket\_prefix | Folder for the GCS bucket for Prom Stack deployment. | `string` | n/a | yes |
| destination\_resources | Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits | <pre>object({<br>    cpu = object({<br>      limit   = string<br>      request = string<br>    })<br>    memory = object({<br>      limit   = string<br>      request = string<br>    })<br>    ephemeral-storage = object({<br>      limit   = string<br>      request = string<br>    })<br>  })</pre> | n/a | yes |
| enable\_metrics | Flag to metrics resource creation | `bool` | `false` | no |
| environment | The deployment environment. | `string` | n/a | yes |
| heartbeat\_resources | Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits | <pre>object({<br>    cpu = object({<br>      limit   = string<br>      request = string<br>    })<br>    memory = object({<br>      limit   = string<br>      request = string<br>    })<br>    ephemeral-storage = object({<br>      limit   = string<br>      request = string<br>    })<br>  })</pre> | n/a | yes |
| identity\_resources | Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits | <pre>object({<br>    cpu = object({<br>      limit   = string<br>      request = string<br>    })<br>    memory = object({<br>      limit   = string<br>      request = string<br>    })<br>    ephemeral-storage = object({<br>      limit   = string<br>      request = string<br>    })<br>  })</pre> | n/a | yes |
| impersonate\_account | The service account that TF used for Google provider. | `string` | n/a | yes |
| policy\_controller\_resources | Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits | <pre>object({<br>    cpu = object({<br>      limit   = string<br>      request = string<br>    })<br>    memory = object({<br>      limit   = string<br>      request = string<br>    })<br>    ephemeral-storage = object({<br>      limit   = string<br>      request = string<br>    })<br>  })</pre> | n/a | yes |
| project\_id | Project ID. | `string` | n/a | yes |
| proxy\_init\_resources | Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits | <pre>object({<br>    cpu = object({<br>      limit   = string<br>      request = string<br>    })<br>    memory = object({<br>      limit   = string<br>      request = string<br>    })<br>    ephemeral-storage = object({<br>      limit   = string<br>      request = string<br>    })<br>  })</pre> | n/a | yes |
| proxy\_injector\_resources | Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits | <pre>object({<br>    cpu = object({<br>      limit   = string<br>      request = string<br>    })<br>    memory = object({<br>      limit   = string<br>      request = string<br>    })<br>    ephemeral-storage = object({<br>      limit   = string<br>      request = string<br>    })<br>  })</pre> | n/a | yes |
| proxy\_resources | Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits | <pre>object({<br>    cpu = object({<br>      limit   = string<br>      request = string<br>    })<br>    memory = object({<br>      limit   = string<br>      request = string<br>    })<br>    ephemeral-storage = object({<br>      limit   = string<br>      request = string<br>    })<br>  })</pre> | n/a | yes |
| sp\_validator\_resources | Compute Resources required by the container. CPU/RAM/ephemeral-storage requests/limits | <pre>object({<br>    cpu = object({<br>      limit   = string<br>      request = string<br>    })<br>    memory = object({<br>      limit   = string<br>      request = string<br>    })<br>    ephemeral-storage = object({<br>      limit   = string<br>      request = string<br>    })<br>  })</pre> | n/a | yes |

## Outputs

No outputs.

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->