---
title: "Triagem rápida de processo com CPU alta"
type: howto
host: desktop
sources: [S002]
updated: 2026-12-20
---

> Exemplo — apague esta página quando criar as suas. O formato (frontmatter,
> citação, cross-link) é o que vale; o conteúdo é ilustrativo e fictício.

# Triagem rápida de processo com CPU alta

Procedimento curto para decidir **qual** processo está gastando CPU e desde
quando, antes de matar qualquer coisa (S002).

## 1. Ver o consumo atual

```bash
ps -eo pid,ppid,pcpu,pmem,etime,comm --sort=-pcpu | head -15
```

Anote PID, `%CPU`, tempo de vida (`etime`) e o comando. Um `%CPU` alto com
`etime` curto pode ser trabalho real (compilação, backup); alto e estável por
horas pede investigação (S002).

## 2. Ver o que o processo está fazendo

```bash
# amostrar a pilha de threads e as syscalls mais frequentes
pid=<PID>
ls /proc/$pid/task | wc -l
cat /proc/$pid/wchan; echo
```

Se possível, `top -H -p $pid` mostra qual thread consome mais (S002).

## 3. Registrar a evidência

Antes de concluir, guarde o trecho de saída com data/hora numa fonte nova
(`S-id`) e cite-o na página. Conclusão sem número medido não entra na wiki
(S002).

## Relacionado

- [concept-exemplo](./concept-exemplo.md) — idempotência e por que repetir um
  comando de triagem não deve piorar o estado.
