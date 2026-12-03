# Atividade 5 — A stack completa

**Autora:** Veronica Rodrigues da Silva França (`@veronicarsfranca`)

## Stack e resposta HTTP

```text
$ docker compose ps
NAME                       IMAGE                                      COMMAND                  SERVICE   CREATED          STATUS                    PORTS
ufla-devops-shop-api-1     ghcr.io/veronicarsfranca/ufla-shop:1.0.0   "uvicorn app:api --h…"   api       39 seconds ago   Up 32 seconds (healthy)   8000/tcp
ufla-devops-shop-banco-1   postgres:16-alpine                         "docker-entrypoint.s…"   banco     39 seconds ago   Up 38 seconds (healthy)   5432/tcp
ufla-devops-shop-cache-1   redis:7-alpine                             "docker-entrypoint.s…"   cache     39 seconds ago   Up 38 seconds (healthy)   6379/tcp
ufla-devops-shop-nginx-1   nginx:1.27-alpine                          "/docker-entrypoint.…"   nginx     39 seconds ago   Up 23 seconds             0.0.0.0:80->80/tcp, [::]:80->80/tcp

$ curl -I http://localhost
HTTP/1.1 200 OK
Server: nginx/1.27.5
Content-Type: application/octet-stream
Content-Length: 0
```

A porta publicada pela stack é a 80 do Nginx; API, PostgreSQL e Redis permanecem apenas na rede interna do Compose.

## Persistência após recriar os containers

Criei o produto de prova, executei `docker compose down` sem `-v`, subi novamente com `docker compose up -d --wait` e confirmei que a busca ainda encontra o produto:

```text
$ curl -s -X POST http://localhost/api/produtos -H 'Content-Type: application/json' -d '{"nome":"Prova de persistencia","preco":9.9,"estoque":1}'
{"id":13,"nome":"Prova de persistencia","descricao":"","preco":9.9,"estoque":1,"criado_em":"2026-12-03T02:09:21.141091+00:00"}

$ docker compose down
✔ Container ufla-devops-shop-nginx-1 Removed
✔ Container ufla-devops-shop-api-1 Removed
✔ Container ufla-devops-shop-cache-1 Removed
✔ Container ufla-devops-shop-banco-1 Removed
✔ Network ufla-devops-shop_default Removed

$ docker compose up -d --wait
✔ Container ufla-devops-shop-banco-1 Healthy
✔ Container ufla-devops-shop-cache-1 Healthy
✔ Container ufla-devops-shop-api-1 Healthy
✔ Container ufla-devops-shop-nginx-1 Healthy

$ curl -s 'http://localhost/api/busca?q=persistencia'
{"termo":"persistencia","total":1,"resultados":[{"id":13,"nome":"Prova de persistencia","descricao":"","preco":9.9,"estoque":1,"criado_em":"2026-12-03T02:09:21.141091+00:00"}]}
```

## Imagem publicada

`ghcr.io/veronicarsfranca/ufla-shop:1.0.0`

## Ordem de inicialização

`depends_on` sozinho ordena a criação e o início dos containers, mas não espera o serviço aceitar conexões. `condition: service_healthy` aguarda o healthcheck do PostgreSQL e do Redis antes de iniciar a API, evitando que ela tente conectar enquanto o banco ou o cache ainda estão inicializando.
