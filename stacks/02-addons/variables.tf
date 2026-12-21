variable "aws_region" {
  description = "AWS region where the EKS cluster is deployed"
  type        = string
}

variable "cluster_name" {
  description = "Name of the existing EKS cluster"
  type        = string
}

variable "argocd_release_name" {
  description = "Helm release name for Argo CD"
  type        = string
  default     = "argocd"
}

variable "argocd_namespace" {
  description = "Kubernetes namespace for Argo CD"
  type        = string
  default     = "argocd"
}

variable "argocd_chart_version" {
  description = "Version of the argo-cd Helm chart"
  type        = string
  default     = "10.20.12"
}

variable "argocd_service_type" {
  description = "Kubernetes Service type for the Argo CD server"
  type        = string
  default     = "ClusterIP"
}

variable "argocd_ingress_enabled" {
  description = "Whether to enable Ingress for the Argo CD server"
  type        = bool
  default     = false
}
