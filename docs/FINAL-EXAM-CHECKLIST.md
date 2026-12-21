# CSC418 Final-Term Lab Exam & Mid-Term AWS Re-Deploy Runbook

**Student:** Fatima Khalid (`FA23-BSE-049`)  
**Project:** Ad Spend Optimization (`Next.js` · `FastAPI` · `PostgreSQL` · `Redis`)  
**Final-Term Branch:** `devops-final`  
**Mid-Term AWS Branch:** `devops-lab` (kept untouched so EC2 builds on `t3.medium` per Mid-Term Task 3)

---

## 0. One-Time Prerequisites (Manual)

1. **Docker Desktop (Windows 10 Pro Build 19045):**
   - Install Docker Desktop with the **WSL2 backend**.
   - **Important disk tip:** `C:` only has ~13.8 GB free — change Docker Desktop's disk image location (**Settings → Resources → Advanced**) to **`D:\DockerData`** (`D:` has ~225 GB free).
   - Enable **Settings → Kubernetes → Enable Kubernetes**, then click **Apply & Restart**.
   - Verify: `docker --version`, `docker compose version`, `kubectl cluster-info`.
2. **Docker Hub Account:**
   - Create a free account at <https://hub.docker.com>.
   - Create a **Read & Write Access Token** (**Account Settings → Security → New Access Token**).
3. **GitHub Secrets** (Repo → **Settings → Secrets and variables → Actions**):
   - `DOCKERHUB_USERNAME` = your Docker Hub username
   - `DOCKERHUB_TOKEN` = the Access Token from step 2

---

## 1. Final-Term Section A — Containerization (10 Marks)

Files added/used:
- `frontend/Dockerfile`
- `backend/Dockerfile`
- `db/Dockerfile` + `db/init/01-init.sql` (custom PostgreSQL 16 image)
- `docker-compose.yml` (all services, `app` + internal `data` networks, named volumes)

Commands (from repo root):
```powershell
Copy-Item .env.example .env
# Edit .env with strong alphanumeric passwords if desired
docker compose up -d --build
docker compose ps
docker compose --profile seed run --rm seed
curl.exe http://localhost:3000/api/health
```

**Screenshots to capture:**
- [ ] `A1-dockerfiles.png` — list/snippet of `frontend/Dockerfile`, `backend/Dockerfile`, `db/Dockerfile`
- [ ] `A2-compose-ps.png` — `docker compose ps` showing all containers running/healthy
- [ ] `A3-compose-volumes-network.png` — `docker volume ls` & `docker network ls`

---

## 2. Final-Term Section B — CI/CD Automation (10 Marks)

File updated: `.github/workflows/ci.yml`  
Triggers on **`push`** and **`pull_request`**.

4 Sequential Stages:
1. `1. Build (Frontend + Backend)` — Python compile check + Next.js production build
2. `2. Automated Tests` — `ruff`, `pytest --cov`, `alembic upgrade head/check`, ESLint, `tsc`, frontend tests
3. `3. Docker Build & Push` — builds & pushes `ad-optimizer-backend`, `ad-optimizer-frontend`, `ad-optimizer-db` to Docker Hub (`:latest` and `:<sha>`)
4. `4. Deploy to Kubernetes` — creates an ephemeral `kind` cluster, deploys `k8s/` from Docker Hub, verifies `/api/health`, prints `kubectl get all`

Commands:
```powershell
git add -A
git commit -m "Add DB Dockerfile, Kubernetes manifests, and 4-stage CI/CD pipeline"
git push -u origin devops-final
```

**Screenshots to capture:**
- [ ] `B1-pipeline-yaml.png` — `.github/workflows/ci.yml` triggers + stages
- [ ] `B2-pipeline-green.png` — GitHub Actions run showing **all 4 stages green**
- [ ] `B3-dockerhub-repos.png` — Docker Hub showing all 3 pushed images (`backend`, `frontend`, `db`)

---

## 3. Final-Term Section C — Kubernetes on Docker (10 Marks)

Files added:
- `k8s/00-namespace.yaml`
- `k8s/01-configmap.yaml`
- `k8s/02-secret.example.yaml` (real secret is created dynamically & gitignored)
- `k8s/03-storage.yaml` (`pgdata-pvc`, `redisdata-pvc`, `appstorage-pvc`)
- `k8s/04-postgres.yaml` (`db` Deployment + ClusterIP Service)
- `k8s/05-redis.yaml` (`redis` Deployment + ClusterIP Service)
- `k8s/06-backend.yaml` (wait + migrate initContainers, `backend` Deployment + ClusterIP Service)
- `k8s/07-frontend.yaml` (`frontend` Deployment + **NodePort `30080`** Service)
- `k8s/optional/seed-job.yaml` (seeds demo user + sample report for Selenium)
- `k8s/kind-config.yaml` (used by CI `kind` cluster)
- `scripts/k8s-deploy.ps1` / `scripts/k8s-deploy.sh`

