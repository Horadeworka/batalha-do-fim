# Sincronização, pausa e retomada

[Voltar ao guia de partida](../../INSTRUÇÕES_PARTIDA.md)

A [sessão](../sessao/README.md) transporta mensagens. [partida.gd](partida.gd) decide se aceita a ação e qual motor deve recebê-la.

- **Identidade.** `token` combina sala e geração da partida. `epoch` acompanha a revisão recebida. `receive` verifica o host e a revisão. `accepts` verifica partida ativa, participante conectado e função. Use a identidade do remetente fornecida pelo transporte.
- **Combate.** Em [combate.gd](combate.gd), `snapshot` escreve e `display` lê os campos `SideField`, `SiteField`, `GroupField` e `SoldierField`. O protocolo 3 transmite posição, destino e pontos de impacto em pixels (Vector2). A ordem inclui o ponto e o ID do alvo ou zero. O comando `split_order` acrescenta o ID do batalhão de origem e envia os IDs dos soldados escolhidos. Uma confirmação inclui o quadro atualizado e `split_applied`. O anfitrião rejeita pontos fora da arena e alvos inválidos. A sessão inclui a versão do protocolo na verificação de compatibilidade antes da entrada. Terreno aparece no quadro completo. Alvo é opcional. Reconstrua referências por `net_id` após ler as unidades.
- **Feudo.** Em [feudo.gd](feudo.gd), revise `valid`, `save` e `restore` juntos. Salve IDs das definições e copie os valores mutáveis. Inclua filas, reservas, pesquisas e contadores já creditados. Uma restauração não pode gerar um novo pagamento.
- **Pausa.** `state` atualiza o elenco e controla `running`. A retomada solicita quadro completo. `consume` aplica a restauração ao gerenciador quando cabível. Não avance relógios ou bots enquanto a partida estiver parada.

Ao alterar o formato, verifique a compatibilidade dos dois lados. A assinatura do balanceamento cobre os dados do catálogo. Ela não substitui a validação do protocolo.

**Teste** em [integração](../../tests/integracao.gd), [projeção](../../tests/projecao.gd) e [quatro processos](../../tests/local.gd). Exercite quadro completo seguido de parcial sem alvo, ordem de rodada anterior, queda após envio e retomada sem duplicação.

**Decisão relacionada** — [Passos do host e cadência de envio](../../padroes/SEQUENCIAMENTO.md).
