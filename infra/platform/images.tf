provider "docker" {}

locals {
  root    = abspath("${path.module}/../..")
  context = "${local.root}/src"

  # Files that decide what goes into each image
  shared_files = [
    "${local.context}/.dockerignore",
    "${local.context}/.release-please-manifest.json",
  ]

  api_files = concat(local.shared_files, ["${local.root}/api/Dockerfile"],
    [for f in fileset("${local.context}/api", "**") : "${local.context}/api/${f}"]
  )

  frontend_files = concat(local.shared_files, ["${local.root}/frontend/Dockerfile"],
    [for f in fileset("${local.context}/frontend", "**") : "${local.context}/frontend/${f}"]
  )

  # A change in any file gives a new tag
  api_tag      = substr(sha1(join("", [for f in local.api_files : filesha1(f)])), 0, 12)
  frontend_tag = substr(sha1(join("", [for f in local.frontend_files : filesha1(f)])), 0, 12)
}

resource "docker_image" "api" {
  name         = "flagsmith-api:${local.api_tag}"
  keep_locally = true

  build {
    context    = local.context
    dockerfile = "${local.root}/api/Dockerfile"
  }
}

resource "docker_image" "frontend" {
  name         = "flagsmith-frontend:${local.frontend_tag}"
  keep_locally = true

  build {
    context    = local.context
    dockerfile = "${local.root}/frontend/Dockerfile"
  }
}

resource "null_resource" "load_api" {
  triggers = {
    image_id = docker_image.api.image_id
  }

  provisioner "local-exec" {
    command = "bash ${local.root}/scripts/load-image.sh ${local.cluster.cluster_name} ${docker_image.api.name}"
  }
}

resource "null_resource" "load_frontend" {
  triggers = {
    image_id = docker_image.frontend.image_id
  }

  provisioner "local-exec" {
    command = "bash ${local.root}/scripts/load-image.sh ${local.cluster.cluster_name} ${docker_image.frontend.name}"
  }
}