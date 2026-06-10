variable "cluster_name" {
  description = "Name of the kind cluster"
  type        = string
  default     = "gitops-cluster"
}

variable "argocd_version" {
  description = "ArgoCD Helm chart version"
  type        = string
  default     = "7.3.4"
}
