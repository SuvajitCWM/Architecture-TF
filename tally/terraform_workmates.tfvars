region_backend = "ap-south-1"
environment       = "PROD"
project_name   = "Eleve-Diamonds"
target_account_id = "575877962604"

########################################
# VPC
########################################
vpc_name             = "Eleve-Diamonds"
vpc_cidr             = "10.200.0.0/16"
single_nat_gateway   = "true"
enable_nat_gateway   = "true"
enable_dns_hostnames = "true"
enable_dns_support   = "true"
vpc_tags = {
  "Layer" = "Gateway"
}
vpc_flowlog_bucket = "eleve-diamonds-prod-vpcflowlog"

########################################################################
# KMS
########################################################################
kms_tags = {
  "Layer" = "Security"
}
kms_region                  = "ap-south-1"
key_description             = "Eleve-Diamonds Prod Customer Managed Key"
key_aliases                 = ["Eleve-Diamonds-Prod-CMK"]
key_deletion_window_in_days = 7
key_usage                   = "ENCRYPT_DECRYPT"
key_user_list = [
  "arn:aws:iam::575877962604:role/Workmates-SSO-L2SupportRole",
  "arn:aws:iam::575877962604:role/Workmates-SSO-AdminRole",
  "arn:aws:iam::575877962604:role/CWMManagedInstanceRole"
]
key_administrators_list = [
  "arn:aws:iam::575877962604:role/Workmates-SSO-AdminRole",
  "arn:aws:iam::575877962604:role/Workmates-SSO-L2SupportRole"
]
enable_multi_region = false
enable_key_rotation = false
enable_key          = true

########################################
# Pritunl
########################################
ec2_pritunl_name     = "Eleve-Diamonds-PRITUNL"
ec2_pritunl_ingress_rules = [
  {
    cidr_blocks = ["15.206.48.168/32"]
    from_port   = 443
    protocol    = "tcp"
    to_port     = 443
  },
  {
    cidr_blocks = ["10.3.1.105/32"]
    from_port   = 443
    protocol    = "tcp"
    to_port     = 443
  },
  {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 1094
    protocol    = "udp"
    to_port     = 1094
  },
  {
    cidr_blocks = ["15.206.48.168/32"]
    from_port   = 2223
    protocol    = "tcp"
    to_port     = 2223
  },
  {
    cidr_blocks = ["10.3.1.105/32"]
    from_port   = 2223
    protocol    = "tcp"
    to_port     = 2223
  },

]
ec2_pritunl_egress_rules = [{
  cidr_blocks = ["0.0.0.0/0"]
  from_port   = 0
  protocol    = "-1"
  to_port     = 0
}]
ec2_pritunl_ami_id         = "ami-01760eea5c574eb86"
ec2_pritunl_instance_type  = "t3a.micro"
ec2_pritunl_volume_type    = "gp3"
ec2_pritunl_volume_size    = "20"
ec2_pritunl_root_encrypted = true
ec2_pritunl_tags = {
  "Layer" = "Gateway"
}
ec2_pritunl_termination_protection = true
# ec2_pritunl_iam_instance_profile   = "CWMIAMROLE-InstanceProfile-rEMu7z8991ZX"

cred_bucketName                    = "eleve-diamonds-prod-credentials"
bucketTags = {
  "Layer" = "Storage"
}

########################################
# tally
########################################
ec2_tally_name     = "Eleve-Diamonds-tally"
ec2_tally_ingress_rules = [
  {
    source_security_group_id = "pritunl_security_group"
    from_port   = 3339
    protocol    = "tcp"
    to_port     = 3339
  },
  {
    source_security_group_id = "pritunl_security_group"
    from_port   = 21
    protocol    = "tcp"
    to_port     = 21
  }
]
ec2_tally_egress_rules = [{
  cidr_blocks = ["0.0.0.0/0"]
  from_port   = 0
  protocol    = "-1"
  to_port     = 0
}]
ec2_tally_ami_id         = "ami-089e0600a8bb6d176"
ec2_tally_instance_type  = "t3a.xlarge"
ec2_tally_volume_type    = "gp3"
ec2_tally_volume_size    = "60"
ec2_tally_root_encrypted = true
ec2_tally_tags = {
  "Layer" = "App"
}
ec2_tally_termination_protection = true

########################################
# CloudWatch Monitoring
########################################
monitoring_email            = "impl@cloudworkmates.com"
cpu_warning_threshold       = 85
cpu_critical_threshold      = 95
memory_warning_threshold    = 85
memory_critical_threshold   = 95
disk_warning_threshold      = 85
enable_memory_disk_alarms   = true
enable_ebs_alarms           = true
disk_critical_threshold     = 95
alb_5xx_error_threshold     = 1
alb_4xx_error_threshold     = 10
