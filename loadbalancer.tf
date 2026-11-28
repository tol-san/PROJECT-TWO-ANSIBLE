resource "google_compute_instance_group" "workers" {
  name = "devops-mini-worker-group"
  zone = var.zone

  instances = [
    google_compute_instance.vms["node2"].self_link,
    google_compute_instance.vms["node3"].self_link
  ]

  named_port {
    name = "http"
    port = 80
  }
}

# Health check
resource "google_compute_health_check" "workers" {
  name                = "devops-mini-health-check"
  check_interval_sec  = 10
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 2

  http_health_check {
    port         = 80
    request_path = "/"
  }
}

# Backend service
resource "google_compute_backend_service" "workers" {
  name                  = "devops-mini-backend"
  protocol              = "HTTP"
  port_name             = "http"
  timeout_sec           = 30
  load_balancing_scheme = "EXTERNAL_MANAGED"

  health_checks = [
    google_compute_health_check.workers.id
  ]

  backend {
    group           = google_compute_instance_group.workers.self_link
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 1.0
  }
}

# URL map
resource "google_compute_url_map" "workers" {
  name            = "devops-mini-url-map"
  default_service = google_compute_backend_service.workers.id
}

# HTTP proxy
resource "google_compute_target_http_proxy" "workers" {
  name    = "devops-mini-http-proxy"
  url_map = google_compute_url_map.https_redirect.id
}

# Public static IP
resource "google_compute_global_address" "lb" {
  name         = "devops-mini-lb-ip"
  address_type = "EXTERNAL"
  ip_version   = "IPV4"
}

# Forward incoming HTTP requests
resource "google_compute_global_forwarding_rule" "http" {
  name                  = "devops-mini-forwarding-rule"
  target                = google_compute_target_http_proxy.workers.id
  ip_address            = google_compute_global_address.lb.address
  port_range            = "80"
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  network_tier          = "PREMIUM"
}