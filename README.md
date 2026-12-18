# ai-terraform-azurerm-components
Azure Terraform Kubernetes

## GitHub Actions CI/security coverage

This repository includes a GitHub Actions pipeline for free-tier private repositories covering:

- Terraform formatting and validation
- Terraform linting with TFLint
- Static/policy scanning with Checkov, uploaded as SARIF to GitHub code scanning
- Secret scanning with Gitleaks
- Dependabot updates for Terraform and GitHub Actions
