# {{REPO}}

Mapa do repositório {{REPO}} — ponto central de computação pessoal operado por
agente. Comece por [README.md](README.md), [AGENTS.md](AGENTS.md) e
[docs/como-funciona.md](docs/como-funciona.md).

## Estrutura

| Pasta / arquivo | Conteúdo |
|---|---|
| [`AGENTS.md`](AGENTS.md) | Contrato do agente: wiki antes de investigar, ingestão obrigatória, commit/push |
| [`wiki/`](wiki/) | Wiki versionada: `SCHEMA.md`, `INDEX.md`, `sources.md`, `pages/`, `lessons-learned.md` |
| [`docs/`](docs/) | Como usar, como funciona, convenções |
| [`specs/`](specs/) | Specs opcionais (exemplo em `specs/000-bootstrap/`) |
| [`.opencode/skills/`](.opencode/skills/) | Fonte da verdade das skills (4 da wiki + `session-close`) |
| [`.opencode/agents/`](.opencode/agents/) | Fonte da verdade do agente global `{{AGENT}}` |
| [`scripts/`](scripts/) | Bootstrap, rename, sync de skills, git-sync, check genérico |
| [`configs/`](configs/) | Exemplos de `paths.json` e `opencode.json` (o `paths.json` real é local) |
| [`projects/`](projects/) | Ponto de partida para projetos (ou use o diretório de `configs/paths.json`) |
| `tmp/` | Workspace transitório (ignorado pelo git) |

## Scripts

| Script | O que faz |
|---|---|
| `scripts/bootstrap.sh` | Idempotente: valida deps, renomeia, cria diretório de projetos, grava `configs/paths.json`, instala symlinks, inicializa git |
| `scripts/rename.sh` | Aplica `{{AGENT}}`/`{{REPO}}`/`{{REPO_DIR}}`/`{{PROJECTS_DIR}}` e renomeia o agente (idempotente) |
| `scripts/skills-sync.sh` | Fonte da verdade → symlinks em `~/.config/opencode/skills` (+ Copilot; `--with-claude`, `--check`, `--venv`) |
| `scripts/git-sync.sh` | `add -A` → commit → push (retry com rebase; nunca force) |
| `scripts/check-generico.sh` | Falha se aparecer identificador pessoal, caminho `/home/…`, IP ou token |

## Wiki

- [`wiki/SCHEMA.md`](wiki/SCHEMA.md) — regras (tipos de página, hosts, citações, 600 palavras)
- [`wiki/INDEX.md`](wiki/INDEX.md) — uma linha por página, agrupada por tipo
- [`wiki/sources.md`](wiki/sources.md) — registro append-only de fontes (`S001`, `S002`…)
- [`wiki/pages/`](wiki/pages/) — páginas; as duas atuais são **exemplos** para apagar
- [`wiki/lessons-learned.md`](wiki/lessons-learned.md) — lições curtas de troubleshooting

Operações: `@wiki-ingest` (entrar conhecimento), `@wiki-query` (responder só com
páginas + `S-id`), `@wiki-lint` (saúde da wiki), `@wiki-status` (retomar sessão).

## Agente global `{{AGENT}}`

Definido em [`.opencode/agents/{{AGENT}}.md`](.opencode/agents/{{AGENT}}.md) e
instalado por symlink em `~/.config/opencode/agents/`. Vale em qualquer sessão
do OpenCode depois de `scripts/bootstrap.sh` (ou `scripts/skills-sync.sh`).

## Configuração local

`configs/paths.json` é gravado pelo bootstrap e **não é versionado**. Ele
registra o nome do repo/agente, o diretório de projetos e o caminho do repo,
para que skills, scripts e o agente leiam a configuração em vez de chutar
caminhos. O modelo versionado é [`configs/paths.example.json`](configs/paths.example.json).
