---
title: "Idempotência em automações"
type: concept
host: desktop
sources: [S001]
updated: 2026-12-20
---

> Exemplo — apague esta página quando criar as suas. O formato (frontmatter,
> citação, cross-link) é o que vale; o conteúdo é ilustrativo e fictício.

# Idempotência em automações

**Idempotência** é a propriedade de uma operação poder rodar duas ou mais vezes
e produzir o mesmo estado final que rodaria uma vez (S001).

## Por que importa na prática

Automações repetem: um `retry` de rede, um cron que dispara duas vezes, um
agente que reexecuta o passo depois de um timeout. Sem idempotência, o efeito
se multiplica — dois e-mails, dois pagamentos, duas linhas no banco (S001).

O jeito comum é deslocar a garantia para uma **chave estável**: o chamador
manda um identificador que representa *a ação*, não *a tentativa*; a operação
guarda as chaves já processadas e devolve o mesmo resultado se a chave repetir
(S001).

## Quando é fácil e quando dói

- Fácil: operações que só escrevem um estado calculado ("o último valor
  vence") ou que são naturalmente sobrescritas (S001).
- Difícil: efeitos externos irreversíveis — fila, e-mail, cobrança. Aí a chave
  precisa ser registrada **antes** do efeito e consultada **depois**, com
  cuidado para o caso "registrou mas caiu no meio" (S001).

## Relacionado

- [howto-exemplo](./howto-exemplo.md) — um exemplo de procedimento com os
  mesmos cuidados de evidência: medir antes de concluir.
