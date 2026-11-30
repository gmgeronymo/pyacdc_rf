#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Frontend web: roda no PC remoto e conecta ao backend do Raspberry Pi.
#
# Configuracao (variaveis de ambiente ou arquivo .env ao lado deste script):
#   PYACDC_SERVER  URL do backend     (padrao: http://rpi-rfdc:8000)
#   PYACDC_TOKEN   token do backend   (padrao: vazio = sem autenticacao)
#   PYACDC_PORT    porta do frontend  (padrao: 9090)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${PYACDC_ENV_FILE:-${SCRIPT_DIR}/.env}"

if [[ -f "$ENV_FILE" ]]; then
    set -a
    # shellcheck disable=SC1090
    source "$ENV_FILE"
    set +a
fi

SERVER="${PYACDC_SERVER:-http://rpi-rfdc:8000}"
TOKEN="${PYACDC_TOKEN:-}"
PORT="${PYACDC_PORT:-9090}"

cd "$SCRIPT_DIR"
exec python3 pyacdc.py --mode web --host 0.0.0.0 --port "$PORT" --server "$SERVER" --token "$TOKEN"
