## Atividade 13 — Terraform local

A stack local é declarada em `terraform/`: uma rede e um volume Docker, além dos containers da API, PostgreSQL e Redis. O módulo `terraform/modules/container` é reutilizado para os três containers. Variáveis validam ambiente, portas, tag de imagem e tamanho mínimo da senha. Outputs mostram URLs locais da API, health check, PostgreSQL e Redis.

A senha do PostgreSQL vem de `TF_VAR_db_password`, digitada localmente sem eco ou injetada pelo gerenciador de segredos do ambiente de execução. Não existe senha real no código. A senha sensível pode constar no state Terraform local; por isso o `.gitignore` exclui `*.tfstate`, `*.tfvars` e `.terraform/`, e nenhum desses arquivos deve ser versionado. O workflow do PR usa valor fictício descartável, faz apenas plan e publica o resultado como comentário.

O roteiro de execução, CI e evidência de destruição/recriação está em `docs/atividade-13.md`.