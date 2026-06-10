# Production-Grade GitOps Stack — Terraform + Kubernetes + ArgoCD

A fully automated GitOps pipeline running locally with kind. One `terraform apply` provisions the cluster. One `kubectl apply` hands control to ArgoCD. Every deployment after that is just a `git push`.

## Stack

| Tool | Role |
|---|---|
| **Terraform** | Provisions the kind cluster, installs ArgoCD and ingress-nginx via Helm |
| **Kubernetes** | Runs the workloads — deployments, autoscaling, RBAC, storage, ingress |
| **ArgoCD** | Watches this repo and syncs `apps/` to the cluster automatically |

## Project Structure

```
├── terraform/        # Infrastructure as Code — cluster + tooling
├── apps/             # Kubernetes manifests — ArgoCD syncs these
└── argocd/           # ArgoCD Application definition
```

## What's in `apps/`

- **Deployment** — nginx app with liveness/readiness probes and resource limits
- **HPA** — autoscales pods when CPU exceeds 50%
- **Ingress** — routes `myapp.local` traffic via ingress-nginx
- **ConfigMap + Secret** — environment config injected into pods
- **PersistentVolume** — durable storage mounted into the app
- **RBAC** — Role + RoleBinding scoping pod access to `data-team`
- **CronJob** — scheduled task running every minute
- **Job** — one-shot batch task

## How to Run

**1. Provision the cluster**
```bash
cd terraform
terraform init
terraform apply
```

**2. Register the repo with ArgoCD (once)**
```bash
kubectl apply -f argocd/app.yaml
```

**3. Access the ArgoCD UI**
```bash
kubectl port-forward svc/argocd-server -n argocd 8080:80
# open http://localhost:8080
# username: admin
# password: kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

**4. Deploy anything from now on**
```bash
git push   # ArgoCD detects the diff and syncs the cluster
```

## GitOps Flow

```
git push → ArgoCD detects diff → applies to cluster → cluster matches git
```

`selfHeal: true` means manual `kubectl` changes are automatically reverted — git is always the source of truth.
