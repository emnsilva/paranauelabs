resource "google_service_account" "vm_sa" {
  account_id   = "sa-vm-${var.environment}"
  display_name = "Service Account para VM ${var.environment}"
  project      = var.project_id
}

resource "google_storage_bucket_iam_member" "vm_storage_access" {
  bucket = google_storage_bucket.primary.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.vm_sa.email}"
}