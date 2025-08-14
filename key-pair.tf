resource "tls_private_key" "keeper_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "keeper_key_aws" {
  key_name   = "${var.project_name}-key"
  public_key = tls_private_key.keeper_key.public_key_openssh
}

resource "local_file" "keeper_key_pem" {
  content         = tls_private_key.keeper_key.private_key_pem
  filename        = "${path.module}/${var.project_name}-key.pem"
  file_permission = "0400"
}

resource "local_file" "keeper_key_pub" {
  content         = tls_private_key.keeper_key.public_key_openssh
  filename        = "${path.module}/${var.project_name}-key.pub"
  file_permission = "0644"
}