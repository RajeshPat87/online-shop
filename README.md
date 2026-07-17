# online-shop — Two-Tier Microservices on kind (DevSecOps Reference)

Spring Boot storefront (HTML/CSS) + product API + PostgreSQL, provisioned with Terraform (kind), post-configured with Ansible, delivered by a DevSecOps GitHub Actions pipeline.

## Architecture
```
Browser → ingress-nginx (kind hostPort 8080)
   ├── /      → shop-web  (Spring Boot + Thymeleaf, HTML/CSS)   [tier: frontend]
   └── /api   → product-api (Spring Boot REST + Flyway)         [tier: backend]
                     └── postgres (StatefulSet + PVC)           [tier: data]
NetworkPolicies: default-deny; web→api→db only.
```

## Stack mapping to standards
| Concern | Implementation |
|---|---|
| Infra as Code | Terraform kind provider — all 8 block types (terraform, provider, resource, data, variable, output, locals, module) |
| Post-config | Ansible roles (cluster_bootstrap, ingress_nginx, app_deploy), idempotent, secrets via ansible-vault |
| K8s conventions | restricted PSS, non-root, probes, requests/limits, PDB, HPA, kustomize base+overlays |
| Ingress | ingress-nginx; Ingress = rules, controller = data path |
| DevSecOps CI | gitleaks → hadolint/kube-linter → checkov → mvn verify + Trivy fs → image build + Trivy image + SBOM → ephemeral kind e2e |
| AI collaboration | CLAUDE.md + `.claude/rules/*.md` scoped rules per the repository blueprint |

## Quick start
```bash
make all        # infra → build → load → configure (ansible) → smoke
```
Full steps: [docs/RUNBOOK.md](docs/RUNBOOK.md)

## Repository layout
```
apps/            product-api, shop-web (Java 21, Spring Boot 3.3)
infra/terraform/ kind cluster (module-based)
ansible/         site.yml + roles
k8s/             base + overlays/{dev,prod}
.github/         ci-cd.yml (DevSecOps pipeline)
CLAUDE.md        AI/repo working agreement
docs/RUNBOOK.md  local end-to-end runbook
```
