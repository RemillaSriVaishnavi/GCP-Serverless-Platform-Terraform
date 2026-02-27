# RUNBOOK

## 1. File Upload Failure

### Symptoms:
- Upload API returns 400 or 500

### Steps:
1. Go to GCP Console → Logging → Logs Explorer
2. Filter:
   resource.type="cloud_function"
3. Check upload-function logs
4. Verify GCS bucket exists
5. Verify IAM roles for function-sa

## 2. Database Connection Issue

### Symptoms:
- /api/items returns 500

### Steps:
1. Go to Cloud Run → Logs
2. Check DB connection errors
3. Verify Cloud SQL instance running
4. Check Secret Manager access
5. Verify cloudrun-sa IAM roles

## 3. 5xx Error Spike

### Steps:
1. Go to Monitoring → Metrics Explorer
2. Filter Cloud Run errors
3. Check recent deployment
4. Rollback revision if needed

## 4. Function Not Triggered

### Steps:
1. Upload test file
2. Go to Logging
3. Filter:
   resource.type="cloud_function"
4. Check process-function logs