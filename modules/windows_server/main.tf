resource "aws_instance" "windows_server" {
  ami                    = var.windows_ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]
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
    
    # Open firewall ports for LDAP and HTTPS
    New-NetFirewallRule -DisplayName "LDAP" -Direction Inbound -LocalPort 389 -Protocol TCP -Action Allow
    New-NetFirewallRule -DisplayName "LDAPS" -Direction Inbound -LocalPort 636 -Protocol TCP -Action Allow
    New-NetFirewallRule -DisplayName "HTTPS" -Direction Inbound -LocalPort 443 -Protocol TCP -Action Allow
    
    # Set timezone
    Set-TimeZone -Id "UTC"
    
    # Create directory for Keeper Bridge
    New-Item -Path "C:\KeeperBridge" -ItemType Directory -Force
    
    # Download Keeper Bridge
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri "https://keepersecurity.com/bridge/KeeperBridge.zip" -OutFile "C:\KeeperBridge\KeeperBridge.zip"
    
    # Extract Keeper Bridge
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory("C:\KeeperBridge\KeeperBridge.zip", "C:\KeeperBridge")
    
    # Create a scheduled task to run Keeper Bridge as a service
    $action = New-ScheduledTaskAction -Execute "C:\KeeperBridge\KeeperBridge.exe"
    $trigger = New-ScheduledTaskTrigger -AtStartup
    $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -RunOnlyIfNetworkAvailable
    Register-ScheduledTask -TaskName "KeeperBridge" -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Description "Keeper Bridge Service"
    
    # Create configuration file with domain controller and service account information
    $domainParts = "${var.domain_name}".Split('.')
    $baseDN = "DC=" + ($domainParts -join ",DC=")
    
    $configContent = @"
    {
      "ldapServer": "${var.domain_controller_ip}",
      "ldapPort": 389,
      "useSSL": false,
      "baseDN": "$baseDN",
      "serviceAccountUsername": "${var.service_account_upn}",
      "serviceAccountPassword": "${var.service_account_password}"
    }
    "@
    
    $configContent | Out-File -FilePath "C:\KeeperBridge\config.json" -Encoding UTF8
    </powershell>
  EOF

  tags = {
    Name = "${var.project_name}-windows-server"
  }
}

# Create Elastic IP for Windows Server
resource "aws_eip" "windows_server" {
  instance = aws_instance.windows_server.id
  domain   = "vpc"
  
  tags = {
    Name = "${var.project_name}-windows-server-eip"
  }
}

# Security group for Windows Server
resource "aws_security_group" "windows_server" {
  name        = "${var.project_name}-windows-server-sg"
  description = "Security group for Windows Server hosting Keeper Bridge"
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

  # LDAP access
  ingress {
    from_port   = 389
    to_port     = 389
    protocol    = "tcp"
    cidr_blocks = var.allowed_ldap_cidrs
    description = "LDAP access"
  }

  # LDAPS access
  ingress {
    from_port   = 636
    to_port     = 636
    protocol    = "tcp"
    cidr_blocks = var.allowed_ldap_cidrs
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