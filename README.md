# AWS 3-Tier Infrastructure with Terraform

This Terraform repository provisions a secure, highly-available, and modular 3-tier infrastructure on Amazon Web Services (AWS) using industry best practices.

---

## Infrastructure Architecture

The provisioned architecture consists of the following components:

1. **Virtual Private Cloud (VPC)**
   - Custom VPC with DNS hostnames and resolution enabled.
   - Public subnets in two different Availability Zones (AZs) for internet-facing resources.
   - Private subnets in two different Availability Zones for isolated resources (e.g., databases).
   - An Internet Gateway (IGW) to allow outbound and inbound traffic for the public subnets.
   - Separate route tables and routing associations for public and private subnets.

2. **Web Tier (EC2)**
   - A Web Server (EC2 instance) deployed in a public subnet.
   - Dynamically resolves the latest Amazon Linux 2023 AMI.
   - Boostrapped with User Data to install and start an Apache (httpd) web server.
   - Configured with a `gp3` root volume (encrypted at rest) for better performance and cost-efficiency.

3. **Database Tier (RDS)**
   - A MySQL 8.0 database instance deployed in the private subnets.
   - Organized within an RDS DB Subnet Group across multiple AZs.
   - Storage autoscaling enabled (starts at 20GB, scales up to 100GB).
   - Storage encrypted at rest using KMS.
   - Public accessibility disabled.

4. **Storage Tier (S3)**
   - An S3 bucket dedicated to storing static assets.
   - Completely blocked from public access (S3 Public Access Block).
   - Server-Side Encryption (SSE-S3 AES256) enabled by default.
   - Versioning enabled for object protection and recovery.
   - Lifecycle configuration to transition older versions of files to Glacier (after 30 days) and delete them eventually (after 90 days) to optimize storage costs.

5. **Security Groups & IAM Roles**
   - **Web Security Group**: Allows HTTP (80) and HTTPS (443) traffic from anywhere. SSH (22) is restricted strictly to a pre-defined administrator IP range.
   - **Database Security Group**: Restricts inbound MySQL (3306) traffic strictly to the Web Server Security Group (no direct access from the internet or other resources). Outbound traffic is blocked.
   - **IAM Instance Profile**: Grants the EC2 instance read/write permissions directly to the static assets S3 bucket via an IAM Role without using or storing long-lived access credentials.

---

## Repository Structure

```text
.
├── modules/
│   └── vpc/
│       ├── main.tf          # Core VPC resource definitions (Subnets, IGW, Route Tables)
│       ├── variables.tf     # Variable definitions for the VPC module
│       └── outputs.tf       # Exported attributes of the VPC module
├── main.tf                  # Main resources (EC2, RDS, S3, IAM, Security Groups)
├── variables.tf             # Input variables for the root module
├── outputs.tf               # Outputs (Web IP, RDS Endpoint, S3 Bucket name)
├── provider.tf              # Provider configuration and S3 backend locking
├── terraform.tfvars         # Development environment values (git-ignored in production)
└── README.md                # Infrastructure documentation
```

---

## Terraform State & Backend Locking

To prevent state file corruption and enable collaboration, the Terraform state is stored remotely in an S3 bucket with state locking managed by a DynamoDB table.

### Configuration
In `provider.tf`, the backend configuration is specified as:
- **S3 Bucket**: `xbrain-080-terraform-week8`
- **DynamoDB Table**: `xbrain-080-terraform-lock`
- **Region**: `ap-southeast-1`

### Bootstrapping State Resources
Ensure that both the S3 bucket (`xbrain-080-terraform-week8`) and the DynamoDB table (`xbrain-080-terraform-lock` with Partition Key `LockID` of type `String`) are created on the AWS console or via the AWS CLI in the `ap-southeast-1` region before running `terraform init`.

---

## Getting Started

### Prerequisites
- AWS CLI configured with administrator credentials.
- Terraform CLI (version 1.5.0 or higher) installed.

### Execution Steps

1. **Clone the Repository**
   Navigate to your project directory containing the code.

2. **Configure Variables**
   Modify the values in `terraform.tfvars` to match your environment. In particular, update:
   - `admin_ssh_cidr` to your current public IP address (e.g., `203.0.113.50/32`) for secure SSH access.
   - `db_password` to a strong master password for the database.

3. **Initialize Terraform**
   Initialize the workspace and the S3 backend:
   ```bash
   terraform init
   ```

4. **Validate Configuration**
   Verify HCL syntax and configuration integrity:
   ```bash
   terraform validate
   ```

5. **Generate Plan**
   Run dry-run execution plan to see what resources will be created:
   ```bash
   terraform plan
   ```

6. **Apply Infrastructure**
   Deploy the infrastructure to AWS:
   ```bash
   terraform apply
   ```

7. **Destroy Infrastructure**
   Clean up resources when no longer needed:
   ```bash
   terraform destroy
   ```

---

## Implemented Best Practices

- **Modular Design**: Isolation of VPC networking resources into a reusable module.
- **Least Privilege Security Access**:
  - Inbound database access is limited to the Web Server SG.
  - SSH access is restricted to a specific IP, preventing global brute-force attempts.
  - S3 bucket has public access completely blocked.
- **Data Protection (Encryption at rest)**:
  - RDS instance storage is encrypted.
  - S3 bucket employs default AES256 server-side encryption.
  - EC2 root block volume is encrypted.
- **Password & Secrets Management**: Database master password defined as a `sensitive` variable, preventing it from appearing in standard log outputs.
- **Dynamic Data Sources**: Rather than hardcoding the AMI ID (which changes frequently and varies by region), the configuration looks up the latest Amazon Linux 2023 AMI dynamically.
- **Cost and Lifecycle Management**:
  - S3 objects transitions to cheaper Glacier storage class over time and automatically expires non-current versions.
  - Root volumes use `gp3` (3,000 IOPS and 125 MB/s baseline included free, 20% cheaper than gp2).
  - Skips database final snapshots in dev environment for quick teardown.
- **Consistent Tagging**: Standardized `Project`, `Environment`, `Owner`, and `ManagedBy` tags are applied globally to all taggable resources using the AWS provider `default_tags` block, preventing code repetition.
- **Dynamic and Resilient Subnet Mapping**: Utilizes `for_each` rather than `count` to instantiate public and private subnets. This avoids the index-shifting resource recreation bug that occurs when subnets are added or removed from lists.
