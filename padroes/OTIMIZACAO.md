# Otimização com critérios de aceitação

[Índice de decisões](README.md) · [Guia de agentes](../AGENTE_FULL.md) · [Testes](../tests/README.md)

## Antes de otimizar

Reproduza o problema com a mesma cena, número de unidades, campo, ações, versão do Godot e modo de execução. Separe tempo do modelo, desenho, alocações e tráfego. Faça um aquecimento e repita a medição. Compare tempo típico e picos, memória e resultado da simulação. Registre antes e depois em [DESENVOLVIMENTO.md](../DESENVOLVIMENTO.md). Um teste sem janela ajuda a isolar a lógica. Ele não mede a experiência gráfica completa.

## Data Locality

Mantenha atributos editáveis em [recursos tipados](../src/balanceamento/README.md). A ordem dos campos do protocolo serve à serialização. Nenhuma dessas escolhas prova que o trecho mais executado usa bem o cache do processador.

Se o perfil apontar custo na leitura de milhares de posições ou contadores, experimente uma representação compacta dos campos acessados juntos. Compare com o modelo simples. Documente origem, atualização e remoção de entradas. Nunca exija que o autor de uma tropa sincronize manualmente listas de vida, alcance e dano.

## Dirty Flag

O [grafo de madeira](../src/Gerenciamento/mapa/caminhos_madeira.gd) é reconstruído quando muda a quantidade de construções. A [restauração](../src/partida/feudo.gd) invalida o grafo. Se surgir a opção de mover uma construção, a contagem pode continuar igual. Nesse caso, use uma revisão da topologia que invalide o grafo e as rotas individuais. Cubra a mudança de lote com contagem constante.

Para uma HUD cara, considere marcar o conteúdo como desatualizado após várias alterações e reconstruí-lo uma vez quando ficar visível. Antes de adotar esse caminho, enumere todos os escritores, incluindo restauração e troca de equipe. Para uma consulta barata, o cálculo direto é mais simples.

## Spatial Partition

A [grade](../src/movimento/grade.gd) atende consultas de ocupação por célula. Hoje `arena.nearest` percorre as unidades. Se a busca dominar o custo, compare a varredura com uma busca por anéis hexagonais usando a ocupação existente. Não duplique o mapa espacial por conveniência.

Preserve filtros de equipe, vida, cura e o desempate atual pela primeira unidade elegível na ordem da lista. Cubra dois alvos à mesma distância, células vazias, morte e troca de campo. Compare os IDs dos alvos escolhidos sob a mesma sequência de entradas.

## Object Pool

Comece reutilizando texturas e recursos já presentes na [camada visual](../src/Combate/visual/README.md). Considere um conjunto reutilizável de efeitos somente se houver picos medidos de criação e descarte. Defina capacidade e o que ocorre quando todos estiverem ocupados. Ao devolver um efeito, limpe alvo, temporizadores, cor, visibilidade e conexões. Um efeito cosmético pode ser omitido sob carga. Uma ordem, um projétil que decide dano ou uma recompensa exigem processamento garantido.

Rode [visual.gd](../tests/visual.gd) em trocas repetidas de campo e [combate.gd](../tests/combate.gd) para comparar resultados. Registre limitações da medição e remova a complexidade adicional se o ganho não se repetir.

**Leitura no original** — [Data Locality](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/data-locality.markdown) · [Dirty Flag](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/dirty-flag.markdown) · [Object Pool](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/object-pool.markdown) · [Spatial Partition](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/spatial-partition.markdown)
