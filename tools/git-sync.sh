# Funções compartilhadas. Execute pull.sh ou commit-push.sh na raiz.
falhar() {
  printf '%s\n' "$*" >&2
  exit 1
}

verificar_estado() {
  local operacao pendentes
  pendentes=$(git ls-files --unmerged)
  if [[ -n $pendentes ]]; then
    git diff --name-only --diff-filter=U >&2
    falhar "Conflitos pendentes. Resolva os arquivos antes de continuar. Consulte git status."
  fi
  for operacao in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD rebase-merge rebase-apply sequencer; do
    if [[ -e $(git rev-parse --git-path "$operacao") ]]; then
      falhar "Operação Git em andamento ($operacao). Conclua ou aborte pelo Git. Consulte git status."
    fi
  done
}

iniciar() {
  branch=$(git symbolic-ref --quiet --short HEAD) || falhar "Selecione uma branch antes de continuar."
  ref="refs/heads/$branch"
  git remote get-url origin >/dev/null || falhar "Remoto origin não configurado."
  verificar_estado
}

exigir_limpo() {
  local estado
  estado=$(git status --porcelain --untracked-files=normal)
  if [[ -n $estado ]]; then
    printf '%s\n' "$estado" >&2
    falhar "Há mudanças locais. Faça commit ou guarde-as com git stash push -u antes de integrar."
  fi
}

sincronizar() {
  local modo=$1 remoto codigo
  exigir_limpo
  if git ls-remote --exit-code --heads origin "$ref" >/dev/null; then
    git fetch --no-tags origin "$ref"
    remoto=$(git rev-parse --verify FETCH_HEAD)
  else
    codigo=$?
    [[ $codigo == 2 ]] || falhar "Falha ao consultar origin. Confira a conexão e o acesso."
    [[ $modo == push ]] || falhar "A branch $branch ainda não existe em origin."
    printf 'Primeira publicação de %s em origin.\n' "$branch"
    return
  fi

  if ! git -c rerere.enabled=false merge --ff --no-edit --no-autostash --no-overwrite-ignore "$remoto"; then
    if [[ -f $(git rev-parse --git-path MERGE_HEAD) ]]; then
      git diff --name-only --diff-filter=U >&2
      printf '%s\n' "Revise git status, resolva cada conflito e use git add -- <arquivo>." \
        "Confira git diff --cached --check e finalize com git merge --continue." \
        "Para desistir desta integração, use git merge --abort." >&2
    fi
    falhar "Integração interrompida. Nenhum push realizado."
  fi
  verificar_estado
  if [[ $modo == push ]]; then
    git diff --check "$remoto" HEAD || falhar "Revise as mudanças locais antes do push."
  fi
}

validar_projeto() {
  [[ -f project.godot ]] || return 0
  local motor teste saida marcador
  motor="${GODOT_BIN:-}"
  if [[ -z $motor ]]; then
    motor=$(command -v godot4 || command -v godot || true)
  fi
  if [[ -z $motor ]]; then
    printf '%s\n' "Aviso: Godot ausente do PATH. Testes pulados. Configure GODOT_BIN para executá-los." >&2
    return
  fi
  for teste in modulos integracao; do
    printf 'Validando tests/%s.gd...\n' "$teste"
    if ! saida=$("$motor" --headless --script "tests/$teste.gd" --quit-after 600 2>&1); then
      falhar "$saida"
    fi
    printf '%s\n' "$saida"
    marcador="MÓDULOS OK"
    if [[ $teste == integracao ]]; then marcador="INTEGRAÇÃO OK"; fi
    if [[ $saida == *"ERROR:"* || $saida != *"$marcador"* ]]; then
      falhar "Falha em $teste. Confira a importação do projeto e o log acima."
    fi
  done
}
