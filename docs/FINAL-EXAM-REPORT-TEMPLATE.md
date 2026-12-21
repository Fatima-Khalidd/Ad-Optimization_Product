# CSC418 — Terminal Examination Fall 2026 Report

| Field | Value |
|---|---|
| **Course** | DevOps for Cloud Computing (CSC418) |
| **Instructor** | Dr. M. Hasanain Ch |
| **Student Name** | Fatima Khalid |
| **Reg. No.** | FA23-BSE-049 |
| **Project** | Ad Spend Optimization (Next.js · FastAPI · PostgreSQL · Redis) |
| **Repository** | https://github.com/Fatima-Khalidd/Ad-Optimization_Product/tree/devops-final |
| **Exam Date / Viva** | 21 December 2026 / 23 December 2026 |

---

## 1. Project Overview
*(Brief 3–4 line summary of the 3-tier Ad Spend Optimization app carried over from the Mid-Term evaluation: Next.js frontend, FastAPI backend API, PostgreSQL database, and Redis rate limiter.)*

## 2. Section A — Containerization (10 Marks)
### Task A1: Separate Dockerfiles
- `frontend/Dockerfile` (multi-stage Next.js standalone)
- `backend/Dockerfile` (multi-stage Python 3.11-slim, non-root `appuser`, `HEALTHCHECK`)
- `db/Dockerfile` + `db/init/01-init.sql` (PostgreSQL 16-alpine with UTF-8 defaults, `pgcrypto`, `HEALTHCHECK`)
- **Screenshot:** `screenshots/A1-dockerfiles.png`

### Task A2: Multi-Service Docker Compose
- `docker-compose.yml` connecting all services on `app` and internal `data` networks with named volumes (`adopt-pgdata`, `adopt-redisdata`, `adopt-appstorage`).
- **Screenshots:** `screenshots/A2-compose-ps.png`, `screenshots/A3-compose-volumes-network.png`

## 3. Section B — CI/CD Automation (10 Marks)
### Task B1 & B2: GitHub Actions 4-Stage Pipeline
- Workflow file: `.github/workflows/ci.yml`
- Triggers: `push` and `pull_request`
- Stages: (1) Build frontend + backend, (2) Automated tests, (3) Docker build & push to Docker Hub, (4) Deploy to Kubernetes (`kind`) + health smoke test.
- **Screenshots:** `screenshots/B1-pipeline-yaml.png`, `screenshots/B2-pipeline-green.png`, `screenshots/B3-dockerhub-repos.png`

## 4. Section C — Kubernetes on Docker (10 Marks)
### Task C1 & C2: Manifests, Cluster & Verification
- Manifests in `k8s/`: Namespace, ConfigMap, Secret template, PVCs, Deployments & Services (`db`, `redis`, `backend`, `frontend` NodePort `30080`), optional seed Job.
- Deployed from Docker Hub onto Docker Desktop Kubernetes (`scripts/k8s-deploy.ps1`).
- Reachable URL: `http://localhost:30080` *(replace with `http://<local-ip>:30080` if captured over LAN IP)*.
- **Screenshots:** `screenshots/C1-kubectl-pods.png`, `screenshots/C2-kubectl-svc.png`, `screenshots/C3-kubectl-pvc.png`, `screenshots/C4-k8s-app-live.png`, `screenshots/C5-k8s-health.png`

## 5. Section D — Selenium Automated Testing (5 Marks)
### Task E1 & E2: Test Cases & Execution Report
- Suite: `tests/selenium/test_application.py` (5 automated tests covering landing CTA, `/api/health` frontend→backend proxy, 401 auth guard, login→`/dashboard`, and upload drop zone).
- **Screenshots:** `screenshots/D1-selenium-code.png`, `screenshots/D2-selenium-pass.png`

## 6. Conclusion & Viva Readiness
*(Short summary of lessons learned and confirmation of all deliverables inside `FA23-BSE-049.zip`.)*
