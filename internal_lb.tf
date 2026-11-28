locals {
  applications = {
    sonarqube = {
      node        = "node2"
      domain      = "sonarqube.ratanak.me"
      port        = 9000
      health_path = "/api/system/status"
    }

    nexus = {
      node        = "node3"
      domain      = "nexus.ratanak.me"
      port        = 8081
      health_path = "/service/rest/v1/status"
    }
  }
}
resource "google_compute_network_endpoint_group" "applications" {
  for_each = local.applications

  name                  = "devops-mini-${each.key}-neg"
  network_endpoint_type = "GCE_VM_IP_PORT"

  network    = data.google_compute_network.mini_default.id
  subnetwork = data.google_compute_subnetwork.mini_default.id
  zone       = var.zone
}

resource "google_compute_network_endpoint" "applications" {
  for_each = local.applications

  network_endpoint_group = google_compute_network_endpoint_group.applications[each.key].name

  zone = var.zone

  instance = google_compute_instance.vms[each.value.node].name

  ip_address = google_compute_instance.vms[each.value.node].network_interface[0].network_ip

  port = each.value.port
}
resource "google_compute_region_health_check" "applications" {
  for_each = local.applications

  name   = "devops-mini-${each.key}-health"
  region = var.region

  check_interval_sec  = 10
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 2

  http_health_check {
    port_specification = "USE_SERVING_PORT"
    request_path       = each.value.health_path
  }
}
resource "google_compute_region_backend_service" "applications" {
  for_each = local.applications

  name                  = "devops-mini-${each.key}-backend"
  region                = var.region
  protocol              = "HTTP"
  load_balancing_scheme = "INTERNAL_MANAGED"
  timeout_sec           = 30

  health_checks = [
    google_compute_region_health_check.applications[each.key].id
  ]

  backend {
    group = google_compute_network_endpoint_group.applications[each.key].id

    balancing_mode        = "RATE"
    max_rate_per_endpoint = 100
    capacity_scaler       = 1.0
  }
}
resource "google_compute_region_url_map" "applications" {
  name   = "devops-mini-internal-url-map"
  region = var.region

  default_service = google_compute_region_backend_service.applications["sonarqube"].id

  dynamic "host_rule" {
    for_each = local.applications

    content {
      hosts        = [host_rule.value.domain]
      path_matcher = host_rule.key
    }
  }

  dynamic "path_matcher" {
    for_each = local.applications

    content {
      name = path_matcher.key

      default_service = google_compute_region_backend_service.applications[path_matcher.key].id
    }
  }
}
resource "google_compute_address" "internal_lb" {
  name         = "devops-mini-internal-ip"
  region       = var.region
  address_type = "INTERNAL"
  subnetwork   = data.google_compute_subnetwork.mini_default.id
}

resource "google_compute_region_target_http_proxy" "internal" {
  name   = "devops-mini-internal-http-proxy"
  region = var.region

  url_map = google_compute_region_url_map.applications.id
}

resource "google_compute_forwarding_rule" "internal" {
  name   = "devops-mini-internal-forwarding-rule"
  region = var.region

  load_balancing_scheme = "INTERNAL_MANAGED"
  ip_protocol           = "TCP"
  port_range            = "80"
  network_tier          = "PREMIUM"

  network    = data.google_compute_network.mini_default.id
  subnetwork = data.google_compute_subnetwork.mini_default.id

  ip_address = google_compute_address.internal_lb.id
  target     = google_compute_region_target_http_proxy.internal.id

  depends_on = [
    google_compute_subnetwork.proxy_only
  ]
}
