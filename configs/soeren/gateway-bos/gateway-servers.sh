#!/usr/bin/env bash
# List the running simpleviz servers, your-slopness and the game Framework,
# with their gateway URLs.
#
# usage: gateway-servers.sh [domain]
#
# domain defaults to $GATEWAY_DOMAIN or bos.home.arpa, the name
# Authelia's session cookie belongs to (IP URLs don't get a login). OFFSET
# as in setup.sh.

set -euo pipefail

host="${1:-${GATEWAY_DOMAIN:-${GATEWAY_NAME:-bos}.home.arpa}}"
offset="${OFFSET:-1000}"

# the game leaves its URL and folder in files of the same form; one that was
# killed leaves them behind, so ask. The URL goes to curl by stdin: its
# arguments show in ps, and the token is a secret.
games() {
  local f url dir
  for f in "${XDG_STATE_HOME:-$HOME/.local/state}"/framework/servers/*; do
    [[ -f "$f" ]] && read -r url dir < "$f" || continue
    if printf 'url = "%s/"\n' "$url" | curl -sf -m 2 -o /dev/null -K -; then echo "$url $dir"; fi
  done
}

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
{ simpleviz servers; games; } | while read -r url file; do
  if [[ "$url" =~ ^http://localhost:([0-9]+)/([^/]+)$ ]]; then
    port="${BASH_REMATCH[1]}"
    token="${BASH_REMATCH[2]}"
    echo "https://$host:$(( port + offset ))/$token/ $file"
  elif [[ -n "$url" ]]; then
    echo "$url $file"
  fi
done
