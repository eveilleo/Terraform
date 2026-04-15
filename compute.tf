# Récupération du compte de service par défaut de Compute Engine
data "google_compute_default_service_account" "default" {}

# Template d'instance
resource "google_compute_instance_template" "tpl" {
  name         = var.name_instance_template
  machine_type = "e2-medium"
  disk {
    source_image = "debian-cloud/debian-12"
    auto_delete  = true
    boot         = true
  }
  network_interface {
    network    = google_compute_network.vpc_network.id
    subnetwork = google_compute_subnetwork.subnet.id
    # Pas d'accès IP publique direct (sécurité), passage par le NAT
  }

  # Lien vers le compte de service
  service_account {
    email  = data.google_compute_default_service_account.default.email
    scopes = ["cloud-platform"]
  }

  # Lien vers startup.sh
  metadata_startup_script = file("${path.module}/scripts/startup.sh")
  lifecycle {
    create_before_destroy = true
  }
}

# Health Check
resource "google_compute_health_check" "autohealing" {
  name                = "http-health-check"
  check_interval_sec  = 5
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 10

  http_health_check {
    request_path = "/"
    port         = 80
  }
}

# Instance Group Manager
resource "google_compute_instance_group_manager" "igm" {
  name               = var.name_igm
  base_instance_name = "app-server"
  zone               = var.zone
  version {
    instance_template = google_compute_instance_template.tpl.id
  }
  auto_healing_policies {
    health_check      = google_compute_health_check.autohealing.id
    initial_delay_sec = 300
  }
  named_port {
    name = "http"
    port = 80
  }
}

# Autoscaler
resource "google_compute_autoscaler" "autoscaler" {
  name   = var.name_autoscaler
  zone   = var.zone
  target = google_compute_instance_group_manager.igm.id
  autoscaling_policy {
    max_replicas    = 5
    min_replicas    = 1
    cooldown_period = 60
    cpu_utilization {
      target = 0.6 # Ajoute un serveur si le CPU dépasse 60%
    }
  }
}