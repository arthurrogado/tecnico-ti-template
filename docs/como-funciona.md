# Como funciona

O repositório é uma **pasta versionada** operada por convenções, scripts e
skills. Não há instalação de framework: qualquer harness que leia Markdown e
arquivos do projeto consegue operar.

## Camadas

1. **Contrato** — `AGENTS.md`: regras que o agente deve seguir em qualquer
   sessão (consultar a wiki antes, ingerir conhecimento durável, commitar e
   fazer push).
2. **Conhecimento** — `wiki/`: páginas Markdown interligadas, cada afirmação
   citando uma fonte `S-id` de `sources.md`.
3. **Procedimento** — `.opencode/skills/`: skills no formato Agent Skills
   (`SKILL.md` + `scripts/`, `references/`, `assets/`). São carregadas sob
   demanda pela descrição.
4. **Agente global** — `.opencode/agents/{{AGENT}}.md`: instalado por symlink em
   `~/.config/opencode/agents/`, vale em qualquer diretório aberto no harness.
5. **Configuração local** — `configs/paths.json`: nome do repo/agente,
   diretório de projetos, caminho do repo. Não é versionado.
6. **Git** — `scripts/git-sync.sh`: todo trabalho vira commit Convencional e
   push; nunca force-push.

## A wiki

### Três arquivos que a sustentam

- `wiki/SCHEMA.md` — regras editáveis (escopo, hosts, tipos de página, caps).
- `wiki/sources.md` — registro append-only `S001`, `S002`… com tipo, datas e
  páginas tocadas.
- `wiki/INDEX.md` — uma linha por página, agrupada por tipo. É por ele que o
  agente escolhe o que ler; nunca abra a wiki inteira "por contexto".

### Tipos de página

| Tipo | Guarda | Exemplo |
|---|---|---|
| `concept` | ideias e definições que sobrevivem a uma feature | "Idempotência" |
| `decision` | escolha feita, alternativas rejeitadas e por quê | "Por que SQLite" |
| `component` | como uma parte do sistema realmente funciona | "Middleware de auth" |
| `reference` | fatos externos destilados (APIs, limites, papéis) | "Limites de taxa da API X" |
| `howto` | procedimento que deu trabalho para descobrir | "TLS local" |
| `experience` | regra de direção aprovada para uma operação/produto | "Operação X — vídeo" |

### Regras que fazem a wiki não virar lixo

- Toda afirmação sintetizada cita `(Sxxx)` de `sources.md`.
- Páginas usam `kebab-case`, um tópico por página, links relativos.
- Acima de 600 palavras, divide — e as duas metades se linkam.
- Contradição **nunca** é sobrescrita: as duas versões ficam sob
  `> ⚠ conflict: S002 diz X; S007 diz Y` até ser resolvida.
- Frontmatter: `title`, `type`, `host`, `sources`, `updated` (data ISO).
- `host` é a máquina que **coletou a evidência**, não o alvo remoto; veja a
  tabela em `SCHEMA.md`. `sources.md` é global e o filtro é o `host`.

### As quatro operações

| Operação | Skill | O que faz |
|---|---|---|
| Ingest | `wiki-ingest` | Única porta de entrada de conhecimento: registra fonte, cria/atualiza até 12 páginas, cross-link, índice |
| Query | `wiki-query` | Responde só com páginas + `S-id`; termina dizendo Covered/Partial/Uncovered |
| Lint | `wiki-lint` | Procura drift de índice, host inválido, link quebrado, órfão, conflito, stale, citação faltando |
| Status | `wiki-status` | Snapshot curto para retomar sessão do zero + uma única próxima ação recomendada |

`session-close` junta o fechamento: ingestão do que for durável, `git status`,
commit Convencional e push (com retry por rebase, nunca force).

## Skills

`.opencode/skills/` é a fonte da verdade. `scripts/skills-sync.sh` cria symlinks
para os diretórios globais do harness — editar pelo repo edita a skill real e
`git pull` propaga. O script também instala os agentes de `.opencode/agents/` em
`~/.config/opencode/agents/`.

Flags úteis: `--check` (só mostra o estado), `--with-claude` (inclui
`~/.claude/skills`), `--venv` (recria `.venv` de skills com `pyproject.toml`).

## Configuração local

`configs/paths.json` (ignorado pelo git, criado pelo bootstrap) guarda:

```json
{
  "name": "{{REPO}}",
  "agent": "{{AGENT}}",
  "projects_dir": "{{PROJECTS_DIR}}",
  "repo_dir": "{{REPO_DIR}}",
  "hosts": ["desktop"]
}
```

É o lugar para declarar outros diretórios de projeto (`projects`), para que
skills não hardcodem caminhos. `hosts` deve refletir a tabela em
`wiki/SCHEMA.md`.

## Portabilidade

- Conteúdo versionado usa `~/` e placeholders, nunca `/home/<alguem>`.
- Segredos vivem em `.env` (ignorado) ou em config local — nunca no repo.
- `scripts/check-generico.sh` valida isso antes de publicar.
