variable "domain_controller_id" {
  description = "ID of the Domain Controller instance"
  type        = string
}

variable "domain_controller_private_ip" {
  description = "Private IP address of the Domain Controller"
  type        = string
}

variable "admin_password" {
  description = "Password for the Windows Administrator account"
  type        = string
  sensitive   = true
}

variable "domain_name" {
  description = "The Active Directory domain name"
  type        = string
}

variable "service_account_name" {
  description = "Name of the service account to create"
  type        = string
  default     = "keeper_bridge_svc"
}

variable "service_account_password" {
  description = "Password for the service account"
  type        = string
  sensitive   = true
}

variable "bastion_public_ip" {
  description = "The public IP address of the bastion host for the WinRM tunnel."
  type        = string
}

variable "project_name" {
  description = "Name of the project, used for resource naming"
  type        = string
}