output "falco_namespace" {
  value = kubernetes_namespace.falco.metadata[0].name
}

output "falco_release_status" {
  value = helm_release.falco.status
}
