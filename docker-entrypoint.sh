#!/usr/bin/env bash
set -euo pipefail
DATA_DIR="${NOVACOIN_DATA_DIR:-/home/novacoin/.novacoin}"
CONF_FILE="${NOVACOIN_CONF:-${DATA_DIR}/novacoin.conf}"
RPC_USER="${COIND_RPC_USER:-novacoinrpc}"
RPC_PASSWORD="${COIND_RPC_PASSWORD:?COIND_RPC_PASSWORD is required}"
P2P_PORT="${COIND_P2P_PORT:-7777}"
RPC_PORT="${COIND_RPC_PORT:-8344}"
TXINDEX="${COIND_TXINDEX:-1}"
PRUNE="${COIND_PRUNE:-0}"
MAXCONNECTIONS="${COIND_MAXCONNECTIONS:-64}"
mkdir -p "${DATA_DIR}"
if [[ ! -f "${CONF_FILE}" ]]; then
  cat > "${CONF_FILE}" <<CONF
server=1
daemon=0
listen=1
printtoconsole=1
rpcuser=${RPC_USER}
rpcpassword=${RPC_PASSWORD}
rpchost=0.0.0.0
rpcport=${RPC_PORT}
port=${P2P_PORT}
txindex=${TXINDEX}
prune=${PRUNE}
maxconnections=${MAXCONNECTIONS}
addnode=node.novacoin.karelia.pro
addnode=dnsseed.novacoin.karelia.pro
addnode=dnsseed.novacoin.ru
CONF
fi
chown -R novacoin:novacoin /home/novacoin
chmod 600 "${CONF_FILE}"
if [[ "${1:-}" == "novacoind" ]]; then
  exec gosu novacoin novacoind -datadir="${DATA_DIR}" -conf="${CONF_FILE}"
fi
exec "$@"
