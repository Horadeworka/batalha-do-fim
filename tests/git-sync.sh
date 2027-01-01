#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")/.."
base=$PWD
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_TERMINAL_PROMPT=0
export GIT_AUTHOR_NAME=Test GIT_COMMITTER_NAME=Test
export GIT_AUTHOR_EMAIL=test@example.invalid GIT_COMMITTER_EMAIL=test@example.invalid
export GIT_EDITOR=true
mkdir -p .godot
tmp=$(mktemp -d "$base/.godot/git-sync.XXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
cd "$tmp"
recusa() {
  if bash "$@"; then echo "Falha: operação deveria ser recusada: $*" >&2; exit 1; fi
}
git init -q --bare -b main origin.git
git init -q -b main a
cd a
mkdir -p tools assets/sounds
cp "$base"/{pull.sh,commit-push.sh,.gitignore} .
cp "$base/tools/git-sync.sh" tools/
git remote add origin ../origin.git
echo base > arquivo
touch assets/sounds/efeito.wav.import
bash commit-push.sh inicial
test -z "$(git ls-files assets)"
git clone -q ../origin.git ../b
echo recebido > outro
bash commit-push.sh remoto
cd ../b
echo local > local
recusa pull.sh
test -f local
git add local
git commit -qm local
bash pull.sh
git rev-parse --verify HEAD^2
test -f outro
bash commit-push.sh
cd ../a
bash pull.sh
echo ladoA > arquivo
bash commit-push.sh primeiro
cd ../b
echo ladoB > arquivo
recusa commit-push.sh segundo
test -n "$(git ls-files -u)"
recusa commit-push.sh indevido
test -n "$(git ls-files -u)"
git add arquivo
recusa commit-push.sh indevido
git merge --abort
git show HEAD:arquivo | grep ladoB
recusa pull.sh
echo resolvido > arquivo
git add arquivo
git merge --continue
bash commit-push.sh
git --git-dir=../origin.git show main:arquivo | grep resolvido
printf '%s\n' '<<<<<<< HEAD' 'a' '=======' 'b' '>>>>>>> origin/main' > arquivo
recusa commit-push.sh marcadores
git --git-dir=../origin.git show main:arquivo | grep resolvido
echo correto > arquivo
touch project.godot
export GODOT_BIN="$PWD/motor"
printf '%s\n' '#!/bin/bash' 'echo "SCRIPT ERROR: teste"' 'echo "MÓDULOS OK"' > motor
chmod +x motor
recusa commit-push.sh teste
git --git-dir=../origin.git show main:arquivo | grep resolvido
echo "GIT SYNC OK"
