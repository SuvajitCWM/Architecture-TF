variable "region_backend" {
  type = string
}

variable "environment" {
  type = string
}

variable "project_name" {
  type = string
}

variable "target_account_id" {
  description = "The AWS account ID where resources will be deployed"
  type        = string
}

########################################################################
# VPC
########################################################################

variable "vpc_name" {
  description = "The name of the project."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "single_nat_gateway" {
  description = "Whether to create a single NAT Gateway in the first public subnet."
  type        = bool
}

variable "enable_nat_gateway" {
  description = "Whether to create NAT Gateways for each private subnet."
  type        = bool
}

variable "enable_dns_hostnames" {
  description = "Whether instances with public IP addresses should get corresponding DNS hostnames."
  type        = bool
}

variable "enable_dns_support" {
  description = "Whether the VPC should have DNS support."
  type        = bool
}

variable "vpc_tags" {
  type = map(string)
}

variable "vpc_flowlog_bucket" {
  type    = string
  default = "toucan-uat-vpc-flowlog-bucket"
}

#######################################################################
# KMS
#######################################################################

variable "kms_tags" {
  type = map(string)
}

variable "kms_region" {
  type = string
}

variable "key_description" {
  type = string
}

variable "key_aliases" {
  type = list(string)
}

variable "key_deletion_window_in_days" {
  type = number
}

variable "key_usage" {
  type = string
}

variable "key_user_list" {
  type = list(string)
}

variable "key_administrators_list" {
  type = list(string)
}

variable "enable_multi_region" {
  type = bool
}

variable "enable_key_rotation" {
  type = bool
}

variable "enable_key" {
  type = bool
}

########################################################################
# PRITUNL
########################################################################

variable "ec2_pritunl_name" {
  type = string
}

variable "ec2_pritunl_ingress_rules" {
  description = "List of ingress rules"
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = []
}

variable "ec2_pritunl_egress_rules" {
  description = "List of egress rules"
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = []
}

variable "ec2_pritunl_ami_id" {
  type = string
}

variable "ec2_pritunl_instance_type" {
  type = string
}

variable "ec2_pritunl_volume_type" {
  type = string
}

variable "ec2_pritunl_volume_size" {
  type = string
}

variable "ec2_pritunl_root_encrypted" {
  type = bool
}

variable "ec2_pritunl_tags" {
  type = map(string)
}

variable "ec2_pritunl_termination_protection" {
  type = bool
}


variable "cred_bucketName" {
  type = string
}

variable "bucketTags" {
  type = map(string)
}

########################################################################
# tally
########################################################################

variable "ec2_tally_name" {
  type = string
}

variable "ec2_tally_ingress_rules" {
  description = "List of ingress rules"
  type = list(object({
    from_port                = number
    to_port                  = number
    protocol                 = string
    cidr_blocks              = optional(list(string))
    source_security_group_id = optional(string)
  }))
  default = []
}

variable "ec2_tally_egress_rules" {
  description = "List of egress rules"
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = []
}

variable "ec2_tally_ami_id" {
  type = string
}

variable "ec2_tally_instance_type" {
  type = string
}

variable "ec2_tally_volume_type" {
  type = string
}

variable "ec2_tally_volume_size" {
  type = string
}

variable "ec2_tally_root_encrypted" {
  type = bool
}

variable "ec2_tally_tags" {
  type = map(string)
}

variable "ec2_tally_termination_protection" {
  type = bool
}


# ########################################################################
# # REPORTING
# ########################################################################

# variable "ec2_reporting_name" {
#   type = string
# }

# variable "ec2_reporting_ingress_rules" {
#   description = "List of ingress rules"
#   type = list(object({
#     from_port                = number
#     to_port                  = number
#     protocol                 = string
#     cidr_blocks              = optional(list(string))
#     source_security_group_id = optional(string)
#   }))
#   default = []
# }

# variable "ec2_reporting_egress_rules" {
#   description = "List of egress rules"
#   type = list(object({
#     from_port   = number
#     to_port     = number
#     protocol    = string
#     cidr_blocks = list(string)
#   }))
#   default = []
# }

# variable "ec2_reporting_ami_id" {
#   type = string
# }

# variable "ec2_reporting_instance_type" {
#   type = string
# }

# variable "ec2_reporting_volume_type" {
#   type = string
# }

# variable "ec2_reporting_volume_size" {
#   type = string
# }

# variable "ec2_reporting_root_encrypted" {
#   type = bool
# }

# variable "ec2_reporting_tags" {
#   type = map(string)
# }

# variable "ec2_reporting_termination_protection" {
#   type = bool
# }

# # variable "ec2_reporting_iam_instance_profile" {
# #   type = string
# # }

# ########################################################################
# # DATABASE
# ########################################################################

# # variable "ec2_database_key_name" {
# #   type = string
# # }

# variable "ec2_database_name" {
#   type = string
# }

# variable "ec2_database_ingress_rules" {
#   description = "List of ingress rules"
#   type = list(object({
#     from_port                = number
#     to_port                  = number
#     protocol                 = string
#     cidr_blocks              = optional(list(string))
#     source_security_group_id = optional(string)
#   }))
#   default = []
# }

# variable "ec2_database_egress_rules" {
#   description = "List of egress rules"
#   type = list(object({
#     from_port   = number
#     to_port     = number
#     protocol    = string
#     cidr_blocks = list(string)
#   }))
#   default = []
# }

# variable "ec2_database_ami_id" {
#   type = string
# }

# variable "ec2_database_instance_type" {
#   type = string
# }

# variable "ec2_database_volume_type" {
#   type = string
# }

# variable "ec2_database_volume_size" {
#   type = string
# }

# variable "ec2_database_root_encrypted" {
#   type = bool
# }

# variable "ec2_database_ebs_block_devices" {
#   type    = list(any)
#   default = []
# }

# variable "ec2_database_tags" {
#   type = map(string)
# }

# variable "ec2_database_termination_protection" {
#   type = bool
# }

# # variable "ec2_database_iam_instance_profile" {
# #   type = string
# # }

# ########################################################################
# # ALB
# ########################################################################
# variable "alb_name" {
#   type = string
# }

# variable "alb_tags" {
#   type = map(string)
# }

# variable "alb_access_log_bucket" {
#   type = string
# }

# variable "alb_ingress_rules" {
#   description = "List of ingress rules for the ALB"
#   type = list(object({
#     from_port   = number
#     to_port     = number
#     protocol    = string
#     cidr_blocks = list(string)
#   }))
#   default = []
# }

# variable "alb_egress_rules" {
#   description = "List of egress rules for the ALB"
#   type = list(object({
#     from_port   = number
#     to_port     = number
#     protocol    = string
#     cidr_blocks = list(string)
#   }))
#   default = []
# }

# ########################################################################
# # WAF
# ########################################################################
# variable "waf_enable_reputation_list" {
#   description = "Enable AWS Managed Rules for reputation list"
#   type        = bool
#   default     = true
# }

# variable "waf_enable_anonymous_ip" {
#   description = "Enable AWS Managed Rules for anonymous IP"
#   type        = bool
#   default     = true
# }

# variable "waf_enable_linux_rule_set" {
#   description = "Enable AWS Managed Rules Linux Rule Set"
#   type        = bool
#   default     = true
# }

# variable "waf_enable_sql_rule_set" {
#   description = "Enable AWS Managed Rules SQL Rule Set"
#   type        = bool
#   default     = true
# }

# variable "waf_enable_admin_protection_rule_set" {
#   description = "Enable AWS Managed Rules Admin Protection Rule Set"
#   type        = bool
#   default     = true
# }

# variable "waf_enable_logging" {
#   description = "Enable WAF logging to S3"
#   type        = bool
#   default     = true
# }

########################################################################
# CloudWatch Monitoring Variables
########################################################################

variable "monitoring_email" {
  description = "Email address for CloudWatch alarm notifications"
  type        = string
  default     = "admin@acme.com"
}

variable "cpu_warning_threshold" {
  description = "CPU utilization warning threshold for alarms"
  type        = number
  default     = 85
}

variable "cpu_critical_threshold" {
  description = "CPU utilization critical threshold for alarms"
  type        = number
  default     = 95
}

variable "memory_warning_threshold" {
  description = "Memory utilization warning threshold for alarms"
  type        = number
  default     = 85
}

variable "memory_critical_threshold" {
  description = "Memory utilization critical threshold for alarms"
  type        = number
  default     = 95
}

variable "disk_warning_threshold" {
  description = "Disk utilization warning threshold for alarms"
  type        = number
  default     = 85
}

variable "disk_critical_threshold" {
  description = "Disk utilization critical threshold for alarms"
  type        = number
  default     = 95
}

variable "alb_response_time_threshold" {
  description = "ALB target response time threshold in seconds"
  type        = number
  default     = 5
}

variable "alb_5xx_error_threshold" {
  description = "ALB HTTP 5XX error count threshold"
  type        = number
  default     = 10
}

variable "alb_4xx_error_threshold" {
  description = "ALB HTTP 4XX error count threshold"
  type        = number
  default     = 10
}

variable "alb_request_count_threshold" {
  description = "ALB request count threshold for traffic spike detection"
  type        = number
  default     = 1000
}

variable "enable_ebs_alarms" {
  description = "Enable EBS volume monitoring alarms"
  type        = bool
  default     = true
}

variable "enable_memory_disk_alarms" {
  description = "Enable memory and disk alarms (requires CloudWatch agent)"
  type        = bool
  default     = true
}
