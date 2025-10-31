output "container_ips" {
  description = "IP addresses of all containers"
  value = {
    for name, container in docker_container.nodes :
    name => one(container.networks_advanced).ipv4_address
  }
}

output "container_ports" {
  description = "Host ports mapped for each container"
  value = {
    for name, container in docker_container.nodes :
    name => one(container.ports).external
  }
}

