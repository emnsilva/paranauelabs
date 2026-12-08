resource "google_storage_bucket" "primary" {
  # O nome do bucket precisa ser globalmente único, por isso usamos o project_id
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
    environment = var.environment
    project     = "paranauelabs"
  }
}