###############################################
# Pritunl Server Key Pair
###############################################
resource "tls_private_key" "pritunl_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "pritunl_key" {
  key_name   = "${local.project_name}-Pritunl-KeyPair"
  public_key = tls_private_key.pritunl_key.public_key_openssh

  tags = {
    Name          = "${local.project_name}-Pritunl-KeyPair"
    Environment   = local.environment
    Project       = local.project_name
    Implementedby = "Workmates"
  }

  depends_on = [tls_private_key.pritunl_key]
}

resource "aws_s3_object" "pritunl_private_key" {
  bucket  = local.bucketName
  key     = "workmates/${local.project_name}-Pritunl-private-key.pem"
  content = tls_private_key.pritunl_key.private_key_pem
  
  depends_on = [tls_private_key.pritunl_key, aws_s3_bucket.credential-bucket]
}

###############################################
# App Server Key Pair (here will be windows App server)
###############################################
resource "tls_private_key" "App_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "App_key" {
  key_name   = "${local.project_name}-App-KeyPair"
  public_key = tls_private_key.App_key.public_key_openssh

  tags = {
    Name          = "${local.project_name}-App-KeyPair"
    Environment   = local.environment
    Project       = local.project_name
    Implementedby = "Workmates"
  }

  depends_on = [tls_private_key.App_key]
}

resource "aws_s3_object" "App_private_key" {
  bucket  = local.bucketName
  key     = "workmates/${local.project_name}-App-private-key.pem"
  content = tls_private_key.App_key.private_key_pem
  
  depends_on = [tls_private_key.App_key, aws_s3_bucket.credential-bucket]
}


###############################################
# Database Server Key Pair
###############################################
resource "tls_private_key" "database_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "database_key" {
  key_name   = "${local.project_name}-Database-KeyPair"
  public_key = tls_private_key.database_key.public_key_openssh

  tags = {
    Name          = "${local.project_name}-Database-KeyPair"
    Environment   = local.environment
    Project       = local.project_name
    Implementedby = "Workmates"
  }

  depends_on = [tls_private_key.database_key]
}

resource "aws_s3_object" "database_private_key" {
  bucket  = local.bucketName
  key     = "workmates/${local.project_name}-Database-private-key.pem"
  content = tls_private_key.database_key.private_key_pem
  
  depends_on = [tls_private_key.database_key, aws_s3_bucket.credential-bucket]
}
