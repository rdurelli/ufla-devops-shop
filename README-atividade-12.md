## Atividade 12 — observabilidade

A API expõe `/metrics` usando `prometheus-fastapi-instrumentator==8.1.0`. `http_requests_total` inclui método, rota FastAPI parametrizada e status HTTP exato; `http_request_duration_seconds` é um histogram de latência. Rotas não templated são ignoradas e `/metrics` é excluído da própria contagem, evitando IDs/query strings como labels.

O chart oferece `ServiceMonitor` por ambiente e `PrometheusRule` para taxa de respostas 5xx superior a 2%, sustentada por `for: 1m`, severidade `warning` e anotação com link para `docs/runbook-atividade-12.md`. O dashboard Grafana é provisionado no ambiente prod e mostra tráfego, erro 5xx, p95 e CPU, além de duas séries temporais (tráfego por rota/status e percentis de latência).

Instalação do stack, promoção GitOps, simulação e captura de evidências estão em `docs/atividade-12-passo-a-passo.md`. Não altere os valores selados de staging/prod ao atualizar tags de imagem.