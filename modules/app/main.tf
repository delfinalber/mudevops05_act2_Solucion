resource "aws_instance" "nodejs_app" {
  count = 2
  
  ami                    = var.ami_id
  instance_type          = var.instance_type
  vpc_security_group_ids = [var.public_sg_id]
  
  user_data = file("${path.module}/../../user-data-app.sh")
  
  tags = {
    Name = "MEAN-App-${count.index + 1}-${var.environment}"
  }
}

output "public_ips" {
  value = [for instance in aws_instance.nodejs_app : instance.public_ip]
}

output "private_ips" {
  value = [for instance in aws_instance.nodejs_app : instance.private_ip]
}

output "instance_ids" {
  value = [for instance in aws_instance.nodejs_app : instance.id]
}