Commands (after Section B has pushed images to Docker Hub):
```powershell
# Stop Compose first to free memory/ports if desired:
docker compose down

# Deploy to Docker Desktop Kubernetes from Docker Hub:
.\scripts\k8s-deploy.ps1 -DockerHubUser "<your-dockerhub-user>" -SeedDemo
```

Reachable URLs:
- Localhost: `http://localhost:30080`
- Local IP (for exam proof): find your IPv4 via `ipconfig` → `http://<your-local-ip>:30080`
- Health check (frontend → backend → db): `http://localhost:30080/api/health`

*(Optional: update `CORS_ORIGINS` in `k8s/01-configmap.yaml` to include `http://<your-local-ip>:30080` if accessing via LAN IP.)*

**Screenshots to capture:**
- [ ] `C1-kubectl-pods.png` — `kubectl -n ad-optimizer get pods -o wide` (all `Running`)
- [ ] `C2-kubectl-svc.png` — `kubectl -n ad-optimizer get svc` (showing `frontend` NodePort `30080`)
- [ ] `C3-kubectl-pvc.png` — `kubectl -n ad-optimizer get pvc` (all `Bound`)
- [ ] `C4-k8s-app-live.png` — Browser showing the running app at `http://localhost:30080` (or `http://<local-ip>:30080`)
- [ ] `C5-k8s-health.png` — `/api/health` JSON proving frontend → backend → DB

---

## 4. Final-Term Section D — Selenium Automated Testing (5 Marks)

Existing suite: `tests/selenium/test_application.py` (5 tests — exceeds minimum of 3!):
1. `test_landing_page_hero_call_to_action_is_visible`
2. `test_health_endpoint_answers_through_the_frontend_proxy`
3. `test_protected_api_route_rejects_an_anonymous_caller`
4. `test_login_renders_the_approved_report`
5. `test_upload_panel_renders_its_drop_zone`

Commands (against the running Kubernetes app):
```powershell
pip install -r tests\selenium\requirements.txt
$env:APP_BASE_URL = "http://localhost:30080"
$env:DEMO_PASSWORD = "DemoPassword123!"
pytest tests\selenium -v
```

**Screenshots to capture:**
- [ ] `D1-selenium-code.png` — `tests/selenium/test_application.py`
- [ ] `D2-selenium-pass.png` — terminal output showing `5 passed`

---

## 5. Final-Term Section E — Report & Submission (15 Marks)

Viva date (from exam PDF): **23 December 2026**

1. Fill in `docs/FINAL-EXAM-REPORT-TEMPLATE.md` and export as PDF or Word (`.docx` / `.pdf`).
2. Put report + source code + `screenshots/` folder inside a folder named **`FA23-BSE-049`**.
3. Zip it as **`FA23-BSE-049.zip`** (exclude `node_modules`, `.venv`, `.next`, `.env`, `k8s/02-secret.yaml`).

---

## 6. Mid-Term Re-Deploy on New AWS Account (When Ready)

`terraform/data.tf` dynamically discovers your new account's default VPC, public subnets, and latest Ubuntu 24.04 AMI — no old-account IDs are hardcoded. `branch = "devops-lab"` and `instance_type = "t3.medium"` match Mid-Term Task 3 (builds Docker images on EC2).

```powershell
# 1. Configure AWS CLI with your NEW account credentials:
aws configure
aws sts get-caller-identity

# 2. Copy and review tfvars:
Copy-Item terraform\terraform.tfvars.example terraform\terraform.tfvars
# Ensure owner_tag = "FA23-BSE-049", branch = "devops-lab", instance_type = "t3.medium"

# 3. Deploy (~10-15 min for instances to bootstrap & build):
terraform -chdir=terraform init
terraform -chdir=terraform plan
terraform -chdir=terraform apply

# 4. Verify ALB + ASG + Selenium:
$ALB = terraform -chdir=terraform output -raw alb_dns_name
# Run in Git Bash / CloudShell:
#   bash scripts/verify-load-balancing.sh "$ALB"
$env:APP_BASE_URL = "http://$ALB"
pytest tests\selenium -v

# 5. Capture Figures 2-15 from AWS Console + CloudShell, then destroy to stop billing:
terraform -chdir=terraform destroy
```

*(Estimated cost: ~$0.25/hr while running — destroy immediately after screenshots/viva.)*
