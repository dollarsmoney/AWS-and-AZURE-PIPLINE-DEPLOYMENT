provider "aws" {
  region = var.aws_region
}

resource "aws_instance" "app_server" {
  ami           = "ami-0532be01f26a3de55" # Placeholder AMI
  instance_type = "t3.small"

  iam_instance_profile   = aws_iam_instance_profile.app_profile.name
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  tags = {
    Name = "ModuleA-Server"
  }
}

resource "aws_security_group" "app_sg" {
  name        = "module-a-sg"
  description = "Allow inbound SSH and App traffic, strict outbound"

  # Inbound rules (modify as needed)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Lock this down in production
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp" 
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Outbound to Redpanda
  egress {
    from_port   = 9092 # Kafka/Redpanda port
    to_port     = 9092
    protocol    = "tcp"
    cidr_blocks = ["${var.redpanda_ip}/32"]
    description = "Redpanda Production"
  }

  # Outbound HTTPS (for AWS API calls etc)
  egress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
