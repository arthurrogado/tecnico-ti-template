# 000 — Bootstrap do repositório

> Spec de **exemplo** para mostrar o formato. Não é obrigatória e não depende de
> nenhuma ferramenta: apague ou substitua quando tiver uma feature de verdade.
> `@spec`/Speckit é opcional — quem quiser instala à parte.

## Problema

Depois de clonar ou baixar o template, o repositório ainda tem placeholders
(`{{AGENT}}`, `{{REPO}}`, `{{REPO_DIR}}`, `{{PROJECTS_DIR}}`), o agente global
não está instalado por symlink, o diretório de projetos do usuário pode não
existir e uma cópia em zip não é repositório git.

## Objetivo

Um comando idempotente, `./scripts/bootstrap.sh`, que deixa a pasta pronta para
uso numa máquina nova, sem sobrescrever trabalho existente e sem digitar nome
de máquina/usuário em nenhum arquivo versionado.

## Requisitos

1. Resolver nome do repo, nome do agente, diretório de projetos e caminho do
   repo (argumentos, `configs/paths.json` se existir, prompt se interativo,
   senão defaults).
2. Substituir os placeholders em todo o conteúdo textual rastreado e renomear
   o arquivo do agente em `.opencode/agents/`.
3. Gravar `configs/paths.json` local (ignorado pelo git) e criar o diretório de
   projetos.
4. Instalar skills e agente global via `scripts/skills-sync.sh` (OpenCode e
   Copilot; `--with-claude` inclui Claude).
5. Validar `git` e `python3`; reportar ferramentas opcionais ausentes sem
   falhar.
6. Se não houver repositório git, rodar `git init -b main`.
7. Ser idempotente: rodar duas vezes não muda nada além de reafirmar a
   configuração; suportar `--dry-run`.
8. Poder renomear depois com `./scripts/rename.sh --name novo-nome`.

## Fora de escopo

- Instalar o OpenCode ou modelos.
- Criar repositório/remote no GitHub.
- Trazer dados de negócio, skills pessoais ou dependência de Speckit.

## Aceite

- Clone limpo com `HOME=/tmp/fake` rodando
  `scripts/bootstrap.sh --name segundo-cerebro --projects-dir ~/Projetos`
  deixa zero placeholders no conteúdo, agente `segundo-cerebro.md`, symlinks
  corretos em `~/.config/opencode/`, `configs/paths.json` gravado, `git status`
  sem arquivos ignorados indesejados.
- `scripts/check-generico.sh` passa.
- Rodar o bootstrap de novo diz que está tudo atualizado e não quebra symlinks.
