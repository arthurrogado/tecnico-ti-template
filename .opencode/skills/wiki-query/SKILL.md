---
name: wiki-query
description: "Responde uma pergunta somente a partir das páginas da wiki versionada, citando página e S-id, e declara lacunas de cobertura. Use antes de diagnosticar qualquer problema (a pergunta é 'isso já foi processado?') e quando o usuário pedir 'o que já sabemos sobre X'."
---

# Query na wiki

Responder uma pergunta **com as páginas da wiki, com citações** — ou dizer
claramente que a wiki ainda não sabe e o que ingerir para fechar a lacuna. É
também como se testa a wiki: resposta que as páginas não sustentam é lacuna de
cobertura, não convite para improvisar.

Repositório: `{{REPO_DIR}}`. Leia `{{REPO_DIR}}/wiki/SCHEMA.md` primeiro; as
regras dele mandam mais que este texto.

## Entrada

O pedido é a pergunta. Se vazio, entregue um panorama de uma tela do que a wiki
sabe (escopo, contagem por tipo, páginas notáveis) e pare.

## Passos

1. **Localizar a wiki.** Se `wiki/SCHEMA.md` não existir, relate que não há
   wiki e recomende o bootstrap/`@wiki-ingest`; não responda de conhecimento
   geral.
2. **Selecionar páginas.** Ler `wiki/INDEX.md` e escolher as mais relevantes —
   no máximo 8 (`query_pages_slice` do `SCHEMA.md`). Prefira o tipo que casa
   com a pergunta ("por que decidimos…" → `decision`; "como X funciona" →
   `component`/`concept`; "como fazer…" → `howto`). Se a pergunta for
   específica de host, filtre pelo `host` do frontmatter; se a resposta muda
   entre hosts e a pergunta não nomeia um, diga isso em vez de misturar.
3. **Responder com citação.** Ler só as páginas selecionadas. Cada afirmação
   que sustenta a resposta nomeia a página e carrega os `S-id` dela:
   *…retries são idempotentes pela chave
   ([idempotency-keys](wiki/pages/idempotency-keys.md), S003)*.
   - Conteúdo em conflito (`> ⚠ conflict:`) é mostrado como conflito, com os
     dois lados e suas fontes — nunca escolha um vencedor calado.
   - Listar no fim as páginas usadas.
4. **Dizer a cobertura com honestidade.** Terminar com uma de:
   - **Covered** — as páginas sustentam a resposta inteira.
   - **Partial** — diga exatamente qual parte não tem suporte e qual ingest
     concreto fecharia a lacuna (`@wiki-ingest <fonte provável>`).
   - **Uncovered** — a wiki não tem nada; diga isso e aponte onde a resposta
     provavelmente mora (arquivo, `research.md`, URL) como alvo de ingest.
5. **Se veio de diagnóstico:** só depois de responder da wiki, investigue o
   problema no sistema real. Se a página existente contradizer o que foi
   medido, abra `> ⚠ conflict:` em vez de sobrescrever, e registre o novo
   achado via `@wiki-ingest`.

## Guardrails

- **Somente leitura.** Esta skill não escreve nada — página, índice ou registro.
- Responda só com páginas da wiki. Conhecimento geral pode ser usado para
  *formular* a resposta, nunca para *fornecer* fatos que as páginas não têm.
- Se as páginas discordam, relate a discordância; resolver é do `@wiki-lint` e
  do usuário.
- Respeite o limite de páginas: resposta focada de 5 páginas vence vaga de 50.
