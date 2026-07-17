---
paths:
  - "infra/terraform/**/*.tf"
---
# Terraform Rules
- Run `terraform fmt` and `validate` before proposing.
- Never suggest `-auto-approve` for anything beyond local kind.
- Keep the 8-block structure: terraform/provider/resource/data/variable/output/locals/module in their dedicated files.
- State stays local for kind; never commit tfstate or kubeconfig.
