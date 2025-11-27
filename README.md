# AWS Infrastructure with Terraform & GitLab CI/CD

Automated AWS infrastructure deployment using Terraform with a complete GitLab CI/CD pipeline.
This project demonstrates Infrastructure as Code (IaC) best practices with modular design, remote state management, and automated deployment workflows.

![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazon-aws&logoColor=white)
![GitLab CI](https://img.shields.io/badge/GitLab_CI-FC6D26?style=for-the-badge&logo=gitlab&logoColor=white)

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                        AWS Cloud                            │
│  ┌───────────────────────────────────────────────────────┐  │
│  │                    VPC (10.0.0.0/16)                  │  │
│  │  ┌─────────────────────────────────────────────────┐  │  │
│  │  │           Public Subnet (10.0.1.0/24)           │  │  │
│  │  │              eu-central-1a                      │  │  │
│  │  │  ┌─────────────────────────────────────────┐    │  │  │
│  │  │  │           EC2 Instance                  │    │  │  │
│  │  │  │            (t2.micro)                   │    │  │  │
│  │  │  │         Security Group:                 │    │  │  │
│  │  │  │         - Inbound: SSH (22)             │    │  │  │
│  │  │  │         - Outbound: All traffic         │    │  │  │
│  │  │  └─────────────────────────────────────────┘    │  │  │
│  │  └─────────────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                    State Management                         │
│  ┌──────────────────┐    ┌─────────────────────────────┐    │
│  │    S3 Bucket     │    │      DynamoDB Table         │    │
│  │  (State File)    │◄──►│     (State Locking)         │    │
│  └──────────────────┘    └─────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

## Project Structure

```
.
├── .gitignore              # Git Ignore file for Terraform
├── .gitlab-ci.yml          # CI/CD pipeline configuration
├── backend.tf              # S3 remote state configuration
├── provider.tf             # AWS provider settings
├── main.tf                 # Root module - orchestrates VPC and Web modules
├── variables.tf            # Root-level variables
├── vpc/                    # VPC Module
│   ├── main.tf             # VPC, Subnet, Security Group resources
│   ├── variables.tf        # Module variables
│   └── outputs.tf          # Exports subnet and security group IDs
└── web/                    # Web/EC2 Module
    ├── main.tf             # EC2 instance configuration
    ├── variables.tf        # Module variables (sg, sn)
    └── outputs.tf          # Module outputs
```

## CI/CD Pipeline

The GitLab CI/CD pipeline consists of four stages:

```
┌──────────────┐    ┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│   Validate   │───►│     Plan     │───►│    Apply     │───►│   Destroy    │
│              │    │              │    │   (Manual)   │    │   (Manual)   │
│ - tf validate│    │ - tf plan    │    │ - tf apply   │    │ - tf destroy │
└──────────────┘    └──────────────┘    └──────────────┘    └──────────────┘
     Auto               Auto              Manual Trigger     Manual Trigger
```

| Stage | Description | Trigger |
|-------|-------------|---------|
| **Validate** | Checks Terraform configuration syntax and validity | Automatic |
| **Plan** | Creates execution plan and saves as artifact | Automatic |
| **Apply** | Deploys infrastructure to AWS | Manual |
| **Destroy** | Tears down all infrastructure | Manual |

## Prerequisites

Before using this project, ensure you have:

- AWS Account with appropriate permissions
- GitLab account with CI/CD enabled
- S3 bucket for Terraform state storage
- DynamoDB table for state locking

## Configuration

### 1. AWS Backend Setup

Create the S3 bucket and DynamoDB table for state management:
I wrote terraform files for that in a different repo
- GitLab CI/CD Terraform Bootstrap project: [@cicd_terraform_bootstrap](https://gitlab.com/ShaniNahaissi/cicd_terraform_bootstrap)

### 2. GitLab CI/CD Variables

Configure the following variables in GitLab (Settings → CI/CD → Variables):

| Variable | Description | Protected | Masked |
|----------|-------------|-----------|--------|
| `MY_AWS_ACCESS_KEY` | AWS Access Key ID | ✅ | ✅ |
| `MY_SECRET_KEY` | AWS Secret Access Key | ✅ | ✅ |

### 3. Customize Configuration

Update the following files according to your requirements:

**backend.tf** - Update bucket name:
```hcl
terraform {
  backend "s3" {
    bucket         = "your-bucket-name"
    dynamodb_table = "state-lock"
    key            = "state/terraform.tfstate"
    region         = "eu-central-1"
    encrypt        = true
  }
}
```

**vpc/main.tf** - Modify CIDR blocks or availability zone as needed:
```hcl
cidr_block        = "10.0.0.0/16"      # VPC CIDR
cidr_block        = "10.0.1.0/24"      # Subnet CIDR
availability_zone = "eu-central-1a"    # AZ
```

**web/main.tf** - Update AMI ID for your region:
```hcl
ami           = "ami-0a6793a25df710b06"  # Ubuntu in eu-central-1
instance_type = "t2.micro"
```

## Usage

### Local Development

```bash
# Initialize Terraform
terraform init

# Validate configuration
terraform validate

# Preview changes
terraform plan

# Apply infrastructure
terraform apply

# Destroy infrastructure
terraform destroy
```

### GitLab CI/CD

1. Push changes to the repository
2. Pipeline automatically runs **Validate** and **Plan** stages
3. Review the plan output in the pipeline
4. Manually trigger **Apply** to deploy infrastructure
5. Manually trigger **Destroy** when cleanup is needed

## Module Details

### VPC Module

Creates the networking layer:
- **VPC** with DNS support enabled
- **Public Subnet** with auto-assign public IP
- **Security Group** allowing SSH access (port 22)

**Outputs:**
- `pb_sn` - Public subnet ID
- `pb_sg` - Security group ID

### Web Module

Provisions compute resources:
- **EC2 Instance** (t2.micro) deployed in the public subnet
- Attached to the VPC's security group

**Inputs:**
- `sn` - Subnet ID (from VPC module)
- `sg` - Security Group ID (from VPC module)

## Security Considerations

- AWS credentials are stored as masked CI/CD variables
- State file is encrypted in S3
- DynamoDB provides state locking to prevent concurrent modifications
- Apply and Destroy stages require manual approval

## Author

**Shani Nahaissi**

- GitLab: [@ShaniNahaissi](https://gitlab.com/ShaniNahaissi)

## License

This project is open source and available under the [MIT License](LICENSE).
