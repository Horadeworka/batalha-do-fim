# Renderização da batalha

[Voltar ao guia de combate](../../../INSTRUÇÕES_COMBATE.md)

[combate_visual.gd](combate_visual.gd) acompanha os atores, efeitos e projéteis. [campo.gd](campo.gd) compõe o terreno e seus temas. As sequências de [catalogo.gd](catalogo.gd) são geradas pelas [ferramentas de arte](../../../tools/README.md).

- Consulte a animação pelo ID da definição. Separe o tempo visual de contato do intervalo de ataques no modelo. A vida exibida pode interpolar até a vida confirmada.
- Leia eventos pelos campos de `Arena.Event`. Use a série do evento para evitar repetir impactos. Considere que um ator pode sair da arena antes do fim da animação.
- Em troca de campo ou reconstrução do terreno, descarte referências antigas. Reutilize texturas, evite carregar arquivos dentro do desenho e verifique pedidos assíncronos ao sair.

Rode [visual.gd](../../../tests/visual.gd). Confira também em F5 animação de marcha, ataque, cura, morte e troca de campo. Uma execução sem janela não permite julgar sobreposição ou legibilidade.

**Decisão relacionada** — [Medição de custo e reutilização de efeitos](../../../padroes/OTIMIZACAO.md).

### Cenários do reino e da batalha

[reino.gd](../interface/reino.gd) recorta os dois castelos, as muralhas e os seis locais. A mesma arte aparece no mapa, no minimapa e na lista. [campo.gd](campo.gd) combina pradaria ou serra com os tons de defesa da arena e posiciona a estrada conforme o lado do portão. O cenário não altera alcance, passagem ou posição das tropas.

Use mipmaps nas texturas do mapa para preservar a leitura nas miniaturas. Ao trocar uma folha de sprites, ajuste os retângulos de origem e rode [visual.gd](../../../tests/visual.gd) e [cerco.gd](../../../tests/cerco.gd). Verifique as duas muralhas e se o minimapa deixa o marco visível.
