# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

**spendly-infra** manages Google Cloud Platform infrastructure for the Spendly application using Terraform. The repository is organized by environment (dev, staging, prod) with shared modules for reusable infrastructure components.

**Key Technologies:**
- Terraform (Infrastructure as Code)
- Google Cloud Platform (GCP)
- Remote state management via GCS
- Modular architecture for scalability

## Project Structure

```
spendly-infra/
├── CLAUDE.md                           # This file
├── backend.tf                          # Remote state configuration
├── provider.tf                         # GCP provider setup
├── variables.tf                        # Root-level input variables
├── outputs.tf                          # Root-level outputs
├── main.tf                             # Root-level infrastructure
├── terraform.tfvars.example            # Example variables template
│
└── terraform/
    ├── environments/
    │   ├── dev/
    │   │   ├── main.tf                # Dev environment resources
    │   │   ├── variables.tf           # Dev-specific variables
    │   │   ├── outputs.tf             # Dev-specific outputs
    │   │   ├── terraform.tfvars       # Dev variable values (local only)
    │   │   └── .terraform/            # Dev backend state (local)
    │   │
    │   ├── staging/                   # Staging configuration (future)
    │   └── prod/                      # Production configuration (future)
    │
    └── modules/
        └── artifact-registry/          # Docker image registry module
            ├── main.tf                # Artifact Registry resource
            ├── variables.tf           # Module input variables
            └── outputs.tf             # Module outputs
```

## Key Commands

### Initialize Terraform for an Environment

```bash
# Navigate to environment
cd terraform/environments/dev

# Initialize with explicit backend config
terraform init -backend-config="bucket=ai-lab-509305-spendly-tfstate"

# Verify backend is configured
terraform state list
```

### Set Up Remote State Bucket (One-time)

```bash
# Create GCS bucket for Terraform state
gcloud storage buckets create "gs://${PROJECT_ID}-spendly-tfstate" \
  --project="$PROJECT_ID" \
  --location="us-east4" \
  --default-storage-class=STANDARD \
  --uniform-bucket-level-access \
  --public-access-prevention

# Enable versioning for disaster recovery
gcloud storage buckets update "gs://${PROJECT_ID}-spendly-tfstate" \
  --versioning
```

### Plan & Apply

```bash
# From the environment directory (e.g., terraform/environments/dev)

# Review what will change (ALWAYS do this first)
terraform plan -out=tfplan

# Apply planned changes
terraform apply tfplan

# Or apply specific resource only
terraform apply -target=module.artifact_registry

# Apply without review (dangerous - only for hotfixes)
terraform apply -auto-approve
```

### Validate & Format
```bash
# Validate Terraform configuration syntax
terraform validate

# Format Terraform files to standard style
terraform fmt -recursive
```

### State Management
```bash
# Show current state
terraform state list
terraform state show <resource>

# Remove resource from state (without destroying)
terraform state rm <resource>

# Import existing GCP resources into state
terraform import <resource_type>.<name> <gcp_resource_id>
```

### Debugging
```bash
# Enable debug logging
export TF_LOG=DEBUG
terraform plan

# Disable debug logging
unset TF_LOG

# Show Terraform version and plugin info
terraform version
```

## Development Workflow

### Working with Dev Environment

```bash
cd terraform/environments/dev

# Validate configuration
terraform validate

# Format code
terraform fmt -recursive ../../

# Review what will change
terraform plan -out=tfplan

# Apply changes
terraform apply tfplan
```

### Workflow for Changes

1. **Create a feature branch** for infrastructure changes
2. **Make changes** to modules or environment configs
3. **Test in dev** environment first with `terraform plan` and `terraform apply`
4. **Validate** with `terraform validate` and `terraform fmt -recursive`
5. **Commit** changes (include plan file for review if needed)
6. **Review** pull request with team before merging
7. **Plan staging** changes by updating `terraform/environments/staging/`
8. **Plan prod** changes by updating `terraform/environments/prod/` (requires extra validation)

## Environment Setup

Before working with Terraform, ensure you have:

```bash
# Authenticate with GCP
gcloud auth login
gcloud auth application-default login

# Set your project
gcloud config set project ai-lab-509305

# Export environment variables
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-east4"
export TF_STATE_BUCKET="${PROJECT_ID}-spendly-tfstate"
```

## Important Architecture Decisions

### Environment Structure
- **Dev:** Sandbox environment for testing infrastructure changes (`terraform/environments/dev/`)
- **Staging:** Pre-production environment (to be created)
- **Prod:** Production environment (to be created)
- Each environment is isolated with its own state file and configuration

### Remote State (Backend)
- State is stored in single GCS bucket: `ai-lab-509305-spendly-tfstate`
- Bucket has versioning enabled for disaster recovery
- Each environment's state is isolated via prefix: `terraform/state`
- Backend is configured via `-backend-config` flag during `terraform init`
- **Never commit `terraform.tfstate` files locally**

