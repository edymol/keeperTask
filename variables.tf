variable "project_name" {
  description = "Name of the project, used for resource naming"
  type        = string
  default     = "keeper-bridge"
}

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "eu-west-1"
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for the private subnets"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "availability_zones" {
  description = "Availability zones to use for the subnets"
  type        = list(string)
  default     = ["eu-west-1a", "eu-west-1b"]
}

variable "bastion_ami" {
  description = "AMI ID for the bastion host"
  type        = string
  default     = "ami-0c55b159cbfafe1f0" # Amazon Linux 2 AMI
}

variable "bastion_instance_type" {
  description = "Instance type for the bastion host"
  type        = string
  default     = "t2.micro"
}

variable "windows_ami_id" {
  description = "AMI ID for Windows Server 2016 or newer"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for Windows servers"
  type        = string
  default     = "t3.medium"
}

variable "key_name" {
  description = "Name of the key pair to use for the instances (optional, auto-generated if not provided)"
  type        = string
  default     = null
}

variable "admin_password" {
  description = "Password for the Windows Administrator account"
  type        = string
  sensitive   = true
}

variable "domain_name" {
  description = "Name of the Active Directory domain to create (e.g., example.local)"
  type        = string
  default     = "keeper.local"
}

variable "safe_mode_password" {
  description = "Safe Mode Administrator Password for Active Directory recovery"
  type        = string
  sensitive   = true
}

variable "dc_root_volume_size" {
  description = "Size of the root volume for the Domain Controller in GB"
  type        = number
  default     = 60
}

variable "ws_root_volume_size" {
  description = "Size of the root volume for the Windows Server in GB"
  type        = number
  default     = 50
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