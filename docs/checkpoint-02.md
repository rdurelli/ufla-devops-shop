# Checkpoint 2 — GitOps com Helm e ArgoCD

O chart `charts/ufla-shop` renderiza Deployment, Service e SealedSecret. As Applications em `argocd/applications/` observam a branch `checkpoint-02`, usam values por ambiente e têm `automated`, `prune` e `selfHeal`. O único bootstrap fora do GitOps é instalar os controladores e registrar as duas Applications. A aplicação em si é implantada e corrigida pelo ArgoCD.

## Segredo

`bash scripts/seal-secrets.sh` gera um token aleatório em memória, cria um Secret temporário apenas no pipe e guarda nos values somente o ciphertext específico de cada namespace. Não use `kubectl get secret -o yaml` para adicionar Secret ao Git. Não commite o token original. Os valores selados exigem a chave pública do controller instalado no cluster e são criptografados com escopo estrito, vinculados ao nome `ufla-shop-secrets` e ao namespace de cada ambiente.

## Bootstrap do cluster

Instale o Argo CD no namespace `argocd` e o controller Sealed Secrets em `kube-system` uma única vez, conforme os comandos do roteiro. O Argo CD documenta a instalação pelo manifesto oficial stable e recomenda fixar versão em produção [1]. O projeto Sealed Secrets documenta a instalação Helm e o nome esperado pelo `kubeseal` [2].

No WSL, selecione o cluster kind da Atividade 9 e execute `bash scripts/bootstrap-checkpoint02.sh`; o script instala os dois controllers e o CLI `kubeseal`. Depois rode `bash scripts/seal-secrets.sh` e `helm lint charts/ufla-shop`. Isso grava ciphertexts diferentes em `values-staging.yaml` e `values-prod.yaml`; somente então faça commit e push da branch `checkpoint-02`.

Depois do push, registre as duas Applications uma única vez com `kubectl apply -f argocd/applications/`. Essa é a inicialização declarativa do ArgoCD; os Deployments, Services e Secrets dos ambientes são renderizados pelo chart e reconciliados por ArgoCD. Confira com `kubectl get applications.argoproj.io -n argocd`, `kubectl get pods -n ufla-shop-staging` e `kubectl get pods -n ufla-shop-prod`.

## Self-heal

Em um terminal, registre o horário e altere temporariamente as réplicas da produção com `kubectl scale deployment/api -n ufla-shop-prod --replicas=99`. Observe com `kubectl get deployment/api -n ufla-shop-prod -w`. O ArgoCD deve restaurar `.spec.replicas` ao valor 3 dos values-prod. A reconciliação pode levar até alguns minutos; registre os horários antes e depois e capture a saída. Encerre a observação com Ctrl+C após retornar a 3.

## Rollback por git revert

Faça um commit de demonstração que mude `replicaCount` de produção de 3 para 4 e espere a Application sincronizar. Em seguida execute `git revert --no-edit HEAD` e `git push`. O segundo commit restaura a versão anterior dos values; o ArgoCD deve reconciliar o Deployment de 4 para 3. Registre o hash dos commits, o log do revert e os horários/status da Application e do Deployment antes e depois.

## Diferenças entre ambientes

Staging usa uma réplica e requests/limits menores para validação com baixo consumo. Produção usa três réplicas e recursos maiores para manter capacidade e tolerar a perda de um pod. Imagem, Service ClusterIP e probes são iguais para que os ambientes executem o mesmo artefato; os ciphertexts diferem por serem estritamente vinculados a namespaces diferentes.

## Referências

[1]: https://argo-cd.readthedocs.io/en/stable/getting_started/ "Argo CD Getting Started"
[2]: https://github.com/bitnami-labs/sealed-secrets "Bitnami Sealed Secrets"
