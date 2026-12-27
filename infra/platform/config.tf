# Settings that are not secret
resource "kubernetes_config_map_v1" "db" {
  metadata {
    name      = "db-config"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }
  data = {
    POSTGRES_USER = var.postgres_user
    POSTGRES_DB   = var.postgres_db
  }
}

# Credentials for the database
resource "kubernetes_secret_v1" "db" {
  metadata {
    name      = "db-secret"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }
  data = {
    POSTGRES_PASSWORD = var.postgres_password
  }
}

# Credentials for the API
resource "kubernetes_secret_v1" "api" {
  metadata {
    name      = "api-secret"
    namespace = kubernetes_namespace_v1.app.metadata[0].name
  }
  data = {
    DATABASE_URL      = "postgresql://${var.postgres_user}:${var.postgres_password}@db:5432/${var.postgres_db}"
    DJANGO_SECRET_KEY = var.django_secret_key
  }
}
