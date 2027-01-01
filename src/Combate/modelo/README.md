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
