resource "google_compute_instance" "compute_primary" {
  name         = "vm-primary-${var.environment}"
  machine_type = "e2-micro"
  zone         = "${var.gcp_region_primary}-a"
  project      = var.project_id

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    network    = google_compute_network.vpc_primary.name
    subnetwork = google_compute_subnetwork.private_primary.name
    # Sem access_config, a VM não recebe IP público (Zero Trust)
  }

  service_account {
    email  = google_service_account.vm_sa.email
    scopes = ["cloud-platform"]
  }

  labels = {
    environment = var.environment
    schedule    = var.enable_auto_shutdown_compute ? "off-hours" : "always-on"
    project     = "paranauelabs"
  }
}