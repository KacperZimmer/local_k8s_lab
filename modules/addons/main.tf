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
resource "argocd_application" "prometheus" {
  metadata {
    name      = "prometheus"
    namespace = "argocd"
    labels = {
      test = "true"
    }
  }

  spec {
    project = "default"

    destination {
      server    = "https://kubernetes.default.svc"
      namespace = "monitoring"
    }

    source {
      repo_url        = "https://prometheus-community.github.io/helm-charts"
      chart           = "kube-prometheus-stack"
      target_revision = "65.1.0"

      helm {
        release_name = "prometheus"
        values = yamlencode({
          grafana = {
            enabled = true
          }
        })
      }
    }

    sync_policy {
      automated {
        prune     = true
        self_heal = true
      }
      sync_options = [
        "CreateNamespace=true",
        "ServerSideApply=true"
      ]
    }
  }
}

