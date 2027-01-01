#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

source tools/git-sync.sh
iniciar
sincronizar pull
validar_projeto
