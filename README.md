# 🚀 Infrastructure Automation with Terraform & Ansible

## 📌 Overview

This repository demonstrates **Infrastructure as Code (IaC)** using **Terraform** to provision and manage cloud infrastructure in a scalable, repeatable, and automated way, along with **Ansible** for configuration management.

This project reflects real-world DevOps practices including:

* Infrastructure as Code (IaC)
* Modular Terraform design
* Remote backend configuration
* State management and locking
* Secure authentication practices
* Configuration management using Ansible
* Production-ready project structure

---

## 🛠 Tech Stack

* Terraform
* AWS Services: VPC, EC2, S3, IAM, ALB, SSM, CloudFront, VPN, ACM
* Ansible
* Git & GitHub

---

## 📂 Project Structure

```
Terraform/
│
├── main.tf              # Defines core infrastructure resources
├── provider.tf          # Provider configuration (AWS)
├── variables.tf         # Input variables
├── outputs.tf           # Output values
├── parameters.tf        # Stores values in AWS SSM Parameter Store
├── terraform.tfvars     # Variable values (excluded in production)
├── .gitignore           # Ignored files
└── README.md            # Project documentation
```

---

## ⚙️ Prerequisites

Ensure the following tools are installed and configured:

* Terraform (`terraform -v`)
* AWS CLI (`aws configure`)
* IAM user with required permissions
* Git
* Ansible

---

## 🔐 Authentication Setup

Terraform authenticates using:

### Option 1: AWS CLI

```
aws configure
```

### Option 2: Environment Variables

```
export AWS_ACCESS_KEY_ID="your_access_key"
export AWS_SECRET_ACCESS_KEY="your_secret_key"
```

⚠️ **Important:** Never commit secrets to GitHub.

---

## 🚀 How to Use This Project

### 1️⃣ Initialize Terraform

```
terraform init
```

Downloads providers and initializes backend.

---

### 2️⃣ Validate Configuration

```
terraform validate
```

Checks for syntax and configuration issues.

---

### 3️⃣ Format Code

```
terraform fmt
```

Ensures consistent formatting.

---

### 4️⃣ Plan Infrastructure

```
terraform plan
```

Shows execution plan before applying changes.

---

### 5️⃣ Apply Infrastructure

```
terraform apply
```

Auto-approve:

```
terraform apply -auto-approve
```

---

### 6️⃣ Destroy Infrastructure

```
terraform destroy
```

---

## ⚙️ Configuration Management (Ansible)

After provisioning infrastructure using Terraform, **Ansible** is used for:

* Application deployment
* Package installation
* Server configuration
* Service management

### Example:

```
ansible-playbook -i inventory playbook.yml
```

---

## 🏗 Architecture Overview

This project provisions:

* VPC with public/private subnets
* EC2 instances for application hosting
* S3 bucket for Terraform remote state
* DynamoDB table for state locking
* IAM roles and policies for secure access
* AWS SSM Parameter Store for secret management
* AWS Backup for EC2/EBS recovery points

---

## 🔁 DevOps Workflow

1. Developer pushes code to GitHub
2. Terraform provisions infrastructure
3. Ansible configures servers
4. Application is deployed automatically

---

## 📦 State Management

Terraform generates:

```
terraform.tfstate
terraform.tfstate.backup
```

These files:

* Store infrastructure metadata
* Map real resources to configuration
* Must NOT be committed

### ✅ Best Practice: Remote Backend

* S3 for state storage
* use_lockfile = true  for state locking

### Example:

```hcl
terraform {
  backend "s3" {
    bucket         = "my-terraform-state-bucket"
    key            = "terraform/terraform.tfstate"
    region         = "ap-south-1"
    use_lockfile   = true 
    encrypt        = true
  }
}
```

---

## 🔄 Versioning

```hcl
terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```

---

## 💾 Infrastructure Backup

The `95-backup` layer creates an AWS Backup plan for the following resources:

| Resource | Included |
|----------|----------|
| EBS volumes | Yes |
| RDS database instances | Yes |
| RDS clusters | Yes |
| EC2 instances | No |
| Other AWS resources | No |

### Backup configuration

| Setting | Value |
|---------|-------|
| Backup plan | `roboshop-dev-infrastructure` |
| Vault | `roboshop-dev-infrastructure` |
| Schedule | Daily at `13:00 IST` |
| Timezone | `Asia/Kolkata` |
| Retention | 7 days |
| AWS Region | `us-east-1` |

