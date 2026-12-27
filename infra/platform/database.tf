# Headless Service: gives the database Pod a stable DNS name
resource "kubernetes_service_v1" "db" {
  metadata {
    name      = "db"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }
  spec {
    cluster_ip = "None"
    selector   = { app = "db" }
    port {
      port        = 5432
      target_port = 5432
    }
  }
}

resource "kubernetes_stateful_set_v1" "db" {
  metadata {
    name      = "db"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }
  spec {
    service_name = kubernetes_service_v1.db.metadata[0].name
    replicas     = 1
    selector {
      match_labels = { app = "db" }
    }
    template {
      metadata {
        labels = { app = "db" }
      }
      spec {
        container {
          name  = "postgres"
          image = var.postgres_image

          env_from {
            config_map_ref {
              name = kubernetes_config_map_v1.db.metadata[0].name
            }
          }
          env_from {
            secret_ref {
              name = kubernetes_secret_v1.db.metadata[0].name
            }
          }
          env {
            name  = "PGDATA"
            value = "/var/lib/postgresql/data/pgdata"
          }
          port {
            container_port = 5432
          }
          resources {
            requests = var.db_resources.requests
            limits   = var.db_resources.limits
          }
          # Ready only when PostgreSQL accepts connections
          readiness_probe {
            exec {
              command = ["pg_isready", "-h", "127.0.0.1", "-U", var.postgres_user, "-d", var.postgres_db]
            }
            period_seconds = 5
          }
          # Restart only after a long time without answering
          liveness_probe {
            exec {
              command = ["pg_isready", "-h", "127.0.0.1", "-U", var.postgres_user, "-d", var.postgres_db]
            }
            initial_delay_seconds = 30
            period_seconds        = 10
            failure_threshold     = 6
          }
          volume_mount {
            name       = "data"
            mount_path = "/var/lib/postgresql/data"
          }
        }
      }
    }
    volume_claim_template {
      metadata {
        name = "data"
      }
      spec {
        access_modes = ["ReadWriteOnce"]
        resources {
          requests = { storage = var.db_storage }
        }
      }
    }
  }
}
