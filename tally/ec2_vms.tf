resource "aws_ami_launch_permission" "share_amis" {
  provider   = aws.source
  for_each   = { for idx, id in local.ami_ids : tostring(idx) => id }
  image_id   = each.value
  account_id = var.target_account_id
}

module "tally-security-group" {
  source      = "./modules/sg"
  name        = "${title(local.ec2_tally_name)}-SG"
  description = "${title(local.ec2_tally_name)} Security group"
  vpc_id      = module.vpc.vpc_id

  ingress_rules = local.ec2_tally_ingress_rules
  egress_rules  = local.ec2_tally_egress_rules
}

module "ec2_tally" {
  source     = "./modules/ec2"
  create     = true
  name       = local.ec2_tally_name

  ami                         = local.ami_ids[0] # we have to use this
  instance_type               = local.ec2_tally_instance_type
  availability_zone           = element(module.vpc.azs, 1)
  subnet_id                   = element(module.vpc.private_subnets, 1)
  vpc_security_group_ids      = [module.tally-security-group.security_group_id]
  key_name                    = aws_key_pair.tally_key.key_name
  associate_public_ip_address = false
  disable_api_stop            = false
  disable_api_termination     = local.ec2_tally_disable_api_termination
  ebs_optimized               = true

  create_iam_instance_profile = false
  iam_instance_profile        = local.ec2_tally_iam_instance_profile

  enable_volume_tags = false
  root_block_device = [
    {
      encrypted   = local.ec2_tally_root_encrypted
      kms_key_id  = module.kms.key_arn
      volume_type = local.ec2_tally_volume_type
      volume_size = local.ec2_tally_volume_size
      tags = {
        Name = "${local.ec2_tally_name}-Root"
      }
    }
  ]

  tags = local.ec2_tally_tags
  depends_on = [ 
    module.tally-security-group,
    aws_key_pair.tally_key,
    module.kms
  ]
}

# SSM Document to copy Tally automation script
resource "aws_ssm_document" "copy_tally_script" {
  name          = "${local.ec2_tally_name}-copy-script"
  document_type = "Command"
  document_format = "JSON"

  content = jsonencode({
    schemaVersion = "2.2"
    description   = "Copy Tally automation script to Windows server"
    mainSteps = [{
      action = "aws:runPowerShellScript"
      name   = "createScript"
      inputs = {
        runCommand = [
          "Add-Type -AssemblyName System.Web",
          "New-Item -ItemType Directory -Force -Path C:\\Setup",
          "@'\n${file("${path.module}/scripts/tsplus-tally-automation.ps1")}\n'@ | Out-File -FilePath 'C:\\Setup\\tsplus-tally-automation.ps1' -Encoding UTF8",
          "$AdminPassword = [System.Web.Security.Membership]::GeneratePassword(12, 2)",
          "net user Administrator `\"$AdminPassword`\"",
          "$TallyUser1Password = [System.Web.Security.Membership]::GeneratePassword(12, 2)",
          "$TallyUser2Password = [System.Web.Security.Membership]::GeneratePassword(12, 2)",
          "$TallyUser3Password = [System.Web.Security.Membership]::GeneratePassword(12, 2)",
          "$TallyUser4Password = [System.Web.Security.Membership]::GeneratePassword(12, 2)",
          "$TallyUser5Password = [System.Web.Security.Membership]::GeneratePassword(12, 2)",
          "net user Tally_User1 `\"$TallyUser1Password`\" /add",
          "net user Tally_User2 `\"$TallyUser2Password`\" /add",
          "net user Tally_User3 `\"$TallyUser3Password`\" /add",
          "net user Tally_User4 `\"$TallyUser4Password`\" /add",
          "net user Tally_User5 `\"$TallyUser5Password`\" /add",
          "net localgroup Administrators Tally_User1 /add",
          "net localgroup Administrators Tally_User2 /add",
          "net localgroup Administrators Tally_User3 /add",
          "net localgroup Administrators Tally_User4 /add",
          "net localgroup Administrators Tally_User5 /add",
          "net localgroup 'Remote Desktop Users' Tally_User1 /add",
          "net localgroup 'Remote Desktop Users' Tally_User2 /add",
          "net localgroup 'Remote Desktop Users' Tally_User3 /add",
          "net localgroup 'Remote Desktop Users' Tally_User4 /add",
          "net localgroup 'Remote Desktop Users' Tally_User5 /add",
          "$token = Invoke-RestMethod -Method PUT -Uri http://169.254.169.254/latest/api/token -Headers @{ 'X-aws-ec2-metadata-token-ttl-seconds' = '21600' }",
          "$InstanceId = Invoke-RestMethod -Headers @{ 'X-aws-ec2-metadata-token' = $token } -Uri http://169.254.169.254/latest/meta-data/instance-id",
          "$PrivateIP = Invoke-RestMethod -Headers @{ 'X-aws-ec2-metadata-token' = $token } -Uri http://169.254.169.254/latest/meta-data/local-ipv4",
          "$OutputFile = \"C:\\Setup\\admin-password-$InstanceId.txt\"",
          "@\"\nInstance ID: $InstanceId\nPrivate IP: $PrivateIP\n\nUser Credentials:\nAdministrator Password: $AdminPassword\nTally_User1 Password: $TallyUser1Password\nTally_User2 Password: $TallyUser2Password\nTally_User3 Password: $TallyUser3Password\nTally_User4 Password: $TallyUser4Password\nTally_User5 Password: $TallyUser5Password\n\"@ | Out-File -FilePath $OutputFile -Encoding UTF8",
          "aws s3 cp $OutputFile s3://${var.cred_bucketName}/customer/tally_user.txt"
        ]
      }
    }]
  })

  tags = local.ec2_tally_tags
}

# SSM Association to deploy script to Tally server
resource "aws_ssm_association" "copy_tally_script" {
  name = aws_ssm_document.copy_tally_script.name
  
  targets {
    key    = "InstanceIds"
    values = [module.ec2_tally.id]
  }

  depends_on = [module.ec2_tally]
}
