output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "bastion_public_ip" {
  description = "Public IP address of the bastion host"
  value       = module.vpc.bastion_public_ip
}

output "domain_controller_private_ip" {
  description = "Private IP address of the Domain Controller"
  value       = module.domain_controller.domain_controller_private_ip
}

output "windows_server_private_ip" {
  description = "Private IP address of the Windows Server for Keeper Bridge"
  value       = module.windows_server.windows_server_private_ip
}

output "domain_name" {
  description = "The Active Directory domain name"
  value       = module.domain_controller.domain_name
}

output "service_account_upn" {
  description = "User Principal Name (UPN) of the service account"
  value       = module.service_account.service_account_upn
}

output "connection_instructions" {
  description = "Instructions for connecting to the Windows Server"
  value       = <<-EOT
    To connect to the Windows Server:
    
    1. First, connect to the bastion host:
       ssh -i <your-key.pem> ec2-user@${module.vpc.bastion_public_ip}
    
    2. Then, use RDP to connect to the Windows Server:
       - Use an RDP client to connect to: ${module.windows_server.windows_server_private_ip}
       - Username: Administrator
       - Password: <the admin_password you provided>
    
    3. To install Keeper Bridge:
       - Download the Keeper Bridge software from your Keeper Admin Console
       - Install it on the Windows Server
       - Configure it to use the service account: ${module.service_account.service_account_upn}
       - Point it to the Domain Controller at: ${module.domain_controller.domain_controller_private_ip}
  EOT
}