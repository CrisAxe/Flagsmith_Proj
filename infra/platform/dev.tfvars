namespace = "flagsmith"

db_storage = "1Gi"
db_resources = {
  requests = { cpu = "100m", memory = "256Mi" }
  limits   = { cpu = "500m", memory = "512Mi" }
}