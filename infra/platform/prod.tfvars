namespace = "flagsmith"

db_storage = "2Gi"
db_resources = {
  requests = { cpu = "250m", memory = "512Mi" }
  limits   = { cpu = "1", memory = "1Gi" }
}

api_replicas = 2
api_resources = {
  requests = { cpu = "250m", memory = "512Mi" }
  limits   = { cpu = "1500m", memory = "1536Mi" }
}

frontend_replicas = 2
frontend_resources = {
  requests = { cpu = "100m", memory = "256Mi" }
  limits   = { cpu = "1", memory = "512Mi" }
}