# 重置数据库脚本 - 删除容器和数据卷，完全重建
# 不修改任何源码，通过 Docker 配置解决冲突

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  数据库重置脚本" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# 检查是否在正确的目录
if (-Not (Test-Path "docker-compose.yml")) {
    Write-Host "错误: 请在 deploy 目录下运行此脚本" -ForegroundColor Red
    exit 1
}

Write-Host "正在停止并删除所有容器..." -ForegroundColor Yellow
docker compose down

# 强制删除 MySQL 容器（确保完全删除）
Write-Host "强制删除 MySQL 容器（如果存在）..." -ForegroundColor Yellow
docker rm -f ansure-mysql 2>$null

Write-Host "正在查找并删除 MySQL 数据卷..." -ForegroundColor Yellow
# 查找所有包含 mysql-data 的数据卷
$volumes = docker volume ls -q | Select-String "mysql-data"
if ($volumes) {
    foreach ($volume in $volumes) {
        Write-Host "找到数据卷: $volume" -ForegroundColor Green
        docker volume rm $volume 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  已删除: $volume" -ForegroundColor Green
        } else {
            Write-Host "  删除失败或已不存在: $volume" -ForegroundColor Yellow
        }
    }
} else {
    Write-Host "未找到 MySQL 数据卷" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "正在重新启动服务（将完全重建数据库）..." -ForegroundColor Yellow
docker compose up -d

Write-Host ""
Write-Host "等待 MySQL 容器启动并初始化..." -ForegroundColor Yellow
$maxWait = 40
$waited = 0
$mysqlReady = $false

while ($waited -lt $maxWait) {
    Start-Sleep -Seconds 2
    $waited += 2
    
    # 检查容器是否运行
    $containerStatus = docker ps --filter "name=ansure-mysql" --format "{{.Status}}" 2>$null
    if ($containerStatus -and $containerStatus -like "*Up*") {
        # 检查 MySQL 是否就绪（通过健康检查或日志）
        $logs = docker logs ansure-mysql --tail 5 2>$null
        if ($logs -match "ready for connections" -or $logs -match "ready for connections") {
            Write-Host "MySQL 已就绪！" -ForegroundColor Green
            $mysqlReady = $true
            Start-Sleep -Seconds 3  # 再等待几秒确保初始化完成
            break
        }
    }
    Write-Host "等待中... ($waited/$maxWait 秒)" -ForegroundColor Gray
}

if (-not $mysqlReady) {
    Write-Host "警告: MySQL 可能还未完全初始化，请稍后检查日志" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "检查 MySQL 初始化日志..." -ForegroundColor Yellow
docker logs ansure-mysql --tail 40

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  数据库重置完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "默认账号信息：" -ForegroundColor Cyan
Write-Host "  - 管理员: admin / defaultPassword" -ForegroundColor White
Write-Host "  - 测试用户: testuser / defaultPassword" -ForegroundColor White
Write-Host ""
Write-Host "提示: 使用 'docker logs ansure-mysql --tail 50' 查看详细日志" -ForegroundColor Gray

