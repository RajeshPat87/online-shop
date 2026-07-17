CLUSTER := online-shop
KUBECONFIG_PATH := infra/terraform/kubeconfig-$(CLUSTER)

.PHONY: all infra build load configure deploy smoke destroy

all: infra build load configure smoke

infra:            ## Provision kind cluster with Terraform
	cd infra/terraform && terraform init && terraform apply -auto-approve

build:            ## Build both service images
	docker build -t product-api:local apps/product-api
	docker build -t shop-web:local apps/shop-web

load:             ## Load images into kind (no registry needed)
	kind load docker-image product-api:local --name $(CLUSTER)
	kind load docker-image shop-web:local --name $(CLUSTER)

configure:        ## Ansible post-config: ingress, secrets, deploy
	cd ansible && ansible-playbook site.yml --ask-vault-pass

deploy:           ## Re-apply the dev overlay only
	KUBECONFIG=$(KUBECONFIG_PATH) kubectl apply -k k8s/overlays/dev

smoke:            ## Verify app through ingress
	curl -fsS http://shop.localtest.me:8080/ | grep -q KiranaKart && echo "SMOKE OK"

destroy:          ## Tear everything down
	cd infra/terraform && terraform destroy -auto-approve
