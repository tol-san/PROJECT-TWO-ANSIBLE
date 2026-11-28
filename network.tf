# Existing default VPC
data "google_compute_network" "mini_default" {
  name = var.network
}

# Existing Singapore subnet
data "google_compute_subnetwork" "mini_default" {
  name   = "default"
  region = var.region
}

# Proxy-only subnet for the internal load balancer
resource "google_compute_subnetwork" "proxy_only" {
  name          = "devops-mini-proxy-subnet"
  region        = var.region
  network       = data.google_compute_network.mini_default.id
  ip_cidr_range = "172.20.0.0/23"

  purpose = "REGIONAL_MANAGED_PROXY"
  role    = "ACTIVE"
}

# Cloud Router
resource "google_compute_router" "nat_router" {
  name    = "devops-mini-nat-router"
  region  = var.region
  network = data.google_compute_network.mini_default.id
}

# Reserve one public IP for Cloud NAT
resource "google_compute_address" "nat" {
  name         = "devops-mini-nat-ip"
  region       = var.region
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
}

# Cloud NAT
resource "google_compute_router_nat" "nat" {
  name   = "devops-mini-nat"
  router = google_compute_router.nat_router.name
  region = var.region

  nat_ip_allocate_option = "MANUAL_ONLY"

  nat_ips = [
    google_compute_address.nat.self_link
  ]

  source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"

  subnetwork {
    name = data.google_compute_subnetwork.mini_default.self_link

    source_ip_ranges_to_nat = [
      "PRIMARY_IP_RANGE"
    ]
  }
}
