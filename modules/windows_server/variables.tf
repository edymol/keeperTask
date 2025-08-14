variable "project_name" {
  description = "Name of the project, used for resource naming"
  type        = string
}

variable "windows_ami_id" {
  description = "AMI ID for Windows Server 2016 or newer"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for Windows Server"
  type        = string
  default     = "t3.medium"
}

variable "subnet_id" {
  description = "Subnet ID where the Windows Server will be deployed"
  type        = string
}

variable "security_group_id" {
  description = "Security group ID to attach to the Windows Server"
  type        = string
}

variable "key_name" {
  description = "Name of the key pair to use for the Windows Server"
  type        = string
}

variable "root_volume_size" {
  description = "Size of the root volume in GB"
  type        = number
  default     = 50
}

variable "admin_password" {
  description = "Password for the Windows Administrator account"
  type        = string
  sensitive   = true
}

variable "vpc_id" {
  description = "VPC ID where the Windows Server will be deployed"
  type        = string
}

variable "allowed_rdp_cidrs" {
  description = "List of CIDR blocks allowed to connect via RDP"
  type        = list(string)
  default     = ["10.0.0.0/8"]
}

variable "allowed_winrm_cidrs" {
  description = "List of CIDR blocks allowed to connect via WinRM"
  type        = list(string)
  default     = ["10.0.0.0/8"]
}

variable "allowed_ldap_cidrs" {
  description = "List of CIDR blocks allowed to connect via LDAP/LDAPS"
  type        = list(string)
  default     = ["10.0.0.0/8"]
}

variable "domain_controller_ip" {
  description = "IP address of the Domain Controller"
  type        = string
}

variable "domain_name" {
  description = "The Active Directory domain name"
  type        = string
}

variable "service_account_upn" {
  description = "User Principal Name (UPN) of the service account"
  type        = string
}

variable "service_account_password" {
  description = "Password for the service account"
  type        = string
  sensitive   = true
}