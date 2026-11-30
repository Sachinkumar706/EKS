ROOT        := $(abspath $(dir $(lastword $(MAKEFILE_LIST))))
TF_DIR      := $(ROOT)/terraform
TFVARS      := $(TF_DIR)/tfvars/poc.tfvars
PLAN_FILE   := $(TF_DIR)/tfplan
CLUSTER     := nielsen-eks-upgrade-poc
REGION      := ap-south-1
DEMO_CHART  := $(ROOT)/apps/demo-app
LEGACY_CHART:= $(ROOT)/apps/legacy-app

TF := $(shell command -v tofu 2>/dev/null || command -v terraform 2>/dev/null)

.PHONY: init plan plan-out apply apply-plan destroy kubeconfig verify-addons \
	demo-app demo-app-delete helm-diff helm-diff-drift helm-dry-run \
	legacy-app legacy-app-delete pluto-135 pluto-file tools

check-tf:
	@test -n "$(TF)" || (echo "Install OpenTofu (tofu) or Terraform"; exit 1)

init: check-tf
	cd $(TF_DIR) && $(TF) init -upgrade

plan: check-tf
	cd $(TF_DIR) && $(TF) plan -var-file=$(TFVARS)

plan-out: check-tf
	cd $(TF_DIR) && $(TF) plan -var-file=$(TFVARS) -out=$(PLAN_FILE)
	@echo "Review $(PLAN_FILE) then: make apply-plan"

apply: check-tf
	cd $(TF_DIR) && $(TF) apply -var-file=$(TFVARS)

apply-plan: check-tf
	cd $(TF_DIR) && $(TF) apply $(PLAN_FILE)

destroy: check-tf
	cd $(TF_DIR) && $(TF) destroy -var-file=$(TFVARS)

kubeconfig:
	aws eks update-kubeconfig --region $(REGION) --name $(CLUSTER)
	kubectl config current-context
	kubectl get nodes -o wide

verify-addons:
	@for a in vpc-cni coredns kube-proxy aws-ebs-csi-driver aws-efs-csi-driver eks-pod-identity-agent cert-manager kube-state-metrics metrics-server prometheus-node-exporter; do \
	  aws eks describe-addon --cluster-name $(CLUSTER) --addon-name $$a --region $(REGION) \
	    --query 'addon.{name:addonName,version:addonVersion,status:status}' --output text; \
	done

demo-app:
	helm upgrade --install demo-app $(DEMO_CHART) \
	  --namespace demo-app --create-namespace \
	  -f $(DEMO_CHART)/values.yaml \
	  --wait
	kubectl -n demo-app get pods,svc

demo-app-delete:
	helm uninstall demo-app -n demo-app || true

helm-diff:
	helm diff upgrade demo-app $(DEMO_CHART) \
	  --namespace demo-app \
	  -f $(DEMO_CHART)/values.yaml \
	  --detailed-exitcode; echo "exit=$$?"

helm-diff-drift:
	helm diff upgrade demo-app $(DEMO_CHART) \
	  --namespace demo-app \
	  -f $(DEMO_CHART)/values-drift.yaml \
	  --detailed-exitcode; echo "exit=$$?"

helm-dry-run:
	helm upgrade demo-app $(DEMO_CHART) \
	  --namespace demo-app \
	  -f $(DEMO_CHART)/values.yaml \
	  --dry-run=server

legacy-app:
	helm upgrade --install legacy-app $(LEGACY_CHART) \
	  --namespace legacy-app --create-namespace \
	  -f $(LEGACY_CHART)/values.yaml \
	  --wait

legacy-app-delete:
	helm uninstall legacy-app -n legacy-app || true

pluto-135:
	pluto detect-all-in-cluster --target-versions k8s=v1.35 -o wide || true

pluto-file:
	pluto detect $(ROOT)/lab-negatives/pluto/deprecated-apis.yaml \
	  --target-versions k8s=v1.35 -o wide || true

tools:
	@command -v aws >/dev/null
	@command -v kubectl >/dev/null
	@command -v helm >/dev/null
	@helm plugin list 2>/dev/null | grep -q '^diff' || helm plugin install https://github.com/databus23/helm-diff --verify=false
	@command -v pluto >/dev/null || (echo "Install pluto: https://github.com/FairwindsOps/pluto/releases"; exit 1)
	@echo "tools ok"
