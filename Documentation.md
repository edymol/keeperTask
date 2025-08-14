Keeper Bridge Infrastructure Deployment
Author: [Your Name]

Date: August 13, 2025

Table of Contents
Introduction

Component 1: Conceptual Keeper Bridge Setup

1.1 Prerequisites

1.2 Configuration Decisions

1.3 Installation and Configuration Steps

Component 2: Automated AWS Deployment with Terraform

2.1 Prerequisites

2.2 Security Setup in AWS IAM

2.3 Finding AWS Resource IDs via CLI

2.4 Terraform Configuration (terraform.tfvars)

2.5 Deployment Steps

2.6 Post-Deployment Verification

Troubleshooting

Conclusion

1. Introduction
   This document details the process of deploying the necessary infrastructure for Keeper Bridge. It covers two main components: a conceptual guide to the manual setup and a detailed walkthrough of an automated deployment on AWS using Terraform. The objective is to create a secure, repeatable, and fully documented infrastructure using infrastructure-as-code best practices.

2. Component 1: Conceptual Keeper Bridge Setup
   This section documents the standard, manual process for installing and configuring the Keeper Bridge service in a Windows environment.

### 1.1 Prerequisites
A dedicated Windows Server (2016 or newer).

Administrative access to an Active Directory Domain Controller.

A dedicated service account in Active Directory with read-only permissions.

Network connectivity: The Bridge server must be able to reach the Domain Controller on port 636 (LDAPS) and Keeper's cloud servers on port 443 (HTTPS).

### 1.2 Configuration Decisions
Secure Communication: For security, LDAPS on port 636 is the required method for communicating with the Domain Controller. This ensures that all directory traffic between the Bridge and the DC is encrypted, protecting sensitive user information.

Least Privilege: A dedicated, non-admin service account (keeper_bridge_svc) is used to adhere to the principle of least privilege. Granting the Bridge only the read-only permissions it needs to sync users and groups minimizes the potential impact if the account were ever compromised.

### 1.3 Installation and Configuration Steps
Promote Server to Domain Controller (If Required): For a new lab environment, the first step is to establish an Active Directory domain. This is done via the Server Manager by adding the "Active Directory Domain Services" role.

Create Service Account: In "Active Directory Users and Computers," a new user is created to act as the service account. This account (keeper_bridge_svc) is added to the "Domain Users" group, which provides sufficient read-access for the Bridge.

Install and Configure Keeper Bridge: The Keeper Bridge software is installed on its dedicated server. During configuration, it is pointed at the Domain Controller using the credentials of the service account created in the previous step.

3. Component 2: Automated AWS Deployment with Terraform
   This section documents the automated infrastructure-as-code process followed to deploy the entire environment on AWS.

### 2.1 Prerequisites
An AWS account.

Terraform (v1.0.0 or newer) installed locally.

AWS CLI installed and configured locally.

### 2.2 Security Setup in AWS IAM
To avoid using the highly privileged root account, a dedicated IAM user was created for this deployment. This user was granted permissions via a least-privilege IAM policy, ensuring it could only create the specific resources required for this project.

The following IAM policy, named TerraformKeeperBridgePolicy, was created. The policy restricts the sensitive iam:PassRole permission to a specific role name convention, preventing potential privilege escalation.

IAM Policy JSON:

JSON

