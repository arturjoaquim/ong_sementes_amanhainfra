data "aws_ami" "al2023_arm64" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-arm64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Security Group sem nenhuma regra de entrada (zero SSH/portas expostas)
resource "aws_security_group" "bastion" {
  name        = "${var.project_name}-${var.environment}-bastion-sg"
  description = "Security Group do Bastion SSM (zero ingress, apenas egress para SSM e RDS)"
  vpc_id      = var.vpc_id

  #trivy:ignore:AVD-AWS-0104 Egress restrito a TCP/443 para AWS Systems Manager sem VPC Endpoints (~$21/mes economia); zero ingress e instancia stopped por padrao.
  egress {
    description = "HTTPS egress para endpoints do AWS Systems Manager"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description     = "PostgreSQL egress apenas para o Security Group do RDS"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [var.rds_security_group_id]
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-bastion-sg"
    Environment = var.environment
  }
}

resource "aws_security_group_rule" "rds_allow_bastion" {
  type                     = "ingress"
  description              = "Permite acesso PostgreSQL do Bastion SSM"
  from_port                = 5432
  to_port                  = 5432
  protocol                 = "tcp"
  security_group_id        = var.rds_security_group_id
  source_security_group_id = aws_security_group.bastion.id
}

resource "aws_instance" "bastion" {
  ami                         = data.aws_ami.al2023_arm64.id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  vpc_security_group_ids      = [aws_security_group.bastion.id]
  iam_instance_profile        = aws_iam_instance_profile.bastion.name
  associate_public_ip_address = true
  ebs_optimized               = true
  monitoring                  = false
  user_data_replace_on_change = false

  user_data = <<-EOF
    #!/bin/bash
    set -euo pipefail

    cleanup() {
      swapoff /swapfile 2>/dev/null || true
      rm -f /swapfile
    }
    trap cleanup EXIT

    dd if=/dev/zero of=/swapfile bs=128M count=8
    chmod 600 /swapfile
    mkswap /swapfile
    swapon /swapfile

    dnf install -y postgresql15
  EOF

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    encrypted   = true
    volume_type = "gp3"
    volume_size = 8
  }

  tags = {
    Name        = "${var.project_name}-${var.environment}-bastion-ssm"
    Environment = var.environment
  }

  lifecycle {
    ignore_changes = [ami]
  }
}

resource "aws_ec2_instance_state" "bastion" {
  instance_id = aws_instance.bastion.id
  state       = var.instance_state
}
