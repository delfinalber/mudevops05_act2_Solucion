provider "aws" {
  region = var.aws_region
}

resource "aws_security_group" "mean_sg" {
  name_prefix = "${var.environment}-sg"
  vpc_id      = "vpc-0d45b7aff6dab76cc" # Tu VPC anterior[file:19]

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = {
    Name = "${var.environment}-sg"
  }
}

module "app" {
  source         = "./modules/app"
  ami_id         = var.ami_id
  instance_type  = var.instance_type
  public_sg_id   = aws_security_group.mean_sg.id
  environment    = var.environment
}

resource "aws_instance" "mongodb" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = "subnet-074c818376da0dd4e"
  vpc_security_group_ids      = [aws_security_group.mean_sg.id]
  associate_public_ip_address = true
  user_data                   = file("user-data-mongo.sh")
  tags = {
    Name = "${var.environment}-MongoDB"
  }
}

output "app_ips" {
  value = module.app.public_ips
}


output "mongodb_ip" {
  value = aws_instance.mongodb.public_ip
}
  # ...

