# BLOCK 7: locals block
locals {
  env = "dev"
  common_labels = {
    project     = "online-shop"
    managed_by  = "terraform"
    environment = local.env
  }
  kubeconfig_path = "${path.module}/kubeconfig-${var.cluster_name}"
}
