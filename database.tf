# Instance de BDD
resource "google_sql_database_instance" "instance" {
  name             = "mon-db-instance"
  database_version = "MYSQL_8_0"
  region           = var.region

  settings {
    tier = "db-f1-micro"
    ip_configuration {
      ipv4_enabled    = false 
      private_network = google_compute_network.vpc_network.id 
    }
  }
  depends_on = [google_service_networking_connection.private_vpc_connection]
}

# La BDD
resource "google_sql_database" "database" {
  name     = "mon-application-db"
  instance = google_sql_database_instance.instance.name
}

# Connexion utilisateur
resource "google_sql_user" "users" {
  name     = "admin"
  instance = google_sql_database_instance.instance.name
  password = "Admin123"
}