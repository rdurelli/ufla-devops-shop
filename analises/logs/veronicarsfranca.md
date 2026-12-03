# Análise de access.log — Veronica Rodrigues da Silva França (@veronicarsfranca)

**Linhas analisadas:** 516866

## 1. Volume e falha

```bash
awk '{s=$9; total++; if(s~/^4/)x4++; if(s~/^5/)x5++} END{printf "total=%d\n4xx=%d (%.4f%%)\n5xx=%d (%.4f%%)\n",total,x4,100*x4/total,100*x5/total}' dados/access.log
```

Saída:

```text
total=516866
4xx=6162 (1.1922%)
5xx=11749 (2.2731%)
```

**Leitura:** O log contém 516.866 requisições. Houve 6.162 respostas 4xx e 11.749 respostas 5xx; juntas, representam aproximadamente 3,4653% do total. As falhas foram contadas pelo campo de status HTTP (`$9`), não pela ocorrência dos números em qualquer parte da linha.

## 2. Os 10 IPs mais frequentes

```bash
awk '{print $1}' dados/access.log | sort | uniq -c | sort -rn | head -10
```

Saída:

```text
  88400 203.0.113.47
   1788 192.0.2.245
   1772 192.0.2.171
   1771 192.0.2.81
   1771 192.0.2.225
   1771 192.0.2.16
   1767 192.0.2.138
   1762 192.0.2.222
   1757 192.0.2.45
   1753 192.0.2.166
```

Para investigar o IP mais frequente, conferi os caminhos, o user-agent, o status e a distribuição por hora:

```bash
awk '$1=="203.0.113.47"{print $7}' dados/access.log | sort | uniq -c | sort -rn | head -10
awk '$1=="203.0.113.47"{print $NF}' dados/access.log | sort | uniq -c | sort -rn
awk '$1=="203.0.113.47"{print $9}' dados/access.log | sort | uniq -c | sort -rn
awk '$1=="203.0.113.47"{print $4}' dados/access.log | cut -d: -f2 | sort | uniq -c | sort -k2n
```

Saída (resumida):

```text
22224 /api/busca?q=mochila
22161 /api/busca?q=tenis
22090 /api/busca?q=camiseta
21925 /api/busca?q=fone
88400 "curl/8.5.0"
81500 200
 6900 503
30940 22
57460 23
```

**Leitura:** `203.0.113.47` é um forte candidato a tráfego automatizado: fez 88.400 requisições em apenas duas horas, todas com `curl/8.5.0`, divididas entre apenas quatro consultas repetidas ao endpoint de busca. O volume e a concentração são muito superiores aos demais IPs, e 6.900 respostas foram 503; isso justifica investigar a origem e aplicar limitação de taxa, embora o log sozinho não prove intenção maliciosa.

## 3. O endpoint quebrado

```bash
awk '$9==500{print $7}' dados/access.log | sort | uniq -c | sort -rn | head -10
awk '$7=="/api/relatorio/gerar"{total++; if($9==500)erros++} END{printf "total=%d\n500=%d\npercentual=%.2f%%\n",total,erros,100*erros/total}' dados/access.log
```

Saída:

```text
3620 /api/relatorio/gerar
 228 /
 167 /api/produtos
 160 /produtos
 150 /produtos/detalhe
 117 /static/app.css
 105 /static/app.js
  92 /api/carrinho
  63 /api/busca
  44 /favicon.ico

total=10400
500=3620
percentual=34.81%
```

**Leitura:** `/api/relatorio/gerar` é o caminho com mais erros 500: 3.620 ocorrências. Ele não falha sempre, mas a taxa de erro é alta: 34,81% das 10.400 requisições a esse endpoint terminaram em 500, indicando falha intermitente e concentrada que merece investigação prioritária.

## 4. A hora do pico

```bash
awk '{print $4}' dados/access.log | cut -d: -f2 | sort | uniq -c | sort -k2n
```

Saída:

