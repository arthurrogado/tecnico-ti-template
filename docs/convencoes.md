# Convenções

## Git

- Branch principal: `main`.
- Commits em **Conventional Commits**, em português e no escopo do que mudou:
  - `docs(wiki): ...` — conteúdo da wiki
  - `docs(specs): ...` — specs
  - `feat(...): ...`, `fix(...): ...`
  - `chore: ...` — manutenção, sync, scripts
- Uma tarefa que altera arquivos rastreados termina com commit + push, do host
  onde o trabalho rodou.
- Se a push for rejeitada: `git pull --rebase --autostash` e tentar de novo.
  **Nunca** force-push ou reescreva histórico publicado.
- Sem commits vazios. Sem `--no-verify` para furar proteção.
- Nunca commitar: `.env`, `*.env.*` (exceto `*.env.example`), `tmp/`, `.venv/`,
  `node_modules/`, credenciais, chaves privadas, binários grandes.

Atalho: `scripts/git-sync.sh "docs(wiki): ..."` faz `add -A` → commit → push.

## Wiki

- Arquivos em `wiki/pages/` em `kebab-case`, preferencialmente com prefixo do
  tipo (`concept-...`, `howto-...`, `decision-...`).
- Um tópico por página; acima de 600 palavras, divide e cross-linka as metades.
- Frontmatter obrigatório:

  ```yaml
  ---
  title: "Título curto e específico"
  type: concept|decision|component|reference|howto|experience
  host: desktop
  sources: [S001]
  updated: 2026-01-01
  ---
  ```

- Toda afirmação nova cita `(Sxxx)` — o ID precisa existir em `wiki/sources.md`.
- Links relativos entre páginas: `[título](./outra-pagina.md)`.
- Páginas de exemplo (as que começam com `> Exemplo`) devem ser apagadas quando
  a wiki real começar.
- `wiki/INDEX.md`: uma linha por página na seção do tipo; pode ser regenerado
  pelo `wiki-lint`.
- `wiki/sources.md` é append-only: novo `S-id` = maior + 1, nunca renumere.
- Conflito: ambas as afirmações ficam com `> ⚠ conflict:` até alguém resolver.

## Hosts

- `host` no frontmatter é a máquina que **coletou a evidência** (não o alvo
  remoto citado no texto).
- Todo `host` usado precisa estar na tabela de `Hosts` em `wiki/SCHEMA.md`.
- Hosts de exemplo no template: apenas `desktop`. Edite a tabela e substitua
  pelos seus (ex.: `notebook`, `servidor`).

## Caminhos e segredos

- Caminhos no conteúdo versionado são relativos ao repo ou `~/...`; nunca
  `/home/<usuario>` absoluto, nunca nome de máquina pessoal em URL/IP.
- Configuração local do usuário vive em `configs/paths.json` (ignorado).
- Segredos vivem em `.env` local ou gerenciador de segredos; exemplos vão em
  `*.env.example` com valores fictícios.
- Scripts e skills devem usar `$HOME`/`~` e, quando precisar de outro
  diretório, ler `configs/paths.json`.

## Skills e agente

- Skill = pasta em `.opencode/skills/<nome>/` com `SKILL.md` e frontmatter
  `name`, `description`. A descrição diz **quando usar**, em português, e é o
  que o agente lê para decidir carregar.
- O repo é a fonte da verdade; nunca edite a cópia em `~/.config/opencode/...`.
- Depois de criar/alterar: `scripts/skills-sync.sh --check` e
  `scripts/skills-sync.sh`.
- Material comum entre skills pode ficar em `_compartilhado/`.

## Validação antes de publicar

```bash
./scripts/check-generico.sh
./scripts/skills-sync.sh --check
for f in scripts/*.sh; do bash -n "$f"; done
```
