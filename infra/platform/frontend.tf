# Settings the frontend server reads when it starts
resource "kubernetes_config_map_v1" "frontend" {
  metadata {
    name      = "frontend-config"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }
  data = {
    # Address the browser uses to call the API
    FLAGSMITH_API_URL = "http://${local.public_address}/api/v1/"
    # The Gateway uses plain HTTP
    USE_SECURE_COOKIES = "false"
  }
}

resource "kubernetes_deployment_v1" "frontend" {
  metadata {
    name      = "frontend"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }
  spec {
    replicas = var.frontend_replicas
    selector {
      match_labels = { app = "frontend" }
    }
    template {
      metadata {
        labels = { app = "frontend" }
        # Restarts the Pods when the settings change
        annotations = {
          "checksum/config" = sha1(jsonencode(kubernetes_config_map_v1.frontend.data))
        }
      }
      spec {
        container {
          name              = "frontend"
          image             = docker_image.frontend.name
          image_pull_policy = "Never"

          env_from {
            config_map_ref {
              name = kubernetes_config_map_v1.frontend.metadata[0].name
            }
          }
          port {
            container_port = 8080
          }
          resources {
            requests = var.frontend_resources.requests
            limits   = var.frontend_resources.limits
          }
          security_context {
            run_as_non_root            = true
            allow_privilege_escalation = false
          }
          readiness_probe {
            http_get {
              path = "/health"
              port = 8080
            }
            period_seconds  = 10
            timeout_seconds = 5
          }
          liveness_probe {
            http_get {
              path = "/health"
              port = 8080
            }
            initial_delay_seconds = 15
            period_seconds        = 20
            timeout_seconds       = 5
          }
        }
      }
    }
  }
  depends_on = [null_resource.load_frontend]
}

resource "kubernetes_service_v1" "frontend" {
  metadata {
    name      = "frontend"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }
  spec {
    selector = { app = "frontend" }
    port {
      port        = 8080
      target_port = 8080
    }
  }
}