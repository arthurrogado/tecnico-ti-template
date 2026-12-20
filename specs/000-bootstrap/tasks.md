# Tasks — 000-bootstrap

> Exemplo de checklist de implementação. Marque conforme for fazendo; não é
> obrigatório usar o Speckit para gerar nem para executar.

## Fase 1 — esqueleto

- [x] `README.md`, `AGENTS.md`, `INDEX.md`, `docs/*`, `CHANGELOG.md`, `LICENSE`
- [x] Wiki com `SCHEMA.md`, `INDEX.md`, `sources.md`, `lessons-learned.md` e 2 páginas de exemplo
- [x] `specs/000-bootstrap/` (spec, plan, tasks)
- [x] `.gitignore`, `projects/.gitkeep`, `configs/*.example.json`

## Fase 2 — scripts, skills e agente

- [x] `scripts/rename.sh`
- [x] `scripts/skills-sync.sh`
- [x] `scripts/git-sync.sh`
- [x] `scripts/bootstrap.sh`
- [x] `scripts/check-generico.sh`
- [x] `.opencode/agents/tecnico-ti.md` (genérico, com placeholders)
- [x] `.opencode/skills/` com `wiki-ingest`, `wiki-query`, `wiki-lint`, `wiki-status`, `session-close`
- [x] `.opencode/skills/_compartilhado/README.md`

## Fase 3 — validação

- [x] `bash -n` em todos os scripts
- [x] Clonar em diretório temporário com `HOME` falso
- [x] `bootstrap.sh --name segundo-cerebro --projects-dir ~/Projetos`
- [x] Rodar bootstrap duas vezes (idempotência)
- [x] `check-generico.sh` limpo
- [x] Conferir symlinks e `configs/paths.json`
- [ ] Testar num OpenCode limpo e confirmar agente listado (manual)

## Fase 4 — publicação

- [x] Commit inicial e push para o repositório público do template
- [x] Ativar *Template repository* no GitHub (ou documentar o passo manual)
- [x] Criar zip de distribuição (opcional)
