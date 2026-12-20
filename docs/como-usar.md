# Como usar — do clone ao primeiro conhecimento registrado

## 1. Receber o repositório

Três caminhos iguais:

- **Template no GitHub**: *Use this template* → *Create a new repository*.
- **Clone**: `git clone <url> {{PROJECTS_DIR}}/{{REPO}}` (ajuste o nome se quiser).
- **Zip**: baixe, extraia numa pasta e rode `git init` se quiser versionar.

## 2. "Seta essa pasta pra mim"

Abra a pasta clonada no seu agente (OpenCode, Claude Code, Codex…). O agente lê
`README.md` e `AGENTS.md` e roda o bootstrap — ou você diz:

> *"Seta essa pasta pra mim: roda o bootstrap com o nome `{{REPO}}` e projetos em `{{PROJECTS_DIR}}`."*

O comando equivalente é:

```bash
./scripts/bootstrap.sh --name {{REPO}} --projects-dir "{{PROJECTS_DIR}}"
```

### O que o bootstrap faz

1. Confere `bash`, `git`, `python3` e reporta ferramentas opcionais (OpenCode,
   Node.js, `uv`).
2. Define nome do repo (`{{REPO}}`), do agente (`{{AGENT}}`), diretório de
   projetos (`{{PROJECTS_DIR}}`) e caminho do repo (`{{REPO_DIR}}`). Em
   terminal interativo pergunta o nome e o diretório; com `--name` e
   `--projects-dir` não pergunta nada.
3. Chama `scripts/rename.sh`: substitui os placeholders `{{AGENT}}`,
   `{{REPO}}`, `{{REPO_DIR}}` e `{{PROJECTS_DIR}}`, renomeia
   `.opencode/agents/<agente>.md` e grava `configs/paths.json`.
4. Cria o diretório de projetos.
5. Instala skills e agente global por symlink (`scripts/skills-sync.sh`):
   `~/.config/opencode/skills`, `~/.config/opencode/agents`, `~/.copilot/skills`.
6. Faz `git init -b main` se a pasta ainda não for um repositório git.

Rode de novo quando quiser: é idempotente. Para mudar o nome depois:

```bash
./scripts/rename.sh --name novo-nome
./scripts/skills-sync.sh          # refaz os symlinks (o arquivo do agente mudou de nome)
```

## 3. Primeiro uso

Pergunte algo técnico. O agente deve:

1. consultar a wiki antes de investigar (`@wiki-query`);
2. responder citando página + `S-id` (ou dizer **Uncovered** se não houver página);
3. ao final, se aprendeu algo durável, registrar com `@wiki-ingest` e commitar.

Exemplos de pedidos:

- *"O processo X está consumindo CPU sem motivo. Já temos algo na wiki?"*
- *"Registra na wiki o que descobrimos hoje sobre X."*
- *"Faz o lint da wiki."*
- *"Fecha a sessão."*

## 4. Criar o primeiro conhecimento real

As duas páginas em `wiki/pages/` são exemplos. Apague-as (e as linhas delas em
`wiki/INDEX.md` e `wiki/sources.md`) quando criar as suas — ou simplesmente
ingira uma fonte real com `@wiki-ingest <arquivo-ou-url>`.

Para uma nova página manual, copie o formato de `wiki/pages/concept-exemplo.md`:
frontmatter com `title`, `type`, `host`, `sources`, `updated`; toda afirmação
nova com `(Sxxx)` registrado antes em `wiki/sources.md`.

## 5. Publicar o seu repositório

O bootstrap não cria remote. Se ainda não existir um:

```bash
git remote add origin git@github.com:<seu-usuario>/<seu-repo>.git
git push -u origin main
```

Se criou com *Use this template*, o remote já existe; só faça push dos commits
locais que o bootstrap e suas sessões gerarem.

## Solução de problemas

- **`rename.sh` não substituiu nada**: os placeholders já foram resolvidos;
  passe `--name` e ele troca o nome antigo pelo novo.
- **Symlink apontando para lugar errado**: mova o repo e rode
  `./scripts/skills-sync.sh`.
- **Agente não aparece**: confirme `~/.config/opencode/agents/<agente>.md` e
  reinicie a sessão do OpenCode.
- **`check-generico.sh` acusa algo**: provavelmente um caminho absoluto de
  usuário (`/home/…`), IP, token ou identificador pessoal escapou; corrija
  antes de publicar.
