locals {
  public_address = "${var.public_host}:${var.public_port}"
}

# API settings that are not secret
resource "kubernetes_config_map_v1" "api" {
  metadata {
    name      = "api-config"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }
  data = {
    DJANGO_ALLOWED_HOSTS       = join(",", distinct([var.public_host, "localhost"]))
    FLAGSMITH_DOMAIN           = local.public_address
    FLAGSMITH_FRONTEND_URL     = "http://${local.public_address}"
    CORS_ORIGIN_ALLOW_ALL      = "false"
    CORS_ALLOWED_ORIGINS       = "http://${local.public_address}"
    ENVIRONMENT                = "production"
    USE_POSTGRES_FOR_ANALYTICS = "true"
    TASK_RUN_METHOD            = "SEPARATE_THREAD"
  }
}

# Runs the database migrations once for each new API image
resource "kubernetes_job_v1" "migrate" {
  metadata {
    name      = "api-migrate-${local.api_tag}"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }
  spec {
    backoff_limit = 4
    template {
      metadata {
        labels = { app = "api-migrate" }
      }
      spec {
        restart_policy = "Never"
        container {
          name              = "migrate"
          image             = docker_image.api.name
          image_pull_policy = "Never"
          args              = ["migrate"]

          env_from {
            config_map_ref {
              name = kubernetes_config_map_v1.api.metadata[0].name
            }
          }
          env_from {
            secret_ref {
              name = kubernetes_secret_v1.api.metadata[0].name
            }
          }
          resources {
            requests = var.api_resources.requests
            limits   = var.api_resources.limits
          }
          security_context {
            run_as_non_root            = true
            allow_privilege_escalation = false
          }
        }
      }
    }
  }
  wait_for_completion = true
  timeouts {
    create = "10m"
  }
  depends_on = [kubernetes_stateful_set_v1.db, null_resource.load_api]
}

resource "kubernetes_deployment_v1" "api" {
  metadata {
    name      = "api"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }
  spec {
    replicas = var.api_replicas
    selector {
      match_labels = { app = "api" }
    }
    template {
      metadata {
        labels = { app = "api" }
        # Restarts the Pods when the settings change
        annotations = {
          "checksum/config" = sha1(jsonencode(kubernetes_config_map_v1.api.data))
        }
      }
      spec {
        container {
          name              = "api"
          image             = docker_image.api.name
          image_pull_policy = "Never"

          env_from {
            config_map_ref {
              name = kubernetes_config_map_v1.api.metadata[0].name
            }
          }
          env_from {
            secret_ref {
              name = kubernetes_secret_v1.api.metadata[0].name
            }
          }
          port {
            container_port = 8000
          }
          resources {
            requests = var.api_resources.requests
            limits   = var.api_resources.limits
          }
          security_context {
            run_as_non_root            = true
            allow_privilege_escalation = false
          }
          # Gives a slow first start up to 150 seconds
          startup_probe {
            http_get {
              path = "/health/liveness/"
              port = 8000
              http_header {
                name  = "Host"
                value = "localhost"
              }
            }
            period_seconds    = 5
            timeout_seconds   = 5
            failure_threshold = 30
          }
          readiness_probe {
            http_get {
              path = "/health/liveness/"
              port = 8000
              http_header {
                name  = "Host"
                value = "localhost"
              }
            }
            period_seconds  = 10
            timeout_seconds = 5
          }
          liveness_probe {
            http_get {
              path = "/health/liveness/"
              port = 8000
              http_header {
                name  = "Host"
                value = "localhost"
              }
            }
            period_seconds  = 20
            timeout_seconds = 5
          }
        }
      }
    }
  }
  # The API starts only after the migrations finish
  depends_on = [kubernetes_job_v1.migrate]
}

resource "kubernetes_service_v1" "api" {
  metadata {
    name      = "api"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }
  spec {
    selector = { app = "api" }
    port {
      port        = 8000
      target_port = 8000
    }
  }
}