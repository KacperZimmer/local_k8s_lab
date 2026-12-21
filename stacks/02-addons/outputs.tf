output "argocd_release_name" {
  description = "Helm release name for Argo CD"
  value       = module.addons.argocd_release_name
}

output "argocd_namespace" {
  description = "Kubernetes namespace where Argo CD is installed"
  value       = module.addons.argocd_namespace
}

output "argocd_status" {
  description = "Status of the Argo CD Helm release"
  value       = module.addons.argocd_status
}
