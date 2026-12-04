
## Checkpoint 2 — GitOps com Helm e ArgoCD

A aplicação é empacotada no chart `charts/ufla-shop`; os recursos do app não são mantidos como manifests Kubernetes soltos. As Applications `ufla-shop-staging` e `ufla-shop-prod` observam a branch `checkpoint-02`, cada uma usando seu próprio arquivo de values, e habilitam sincronização automática, poda de recursos removidos e autocorreção de drift.

Staging usa uma réplica e limites menores (`100m` CPU / `128Mi` memória solicitados, até `500m` / `256Mi`) para validar alterações com baixo consumo. Produção usa três réplicas e recursos maiores (`250m` / `256Mi` solicitados, até `1` CPU / `512Mi`) para aumentar capacidade e tolerância à falha de um pod. Ambos usam a mesma imagem versionada `1.0.0`, o mesmo Service `ClusterIP` e probes de saúde; assim, a diferença entre ambientes é de capacidade, não de código.

O chart contém somente um recurso `SealedSecret`; os arquivos `values-staging.yaml` e `values-prod.yaml` guardam ciphertexts vinculados aos respectivos nomes e namespaces. O valor aleatório usado na demonstração não é gravado em texto claro no repositório.
