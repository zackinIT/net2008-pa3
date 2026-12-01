terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}



resource "docker_network" "pa3_network" {
  name = "pa3-net"
}

resource "docker_volume" "reports" {
  name = "pa3-out"
}


resource "docker_container" "report" {
  name  = "pa3-report"
  image = "debian:bookworm-slim"

  command = ["sleep", "infinity"]


  networks_advanced {
    name = docker_network.pa3_network.name
  }

  volumes {
    volume_name    = docker_volume.reports.name
    container_path = "/out"

  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  ports {
    internal = 80
    external = var.report_port

  }
}

resource "docker_container" "app" {
  name  = "pa3-app"
  image = "net2008-pa3:1.0"

  networks_advanced {
    name = docker_network.pa3_network.name
  }

  volumes {
    host_path      = abspath("${path.module}/../data")
    container_path = "/data"
    read_only      = true
  }

  volumes {
    volume_name    = docker_volume.reports.name
    container_path = "/out"

  }
  command = ["/data/access.log", "/out"]

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  must_run = false




}
