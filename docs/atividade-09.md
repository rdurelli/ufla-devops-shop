# Atividade 9 — O primeiro cluster

**Aluna:** Veronica Rodrigues da Silva França (@veronicarsfranca)

## Cluster e implantação

O cluster kind foi criado com um nó control-plane e dois workers. `kubectl get nodes` mostrou os três nós `Ready`, na versão Kubernetes `v1.37.0`.

A loja foi implantada pelo Deployment `ufla-shop`, com imagem versionada `ghcr.io/veronicarsfranca/ufla-shop:1.0.0`, Service `ClusterIP` e três réplicas iniciais. As três réplicas ficaram `1/1 Running`.

## Reconciliação de pod

Às 23:34:30, foi apagado o pod `ufla-shop-66fd6b999f-6z9c8`. O Deployment criou o pod substituto `ufla-shop-66fd6b999f-b467t`, que ficou `1/1 Running` cerca de 9 segundos depois, no nó `atividade-09-worker`. Isso demonstra a reconciliação para o estado desejado.

## Escala

O Deployment foi escalado para seis réplicas. `kubectl rollout status deployment/ufla-shop` confirmou `successfully rolled out`. `kubectl get pods -o wide` mostrou as seis réplicas `1/1 Running`: três no nó `atividade-09-worker` e três no nó `atividade-09-worker2`.

## Rollout e rollback

Para demonstrar o rollout, a imagem local foi marcada com a tag de versão `1.0.1`, carregada no kind e aplicada ao Deployment. A tag `1.0.1` aponta para o mesmo conteúdo de imagem que `1.0.0`; foi usada para demonstrar a mudança de revisão sem reconstruir a aplicação. Em seguida, `kubectl rollout undo deployment/ufla-shop` concluiu com `deployment "ufla-shop" successfully rolled out`, e o Deployment foi reduzido de volta a três réplicas.

## Relatório de depuração

### 1. Imagem inexistente

**Falha provocada:** imagem `ghcr.io/veronicarsfranca/ufla-shop:nao-existe`.

**STATUS observado:** `ImagePullBackOff`; o `describe` mostrou o container como `Waiting`, com `Reason: ImagePullBackOff`.

**Comando que revelou a causa:** `kubectl describe pod ufla-shop-5d8f79f997-dsz6p`.

**Causa indicada nos eventos:** `Failed to pull image ...:nao-existe`; `not found` e `ErrImagePull`.

**Correção:** restaurada a imagem `ghcr.io/veronicarsfranca/ufla-shop:1.0.0`; o rollout concluiu.

### 2. Comando inválido

**Falha provocada:** foi definido o comando `/comando-que-nao-existe` no container.

**STATUS observado:** `CrashLoopBackOff`, com reinício do container.

**Comando que revelou a causa:** `kubectl describe pod ufla-shop-7d8d848f6b-4vzsq`.

**Causa indicada nos eventos:** erro OCI `exec: "/comando-que-nao-existe": stat /comando-que-nao-existe: no such file or directory`. A tentativa `kubectl logs deployment/ufla-shop --previous` escolheu um pod saudável e não encontrou logs anteriores; foi necessário usar o pod específico.

**Correção:** removido o comando inválido com `kubectl patch`; o rollout foi concluído com sucesso.

### 3. Seletor incompatível com os labels

**Falha provocada:** o label do template foi alterado para `app: diferente`, sem alterar o seletor `app: ufla-shop`.

**STATUS/erro observado:** o API server rejeitou a atualização: `The Deployment "ufla-shop" is invalid ... selector does not match template labels`.

**Comando que revelou a causa:** `kubectl patch deployment ufla-shop --type='merge' -p '{"spec":{"template":{"metadata":{"labels":{"app":"diferente"}}}}}'`.

**Correção:** reaplicado `kubectl apply -f k8s/deployment.yaml`; Deployment e Service permaneceram configurados corretamente e o rollout estava concluído.

## Conclusão

O Deployment substituiu automaticamente o pod removido, escalou para seis réplicas em dois workers e permitiu demonstrar rollout e rollback. O comando `kubectl describe pod` revelou as causas da falha de imagem e do comando. A validação do API server identificou a incompatibilidade entre seletor e labels. Após corrigir as configurações, os pods voltaram ao estado desejado.
