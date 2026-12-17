#!/usr/bin/env bash
# Deploy the Snow to Space static landing page to Cloudflare Pages.
# Requires: CLOUDFLARE_API_TOKEN, CLOUDFLARE_ACCOUNT_ID env vars and `npx wrangler`.
set -euo pipefail
cd "$(dirname "$0")"
npx wrangler pages deploy . \
  --project-name=snow-to-space \
  --branch=main \
  --commit-dirty=true
