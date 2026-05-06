#!/usr/bin/env bash
set -euo pipefail

_stopped=
cleanup() { [[ -n "$_stopped" ]] && return 0; _stopped=1; pnpm tools-dev stop; }
trap cleanup EXIT INT TERM

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "This script is intended for Linux only."
  exit 1
fi

pnpm --filter @open-design/daemon build
DAEMON_PORT="${OD_PORT:-17456}"
WEB_PORT="${OD_WEB_PORT:-7541}"

cat <<EOF

Open Design web will listen on port ${WEB_PORT} (daemon on ${DAEMON_PORT}).

Browsers gate Web Crypto APIs (e.g. crypto.randomUUID) behind a "secure
context" — only HTTPS or http://localhost. Loading the UI from a plain-HTTP
LAN/Tailscale IP makes those APIs undefined and silently breaks features
like the "Create" button.

To use this from another machine without setting up TLS, forward the port
over SSH so the browser sees it as localhost:

  # General form (run on your local workstation):
  ssh -N -L ${WEB_PORT}:localhost:${WEB_PORT} <user>@<host>

  # Concrete example for this host:
  ssh -N -L ${WEB_PORT}:localhost:${WEB_PORT} ${USER}@$(hostname -I 2>/dev/null | awk '{print $1}')

  # Then open in your browser:
  http://localhost:${WEB_PORT}

EOF

pnpm tools-dev run web --daemon-port "$DAEMON_PORT" --web-port "$WEB_PORT"
