provider "aws" {
  region = var.aws_region
}

# Security group for Windows Server
resource "aws_security_group" "windows_server_sg" {
  name        = "${var.project_name}-windows-server-sg"
  description = "Security group for Windows Server hosting Keeper Bridge"
  vpc_id      = module.vpc.vpc_id

  # RDP access
  ingress {
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
    description = "RDP access"
  }

  # WinRM access
  ingress {
    from_port   = 5985
    to_port     = 5986
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
    description = "WinRM access"
  }

  # LDAP access
  ingress {
    from_port   = 389
    to_port     = 389
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
    description = "LDAP access"
  }

  # LDAPS access
  ingress {
    from_port   = 636
    to_port     = 636
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
    description = "LDAPS access"
  }

  # HTTPS access
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS access"
  }

  # Outbound access
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name = "${var.project_name}-windows-server-sg"
  }
}

# Create VPC and networking infrastructure
module "vpc" {
  source               = "./modules/vpc"
  vpc_cidr_block       = var.vpc_cidr_block
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  aws_region           = var.aws_region
  availability_zones   = var.availability_zones
  bastion_ami          = var.bastion_ami
  instance_type        = var.bastion_instance_type
  project_name         = var.project_name
  key_name             = aws_key_pair.keeper_key_aws.key_name
}

# Create Domain Controller
module "domain_controller" {
  source                = "./modules/domain_controller"
  project_name          = var.project_name
  windows_ami_id        = var.windows_ami_id
  instance_type         = var.instance_type
  subnet_id             = module.vpc.private_subnet_ids[0]
  key_name              = aws_key_pair.keeper_key_aws.key_name
  vpc_id                = module.vpc.vpc_id
  admin_password        = var.admin_password
  domain_name           = var.domain_name
  safe_mode_password    = var.safe_mode_password
  root_volume_size      = var.dc_root_volume_size
  allowed_rdp_cidrs     = [var.vpc_cidr_block]
  allowed_winrm_cidrs   = [var.vpc_cidr_block]
  allowed_internal_cidrs = [var.vpc_cidr_block]
}

# Create Windows Server for Keeper Bridge
module "windows_server" {
  source                   = "./modules/windows_server"
  project_name             = var.project_name
  windows_ami_id           = var.windows_ami_id
  instance_type            = var.instance_type
  subnet_id                = module.vpc.private_subnet_ids[1]
  security_group_id        = aws_security_group.windows_server_sg.id
  key_name                 = aws_key_pair.keeper_key_aws.key_name
  vpc_id                   = module.vpc.vpc_id
  admin_password           = var.admin_password
  root_volume_size         = var.ws_root_volume_size
  allowed_rdp_cidrs        = [var.vpc_cidr_block]
  allowed_winrm_cidrs      = [var.vpc_cidr_block]
  allowed_ldap_cidrs       = [var.vpc_cidr_block]
  domain_controller_ip     = module.domain_controller.domain_controller_private_ip
  domain_name              = var.domain_name
  service_account_upn      = module.service_account.service_account_upn
  service_account_password = var.service_account_password
  
  # Add dependency to ensure service account is created first
  depends_on = [module.service_account]
}

# Create Service Account
module "service_account" {
  source                      = "./modules/service_account"
  domain_controller_id        = module.domain_controller.domain_controller_id
  domain_controller_private_ip = module.domain_controller.domain_controller_private_ip
  admin_password              = var.admin_password
  domain_name                 = var.domain_name
  service_account_name        = var.service_account_name
  service_account_password    = var.service_account_password
  bastion_public_ip           = module.vpc.bastion_public_ip
  project_name                = var.project_name

  # Add dependency to ensure domain controller is fully set up
  depends_on = [module.domain_controller]
}