terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0" # compatible on macOS
    }
  }
  required_version = ">= 1.1.0"
}

provider "docker" {}

# Create a shared custom bridge network
resource "docker_network" "labnet" {
  name   = "labnet"
  driver = "bridge"

  ipam_config {
    subnet  = "172.25.0.0/16"
    gateway = "172.25.0.1"
  }
}

# Pull the Ubuntu image from Docker Hub
resource "docker_image" "ubuntu" {
  name = "ubuntu:22.04"
}

# Define your two container "VMs"
locals {
  containers = {
    "4IT-1" = {
      ip   = "172.25.0.11"
      port = 8081
    }
    "4IT-2" = {
      ip   = "172.25.0.12"
      port = 8082
    }
  }
}

# Create both containers dynamically using for_each
resource "docker_container" "nodes" {
  for_each = local.containers

  name     = each.key
  image    = docker_image.ubuntu.name
  must_run = true
  command  = ["sleep", "infinity"]

  # Attach to the shared labnet network
  networks_advanced {
    name         = docker_network.labnet.name
    ipv4_address = each.value.ip
  }

  # Map container port 80 to unique host ports
  ports {
    internal = 80
    external = each.value.port
  }
}

