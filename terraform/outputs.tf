output "cluster_name" {
  description = "Name of the provisioned kind cluster"
  value       = kind_cluster.main.name
}

output "kubeconfig_path" {
  description = "Path to the kubeconfig file for the cluster"
  value       = kind_cluster.main.kubeconfig_path
}

output "argocd_namespace" {
  description = "Namespace where ArgoCD is installed"
  value       = helm_release.argocd.namespace
}
