################################################################################
# VPC Module
################################################################################

module "vpc" {
  source = "./modules/vpc"

  name = local.vpc_name
  cidr = local.vpc_cidr

  azs             = local.azs
  #private_subnets = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 8, k + 1)]
  public_subnets  = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 8, k + 1)]

  single_nat_gateway = local.single_nat_gateway
  enable_nat_gateway = local.enable_nat_gateway

  enable_dns_hostnames = local.enable_dns_hostnames
  enable_dns_support   = local.enable_dns_support

  enable_flow_log           = true
  flow_log_destination_type = "s3"
  flow_log_destination_arn  = module.vpc-flowlog-bucket.s3_bucket_arn

  tags = local.vpc_tags

  depends_on = [module.vpc-flowlog-bucket]
}

# #####################################################
# VPC Flow Log S3 Bucket
# #####################################################
module "vpc-flowlog-bucket" {
  source = "./modules/s3"
  bucket = local.vpc_flowlog_bucket
  #attach_policy   = true
  policy        = data.aws_iam_policy_document.flow_log_s3.json
  force_destroy = true
  lifecycle_rule = [
    {
      id      = "vpc-flowlog-bucket-lifecycle-rule"
      enabled = true
      expiration = {
        days = 15
      }
      noncurrent_version_expiration = {
        noncurrent_days = 15
      }
      filter = {}
    }
  ]
}

# #####################################################
# VPC Endpoints
# #####################################################
module "vpc_endpoints" {
  source = "./modules/vpc/vpc-endpoints"

  create = true
  vpc_id = module.vpc.vpc_id

  endpoints = {
    s3 = {
      service         = "s3"
      service_type    = "Gateway"
      route_table_ids = [module.vpc.public_route_table_ids[0]]
      tags            = { Name = "${local.vpc_name}-S3-Endpoint" }
    }
  }

  tags = merge(local.vpc_tags, {
    Endpoint = "true"
  })

  depends_on = [module.vpc]
}

resource "aws_s3_bucket" "credential-bucket" {
  bucket        = local.bucketName
  force_destroy = true

  tags = local.bucketTags
}
