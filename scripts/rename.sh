#!/usr/bin/env bash
# rename.sh — aplica os placeholders do template e (re)nomeia o agente/skills.
#
# Uso:
#   scripts/rename.sh                          # resolve com os valores atuais/default
#   scripts/rename.sh --name segundo-cerebro   # define repo + agente + títulos
#   scripts/rename.sh --name x --projects-dir ~/Projetos
#   scripts/rename.sh --name x --dry-run       # só mostra o que mudaria
#
# Idempotente: rodar de novo com os mesmos valores não altera nada. Rodar com
# outro nome substitui o nome anterior (lido de configs/paths.json) pelo novo.
# O arquivo .opencode/agents/<agente>.md é renomeado junto.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="$REPO_DIR/configs/paths.json"
DRY_RUN=0

NAME=""
AGENT=""
REPO_NAME=""
PROJECTS_DIR=""
REPO_PATH=""

usage() {
  sed -n '2,13p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
  cat <<'EOF'

Flags:
  --name NOME          nome do repo/agente (ex.: segundo-cerebro, tecnico_ti)
  --agent NOME         sobrescreve o nome do agente (kebab-case)
  --repo NOME          sobrescreve o nome interno do repo (snake_case)
  --projects-dir DIR   diretório de projetos do usuário (default ~/Dev)
  --repo-dir DIR       caminho deste repo como aparece no conteúdo
  --dry-run            não altera arquivos nem config; só relata
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME="${2:-}"; shift 2 ;;
    --agent) AGENT="${2:-}"; shift 2 ;;
    --repo) REPO_NAME="${2:-}"; shift 2 ;;
    --projects-dir) PROJECTS_DIR="${2:-}"; shift 2 ;;
    --repo-dir) REPO_PATH="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "rename: flag desconhecida: $1" >&2; usage >&2; exit 2 ;;
    *)
      if [ -z "$NAME" ]; then NAME="$1"; shift; else
        echo "rename: argumento extra: $1" >&2; exit 2
      fi
      ;;
  esac
done

if ! command -v python3 >/dev/null 2>&1; then
  echo "rename: python3 é obrigatório" >&2
  exit 1
fi

slugify() {
  printf '%s' "$1" \
    | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/[[:space:]]+/-/g; s/[^a-z0-9_-]+/-/g; s/-+/-/g; s/^[-_]+//; s/[-_]+$//'
}

