# CLAUDE.md — online-shop

Team-shared repository instructions. Context, not enforcement.

## 1. Repository Purpose
- Two-tier online shopping demo: shop-web (frontend) + product-api (backend) + PostgreSQL (data tier).
- This repository contains the Kubernetes desired state, kind infra (Terraform), and Ansible post-config.
- Prefer repository changes over direct cluster changes.

## 2. Repository Map
- Spring Boot services: `apps/product-api/`, `apps/shop-web/`
- Terraform (kind cluster): `infra/terraform/`
- Ansible post-config: `ansible/` (roles: cluster_bootstrap, ingress_nginx, app_deploy)
- Kustomize bases: `k8s/base/`; environment overlays: `k8s/overlays/{dev,prod}`
- CI/CD: `.github/workflows/ci-cd.yml`
- Runbook: `docs/RUNBOOK.md`

## 3. Environment Safety
- Confirm the target environment before planning.
- Confirm cluster context and namespace before cluster reads: `kubectl config current-context` must be `kind-online-shop` for local work.
- Treat `k8s/overlays/prod` as read-only unless approval is explicit.
- Never assume the current kubectl context is correct.

## 4. Kubernetes Conventions
- Namespace: `shop`. Pod Security Standard: `restricted`.
- Every workload has resource requests/limits, startup/readiness/liveness probes, non-root securityContext, dropped capabilities, readOnlyRootFilesystem (apps).
- Preserve existing labels, selectors, naming, and ownership.
- Never invent API versions, fields, CRDs, or annotations.
- Image tags: overlays pin tags; base uses placeholders. Never deploy `:latest` to prod.

## 5. Security Boundaries
- Never print, decode, or commit Secret values. Postgres credentials live only in `ansible/group_vars/vault.yml` (ansible-vault encrypted) and in-cluster Secrets.
- Never expose kubeconfig, tokens, or private keys.
- Do not broaden RBAC or remove NetworkPolicies without evidence and approval.
- Do not disable probes, Pod Security, or securityContext settings.

## 6. Change Workflow
1. Read the nearest instructions and affected files.
2. State assumptions and missing context.
3. Produce a plan before editing.
4. Make the smallest repository-scoped change.
5. Render, validate, review the diff.
6. Deploy via pull request + pipeline, not direct cluster edits.

## 7. Validation Commands
- `terraform -chdir=infra/terraform fmt -check -recursive && terraform -chdir=infra/terraform validate`
- `kubectl kustomize k8s/overlays/dev`
- `kubectl diff -k k8s/overlays/dev`
- `ansible-playbook ansible/site.yml --syntax-check`
- `mvn -f apps/product-api/pom.xml verify` (and shop-web)
- `kubectl config current-context`

## 8. Production Restrictions
- Do not apply directly to production.
- Do not delete namespaces, workloads, PVCs, or finalizers.
- Do not restart, scale, or roll back production without approval.
- Stop when the request exceeds the approved scope.

## 9. Required Output
- Files inspected, assumptions and missing evidence, proposed change and blast radius, validation results, remaining risks and rollback path.

## 10. Definition of Done
- Repository conventions preserved; rendered manifests valid; diff contains only intended changes; security and ownership controls intact; deployment follows the pipeline path.
