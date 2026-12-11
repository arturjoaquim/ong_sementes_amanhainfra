output "instance_id" {
  description = "ID da instancia EC2 Bastion SSM"
  value       = aws_instance.bastion.id
}

output "security_group_id" {
  description = "ID do Security Group do Bastion SSM"
  value       = aws_security_group.bastion.id
}
