#!/usr/bin/env bash
set -euo pipefail

mensagem=${1-Atualiza arquivos do projeto}
if [[ $# -gt 1 || ! $mensagem =~ [^[:space:]] ]]; then
  printf 'Uso: bash commit-push.sh ["Mensagem do commit"]\n' >&2
  exit 2
fi

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

source tools/git-sync.sh
iniciar

git add --all
git diff --cached --check || falhar "Revise os marcadores de conflito ou espaços indicados antes do commit."
if git diff --cached --quiet; then
  printf 'Sem alterações para commit. Verificando a branch %s.\n' "$branch"
else
  git commit -m "$mensagem"
fi

sincronizar push
validar_projeto
exigir_limpo
git push --set-upstream origin "$ref:$ref"
