# Keeper Bridge Infrastructure

This Terraform configuration sets up the infrastructure required for hosting the Keeper Bridge service on Windows Server with Active Directory integration.

## Components

The infrastructure consists of the following components:

1. **Windows Server**: A Windows Server (2016 or newer) to host the Keeper Bridge service. The Keeper Bridge software is automatically downloaded and installed from https://keepersecurity.com/bridge/KeeperBridge.zip.
2. **Domain Controller**: A Windows Server configured as a Domain Controller for Active Directory.
3. **Service Account**: A dedicated service account with read-only access to Active Directory (Domain Users group membership).

## Prerequisites

- AWS account with appropriate permissions
- Terraform 1.0.0 or newer
- AWS CLI configured with appropriate credentials

## Usage

1. Clone this repository
2. Navigate to the `keeperTask` directory
3. Create a `terraform.tfvars` file with your specific values (see example below)
4. Initialize Terraform: `terraform init`
5. Apply the configuration: `terraform apply`

### Example terraform.tfvars

```hcl
project_name           = "keeper-bridge"
aws_region             = "eu-west-1"
vpc_cidr_block         = "10.0.0.0/16"
public_subnet_cidrs    = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs   = ["10.0.3.0/24", "10.0.4.0/24"]
availability_zones     = ["eu-west-1a", "eu-west-1b"]
windows_ami_id         = "ami-xxxxxxxxxxxxxxxxx" # Windows Server 2016 or newer
instance_type          = "t3.medium"
# key_name            = "your-key-pair-name"  # Optional: auto-generated if not provided
admin_password         = "YourSecurePassword123!"
domain_name            = "yourdomain.local"
safe_mode_password     = "YourSecureSafeModePassword123!"
service_account_name   = "keeper_bridge_svc"
service_account_password = "YourSecureServiceAccountPassword123!"
```

## Network Requirements

The configuration sets up the following network access:

- The Bridge server can reach the Domain Controller over port 389 (LDAP) or 636 (LDAPS)
- The Bridge server can reach Keeper's cloud servers via the internet on port 443 (HTTPS)
- RDP access (port 3389) is available for administration

## Security Considerations

- All passwords are marked as sensitive in Terraform and will not be displayed in logs
- Security groups are configured to allow only necessary traffic
- It's recommended to use a bastion host for secure access to the servers
- SSH key pairs are automatically generated and saved locally for secure access

### SSH Key Pair

The configuration automatically generates a new RSA key pair (4096 bits) for secure SSH access:

- The private key is saved to `<project_name>-key.pem` in the project directory
- The public key is saved to `<project_name>-key.pub` in the project directory
- The private key file permissions are set to 0400 (read-only for the owner)
- You can use this key to SSH into the bastion host

## Post-Deployment Steps

After deploying the infrastructure:

1. Connect to the Windows Server via RDP using the bastion host
   ```
   ssh -i <project_name>-key.pem ec2-user@<bastion-public-ip>
   ```
   Then use an RDP client to connect to the Windows Server's private IP

2. The Keeper Bridge software is automatically downloaded and installed during provisioning
   - The software is downloaded from https://keepersecurity.com/bridge/KeeperBridge.zip
   - It's configured to run as a scheduled task that starts automatically
   - The configuration file is created with the correct domain controller and service account details

3. Verify the Keeper Bridge service is running properly
   - Check the Task Scheduler to ensure the KeeperBridge task is running
   - Review any logs in the C:\KeeperBridge directory
   - Test the connection to your Keeper Admin Console

## Modules

### windows_server

This module creates a Windows Server instance with the necessary security groups and networking configuration to host the Keeper Bridge service. It automatically downloads and installs the Keeper Bridge software from https://keepersecurity.com/bridge/KeeperBridge.zip, configures it to run as a scheduled task, and sets up the connection to the Domain Controller using the service account credentials.

### domain_controller

This module creates a Windows Server instance and promotes it to a Domain Controller with Active Directory Domain Services.

### service_account

This module creates a service account in Active Directory with read-only access for the Keeper Bridge service. The account is added to the Domain Users group, which provides sufficient permissions for Keeper Bridge to read the Active Directory structure. The account is configured with a secure password and set to never expire.

## Keeper Bridge Software

The Keeper Bridge software is automatically downloaded from https://keepersecurity.com/bridge/KeeperBridge.zip during the Windows Server provisioning. This software provides the following functionality:

- Synchronizes your Active Directory users and groups with Keeper
- Enables SSO (Single Sign-On) capabilities
- Automates user provisioning and deprovisioning

### Requirements

- **Service Account Permissions**: The service account only needs read-only access to Active Directory. Membership in the Domain Users group is sufficient.
- **Network Access**: 
  - Outbound access to Keeper's cloud servers on port 443 (HTTPS)
  - Access to the Domain Controller on port 389 (LDAP) or 636 (LDAPS)
- **Windows Server**: Windows Server 2016 or newer is recommended

### Configuration

The Keeper Bridge is configured automatically with:
- Connection to your Domain Controller
- Service account credentials for AD access
- Appropriate base DN for your domain
- Scheduled task to run as a service


# Terraform Project Setup

## Changes Made

1. Fixed the VPC module reference in main.tf from `../terraform/vpc` to `./modules/vpc`
2. Created a new VPC module in the `modules/vpc` directory with the following files:
    - main.tf: Defines the VPC, subnets, internet gateway, NAT gateway, route tables, and bastion host
    - variables.tf: Defines all input variables required by the module
    - outputs.tf: Exposes necessary outputs from the module
    - versions.tf: Specifies required Terraform and provider versions
3. Fixed timeout issues in the service_account module:
    - Increased the WinRM connection timeout from 15 minutes to 30 minutes
    - Added robust retry logic to the PowerShell script for creating the service account
    - Implemented proper error handling and status reporting
4. Fixed the invalid AMI ID issue:
    - Updated the bastion_ami value in terraform.tfvars to a valid Amazon Linux 2023 AMI for eu-west-1 region
5. Fixed the remote-exec provisioner issue in the service_account module:
    - Simplified the PowerShell commands in the remote-exec provisioner
    - Split the complex PowerShell script into multiple separate commands
    - Removed empty strings and improved error handling
6. Fixed the missing bastion_public_ip parameter in the service_account module:
    - Added the bastion_public_ip parameter to the service_account module declaration
    - Fixed the key file reference in the remote-exec provisioner
    - Added project_name variable to the service_account module for proper key file referencing

## Recommendations for Future Module Management

1. Keep all modules in the `modules` directory for consistency and easier maintenance
2. Use relative paths with `./modules/` prefix for module references in the main configuration
3. Ensure each module has proper documentation in its files
4. Consider using a module registry or Git repositories for shared modules
5. Use version constraints for modules from external sources

## Usage

To initialize and use this Terraform project:

```bash
terraform init
terraform plan
terraform apply
```

The terraform init command now runs successfully, confirming that the project structure is correct.

## Troubleshooting

If you encounter issues during deployment:

1. **WinRM Connection Timeouts**: The service account creation process may take time as it depends on Active Directory being fully operational. The script now includes retry logic and increased timeouts to handle this.

2. **Invalid AMI IDs**: If you deploy in a different region, make sure to update the AMI IDs in terraform.tfvars to ones that are valid for your region. The current AMIs are configured for eu-west-1.

3. **Domain Controller Connectivity**: Ensure that the network security groups and routing are properly configured to allow WinRM traffic between resources.