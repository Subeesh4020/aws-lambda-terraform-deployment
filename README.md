# AWS Lambda & Terraform Deployment

A production-grade serverless Python microservice provisioned with HashiCorp Terraform, deployed as a decoupled feature module for **my live Services & Portfolio web application**. While the **core frontend and backend repositories remain private to protect the active production codebase**, this standalone repository open-sources the live serverless integration—featuring **Infrastructure as Code (IaC)**, **cross-platform Linux dependency packaging from Windows**, **least-privilege IAM authentication** for EC2-to-Lambda invocation, and **warm-start connection caching with MongoDB Atlas**.

> **Architectural Note:** Rather than simply adding a standard controller, service, and repository block inside my existing self-managed Node.js backend on AWS EC2, I deliberately decoupled this feature into an AWS Lambda microservice to demonstrate how serverless compute complements and scales a traditional backend in production.

---

## Architecture Overview

This service acts as an isolated data-deletion microservice invoked securely by a self-hosted Node.js backend running on Amazon EC2—eliminating hardcoded AWS access keys in application environments.

```text
┌─────────────────────────┐      AWS SDK v3 (IAM Role)      ┌──────────────────────────┐
│   Node.js Backend API   │ ──────────────────────────────▶ │   AWS Lambda (Python)    │
│      (Amazon EC2)       │     InvokeCommand (JSON)        │  delete-contact-message  │
└─────────────────────────┘                                 └────────────┬─────────────┘
                                                                         │ TLS / PyMongo
                                                                         ▼
                                                            ┌──────────────────────────┐
                                                            │      MongoDB Atlas       │
                                                            │    (Document Storage)    │
                                                            └──────────────────────────┘
```

# Key Engineering Highlights

• Zero Hardcoded Credentials: Configures an AWS IAM Role and Instance Profile (ec2_backend_role) with a least-privilege policy granting lambda:InvokeFunction exclusively for this function's ARN. <br>
• Cross-Platform Build Pipeline (build.ps1): Downloads pre-compiled manylinux2014_x86_64 Python 3.12 wheels (pymongo, bson) on Windows so C-extension binaries run natively on Amazon Linux Lambda runtimes. <br>
• Warm-Start Connection Pooling (src/utils/db.py): Caches the MongoClient instance outside the Lambda handler to reuse open TCP/TLS connections across consecutive invocations. <br>
• Deterministic Deployments: Uses Terraform's archive_file data source with source_code_hash (output_base64sha256) to automatically detect code changes and update Lambda artifacts only when the bundle changes.

## Project Structure

```text
aws-lambda-terraform-deployment/
├── src/
│   ├── lambda_function.py          # Entry point handler & action router
│   ├── services/
│   │   ├── __init__.py
│   │   └── delete_message.py       # ObjectId validation & deletion business logic
│   └── utils/
│       ├── __init__.py
│       └── db.py                   # Cached MongoDB Atlas client helper
├── terraform/
│   ├── provider.tf                 # AWS & Archive provider configuration
│   ├── variable.tf                 # Input variable declarations
│   ├── main.tf                     # Lambda, IAM roles, policies & zip archive
│   ├── outputs.tf                  # Exported Lambda & IAM role ARNs
│   └── terraform.tfvars.example    # Template for environment variables
├── build.ps1                       # Cross-platform Linux dependency & bundle builder
├── requirements.txt                # Pinned Python dependencies
└── .gitignore                      # Excludes secrets, state files & build artifacts
```

## Tech Stack
• Runtime & Language: Python 3.12, PyMongo (bson.ObjectId) <br>
• Infrastructure as Code: HashiCorp Terraform (hashicorp/aws, hashicorp/archive) <br>
• Cloud Services: AWS Lambda, AWS IAM, Amazon CloudWatch Logs, MongoDB Atlas <br>
• Build Tooling: PowerShell (pip --platform manylinux2014_x86_64)

## Prerequisites
• Terraform (>= 1.5.0) <br>
• AWS CLI configured with valid credentials (aws configure) <br>
• Python 3.12 & pip <br>
• A MongoDB Atlas cluster URI

## Setup & Deployment

### 1. Configure Terraform Variables

Copy the example variables file and fill in your MongoDB Atlas connection details:

powershell

```ps1
Copy-Item terraform\terraform.tfvars.example terraform\terraform.tfvars
```

Edit terraform/terraform.tfvars:
hcl

```hcl
aws_region       = "ap-southeast-2"
mongodb_uri      = "mongodb+srv://<username>:<password>@<cluster>.mongodb.net/?retryWrites=true&w=majority"
mongodb_db       = "myservices"
lambda_func_name = "delete-contact-message"
ec2_role_name    = "my-services-backend-ec2-role"
```


### 2. Build the Linux Deployment Bundle

Run the PowerShell build script to install Linux-compatible wheels and package src/ into build/:
powershell

```ps1
.\build.ps1
```

### 3. Provision Infrastructure with Terraform

Initialize Terraform and apply the infrastructure configuration:
powershell

```ps1
cd terraform
terraform init
terraform apply
```

(Tip: On memory-constrained Windows environments, prefix terraform apply with \$env:GOGC = "30" to reduce provider memory overhead.)

## Testing & Verification

Invoke via AWS CLI

powershell

```ps1
aws lambda invoke `
  --function-name delete-contact-message `
  --region ap-southeast-2 `
  --cli-binary-format raw-in-base64-out `
  --payload '{\"action\": \"delete_message\", \"messageId\": \"000000000000000000000000\"}' `
  response.json

Get-Content response.json
Remove-Item response.json
```


Expected Payload Contract

Request Event:

json
```
{
  "action": "delete_message",
  "messageId": "6769a1b2c3d4e5f6a7b8c9d0"
}
```

Success Response (200):
json
```
{
  "statusCode": 200,
  "body": "{\"success\": true, \"message\": \"Message deleted successfully\"}"
}
```

## Security Practices

• terraform.tfvars, *.tfstate, .terraform/, and build/ are strictly excluded via .gitignore. <br>
• Sensitive database credentials are injected into Lambda as encrypted environment variables at deploy time. <br>
• Cross-service authentication relies on AWS IAM Instance Profiles rather than static IAM user access keys.

## Live Production Application

This serverless microservice is actively deployed and integrated into my live Services & Portfolio platform:
* **Live Website:** [MyServices Live Production App](https://my-services-pi.vercel.app)