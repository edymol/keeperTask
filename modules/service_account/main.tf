resource "null_resource" "service_account_creation" {
  # Use a trigger to ensure this runs when needed
  triggers = {
    domain_controller_id = var.domain_controller_id
    service_account_name = var.service_account_name
  }

  # Use a connection to the domain controller, tunneled through the bastion host
  connection {
    type     = "winrm"
    host     = var.domain_controller_private_ip
    user     = "Administrator"
    password = var.admin_password
    timeout  = "30m"
    https    = false
    insecure = true
    port     = 5985

    # --- Bastion tunnel configuration ---
    bastion_host        = var.bastion_public_ip
    bastion_user        = "ec2-user"
    bastion_private_key = file("${path.root}/${var.project_name}-key.pem")
  }

  # Create the service account using a remote PowerShell script
  provisioner "remote-exec" {
    inline = [
      <<-EOT
      powershell -Command {
        $timeout = New-TimeSpan -Minutes 15
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        $adReady = $false

        Write-Host "Waiting for Active Directory services to become available..."

        while (-not $adReady -and $stopwatch.Elapsed -lt $timeout) {
            try {
                Get-ADDomain -ErrorAction Stop
                $adReady = $true
                Write-Host "Success: Active Directory is ready."
            }
            catch {
                Write-Host "Active Directory not ready yet, waiting 30 seconds..."
                Start-Sleep -Seconds 30
            }
        }

        if (-not $adReady) {
            Write-Error "Timeout reached: Active Directory did not become available."
            exit 1
        }

        # --- Create the Service Account ---
        Write-Host "Creating service account: ${var.service_account_name}..."
        $$securePassword = ConvertTo-SecureString '${var.service_account_password}' -AsPlainText -Force
        New-ADUser -Name '${var.service_account_name}' `
                   -SamAccountName '${var.service_account_name}' `
                   -UserPrincipalName '${var.service_account_name}@${var.domain_name}' `
                   -Enabled $$true `
                   -AccountPassword $$securePassword `
                   -PasswordNeverExpires $$true `
                   -Description 'Service account for Keeper Bridge'

        Write-Host "Adding service account to Domain Users group..."
        Add-ADGroupMember -Identity 'Domain Users' -Members '${var.service_account_name}'

        Write-Host "Service account configuration complete."
      }
      EOT
    ]
  }
}