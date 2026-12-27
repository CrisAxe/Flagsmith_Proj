namespace = "flagsmith"

db_storage = "1Gi"
db_resources = {
  requests = { cpu = "100m", memory = "256Mi" }
  limits   = { cpu = "500m", memory = "512Mi" }
}

api_replicas = 1
api_resources = {
  requests = { cpu = "100m", memory = "384Mi" }
  limits   = { cpu = "1", memory = "1Gi" }
}

frontend_replicas = 1
frontend_resources = {
  requests = { cpu = "50m", memory = "128Mi" }
  limits   = { cpu = "500m", memory = "384Mi" }
}