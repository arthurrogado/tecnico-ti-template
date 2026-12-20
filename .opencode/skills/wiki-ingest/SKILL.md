---
name: wiki-ingest
description: "Ingere uma fonte (sessão, arquivo, URL ou artefato) na wiki versionada do repositório: registra S-id em sources.md, cria/atualiza páginas com citação, cross-links e atualiza INDEX.md. Use ao final de qualquer sessão que produziu diagnóstico, fix, gotcha, decisão ou número medido, ou quando o usuário pedir para registrar algo na wiki."
---

# Ingest na wiki

A **única** operação que escreve conhecimento na wiki. Lê uma fonte, extrai o
que vale a pena guardar e dobra isso nas páginas relacionadas — com citação em
toda afirmação, cross-links e limite de páginas por ingestão.

Repositório: `{{REPO_DIR}}`. Leia primeiro `{{REPO_DIR}}/wiki/SCHEMA.md` e
`{{REPO_DIR}}/AGENTS.md`; as regras do `SCHEMA.md` mandam mais que este texto.

## Entrada

O pedido do usuário nomeia a fonte: um caminho de arquivo, diretório, URL ou a
própria sessão (`sessão atual`, `chat-session`). Se vazio, use o que a sessão
produziu. Qualquer `key=value` no pedido (ex.: `max_pages_per_ingest=6`)
sobrescreve o default do `SCHEMA.md`.

## Passos

1. **Ler a configuração e a wiki.** Leia `wiki/SCHEMA.md` (escopo, hosts, tipos,
   caps). Caps default: 12 páginas por ingestão, 600 palavras por página,
   citação obrigatória.
2. **Registrar a fonte em `wiki/sources.md`.** Deduplicar por caminho/URL
   normalizado. Nova fonte → append do próximo `S-id` (`maior + 1`), tipo
   (`chat-session`, `file`, `url`, `feature-artifact`), data de hoje nas duas
   colunas de data e lista de páginas vazia. Fonte conhecida → atualizar só
   `Last ingested`.
3. **Extrair o que é durável.** Decisões e alternativas rejeitadas; limites,
   gotchas e restrições que vão morder de novo; conceitos e como o sistema
   funciona (quando a fonte prova); fatos externos verificados; números
   medidos com comando/versão. Ignorar status transitório ("testes falhando
   agora"), especulação e o que já está na página sem mudança. Resumir — nunca
   colar a fonte inteira.
4. **Escolher as páginas afetadas.** Ler `wiki/INDEX.md` (nunca a wiki inteira).
   Mapear cada item para página existente pelo tópico ou criar página nova com
   o tipo da tabela do `SCHEMA.md`. **No máximo `max_pages_per_ingest` páginas
   criadas/atualizadas por vez.** Se passar, ingerir as mais valiosas e listar
   o resto como próximo ingest sugerido.
5. **Atualizar as páginas.** Ler só as páginas afetadas. Mesclar no lugar
   certo; atualizar afirmações que a fonte tornou obsoletas.
   - Citar a fonte em toda afirmação nova ou alterada: `… (S007)`.
   - Se a fonte **contradiz** afirmação já citada, manter as duas sob
     `> ⚠ conflict: S002 diz X; S007 diz Y` — nunca sobrescrever calado.
   - Cross-link nos dois sentidos: linkar páginas novas a partir das existentes
     tocadas e de volta (página sem link de entrada é órfã).
   - Atualizar frontmatter: `updated` = hoje, `sources` inclui o `S-id`,
     `host` = host que coletou a evidência (da tabela do `SCHEMA.md`; não
     adivinhar).
   - Página passando de `page_max_words` → dividir e linkar as duas metades.
6. **Atualizar registro e índice.** Preencher `Pages touched` na linha da fonte
   em `sources.md`; adicionar/ajustar uma linha por página criada/renomeada em
   `wiki/INDEX.md`, na seção do tipo; remover o placeholder `_No pages yet_` se
   existir.
7. **Relatar.** Fonte e `S-id` (novo ou reingerido); páginas criadas e
   atualizadas com uma linha do que mudou; conflitos sinalizados; itens
   adiados pelo cap. Próximo passo: `@wiki-lint` se houve conflito, senão
   `@wiki-query <pergunta>` para testar o que a wiki sabe.

## Guardrails

- Fontes são imutáveis — nunca edite o arquivo/spec/URL ingerido.
- Respeite os caps de página e de palavras: dividir e adiar vence texto
  prolixo.
- Toda afirmação escrita leva citação; conflito fica visível, não resolvido por
  deleção.
- Não carregue todas as páginas "por contexto" — `INDEX.md` + as afetadas.
- Se nada durável saiu da sessão, diga isso explicitamente e não crie página.
