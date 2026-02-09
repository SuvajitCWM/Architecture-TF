region_backend = "ap-south-1"
environment       = "PROD"
project_name   = "Eleve-Diamonds"
target_account_id = "575877962604"

########################################
# VPC
########################################
vpc_name             = "Eleve-Diamonds"
vpc_cidr             = "10.200.0.0/16"
single_nat_gateway   = "false"
enable_nat_gateway   = "false"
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
cred_bucketName                    = "eleve-diamonds-prod-credentials"
bucketTags = {
  "Layer" = "Storage"
}

########################################
# INFOMATICS
########################################
ec2_infomatics_name     = "Eleve-Diamonds"
ec2_infomatics_ingress_rules = [
  {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 2223
    protocol    = "tcp"
    to_port     = 2223
  },
  {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 3339
    protocol    = "tcp"
    to_port     = 3339
  },
  {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 4443
    protocol    = "tcp"
    to_port     = 4443
  },
  {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 8888
    protocol    = "tcp"
    to_port     = 8888
  },
  {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 7777
    protocol    = "tcp"
    to_port     = 7777
  },
  {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 22
    protocol    = "tcp"
    to_port     = 22
  },
  {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 1521
    protocol    = "tcp"
    to_port     = 1521
  }
]
ec2_infomatics_egress_rules = [{
  cidr_blocks = ["0.0.0.0/0"]
  from_port   = 0
  protocol    = "-1"
  to_port     = 0
}]
ec2_infomatics_ami_id         = "ami-054c5cacbe7e88e0d"
ec2_infomatics_instance_type  = "m6a.xlarge"
ec2_infomatics_volume_type    = "gp3"
ec2_infomatics_volume_size    = "400"
ec2_infomatics_root_encrypted = true
ec2_infomatics_tags = {
  "Layer" = "App"
}
ec2_infomatics_termination_protection = true
# ec2_infomatics_iam_instance_profile   = "CWMIAMROLE-InstanceProfile-rEMu7z8991ZX"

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
