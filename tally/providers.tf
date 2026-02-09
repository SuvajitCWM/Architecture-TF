
provider "aws" {
  region = var.region_backend

  # assume_role {
  #   role_arn = "arn:aws:iam::${var.target_account_id}:role/CWMCloudFormationRole"
  #   session_name = "TerraformDeployment"
  # }
  
  default_tags {
    tags = {
      "Implementedby" = "Workmates",
      "Managedby"     = "Workmates",
      "Environment"   = "Prod",
      "Project"       = var.project_name
    }
  }
}

provider "aws" {
  alias  = "source"
  region = "ap-south-1"
}