{
"Version": "2012-10-17",
"Statement": [
{
"Sid": "AllowTerraformToManageEC2",
"Effect": "Allow",
"Action": [
"ec2:Describe*", "ec2:RunInstances", "ec2:TerminateInstances", "ec2:CreateTags",
"ec2:CreateVpc", "ec2:DeleteVpc", "ec2:CreateSubnet", "ec2:DeleteSubnet",
"ec2:CreateInternetGateway", "ec2:DeleteInternetGateway", "ec2:AttachInternetGateway", "ec2:DetachInternetGateway",
"ec2:CreateRouteTable", "ec2:DeleteRouteTable", "ec2:AssociateRouteTable", "ec2:CreateRoute",
"ec2:CreateSecurityGroup", "ec2:DeleteSecurityGroup", "ec2:AuthorizeSecurityGroupIngress", "ec2:RevokeSecurityGroupIngress"
],
"Resource": "*"
},
{
"Sid": "AllowTerraformToManageIAMRoles",
"Effect": "Allow",
"Action": [
"iam:CreateInstanceProfile", "iam:DeleteInstanceProfile", "iam:AddRoleToInstanceProfile", "iam:RemoveRoleFromInstanceProfile",
"iam:CreateRole", "iam:DeleteRole", "iam:GetRole", "iam:AttachRolePolicy", "iam:DetachRolePolicy"
],
"Resource": "*"
},
{
"Sid": "AllowPassingSpecificRoleToEC2",
"Effect": "Allow",
"Action": "iam:PassRole",
"Resource": "arn:aws:iam::[YOUR_AWS_ACCOUNT_ID]:role/keeper-bridge-*"
}
]
}
A user named terraform-keeper-user was then created and assigned this policy. Programmatic access keys were generated for this user to configure the local AWS CLI.

### 2.3 Finding AWS Resource IDs via CLI
To ensure the correct machine images were used for the eu-west-1 region, the AWS CLI was used to find the latest official AMI IDs.

Command to Find Windows Server 2022 AMI:

Bash

aws ec2 describe-images --region eu-west-1 --owners amazon --filters "Name=name,Values=Windows_Server-2022-English-Full-Base-*" --query "Images | sort_by(@, &CreationDate) | [-1].ImageId" --output text
This command searches for official Windows Server 2022 images in eu-west-1, sorts them by date, and returns the ID of the newest one.

### 2.4 Terraform Configuration (terraform.tfvars)
The terraform.tfvars file was used to define all user-specific variables for the deployment. This separates sensitive data and configuration from the main logic. Passwords have been redacted for security.

Terraform

# Project name
project_name = "keeper-bridge"

# AWS region
aws_region = "eu-west-1"

# VPC configuration
vpc_cidr_block       = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.4.0/24", "10.0.5.0/24"]
availability_zones   = ["eu-west-1a", "eu-west-1b"]

# Bastion host configuration
bastion_ami           = "ami-0a950570c914e6347"
bastion_instance_type = "t2.micro"

# Windows Server configuration
windows_ami_id      = "ami-0c22455850e386307" # Found via AWS CLI
instance_type       = "t3.medium"
admin_password      = "**********"
dc_root_volume_size = 60
ws_root_volume_size = 50

# Active Directory configuration
domain_name        = "keeper.bridge.local"
safe_mode_password = "**********"

# Service account configuration
service_account_name     = "keeper_bridge_svc"
service_account_password = "**********"
### 2.5 Deployment Steps
The standard Terraform workflow was followed to deploy the infrastructure.

terraform init: This command initializes the project, downloading the necessary provider plugins and modules.

terraform plan: This command creates an execution plan, providing a dry run of the resources that will be created. This step was used to verify the configuration before applying any changes.

terraform apply: This command executes the plan, building the infrastructure in AWS. The process took several minutes to complete.

### 2.6 Post-Deployment Verification
After the terraform apply command completed, the deployment was verified. An RDP connection was successfully established to the new Domain Controller instance using the administrator password defined in the variables file.

4. Troubleshooting
   During the process, one primary issue was encountered related to region-specific resources.

Problem: The initial terraform plan failed with an "Invalid AMI ID" error.

Analysis: The windows_ami_id specified in the terraform.tfvars file was for a different AWS region (us-east-1) than the target deployment region (eu-west-1). AMIs are region-specific and cannot be used across regions.

Resolution: The AWS CLI command documented in section 2.3 was used to find the correct and most recent AMI ID for the eu-west-1 region. Updating the terraform.tfvars file with this new ID resolved the issue.

5. Conclusion
   The Keeper Bridge infrastructure was successfully deployed and documented. By leveraging Terraform and AWS, a secure, automated, and repeatable process was established. The final environment includes all necessary components, such as a Domain Controller and a dedicated server for the Keeper Bridge service, all configured according to security best practices like least-privilege access and the use of dedicated service accounts.