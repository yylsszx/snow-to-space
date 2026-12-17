# Cloudflare Pages 部署源码

本目录保存线上站点 `snow-to-space.pages.dev` 的可复现部署源码。

- `index.html`：线上首页的完整静态源码（自包含，无外部依赖）。
- `deploy.sh`：一键部署脚本。

## 重新部署

```bash
export CLOUDFLARE_API_TOKEN='<your token>'
export CLOUDFLARE_ACCOUNT_ID='<your account id>'
bash _deploy/deploy.sh
```

脚本使用 Wrangler 将本目录作为站点根目录上传到 Cloudflare Pages 项目
`snow-to-space`（生产分支 `main`）。本目录不会参与仓库的 C++/Metal 渲染流程。
