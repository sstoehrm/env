#!/usr/bin/env bash
# ../gateway-bos/gateway-servers.sh for the mini (soeren-micro-m2): same arguments and
# environment, but named mini, so it is reached at mini.home.arpa.
export GATEWAY_NAME=mini
exec "$(dirname "${BASH_SOURCE[0]}")/../gateway-bos/gateway-servers.sh" "$@"
