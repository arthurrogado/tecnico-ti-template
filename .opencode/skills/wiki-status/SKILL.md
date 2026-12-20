---
name: wiki-status
description: "Entrega um snapshot curto da wiki (contagem por tipo, frescor, pendências do último lint) e exatamente uma próxima ação recomendada. Use para retomar uma sessão nova ou quando pedir o estado da wiki."
---

# Status da wiki

Snapshot **somente leitura** do estado da wiki, terminando em exatamente **uma**
próxima ação recomendada. É o ponto de retomada: como a wiki vive em arquivos,
uma sessão nova remonta o quadro em um passo — nada depende da conversa
anterior.

Repositório: `{{REPO_DIR}}`.

## Entrada

Opcional: um tipo de página (`decision`, `concept`, …) para listar as páginas
desse tipo, ou `full` para fatias maiores.

## Passos

1. **Localizar a wiki.** Se `wiki/SCHEMA.md` não existir, relate que ainda não
   há wiki e recomende o bootstrap/`@wiki-ingest` — só isso.
2. **Ler fatias, não arquivos.** Ler `SCHEMA.md` (só a seção de escopo),
   `INDEX.md`, `sources.md` e `lint-report.md` se existirem. **Não** ler o
   corpo das páginas — o snapshot sai do índice e dos registros.
3. **Montar o snapshot:**
   - **Escopo** — a frase de missão da wiki.
   - **Páginas** — contagem por tipo e as 5 mais recentes (do `INDEX.md` +
     datas do frontmatter quando barato).
   - **Fontes** — total registrado; os 3 ingests mais recentes com data.
   - **Frescor** — fontes reingeridas depois das páginas dependentes; páginas
     mais velhas que `stale_after_days`.
   - **Pendências abertas** — primeiras linhas do `lint-report.md` por
     severidade (semântico > estrutural > mecânico), ou "nunca rodou lint".
4. **Recomendar exatamente uma ação.** Prioridade — a primeira que se aplicar:
   1. conflito não resolvido no lint → resolver (nomeie a página);
   2. nunca rodou lint, ou último lint mais velho que o ingest mais antigo
      desde então → `@wiki-lint`;
   3. nenhuma página → `@wiki-ingest` (sugira a fonte mais recente);
   4. algo entregue desde o último ingest → ingerir os artefatos;
   5. caso contrário → `@wiki-query <pergunta mais central do escopo>` para
      sondar cobertura.

## Guardrails

- **Não escreve nada, nunca.**
- Cabe em uma tela na chamada padrão; `full` pode triplicar as fatias mas
  nunca carrega corpo de página.
- A recomendação nomeia comando concreto e argumento concreto — "considere
  manter a wiki" não é recomendação.
