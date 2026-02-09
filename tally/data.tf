data "aws_partition" "current" {}
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_availability_zones" "available" {}

####################################################################
# IAM Instance Profile
####################################################################
data "aws_iam_instance_profiles" "cwmrole" {
  role_name = "CWMManagedInstanceRole"
}

####################################################################
# IAM Policy
####################################################################
# IAM policy document for VPC Flowlog logging to S3
data "aws_iam_policy_document" "flow_log_s3" {
  statement {
    sid = "AWSLogDeliveryWrite"
    principals {
      type        = "Service"
      identifiers = ["delivery.logs.amazonaws.com"]
    }
    actions = ["s3:PutObject"]
    resources = ["arn:aws:s3:::${local.vpc_flowlog_bucket}/AWSLogs/*"]
  }
  statement {
    sid = "AWSLogDeliveryAclCheck"
    principals {
      type        = "Service"
      identifiers = ["delivery.logs.amazonaws.com"]
    }
    actions = ["s3:GetBucketAcl"]
    resources = ["arn:aws:s3:::${local.vpc_flowlog_bucket}"]
  }
}

# # IAM policy document for ALB logging to S3
# data "aws_iam_policy_document" "access_log_s3" {
#   version = "2012-10-17"
#   policy_id = "AWSLogDeliveryWrite20150319"
#   statement {
#     sid    = "ALB-logs"
#     effect = "Allow"
#     principals {
#       type        = "AWS"
#       identifiers = ["arn:aws:iam::718504428378:root"]
#     }
#     actions = [
#       "s3:PutObject"
#     ]
#     resources = [
#       "arn:aws:s3:::${local.alb_access_log_bucket}/AWSLogs/${data.aws_caller_identity.current.account_id}/*"
#     ]
#   }
# }

# # IAM policy document for WAF logging to S3
# data "aws_iam_policy_document" "waf_log_s3" {
#   statement {
#     sid    = "AWSLogDeliveryWrite"
#     effect = "Allow"
    
#     principals {
#       type        = "Service"
#       identifiers = ["delivery.logs.amazonaws.com"]
#     }
    
#     actions = [
#       "s3:PutObject",
#       "s3:GetBucketAcl"
#     ]
    
#     resources = [
#       "arn:aws:s3:::${local.waf_log_bucket}",
#       "arn:aws:s3:::${local.waf_log_bucket}/*"
#     ]
#   }
# }

data "aws_iam_policy_document" "cloudtrail_log_s3" {
  statement {
    sid    = "AWSCloudTrailAclCheck"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions   = ["s3:GetBucketAcl"]
    resources = [module.cloudtrail_bucket.s3_bucket_arn]
    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = ["arn:${data.aws_partition.current.partition}:cloudtrail:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:trail/${local.project_name}-Trail"]
    }
  }

  statement {
    sid    = "AWSCloudTrailWrite"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions   = ["s3:PutObject"]
    resources = ["${module.cloudtrail_bucket.s3_bucket_arn}/AWSLogs/${data.aws_caller_identity.current.account_id}/*"]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = ["arn:${data.aws_partition.current.partition}:cloudtrail:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:trail/${local.project_name}-Trail"]
    }
  }
}

