# ########################################################################
# # Key Pairs
# ########################################################################
# output "pritunl_key_pair_name" {
#   description = "The name of the Pritunl key pair"
#   value       = aws_key_pair.pritunl_key.key_name
# }

# output "erp_key_pair_name" {
#   description = "The name of the ERP key pair"
#   value       = aws_key_pair.erp_key.key_name
# }

# output "reporting_key_pair_name" {
#   description = "The name of the Reporting key pair"
#   value       = aws_key_pair.reporting_key.key_name
# }

# output "database_key_pair_name" {
#   description = "The name of the Database key pair"
#   value       = aws_key_pair.database_key.key_name
# }

# output "private_keys_location" {
#   description = "Location of private key files"
#   value       = "Private keys are stored in ../keys/ directory"
# }

# ########################################################################
# # WAF
# ########################################################################
# output "waf_web_acl_arn" {
#   description = "The ARN of the WAF WebACL"
#   value       = module.waf.web_acl_arn
# }

# output "waf_web_acl_id" {
#   description = "The ID of the WAF WebACL"
#   value       = module.waf.web_acl_id
# }

# output "waf_log_bucket_name" {
#   description = "The name of the S3 bucket for WAF logs"
#   value       = module.waf-log-bucket.s3_bucket_id
# }

# output "waf_log_bucket_arn" {
#   description = "The ARN of the S3 bucket for WAF logs"
#   value       = module.waf-log-bucket.s3_bucket_arn
# }

# ########################################################################
# # VPC
# ########################################################################
# output "vpc_id" {
#   value = module.vpc.vpc_id
# }
# output "vpc_cidr" {
#   value = module.vpc.vpc_cidr_block
# }
# output "vpc_private_subnets" {
#   value = module.vpc.private_subnets
# }
# output "vpc_public_subnets" {
#   value = module.vpc.public_subnets
# }
# output "vpc_database_subnets" {
#   value = module.vpc.database_subnets
# }
# output "vpc_public_route_table" {
#   value = module.vpc.public_route_table_ids
# }
# output "vpc_private_route_table" {
#   value = module.vpc.private_route_table_ids
# }
# output "vpc_az" {
#   value = module.vpc.azs
# }

# ########################################################################
# # KMS
# ########################################################################
# output "complete_key_arn" {
#   description = "The Amazon Resource Name (ARN) of the key"
#   value       = module.kms_complete.key_arn
# }

# output "complete_key_id" {
#   description = "The globally unique identifier for the key"
#   value       = module.kms_complete.key_id
# }

# output "complete_key_policy" {
#   description = "The IAM resource policy set on the key"
#   value       = module.kms_complete.key_policy
# }

# output "complete_external_key_expiration_model" {
#   description = "Whether the key material expires. Empty when pending key material import, otherwise `KEY_MATERIAL_EXPIRES` or `KEY_MATERIAL_DOES_NOT_EXPIRE`"
#   value       = module.kms_complete.external_key_expiration_model
# }

# output "complete_external_key_state" {
#   description = "The state of the CMK"
#   value       = module.kms_complete.external_key_state
# }

# output "complete_external_key_usage" {
#   description = "The cryptographic operations for which you can use the CMK"
#   value       = module.kms_complete.external_key_usage
# }

# output "complete_aliases" {
#   description = "A map of aliases created and their attributes"
#   value       = module.kms_complete.aliases
# }

# output "complete_grants" {
#   description = "A map of grants created and their attributes"
#   value       = module.kms_complete.grants
#   sensitive   = true
# }

# output "sns_topic_arn" {
#   description = "ARN of the SNS topic for CloudWatch alarms"
#   value       = aws_sns_topic.cloudwatch_alarms.arn
# }

# output "cloudwatch_alarms_created" {
#   description = "List of CloudWatch alarms created"
#   value = {
#     ec2_resource_alarms    = keys(aws_cloudwatch_metric_alarm.ec2_resource_alarms)
#     ec2_disk_alarms        = keys(aws_cloudwatch_metric_alarm.ec2_disk_alarms)
#     ec2_status_alarms      = keys(aws_cloudwatch_metric_alarm.ec2_status_check_alarms)
#     ebs_status_alarms      = keys(aws_cloudwatch_metric_alarm.ebs_status_check_alarms)
#     alb_alarms            = keys(aws_cloudwatch_metric_alarm.alb_alarms)
#   }
# }
