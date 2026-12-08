# tfsec:ignore:google-compute-vm-disk-encryption-customer-key : CMEK gera custos adicionais e complexidade. O padrão do Google já criptografa em repouso (FinOps).
resource "google_compute_instance" "compute_primary" {
  name         = "vm-primary-${var.environment}"
  machine_type = "e2-micro"
  zone         = "${var.gcp_region_primary}-a"
  project      = var.project_id

  # Impede o uso de chaves SSH a nível de projeto (Zero Trust)
  metadata = {
    block-project-ssh-keys = "TRUE"
  }

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    network    = google_compute_network.vpc_primary.name
    subnetwork = google_compute_subnetwork.private_primary.name
  }

  # Habilita recursos de segurança do Shielded VM
  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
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