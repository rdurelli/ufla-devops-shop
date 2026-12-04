# Atividade 13 — provisionar a stack local com Terraform

## 1. Criar a branch e obter os arquivos

No WSL, entre no repositório. Como você pode estar na branch da Atividade 12, guarde qualquer alteração local antes de trocar para `main`; o `stash` não apaga seus arquivos:

```bash
cd ~/ufla-devops-shop
git stash push -u -m "atividade-12 antes da atividade-13"
git switch main
git pull origin main
git switch -c atividade-13
```

Baixe e extraia o bundle na raiz do repositório e atualize o README:

```bash
curl -fL 'https://8765-i7o97jnwnh4x5aqgldhdo-c3922466.us5.manus.computer/atividade13-files.tar.gz' -o /tmp/atividade13-files.tar.gz
tar -xzf /tmp/atividade13-files.tar.gz -C .
bash scripts/preparar-atividade13.sh
```

## 2. Commitar e abrir o Pull Request

```bash
git add .github/workflows/terraform.yml terraform docs/atividade-13.md README.md README-atividade-13.md scripts/preparar-atividade13.sh
git commit -m "feat: provisiona stack local com terraform"
git push -u origin atividade-13
```

No GitHub, abra um PR de `atividade-13` para `main`. O workflow executa `fmt-check`, `validate` e `plan`, e publica/atualiza o plano em um comentário do PR. O CI usa uma senha fictícia apenas no plan; não executa apply.

## 3. Aplicar a stack no WSL

Confirme que Docker Desktop está aberto e que `docker ps` funciona no WSL. Digite uma senha local com no mínimo 12 caracteres; ela fica apenas na variável de ambiente da sessão, não em arquivo do projeto:

```bash
cd ~/ufla-devops-shop/terraform
read -rsp "Senha local do PostgreSQL (mínimo 12 caracteres): " TF_VAR_db_password; echo
export TF_VAR_db_password
terraform init
terraform fmt -recursive
terraform validate
terraform plan
terraform apply -auto-approve
```

A configuração cria a rede Docker, o volume persistente e os containers da API, PostgreSQL e Redis. O módulo `modules/container` é reutilizado para os três. Outputs indicam a API em `http://localhost:8080`, PostgreSQL em `localhost:5433` e Redis em `localhost:6380`.

## 4. Capturar a recriação do zero

Mantenha essa mesma janela WSL aberta para preservar a variável `TF_VAR_db_password`. Destrua e recrie os recursos, guardando os logs no repositório:

```bash
mkdir -p ../docs/evidencias
terraform destroy -auto-approve 2>&1 | tee ../docs/evidencias/terraform-destroy.log
terraform apply -auto-approve 2>&1 | tee ../docs/evidencias/terraform-apply.log
curl -sf http://localhost:8080/health | tee ../docs/evidencias/health.json
echo "recriado do zero" | tee -a ../docs/evidencias/health.json
```

O `destroy` também apaga o volume e os dados locais do PostgreSQL; isso é esperado para a prova. Não rode se precisar preservar esses dados.

Volte à raiz do repositório, salve as evidências e envie:

```bash
cd ~/ufla-devops-shop
git add docs/evidencias
git commit -m "docs: registra prova de recriacao terraform"
git push
```

## 5. Segredos e state

A senha real vem da variável de ambiente `TF_VAR_db_password`, digitada localmente sem eco. Ela não aparece em `.tf`, `.tfvars`, workflow ou README. O workflow do PR usa apenas um valor de demonstração descartável para gerar o plano. Terraform pode gravar a senha no state local; o `.gitignore` já exclui `*.tfstate`, `*.tfvars` e `.terraform/`. Não adicione esses arquivos ao Git nem compartilhe o state. `sensitive = true` oculta a senha na saída normal, mas não remove o valor do state local.

## Referências

A configuração usa o provider [kreuzwerker/docker](https://registry.terraform.io/providers/kreuzwerker/docker/latest/docs/resources/container). Leia também a orientação da HashiCorp sobre [dados sensíveis e state](https://developer.hashicorp.com/terraform/language/manage-sensitive-data) e a documentação da [aplicação e suas variáveis](https://github.com/rdurelli/ufla-devops-shop/blob/main/docs/aplicacao.md).