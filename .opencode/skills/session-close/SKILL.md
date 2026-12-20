---
name: session-close
description: "Fecha uma sessão: ingere na wiki o que for durável, confere git status/diff, faz commit Conventional e push (com pull --rebase de retry, nunca force) e devolve o hash. Use quando pedir 'fecha a sessão', 'commita e faz push', ou ao terminar uma tarefa que alterou arquivos rastreados."
---

# Fechar sessão

Fechamento padrão do repositório `{{REPO_DIR}}`. Contrato completo em
`{{REPO_DIR}}/AGENTS.md`.

## Passos

1. **Ingerir o que for durável.** Se a sessão produziu diagnóstico, fix,
   gotcha, decisão ou número medido, rode a skill `wiki-ingest` para registrar
   em `wiki/sources.md` + `wiki/pages/` + `wiki/INDEX.md`. Se nada durável
   saiu, diga isso explicitamente — não fabrique página.
2. **Conferir o escopo.** Em `{{REPO_DIR}}`:

   ```bash
   git status --short
   git diff
   ```

   Confirme que só os arquivos pretendidos mudaram e que nada sensível entrou
   (`.env`, chave, token, `tmp/`, `.venv/`, binário grande). Se algo suspeito
   aparecer, **pare e pergunte** em vez de commitar.
3. **Commit e push.** Use o caminho mais curto:

   ```bash
   scripts/git-sync.sh "docs(wiki): <resumo>"
   ```

   ou faça na mão: `git add -A`, commit Conventional em português
   (`docs(wiki): …`, `docs(specs): …`, `feat(…): …`, `fix(…): …`,
   `chore: …`), `git push`. Se a push for rejeitada, `git pull --rebase
   --autostash` e tente de novo uma vez. **Nunca** force-push nem reescreva
   histórico publicado. Sem commits vazios.
4. **Relatar.** O que mudou, arquivos tocados, hash do último commit
   (`git -C {{REPO_DIR}} log -1 --oneline`) e resultado do push (ou por que não
   houve push, ex.: não há remote configurado).

## Guardrails

- Não commite credenciais nem `*.env*` (exceto `*.env.example`).
- Se não houver remote, diga como configurar
  (`git remote add origin <url> && git push -u origin main`) em vez de inventar.
- Se o `git status` estiver limpo, responda que nada mudou — não crie commit.
