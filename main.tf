# 1. Configure the Google Cloud Provider
provider "google" {
  project = var.project_id
  region  = var.region
}

# 2. Create the VM Instance (The Server)
resource "google_compute_instance" "argon_vm" {
  name         = "argon-server-prototype"
  machine_type = var.machine_type # e2-micro (Free Tier)
  zone         = var.zone

  # This tag connects the VM to the Firewall rule below
  tags = ["http-server"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
      type  = "pd-standard" # CRITICAL: Free Tier Disk
      size  = 30            # Up to 30GB is free
    }
  }

  network_interface {
    network = "default"
    access_config {
      # Leaving this block empty assigns a Public IP address
    }
  }

  metadata_startup_script = "echo 'Welcome to the Bank of Athos' > /var/www/html/index.html"
}

# 3. Create the Firewall Rule (The Security Gate)
resource "google_compute_firewall" "allow_http" {
  name    = "argon-allow-http"
  network = "default"

  # Allows incoming traffic on Port 80 (HTTP)
  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  # Allows access from any IP address on the internet
  source_ranges = ["0.0.0.0/0"]

  # Only applies to VMs that have the "http-server" tag
  target_tags = ["http-server"]
}