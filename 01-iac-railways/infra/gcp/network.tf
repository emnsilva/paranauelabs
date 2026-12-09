resource "google_compute_network" "vpc_primary" {
  name                    = "vpc-primary-${var.environment}"
  auto_create_subnetworks = false
  project                 = var.project_id
  labels = {
    project     = "paranauelabs"
    environment = var.environment
    managedby   = "paranauê labs"
  }
}

# tfsec:ignore:google-compute-enable-vpc-flow-logs : Flow Logs geram custos.
resource "google_compute_subnetwork" "public_primary" {
  name          = "subnet-public-${var.environment}"
  ip_cidr_range = "10.4.1.0/24"
  region        = var.gcp_region_primary
  network       = google_compute_network.vpc_primary.id
  project       = var.project_id
  labels = {
    project     = "paranauelabs"
    environment = var.environment
    managedby   = "paranauê labs"
  }
}

# tfsec:ignore:google-compute-enable-vpc-flow-logs : Flow Logs geram custos.
resource "google_compute_subnetwork" "private_primary" {
  name          = "subnet-private-${var.environment}"
  ip_cidr_range = "10.4.2.0/24"
  region        = var.gcp_region_primary
  network       = google_compute_network.vpc_primary.id
  project       = var.project_id
  labels = {
    project     = "paranauelabs"
    environment = var.environment
    managedby   = "paranauê labs"
  }
}

resource "google_compute_firewall" "deny_all" {
  name    = "deny-all-${var.environment}"
  network = google_compute_network.vpc_primary.name
  project = var.project_id
  priority = 65534

  deny {
    protocol = "all"
  }
  source_ranges = ["0.0.0.0/0"]
}