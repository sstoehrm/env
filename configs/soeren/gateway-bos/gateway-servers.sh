#!/usr/bin/env bash
# List the running simpleviz servers, and your-slopness, with their
# gateway URLs.
#
# usage: gateway-servers.sh [domain]
#
# domain defaults to $GATEWAY_DOMAIN or bos.home.arpa, the name
# Authelia's session cookie belongs to (IP URLs don't get a login). OFFSET
# as in setup.sh.

set -euo pipefail

host="${1:-${GATEWAY_DOMAIN:-bos.home.arpa}}"
offset="${OFFSET:-1000}"

# your-slopness (repos/private/your-slopness, port 4321) logs in by a token link,
# kept in its data folder. Asked by stdin like this because curl's arguments
# show in ps, and the token is a secret.
slopness() {
  local dir="${SLOPNESS_DIR:-$HOME/repos/private/your-slopness}" token
  token="$(cat "$dir/data/token" 2>/dev/null)" || return 0
  if printf 'url = "http://localhost:4321/auth?token=%s"\n' "$token" | curl -sf -m 2 -o /dev/null -K -; then
    echo "https://$host:$(( 4321 + offset ))/auth?token=$token $dir"
  fi
}

slopness
simpleviz servers | while read -r url file; do
  if [[ "$url" =~ ^http://localhost:([0-9]+)/([^/]+)$ ]]; then
    port="${BASH_REMATCH[1]}"
    token="${BASH_REMATCH[2]}"
    echo "https://$host:$(( port + offset ))/$token/ $file"
  elif [[ -n "$url" ]]; then
    echo "$url $file"
  fi
done