The repository currently has no RDS resources, so active backups cover EBS volumes.

### Deploy

```bash
cd 95-backup
terraform init
terraform apply
```

The plan uses explicit resource ARN patterns; tags are not required:

```text
arn:aws:ec2:us-east-1:<account-id>:volume/*
arn:aws:rds:us-east-1:<account-id>:db:*
arn:aws:rds:us-east-1:<account-id>:cluster:*
```

### Backup types

| Type | How it starts | Identification |
|------|---------------|----------------|
| Automatic | Runs daily at 13:00 IST | Associated with `roboshop-dev-infrastructure` |
| Manual | Starts with **Run on demand** | No backup-plan association |

Automatic and manual backups are separate jobs.

### Verify

1. Open **AWS Backup** in `us-east-1`.
2. Go to **Backup plans** and open `roboshop-dev-infrastructure`.
3. Confirm the schedule is `cron(0 13 * * ? *)`.
4. Go to **Jobs** and check the backup status.
5. Go to **Vaults → roboshop-dev-infrastructure → Recovery points**.

### Restore

Restore an EBS volume or RDS database from a completed recovery point in the AWS Backup console.

Terraform remains the source of truth for networking, IAM, load balancers, DNS, and other infrastructure resources.



### Immutable backup option

AWS Backup Vault Lock is enabled in **governance mode**.

| Setting | Value |
|---------|-------|
| Minimum retention | 7 days |
| Maximum retention | 10 days |
| Changeable period | 3 days |
| Permanent lock date | December 14, 2026 at 14:26:59 IST |


Vaults locked in governance mode can have the lock removed by users with sufficient IAM permissions.

Vaults locked in compliance mode cannot be deleted once the cooling-off period ("grace time") expires if any recovery points are in the vault. During grace time, you can still remove the vault lock and change the lock configuration.

#### Governance period

- Administrators can manage or remove the vault lock until the permanent lock date.
- Recovery points cannot be deleted before their minimum retention period expires.
- The lock configuration can be changed during the 3-day governance period.
- After the grace period, the lock becomes permanent in governance mode.
- Administrators cannot change or remove the lock after the grace period ends.

#### Compliance mode

Compliance mode is not enabled by the current `changeable_for_days = 3` setting. To enable it, set `changeable_for_days = 0` and apply the Terraform configuration before the governance period ends.

- No IAM user, IAM role, administrator, or AWS root user can remove or change the lock.
- Recovery points remain protected until their retention period expires.
- The vault cannot be deleted while protected recovery points exist.
- The lock cannot normally be deactivated after it becomes permanent.

To avoid permanent locking, change or remove the vault lock before **December 14, 2026 at 14:26:59 IST**.

---

## 🧠 Best Practices Followed

* Modular and scalable structure
* Variables used instead of hardcoding
* Sensitive data secured
* Clean and readable code
* Remote state management
* Version-controlled infrastructure
* Reproducible deployments

---

## 📊 Commands Cheat Sheet

| Command            | Description            |
| ------------------ | ---------------------- |
| terraform init     | Initialize project     |
| terraform validate | Validate configuration |
| terraform fmt      | Format code            |
| terraform plan     | Preview changes        |
| terraform apply    | Apply changes          |
| terraform destroy  | Destroy infrastructure |
| terraform show     | Display current state  |

---

## 🔍 Troubleshooting

### Git Non-Fast-Forward Error

```
git pull --rebase
```

### Terraform State Lock Issue

* Remove stale lock entry if needed

---

## 📈 Future Improvements

* Implement CI/CD using GitHub Actions 
* Convert code into reusable Terraform modules
* Introduce multi-environment setup (dev/stage/prod)
* Integrate monitoring (Prometheus, Grafana)
* Deploy applications on Kubernetes (EKS)

---

## 🖼 Architecture Diagram

![Architecture](roboshop.jpg)

---



Yes. The warning means the vault lock will become compliance mode on December 14, 2026 at 14:26:59 IST.

After that:

No one can change or delete the vault lock, including the AWS root user.
Recovery points cannot be deleted before their retention period.
The lock cannot be removed through normal Terraform or AWS Console actions.
The vault can only be deleted after all recovery points expire and the vault is empty.
Account termination is an extreme last resort, but it is not a normal recovery method.