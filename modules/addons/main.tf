resource "helm_release" "argocd" {
  name             = var.argocd_release_name
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.argocd_chart_version
  namespace        = var.argocd_namespace
  create_namespace = true

  set = [
    {
      name  = "server.service.type"
      value = var.argocd_service_type
    },
    {
      name  = "server.ingress.enabled"
      value = tostring(var.argocd_ingress_enabled)
    }
  ]
}
