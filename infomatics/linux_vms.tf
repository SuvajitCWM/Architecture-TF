/* 
resource "aws_ami_launch_permission" "share_amis" {
  provider   = aws.source
  for_each   = { for idx, id in local.ami_ids : tostring(idx) => id }
  image_id   = each.value
  account_id = var.target_account_id
}
*/

module "infomatics-security-group" {
  source      = "./modules/sg"
  name        = "${title(local.ec2_infomatics_name)}-SG"
  description = "${title(local.ec2_infomatics_name)} Security group"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = local.ec2_infomatics_ingress_rules
  egress_rules  = local.ec2_infomatics_egress_rules
}

module "ec2_infomatics" {
  source     = "./modules/ec2"
  create     = true
  name       = local.ec2_infomatics_name

  ami                         = local.ec2_infomatics_ami_id #local.ami_ids[0]
  instance_type               = local.ec2_infomatics_instance_type
  availability_zone           = element(module.vpc.azs, 1)
  subnet_id                   = element(module.vpc.public_subnets, 1)
  vpc_security_group_ids      = [module.infomatics-security-group.security_group_id]
  key_name                    = aws_key_pair.infomatics_key.key_name
  associate_public_ip_address = false
  disable_api_stop            = false
  disable_api_termination     = local.ec2_infomatics_disable_api_termination
  ebs_optimized               = true

  create_iam_instance_profile = false
  iam_instance_profile        = local.ec2_infomatics_iam_instance_profile

  enable_volume_tags = false
  root_block_device = [
    {
      encrypted   = local.ec2_infomatics_root_encrypted
      kms_key_id  = module.kms.key_arn
      volume_type = local.ec2_infomatics_volume_type
      volume_size = local.ec2_infomatics_volume_size
      tags = {
        Name = "${local.ec2_infomatics_name}-Root"
      }
    }
  ]

  tags = local.ec2_infomatics_tags
  depends_on = [ 
    module.infomatics-security-group,
    aws_key_pair.infomatics_key,
    module.kms
  ]

  user_data = <<-EOF
    #!/bin/bash
    sudo systemctl start snap.amazon-ssm-agent.amazon-ssm-agent.service
    sudo systemctl status snap.amazon-ssm-agent.amazon-ssm-agent.service
    aws s3 cp /home/ec2-user/infomatics_APP.pem s3://${aws_s3_bucket.credential-bucket.bucket}/customer/
  EOF
}

resource "aws_eip" "infomatics-eip" {
  domain = "vpc"

  instance = module.ec2_infomatics.id
  tags = merge(
    {
      Name = "${local.ec2_infomatics_name}-EIP"
    },
    local.ec2_infomatics_tags
  )
}