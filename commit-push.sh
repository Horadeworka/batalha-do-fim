#!/usr/bin/env bash
set -euo pipefail

mensagem=${1-Atualiza arquivos do projeto}
if [[ $# -gt 1 || ! $mensagem =~ [^[:space:]] ]]; then
  printf 'Uso: bash commit-push.sh ["Mensagem do commit"]\n' >&2
  exit 2
fi

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if ! branch=$(git symbolic-ref --quiet --short HEAD); then
  printf 'Selecione uma branch antes de executar o script.\n' >&2
  exit 1
fi

git add --all

alteracoes=$(git diff --cached --name-only)
if [[ -z $alteracoes ]]; then
  printf 'Sem alterações para commit. Enviando a branch %s.\n' "$branch"
else
  git commit -m "$mensagem"
fi

git push --set-upstream origin "refs/heads/$branch:refs/heads/$branch"
