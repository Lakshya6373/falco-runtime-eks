resource "kubernetes_namespace" "falco" {
  metadata {
    name = var.falco_namespace
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
}

resource "helm_release" "falco" {
  name       = "falco"
  namespace  = kubernetes_namespace.falco.metadata[0].name
  repository = "https://falcosecurity.github.io/charts"
  chart      = "falco"
  version    = var.falco_chart_version
  wait       = true
  timeout    = 600

  values = [file("${path.module}/values/falco.yaml")]
}

resource "helm_release" "falcosidekick" {
  count      = var.falcosidekick_enabled ? 1 : 0
  name       = "falcosidekick"
  namespace  = kubernetes_namespace.falco.metadata[0].name
  repository = "https://falcosecurity.github.io/charts"
  chart      = "falcosidekick"
  version    = "0.7.17"
  wait       = true
  timeout    = 300

  set {
    name  = "config.prometheus.extralabels"
    value = "source:falco"
  }

  depends_on = [helm_release.falco]
}
