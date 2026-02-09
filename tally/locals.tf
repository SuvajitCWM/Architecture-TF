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
    "ami-016dc177853d5dc8e"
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
# PRITUNL
####################################################################
locals {
  ec2_pritunl_name                    = "${var.ec2_pritunl_name}-${local.environment}"
  ec2_pritunl_ingress_rules           = var.ec2_pritunl_ingress_rules
  ec2_pritunl_egress_rules            = var.ec2_pritunl_egress_rules
  ec2_pritunl_ami_id                  = var.ec2_pritunl_ami_id
  ec2_pritunl_instance_type           = var.ec2_pritunl_instance_type
  ec2_pritunl_volume_type             = var.ec2_pritunl_volume_type
  ec2_pritunl_volume_size             = var.ec2_pritunl_volume_size
  ec2_pritunl_root_encrypted          = var.ec2_pritunl_root_encrypted
  ec2_pritunl_tags                    = var.ec2_pritunl_tags
  ec2_pritunl_disable_api_termination = var.ec2_pritunl_termination_protection
  ec2_pritunl_iam_instance_profile    = tolist(data.aws_iam_instance_profiles.cwmrole.names)[0] #var.ec2_pritunl_iam_instance_profile
  bucketName                          = lower(var.cred_bucketName)
  bucketTags                          = var.bucketTags
}

####################################################################
# Windows tally VM
####################################################################
locals {
  ec2_tally_name = "${var.ec2_tally_name}-${local.environment}"
  ec2_tally_ingress_rules = [
    for rule in var.ec2_tally_ingress_rules : {
      from_port                = rule.from_port
      to_port                  = rule.to_port
      protocol                 = rule.protocol
      cidr_blocks              = lookup(rule, "cidr_blocks", null)
      source_security_group_id = lookup(rule, "source_security_group_id", null) == "pritunl_security_group" ? module.pritunl-security-group.security_group_id : lookup(rule, "source_security_group_id", null)
    }
  ]
  ec2_tally_egress_rules            = var.ec2_tally_egress_rules
  ec2_tally_ami_id                  = var.ec2_tally_ami_id
  ec2_tally_instance_type           = var.ec2_tally_instance_type
  ec2_tally_volume_type             = var.ec2_tally_volume_type
  ec2_tally_volume_size             = var.ec2_tally_volume_size
  ec2_tally_root_encrypted          = var.ec2_tally_root_encrypted
  ec2_tally_tags                    = var.ec2_tally_tags
  ec2_tally_disable_api_termination = var.ec2_tally_termination_protection
  ec2_tally_iam_instance_profile    = tolist(data.aws_iam_instance_profiles.cwmrole.names)[0] #var.ec2_tally_iam_instance_profile
}

####################################################################
# CloudWatch Monitoring Locals
####################################################################
locals {
  # EC2 instances configuration for monitoring
  ec2_instances = {
    pritunl = {
      name        = local.ec2_pritunl_name
      instance_id = module.ec2_pritunl.id
      tags        = local.ec2_pritunl_tags
      os_type     = "linux"
    }
    tally = {
      name        = local.ec2_tally_name
      instance_id = module.ec2_tally.id
      tags        = local.ec2_tally_tags
      os_type     = "windows"
    }
  }

  # EBS volumes configuration for monitoring
  ebs_volumes = {
    "pritunl-root" = {
      instance_name = local.ec2_pritunl_name
      instance_id   = module.ec2_pritunl.id
      volume_id     = module.ec2_pritunl.root_block_device[0].volume_id
      volume_type   = "root"
      tags          = local.ec2_pritunl_tags
    }
    "tally-root" = {
      instance_name = local.ec2_tally_name
      instance_id   = module.ec2_tally.id
      volume_id     = module.ec2_tally.root_block_device[0].volume_id
      volume_type   = "root"
      tags          = local.ec2_tally_tags
    }
  }

  # Disk monitoring configuration for CloudWatch agent
  disk_monitoring_config = {
    "pritunl-root" = {
      instance_name = local.ec2_pritunl_name
      instance_id   = module.ec2_pritunl.id
      mount_path    = "/"
      filesystem    = "nvme0n1p1"
      volume_type   = "root"
      tags          = local.ec2_pritunl_tags
      os_type       = "linux"
    }
    "tally-root" = {
      instance_name = local.ec2_tally_name
      instance_id   = module.ec2_tally.id
      mount_path    = "C:"
      filesystem    = "C:"
      volume_type   = "root"
      tags          = local.ec2_tally_tags
      os_type       = "windows"
    }
  }

  # Alarm configurations - separate for Linux and Windows
  alarm_configs = {
    cpu = {
      warning = {
        metric_name = "CPUUtilization"
        namespace   = "AWS/EC2"
        threshold   = var.cpu_warning_threshold
        statistic   = "Average"
        period      = 300
        description = "CPU utilization warning"
      }
      critical = {
        metric_name = "CPUUtilization"
        namespace   = "AWS/EC2"
        threshold   = var.cpu_critical_threshold
        statistic   = "Average"
        period      = 300
        description = "CPU utilization critical"
      }
    }
    memory = {
      warning = {
        metric_name = "mem_used_percent"  # Linux uses this
        namespace   = "CWAgent"
        threshold   = var.memory_warning_threshold
        statistic   = "Average"
        period      = 300
        description = "Memory utilization warning"
      }
      critical = {
        metric_name = "mem_used_percent"  # Linux uses this
        namespace   = "CWAgent"
        threshold   = var.memory_critical_threshold
        statistic   = "Average"
        period      = 300
        description = "Memory utilization critical"
      }
    }
    disk = {
      warning = {
        metric_name = "LogicalDisk % Free Space"  # This will be overridden per OS
        namespace   = "CWAgent"
        threshold   = var.disk_warning_threshold
        statistic   = "Average"
        period      = 300
        description = "Disk utilization warning"
      }
      critical = {
        metric_name = "LogicalDisk % Free Space"  # This will be overridden per OS
        namespace   = "CWAgent"
        threshold   = var.disk_critical_threshold
        statistic   = "Average"
        period      = 300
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

  # Volume IOPS alarm configurations
  volume_iops_alarms = var.enable_ebs_alarms ? {
    VolumeIOPS = {
      metric_name = "VolumeReadOps"
      namespace   = "AWS/EBS"
      threshold   = 2000
      statistic   = "Sum"
      period      = 300
      description = "EBS volume total IOPS (read + write operations) high"
    }
  } : {}
}
