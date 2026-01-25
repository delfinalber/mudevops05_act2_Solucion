terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Security Group MEAN
resource "aws_security_group" "mean_sg" {
  name = "mean-stack-${var.environment}"
  
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  ingress {
    description = "MongoDB"
    from_port   = 27017
    to_port     = 27017
    protocol    = "tcp"
    self        = true
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = {
    Name = "mean-sg-${var.environment}"
  }
}

# MongoDB Server
resource "aws_instance" "mongodb" {
  ami                    = "ami-0c02fb55956c7d316" # Ubuntu 22.04 us-east-1
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.mean_sg.id]
  
  user_data = file("${path.module}/user-data-mongo.sh")
  
  tags = {
    Name = "MEAN-MongoDB-${var.environment}"
  }
}

# Node.js + Nginx + Angular Servers (2 instancias)
resource "aws_instance" "nodejs_app" {
  count = 2
  
  ami                    = "ami-0c02fb55956c7d316"
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.mean_sg.id]
  
  user_data = file("${path.module}/user-data-app.sh")
  
  tags = {
    Name = "MEAN-App-${count.index + 1}-${var.environment}"
  }
}

# Outputs
output "mongodb_ip" {
  value = aws_instance.mongodb.public_ip
}

output "app_ips" {
  value = [for instance in aws_instance.nodejs_app : instance.public_ip]
}
