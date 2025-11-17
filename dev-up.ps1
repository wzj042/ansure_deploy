$ports = @(3307, 6380, 18080, 5173)

foreach ($p in $ports) {
    $inUse = Get-NetTCPConnection -LocalPort $p -ErrorAction SilentlyContinue
    if ($inUse) {
        Write-Error "端口 $p 已被占用，请手动关闭相关进程后继续"
        exit 1
    }
}

Write-Host "端口检查通过，可以启动"
