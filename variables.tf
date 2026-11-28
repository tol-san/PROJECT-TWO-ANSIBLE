variable "project_id" {
  description = "Google Cloud Project ID"
  type        = string
}

variable "region" {
  type    = string
  default = "asia-southeast1"
}

variable "zone" {
  type    = string
  default = "asia-southeast1-b"
}

variable "network" {
  type    = string
  default = "default"
}

variable "credentials_file" {
  type    = string
  default = "./credentials/adc.json"
}

variable "ssh_username" {
  type    = string
  default = "ubuntu"
}

variable "ssh_public_key_file" {
  type = string
}

variable "ssh_cidr" {
  type = string
}

variable "ssl_certificate_name" {
  description = "SSL certificate provisioned by Certbot and Ansible"
  type        = string
}