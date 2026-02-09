resource "aws_ami_launch_permission" "share_amis" {
  provider   = aws.source
  for_each   = { for idx, id in local.ami_ids : tostring(idx) => id }
  image_id   = each.value
  account_id = var.target_account_id
}

module "app-security-group" {
  source      = "./modules/sg"
  name        = "${title(local.ec2_app_name)}-SG"
  description = "${title(local.ec2_app_name)} Security group"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = local.ec2_app_ingress_rules
  egress_rules  = local.ec2_app_egress_rules
}

module "ec2_app" {
  source     = "./modules/ec2"
  create     = true
  name       = local.ec2_app_name

  ami                         = local.ami_ids[0] 
  instance_type               = local.ec2_app_instance_type
  availability_zone           = element(module.vpc.azs, 1)
  subnet_id                   = element(module.vpc.private_subnets, 1)
  vpc_security_group_ids      = [module.app-security-group.security_group_id]
  key_name                    = aws_key_pair.app_key.key_name
  associate_public_ip_address = false
  disable_api_stop            = false
  disable_api_termination     = local.ec2_app_disable_api_termination
  ebs_optimized               = true

  create_iam_instance_profile = false
  iam_instance_profile        = local.ec2_app_iam_instance_profile

  enable_volume_tags = false
  root_block_device = [
    {
      encrypted   = local.ec2_app_root_encrypted
      kms_key_id  = module.kms.key_arn
      volume_type = local.ec2_app_volume_type
      volume_size = local.ec2_app_volume_size
      tags = {
        Name = "${local.ec2_app_name}-Root"
      }
    }
  ]

  tags = local.ec2_app_tags
  depends_on = [ 
    module.app-security-group,
    aws_key_pair.app_key,
    module.kms
  ]

  user_data = <<-EOF
    #!/bin/bash
    sudo systemctl start snap.amazon-ssm-agent.amazon-ssm-agent.service
    sudo systemctl status snap.amazon-ssm-agent.amazon-ssm-agent.service
    aws s3 cp /home/ec2-user/ACME_APP.pem s3://${aws_s3_bucket.credential-bucket.bucket}/customer/
  EOF
}


module "database-security-group" {
  source      = "./modules/sg"
  name        = "${title(local.ec2_database_name)}-SG"
  description = "${title(local.ec2_database_name)} Security group"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = local.ec2_database_ingress_rules
  egress_rules  = local.ec2_database_egress_rules
}

module "ec2_database" {
  source     = "./modules/ec2"
  create     = true
  name       = local.ec2_database_name

  ami                         = local.ami_ids[1] #local.ec2_database_ami_id
  instance_type               = local.ec2_database_instance_type
  availability_zone           = element(module.vpc.azs, 1)
  subnet_id                   = element(module.vpc.private_subnets, 1)
  vpc_security_group_ids      = [module.database-security-group.security_group_id]
  key_name                    = aws_key_pair.database_key.key_name
  associate_public_ip_address = false
  disable_api_stop            = false
  disable_api_termination     = local.ec2_database_disable_api_termination
  ebs_optimized               = true

  create_iam_instance_profile = false
  iam_instance_profile        = local.ec2_database_iam_instance_profile
  #iam_role_name              = local.ec2_database_iam_role_name
  #iam_role_description       = "IAM role for EC2 instance"
  #iam_role_policies          = local.ec2_database_iam_role_policies


  enable_volume_tags = false
  root_block_device = [
    {
      encrypted   = local.ec2_database_root_encrypted
      kms_key_id  = module.kms.key_arn
      volume_type = local.ec2_database_volume_type
      volume_size = local.ec2_database_volume_size
      tags = {
        Name = "${local.ec2_database_name}-Root"
      }
    }
  ]

  tags = local.ec2_database_tags
  depends_on = [
    module.database-security-group,
    aws_key_pair.database_key,
    module.kms
  ]

  user_data = <<-EOF
    #!/bin/bash
    sudo systemctl start snap.amazon-ssm-agent.amazon-ssm-agent.service
    sudo systemctl status snap.amazon-ssm-agent.amazon-ssm-agent.service
    aws s3 cp /home/ec2-user/ACME_DB.pem s3://${aws_s3_bucket.credential-bucket.bucket}/customer/
  EOF
}
