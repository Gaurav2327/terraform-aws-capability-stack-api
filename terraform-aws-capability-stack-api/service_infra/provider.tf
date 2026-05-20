provider "aws" {
  region = var.region

  dynamic "assume_role" {
    for_each = var.assume_role_arn != null ? [1] : []
    content {
      role_arn    = var.assume_role_arn
      external_id = "atlantis-terraform"
    }
  }
}

# Second provider for artifacts account (450873725414) — S3 bucket and KMS keys live here
provider "aws" {
  alias  = "artifacts"
  region = var.region

  dynamic "assume_role" {
    for_each = var.atlantis_artifacts_access_role_arn != null ? [1] : []
    content {
      role_arn    = var.atlantis_artifacts_access_role_arn
      external_id = "atlantis-terraform"
    }
  }
}
