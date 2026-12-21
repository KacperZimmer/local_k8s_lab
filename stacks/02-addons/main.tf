module "addons" {
  source = "../../modules/addons"

  argocd_release_name    = var.argocd_release_name
  argocd_namespace       = var.argocd_namespace
  argocd_chart_version   = var.argocd_chart_version
  argocd_service_type    = var.argocd_service_type
  argocd_ingress_enabled = var.argocd_ingress_enabled
}
