resource "minikube_cluster" "this" {
  cluster_name = "flagsmith-${terraform.workspace}"
  driver       = "docker"
  nodes        = var.nodes
  cpus         = var.cpus
  memory       = var.memory

  # Calico enforces NetworkPolicies
  cni = "calico"

  # Storage for the database; default-storageclass is left out
  addons = ["storage-provisioner-rancher"]
}