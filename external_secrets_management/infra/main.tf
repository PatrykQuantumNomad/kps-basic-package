/**
 * Main resource for external secrets configuration.
 *
 * Copyright 2024 Translucent Computing Inc.
 */

locals {
  namespace = data.terraform_remote_state.gke_man.outputs.kubert_security_namespace
}
