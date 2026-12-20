# AGENTS.md

## Wiki: ingestão de conhecimento é automática

Este repositório é uma base de conhecimento versionada. Conhecimento descoberto
numa sessão **não pode ficar só no chat**: se a sessão produziu algo durável —
um diagnóstico, um fix, um gotcha que vai morder de novo, uma decisão com
alternativas rejeitadas, um número medido — faça a ingestão na wiki **antes de
declarar a tarefa concluída**, sem esperar que o usuário peça.

Toda escrita na wiki passa pela skill **`wiki-ingest`** (arquivo
`.opencode/skills/wiki-ingest/SKILL.md`): registrar a fonte, escolher as páginas,
citar `S-id` em cada afirmação nova, cruzar links, atualizar `INDEX.md` e
respeitar os caps (`max_pages_per_ingest: 12`, `page_max_words: 600`,
`require_citations: true`). Não edite `wiki/pages/` na mão sem sair do
workflow documentado em `wiki/SCHEMA.md`.

Workflow (detalhes em `wiki/SCHEMA.md` e na skill `wiki-ingest`):

1. Registre a fonte em `wiki/sources.md` com o próximo `S-id` (append-only),
   tipo (`chat-session`, `file`, `url`, `feature-artifact`) e as páginas tocadas.
2. Escreva/atualize páginas em `wiki/pages/` (`kebab-case`, frontmatter com
   `title`, `type`, `host`, `sources`, `updated`), citando `(Sxxx)` em toda
   afirmação nova.
3. Cruze links nos dois sentidos — página nova sem entrada é órfã.
4. Adicione uma linha por página no `wiki/INDEX.md`, na seção do tipo.
5. Se a fonte contradiz uma afirmação já citada, mantenha as duas sob
   `> ⚠ conflict:` em vez de sobrescrever.
6. Só depois: commit e push (seção abaixo).

Regras práticas:

- Pode ser feito por subagente (`general`) recebendo este bloco como prompt —
  use isso quando a ingestão for grande e não precisar do contexto da conversa.
- Se nada durável saiu da sessão, diga isso explicitamente em vez de inventar
  página.
- Não edite a fonte ingerida, e não carregue a wiki inteira "por contexto":
  `INDEX.md` + as páginas afetadas.

### Consultar antes de investigar

**Regra dura:** o usuário relatar um problema — "a tela está preta", "não abre",
"parou de funcionar", "deu erro no meio da tarefa" — é o começo de um
diagnóstico, e o primeiro passo é consultar a wiki, **antes** de `ps`, log,
`--help` ou experimento. A pergunta que antecede qualquer diagnóstico é "isso já
foi processado?".

Consulte com a skill `wiki-query` (`@wiki-query`) e cite a página + `S-id` na
resposta. Sem a skill, use `wiki/INDEX.md` + `grep -ril` em `wiki/pages/`. Se a
página existir e o pedido contradizer, use `> ⚠ conflict:`.

Atalho por sintoma (substitua as linhas de exemplo pelas páginas que você
criar; toda entrada precisa existir):

| Sintoma | Página |
| --- | --- |
| processo consome CPU sem motivo aparente | [howto-exemplo](wiki/pages/howto-exemplo.md) |
| dúvida conceitual sobre um termo técnico | [concept-exemplo](wiki/pages/concept-exemplo.md) |

## Skills: o repo é a fonte da verdade

As skills ficam em `.opencode/skills/` (formato Agent Skills: pasta com
`SKILL.md` + scripts/references/assets). Os diretórios globais
(`~/.config/opencode/skills`, `~/.copilot/skills`, `~/.claude/skills`) guardam
apenas **symlinks** criados por `scripts/skills-sync.sh`. Editar pelo repo edita
a skill de verdade, e `git pull` atualiza tudo sem copiar nada.

O agente deste repo vive em `.opencode/agents/{{AGENT}}.md` e é symlinkado em
`~/.config/opencode/agents/` pelo mesmo script, valendo em qualquer sessão.

Ao criar ou alterar skill/agente, rode `scripts/skills-sync.sh --check` e depois
`scripts/skills-sync.sh`.

## Git: commit and push from the host where the work ran

Este repositório é uma base de conhecimento versionada. Toda tarefa que altera
arquivos rastreados termina com commit e push, do host onde o trabalho rodou
(veja `wiki/SCHEMA.md` → Hosts).

Workflow:

1. `git status --short` e `git diff` — confirme que só os arquivos pretendidos mudaram.
2. `git add -A`.
3. Commit com mensagem Conventional no estilo do repo:
   - `docs(wiki): ...` para conteúdo da wiki
   - `docs(specs): ...` para specs
   - `feat(...)`, `fix(...)`, `chore: ...` conforme o caso
4. `git push` para `origin` (branch atual e upstream).
5. Se a push for rejeitada, rode `git pull --rebase --autostash` e tente de novo.
   **Nunca force-push nem reescreva histórico publicado.**

Use `scripts/git-sync.sh "mensagem"` (ou a skill `session-close`) para fazer os
passos 2–4 de uma vez. Não crie commits vazios; se não houver nada para
commitar, diga isso. Nunca commite segredos, `.env`, `tmp/`, `.venv` ou
binários grandes — já estão no `.gitignore`.
