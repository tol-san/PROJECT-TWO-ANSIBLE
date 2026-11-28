profile          = "terraform-lab"
region           = "ap-southeast-2"
zone             = "ap-southeast-2a"
secondary_zone   = "ap-southeast-2b"
network          = "default"
credentials_file = "./credentials/aws_credentials"

ssh_public_key_file = "~/.ssh/terraform-lab.pub"
ssh_cidr            = "0.0.0.0/0"

machine_type = "m7i-flex.large"