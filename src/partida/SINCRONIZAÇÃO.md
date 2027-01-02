# Sincronização, pausa e retomada

[Voltar ao guia de partida](../../INSTRUÇÕES_PARTIDA.md)

A [sessão](../sessao/README.md) transporta mensagens. [partida.gd](partida.gd) decide se aceita a ação e qual motor deve recebê-la.

- **Identidade.** `token` combina sala e geração da partida. `epoch` acompanha a revisão recebida. `receive` verifica o host e a revisão. `accepts` verifica partida ativa, participante conectado e função. Use a identidade do remetente fornecida pelo transporte.
- **Combate.** Em [combate.gd](combate.gd), `snapshot` escreve e `display` lê os campos `SideField`, `SiteField`, `GroupField` e `SoldierField`. O protocolo 4 inclui a previsão dos próximos tipos nos quadros completos e parciais. Posição, destino e impacto são transmitidos em pixels (Vector2). A ordem inclui o ponto e o ID do alvo ou zero. O comando `split_order` acrescenta o ID do batalhão de origem e envia os IDs dos soldados escolhidos. Uma confirmação inclui o quadro atualizado e `split_applied`. O anfitrião rejeita pontos fora da arena e alvos inválidos. A sessão inclui a versão do protocolo na verificação de compatibilidade antes da entrada. Terreno aparece no quadro completo. Alvo é opcional. Reconstrua referências por `net_id` após ler as unidades.
- **Feudo.** Em [feudo.gd](feudo.gd), revise `valid`, `save` e `restore` juntos. Salve IDs das definições e copie os valores mutáveis. Inclua filas, reservas, pesquisas e contadores já creditados. Uma restauração não pode gerar um novo pagamento.
- **Pausa.** `state` atualiza o elenco e controla `running`. A retomada solicita quadro completo. `consume` aplica a restauração ao gerenciador quando cabível. Não avance relógios ou bots enquanto a partida estiver parada.
- **Ciclo do dia.** O campo `elapsed` do quadro de combate determina a fase para os dois mapas. O feudo recebe esse valor após aplicar o quadro, inclusive na retomada. O relógio salvo de produção do feudo continua independente.
- **Habilidades.** O protocolo 6 envia as duas distribuições do perfil ao entrar na sala. O anfitrião valida cada distribuição e mantém o elenco confirmado em uma reconexão. Os dois lados derivam dos níveis confirmados a vida máxima das tropas e dos portões. Estoques e vida atual continuam no quadro de combate. A assinatura do balanceamento inclui as árvores, as ligações entre ramos e o orçamento.
- **Pergaminhos.** O protocolo 7 inclui a carga por equipe, as áreas ativas por arena e o fim do congelamento de cada tropa nos quadros completos e parciais. O pedido `scroll` contém o tipo, o campo e o ponto em pixels. A função do remetente determina a autorização. A confirmação inclui o quadro atualizado e encerra a mira, inclusive quando o anfitrião é o Combatente.

Ao alterar o formato, verifique a compatibilidade dos dois lados. A assinatura do balanceamento cobre os dados do catálogo. Ela não substitui a validação do protocolo.

**Teste** em [integração](../../tests/integracao.gd), [projeção](../../tests/projecao.gd) e [quatro processos](../../tests/local.gd). Exercite quadro completo seguido de parcial sem alvo, ordem de rodada anterior, queda após envio e retomada sem duplicação.

**Decisão relacionada** — [Passos do host e cadência de envio](../../padroes/SEQUENCIAMENTO.md).
