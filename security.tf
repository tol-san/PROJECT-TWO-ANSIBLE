# Import our local SSH public key
resource "aws_key_pair" "ssh" {
  key_name   = "devops-mini-project"
  public_key = file(pathexpand(var.ssh_public_key_file))
}

# Jenkins security group
resource "aws_security_group" "jenkins" {
  name        = "devops-jenkins-sg"
  description = "Security group for Jenkins server"
  vpc_id      = data.aws_vpc.network.id

  ingress {
    description = "SSH from local machine"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "devops-jenkins-sg"
  }
}

# Load balancer security group
resource "aws_security_group" "alb" {
  name        = "devops-alb-sg"
  description = "Allow HTTP traffic from internet"
  vpc_id      = data.aws_vpc.network.id

  ingress {
    description = "Public HTTP access"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "devops-alb-sg"
  }
}

# Worker security group
resource "aws_security_group" "workers" {
  name        = "devops-workers-sg"
  description = "Security group for worker machines"
  vpc_id      = data.aws_vpc.network.id

  # Local machine to workers
  ingress {
    description = "SSH from local machine"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  # Jenkins to workers
  ingress {
    description     = "SSH from Jenkins server"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.jenkins.id]
  }

  # Load balancer to workers
  ingress {
    description     = "HTTP from load balancer"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "devops-workers-sg"
  }
}