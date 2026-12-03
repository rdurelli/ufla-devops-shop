# Runbook — taxa de HTTP 5xx acima de 2%

## Alerta
`UflaShopHigh5xxRate` dispara quando a proporção de respostas 5xx excede 2% por cinco minutos de janela e permanece acima do limite por `for: 1m`. O alerta tem severidade `warning`.

## Diagnóstico
1. No Grafana, selecione o ambiente indicado no alerta e compare tráfego, taxa de erros, p95 de latência e CPU. Observe também a série de requisições por código HTTP.
2. Confirme o estado dos pods: `kubectl get pods -n ufla-shop-prod` (ou substitua por `ufla-shop-staging`) e examine eventos com `kubectl describe pod -n <namespace> <pod>`.
3. Consulte logs recentes: `kubectl logs -n <namespace> deploy/api --since=10m`.
4. Verifique o endpoint de métricas e a rota controlada de simulação: `kubectl port-forward -n <namespace> svc/api 8000:8000`; em outro terminal, `curl -i http://localhost:8000/metrics` ou `curl -i http://localhost:8000/api/erro`.

## Mitigação e recuperação
Se o erro começou após uma alteração, interrompa a injeção de falha e reverta o commit causador pela rotina GitOps (novo commit `git revert`, push na branch de entrega); não edite os recursos reconciliados com `kubectl`. Se houver falha de pod, corrija configuração/imagem no Git e aguarde Argo CD sincronizar. Confirme recuperação quando a taxa cair abaixo de 2%, o alerta resolver e os endpoints de saúde voltarem ao esperado.

## Evidências
Registre horário com fuso, ambiente, query/período observado, total de requisições e total/percentual de 5xx na janela, estado dos pods e commits envolvidos. Não coloque tokens nem dados sensíveis no relatório.
