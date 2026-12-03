# Atividade 4 — Containerizar a aplicação

**Autora:** Veronica Rodrigues da Silva França (`@veronicarsfranca`)

## Antes e depois do tamanho

Medi as imagens com:

```bash
docker build --target antes -t ufla-shop:antes .
docker build -t ufla-shop:1.0 .
docker images ufla-shop
```

```text
[COLE A SAÍDA REAL DE docker images ufla-shop]
```

A primeira versão usou `python:3.12-slim` com os requisitos e ficou com **[TAMANHO REAL]**. A versão final usa multi-stage e `python:3.12-alpine`; seu tamanho medido foi **[TAMANHO REAL]**, abaixo de 150 MB. O estágio intermediário instala as dependências e só transfere o runtime para a imagem final. Alpine e `.dockerignore`, junto com `COPY` apenas de `app/`, `static/` e `requirements.txt`, evitam carregar arquivos desnecessários.

## Verificações

```text
id -u dentro do container: [COLE A SAÍDA — precisa ser diferente de 0]
Health status: [COLE A SAÍDA — precisa ser healthy]
GET /health: [COLE A RESPOSTA — HTTP 200]
GET /api/produtos: [COLE A RESPOSTA — deve listar 12 produtos]
docker stop: [COLE O TEMPO — abaixo de 2 segundos]
```

## Por que o HEALTHCHECK consulta `/health` e não `/ready`?

`/health` verifica apenas se o processo da API está vivo, então o Docker pode detectar se o container precisa ser reiniciado. `/ready` depende do banco e do cache externos, que não fazem parte deste container autônomo; uma falha neles não significa que o processo da API morreu.
