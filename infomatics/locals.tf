################################################################################
# Common Locals
################################################################################
locals {
  environment  = var.environment
  project_name = var.project_name
}

################################################################################
# AMI IDs
################################################################################
locals {
  ami_ids = [
    # "ami-0c4011692f47a6233" # we will take this
    "ami-054c5cacbe7e88e0d"
  ]
}

################################################################################
# VPC
################################################################################
locals {
  vpc_name             = "${var.vpc_name}-${local.environment}"
  vpc_cidr             = var.vpc_cidr
  azs                  = slice(data.aws_availability_zones.available.names, 0, 3)
  single_nat_gateway   = var.single_nat_gateway
  enable_nat_gateway   = var.enable_nat_gateway
  enable_dns_hostnames = var.enable_dns_hostnames
  enable_dns_support   = var.enable_dns_support
  vpc_tags             = var.vpc_tags
  vpc_flowlog_bucket   = lower(var.vpc_flowlog_bucket)
  bucketName           = lower(var.cred_bucketName)
  bucketTags           = var.bucketTags
}


####################################################################
# KMS
####################################################################
locals {
  kms_tags                    = var.kms_tags
  region                      = var.kms_region
  key_description             = var.key_description
  key_aliases                 = var.key_aliases
  key_deletion_window_in_days = var.key_deletion_window_in_days
  key_usage                   = var.key_usage
}


####################################################################
# Linux infomatics VM
####################################################################
locals {
  ec2_infomatics_name = "${var.ec2_infomatics_name}-${local.environment}"
  ec2_infomatics_ingress_rules = [
    for rule in var.ec2_infomatics_ingress_rules : {
      from_port                = rule.from_port
      to_port                  = rule.to_port
      protocol                 = rule.protocol
      cidr_blocks              = lookup(rule, "cidr_blocks", null)
      source_security_group_id = null
    }
  ]
  ec2_infomatics_egress_rules            = var.ec2_infomatics_egress_rules
  ec2_infomatics_ami_id                  = var.ec2_infomatics_ami_id
  ec2_infomatics_instance_type           = var.ec2_infomatics_instance_type
  ec2_infomatics_volume_type             = var.ec2_infomatics_volume_type
  ec2_infomatics_volume_size             = var.ec2_infomatics_volume_size
  ec2_infomatics_root_encrypted          = var.ec2_infomatics_root_encrypted
  ec2_infomatics_tags                    = var.ec2_infomatics_tags
  ec2_infomatics_disable_api_termination = var.ec2_infomatics_termination_protection
  ec2_infomatics_iam_instance_profile    = tolist(data.aws_iam_instance_profiles.cwmrole.names)[0] #var.ec2_infomatics_iam_instance_profile
}


####################################################################
# CloudWatch Monitoring Locals
####################################################################
locals {
  # EC2 instances configuration for monitoring
  ec2_instances = {
    infomatics = {
      name        = local.ec2_infomatics_name
      instance_id = module.ec2_infomatics.id
      tags        = local.ec2_infomatics_tags
    }
  }

  # EBS volumes configuration for monitoring
  ebs_volumes = merge(
    # Single EBS volumes for infomatics
    {
      for instance_key in ["infomatics"] :
      "${instance_key}-root" => {
        instance_name = local.ec2_instances[instance_key].name
        instance_id   = local.ec2_instances[instance_key].instance_id
        volume_id     = module.ec2_infomatics.root_block_device[0].volume_id
        volume_type   = "root"
        tags          = local.ec2_instances[instance_key].tags
      }
    }
  )

  # Disk monitoring configuration for CloudWatch agent
  disk_monitoring_config = merge(
    # Single disk monitoring for infomatics
    {
      for instance_key in ["infomatics"] :
      "${instance_key}-root" => {
        instance_name = local.ec2_instances[instance_key].name
        instance_id   = local.ec2_instances[instance_key].instance_id
        mount_path    = "/"
        filesystem    = "nvme0n1p1"
        volume_type   = "root"
        tags          = local.ec2_instances[instance_key].tags
      }
    }
  )

  # Alarm configurations
  alarm_configs = {
    cpu = {
      warning = {
        metric_name = "CPUUtilization"
        namespace   = "AWS/EC2"
        threshold   = var.cpu_warning_threshold
        statistic   = "Maximum"
        period      = 60
        description = "CPU utilization warning"
      }
      critical = {
        metric_name = "CPUUtilization"
        namespace   = "AWS/EC2"
        threshold   = var.cpu_critical_threshold
        statistic   = "Maximum"
        period      = 60
        description = "CPU utilization critical"
      }
    }
    memory = {
      warning = {
        metric_name = "MemoryUtilization"
        namespace   = "CWAgent"
        threshold   = var.memory_warning_threshold
        statistic   = "Maximum"
        period      = 60
        description = "Memory utilization warning"
      }
      critical = {
        metric_name = "MemoryUtilization"
        namespace   = "CWAgent"
        threshold   = var.memory_critical_threshold
        statistic   = "Maximum"
        period      = 60
        description = "Memory utilization critical"
      }
    }
    disk = {
      warning = {
        metric_name = "DiskSpaceUtilization"
        namespace   = "CWAgent"
        threshold   = var.disk_warning_threshold
        statistic   = "Maximum"
        period      = 60
        description = "Disk utilization warning"
      }
      critical = {
        metric_name = "DiskSpaceUtilization"
        namespace   = "CWAgent"
        threshold   = var.disk_critical_threshold
        statistic   = "Maximum"
        period      = 60
        description = "Disk utilization critical"
      }
    }
  }

  # Status check alarms
  status_check_alarms = {
    StatusCheckFailed_Instance = {
      metric_name = "StatusCheckFailed_Instance"
      namespace   = "AWS/EC2"
      threshold   = 1
      statistic   = "Maximum"
      period      = 60
      description = "Instance status check failed"
    }
    StatusCheckFailed_System = {
      metric_name = "StatusCheckFailed_System"
      namespace   = "AWS/EC2"
      threshold   = 1
      statistic   = "Maximum"
      period      = 60
      description = "System status check failed"
    }
  }
}
