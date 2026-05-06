#!/usr/bin/env bash
set -euo pipefail

_stopped=
cleanup() { [[ -n "$_stopped" ]] && return 0; _stopped=1; pnpm tools-dev stop; }
trap cleanup EXIT INT TERM

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "This script is intended for Linux only."
  exit 1
fi

corepack enable
pnpm install

# Build native addon (better-sqlite3)
# pnpm rebuild doesn't always trigger node-gyp; run build-release directly
(cd node_modules/better-sqlite3 && npm run build-release)

# Build workspace packages in dependency order
pnpm --filter @open-design/sidecar-proto build
pnpm --filter @open-design/sidecar build
pnpm --filter @open-design/platform build
pnpm --filter @open-design/tools-dev build
pnpm --filter @open-design/daemon build

pnpm tools-dev run web
