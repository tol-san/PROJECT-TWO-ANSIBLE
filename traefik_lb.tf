resource "google_compute_instance_group" "proxies" {
  name = "devops-mini-proxy-group"
  zone = var.zone

  instances = [
    google_compute_instance.vms["node4"].self_link,
    google_compute_instance.vms["node5"].self_link
  ]

  named_port {
    name = "http"
    port = 80
  }
}

resource "google_compute_health_check" "proxies" {
  name = "devops-mini-proxy-health"

  check_interval_sec  = 5
  timeout_sec         = 3
  healthy_threshold   = 2
  unhealthy_threshold = 2

  http_health_check {
    port         = 80
    request_path = "/ping"
  }
}

resource "google_compute_backend_service" "proxies" {
  name                  = "devops-mini-proxy-backend"
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  timeout_sec           = 30

  health_checks = [
    google_compute_health_check.proxies.id
  ]

  backend {
    group           = google_compute_instance_group.proxies.self_link
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 1.0
  }
}
