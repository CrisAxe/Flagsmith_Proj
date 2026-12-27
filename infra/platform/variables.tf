variable "namespace" {
  description = "Namespace for the application."
  type        = string
}

variable "envoy_gateway_version" {
  description = "Version of the Envoy Gateway Helm chart."
  type        = string
  default     = "v1.9.3"
}