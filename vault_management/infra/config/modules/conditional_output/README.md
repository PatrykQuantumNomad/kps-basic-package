<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| vault\_database\_sso\_keycloak\_static\_role\_path\_rest | Database Keycloak static role REST path. | `string` | n/a | yes |
| vault\_database\_sso\_metrics\_static\_role\_path\_rest | Database Metrics static role REST path. | `string` | n/a | yes |
| vault\_pki\_database\_sso\_issuer\_role\_path\_rest | PKI database SSO intermediate certificate issuer role REST path. | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| vault\_database\_sso\_keycloak\_static\_role\_path | Database Keycloak static role REST path. |
| vault\_database\_sso\_metrics\_static\_role\_path | Database Metrics static role REST path. |
| vault\_pki\_database\_sso\_issuer\_role\_path | PKI database SSO intermediate certificate issuer role REST path. |

<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->