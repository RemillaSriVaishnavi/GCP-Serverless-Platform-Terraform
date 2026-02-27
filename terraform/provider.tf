terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.60.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = ">= 4.60.0"
    }
  }
}

provider "google" {
  project     = var.gcp_project_id
  region      = var.gcp_region
  credentials = file("../terraform-admin-key.json")
}

provider "google-beta" {
  project     = var.gcp_project_id
  region      = "asia-south1"
  credentials = file("../terraform-admin-key.json")
}