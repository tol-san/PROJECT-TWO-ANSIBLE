output "vm_details" {
  value = {
    for name, vm in aws_instance.vms :
    name => {
      id         = vm.id
      name       = vm.tags["Name"]
      private_ip = vm.private_ip
      public_ip  = vm.public_ip
      machine    = vm.instance_type
      zone       = vm.availability_zone
      role       = vm.tags["Role"]
    }
  }
}

output "load_balancer_url" {
  description = "Public URL of the load balancer"
  value       = "http://${aws_lb.workers.dns_name}"
}

output "target_group_arn" {
  description = "ARN of the worker target group"
  value       = aws_lb_target_group.workers.arn
}

output "ssh_commands" {
  description = "SSH commands for connecting from local machine"

  value = {
    for name, vm in aws_instance.vms :
    name => "ssh -i ~/.ssh/terraform-lab ubuntu@${vm.public_ip}"
  }
}

output "worker_private_ips" {
  description = "Private IPs for Ansible configuration"

  value = {
    for name, vm in aws_instance.vms :
    name => vm.private_ip
    if name != "machine01"
  }
}