terraform {
  required_version = ">= 1.5.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

# ---------- Variables ----------
variable "docker_host" {
  description = "Docker daemon socket. On Docker Desktop for Mac this is usually the default below."
  type        = string
  default     = "unix:///var/run/docker.sock"
}

variable "container_name" {
  description = "Name of the container to create"
  type        = string
  default     = "terraform-nginx"
}

variable "external_port" {
  description = "Port on the host that maps to port 80 in the container"
  type        = number
  default     = 8081
}

variable "app_secret" {
  description = "Example secret passed to the container. Marked sensitive so Terraform hides it in output."
  type        = string
  sensitive   = true
  default     = "demo-secret-change-me"
}

# ---------- Provider ----------
provider "docker" {
  host = var.docker_host
}

# ---------- Resources ----------
# 1) Pull the image
resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = false
}

# 2) Create a container from it.
#    Referencing docker_image.nginx.image_id creates an implicit dependency:
#    Terraform pulls the image first, then creates the container.
resource "docker_container" "web" {
  name  = var.container_name
  image = docker_image.nginx.image_id

  ports {
    internal = 80
    external = var.external_port
  }

  env = [
    "APP_ENV=dev",
    "APP_SECRET=${var.app_secret}",
  ]
}

# ---------- Outputs ----------
output "container_name" {
  value = docker_container.web.name
}

output "container_id" {
  value = docker_container.web.id
}

output "url" {
  value = "http://localhost:${var.external_port}"
}