### Modules
- Modules are under `terraform/modules/` and are reusable across environments
- Currently implemented: `artifact-registry` (Docker image repository)
- Each module has its own `variables.tf` and `outputs.tf`
- Environments compose modules by importing them in `main.tf`

### Variables & Secrets
- Environment-specific vars are in `terraform/environments/{env}/terraform.tfvars`
- Sensitive values must use Google Secret Manager (never in tfvars)
- `.gitignore` prevents committing `terraform.tfvars` files
- Use `.tfvars.example` for documenting required variables

### Naming Conventions
- Resources: `{app}-{environment}-{type}` or use GCP defaults
- Example: `spendly-dev-artifactregistry`, `spendly-docker`
- Use lowercase and hyphens throughout
- Keep names short but descriptive

## Common Tasks

### Add a new module

1. **Create module structure:**
   ```bash
   mkdir -p terraform/modules/my-module
   touch terraform/modules/my-module/{main.tf,variables.tf,outputs.tf}
   ```

2. **Define module in `main.tf`:**
   ```hcl
   resource "google_..." "example" {
     # Configuration
   }
   ```

3. **Reference in environment config:**
   ```bash
   cd terraform/environments/dev
   # Edit main.tf to add:
   # module "my_module" {
   #   source = "../../modules/my-module"
   #   # Pass variables
   # }
   ```

4. **Test and apply:**
   ```bash
   terraform plan -out=tfplan
   terraform apply tfplan
   ```

### Promote changes from dev to staging

```bash
# Test thoroughly in dev first
cd terraform/environments/dev
terraform plan

# Copy configuration to staging
cp terraform/environments/dev/*.tf terraform/environments/staging/

# Update staging-specific variables if needed
nano terraform/environments/staging/terraform.tfvars

# Plan and apply in staging
cd terraform/environments/staging
terraform init -backend-config="bucket=ai-lab-509305-spendly-tfstate"
terraform plan
terraform apply
```

### Add a new artifact repository

1. Create a new module or update `modules/artifact-registry/`
2. Update `terraform/environments/dev/terraform.tfvars` with repository details
3. Run `terraform plan` to preview
4. Run `terraform apply` to create the repository

### Destroy infrastructure (carefully)

```bash
cd terraform/environments/dev

# Plan destruction (always review first)
terraform plan -destroy -out=tfplan

# Review and apply destruction
terraform apply tfplan

# Or destroy specific resource
terraform destroy -target=module.artifact_registry
```

## State Management Best Practices

- **Never** manually edit `terraform.tfstate` files
- **Always** use `terraform state` commands for state manipulation
- **Back up** state before major operations
- **Lock** state during CI/CD pipelines (backend.tf handles this)
- **Use `terraform import`** to adopt existing resources instead of recreating

## Troubleshooting

### State Lock Issues
```bash
# If state lock is stuck, force unlock (use with caution)
terraform force-unlock <lock_id>
```

### Authentication Issues
```bash
# Verify GCP credentials
gcloud auth list
gcloud config get-value project

# Refresh application default credentials
gcloud auth application-default login
```

### Module Not Found
```bash
# Reinitialize Terraform
rm -rf .terraform/
terraform init
```

## Security & Compliance

- All infrastructure changes must be reviewed via pull request
- Apply changes only from main branch
- Use least-privilege IAM roles for service accounts
- Encrypt sensitive data in transit and at rest
- Regularly audit state files and access logs
- Never commit `terraform.tfvars` with real credentials

## Quick Start

```bash
# 1. Authenticate with GCP
gcloud auth login
gcloud auth application-default login

# 2. Set environment variables
export PROJECT_ID="ai-lab-509305"
export REGION="us-east4"

# 3. Navigate to dev environment
cd /Users/amit/projects/spendly-infra/terraform/environments/dev

# 4. Initialize Terraform
terraform init -backend-config="bucket=${PROJECT_ID}-spendly-tfstate"

# 5. Plan changes
terraform plan -out=tfplan

# 6. Apply changes
terraform apply tfplan
```

## Troubleshooting Quick Links

| Issue | Solution |
|-------|----------|
| Backend bucket doesn't exist | Run one-time setup commands in "Set Up Remote State Bucket" section above |
| Variable not found | Ensure variables are declared in `variables.tf` for the environment |
| State lock timeout | Force unlock with `terraform force-unlock <lock_id>` (use with caution) |
| Provider version mismatch | Update `.terraform.lock.hcl` with `terraform init -upgrade` |
| Module not found | Run `terraform init` from the correct environment directory |

## References

- [Terraform GCP Provider Docs](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [GCP Best Practices](https://cloud.google.com/docs/terraform/best-practices)
- [Terraform State Management](https://www.terraform.io/language/state)
- [Terraform Modules](https://www.terraform.io/language/modules)
