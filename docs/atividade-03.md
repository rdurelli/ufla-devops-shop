# Atividade 3 — Automatizar de verdade

**Autora:** Veronica Rodrigues da Silva França (`@veronicarsfranca`)

## (a) Como executar em uma máquina Linux limpa

No WSL2, confirmei que o PID 1 é `systemd`. Instalei as dependências com `sudo apt install -y python3-venv postgresql redis-server nginx openssl curl`, criei a role e o banco PostgreSQL `loja` e configurei as URLs em `/etc/ufla-shop.env`, protegido com permissão `0600`. Na raiz do repositório, executei `sudo bash scripts/deploy.sh`. O script instalou o código em `/opt/ufla-shop`, criou o ambiente virtual, instalou as dependências, instalou e habilitou as units systemd, gerou certificado autoassinado local e configurou o Nginx.

## (b) Evidência de recuperação do serviço

Comandos executados:

```bash
PID=$(systemctl show -p MainPID --value ufla-shop)
sudo kill -9 "$PID"
sleep 5
systemctl status ufla-shop --no-pager
```

Saída observada após a recuperação:

```text
Active: active (running) since Wed 2026-12-02 22:37:37 -03
Main PID: 6208 (uvicorn)
ufla-shop.service: Scheduled restart job, restart counter is at 1.
Started ufla-shop.service - API ufla-devops-shop.
Uvicorn running on http://127.0.0.1:8000
```

## (c) Evidências HTTP e HTTPS

```text
$ curl -kI https://localhost
HTTP/1.1 200 OK
Server: nginx/1.24.0 (Ubuntu)

$ curl -I http://localhost
HTTP/1.1 301 Moved Permanently
Server: nginx/1.24.0 (Ubuntu)
Location: https://localhost/
```

O teste HTTPS usa um certificado autoassinado local, por isso foi executado com `-k`. O teste HTTP confirma o redirecionamento para HTTPS.

## (d) Evidência dos backups

Executei o serviço de backup três vezes, aguardando a mudança de minuto entre cada execução. A listagem mostrou três dumps distintos:

```text
$ ls -la /var/backups/ufla-shop
total 20
drwxr-xr-x 2 root root 4096 Dec  2 22:42 .
drwxr-xr-x 3 root root 4096 Dec  2 22:40 ..
-rw-r--r-- 1 root root 1590 Dec  2 22:40 loja-2026-12-02-2240.sql.gz
-rw-r--r-- 1 root root 1590 Dec  2 22:41 loja-2026-12-02-2241.sql.gz
-rw-r--r-- 1 root root 1589 Dec  2 22:42 loja-2026-12-02-2242.sql.gz
```

## (e) Evidência de idempotência

Executei o deploy mais de uma vez. Tanto a execução inicial quanto uma execução posterior terminaram com `/ready` respondendo `200` e banco e cache em estado `ok`.

```text
{"status":"ok","banco":"ok","cache":"ok"}
Deploy concluído; /ready respondeu com sucesso.
```

A execução posterior também mostrou as mesmas linhas finais:

```text
{"status":"ok","banco":"ok","cache":"ok"}
Deploy concluído; /ready respondeu com sucesso.
```

## Timer diário

O timer apareceu na listagem do systemd e está agendado para as 03:00:

```text
NEXT                            LEFT        LAST PASSED UNIT                   ACTIVATES
Thu 2026-12-03 03:00:00 -03     4h 20min    -    -      ufla-shop-backup.timer ufla-shop-backup.service
1 timers listed.
```
