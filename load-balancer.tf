# Adresse Globale
resource "google_compute_global_address" "lb_ip" {
  name = var.name_global_address
}

# Backend
resource "google_compute_backend_service" "backend" {
  name                  = var.name_backend
  protocol              = "HTTP"
  port_name             = "http"
  load_balancing_scheme = "EXTERNAL"
  timeout_sec           = 30
  health_checks         = [google_compute_health_check.autohealing.id]
  backend {
    group = google_compute_instance_group_manager.igm.instance_group
  }
}

# URL Map
resource "google_compute_url_map" "url_map" {
  name            = var.name_url_map
  default_service = google_compute_backend_service.backend.id
}

# Cible HTTP Proxy
resource "google_compute_target_http_proxy" "http_proxy" {
  name    = var.name_http_proxy
  url_map = google_compute_url_map.url_map.id
}

# Forwarding Rule
resource "google_compute_global_forwarding_rule" "forwarding_rule" {
  name       = var.name_rule
  ip_address = google_compute_global_address.lb_ip.address
  port_range = "80"
  target     = google_compute_target_http_proxy.http_proxy.id
}