# tfsec:ignore:google-storage-bucket-encryption-customer-key : CMEK gera custos.
resource "google_storage_bucket" "primary" {
  name                        = "paranauelabs-${var.environment}-${var.project_id}"
  location                    = var.gcp_region_primary
  project                     = var.project_id
  force_destroy               = true
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  labels = {
    project     = "paranauelabs"
    environment = var.environment
    managedby   = "paranauê labs"
  }
}