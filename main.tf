terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.74.0"
    }
  }
}

# Configure the AWS provider
provider "aws" {
  profile                  = var.profile
  region                   = var.region
  shared_credentials_files = [var.credentials_file]
}

# Configuration for each VM
variable "instances" {
  description = "Configuration for each VM"

  type = map(object({
    disk_size = number
    disk_type = string
    role      = string
  }))

  default = {
    machine01 = {
      disk_size = 30
      disk_type = "gp3"
      role      = "jenkins"
    }

    machine02 = {
      disk_size = 30
      disk_type = "gp3"
      role      = "sonarqube"
    }

    machine03 = {
      disk_size = 30
      disk_type = "gp3"
      role      = "nexus"
    }
  }
}

# Find the latest Ubuntu 24.04 AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Find the default VPC
data "aws_vpc" "network" {
  default = var.network == "default"
}

# Find subnets in both availability zones
data "aws_subnet" "selected" {
  for_each = toset([var.zone, var.secondary_zone])

  vpc_id            = data.aws_vpc.network.id
  availability_zone = each.key
  default_for_az    = true
}

# Create three EC2 instances
resource "aws_instance" "vms" {
  for_each = var.instances

  ami           = data.aws_ami.ubuntu.id
  instance_type = var.machine_type

  availability_zone = each.key == "machine03" ? var.secondary_zone : var.zone

  # SSH authentication
  key_name = aws_key_pair.ssh.key_name

  # Storage
  root_block_device {
    volume_size           = each.value.disk_size
    volume_type           = each.value.disk_type
    delete_on_termination = true
    encrypted             = true
  }

  # Networking
  subnet_id = data.aws_subnet.selected[
    each.key == "machine03" ? var.secondary_zone : var.zone
  ].id

  associate_public_ip_address = true

  vpc_security_group_ids = [
    each.key == "machine01" ?
    aws_security_group.jenkins.id :
    aws_security_group.workers.id
  ]

  # Temporary web server for load balancer testing
  user_data = (
    each.key != "machine01" ? <<-EOF
      #!/bin/bash
      apt-get update -y
      apt-get install -y nginx
      echo "<h1>${each.key} - ${each.value.role}</h1>" > /var/www/html/index.html
      systemctl enable --now nginx
    EOF
    : null
  )

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name        = each.key
    Role        = each.value.role
    environment = "dev"
    managed_by  = "terraform"
  }
}