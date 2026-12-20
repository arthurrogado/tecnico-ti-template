---
name: wiki-lint
description: "Faz o health-check da wiki versionada: contradições, páginas órfãs, afirmações obsoletas, links quebrados, host inválido, drift de índice e citações faltando; corrige só o mecânico e grava wiki/lint-report.md. Use quando pedir 'lint da wiki', auditoria/revisão da wiki ou depois de um ingest com conflitos."
---

# Lint na wiki

A passada de manutenção que impede a wiki de apodrecer: contradições, órfãs,
afirmações obsoletas, lacunas de cobertura. Problemas **mecânicos** são
corrigidos automaticamente; problemas **semânticos** são **relatados com
sugestão de edição, nunca reescritos automaticamente**.

Repositório: `{{REPO_DIR}}`. Leia `{{REPO_DIR}}/wiki/SCHEMA.md`; as regras dele
mandam mais que este texto.

## Entrada

Escopo opcional: um nome de página (lint da página e vizinhas) ou o nome de um
check da lista (rodar só ele). Vazio = passada completa.

## Passos

1. **Localizar a wiki.** Se `wiki/SCHEMA.md` não existir, relate e pare. Ler
   `SCHEMA.md`, `INDEX.md`, `sources.md`; ler páginas conforme cada check pedir.
2. **Rodar os checks:**

   | Check | Encontra | Severidade |
   |---|---|---|
   | `index-drift` | página fora do `INDEX.md`; linha do índice apontando para arquivo inexistente | mecânico |
   | `host` | página sem `host` ou com valor fora da tabela `Hosts` | mecânico/relatado |
   | `links` | link relativo para página inexistente; citação de `S-id` desconhecido | mecânico |
   | `orphans` | página sem nenhum link de outra página (o INDEX não conta) | estrutural |
   | `contradictions` | marcador `> ⚠ conflict:` ainda aberto; páginas que compartilham fonte/link e afirmam coisas incompatíveis | semântico |
   | `stale` | página com `updated` mais velho que `stale_after_days`; página cuja fonte foi reingerida depois dela | semântico |
   | `citations` | afirmação sem `S-id`, quando `require_citations` é true | semântico |

   Limite o check de contradições: compare só páginas que compartilham um
   `S-id` ou um link — nunca todos os pares.
3. **Aplicar correções mecânicas.** Se `auto_fix` = `index-and-links`:
   - regenerar `INDEX.md` a partir do conteúdo real de `pages/` agrupado por
     `type`, uma linha por página;
   - reparar links cujo alvo foi renomeado (quando inequívoco) e remover links
     para páginas que não existem mais.
   Se `auto_fix` = `none`, listar como sugestão. **Nunca** auto-corrigir achado
   semântico — não reescreva prosa, não resolva conflito, não apague claim.
   `host` é sempre relatado, nunca preenchido por inferência.
4. **Gravar o relatório.** Sobrescrever `wiki/lint-report.md`:

   ```markdown
   # Wiki Lint Report — <data de hoje>

   | # | Check | Severity | Page | Finding | Suggested fix |
   |---|---|---|---|---|---|
   | 1 | contradictions | semantic | pagamentos-retries.md | S002 vs S007 sobre limite de retry | reingerir S002; manter a afirmação mais nova, remover o marcador |
   ```

   Uma linha por achado; passada limpa grava cabeçalho + "No findings.".
5. **Relatar.** Contagem por check, correções aplicadas vs. sugeridas; os dois
   ou três achados mais valiosos, texto igual ao da tabela; próxima ação única
   que limpa o achado mais severo.

## Guardrails

- Só correções mecânicas: `INDEX.md` e alvos de link. Prosa, claims, marcadores
  de conflito e histórico de `sources.md` nunca são modificados pelo lint.
- `lint-report.md` é o único arquivo que o lint pode sobrescrever por inteiro.
- Achados precisam ser verificáveis: toda linha nomeia a página e o trecho
  exato.
- Orçamento de contexto: leia página por check, não a wiki inteira de uma vez.
