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
ec2_pritunl_ami_id         = "ami-00ed15fe59733a067"
ec2_pritunl_instance_type  = "t3a.micro"
ec2_pritunl_volume_type    = "gp3"
ec2_pritunl_volume_size    = "20"
ec2_pritunl_root_encrypted = true
ec2_pritunl_tags = {
  "Layer" = "Gateway"
}
ec2_pritunl_termination_protection = true
ec2_pritunl_iam_instance_profile   = "CWMIAMROLE-InstanceProfile-SzE1licxozmr"
cred_bucketName                    = "eleve-diamonds-prod-credentials"
bucketTags = {
  "Layer" = "Storage"
}

########################################
# ERP
########################################
ec2_erp_name     = "Eleve-Diamonds-ERP"
ec2_erp_ingress_rules = [
  {
    cidr_blocks = ["10.80.0.0/16"]
    from_port   = 2223
    protocol    = "tcp"
    to_port     = 2223
  },
  {
    cidr_blocks = ["10.80.0.0/16"]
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
ec2_erp_egress_rules = [{
  cidr_blocks = ["0.0.0.0/0"]
  from_port   = 0
  protocol    = "-1"
  to_port     = 0
}]
ec2_erp_ami_id         = "ami-0c28c1bf324824b1c"
ec2_erp_instance_type  = "t3a.xlarge"
ec2_erp_volume_type    = "gp3"
ec2_erp_volume_size    = "60"
ec2_erp_root_encrypted = true
ec2_erp_tags = {
  "Layer" = "App"
}
ec2_erp_termination_protection = true
ec2_erp_iam_instance_profile   = "CWMIAMROLE-InstanceProfile-SzE1licxozmr"

########################################
# Reporting
########################################
ec2_reporting_name     = "Eleve-Diamonds-REPORTING"
ec2_reporting_ingress_rules = [
  {
    cidr_blocks = ["10.80.0.0/16"]
    from_port   = 2223
    protocol    = "tcp"
    to_port     = 2223
  },
  {
    cidr_blocks = ["10.80.0.0/16"]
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
ec2_reporting_egress_rules = [{
  cidr_blocks = ["0.0.0.0/0"]
  from_port   = 0
  protocol    = "-1"
  to_port     = 0
}]
ec2_reporting_ami_id         = "ami-064b3f57394752bf7"
ec2_reporting_instance_type  = "t3a.xlarge"
ec2_reporting_volume_type    = "gp3"
ec2_reporting_volume_size    = "60"
ec2_reporting_root_encrypted = true
ec2_reporting_tags = {
  "Layer" = "Gateway"
}
ec2_reporting_termination_protection = true
ec2_reporting_iam_instance_profile   = "CWMIAMROLE-InstanceProfile-SzE1licxozmr"

########################################
# Database
########################################
ec2_database_name     = "Eleve-Diamonds-DATABASE"
ec2_database_ingress_rules = [
  {
    cidr_blocks = ["10.80.0.0/16"]
    from_port   = 49152
    protocol    = "tcp"
    to_port     = 65535
  },
  {
    cidr_blocks = ["10.80.0.0/16"]
    from_port   = 27017
    protocol    = "tcp"
    to_port     = 27017
  },
  {
    cidr_blocks = ["10.80.0.0/16"]
    from_port   = 21
    protocol    = "tcp"
    to_port     = 21
  },
  {
    cidr_blocks = ["10.80.0.0/16"]
    from_port   = 2223
    protocol    = "tcp"
    to_port     = 2223
  },
  {
    cidr_blocks = ["10.80.0.0/16"]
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
ec2_database_ami_id         = "ami-09404732b0fd9e778"
ec2_database_instance_type  = "t3a.xlarge"
ec2_database_volume_type    = "gp3"
ec2_database_volume_size    = "150"
ec2_database_root_encrypted = true
ec2_database_tags = {
  "Layer" = "DB"
}
ec2_database_termination_protection = true
ec2_database_iam_instance_profile   = "CWMIAMROLE-InstanceProfile-SzE1licxozmr"

########################################
# ALB
########################################
alb_name = "Eleve-Diamonds-ALB"
alb_tags = {
  "Layer" = "Gateway"
}
alb_egress_rules = [{
  cidr_blocks = ["0.0.0.0/0"]
  from_port   = 0
  protocol    = "-1"
  to_port     = 0
}]
alb_ingress_rules = [
  {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 80
    protocol    = "tcp"
    to_port     = 80
  },
  {
    cidr_blocks = ["0.0.0.0/0"]
    from_port   = 443
    protocol    = "tcp"
    to_port     = 443
  }
]
alb_access_log_bucket = "eleve-diamonds-prod-alb-access-logs"

########################################
# WAF
########################################
waf_enable_reputation_list           = true
waf_enable_anonymous_ip              = true
waf_enable_linux_rule_set            = true
waf_enable_sql_rule_set              = true
waf_enable_admin_protection_rule_set = true
waf_enable_logging                   = true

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
enable_alb_alarms           = true
disk_critical_threshold     = 95
alb_5xx_error_threshold     = 1
alb_4xx_error_threshold     = 10