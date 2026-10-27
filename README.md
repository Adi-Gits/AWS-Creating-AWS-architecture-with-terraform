# AWS Architecture Provisioning with Terraform

![Terraform](https://img.shields.io/badge/Terraform-1.17.0-7B42BC?logo=terraform)
![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900?logo=amazonaws)
![IaC](https://img.shields.io/badge/IaC-Terraform-blue)
![Status](https://img.shields.io/badge/Project-Completed-success)

## Overview

This project demonstrates how to provision a complete AWS infrastructure environment using **Terraform Infrastructure as Code (IaC)**.

The implementation starts with an AWS EC2 host used as the Terraform execution environment. An IAM role with EC2 and S3 permissions is attached to the host instance, and Terraform is then used to create the required AWS resources from a `main.tf` configuration.

The documented project provisions the following resources:

- Amazon VPC
- Public subnet
- Internet Gateway
- Route table
- Route table association
- EC2 instance
- Security group
- Amazon S3 bucket
- IAM role attached to the Terraform host EC2 instance

The Terraform execution flow demonstrated in the project is:

```text
terraform init
      ↓
terraform validate
      ↓
terraform plan
      ↓
terraform apply
```

> **Source note:** This repository documentation is based on the supplied project walkthrough and screenshots. The original material does not expose the complete `main.tf` source, so this README documents the verified architecture and execution process without inventing missing Terraform configuration.

---

## Architecture

```mermaid
flowchart TB
    A[Terraform Host EC2] --> B[IAM Role]
    B --> C[EC2 + S3 Permissions]

    A --> D[Terraform]
    D --> E[AWS Provider<br/>eu-north-1]

    E --> V[VPC<br/>10.0.0.0/16]
    V --> S[Public Subnet<br/>10.0.1.0/24]
    V --> IGW[Internet Gateway]
    V --> RT[Route Table]
    RT --> ASSOC[Route Table Association]
    S --> EC2[Application EC2]
    EC2 --> SG[Security Group]

    E --> S3[S3 Bucket]
```

### Network design

| Component | Configuration |
|---|---|
| AWS Region | `eu-north-1` |
| VPC CIDR | `10.0.0.0/16` |
| Public Subnet CIDR | `10.0.1.0/24` |
| Subnet Type | Public |
| Public IP assignment | Enabled on launch |
| Terraform host | EC2 |
| Object storage | S3 |
| IAM | EC2 + S3 permissions |

The public subnet configuration shown in the project enables automatic public IP assignment for instances launched into the subnet.

---

## Repository Structure

A clean GitHub repository can be organized as:

```text
terraform-aws-architecture/
├── README.md
├── docs/
│   └── STEP-BY-STEP-GUIDE.docx
├── terraform/
│   ├── main.tf
│   ├── variables.tf        # optional, if used
│   ├── outputs.tf          # optional, if used
│   └── terraform.tfvars    # local only; do not commit secrets
├── screenshots/
│   ├── ec2/
│   ├── iam/
│   └── terraform/
└── .gitignore
```

If the original implementation uses only `main.tf`, keep that structure rather than creating empty files just for convention.

---

## Technologies Used

- **Amazon Web Services (AWS)**
- **Terraform 1.17.0**
- **Amazon EC2**
- **Amazon VPC**
- **Amazon S3**
- **AWS IAM**
- **Security Groups**
- **Internet Gateway**
- **Route Tables**
- **Ubuntu/Linux**

---

## Implementation Flow

### 1. Create the Terraform host

An Ubuntu EC2 instance is created and used as the machine from which Terraform is executed.

Terraform is installed on this host and verified with:

```bash
terraform -v
```

The project screenshot shows Terraform version **1.17.0**.

### 2. Configure IAM access

An IAM role named in the walkthrough as `demo_role_terraform` is created with permissions for EC2 and S3.

The role is attached to the Terraform host EC2 instance.

This avoids placing long-lived AWS access keys directly in the Terraform configuration.

### 3. Create Terraform configuration

A working directory is created on the host:

```bash
mkdir demo
cd demo
touch main.tf
```

The AWS provider is configured for:

```hcl
provider "aws" {
  region = "eu-north-1"
}
```

The project configuration includes a VPC and public subnet similar to:

```hcl
resource "aws_vpc" "demo_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "terraform-demo_vpc"
  }
}

resource "aws_subnet" "demo_subnet" {
  vpc_id                  = aws_vpc.demo_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "eu-north-1a"
  map_public_ip_on_launch = true

  tags = {
    Name = "terraform-demo_subnet"
  }
}
```

The complete original `main.tf` should be committed to the repository separately.

---

## Terraform Lifecycle

### Initialize

```bash
terraform init
```

Downloads the required provider and initializes the working directory.

### Validate

```bash
terraform validate
```

Checks whether the Terraform configuration is syntactically and structurally valid.

Expected result:

```text
Success! The configuration is valid.
```

### Plan

```bash
terraform plan
```

Creates an execution plan showing what Terraform intends to create, modify, or destroy.

The supplied project screenshot shows:

```text
Plan: 8 to add, 0 to change, 0 to destroy.
```

### Apply

```bash
terraform apply
```

Review the plan and type:

```text
yes
```

The project walkthrough shows a successful Terraform apply.

---

## Resources Created

The Terraform state shown in the project contains these resources:

```text
aws_instance.demo_instance
aws_internet_gateway.demo_igw
aws_route_table.demo_RT
aws_route_table_association.demo_association
aws_s3_bucket.demo_bucket
aws_security_group.demo_sg
aws_subnet.demo_subnet
aws_vpc.demo_vpc
```

You can inspect the state with:

```bash
terraform state list
```

---

## Verification

After deployment, verify the infrastructure from Terraform:

```bash
terraform state list
```

You can also inspect individual resources:

```bash
terraform state show aws_vpc.demo_vpc
terraform state show aws_subnet.demo_subnet
terraform state show aws_instance.demo_instance
```

From the AWS Console, verify:

1. VPC exists with CIDR `10.0.0.0/16`.
2. Public subnet exists with CIDR `10.0.1.0/24`.
3. Internet Gateway is attached.
4. Route table and association exist.
5. Security group exists.
6. EC2 instance exists.
7. S3 bucket exists.
8. IAM role is attached to the Terraform host.

---

## Destroy Infrastructure

When the environment is no longer required:

```bash
terraform destroy
```

Review the proposed deletions and confirm with:

```text
yes
```

> **Important:** `terraform destroy` can permanently remove cloud resources and data. Do not run it against an environment containing important data without reviewing the plan first.

---

## Security Considerations

For a GitHub repository:

- Never commit AWS access keys or secret keys.
- Never commit passwords, private keys, or tokens.
- Do not commit `terraform.tfvars` if it contains secrets.
- Do not commit `.terraform/`.
- Do not commit `terraform.tfstate` to a public repository.
- Use IAM roles where possible.
- Follow least-privilege permissions instead of broad administrative access.

Recommended `.gitignore`:

```gitignore
.terraform/
*.tfstate
*.tfstate.*
*.tfvars
*.tfvars.json
crash.log
crash.*.log
override.tf
override.tf.json
*_override.tf
*_override.tf.json
.terraform.lock.hcl
```

For a production repository, review the exact files you want to version-control before applying this `.gitignore`.

---

## Key DevOps / Cloud Concepts Demonstrated

This project demonstrates practical understanding of:

- Infrastructure as Code
- Terraform provider configuration
- Terraform lifecycle: init → validate → plan → apply
- AWS VPC networking
- Public subnet design
- Internet Gateway
- Route tables and associations
- EC2 provisioning
- Security groups
- S3 provisioning
- IAM roles
- IAM-based access from EC2
- Terraform state inspection
- Infrastructure cleanup using `terraform destroy`

---

## Interview Explanation

A concise way to explain this project in an interview:

> "I created an AWS infrastructure environment using Terraform as Infrastructure as Code. I first provisioned an EC2 instance as the Terraform execution host and attached an IAM role with EC2 and S3 permissions. I then created the AWS resources through Terraform, including a VPC, public subnet, Internet Gateway, route table, security group, EC2 instance and S3 bucket. I followed the standard Terraform lifecycle of init, validate, plan and apply, and verified the deployed resources using Terraform state. The project helped me understand how AWS infrastructure can be provisioned consistently and repeatably instead of creating each resource manually through the console."

---

## Future Improvements

The current project can be extended into a more production-oriented Terraform repository by adding:

- Separate `variables.tf`, `outputs.tf` and `providers.tf`
- Remote Terraform state using S3
- State locking
- Reusable Terraform modules
- Multiple environments such as dev/stage/prod
- Private and public subnet separation
- NAT Gateway
- Application Load Balancer
- Auto Scaling Group
- CloudWatch monitoring
- Secrets Manager
- CI/CD using Jenkins or GitHub Actions
- Terraform formatting and validation in CI
- `terraform plan` as a pull-request check
- Security scanning with tools such as Checkov or tfsec

---

## Author

**Aditya Deshmukh**

DevOps Engineer | AWS | Terraform | Jenkins | Linux | Git | Java | Spring Boot

This project is intended as a practical demonstration of AWS infrastructure provisioning using Terraform.
