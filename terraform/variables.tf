variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "devops-lab"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "falco_namespace" {
  description = "Namespace for Falco"
  type        = string
  default     = "falco-system"
}

variable "falco_chart_version" {
  description = "Falco Helm chart version"
  type        = string
  default     = "4.4.0"
}

variable "falcosidekick_enabled" {
  description = "Enable Falcosidekick for alert routing"
  type        = bool
  default     = true
}
