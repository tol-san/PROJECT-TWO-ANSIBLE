data "google_compute_ssl_certificate" "certbot" {
  name = var.ssl_certificate_name
}

resource "google_compute_url_map" "proxies" {
  name = "devops-mini-proxy-url-map"

  default_service = google_compute_backend_service.proxies.id
}

resource "google_compute_target_https_proxy" "services" {
  name    = "devops-mini-https-proxy"
  url_map = google_compute_url_map.proxies.id

  ssl_certificates = [
    data.google_compute_ssl_certificate.certbot.self_link
  ]
}

resource "google_compute_global_forwarding_rule" "https" {
  name                  = "devops-mini-https-forwarding-rule"
  target                = google_compute_target_https_proxy.services.id
  ip_address            = google_compute_global_address.lb.address
  port_range            = "443"
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  network_tier          = "PREMIUM"
}

resource "google_compute_url_map" "https_redirect" {
  name = "devops-mini-https-redirect"

  default_url_redirect {
    https_redirect         = true
    redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
    strip_query            = false
  }
}