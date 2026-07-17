# BLOCK 8: module block - reusable kind cluster module
module "kind_cluster" {
  source = "./modules/kind-cluster"

  cluster_name    = var.cluster_name
  worker_count    = var.worker_count
  http_host_port  = var.http_host_port
  https_host_port = var.https_host_port
  kubeconfig_path = local.kubeconfig_path
}

# BLOCK 4: data block - read generated kubeconfig back as a data source
data "local_file" "kubeconfig" {
  filename   = module.kind_cluster.kubeconfig_path
  depends_on = [module.kind_cluster]
}
