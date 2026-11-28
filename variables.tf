variable "profile" {
  description = "AWS authentication profile"
  type        = string
  default     = "terraform-lab"
}

variable "region" {
  type    = string
  default = "ap-southeast-2"
}

variable "zone" {
  type    = string
  default = "ap-southeast-2a"
}

variable "secondary_zone" {
  type    = string
  default = "ap-southeast-2b"
}

variable "network" {
  type    = string
  default = "default"
}

variable "credentials_file" {
  description = "Path to AWS credentials"
  type        = string
  default     = "./credentials/aws_credentials"
}

variable "machine_type" {
  description = "EC2 instance type"
  type        = string
  default     = "m7i-flex.large"
}

variable "ssh_public_key_file" {
  description = "Path to local SSH public key"
  type        = string
}

variable "ssh_cidr" {
  description = "Allowed source CIDR for SSH"
  type        = string
}