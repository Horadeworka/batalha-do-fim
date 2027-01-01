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

Em [arena.gd](arena.gd), a ordem cancela a espera ociosa. A recarga do golpe continua valendo. [movimento.gd](movimento.gd) calcula o avanço em pixels, separa vizinhos e distribui destinos de grupo. A simulação usa a posição contínua e a apresentação interpola o deslocamento. O índice retangular serve para consultar o terreno e posicionar reforços. Os ataques usam distância euclidiana. [O teste de movimento](../../../tests/movimento.gd) confere trajetos retos e o ponto final fracionário no cliente e no anfitrião.
