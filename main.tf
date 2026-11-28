terraform {
  required_providers {
    google = {
      source = "hashicorp/google"
    }
  }
}

provider "google" {
  credentials = file(var.credentials_file)
  project     = var.project_id
  region      = var.region
  zone        = var.zone
}

variable "instances" {
  description = "Configuration for each VM"

  type = map(object({
    machine_type = string
    disk_size    = number
    disk_type    = string
    image        = string
    role         = string
  }))

  default = {
    node1 = {
      machine_type = "e2-standard-2"
      disk_size    = 30
      disk_type    = "pd-balanced"
      image        = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      role         = "jenkins"
    }

    node2 = {
      machine_type = "e2-standard-2"
      disk_size    = 30
      disk_type    = "pd-balanced"
      image        = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      role         = "sonarqube"
    }

    node3 = {
      machine_type = "e2-standard-2"
      disk_size    = 30
      disk_type    = "pd-standard"
      image        = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      role         = "nexus"
    }

    node4 = {
      machine_type = "e2-small"
      disk_size    = 20
      disk_type    = "pd-standard"
      image        = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      role         = "traefik"
    }

    node5 = {
      machine_type = "e2-small"
      disk_size    = 20
      disk_type    = "pd-standard"
      image        = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
      role         = "traefik"
    }
  }
}

resource "google_compute_instance" "vms" {
  for_each = var.instances

  name                      = "devops-mini-${each.key}"
  machine_type              = each.value.machine_type
  zone                      = var.zone
  allow_stopping_for_update = true

  boot_disk {
    initialize_params {
      image = each.value.image
      size  = each.value.disk_size
      type  = each.value.disk_type
    }
  }

  network_interface {
    network = var.network

    dynamic "access_config" {
      for_each = each.value.role == "traefik" ? [] : [1]

      content {}
    }
  }

  metadata = {
    "ssh-keys" = "${var.ssh_username}:${trimspace(file(pathexpand(var.ssh_public_key_file)))}"

    "block-project-ssh-keys" = "true"
    "enable-oslogin"         = "FALSE"
  }

  tags = [
    "devops-mini-vm",

    each.value.role == "jenkins" ? "devops-mini-jenkins" : (
      each.value.role == "traefik" ?
      "devops-mini-proxy" :
      "devops-mini-worker"
    )
  ]

  metadata_startup_script = contains(["sonarqube", "nexus"], each.value.role) ? join("\n", [
    "#!/bin/bash",
    "set -e",
    "apt-get update",
    "apt-get install -y nginx",
    "echo '<h1>${each.key}</h1>' > /var/www/html/index.html",
    "systemctl enable --now nginx"
  ]) : null

  labels = {
    environment = "dev"
    managed_by  = "terraform"
    project     = "devops-mini"
  }
}