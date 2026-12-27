output "cluster_name" {
  description = "Name of the minikube profile."
  value       = minikube_cluster.this.cluster_name
}

output "host" {
  description = "Address of the cluster API server."
  value       = minikube_cluster.this.host
}

output "client_certificate" {
  description = "Client certificate for the cluster."
  value       = minikube_cluster.this.client_certificate
  sensitive   = true
}

output "client_key" {
  description = "Client key for the cluster."
  value       = minikube_cluster.this.client_key
  sensitive   = true
}

output "cluster_ca_certificate" {
  description = "Certificate authority of the cluster."
  value       = minikube_cluster.this.cluster_ca_certificate
  sensitive   = true
}