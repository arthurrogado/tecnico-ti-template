# Plano — 000-bootstrap

> Exemplo de plano técnico. Mantenha curto: decisões, arquivos tocados e
> verificação.

## Decisões

- **Tudo em bash + python3 stdlib.** Sem framework; `rename.sh` usa Python só
  para substituição de texto e leitura/escrita de JSON.
- **Placeholders só no template.** `rename.sh` troca `{{AGENT}}`, `{{REPO}}`,
  `{{REPO_DIR}}`, `{{PROJECTS_DIR}}` na primeira execução; nas seguintes troca
  os valores antigos (lidos de `configs/paths.json`) pelos novos.
- **`configs/paths.json` é local.** `configs/paths.example.json` versionado
  documenta o formato; o real fica no `.gitignore`.
- **Symlinks, nunca cópias.** `.opencode/skills/` e `.opencode/agents/` são
  fonte da verdade; `skills-sync.sh` só cria atalhos.
- **Sem `set -e` no dry-run?** Não: todos os scripts usam
  `set -euo pipefail`; ações destrutivas/mutantes checam `DRY_RUN=1` antes.

## Arquivos

| Arquivo | Papel |
|---|---|
| `scripts/bootstrap.sh` | Orquestra deps → rename → diretório de projetos → sync → git init |
| `scripts/rename.sh` | Substitui tokens, move `.opencode/agents/<agente>.md`, grava `paths.json` |
| `scripts/skills-sync.sh` | Symlinks de skills/agente para os diretórios globais |
| `scripts/git-sync.sh` | add → commit → push com retry por rebase |
| `scripts/check-generico.sh` | Falha em identificador pessoal, `/home/…`, IP ou token |

## Verificação

1. `bash -n scripts/*.sh`.
2. Clonar para `$HOME=/tmp/fake`, rodar bootstrap com `--name segundo-cerebro`,
   conferir placeholders restantes (`grep -rn '{{'` só em `scripts/rename.sh`).
3. Conferir symlinks (`readlink ~/.config/opencode/skills/wiki-ingest`,
   `readlink ~/.config/opencode/agents/segundo-cerebro.md`).
4. Rodar bootstrap de novo e comparar `git status` (deve ser idempotente).
5. `./scripts/check-generico.sh`.
6. Abrir o repo num OpenCode limpo e ver o agente `segundo-cerebro` disponível.
