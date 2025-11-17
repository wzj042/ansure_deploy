Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  重启 Docker 容器" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

docker compose down
docker compose up -d
