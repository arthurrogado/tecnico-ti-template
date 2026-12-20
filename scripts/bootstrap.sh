#!/usr/bin/env bash
# bootstrap.sh — deixa uma cópia nova do template pronta para uso.
#
# Uso:
#   scripts/bootstrap.sh [--name NOME] [--projects-dir DIR]
#                        [--dry-run] [--no-sync]
#
# O que faz, em ordem:
#   1. valida bash/git/python3 e reporta ferramentas opcionais;
#   2. define nome do repo/agente e diretório de projetos (pergunta só se
#      interativo e sem flags; senão usa configs/paths.json ou defaults);
#   3. chama scripts/rename.sh (placeholders, agente, configs/paths.json);
#   4. cria o diretório de projetos;
#   5. instala skills/agente por symlink (pule com --no-sync);
#   6. git init -b main se a pasta não for repositório;
#   7. imprime o resumo e o primeiro passo.
#
# Idempotente: pode rodar de novo. --dry-run mostra o que faria sem alterar nada.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="$REPO_DIR/configs/paths.json"

NAME=""
PROJECTS_DIR=""
DRY_RUN=0
NO_SYNC=0

usage() {
  sed -n '2,20p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME="${2:-}"; shift 2 ;;
    --projects-dir) PROJECTS_DIR="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --no-sync) NO_SYNC=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "bootstrap: argumento desconhecido: $1" >&2; usage >&2; exit 2 ;;
  esac
done

echo "== bootstrap de $(basename "$REPO_DIR") =="

# 1) Dependências
missing=0
for tool in git python3 bash; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf 'ok      %-10s %s\n' "$tool" "$("$tool" --version 2>&1 | head -1)"
  else
    printf 'FALTA   %-10s (obrigatório)\n' "$tool"
    missing=1
  fi
done
for tool in opencode node uv; do
  if command -v "$tool" >/dev/null 2>&1; then
    printf 'ok      %-10s %s\n' "$tool" "$("$tool" --version 2>&1 | head -1)"
  else
    printf 'opcional %-9s ausente\n' "$tool"
  fi
done
if [ "$missing" = 1 ]; then
  echo "bootstrap: instale as ferramentas obrigatórias acima (git e python3) e rode de novo." >&2
  exit 1
fi

# Lê a configuração (usada antes e depois do rename)
cfg_get() {
  python3 - "$CONFIG" "$1" "$2" <<'PY'
import json, sys
path, key, default = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    value = data.get(key, default)
    print(value if value is not None else default)
except Exception:
    print(default)
PY
}

# 2) Nome e diretório de projetos
if [ -z "$NAME" ] && [ -z "$PROJECTS_DIR" ] && [ -t 0 ] && [ "$DRY_RUN" = 0 ]; then
  default_name="$(cfg_get name tecnico_ti)"
  default_projects="$(cfg_get projects_dir '~/Dev')"
  echo
  read -rp "Nome do repo/agente [${default_name:-tecnico_ti}]: " resp_name
  NAME="${resp_name:-${default_name:-tecnico_ti}}"
  read -rp "Diretório de projetos [${default_projects:-~/Dev}]: " resp_projects
  PROJECTS_DIR="${resp_projects:-${default_projects:-~/Dev}}"
fi

# 3) Rename (resolução de placeholders, agente, config local)
rename_args=()
[ -n "$NAME" ] && rename_args+=(--name "$NAME")
[ -n "$PROJECTS_DIR" ] && rename_args+=(--projects-dir "$PROJECTS_DIR")
[ "$DRY_RUN" = 1 ] && rename_args+=(--dry-run)
"$REPO_DIR/scripts/rename.sh" "${rename_args[@]}"

# Lê a configuração resultante
CFG_REPO="$(cfg_get name tecnico_ti)"
CFG_AGENT="$(cfg_get agent tecnico-ti)"
CFG_PROJECTS="$(cfg_get projects_dir '~/Dev')"
CFG_REPO_DIR="$(cfg_get repo_dir "$REPO_DIR")"

expand_path() {
  case "$1" in
    "~") printf '%s\n' "$HOME" ;;
    "~/"*) printf '%s/%s\n' "$HOME" "${1#"~/"}" ;;
    *) printf '%s\n' "$1" ;;
  esac
}

# 4) Diretório de projetos
PROJECTS_ABS="$(expand_path "$CFG_PROJECTS")"
if [ "$DRY_RUN" = 1 ]; then
  echo "bootstrap: criaria/garantiria o diretório de projetos $PROJECTS_ABS"
else
  mkdir -p "$PROJECTS_ABS"
  echo "bootstrap: diretório de projetos ok: $PROJECTS_ABS"
fi

# 5) Symlinks
if [ "$NO_SYNC" = 1 ]; then
  echo "bootstrap: --no-sync, symlinks não foram instalados (rode scripts/skills-sync.sh depois)"
elif [ "$DRY_RUN" = 1 ]; then
  echo "bootstrap: rodaria scripts/skills-sync.sh"
else
  "$REPO_DIR/scripts/skills-sync.sh"
fi

# 6) Git
if git -C "$REPO_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "bootstrap: já é repositório git ($(git -C "$REPO_DIR" branch --show-current 2>/dev/null || echo '?'))"
elif [ "$DRY_RUN" = 1 ]; then
  echo "bootstrap: rodaria git init -b main"
else
  git -C "$REPO_DIR" init -b main
  echo "bootstrap: git init -b main feito"
fi

# 7) Resumo
echo
echo "== pronto =="
echo "repo        : $CFG_REPO"
echo "agente      : $CFG_AGENT (.opencode/agents/$CFG_AGENT.md)"
echo "projetos    : $CFG_PROJECTS ($PROJECTS_ABS)"
echo "repo_dir    : $CFG_REPO_DIR"
echo "config local: configs/paths.json (ignorado pelo git)"
echo
if ! git -C "$REPO_DIR" remote get-url origin >/dev/null 2>&1; then
  echo "Próximo passo: configure o remote e publique:"
  echo "  git -C \"$REPO_DIR\" remote add origin <url-do-seu-repo>"
  echo "  git -C \"$REPO_DIR\" push -u origin main"
else
  echo "Próximo passo: abra no OpenCode e pergunte algo técnico; no fim use @session-close."
fi
echo "Ou renomeie depois: ./scripts/rename.sh --name outro-nome && ./scripts/skills-sync.sh"
if [ "$DRY_RUN" = 1 ]; then
  echo "(dry-run: nada foi alterado; o resumo acima pode usar defaults se paths.json ainda não existe)"
fi
