resource "google_compute_firewall" "ssh" {
  name      = "devops-mini-allow-ssh"
  network   = var.network
  direction = "INGRESS"
  priority  = 800

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = [var.ssh_cidr]

  target_tags = [
    "devops-mini-vm"
  ]
}

# Internal load balancer -> application nodes
resource "google_compute_firewall" "internal_lb_http" {
  name      = "devops-mini-allow-internal-lb-http"
  network   = var.network
  direction = "INGRESS"
  priority  = 800

  allow {
    protocol = "tcp"
    ports    = ["80", "9000", "8081"]
  }

  source_ranges = [
    google_compute_subnetwork.proxy_only.ip_cidr_range
  ]

  target_tags = [
    "devops-mini-worker"
  ]
}

resource "google_compute_firewall" "deny_other" {
  name      = "devops-mini-deny-other-access"
  network   = var.network
  direction = "INGRESS"
  priority  = 900

  deny {
    protocol = "tcp"

    ports = [
      "22",
      "80",
      "8080",
      "8081",
      "9000",
      "5432"
    ]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["devops-mini-vm"]
}

resource "google_compute_firewall" "lb_http" {
  name      = "devops-mini-allow-lb-http"
  network   = var.network
  direction = "INGRESS"
  priority  = 800

  allow {
    protocol = "tcp"
    ports    = ["80", "9000", "8081"]
  }

  source_ranges = [
    "35.191.0.0/16",
    "130.211.0.0/22"
  ]

  target_tags = ["devops-mini-worker"]
}

resource "google_compute_firewall" "traefik_to_jenkins" {
  name      = "devops-mini-traefik-to-jenkins"
  network   = var.network
  direction = "INGRESS"
  priority  = 800

  allow {
    protocol = "tcp"
    ports    = ["8080"]
  }

  source_tags = [
    "devops-mini-proxy"
  ]

  target_tags = [
    "devops-mini-jenkins"
  ]
}

resource "google_compute_firewall" "internal_ssh" {
  name      = "devops-mini-allow-internal-ssh"
  network   = var.network
  direction = "INGRESS"
  priority  = 800

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_tags = [
    "devops-mini-jenkins"
  ]

  target_tags = [
    "devops-mini-worker",
    "devops-mini-proxy"
  ]
}

resource "google_compute_firewall" "proxy_http" {
  name      = "devops-mini-allow-proxy-http"
  network   = var.network
  direction = "INGRESS"
  priority  = 800

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = [
    "35.191.0.0/16",
    "130.211.0.0/22"
  ]

  target_tags = [
    "devops-mini-proxy"
  ]
}