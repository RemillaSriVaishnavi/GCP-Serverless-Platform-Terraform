# Production-Grade Serverless Platform on Google Cloud using Terraform

## Project Overview

This project demonstrates the implementation of a production-grade, secure, and observable serverless platform on Google Cloud Platform (GCP) using Infrastructure as Code (IaC) with Terraform.

The platform consists of:

- HTTP-triggered Cloud Function for file uploads
- Event-driven Cloud Function for file processing
- Containerized Cloud Run service connected to Cloud SQL
- API Gateway for unified routing
- Private VPC Network
- Secret Manager for secure credential storage
- Cloud Armor for WAF protection
- Cloud Monitoring, Logging, and Distributed Tracing
- CI/CD Pipeline using Cloud Build

This project follows the Google Cloud Well-Architected Framework principles including:

- Security
- Reliability
- Cost Optimization
- Performance Efficiency
- Operational Excellence

## Architecture

The architecture includes:

Client → API Gateway →  
- Upload Route → Cloud Function → GCS Bucket → Eventarc → Processing Function  
- Items Route → Cloud Run → Cloud SQL (Private IP)

Security Layer:
- IAM (Least Privilege)
- Secret Manager
- Cloud Armor
- Custom VPC Network

Observability Layer:
- Cloud Logging
- Cloud Monitoring
- Cloud Trace

Refer to:

```
docs/architecture-diagram.png
```

## Security Implementation

The platform is secured using:

- Private Cloud SQL instance with no public IP
- Secrets stored in Google Secret Manager
- Cloud Run securely accessing secrets at runtime
- Dedicated IAM service accounts with least privilege roles:
  - Cloud Run:
    - roles/cloudsql.client
    - roles/secretmanager.secretAccessor
  - Cloud Functions:
    - roles/storage.objectAdmin
    - roles/pubsub.publisher
- Cloud Armor WAF policy to block unauthorized IP ranges

Primitive roles such as Owner, Editor, and Viewer are not used for service accounts.

## Observability Implementation

### Structured Logging

All Cloud Functions and Cloud Run services emit logs in structured JSON format:

```
{
"severity": "INFO",
"message": "Operation Successful",
"service_context": {
"service": "service-name"
}
}

```

These logs are visible in:

GCP → Logging → Logs Explorer


### Custom Monitoring Metric

A custom metric is created:

```
custom.googleapis.com/files_processed_count
```
This metric is incremented every time the event-driven processing function executes.

Check in:

GCP → Monitoring → Metrics Explorer

### Distributed Tracing

Cloud Trace is enabled to capture request flow:

Client → API Gateway → Cloud Run

Each request generates:

- Gateway Span
- Cloud Run Span

Check in:

GCP → Trace → Trace List


## CI/CD Pipeline

Cloud Build is used for CI/CD automation.

Pipeline Steps:

1. Terraform Init
2. Terraform Plan
3. Terraform Apply

To run pipeline:

```
gcloud builds submit --config cloudbuild.yaml .
```

Build history can be verified in:

GCP → Cloud Build → History


## Deployment Steps

### Prerequisites

- Google Cloud Account
- gcloud CLI Installed
- Terraform Installed
- Project Created in GCP
- Required APIs Enabled


### Initialize Terraform

Navigate to terraform directory:

```
cd terraform
```

Run:

```
terraform init
```

### Apply Infrastructure

```
terraform apply -var="gcp_project_id=YOUR_PROJECT_ID"
```

This will provision:

- Custom VPC Network
- Subnet
- Cloud SQL (Private IP)
- GCS Bucket
- Cloud Functions
- Cloud Run
- API Gateway
- Secret Manager Integration
- Cloud Armor WAF
- IAM Roles


## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
/upload | POST | Upload file to GCS |
/api/items | GET | Fetch DB records |

Test Upload:

```
curl -X POST -F "file=@test.txt" https://serverless-gateway-bn1ypoks.uc.gateway.dev/upload
```

Test Items:

```
curl https://serverless-gateway-bn1ypoks.uc.gateway.dev/api/items
```

## Disaster Recovery Strategy

Terraform modules are region-agnostic and support multi-region deployment via the `gcp_region` variable.

Manual failover steps include:

1. Redeploy infrastructure in secondary region
2. Restore Cloud SQL backup
3. Update API Gateway routing

## Cost Optimization

- Resource labeling implemented
- Budget alerts configured
- Serverless architecture minimizes idle cost
- Connection pooling prevents DB overload

## Project Structure

```
repo-root/
│
├── README.md
├── cloudbuild.yaml
├── docker-compose.yml
├── Dockerfile
├── .env.example
├── .gitignore
│
├── terraform/
│     ├── main.tf
│     ├── provider.tf
│     ├── variables.tf
│     ├── outputs.tf
│     └── openapi.yaml
│
├── services/
│     ├── function-upload/
│     │     ├── main.py
│     │     └── requirements.txt
│     │
│     ├── function-process/
│     │     ├── main.py
│     │     └── requirements.txt
│     │
│     └── cloudrun-service/
│           ├── app.py
│           ├── requirements.txt
│           └── Dockerfile
│
└── docs/
      ├── architecture-diagram.png
      ├── runbook.md
      └── Screenshots/
            ├── API-Gateway_URL.jpeg
            ├── Cloud_Build_Success.png
            ├── Cloud-Armor-Policy.png
            ├── CloudBuild-IAM-Role.png
            ├── CloudRun_Functions.png
            ├── CloudSQL.png
            ├── Function-zip-Upload.png
            ├── GCS-Bucket.png
            ├── Log-Explorer.png
            ├── Secret-Manager-db.png
            ├── Service_Account.png
            ├── Terraform_apply-Success.png
            └── Trace-timeline.png


```

## Runbook

Operational procedures for investigating failures and alerts are documented in:

```
docs/runbook.md
```

## Conclusion

This project successfully demonstrates:

- Secure serverless architecture
- Infrastructure as Code using Terraform
- Event-driven processing
- API Gateway routing
- Monitoring and Logging
- Distributed Tracing
- CI/CD Automation
- WAF Protection

Built following GCP production best practices.
```