```text
   3262 00
   1967 01
   1810 02
   1471 03
   1498 04
   1844 05
   3904 06
   9759 07
  19519 08
  27621 09
  30869 10
  32526 11
  31895 12
  29952 13
  31225 14
  32529 15
  30886 16
  28575 17
  25996 18
  22807 19
  18860 20
  15577 21
  43979 22
  68535 23
```

**Leitura:** O pico ocorreu às 23h, com 68.535 requisições, seguido das 22h, com 43.979. O tráfego cresce fortemente no fim do dia; a investigação do IP `203.0.113.47`, concentrado justamente nas horas 22 e 23, é importante para entender parte desse pico.

## 5. Tentativas de acesso a caminhos sensíveis

Considerei caminhos `/admin` e subcaminhos, `/.env`, `/.git` e subcaminhos, `/wp-login` e `/phpmyadmin` e subcaminhos. Este pipeline agrupa as ocorrências por IP, caminho e status:

```bash
awk '$7 ~ /^\/admin(\/|\?|$)/ || $7 ~ /(^|\/)\.env([/?]|$)/ || $7 ~ /(^|\/)\.git([/?]|$)/ || $7 ~ /^\/wp-login(\.php)?([/?]|$)/ || $7 ~ /^\/phpmyadmin([/?]|$)/ {print $1, $7, $9}' dados/access.log | sort | uniq -c | sort -rn
```

Saída:

```text
209 198.51.100.9 /admin/login 404
197 198.51.100.9 /wp-login.php 404
187 198.51.100.23 /.env 404
183 198.51.100.23 /.git/config 404
173 198.51.100.9 /.git/config 404
173 198.51.100.23 /admin/login 404
171 198.51.100.23 /wp-login.php 404
162 198.51.100.9 /admin 404
162 198.51.100.23 /phpmyadmin/index.php 404
156 198.51.100.9 /phpmyadmin/index.php 404
156 198.51.100.9 /.env 404
151 198.51.100.23 /admin 404
```

```bash
awk '$7 ~ /^\/admin(\/|\?|$)/ || $7 ~ /(^|\/)\.env([/?]|$)/ || $7 ~ /(^|\/)\.git([/?]|$)/ || $7 ~ /^\/wp-login(\.php)?([/?]|$)/ || $7 ~ /^\/phpmyadmin([/?]|$)/ {print $7, $9}' dados/access.log | wc -l
awk '$7 ~ /^\/admin(\/|\?|$)/ || $7 ~ /(^|\/)\.env([/?]|$)/ || $7 ~ /(^|\/)\.git([/?]|$)/ || $7 ~ /^\/wp-login(\.php)?([/?]|$)/ || $7 ~ /^\/phpmyadmin([/?]|$)/ {print $1}' dados/access.log | sort -u | wc -l
awk '$7 ~ /^\/admin(\/|\?|$)/ || $7 ~ /(^|\/)\.env([/?]|$)/ || $7 ~ /(^|\/)\.git([/?]|$)/ || $7 ~ /^\/wp-login(\.php)?([/?]|$)/ || $7 ~ /^\/phpmyadmin([/?]|$)/ {print $9}' dados/access.log | sort | uniq -c | sort -rn
```

Saída:

```text
2080
2
2080 404
```

**Leitura:** Foram 2.080 tentativas vindas de dois IPs distintos (`198.51.100.9` e `198.51.100.23`). Todas receberam 404, portanto o log indica que esses caminhos não foram encontrados pelo servidor; ainda assim, a repetição de sondagens a arquivos e painéis sensíveis deve ser monitorada.

## Conclusão: minha primeira ação como operador de plantão

Minha primeira ação seria avisar a equipe responsável pela aplicação e investigar imediatamente `/api/relatorio/gerar`, pois 34,81% de suas requisições terminaram em erro 500. Em paralelo, aplicaria temporariamente uma limitação de taxa ao IP `203.0.113.47` — preservando a possibilidade de reversão após confirmar se é um teste legítimo — porque ele gerou 88.400 requisições em duas horas, coincidindo com o pico de tráfego e com 6.900 respostas 503. As tentativas contra caminhos sensíveis receberam 404, então eu as manteria sob monitoramento enquanto priorizo a disponibilidade do serviço.
