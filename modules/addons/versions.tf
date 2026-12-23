terraform {
  required_version = ">= 1.5.0"

  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = ">= 3.0.0"
    }
    argocd = {
      source  = "argoproj-labs/argocd"
      version = "7.15.0"
    }
  }
}
