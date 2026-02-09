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
# Tally Server Key Pair
###############################################
resource "tls_private_key" "tally_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "tally_key" {
  key_name   = "${local.project_name}-Tally-KeyPair"
  public_key = tls_private_key.tally_key.public_key_openssh

  tags = {
    Name          = "${local.project_name}-Tally-KeyPair"
    Environment   = local.environment
    Project       = local.project_name
    Implementedby = "Workmates"
  }

  depends_on = [tls_private_key.tally_key]
}

resource "aws_s3_object" "tally_private_key" {
  bucket  = local.bucketName
  key     = "workmates/${local.project_name}-tally-private-key.pem"
  content = tls_private_key.tally_key.private_key_pem
  
  depends_on = [tls_private_key.tally_key, aws_s3_bucket.credential-bucket]
}
