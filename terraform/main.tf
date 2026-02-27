# ------------------ VPC ------------------

resource "google_compute_network" "main_vpc" {
  name                    = "main-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "main_subnet" {
  name          = "main-subnet"
  ip_cidr_range = "10.0.1.0/24"
  region        = var.gcp_region
  network       = google_compute_network.main_vpc.id
}

# ------------------ GCS BUCKET ------------------

resource "google_storage_bucket" "upload_bucket" {
  name     = "${var.gcp_project_id}-upload-bucket"
  location = var.gcp_region
}

# ------------------ PRIVATE IP FOR CLOUD SQL ------------------

resource "google_compute_global_address" "private_ip_address" {
  name          = "private-ip-address"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.main_vpc.id
}

resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = google_compute_network.main_vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_address.name]
}

# ------------------ CLOUD SQL ------------------

resource "google_sql_database_instance" "postgres_instance" {
  name             = "postgres-instance"
  database_version = "POSTGRES_13"

  settings {
    tier = "db-f1-micro"

    ip_configuration {
      ipv4_enabled    = false
      private_network = google_compute_network.main_vpc.id
    }
  }

  depends_on = [google_service_networking_connection.private_vpc_connection]
}

resource "google_cloudfunctions2_function" "upload_function" {
  name     = "function-upload"
  location = var.gcp_region

  build_config {
    runtime     = "python39"
    entry_point = "upload_file"

    source {
      storage_source {
        bucket = google_storage_bucket.upload_bucket.name
        object = "upload.zip"
      }
    }
  }

  service_config {
    available_memory = "256M"
  }
}

resource "google_cloudfunctions2_function" "process_function" {
  name     = "function-process"
  location = var.gcp_region

  build_config {
    runtime     = "python39"
    entry_point = "process_file"

    source {
      storage_source {
        bucket = google_storage_bucket.upload_bucket.name
        object = "process.zip"
      }
    }
  }

  service_config {
    available_memory = "256M"
  }
}

resource "google_api_gateway_api" "api_gateway" {
  provider = google-beta
  api_id = "serverless-api"
}

resource "google_api_gateway_api_config" "api_config" {
  provider      = google-beta
  project       = var.gcp_project_id
  api           = google_api_gateway_api.api_gateway.api_id
  api_config_id = "api-config"

  openapi_documents {
    document {
      path     = "openapi.yaml"
      contents = filebase64("openapi.yaml")
    }
  }
}

resource "google_api_gateway_gateway" "gateway" {
  provider   = google-beta
  gateway_id = "serverless-gateway"
  api_config = google_api_gateway_api_config.api_config.id
  region = "us-central1"
}

resource "google_service_account" "cloudrun_sa" {
  account_id   = "cloudrun-sa"
  display_name = "Cloud Run Service Account"
}

resource "google_service_account" "function_sa" {
  account_id   = "function-sa"
  display_name = "Cloud Function Service Account"
}

resource "google_project_iam_member" "cloudrun_sql" {
  project = var.gcp_project_id
  role   = "roles/cloudsql.client"
  member = "serviceAccount:${google_service_account.cloudrun_sa.email}"
}

resource "google_project_iam_member" "cloudrun_secret" {
  project = var.gcp_project_id
  role   = "roles/secretmanager.secretAccessor"
  member = "serviceAccount:${google_service_account.cloudrun_sa.email}"
}

resource "google_project_iam_member" "function_storage" {
  project = var.gcp_project_id
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.function_sa.email}"
}

resource "google_project_iam_member" "function_pubsub" {
  project = var.gcp_project_id
  role   = "roles/pubsub.publisher"
  member = "serviceAccount:${google_service_account.function_sa.email}"
}


resource "google_compute_security_policy" "armor_policy" {
  name = "armor-policy"

  rule {
    priority = 1000
    description = "Block my IP"
    action = "deny(403)"

    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["1.2.3.4/32"]
      }
    }
  }

  # DEFAULT RULE (MANDATORY)
  rule {
    priority = 2147483647
    action   = "allow"

    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    description = "Default allow rule"
  }
}