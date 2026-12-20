# Wiki Schema

This file defines how this wiki is structured and maintained. Edit it to
change the rules; the wiki skills (`wiki-ingest`, `wiki-query`, `wiki-lint`,
`wiki-status`) read it before writing anything.

## Scope
1. Descobertas e soluções técnicas em todas as máquinas do usuário (edite esta
   lista com os seus hosts — os nomes precisam bater com a tabela `Hosts`).
2. Problemas encontrados, diagnósticos, workarounds, decisões e configurações
   que funcionaram ou que serão necessárias de novo.
3. Procedimentos que deram trabalho para descobrir e regras aprovadas de
   operação/produto (tipo `experience`).

## Hosts

`host` in the frontmatter names the machine where the session that produced the
evidence ran — not the remote target of the operation. Remote hosts (VPS,
another computer, container) are named in the page title/prose; the origin host
stays the machine that collected the evidence. `sources.md` remains global:
S-ids are shared across hosts, and the page's `host` is the filter.

| `host` | Machine |
|--------|---------|
| `desktop` | Máquina principal de exemplo — **edite esta linha** e acrescente seus outros hosts |

## Page types
| Type | Holds | Example title |
|------|-------|---------------|
| concept | domain ideas and definitions that outlive any feature | "Idempotency keys" |
| decision | choices made, alternatives rejected, and why | "Why SQLite over Postgres" |
| component | how a part of the system actually works | "Auth middleware" |
| reference | distilled external facts (APIs, papers, vendor limits) | "Stripe rate limits" |
| howto | procedures that took effort to figure out | "Local TLS setup" |
| experience | regras de direção aprovadas pelo dono para a operação de um produto, que se repetem a cada peça | "Operação X — vídeo" |

### Experience pages

`type: experience` guarda a regra que foi **aprovada**, no nível da operação
(produto/marca), não de uma campanha. A campanha, o playbook de negócio e a
skill apontam para a página; não duplicam a regra.

- `tags` leva `experiencia` (ou `capital-experiencia`) + operação + canal:
  `[minha-operacao, video, experiencia, direcao]`.
- `operation` no frontmatter nomeia a operação.
- A página pode citar o caso que originou a regra, mas o alcance é a operação.

## Rules
- Pages live in `pages/`, one topic per page, kebab-case filenames.
- Every synthesized claim cites a source ID from `sources.md` (e.g. `(S003)`).
- Pages cross-reference with relative links: `[title](./other-page.md)`.
- A page that outgrows 600 words is split, and both halves link to each other.
- Conflicting claims are kept side by side under a `> ⚠ conflict:` marker until resolved — never silently overwritten.
- Frontmatter per page: `title`, `type`, `host`, `sources`, `updated` (ISO date).
- New pages inherit the host of the session that produced them; never guess —
  when the evidence comes from another machine, record that machine's host.

## Caps (regras de operação)
- `max_pages_per_ingest: 12` — um ingest toca no máximo 12 páginas; o resto
  vira sugestão de próximo ingest.
- `page_max_words: 600` — acima disso, divide.
- `require_citations: true` — afirmação nova sem `(Sxxx)` não entra.
- `query_pages_slice: 8` — a query lê no máximo 8 páginas relevantes.
- `stale_after_days: 90` — páginas mais antigas que isso são candidatas a
  revisão no lint.

## Maintenance workflows
- Grow: `@wiki-ingest <fonte>` — a única porta de entrada de conhecimento.
- Use: `@wiki-query <pergunta>` — respostas somente com páginas, citadas.
- Check: `@wiki-lint` — drift de índice, órfãs, conflitos, staleness, citações.
- Resume: `@wiki-status` — ponto de retomada de sessão nova.
