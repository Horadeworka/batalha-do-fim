# HUD e comandos do combate

[Voltar ao guia de combate](../../../INSTRUÇÕES_COMBATE.md)

[canvas.gd](canvas.gd) fornece elementos de desenho. [reino.gd](reino.gd) desenha locais, [campos.gd](campos.gd) mostra a lista, [marcadores.gd](marcadores.gd) resume grupos e [tactics.gd](tactics.gd) apresenta o campo tático. Centralize o encaminhamento de comandos em [combate.gd](../combate.gd).

### Montagem de batalhão

A aba **Recrutar** contém a reserva e o rascunho. Trocar de aba conserva a composição. As ações de envio nas outras abas usam o batalhão ou a seleção tática ativos.

1. [batalhao.gd](batalhao.gd) compartilha os retângulos de desenho e clique. A reserva mostra a disponibilidade após o rascunho. Reutilize a textura cinza quando zerada.
2. O clique esquerdo adiciona uma unidade. Segurar o botão sobre a mesma classe acelera as adições até atingir o estoque ou a capacidade. Soltar o botão, sair da célula ou pausar o combate encerra a repetição. O clique direito remove. Clicar em um membro remove a ocorrência escolhida. `selected` preserva a ordem visual e `draft` registra totais por classe. Após preencher um perfil, reconstrua a lista.
3. A reserva e a seleção ficam sempre à direita, mesmo sem rascunho e após um envio. Adicionar tropas, limpar e confirmar preservam o campo aberto. Com tropas na montagem, clique com o botão direito no minimapa, no destino do mapa ou na porta da lista de campos para formar e enviar com uma única ordem. O castelo aliado é um destino de defesa. Durante a confirmação bloqueie envios repetidos. Uma recusa libera a edição e mantém a prévia.
4. Só a formação aceita consome a reserva. Confira capacidade e estoque novamente no [modelo](../modelo/README.md). O observador não deve emitir ordens.

O clique tático só produz marcação e comando se o ponto em pixels estiver dentro da área jogável. Durante a renovação permita selecionar e transferir unidades entre campos, suspendendo as ordens dentro da arena.

**Teste** com [combate.gd](../../../tests/combate.gd) e F5. Experimente cliques rápidos, estoque zero, cancelamento e atalhos com o painel aberto. Mantenha recursos econômicos no [relatório aliado](../../ui/README.md).

**Decisão relacionada** — [Envio de comandos e confirmação da reserva](../../../padroes/DESIGN.md).

### Minimapa e divisão

Na arena, [minimapa.gd](minimapa.gd) usa as posições do reino e mostra as marchas de ambas as equipes. Clique na faixa superior para recolher o mapa. Sem seleção, clique para observar. Com seleção, use o botão direito para transferir as tropas ou redirecionar o batalhão. Observadores só podem navegar.

Na aba **Batalhões**, [divisao.gd](divisao.gd) lista os batalhões aliados por vaga e mostra o local ou destino da marcha. Selecione uma linha para editar a composição logo abaixo. Os controles começam à direita, com todos os sobreviventes marcados. Arraste para a esquerda para deixar tropas daquela classe no batalhão de origem. Clique com o botão direito no destino tático ou envie a seleção pelo mapa, minimapa ou lista do Tab. Uma seleção parcial exige uma vaga para o destacamento. Uma seleção vazia mantém as tropas no lugar. Ctrl + botão direito em uma unidade ou retrato aliado também seleciona o batalhão.

No campo tático, uma recusa libera a seleção para ajuste após a resposta do host. A [validação](../modelo/match.gd) usa os IDs dos soldados e recusa pedidos repetidos sem alterar a arena. O [teste de combate](../../../tests/combate.gd) cobre seleção total, divisão no destino, transferências e atualização da projeção.

Na aba **Feudo**, o [relatório aliado](../../ui/relatorio_feudo.gd) mostra estoque e atividade em uma área rolável na lateral direita. Os dados recebidos da partida são somente leitura. O combate permanece visível e ativo. Veja o [teste de integração](../../../tests/integracao.gd).
