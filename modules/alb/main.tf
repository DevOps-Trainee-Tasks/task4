resource "aws_lb" "alb" {
  name = var.name
  subnets = var.subnet_ids
  security_groups = [var.security_group_id]
}

resource "aws_lb_target_group" "web" {
  name = "${var.name}-tg"
  port = 80
  protocol = "HTTP"
  vpc_id = var.vpc_id

  health_check {
    path = "/health"
  }
}

resource "aws_lb_target_group_attachment" "web" {
  target_group_arn = aws_lb_target_group.web.arn
  target_id = var.instance_id
}

resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.alb.arn
  port = 443
  protocol = "HTTPS"
  certificate_arn = var.certificate_arn

  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port = 80

  default_action {
    type = "redirect"

    redirect {
      port = "443"
      protocol = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_to_web" {
  security_group_id = var.web_security_group_id
  referenced_security_group_id = var.security_group_id
  ip_protocol = "tcp"
  from_port = 80
  to_port = 80
}