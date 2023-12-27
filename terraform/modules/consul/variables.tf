variable "release_name" {
  description = "Name of the release that will be deployed against kubernetes cluster"
  type        = string
}

variable "repository_url" {
  description = "From where we'll fetch the chart responsible for the deployment"
  type        = string
}

variable "chart_name" {
  description = "Chart name used to be deployed in kubernetes cluster"
  type        = string
}

variable "namespace" {
  description = "Which namespace the release/chart will be deployed"
  type        = string
}

variable "values_path" {
  description = "From where the values.yaml file will be fetched."
  type        = string
}
