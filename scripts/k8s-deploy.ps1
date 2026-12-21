param(
    [Parameter(Mandatory = $true)]
    [string]$DockerHubUser,

    [string]$PostgresPassword = "adopt-k8s-pg-change-me",
    [string]$SecretKey = "k8s-demo-secret-key-please-change-to-at-least-32-chars",
    [string]$DemoPassword = "DemoPassword123!",
    [switch]$SeedDemo
)

$ErrorActionPreference = "Stop"

$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$K8sDir = Join-Path $RepoRoot "k8s"
$Manifests = @(
    "00-namespace.yaml",
    "01-configmap.yaml",
    "03-storage.yaml",
    "04-postgres.yaml",
    "05-redis.yaml",
    "06-backend.yaml",
    "07-frontend.yaml"
)

if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
    throw "kubectl not found. Install Docker Desktop and enable Kubernetes first."
}

Write-Host "==> Applying namespace and base config..." -ForegroundColor Cyan
kubectl apply -f (Join-Path $K8sDir "00-namespace.yaml")

Write-Host "==> Creating/updating app-secret in namespace ad-optimizer..." -ForegroundColor Cyan
$DbUrl = "postgresql+psycopg://adoptimizer:${PostgresPassword}@db:5432/adoptimizer"
kubectl -n ad-optimizer create secret generic app-secret `
    --from-literal="POSTGRES_PASSWORD=$PostgresPassword" `
    --from-literal="DATABASE_URL=$DbUrl" `
    --from-literal="SECRET_KEY=$SecretKey" `
    --from-literal="DEMO_PASSWORD=$DemoPassword" `
    --dry-run=client -o yaml | kubectl apply -f -

Write-Host "==> Deploying manifests using Docker Hub user '$DockerHubUser'..." -ForegroundColor Cyan
foreach ($File in $Manifests | Where-Object { $_ -ne "00-namespace.yaml" }) {
    $Content = Get-Content (Join-Path $K8sDir $File) -Raw
    $Rendered = $Content -replace "DOCKERHUB_USERNAME", $DockerHubUser
    $Rendered | kubectl apply -f -
}

Write-Host "==> Waiting for deployments to become Ready..." -ForegroundColor Cyan
foreach ($Deploy in @("db", "redis", "backend", "frontend")) {
    kubectl -n ad-optimizer rollout status "deployment/$Deploy" --timeout=300s
}

if ($SeedDemo) {
    Write-Host "==> Running optional seed-demo job..." -ForegroundColor Cyan
    kubectl -n ad-optimizer delete job seed-demo --ignore-not-found
    $SeedContent = (Get-Content (Join-Path $K8sDir "optional\seed-job.yaml") -Raw) -replace "DOCKERHUB_USERNAME", $DockerHubUser
    $SeedContent | kubectl apply -f -
    kubectl -n ad-optimizer wait --for=condition=complete job/seed-demo --timeout=180s
}

Write-Host "`n==> Cluster status:" -ForegroundColor Green
kubectl -n ad-optimizer get pods -o wide
kubectl -n ad-optimizer get svc
kubectl -n ad-optimizer get pvc

Write-Host "`n==> App URL: http://localhost:30080" -ForegroundColor Green
Write-Host "    Health : http://localhost:30080/api/health" -ForegroundColor Green
