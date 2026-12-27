namespace = "flagsmith"

db_storage = "2Gi"
db_resources = {
  requests = { cpu = "250m", memory = "512Mi" }
  limits   = { cpu = "1", memory = "1Gi" }
}