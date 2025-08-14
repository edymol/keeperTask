output "domain_controller_id" {
  description = "ID of the Domain Controller instance"
  value       = aws_instance.domain_controller.id
}

output "domain_controller_private_ip" {
  description = "Private IP address of the Domain Controller"
  value       = aws_instance.domain_controller.private_ip
}

output "domain_controller_public_ip" {
  description = "Public IP address of the Domain Controller (Elastic IP)"
  value       = aws_eip.domain_controller.public_ip
}

output "domain_name" {
  description = "The Active Directory domain name"
  value       = var.domain_name
}

output "security_group_id" {
  description = "ID of the security group created for the Domain Controller"
  value       = aws_security_group.domain_controller.id
}