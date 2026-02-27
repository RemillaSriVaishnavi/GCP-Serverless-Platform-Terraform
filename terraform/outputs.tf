output "bucket_name" {
  value = google_storage_bucket.upload_bucket.name
}

output "db_instance_name" {
  value = google_sql_database_instance.postgres_instance.name
}