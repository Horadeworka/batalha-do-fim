#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if ! branch=$(git symbolic-ref --quiet --short HEAD); then
  printf 'Selecione uma branch antes de executar o script.\n' >&2
  exit 1
fi

git pull --ff-only --no-rebase origin "refs/heads/$branch"
