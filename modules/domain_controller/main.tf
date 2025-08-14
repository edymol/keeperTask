resource "aws_instance" "domain_controller" {
  ami                    = var.windows_ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.domain_controller.id]
  key_name               = var.key_name
  
  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
  }

  user_data = <<-EOF
    <powershell>
    # Set Administrator password
    $admin = [adsi]("WinNT://./administrator, user")
    $admin.psbase.invoke("SetPassword", "${var.admin_password}")

    # Enable WinRM for remote management
    Enable-PSRemoting -Force
    winrm quickconfig -q
    winrm set winrm/config/service '@{AllowUnencrypted="true"}'
    winrm set winrm/config/service/auth '@{Basic="true"}'
    
    # Open firewall ports for WinRM
    New-NetFirewallRule -DisplayName "WinRM HTTP" -Direction Inbound -LocalPort 5985 -Protocol TCP -Action Allow
    
    # Install AD DS role
    Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
    
    # Configure as Domain Controller
    Import-Module ADDSDeployment
    Install-ADDSForest `
      -CreateDnsDelegation:$false `
      -DatabasePath "C:\Windows\NTDS" `
      -DomainMode "WinThreshold" `
      -DomainName "${var.domain_name}" `
      -ForestMode "WinThreshold" `
      -InstallDns:$true `
      -LogPath "C:\Windows\NTDS" `
      -NoRebootOnCompletion:$false `
      -SysvolPath "C:\Windows\SYSVOL" `
      -Force:$true `
      -SafeModeAdministratorPassword (ConvertTo-SecureString -String "${var.safe_mode_password}" -AsPlainText -Force)
    
    # The server will reboot automatically after AD DS installation
    </powershell>
  EOF

  tags = {
    Name = "${var.project_name}-domain-controller"
  }
}

# Create Elastic IP for Domain Controller
resource "aws_eip" "domain_controller" {
  instance = aws_instance.domain_controller.id
  domain   = "vpc"
  
  tags = {
    Name = "${var.project_name}-domain-controller-eip"
  }
}

# Security group for Domain Controller
resource "aws_security_group" "domain_controller" {
  name        = "${var.project_name}-domain-controller-sg"
  description = "Security group for Windows Domain Controller"
  vpc_id      = var.vpc_id

  # RDP access
  ingress {
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = var.allowed_rdp_cidrs
    description = "RDP access"
  }

  # WinRM access
  ingress {
    from_port   = 5985
    to_port     = 5986
    protocol    = "tcp"
    cidr_blocks = var.allowed_winrm_cidrs
    description = "WinRM access"
  }

  # DNS
  ingress {
    from_port   = 53
    to_port     = 53
    protocol    = "tcp"
    cidr_blocks = var.allowed_internal_cidrs
    description = "DNS TCP"
  }

  ingress {
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = var.allowed_internal_cidrs
    description = "DNS UDP"
  }

  # LDAP
  ingress {
    from_port   = 389
    to_port     = 389
    protocol    = "tcp"
    cidr_blocks = var.allowed_internal_cidrs
    description = "LDAP"
  }

  # LDAPS
  ingress {
    from_port   = 636
    to_port     = 636
    protocol    = "tcp"
    cidr_blocks = var.allowed_internal_cidrs
    description = "LDAPS"
  }

  # Kerberos
  ingress {
    from_port   = 88
    to_port     = 88
    protocol    = "tcp"
    cidr_blocks = var.allowed_internal_cidrs
    description = "Kerberos TCP"
  }

  ingress {
    from_port   = 88
    to_port     = 88
    protocol    = "udp"
    cidr_blocks = var.allowed_internal_cidrs
    description = "Kerberos UDP"
  }

  # Global Catalog
  ingress {
    from_port   = 3268
    to_port     = 3269
    protocol    = "tcp"
    cidr_blocks = var.allowed_internal_cidrs
    description = "Global Catalog"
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
    Name = "${var.project_name}-domain-controller-sg"
  }
}