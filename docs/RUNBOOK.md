# Local Runbook — online-shop on kind (WSL Ubuntu)

End-to-end: Terraform provisions kind, Docker builds images, Ansible post-configures and deploys, ingress serves the app.

## 0. Prerequisites
| Tool | Version | Check |
|---|---|---|
| Docker | 24+ | `docker info` |
| kind | 0.23+ | `kind version` |
| Terraform | 1.5+ | `terraform version` |
| kubectl | 1.29+ | `kubectl version --client` |
| Helm | 3.14+ | `helm version` |
| Ansible | 2.16+ | `ansible --version` |
| JDK + Maven | 21 / 3.9 | `mvn -v` (only for running tests locally) |

## 1. Provision the cluster (Terraform)
```bash
cd infra/terraform
terraform init
terraform plan -out=tfplan
terraform apply tfplan
export KUBECONFIG=$PWD/kubeconfig-online-shop
kubectl config current-context   # must be kind-online-shop
kubectl get nodes                # 1 control-plane + 2 workers
```

## 2. Build and load images
```bash
cd ../..
docker build -t product-api:local apps/product-api
docker build -t shop-web:local apps/shop-web
kind load docker-image product-api:local --name online-shop
kind load docker-image shop-web:local --name online-shop
```

## 3. Create the vault (one time)
```bash
cp ansible/group_vars/vault.yml.example ansible/group_vars/vault.yml
# edit postgres_password to a strong value
ansible-vault encrypt ansible/group_vars/vault.yml
```

## 4. Post-configure and deploy (Ansible)
```bash
cd ansible
ansible-playbook site.yml --syntax-check
ansible-playbook site.yml --ask-vault-pass
```
This installs ingress-nginx (kind-tuned), creates the `shop` namespace + postgres secret, applies `k8s/overlays/dev`, waits for rollouts, and smoke-tests the ingress.

## 5. Verify
```bash
kubectl -n shop get pods,svc,ingress,netpol
curl -s http://shop.localtest.me:8080/ | head -20        # storefront HTML
curl -s http://shop.localtest.me:8080/api/products | jq . # JSON via same ingress
```
Open http://shop.localtest.me:8080 in a browser (localtest.me resolves to 127.0.0.1; on WSL2 use the Windows browser if ports are forwarded, else `wslview`).

## 6. Day-2 operations
```bash
kubectl -n shop logs deploy/product-api -f
kubectl -n shop rollout restart deploy/product-api
kubectl -n shop exec -it postgres-0 -- psql -U shop -d shopdb -c 'select * from products;'
kubectl -n shop rollout undo deploy/product-api        # rollback
kubectl diff -k k8s/overlays/dev                        # preview changes
```

## 7. Troubleshooting
| Symptom | Check |
|---|---|
| Pods `ImagePullBackOff` | Did you `kind load docker-image`? Overlay tags must be `:local` |
| Ingress 503 | `kubectl -n ingress-nginx get pods`; controller must run on control-plane (nodeSelector `ingress-ready=true`) |
| product-api CrashLoop | `kubectl -n shop logs deploy/product-api` — usually DB secret missing or Postgres not ready (Flyway fails fast) |
| Web loads but no products | NetworkPolicy: verify `allow-api-from-web-and-ingress` exists; test `kubectl -n shop exec deploy/shop-web -- wget -qO- http://product-api/api/products` |
| Port 8080 busy on host | Change `http_host_port` in terraform.tfvars, re-apply |

## 8. Teardown
```bash
cd infra/terraform && terraform destroy -auto-approve
```
