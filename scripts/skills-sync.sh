#!/usr/bin/env bash
# skills-sync.sh — instala as skills e os agentes deste repo nas pastas dos
# agentes, por symlink.
#
# O repo é a fonte da verdade: as skills vivem em .opencode/skills/ e os
# diretórios dos harnesses (~/.config/opencode/skills, ~/.copilot/skills,
# ~/.claude/skills) guardam apenas atalhos. O agente do repo
# (.opencode/agents/<agente>.md) ganha atalho em ~/.config/opencode/agents.
# Editar pelo repo edita a skill/agente de verdade, e `git pull` atualiza tudo
# sem copiar nada.
#
# Uso:
#   scripts/skills-sync.sh                 # aplica em OpenCode + Copilot
#   scripts/skills-sync.sh --check         # só mostra o estado, não mexe em nada
#   scripts/skills-sync.sh --with-claude   # inclui ~/.claude/skills
#   scripts/skills-sync.sh --venv          # recria o .venv das skills com pyproject
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$REPO_DIR/.opencode/skills"
STAMP="$(date +%Y-%m-%d)"

CHECK=0
WITH_CLAUDE=0
MAKE_VENV=0
for arg in "$@"; do
  case "$arg" in
    --check) CHECK=1 ;;
    --with-claude) WITH_CLAUDE=1 ;;
    --venv) MAKE_VENV=1 ;;
    -h|--help) sed -n '2,20p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "argumento desconhecido: $arg" >&2; exit 2 ;;
  esac
done

if [ ! -d "$SRC" ]; then
  echo "erro: não achei $SRC" >&2
  exit 1
fi

TARGETS=("$HOME/.config/opencode/skills" "$HOME/.copilot/skills")
[ "$WITH_CLAUDE" = 1 ] && TARGETS+=("$HOME/.claude/skills")

cor_ok()   { printf '\033[32m%s\033[0m\n' "$1"; }
cor_aviso(){ printf '\033[33m%s\033[0m\n' "$1"; }
cor_erro() { printf '\033[31m%s\033[0m\n' "$1"; }

falhas=0
total=0

for skill_path in "$SRC"/*/; do
  skill="$(basename "$skill_path")"
  [ -f "$skill_path/SKILL.md" ] || continue

  total=$((total + 1))

  for target in "${TARGETS[@]}"; do
    link="$target/$skill"

    if [ "$CHECK" = 1 ]; then
      if [ -L "$link" ]; then
        atual="$(readlink "$link")"
        if [ "$atual" = "$skill_path" ] || [ "$atual" = "${skill_path%/}" ]; then
          cor_ok "  ok        $(basename "$(dirname "$target")")/$(basename "$target")/$skill"
        else
          cor_aviso "  outro     $(basename "$target")/$skill -> $atual"
        fi
      elif [ -e "$link" ]; then
        cor_aviso "  pasta real $(basename "$target")/$skill (seria movida para backup)"
      else
        cor_aviso "  ausente   $(basename "$target")/$skill"
      fi
      continue
    fi

    mkdir -p "$target"

    # pasta real no lugar do symlink: guarda em backup (fora da pasta de skills,
    # para o agente não carregar duas versões) e põe o atalho.
    if [ -e "$link" ] && [ ! -L "$link" ]; then
      bk="$HOME/.$(basename "$(dirname "$target")")/skills-antigas-$STAMP"
      mkdir -p "$bk"
      mv "$link" "$bk/$skill"
      echo "  backup    $skill -> $bk/$skill"
    fi

    [ -L "$link" ] && rm -f "$link"
    ln -s "${skill_path%/}" "$link"
    cor_ok "  link      $(basename "$target")/$skill"
  done

  if [ "$MAKE_VENV" = 1 ] && [ -f "$skill_path/pyproject.toml" ]; then
    if command -v uv >/dev/null 2>&1; then
      echo "  venv      $skill (uv sync)"
      ( cd "$skill_path" && uv sync >/dev/null 2>&1 ) || { cor_erro "  venv FALHOU: $skill"; falhas=$((falhas + 1)); }
    else
      cor_aviso "  venv pulado: uv não está no PATH ($skill)"
    fi
  fi
done

# ---------------------------------------------------------------- agentes
# Só o OpenCode lê Markdown de agente neste formato; Copilot e Claude usam
# formatos próprios, então o link global vai apenas para ~/.config/opencode.
AGENTS_SRC="$REPO_DIR/.opencode/agents"
AGENTS_TARGET="$HOME/.config/opencode/agents"
total_agentes=0

if [ -d "$AGENTS_SRC" ]; then
  for agent_path in "$AGENTS_SRC"/*.md; do
    [ -f "$agent_path" ] || continue
    agente="$(basename "$agent_path")"
    total_agentes=$((total_agentes + 1))
    link="$AGENTS_TARGET/$agente"

    if [ "$CHECK" = 1 ]; then
      if [ -L "$link" ]; then
        atual="$(readlink "$link")"
        if [ "$atual" = "$agent_path" ]; then
          cor_ok "  ok        opencode/agents/$agente"
        else
          cor_aviso "  outro     opencode/agents/$agente -> $atual"
        fi
      elif [ -e "$link" ]; then
        cor_aviso "  arquivo real opencode/agents/$agente (seria movido para backup)"
      else
        cor_aviso "  ausente   opencode/agents/$agente"
      fi
      continue
    fi

    mkdir -p "$AGENTS_TARGET"

    if [ -e "$link" ] && [ ! -L "$link" ]; then
      bk="$HOME/.config/opencode/agents-antigos-$STAMP"
      mkdir -p "$bk"
      mv "$link" "$bk/$agente"
      echo "  backup    $agente -> $bk/$agente"
    fi

    [ -L "$link" ] && rm -f "$link"
    ln -s "$agent_path" "$link"
    cor_ok "  link      opencode/agents/$agente"
  done
fi

echo
if [ "$CHECK" = 1 ]; then
  echo "$total skill(s) e $total_agentes agente(s) no repo · modo conferência (nada foi alterado)"
else
  echo "$total skill(s) sincronizada(s) em: ${TARGETS[*]}"
  echo "$total_agentes agente(s) sincronizado(s) em: $AGENTS_TARGET"
  [ "$MAKE_VENV" = 0 ] && echo "dica: rode com --venv numa máquina nova para recriar os ambientes"
fi
[ "$falhas" -gt 0 ] && { cor_erro "$falhas falha(s)"; exit 1; }
exit 0
