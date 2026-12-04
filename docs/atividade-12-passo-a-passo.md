# Atividade 12 — passo a passo no WSL

Execute os comandos na raiz `~/ufla-devops-shop`. A branch nova é `atividade-12`, criada a partir do estado do Checkpoint 2. Não faça commit na `checkpoint-02`.

## 1. Criar a branch e trazer os arquivos

```bash
cd ~/ufla-devops-shop
git status --short
git switch checkpoint-02
git pull origin checkpoint-02
git switch -c atividade-12
```

Se `git status --short` mostrar arquivos seus, pare antes de trocar de branch e preserve-os com commit ou `git stash`; não use `git reset --hard`.

Baixe e extraia o bundle fornecido pelo link de entrega do assistente (ou use o endereço temporário que acompanha a entrega):

```bash
curl -fL 'URL_DO_BUNDLE' -o /tmp/atividade12-files.tar.gz
tar -xzf /tmp/atividade12-files.tar.gz -C .
```

Os arquivos entram na branch atual `atividade-12`. A instrumentação é aplicada com:

```bash
bash scripts/instrumentar-atividade12.sh
```

Ela adiciona métricas à API, atualiza o ServiceMonitor/alerta e aponta as duas Applications Argo CD para `atividade-12`. Os valores selados `values-staging.yaml` e `values-prod.yaml` não são reescritos.

## 2. Instalar Prometheus e Grafana no kind

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
helm upgrade --install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  -f monitoring/kube-prometheus-stack-values.yaml \
  --wait --timeout 10m
```

O Prometheus Operator precisa estar instalado antes de o Argo CD sincronizar `ServiceMonitor` e `PrometheusRule`. A branch de atividade deve estar no GitHub antes de apontar/sincronizar as Applications. Depois de commitar e fazer push conforme a seção 3:

```bash
kubectl apply -f argocd/applications/
```

Argo CD acompanha `atividade-12` e instala os objetos da aplicação nos namespaces existentes. Não instale a aplicação com `helm install` e não use `kubectl apply` nos manifests do chart.

## 3. Atualizar a imagem e enviar a branch

Depois que o script modificar a API, construa e publique a imagem com tag imutável. Use o SHA do commit que contém a alteração da aplicação:

```bash
git add app/principal.py requirements.txt charts/ufla-shop/templates charts/ufla-shop/dashboards charts/ufla-shop/values.yaml argocd/applications docs monitoring README.md README-atividade-12.md
git commit -m "feat: adiciona métricas RED, painel e alerta"
SHA=$(git rev-parse --short HEAD)
docker build -t ghcr.io/veronicarsfranca/ufla-shop:sha-$SHA .
docker push ghcr.io/veronicarsfranca/ufla-shop:sha-$SHA
```

Atualize somente a tag `image.tag` já existente nos dois arquivos values, mantendo intactos todos os valores de `sealedSecret`:

```bash
sed -i "s/^  tag:.*/  tag: sha-$SHA/" charts/ufla-shop/values-staging.yaml charts/ufla-shop/values-prod.yaml
git add charts/ufla-shop/values-staging.yaml charts/ufla-shop/values-prod.yaml
git commit -m "build: publica imagem instrumentada sha-$SHA"
git push -u origin atividade-12
```

Se seu token do GHCR já está configurado no Docker, não precisa fazer login novamente. Se o pacote do GHCR for privado, o cluster kind precisa conseguir baixá-lo; use a mesma configuração de pull secret que já funciona no Checkpoint 2.

## 4. Confirmar métricas e painel

Espere Argo CD sincronizar. Confirme só o essencial:

```bash
kubectl get applications -n argocd
kubectl get pods -n ufla-shop-prod
kubectl get servicemonitor,prometheusrule -n ufla-shop-prod
```

Abra Grafana e Prometheus por encaminhamento local, em terminais separados:

```bash
kubectl port-forward -n monitoring svc/kube-prometheus-stack-grafana 3000:80
```

```bash
kubectl port-forward -n monitoring svc/kube-prometheus-stack-prometheus 9090:9090
```

Grafana: `http://localhost:3000`, usuário `admin`, senha `atividade12-local`. Abra **Dashboards → UFLA Shop — Golden Signals**. Prometheus: `http://localhost:9090`; em **Status → Targets**, procure o alvo da API `ufla-shop-prod` como `UP`. No Metrics/Explore, `http_requests_total` deve conter rota e status; duração usa o histogram `http_request_duration_seconds`. As rotas usam template (por exemplo `/api/produtos/{id}`), nunca ID ou query string como label.

## 5. Simular o incidente e capturar evidência

Em um terceiro terminal, encaminhe o serviço da API:

```bash
kubectl port-forward -n ufla-shop-prod svc/api 8000:8000
```

Em outro terminal, envie falhas repetidamente por mais de seis minutos (o alerta avalia janela de 5 minutos e `for: 1m`):

```bash
for i in $(seq 1 80); do curl -s -o /dev/null -w '%{http_code}\n' http://localhost:8000/api/erro; sleep 5; done
```

Acompanhe Grafana e Prometheus em Alertmanager/Alerts. O alerta esperado é `UflaShopHigh5xxRate`, com `severity="warning"`; o painel mostra o percentual 5xx. Salve prints do alerta firing e do painel com horário visível. Para encerrar, interrompa o loop com `Ctrl+C`; a falha é uma rota de simulação e não exige alteração do cluster.

## 6. Postmortem e entrega

Preencha `docs/postmortem-atividade-12.md` com os horários e contagens realmente observados no Prometheus/Grafana. Não invente impacto, duração ou usuários afetados; use “não medido” quando necessário. Inclua os prints como `docs/evidencias/` e atualize os commits:

```bash
mkdir -p docs/evidencias
# salve/cop ie os prints nessa pasta pelo seu método habitual
git add docs/postmortem-atividade-12.md docs/evidencias
git commit -m "docs: registra postmortem e evidencias da atividade 12"
git push
```

O modelo já tem campos para timeline, impacto medido e ações com responsável e prazo.
