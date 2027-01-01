# HUD e comandos do combate

[Voltar ao guia de combate](../../../INSTRUÇÕES_COMBATE.md)

[canvas.gd](canvas.gd) fornece elementos de desenho. [reino.gd](reino.gd) desenha locais, [campos.gd](campos.gd) mostra a lista, [marcadores.gd](marcadores.gd) resume grupos e [tactics.gd](tactics.gd) apresenta o campo tático. Centralize o encaminhamento de comandos em [combate.gd](../combate.gd).

### Montagem de batalhão

1. [batalhao.gd](batalhao.gd) compartilha os retângulos de desenho e clique. A reserva mostra a disponibilidade após o rascunho. Reutilize a textura cinza quando zerada.
2. O clique esquerdo adiciona. O direito remove. Clicar em um membro remove a ocorrência escolhida. `selected` preserva a ordem visual e `draft` registra totais por classe. Após preencher um perfil, reconstrua a lista.
3. A reserva e a seleção ficam sempre à direita, mesmo sem rascunho e após um envio. Adicionar tropas, limpar e confirmar preservam o campo aberto. Com tropas na montagem, clique no minimapa para formar e enviar ao destino escolhido. O clique direito no destino do mapa ou na porta da lista de campos envia uma única ordem de formação com destino. O castelo aliado é um destino de defesa. Durante a confirmação bloqueie envios repetidos. Uma recusa libera a edição e mantém a prévia.
4. Só a formação aceita consome a reserva. Confira capacidade e estoque novamente no [modelo](../modelo/README.md). O observador não deve emitir ordens.

O clique tático só produz marcação e comando se o ponto em pixels estiver dentro da área jogável. Durante a renovação permita selecionar e transferir unidades entre campos, suspendendo as ordens dentro da arena.

**Teste** com [combate.gd](../../../tests/combate.gd) e F5. Experimente cliques rápidos, estoque zero, cancelamento e atalhos com o painel aberto. Mantenha recursos econômicos no [relatório aliado](../../ui/README.md).

**Decisão relacionada** — [Envio de comandos e confirmação da reserva](../../../padroes/DESIGN.md).

### Minimapa e divisão

Na arena, [minimapa.gd](minimapa.gd) usa as posições do reino e mostra as marchas de ambas as equipes. Clique na faixa superior para recolher o mapa. Sem seleção, clique para observar. Com seleção, clique para transferir as tropas ou redirecionar o batalhão. Observadores só podem navegar.

No canto inferior esquerdo, [divisao.gd](divisao.gd) pode ser recolhido pelo botão de menos e propõe metade dos sobreviventes. Arraste as barras por classe, role a lista e use **Dividir** ou Ctrl + botão direito em uma unidade ou retrato aliado. Os números indicam quantos vão ao novo grupo e o total disponível. O comando exige uma vaga, um grupo estacionado e pelo menos uma unidade em cada metade. A [validação](../modelo/match.gd) usa IDs de soldados e recusa pedidos repetidos sem alterar a arena. [Teste de combate](../../../tests/combate.gd) cobre os controles e a projeção.
