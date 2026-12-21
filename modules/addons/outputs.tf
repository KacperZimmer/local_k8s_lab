output "argocd_release_name" {
  description = "Helm release name for Argo CD"
  value       = helm_release.argocd.name
}

output "argocd_namespace" {
  description = "Kubernetes namespace where Argo CD is installed"
  value       = helm_release.argocd.namespace
}

output "argocd_status" {
  description = "Status of the Argo CD Helm release"
  value       = helm_release.argocd.status
}
