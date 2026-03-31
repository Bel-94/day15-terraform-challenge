# Day 15 — Working with Multiple Providers in Terraform

## What This Day Is About

On Day 15 of the 30-Day Terraform Challenge, the focus is on using **multiple providers** in Terraform. A provider is a plugin that lets Terraform talk to a platform like AWS, Docker, or Kubernetes.

Most real-world projects need more than one provider, or even the same provider configured differently (e.g. deploying to two AWS regions at once). This day covers exactly that through three hands-on projects.

---

## Projects Overview

| Project | What It Does | Provider(s) Used |
|---|---|---|
| 01-multi-provider-module | Deploys S3 buckets in two AWS regions using a reusable module | AWS (x2 — aliased) |
| 02-docker | Runs an nginx container on your local machine | Docker |
| 03-eks | Deploys a full Kubernetes cluster on AWS with nginx | AWS + Kubernetes |

---

## Prerequisites

Before running any of these projects, make sure you have the following installed and configured:

- [Terraform](https://developer.hashicorp.com/terraform/install) >= 1.0.0
- [AWS CLI](https://aws.amazon.com/cli/) configured with valid credentials (`aws configure`)
- [Docker Desktop](https://www.docker.com/products/docker-desktop) (for Project 02)
- [kubectl](https://kubernetes.io/docs/tasks/tools/) (for Project 03)
- An S3 bucket for remote state: `belinda-terraform-state-30daychallenge` in `us-east-1`

---

## Project Structure

Here is the full folder layout for Day 15. Each project is self-contained in its own directory.

```
day_15/
├── 01-multi-provider-module/
│   ├── live/                        ← Root module — run terraform here
│   │   ├── main.tf                  ← Defines providers and calls the module
│   │   └── outputs.tf               ← Exposes bucket names and ARNs
│   └── modules/
│       └── multi-region-app/        ← Reusable child module
│           ├── main.tf              ← Creates S3 buckets in both regions
│           ├── variables.tf         ← Input variables (app_name, environment, etc.)
│           └── outputs.tf           ← Returns bucket IDs and ARNs to the root
│
├── 02-docker/
│   ├── main.tf                      ← Pulls nginx image and creates container
│   ├── variables.tf                 ← Container name, port, image settings
│   └── outputs.tf                   ← Container name, ID, and access URL
│
├── 03-eks/
│   ├── main.tf                      ← VPC, EKS cluster, nginx deployment and service
│   ├── variables.tf                 ← Cluster name, region, node size, replicas
│   └── outputs.tf                   ← Cluster endpoint, kubectl commands, cost warning
│
├── images/                          ← Screenshots used in this README
├── .gitignore                       ← Excludes state files, .terraform/, secrets
└── README.md                        ← This file
```

---

## Project 01 — Multi-Region AWS S3 Buckets

### What It Does

This project teaches you how to deploy infrastructure to **two AWS regions at the same time** using provider aliases and a reusable module.

- A **primary** S3 bucket is created in `us-east-1`
- A **replica** S3 bucket is created in `us-west-2`
- Both buckets have versioning and encryption enabled
- The root module wires two aliased AWS providers into a child module

### Key Concept — Provider Aliases and Modules

Normally you have one AWS provider. But when you need to deploy to multiple regions, you create multiple provider instances using `alias`:

```hcl
provider "aws" {
  alias  = "primary"
  region = "us-east-1"
}

provider "aws" {
  alias  = "replica"
  region = "us-west-2"
}
```

You then pass both into a module using the `providers = {}` map:

```hcl
module "multi_region_app" {
  source = "../modules/multi-region-app"

  providers = {
    aws.primary = aws.primary
    aws.replica = aws.replica
  }
}
```

Inside the module, `configuration_aliases` declares which providers it expects to receive:

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
      configuration_aliases = [aws.primary, aws.replica]
    }
  }
}
```

### Project Structure

```
01-multi-provider-module/
├── live/               ← Root module (run terraform here)
│   ├── main.tf
│   └── outputs.tf
└── modules/
    └── multi-region-app/   ← Reusable child module
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

### How to Run

```bash
cd 01-multi-provider-module/live

terraform init
terraform plan          # confirm resources show in two regions
terraform apply

# verify buckets exist in both regions
aws s3 ls | Select-String "day15"

terraform destroy
```

### Screenshots

**Terraform Plan — resources planned in both regions**
![Terraform Plan](images/live-terraform-plan.png)

**Terraform Apply — buckets created successfully**
![Terraform Apply](images/live-terraform-apply.png)

**Verification — S3 buckets listed in both regions**
![S3 Buckets in Both Regions](images/live-list-s3-buckets-in-both-regions.png)

### Outputs

| Output | Description |
|---|---|
| `primary_bucket_id` | Name of the S3 bucket in us-east-1 |
| `replica_bucket_id` | Name of the S3 bucket in us-west-2 |
| `deployment_summary` | Summary of both regions and bucket names |

---

## Project 02 — Docker nginx Container

### What It Does

This project uses the **Docker provider** to manage a local nginx container entirely through Terraform  no AWS account needed. It's a great way to test container configurations before deploying to the cloud.

- Pulls the `nginx:latest` image from Docker Hub
- Creates and starts a container named `terraform-nginx-day15`
- Maps container port 80 to host port 8080
- After apply, nginx is accessible at `http://localhost:8080`

### Project Structure

```
02-docker/
├── main.tf
├── variables.tf
└── outputs.tf
```

### How to Run

> Make sure Docker Desktop is open and running before you start.

```bash
cd 02-docker

terraform init
terraform plan
terraform apply

# verify
docker ps                      # should show terraform-nginx-day15 running
curl http://localhost:8080     # should return nginx welcome page HTML

terraform destroy
docker ps                      # container should be gone
```

### Screenshots

**Terraform Plan**
![Terraform Plan](images/02-terraform-plan.png)

**Terraform Apply**
![Terraform Apply](images/02-terraform-apply.png)

**Docker PS — container running**
![Docker PS](images/02-docker-ps.png)

**Browser — nginx welcome page at localhost:8080**
![Browser Output](images/02-browser-output.png)

### Outputs

| Output | Description |
|---|---|
| `container_name` | Name of the running container |
| `container_id` | Docker container ID |
| `access_url` | `http://localhost:8080` |

---

## Project 03 — EKS Cluster with nginx

### What It Does

This is the most advanced project of the day. It deploys a **full production-style Kubernetes cluster on AWS** using the official Terraform EKS and VPC modules, then deploys an nginx application onto it.

Resources created:
- A VPC with public and private subnets across 3 availability zones
- A NAT Gateway so worker nodes can pull images without being publicly exposed
- An EKS cluster (Kubernetes control plane managed by AWS)
- A managed node group with 2 x `t3.small` EC2 worker nodes
- An nginx Kubernetes Deployment (2 replicas)
- A LoadBalancer Service that creates an AWS ALB to expose nginx publicly

### Cost Warning

EKS is **not free**. Estimated cost:
- ~$0.10/hour for the EKS control plane
- ~$0.02/hour per `t3.small` worker node (x2 = ~$0.04/hour)
- **Total: ~$0.14/hour (~$3.36/day)**

**Destroy the cluster immediately after you are done testing.**

### Time Warning

`terraform apply` takes **10–15 minutes** to complete. `terraform destroy` also takes around 10 minutes.

### Project Structure

```
03-eks/
├── main.tf
├── variables.tf
└── outputs.tf
```

### How to Run

```bash
cd 03-eks

terraform init
terraform plan          # read the plan carefully — lots of resources
terraform apply         # go make coffee — takes 10–15 minutes

# configure kubectl to talk to your new cluster
aws eks update-kubeconfig --name terraform-challenge-cluster --region us-east-1

# verify
kubectl get nodes
kubectl get pods -n default
kubectl get deployment nginx-deployment

# DESTROY IMMEDIATELY AFTER CONFIRMING
terraform destroy       # another ~10 minutes
```

### Screenshots

**Terraform Init**
![Terraform Init](images/03-terraform-init.png)

**Terraform Plan**
![Terraform Plan](images/03-terraform-plan.png)

**Terraform Apply — cluster and nodes created**
![Terraform Apply](images/03-terraform-apply.png)

**kubectl get nodes — both worker nodes Ready**
![kubectl get nodes](images/03-kubectl%20get%20nodes.png)

**kubectl get pods — nginx pods running**
![kubectl get pods](images/03-kubectl%20get%20pods%20-n%20default.png)

**kubectl get deployment — nginx deployment healthy**
![kubectl get deployment](images/03-kubectl%20get%20deployment%20nginx-deployment.png)

### Outputs

| Output | Description |
|---|---|
| `cluster_name` | Name of the EKS cluster |
| `cluster_endpoint` | API server URL |
| `cluster_version` | Kubernetes version |
| `kubeconfig_command` | Command to configure kubectl |
| `vpc_id` | ID of the VPC created |
| `cost_warning` | Reminder to destroy the cluster |

---

## Errors Encountered and How They Were Fixed

### Error 1 — `grep` not recognised (Project 01)

**Error:**
```
grep : The term 'grep' is not recognized as the name of a cmdlet
```

**Cause:** `grep` is a Linux/Mac command. It does not exist in Windows PowerShell.

**Fix:** Use PowerShell's built-in equivalent `Select-String`:
```powershell
aws s3 ls | Select-String "day15"
```

---

### Error 2 — Docker overlay2 input/output error (Project 02)

**Error:**
```
Unable to create container: Error response from daemon: mkdir
/var/lib/docker/overlay2/...: input/output error
```

**Cause:** Docker's storage layer was corrupted, likely due to low memory allocation (Docker was set to only 2GB RAM).

**Fix:**
1. Restart Docker Desktop from the system tray
2. If that fails, run `docker system prune -a` to clean up corrupted storage
3. In Docker Desktop → Settings → Resources, increase memory to at least **4GB**

---

### Error 3 — `exec format error` — container keeps restarting (Project 02)

**Error:**
```
exec /docker-entrypoint.sh: exec format error
```

**Cause:** The nginx image was pulled for the wrong CPU architecture. The image and the host machine architecture did not match.

**Fix:** Add a `platform` argument to the `docker_image` resource to explicitly specify the correct architecture:

```hcl
resource "docker_image" "nginx" {
  name         = var.nginx_image
  keep_locally = false
  platform     = "linux/amd64"
}
```

To confirm your machine's architecture before setting this:
```powershell
docker info | Select-String "Architecture"
```

---



### Error 4 — Permission denied cloning EKS module (Project 03)

**Error:**
```
could not write config file .terraform/modules/eks/.git/config: Permission denied
```

**Cause:** Windows file permissions prevented Git from writing to the `.terraform` directory during `terraform init`.

**Fix:** Take ownership of the `.terraform` folder and grant full permissions:
```powershell
takeown /f ".terraform" /r /d y; icacls ".terraform" /grant "$env:USERNAME:F" /t
```
Then re-run `terraform init`.

---

### Error 5 — Kubernetes Unauthorized after EKS cluster creation (Project 03)

**Error:**
```
Error: Failed to create deployment: Unauthorized
```

**Cause:** The EKS cluster was created but the local `kubeconfig` had not been updated, and the IAM user had not been granted access to the cluster. EKS only grants access to the IAM identity that created it by default.

**Fix — Step 1:** Update kubeconfig:
```powershell
aws eks update-kubeconfig --name terraform-challenge-cluster --region us-east-1
```

**Fix — Step 2:** Create an access entry for your IAM user:
```powershell
aws eks create-access-entry `
  --cluster-name terraform-challenge-cluster `
  --principal-arn arn:aws:iam::<account-id>:user/<your-iam-username> `
  --region us-east-1
```

**Fix — Step 3:** Attach the cluster admin policy:
```powershell
aws eks associate-access-policy `
  --cluster-name terraform-challenge-cluster `
  --principal-arn arn:aws:iam::<account-id>:user/<your-iam-username> `
  --policy-arn arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy `
  --access-scope type=cluster `
  --region us-east-1
```

Then verify access:
```powershell
kubectl get nodes
```

Then re-run `terraform apply` to create the nginx deployment.

---

## Key Concepts Learned

- **Provider aliases** — how to configure the same provider (e.g. AWS) multiple times with different settings (e.g. different regions)
- **Root module vs child module** — the root module is where you run `terraform apply`; child modules are reusable building blocks called by the root
- **configuration_aliases** — how a module declares which aliased providers it expects to receive from its caller
- **providers = {} map** — how the root module wires its provider instances into a child module
- **Multiple providers in one config** — using AWS and Kubernetes providers together, where the Kubernetes provider depends on the EKS cluster being created first

---

## Author

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Belinda%20Ntinyari-blue?logo=linkedin)](https://www.linkedin.com/in/belinda-ntinyari/)
[![Medium](https://img.shields.io/badge/Medium-@ntinyaribelinda-black?logo=medium)](https://medium.com/@ntinyaribelinda)
