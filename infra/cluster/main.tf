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


# Moves the early system Pods onto the Calico network
resource "null_resource" "fix_pod_network" {
  triggers = {
    # Changes when a new cluster is created
    cluster = nonsensitive(sha1(minikube_cluster.this.client_certificate))
  }

  provisioner "local-exec" {
    command = "bash ${path.module}/../../scripts/fix-pod-network.sh ${minikube_cluster.this.cluster_name}"
  }
}