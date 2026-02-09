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
# APP
########################################################################

variable "ec2_app_name" {
  type = string
}

variable "ec2_app_ingress_rules" {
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

variable "ec2_app_egress_rules" {
  description = "List of egress rules"
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = []
}

variable "ec2_app_ami_id" {
  type = string
}

variable "ec2_app_instance_type" {
  type = string
}

variable "ec2_app_volume_type" {
  type = string
}

variable "ec2_app_volume_size" {
  type = string
}

variable "ec2_app_root_encrypted" {
  type = bool
}

variable "ec2_app_tags" {
  type = map(string)
}

variable "ec2_app_termination_protection" {
  type = bool
}


########################################################################
# DATABASE
########################################################################

# variable "ec2_database_key_name" {
#   type = string
# }

variable "ec2_database_name" {
  type = string
}

variable "ec2_database_ingress_rules" {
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

variable "ec2_database_egress_rules" {
  description = "List of egress rules"
  type = list(object({
    from_port   = number
    to_port     = number
    protocol    = string
    cidr_blocks = list(string)
  }))
  default = []
}

variable "ec2_database_ami_id" {
  type = string
}

variable "ec2_database_instance_type" {
  type = string
}

variable "ec2_database_volume_type" {
  type = string
}

variable "ec2_database_volume_size" {
  type = string
}

variable "ec2_database_root_encrypted" {
  type = bool
}

variable "ec2_database_ebs_block_devices" {
  type    = list(any)
  default = []
}

variable "ec2_database_tags" {
  type = map(string)
}

variable "ec2_database_termination_protection" {
  type = bool
}

# variable "ec2_database_iam_instance_profile" {
#   type = string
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

variable "enable_memory_disk_alarms" {
  description = "Enable memory and disk alarms (requires CloudWatch agent)"
  type        = bool
  default     = true
}

variable "enable_ebs_alarms" {
  description = "Enable EBS volume status check alarms"
  type        = bool
  default     = true
}
