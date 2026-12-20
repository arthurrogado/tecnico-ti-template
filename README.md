# tecnico_ti

**Template de ponto central de computação pessoal** — um repositório de arquivos
de texto que qualquer agente (OpenCode, Claude Code, Codex, Copilot) lê e opera
direto, sem instalar framework nem subir servidor.

> Este é um repositório-modelo. Os trechos `{{...}}` (nome do repo, agente,
> diretório de projetos e caminho do repo) são preenchidos por
> [`scripts/bootstrap.sh`](scripts/bootstrap.sh). Nenhum dado pessoal, de
> negócio ou de máquina vem junto: o conteúdo é genérico de propósito.

## Em uma frase

O repositório é o **cérebro externo** do dono: instruções para o agente
(`AGENTS.md`), conhecimento acumulado e citado (`wiki/`), procedimentos
reutilizáveis (`.opencode/skills/`), specs, scripts de sincronização e um agente
global que registra o que foi aprendido, commita e faz push.

## O que tem aqui

| Camada | Onde vive | Para que serve |
|---|---|---|
| Instruções | `AGENTS.md`, `INDEX.md` | Como o agente se comporta em qualquer sessão |
| Conhecimento | `wiki/` (`SCHEMA.md`, `INDEX.md`, `sources.md`, `pages/`) | Lições, decisões e procedimentos com citação `S-id` |
| Skills | `.opencode/skills/` | 4 operações da wiki + `session-close` |
| Agente global | `.opencode/agents/` | Vale em qualquer diretório depois do `skills-sync.sh` |
| Configuração local | `configs/` | Exemplos de `paths.json` e `opencode.json` |
| Scripts | `scripts/` | `bootstrap`, `rename`, `skills-sync`, `git-sync`, `check-generico` |
| Projetos | `projects/` | Ponto de partida; o diretório real vem de `configs/paths.json` |

## Como usar em 5 passos

1. **Receba o repo** — no GitHub, *Use this template* → *Create a new
   repository*; ou `git clone <url>`, ou baixe o zip. Clone/extraia em
   `~/Dev/<seu-repo>` se possível.
2. **Abra a pasta no seu agente** (OpenCode, Claude Code, Codex…) e diga:
   *"seta essa pasta pra mim"*. Ele deve ler este README e rodar o bootstrap.
3. **Rode o bootstrap** (ou peça ao agente para rodar):

   ```bash
   ./scripts/bootstrap.sh --name segundo-cerebro --projects-dir ~/Dev
   ```

   Sem argumentos, ele usa o padrão `tecnico_ti` / `~/Dev` (e pergunta se o
   terminal for interativo). O bootstrap:
   - confere `git`, `python3` e ferramentas opcionais;
   - chama `scripts/rename.sh` e substitui os `{{...}}` (você pode renomear de
     novo depois com `./scripts/rename.sh --name outro-nome`);
   - cria o diretório de projetos e grava `configs/paths.json` **local**
     (ignorado pelo git);
   - instala skills e agente por symlink em `~/.config/opencode/…` (e Copilot;
     `--with-claude` inclui Claude);
   - faz `git init` se ainda não houver repositório.
4. **Use.** Faça uma pergunta técnica ou relate um problema. O agente consulta a
   wiki **antes** de investigar. No fim da sessão, ele registra o que aprendeu
   (`@wiki-ingest`) e fecha com commit/push (`@session-close`).
5. **Publique o seu** (recomendado):

   ```bash
   git remote add origin git@github.com:<voce>/<seu-repo>.git
   git push -u origin main
   ```

## Como pedir ao agente

- *"Consulta na wiki o que já sabemos sobre X."* → `@wiki-query`
- *"Registra nesta wiki o que descobrimos hoje."* → `@wiki-ingest`
- *"Passa o lint na wiki."* → `@wiki-lint`
- *"Fecha esta sessão."* → `@session-close` (ingest + commit + push)

Se o seu harness não carrega skills, `AGENTS.md` + `docs/` já contêm o contrato
inteiro — as skills só poupam digitação.

## Documentação

- [docs/como-usar.md](docs/como-usar.md) — do clone ao primeiro conhecimento registrado
- [docs/como-funciona.md](docs/como-funciona.md) — wiki, `S-id`, hosts, skills, agente global
- [docs/convencoes.md](docs/convencoes.md) — commits, nomes de página, segredos, caminhos

## O que fica de fora (de propósito)

- Nenhum dado de negócio, marca, cliente, host pessoal ou token.
- Nenhuma skill específica de empresa; o núcleo são as 4 skills da wiki mais
  `session-close`. Se você criar outras, mantenha-as em pacote separado.
- Nenhuma dependência do Speckit: `specs/` é opcional e pode ser editado à mão.
- Sem servidor, sem banco, sem runtime obrigatório além de `bash` e `python3`.

## Requisitos

Obrigatórios: `bash` (4+), `git`, `python3`.
Opcionais: OpenCode, Node.js, `uv` (para skills com ambiente Python), Claude
Code/Copilot (symlinks adicionais).

## Licença

MIT — veja [LICENSE](LICENSE).
