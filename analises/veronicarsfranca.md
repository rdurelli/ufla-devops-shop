# Autópsia: Cloudflare — 02/07/2019

**Autor:** Verônica Rodrigues (@veronicarsfranca)  
**Fonte primária:** [Relatório oficial da Cloudflare](https://blog.cloudflare.com/details-of-the-cloudflare-outage-on-july-2-2019)  
**Data de acesso:** 02/12/2026

## 1. O que aconteceu

Às 13h42 UTC, uma alteração nas regras do firewall da Cloudflare foi distribuída automaticamente.  
Uma expressão regular consumiu CPU em excesso e os servidores começaram a apresentar falhas.  
O primeiro alerta chegou três minutos depois; logo surgiram erros 502 e queda global de tráfego.  
A equipe identificou o WAF como causa e desativou o componente globalmente às 14h07.  
Às 14h09, tráfego e CPU voltaram ao esperado, cerca de 27 minutos após o início do incidente.

## 2. Qual das Três Vias falhou

**Via escolhida:** Feedback

O problema mais diretamente ligado ao incidente foi a ausência de feedback preventivo adequado sobre o custo de execução da regra. O relatório diz que a suíte de testes não conseguia detectar consumo excessivo de CPU. Assim, a alteração passou pelas verificações existentes sem revelar o risco de sobrecarga. Os alertas chegaram depois que a mudança já estava em produção e afetava o serviço. O próprio relatório aponta tanto a lacuna de testes quanto a demora do alerta de queda global de tráfego.

## 3. Quais métricas DORA teriam denunciado antes

O relatório permite observar aspectos das quatro métricas, mas não calcular todas com precisão. A frequência de mudanças era alta: foram tratadas 476 solicitações de alteração das regras gerenciadas do WAF em 60 dias. Isso não equivale necessariamente a 476 implantações em produção, portanto não dá para usar esse número como frequência DORA de deploy.

Para essa alteração específica, o relatório informa que o pull request foi integrado às 13h31 e a mudança foi implantada às 13h42. Isso sugere cerca de 11 minutos entre integração e produção, mas é um único caso, não uma medição representativa do lead time de todas as mudanças. O primeiro alerta chegou às 13h45, três minutos após a implantação. A recuperação do tráfego e da CPU ocorreu às 14h09: aproximadamente 24 minutos após o primeiro alerta, ou 27 minutos após a implantação. O WAF só foi reativado às 14h52, depois dos testes e da correção.

A taxa de falha em mudanças não pode ser calculada com os dados publicados: sabemos que esta alteração contribuiu para um incidente, mas não temos o total de implantações em produção que serviria de denominador. As métricas de frequência e lead time descrevem o ritmo de entrega; sozinhas, não teriam previsto o defeito. Para detectá-lo antes do impacto, seriam necessários testes de desempenho capazes de sinalizar consumo excessivo de CPU e rollout gradual com observação dos primeiros usuários.

## 4. Qual prática do semestre teria evitado — e em que semana

**Prática:** rollout gradual, com implantação inicial em um canário ou grupo pequeno antes da distribuição global.  
**Semana do roadmap:** Semana 10, associada a `kubectl` e `kind` no roteiro de ferramentas da Atividade 0.

A alteração foi distribuída globalmente em segundos, sem passar pelo rollout progressivo usado para outras versões de software da Cloudflare. Um rollout gradual teria exposto a regra primeiro a uma parcela limitada do tráfego. Se o consumo de CPU subisse ou os testes falhassem nesse grupo, a equipe poderia interromper a distribuição antes de afetar a rede inteira. O relatório informa que, após o incidente, a Cloudflare decidiu alterar o procedimento das regras para incluir implantações graduais.

## 5. A cultura do relatório: generativa ou patológica?

**Classificação:** generativa

**Trecho do relatório:** “Getting to a single root cause, while satisfying, may obscure the reality.”

O trecho indica que a análise não tenta encerrar a investigação culpando uma única pessoa. O relatório descreve várias condições que se combinaram: uma expressão regular custosa, a remoção de uma proteção contra uso excessivo de CPU, testes sem perfilamento de desempenho e um procedimento que permitia distribuir regras globalmente sem etapas graduais. Também apresenta medidas corretivas para testes, proteção de CPU e rollout. Isso sustenta uma classificação generativa: o documento trata o incidente como oportunidade de aprender e melhorar o sistema e os processos, em vez de atribuí-lo apenas a um erro individual.
