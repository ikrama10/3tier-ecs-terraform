# Jump Host for accessing private ALB

# Security Group for Jump Host
resource "aws_security_group" "jump_host" {
  name        = "${var.project_name}-jump-host-sg"
  description = "Security group for jump host"
  vpc_id      = local.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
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
    Name = "${var.project_name}-jump-host-sg"
  }
}

# Generate SSH key pair
resource "tls_private_key" "jump_host" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Key Pair for SSH access
resource "aws_key_pair" "jump_host" {
  key_name   = "${var.project_name}-jump-host-key"
  public_key = tls_private_key.jump_host.public_key_openssh
}

# EC2 Instance as Jump Host
resource "aws_instance" "jump_host" {
  ami                    = "ami-0c02fb55956c7d316"  # Amazon Linux 2 in us-east-1
  instance_type          = "t3.micro"
  key_name              = aws_key_pair.jump_host.key_name
  vpc_security_group_ids = [aws_security_group.jump_host.id]
  subnet_id             = local.public_subnet_ids[0]

  user_data = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd curl
              systemctl start httpd
              systemctl enable httpd
              echo "<h1>Jump Host Ready</h1>" > /var/www/html/index.html
              EOF

  tags = {
    Name = "${var.project_name}-jump-host"
  }
}

# Output the jump host public IP
output "jump_host_public_ip" {
  description = "Public IP of the jump host"
  value       = aws_instance.jump_host.public_ip
}

# Output the ALB internal DNS
output "alb_internal_dns" {
  description = "Internal DNS name of the ALB"
  value       = module.ecs.alb_dns_name
}

# Output the private key for SSH access
output "jump_host_private_key" {
  description = "Private key for SSH access to jump host"
  value       = tls_private_key.jump_host.private_key_pem
  sensitive   = true
}
