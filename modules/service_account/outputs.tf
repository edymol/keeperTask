output "service_account_name" {
  description = "Name of the service account created"
  value       = var.service_account_name
}

output "service_account_upn" {
  description = "User Principal Name (UPN) of the service account"
  value       = "${var.service_account_name}@${var.domain_name}"
}

output "bastion_public_ip" {
  description = "Public IP address of the bastion host."
  value       = var.bastion_public_ip
}