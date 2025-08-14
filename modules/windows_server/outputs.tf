output "windows_server_id" {
  description = "ID of the Windows Server instance"
  value       = aws_instance.windows_server.id
}

output "windows_server_private_ip" {
  description = "Private IP address of the Windows Server"
  value       = aws_instance.windows_server.private_ip
}

output "windows_server_public_ip" {
  description = "Public IP address of the Windows Server (Elastic IP)"
  value       = aws_eip.windows_server.public_ip
}

output "security_group_id" {
  description = "ID of the security group created for the Windows Server"
  value       = aws_security_group.windows_server.id
}