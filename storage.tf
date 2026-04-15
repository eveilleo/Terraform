# Bucket Cloud Storage
resource "google_storage_bucket" "mon_bucket" {
  name          = "${var.project_id}-storage-bucket"
  location      = "EU"
  force_destroy = true

  # Contrôle d'accès
  uniform_bucket_level_access = true
}