tilde_path() {
  local p="$1"
  case "$p" in
    "~"|"~/"*) printf '%s\n' "${p%/}" ;;
    "$HOME"|"$HOME"/*) printf '~%s\n' "${p#"$HOME"}" ;;
    *) printf '%s\n' "$p" ;;
  esac
}

cfg_get() {
  local key="$1" default="${2:-}"
  if [ -f "$CONFIG" ]; then
    python3 - "$CONFIG" "$key" "$default" <<'PY'
import json, sys
path, key, default = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    value = data.get(key, default)
    if value is None:
        value = default
    print(value if isinstance(value, str) else json.dumps(value, ensure_ascii=False))
except Exception:
    print(default)
PY
  else
    printf '%s\n' "$default"
  fi
}

# Valores anteriores: config atual (se houver) ou defaults do template.
OLD_REPO="$(cfg_get name 'tecnico_ti')"
OLD_AGENT="$(cfg_get agent 'tecnico-ti')"
OLD_PROJECTS="$(cfg_get projects_dir '~/Dev')"
OLD_REPO_DIR="$(cfg_get repo_dir "$(tilde_path "$REPO_DIR")")"

# Valores desejados.
if [ -n "$NAME" ]; then
  slug="$(slugify "$NAME")"
  [ -n "$slug" ] || { echo "rename: nome inválido: $NAME" >&2; exit 2; }
  NEW_REPO="${slug//-/_}"
  NEW_AGENT="${slug//_/-}"
else
  NEW_REPO="$OLD_REPO"
  NEW_AGENT="$OLD_AGENT"
fi
[ -n "$REPO_NAME" ] && NEW_REPO="$REPO_NAME"
[ -n "$AGENT" ] && NEW_AGENT="$AGENT"
if [ -n "$PROJECTS_DIR" ]; then
  NEW_PROJECTS="$(tilde_path "$PROJECTS_DIR")"
else
  NEW_PROJECTS="$OLD_PROJECTS"
fi
NEW_REPO_DIR="$(tilde_path "${REPO_PATH:-$REPO_DIR}")"

# Sanidade mínima
case "$NEW_REPO" in *[!a-z0-9_]*) echo "rename: repo deve ser [a-z0-9_]: $NEW_REPO" >&2; exit 2 ;; esac
case "$NEW_AGENT" in *[!a-z0-9-]*) echo "rename: agente deve ser [a-z0-9-]: $NEW_AGENT" >&2; exit 2 ;; esac

# 1) Substituição textual em todo o repo (uma passada; chaves mais longas primeiro).
PY_REPO_DIR="$REPO_DIR" DRY_RUN="$DRY_RUN" \
PY_NEW_REPO_DIR="$NEW_REPO_DIR" PY_NEW_PROJECTS="$NEW_PROJECTS" \
PY_NEW_REPO="$NEW_REPO" PY_NEW_AGENT="$NEW_AGENT" \
PY_OLD_REPO_DIR="$OLD_REPO_DIR" PY_OLD_PROJECTS="$OLD_PROJECTS" \
PY_OLD_REPO="$OLD_REPO" PY_OLD_AGENT="$OLD_AGENT" \
python3 - <<'PY'
import os, pathlib, re, sys

root = pathlib.Path(os.environ["PY_REPO_DIR"])
dry = os.environ["DRY_RUN"] == "1"

mapping = {
    "{{AGENT}}": os.environ["PY_NEW_AGENT"],
    "{{REPO_DIR}}": os.environ["PY_NEW_REPO_DIR"],
    "{{PROJECTS_DIR}}": os.environ["PY_NEW_PROJECTS"],
    "{{REPO}}": os.environ["PY_NEW_REPO"],
}
for old_key, new_key in (
    ("PY_OLD_REPO_DIR", "PY_NEW_REPO_DIR"),
    ("PY_OLD_PROJECTS", "PY_NEW_PROJECTS"),
    ("PY_OLD_REPO", "PY_NEW_REPO"),
    ("PY_OLD_AGENT", "PY_NEW_AGENT"),
):
    old = os.environ[old_key]
    new = os.environ[new_key]
    if old and old != new:
        mapping[old] = new

keys = sorted(mapping, key=len, reverse=True)
if not keys:
    sys.exit(0)
pattern = re.compile("|".join(re.escape(k) for k in keys))
replace = lambda m: mapping[m.group(0)]

skip_dirs = {".git", "node_modules", ".venv", "tmp", "__pycache__", ".playwright-mcp"}
skip_files = {"configs/paths.json"}
changed = []
for p in sorted(root.rglob("*")):
    if not p.is_file():
        continue
    rel = p.relative_to(root)
    if any(part in skip_dirs for part in rel.parts[:-1]):
        continue
    if rel.parts[0] == "scripts" or rel.as_posix() in skip_files:
        continue  # scripts contêm defaults/padrões próprios; não se auto-reescrevem
    try:
        if p.stat().st_size > 2_000_000:
            continue
        text = p.read_text(encoding="utf-8")
    except (UnicodeDecodeError, OSError):
        continue
    new_text = pattern.sub(replace, text)
    if new_text != text:
        if not dry:
            p.write_text(new_text, encoding="utf-8")
        changed.append(rel.as_posix())

if changed:
    verb = "mudaria" if dry else "atualizado"
    print(f"rename: {verb} {len(changed)} arquivo(s):")
    for item in changed:
        print(f"  {item}")
else:
    print("rename: nenhum arquivo textual mudou")
PY

# 2) Renomear o arquivo do agente.
AGENTS_DIR="$REPO_DIR/.opencode/agents"
OLD_AGENT_FILE="$AGENTS_DIR/$OLD_AGENT.md"
NEW_AGENT_FILE="$AGENTS_DIR/$NEW_AGENT.md"
if [ "$OLD_AGENT" != "$NEW_AGENT" ] && [ -f "$OLD_AGENT_FILE" ]; then
  if [ -e "$NEW_AGENT_FILE" ]; then
    echo "rename: ERRO: existem os dois arquivos de agente: $OLD_AGENT.md e $NEW_AGENT.md" >&2
    echo "rename: renomeie/apague manualmente antes de continuar." >&2
    exit 1
  fi
  if [ "$DRY_RUN" = 1 ]; then
    echo "rename: moveria .opencode/agents/$OLD_AGENT.md -> .opencode/agents/$NEW_AGENT.md"
  else
    mv "$OLD_AGENT_FILE" "$NEW_AGENT_FILE"
    echo "rename: agente renomeado: $OLD_AGENT.md -> $NEW_AGENT.md"
  fi
elif [ "$OLD_AGENT" != "$NEW_AGENT" ] && [ -f "$NEW_AGENT_FILE" ]; then
  echo "rename: agente já está em .opencode/agents/$NEW_AGENT.md"
fi

# 3) Gravar configs/paths.json (local, ignorado pelo git).
if [ "$DRY_RUN" = 1 ]; then
  echo "rename: gravaria configs/paths.json (name=$NEW_REPO agent=$NEW_AGENT projects_dir=$NEW_PROJECTS repo_dir=$NEW_REPO_DIR)"
else
  mkdir -p "$REPO_DIR/configs"
  python3 - "$CONFIG" "$NEW_REPO" "$NEW_AGENT" "$NEW_PROJECTS" "$NEW_REPO_DIR" <<'PY'
import json, os, sys
path, name, agent, projects_dir, repo_dir = sys.argv[1:6]
data = {}
if os.path.exists(path):
    try:
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
        if not isinstance(data, dict):
            data = {}
    except Exception:
        data = {}
data["name"] = name
data["agent"] = agent
data["projects_dir"] = projects_dir
data["repo_dir"] = repo_dir
data.setdefault("hosts", ["desktop"])
data.setdefault("projects", {})
with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
PY
  echo "rename: config escrita em configs/paths.json"
fi

echo "rename: repo=$NEW_REPO agente=$NEW_AGENT projetos=$NEW_PROJECTS repo_dir=$NEW_REPO_DIR"
