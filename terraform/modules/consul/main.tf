resource "helm_release" "consul" {
  name = var.release_name

  repository = var.repository_url
  chart      = var.chart_name
  namespace  = var.namespace

  values = [
    "${file("values.yaml")}"
  ]
}
