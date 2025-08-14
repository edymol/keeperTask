variable "project_name" {
  description = "Name of the project, used for resource naming"
  type        = string
}

variable "windows_ami_id" {
  description = "AMI ID for Windows Server 2016 or newer"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for Domain Controller"
  type        = string
  default     = "t3.medium"
}

variable "subnet_id" {
  description = "Subnet ID where the Domain Controller will be deployed"
  type        = string
}

variable "key_name" {
  description = "Name of the key pair to use for the Domain Controller"
  type        = string
}

variable "root_volume_size" {
  description = "Size of the root volume in GB"
  type        = number
  default     = 60
}

variable "admin_password" {
  description = "Password for the Windows Administrator account"
  type        = string
  sensitive   = true
}

variable "domain_name" {
  description = "Name of the Active Directory domain to create (e.g., example.local)"
  type        = string
}

variable "safe_mode_password" {
  description = "Safe Mode Administrator Password for Active Directory recovery"
  type        = string
  sensitive   = true
}

variable "vpc_id" {
  description = "VPC ID where the Domain Controller will be deployed"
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

variable "allowed_internal_cidrs" {
  description = "List of CIDR blocks allowed to connect to internal services (LDAP, DNS, etc.)"
  type        = list(string)
  default     = ["10.0.0.0/8"]
}