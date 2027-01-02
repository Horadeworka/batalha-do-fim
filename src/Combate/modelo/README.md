# Modelo de combate

[Voltar ao guia de combate](../../../INSTRUÇÕES_COMBATE.md)

| Regra | Arquivo e decisão |
| --- | --- |
| Batalhões, destinos, captura e vitória | [match.gd](match.gd) valida o grupo antes de descontar a reserva. `Place` identifica o tipo de local. A posição continua fixa quando o tipo muda. |
| Alvos, torres e muralhas | [arena.gd](arena.gd) decide quando agir e registra eventos pelo esquema `Event`. A muralha usa o alvo zero. |
| Atributos e ataques | [troops.gd](troops.gd) cria uma instância por soldado. `apply_attack` aplica cura e modificadores. `receive_damage` aplica a defesa inclusive contra torres. |
| Composição rápida | [formation.gd](formation.gd) calcula uma proposta com base no perfil, mínimo, estoque e capacidade. |
| Reforços e bônus | [economy.gd](economy.gd) controla a reserva. Preserve a separação entre simulação isolada e partida integrada. |

**Ao criar uma habilidade**, defina a capacidade na [ficha de combate](../../balanceamento/catalogo/combate.gd). Deixe a seleção do alvo na arena e o efeito na unidade. Use o ID de rede para referenciar o alvo fora do modelo. Se criar um evento, atualize a [leitura visual](../visual/README.md) e a [sincronização](../../partida/SINCRONIZAÇÃO.md).

**Verifique** em [combate](../../../tests/combate.gd) que uma formação inválida preserva estoque e grupos. Em [cerco](../../../tests/cerco.gd), exercite os dois lados. Em [módulos](../../../tests/modulos.gd), cubra cura no limite, defesa reordenada e bônus contra montaria.

**Decisão relacionada** — [Ordem das ações e teste de duelo letal](../../../padroes/SEQUENCIAMENTO.md).

### Chegada e divisão

Em [match.gd](match.gd), `arrive` reúne todos os batalhões aliados presentes, inclusive ao criar defensores na base. A ordem tática com seleção parcial valida o ponto, o alvo e os soldados antes de criar e mover o destacamento no mesmo passo. O anfitrião rejeita a ordem com COMB-106 se a vaga ou a seleção já não forem válidas. Entre campos, `dispatch` separa e envia os soldados quando a seleção ocupa só parte do batalhão de origem. Confira [test_division](../../../tests/combate.gd).

No mapa estratégico, cada batalhão marcha à média das velocidades de seus integrantes vivos. A velocidade individual usa o tempo base da ficha da tropa e a escala `MARCH_STEP_PIXELS` do [balanceamento da partida](../../balanceamento/configuracoes/partida.tres). Divisão e reunião de tropas passam a valer no próximo passo da marcha.

Em [arena.gd](arena.gd), a ordem cancela a espera ociosa. A recarga do golpe continua valendo. [movimento.gd](movimento.gd) testa o segmento de cada passo contra unidades próximas e usa A* quando o caminho direto está bloqueado. A arena limita as buscas por passo, reaproveita a grade e mantém cada rota enquanto seus pontos intermediários continuam acessíveis. A simulação usa posições contínuas e a apresentação interpola o deslocamento. [O teste de movimento](../../../tests/movimento.gd) confere o contorno de um bloqueio em U, o destino ocupado e o ponto final fracionário no cliente e no anfitrião.

Durante a renovação, [match.gd](match.gd) continua avançando as ordens de deslocamento, inclusive as de destacamentos. A arena aguarda o fim da renovação para retomar ataques, e o campo retoma a disputa no passo seguinte à transformação. A partida consome o primeiro tipo de uma fila de três e sorteia um novo para o fim da fila.

### Dia e noite

O [ciclo](../../tempo/ciclo_dia.gd) usa o tempo da partida e repete Amanhecer (1 min), Dia (2 min), Anoitecer (1 min) e Noite (2 min). A arena consulta o alinhamento de cada tropa na ficha e aplica o multiplicador ao dano de ataques e cerco no momento do golpe. Cura e torres usam seus valores habituais. Confira fases, dano e retorno ao amanhecer em [combate.gd](../../../tests/combate.gd).

### Pergaminhos

[match.gd](match.gd) valida a arena, a renovação e a carga da equipe antes de lançar. [pergaminhos.gd](pergaminhos.gd) aplica a área a aliados e inimigos. Congelar suspende movimento, ataques e transferências das tropas atingidas por 3 s. Queimar causa até 8 de dano por segundo por 4 s enquanto cada tropa está na área, com a defesa do terreno. A explosão de vento empurra instantaneamente para fora do centro e usa as colisões do movimento tático. A pausa da partida congela a duração dos efeitos. O [teste](../../../tests/pergaminhos.gd) cobre consumo, efeitos, limites e projeção.
