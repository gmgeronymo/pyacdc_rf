#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Backend de medicao: roda no Raspberry Pi, conectado aos instrumentos via GPIB.
# O token de autenticacao e lido de config.ini em [Security]/token.
#
# Configuracao (variaveis de ambiente ou arquivo .env ao lado deste script):
#   PYACDC_HOST  interface de escuta  (padrao: 0.0.0.0)
#   PYACDC_PORT  porta do backend     (padrao: 8000)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${PYACDC_ENV_FILE:-${SCRIPT_DIR}/.env}"

if [[ -f "$ENV_FILE" ]]; then
    set -a
    # shellcheck disable=SC1090
    source "$ENV_FILE"
    set +a
fi

HOST="${PYACDC_HOST:-0.0.0.0}"
PORT="${PYACDC_PORT:-8000}"

cd "$SCRIPT_DIR"
exec python3 pyacdc.py --mode backend --host "$HOST" --port "$PORT"
