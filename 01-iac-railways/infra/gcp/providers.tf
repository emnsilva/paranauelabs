provider "google" {
  project = var.project_id
  region  = var.gcp_region_primary
  zone    = "${var.gcp_region_primary}-a"
}

provider "google" {
  alias   = "secondary"
  project = var.project_id
  region  = var.gcp_region_secondary
  zone    = "${var.gcp_region_secondary}-a"
}