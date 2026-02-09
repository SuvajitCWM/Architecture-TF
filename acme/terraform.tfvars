region_backend = "ap-south-1"
environment       = "PROD"
project_name   = "Electrosteel-Castings"
target_account_id = "575877962604"

########################################
# VPC
########################################
vpc_name             = "Electrosteel-Castings"
vpc_cidr             = "10.226.0.0/16"
single_nat_gateway   = "true"
enable_nat_gateway   = "true"
enable_dns_hostnames = "true"
enable_dns_support   = "true"
vpc_tags = {
  "Layer" = "Gateway"
}
vpc_flowlog_bucket = "Electrosteel-Castings-prod-vpcflowlog"

########################################################################
# KMS
########################################################################
kms_tags = {
  "Layer" = "Security"
}
kms_region                  = "ap-south-1"
key_description             = "Electrosteel-Castings Prod Customer Managed Key"
key_aliases                 = ["Electrosteel-Castings-Prod-CMK"]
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
ec2_pritunl_name     = "Electrosteel-Castings-PRITUNL"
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

cred_bucketName                    = "Electrosteel-Castings-prod-credentials"
bucketTags = {
  "Layer" = "Storage"
}

########################################
# APP
########################################
ec2_app_name     = "Electrosteel-Castings-app"
ec2_app_ingress_rules = [
  {
    cidr_blocks = ["10.226.0.0/16"]
    from_port   = 2223
    protocol    = "tcp"
    to_port     = 2223
  },
  {
    cidr_blocks = ["10.226.0.0/16"]
    from_port   = 21
    protocol    = "tcp"
    to_port     = 21
  },
  {
    source_security_group_id = "alb_security_group"
    from_port                = 8080
    protocol                 = "tcp"
    to_port                  = 8080
  },
  {
    source_security_group_id = "alb_security_group"
    from_port                = 8443
    protocol                 = "tcp"
    to_port                  = 8443
  }
]
ec2_app_egress_rules = [{
  cidr_blocks = ["0.0.0.0/0"]
  from_port   = 0
  protocol    = "-1"
  to_port     = 0
}]
ec2_app_ami_id         = "ami-0b7a4e78d87b63e80"
ec2_app_instance_type  = "t3a.xlarge"
ec2_app_volume_type    = "gp3"
ec2_app_volume_size    = "60"
ec2_app_root_encrypted = true
ec2_app_tags = {
  "Layer" = "App"
}
ec2_app_termination_protection = true
# ec2_app_iam_instance_profile   = "CWMIAMROLE-InstanceProfile-rEMu7z8991ZX"


########################################
# Database
########################################
ec2_database_name     = "Electrosteel-Castings-DATABASE"
ec2_database_ingress_rules = [
  {
    cidr_blocks = ["10.226.0.0/16"]
    from_port   = 49152
    protocol    = "tcp"
    to_port     = 65535
  },
  {
    cidr_blocks = ["10.226.0.0/16"]
    from_port   = 27017
    protocol    = "tcp"
    to_port     = 27017
  },
  {
    cidr_blocks = ["10.226.0.0/16"]
    from_port   = 21
    protocol    = "tcp"
    to_port     = 21
  },
  {
    cidr_blocks = ["10.226.0.0/16"]
    from_port   = 2223
    protocol    = "tcp"
    to_port     = 2223
  },
  {
    cidr_blocks = ["10.226.0.0/16"]
    from_port   = 3306
    protocol    = "tcp"
    to_port     = 3306
  }
]
ec2_database_egress_rules = [{
  cidr_blocks = ["0.0.0.0/0"]
  from_port   = 0
  protocol    = "-1"
  to_port     = 0
}]
ec2_database_ami_id         = "ami-00b53bd0f0befddd8"
ec2_database_instance_type  = "t3a.xlarge"
ec2_database_volume_type    = "gp3"
ec2_database_volume_size    = "150"
ec2_database_root_encrypted = true
ec2_database_tags = {
  "Layer" = "DB"
}
ec2_database_termination_protection = true
# ec2_database_iam_instance_profile   = "CWMIAMROLE-InstanceProfile-rEMu7z8991ZX"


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