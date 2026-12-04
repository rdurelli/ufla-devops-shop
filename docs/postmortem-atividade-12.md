# Postmortem — incidente de observabilidade da ufla-shop

**Data/fuso:** [preencher] · **Ambiente:** [staging/prod] · **Responsável pelo registro:** Verônica Rodrigues da Silva França

## Resumo e impacto medido
[Descreva o que ocorreu em linguagem simples.] Entre **[início com fuso]** e **[fim com fuso]**, houve **[N] requisições** na janela analisada; **[N]** retornaram 5xx (**[X]%**). **[N usuários/pedidos afetados ou “não medido”]**. Fonte da medição: **[painel/query/período]**. Não estimar números que não foram observados.

## Linha do tempo
- **[HH:MM TZ]** Injeção da falha: [ação e ambiente].
- **[HH:MM TZ]** Alerta `UflaShopHigh5xxRate` disparou; painel mostrou [evidência observada].
- **[HH:MM TZ]** Diagnóstico/mitigação: [ação, commit ou comando seguro].
- **[HH:MM TZ]** Recuperação confirmada: [taxa, alerta resolvido e saúde].

## Causa e fatores contribuintes
[Causa técnica identificada; explique o que no sistema permitiu ou ampliou o impacto. Não atribua culpa a pessoas.]

## Ações de acompanhamento
- [ ] **[ação verificável]** — responsável: **[nome/função]** — prazo: **[AAAA-MM-DD]**.
- [ ] **[ação verificável]** — responsável: **[nome/função]** — prazo: **[AAAA-MM-DD]**.

## Evidências
[Links/nomes dos prints do Grafana e Alertmanager, query PromQL e commit de correção.]
