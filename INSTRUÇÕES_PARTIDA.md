# Partida · Integração e autoridade

[Árvore de instruções](AGENTE_FULL.md) · [Requisitos](src/Estrutura/README.md) · [Testes](tests/README.md)

[partida.gd](src/partida/partida.gd) coordena os motores após a formação da sala. O host executa o combate e arbitra as ordens. O gerenciador humano simula o próprio feudo e envia seu estado. O host também executa os feudos controlados por bots.

| Funcionalidade | Guia de trabalho | Contrato a preservar |
| --- | --- | --- |
| Reforços, recompensas e estado econômico | [Adaptadores](src/partida/README.md) | Contadores acumulados por equipe e aplicação da diferença. |
| Mensagens, pausa, recuperação e projeções | [Sincronização](src/partida/SINCRONIZAÇÃO.md) | Conferir origem, partida e revisão. |
| Decisões de jogadores artificiais | [Bots](src/partida/BOTS.md) | Mesma validação das ações humanas. |
| Descoberta, entrada, assentos e início | [Sessão e sala](src/sessao/README.md) | O host confirma a composição e a transição. |
| Alternância entre motores e relatório aliado | [Interface comum](src/ui/README.md) | Separar qual tela está visível de quem pode agir. |
| Regras e dados compartilhados | [Combate](INSTRUÇÕES_COMBATE.md), [Gerenciamento](INSTRUÇÕES_GERENCIAMENTO.md) e [balanceamento](src/balanceamento/README.md) | O motor responsável calcula o efeito. |

## Decisões de arquitetura

- Use [design de ações](padroes/DESIGN.md) para separar solicitações, confirmações e transições de fase. Ao receber uma ação, confira a autoridade antes de executar a regra.
- Leia [sequenciamento](padroes/SEQUENCIAMENTO.md) antes de mudar a frequência dos pacotes. O relógio de rede e o passo da simulação têm responsabilidades diferentes.
- O guia de [desacoplamento](padroes/DESACOPLAMENTO.md) distingue o histórico curto de golpes dos dados que precisam sobreviver à reconexão. Teste a entrega repetida antes de alterar contadores.

## Aplicação e testes

**Exemplo de mudança.** Ao incluir uma recompensa, defina quem a gera, como chega à equipe e como o destinatário sabe o que já recebeu. Teste repetição do pacote e reconexão após o crédito. Evite que o adaptador calcule novamente o prêmio.

Comece com `integracao.gd` e `projecao.gd` em `tests/`. Para transporte ou autoridade, rode também `local.gd` e `bots_lan.gd`. Registre se houve processos locais ou máquinas distintas.
