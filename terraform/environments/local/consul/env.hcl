# Set common variables for the environment.
# This is automatically pulled in in the root terragrunt.hcl configuration to
# feed forward to the child modules.

locals {
  # Terraform Version
  terraform_version = "1.6.3"

  # Provider Version
  helm_version = "2.12.1"

}
