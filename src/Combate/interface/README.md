# HUD e comandos do combate

[Voltar ao guia de combate](../../../INSTRUÇÕES_COMBATE.md)

[canvas.gd](canvas.gd) fornece elementos de desenho. [reino.gd](reino.gd) desenha locais, [campos.gd](campos.gd) mostra a lista, [marcadores.gd](marcadores.gd) resume grupos e [tactics.gd](tactics.gd) apresenta o campo tático. Centralize o encaminhamento de comandos em [combate.gd](../combate.gd).

### Montagem de batalhão

1. [batalhao.gd](batalhao.gd) compartilha os retângulos de desenho e clique. A reserva mostra a disponibilidade após o rascunho. Reutilize a textura cinza quando zerada.
2. O clique esquerdo adiciona. O direito remove. Clicar em um membro remove a ocorrência escolhida. `selected` preserva a ordem visual e `draft` registra totais por classe. Após preencher um perfil, reconstrua a lista.
3. Abrir a montagem leva ao mapa. O clique direito no destino do mapa ou na porta da lista de campos envia uma única ordem de formação com destino. O castelo aliado é um destino de defesa. Durante a confirmação bloqueie envios repetidos. Uma recusa libera a edição e mantém a prévia.
4. Só a formação aceita consome a reserva. Confira capacidade e estoque novamente no [modelo](../modelo/README.md). O observador não deve emitir ordens.

O clique tático só produz marcação e comando se houver uma célula válida. Durante a renovação permita selecionar e transferir unidades entre campos, suspendendo as ordens dentro da arena.

**Teste** com [combate.gd](../../../tests/combate.gd) e F5. Experimente cliques rápidos, estoque zero, cancelamento e atalhos com o painel aberto. Mantenha recursos econômicos no [relatório aliado](../../ui/README.md).

**Decisão relacionada** — [Envio de comandos e confirmação da reserva](../../../padroes/DESIGN.md).
