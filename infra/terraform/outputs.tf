# BLOCK 6: output blocks
output "cluster_name" {
  description = "kind cluster name"
  value       = module.kind_cluster.cluster_name
}

output "kubeconfig_path" {
  description = "Path to kubeconfig for kubectl/ansible"
  value       = module.kind_cluster.kubeconfig_path
}

output "cluster_endpoint" {
  description = "API server endpoint"
  value       = module.kind_cluster.endpoint
  sensitive   = true
}
