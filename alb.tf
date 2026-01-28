resource "aws_lb" "mean_alb" {
  name               = "mean-alb-sena-mudevops05"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.mean_sg.id]
  subnets = [
    "subnet-074c818376da0dd4e", # AZ1 - NO CAMBIES
    "subnet-0f07daf8edc3b2e78"  # AZ2 - CLI abajo
  ]
  tags = { Name = "sena-alb" }
}

resource "aws_lb_target_group" "app" {
  name     = "sena-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = "vpc-0d45b7aff6dab76cc"
  health_check {
    path    = "/"
    matcher = "200"
  }
}

resource "aws_lb_target_group_attachment" "app0" {
  target_group_arn = aws_lb_target_group.app.arn
  target_id        = module.app.instance_ids[0]
  port             = 80
}

resource "aws_lb_target_group_attachment" "app1" {
  target_group_arn = aws_lb_target_group.app.arn
  target_id        = module.app.instance_ids[1]
  port             = 80
}
