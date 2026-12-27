variable "kubernetes_version" {
  description = "Kubernetes version of the cluster."
  type        = string
  default     = "v1.37.2"
}

variable "nodes" {
  description = "Number of nodes in the cluster."
  type        = number
}

variable "cpus" {
  description = "CPUs for each node."
  type        = string
}

variable "memory" {
  description = "Memory for each node, for example 4096mb."
  type        = string
}