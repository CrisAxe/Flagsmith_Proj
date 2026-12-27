variable "namespace" {
  description = "Namespace for the application."
  type        = string
}

variable "envoy_gateway_version" {
  description = "Version of the Envoy Gateway Helm chart."
  type        = string
  default     = "v1.9.3"
}


variable "postgres_image" {
  description = "Official PostgreSQL image."
  type        = string
  default     = "postgres:16-alpine"
}

variable "postgres_user" {
  description = "Database user."
  type        = string
  default     = "flagsmith"
}

variable "postgres_db" {
  description = "Database name."
  type        = string
  default     = "flagsmith"
}

variable "db_storage" {
  description = "Size of the database disk."
  type        = string
}

variable "db_resources" {
  description = "CPU and memory of the database."
  type = object({
    requests = map(string)
    limits   = map(string)
  })
}

variable "postgres_password" {
  description = "Database password, letters and numbers only."
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[A-Za-z0-9]+$", var.postgres_password))
    error_message = "Use only letters and numbers, because it goes inside a URL."
  }
}

variable "django_secret_key" {
  description = "Key Django uses to sign sessions."
  type        = string
  sensitive   = true
}


variable "public_host" {
  description = "Host name the browser uses to reach the Gateway."
  type        = string
  default     = "localhost"
}

variable "public_port" {
  description = "Port the browser uses to reach the Gateway."
  type        = number
  default     = 8080
}

variable "api_replicas" {
  description = "Number of API Pods."
  type        = number
}

variable "api_resources" {
  description = "CPU and memory of the API."
  type = object({
    requests = map(string)
    limits   = map(string)
  })
}


variable "frontend_replicas" {
  description = "Number of frontend Pods."
  type        = number
}

variable "frontend_resources" {
  description = "CPU and memory of the frontend."
  type = object({
    requests = map(string)
    limits   = map(string)
  })
}