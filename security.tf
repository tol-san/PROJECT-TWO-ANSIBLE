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
  target_tags   = ["devops-mini-vm"]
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

  source_tags = ["devops-mini-jenkins"]

  target_tags = [
    "devops-mini-worker",
    "devops-mini-proxy"
  ]
}

resource "google_compute_firewall" "lb_http" {
  name      = "devops-mini-allow-lb-http"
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

  target_tags = ["devops-mini-worker"]
}

resource "google_compute_firewall" "deny_other" {
  name      = "devops-mini-deny-other-access"
  network   = var.network
  direction = "INGRESS"
  priority  = 900

  deny {
    protocol = "tcp"
    ports    = ["22", "80"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["devops-mini-vm"]
}
