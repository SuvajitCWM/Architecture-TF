resource "aws_cloudtrail" "cloudtrail_trail" {
  depends_on = [aws_s3_bucket_policy.cloudtrail_bucket_policy]

  name                          = "${local.project_name}-Trail"
  s3_bucket_name                = module.cloudtrail_bucket.s3_bucket_id
  include_global_service_events = false
}

module "cloudtrail_bucket" {
  source = "./modules/s3"
  bucket        = lower("${local.project_name}-Cloudtrail-Bucket")
  force_destroy = true
  lifecycle_rule = [
    {
      id      = "cloudtrail-bucket-lifecycle-rule"
      enabled = true
      expiration = {
        days = 365
      }
      noncurrent_version_expiration = {
        noncurrent_days = 365
      }
      filter = {}
    }
  ]
}

resource "aws_s3_bucket_policy" "cloudtrail_bucket_policy" {
  bucket = module.cloudtrail_bucket.s3_bucket_id
  policy = data.aws_iam_policy_document.cloudtrail_log_s3.json
}