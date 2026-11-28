output "vm_details" {
  value = {
    for name, vm in google_compute_instance.vms :
    name => {
      id         = vm.id
      name       = vm.name
      private_ip = vm.network_interface[0].network_ip
      public_ip  = try(vm.network_interface[0].access_config[0].nat_ip, null)
      machine    = vm.machine_type
      zone       = vm.zone
      role       = var.instances[name].role
    }
  }
}

output "load_balancer_ip" {
  value = google_compute_global_address.lb.address
}

output "load_balancer_url" {
  value = "http://${google_compute_global_address.lb.address}"
}

output "instance_group" {
  value = google_compute_instance_group.workers.name
}

output "ssh_commands" {
  value = {
    for name, vm in google_compute_instance.vms :
    name => "ssh -i ~/.ssh/terraform-lab ${var.ssh_username}@${vm.network_interface[0].access_config[0].nat_ip}"
    if var.instances[name].role != "traefik"
  }
}

output "worker_private_ips" {
  value = {
    for name, vm in google_compute_instance.vms :
    name => vm.network_interface[0].network_ip
    if contains(["sonarqube", "nexus"], var.instances[name].role)
  }
}

output "proxy_private_ips" {
  value = {
    for name, vm in google_compute_instance.vms :
    name => vm.network_interface[0].network_ip
    if var.instances[name].role == "traefik"
  }
}

output "internal_load_balancer_ip" {
  value = google_compute_address.internal_lb.address
}

output "internal_load_balancer_url" {
  value = "http://${google_compute_address.internal_lb.address}"
}

output "nat_public_ip" {
  value = google_compute_address.nat.address
}

output "proxy_subnet_cidr" {
  value = google_compute_subnetwork.proxy_only.ip_cidr_range
}