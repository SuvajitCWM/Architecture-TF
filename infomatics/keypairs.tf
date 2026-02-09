###############################################
# Informatics Server Key Pair
###############################################
resource "tls_private_key" "infomatics_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "infomatics_key" {
  key_name   = "${local.project_name}-Infomatics-KeyPair"
  public_key = tls_private_key.infomatics_key.public_key_openssh

  tags = {
    Name          = "${local.project_name}-Infomatics-KeyPair"
    Environment   = local.environment
    Project       = local.project_name
    Implementedby = "Workmates"
  }

  depends_on = [tls_private_key.infomatics_key]
}

resource "aws_s3_object" "infomatics_private_key" {
  bucket  = local.bucketName
  key     = "workmates/${local.project_name}-Infomatics-private-key.pem"
  content = tls_private_key.infomatics_key.private_key_pem
  
  depends_on = [tls_private_key.infomatics_key, aws_s3_bucket.credential-bucket]
}