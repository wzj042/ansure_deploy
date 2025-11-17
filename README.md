
# 执行

启动 docker。

配置镜像（可选）

当前使用临时配置方案，具体可本地全局搜索配置中的`docker.1ms.run/`进行删除或替换修改。


[可用镜像加速源列表](https://github.com/dongyubin/DockerHub)

```bash

克隆 docker 配置和前后端代码：

```bash
git clone https://github.com/wzj042/ansure_deploy deploy
git clone https://github.com/wzj042/ansure ansure-backend
git clone https://github.com/wzj042/wlinsk-ai-aq-frontend aq-frontend
```

启动容器：
```bash
# 检查端口
./dev-up.ps1
# 启动容器
docker compose up -d
```

## 启动命令

```bash
# 强制重新构建
docker compose build --no-cache
```