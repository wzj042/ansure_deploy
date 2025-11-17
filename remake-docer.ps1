Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  重新构建 Docker 容器" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

docker compose down
docker compose build --no-cache
docker compose up -d