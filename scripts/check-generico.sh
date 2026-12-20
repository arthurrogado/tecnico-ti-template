#!/usr/bin/env bash
# check-generico.sh — falha se o conteúdo versionado vazar identidade ou
# segredo, ou se os scripts/skills tiverem problema estrutural básico.
#
# Uso:
#   scripts/check-generico.sh
#
# Checa:
#   - nomes/termos pessoais e de negócio do autor do template
#   - caminhos /home/<alguem> absolutos
#   - endereços IPv4
#   - tokens/credenciais e chaves privadas
#   - sintaxe bash dos scripts em scripts/
#   - frontmatter mínimo (name + description) dos SKILL.md
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_DIR"

echo "== check-generico: conteúdo =="
PY_REPO_DIR="$REPO_DIR" python3 - <<'PY'
import os, pathlib, re, sys

root = pathlib.Path(os.environ["PY_REPO_DIR"])
skip_dirs = {".git", "node_modules", ".venv", "tmp", "__pycache__", ".playwright-mcp"}

rules = [
    ("identificador pessoal", re.compile(r"\barthur\b|\barthurrogado\b|\bjaguar\b|\brogadonitro\b", re.I)),
    ("termo de negócio/projeto pessoal", re.compile(r"pontocfc|pontocivil|pontochat|edit_video_ai|tecnico_ti_bot", re.I)),
    ("caminho /home absoluto", re.compile(r"/home/[A-Za-z0-9._-]+")),
    ("endereço IPv4", re.compile(r"\b(?:[0-9]{1,3}\.){3}[0-9]{1,3}\b")),
    ("token/credencial", re.compile(r"\bghp_[A-Za-z0-9]+|\bgithub_pat_[A-Za-z0-9_]+|\bsk-[A-Za-z0-9_-]{16,}|\bxox[baprs]-[A-Za-z0-9-]+|\bAIza[0-9A-Za-z_-]{35}")),
    ("chave privada", re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")),
]

hits = []
for p in sorted(root.rglob("*")):
    if not p.is_file():
        continue
    rel = p.relative_to(root)
    if any(part in skip_dirs for part in rel.parts[:-1]):
        continue
    if rel.as_posix() == "scripts/check-generico.sh":
        continue  # contém os próprios padrões proibidos
    try:
        if p.stat().st_size > 2_000_000:
            continue
        text = p.read_text(encoding="utf-8")
    except (UnicodeDecodeError, OSError):
        continue
    for lineno, line in enumerate(text.splitlines(), 1):
        for label, rx in rules:
            m = rx.search(line)
            if m:
                hits.append((rel.as_posix(), lineno, label, m.group(0)))

if hits:
    for path, lineno, label, match in hits:
        print(f"FALHA {path}:{lineno}: {label}: {match!r}")
    print(f"check-generico: {len(hits)} achado(s) — corrija antes de publicar")
    sys.exit(1)
print("ok: nenhum identificador/segredo encontrado")
PY

echo "== check-generico: scripts =="
for f in "$REPO_DIR"/scripts/*.sh; do
  bash -n "$f"
  echo "ok: bash -n $(basename "$f")"
done

echo "== check-generico: skills =="
PY_REPO_DIR="$REPO_DIR" python3 - <<'PY'
import os, pathlib, re, sys

root = pathlib.Path(os.environ["PY_REPO_DIR"])
skills = sorted((root / ".opencode" / "skills").glob("*/SKILL.md"))
if not skills:
    print("FALHA: nenhuma skill em .opencode/skills/*/SKILL.md")
    sys.exit(1)
bad = 0
for skill in skills:
    text = skill.read_text(encoding="utf-8")
    m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
    if not m:
        print(f"FALHA {skill.relative_to(root)}: sem frontmatter")
        bad += 1
        continue
    fm = m.group(1)
    if not re.search(r"^name:\s*\S+", fm, re.M):
        print(f"FALHA {skill.relative_to(root)}: frontmatter sem name")
        bad += 1
    if not re.search(r"^description:\s*\S+", fm, re.M):
        print(f"FALHA {skill.relative_to(root)}: frontmatter sem description")
        bad += 1
if bad:
    sys.exit(1)
print(f"ok: {len(skills)} skill(s) com frontmatter válido")
PY

echo "== check-generico: passou =="
