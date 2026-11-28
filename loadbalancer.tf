# Create Application Load Balancer
resource "aws_lb" "workers" {
  name               = "devops-mini-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [
    aws_security_group.alb.id
  ]

  subnets = [
    data.aws_subnet.selected[var.zone].id,
    data.aws_subnet.selected[var.secondary_zone].id
  ]

  tags = {
    Name        = "devops-mini-alb"
    environment = "dev"
    managed_by  = "terraform"
  }
}

# Create target group
resource "aws_lb_target_group" "workers" {
  name        = "devops-worker-tg"
  port        = 80
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = data.aws_vpc.network.id

  # Check whether workers are healthy
  health_check {
    enabled             = true
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }
}

# Register machine02 and machine03
resource "aws_lb_target_group_attachment" "workers" {
  for_each = {
    for name, vm in aws_instance.vms :
    name => vm
    if name != "machine01"
  }

  target_group_arn = aws_lb_target_group.workers.arn
  target_id        = each.value.id
  port             = 80
}

# Listen for incoming HTTP requests
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.workers.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.workers.arn
  }
}