# Contratos entre os motores

[Voltar ao guia de partida](../../INSTRUÇÕES_PARTIDA.md)

[partida.gd](partida.gd) conhece os dois adaptadores. A cena de um motor nunca deve procurar nós ou chamar código interno do outro. Os IDs das definições são compartilhados pelo [catálogo](../balanceamento/catalogo/README.md).

| Direção | Caminho | Garantia |
| --- | --- | --- |
| Feudo → combate | `troop_departed` → [feudo.gd](feudo.gd) → `save().sent` → `receive` → [combate.gd](combate.gd) → `reinforce` | O host calcula a diferença por equipe e ID. |
| Combate → feudo | `benefits` → `rewards` | Ouro e aldeões usam totais acumulados. O bônus de pedreira acompanha o estado ativo. |
| Combatente → host | `intent` → `_submit` → `receive` → `execute` | O host obtém a equipe do participante. A interface aguarda a confirmação. |
| Host → cliente | `broadcast` → `consume` → `display` | O quadro de combate é separado do resumo econômico da equipe. |

### Formação com destino

A interface envia `form` com `counts` e `site` na mesma solicitação. O modelo valida o destino antes de criar o grupo ou descontar a reserva. O comando sem `site` continua formando no castelo aliado para os consumidores existentes. A confirmação atualiza a composição anterior e encerra a prévia. Uma recusa mantém a seleção para correção.

### Exemplo de repetição

Se o host conhece três lanceiros enviados e chega um total de cinco, ele credita dois. A repetição de cinco credita zero. Um total menor deve ser rejeitado antes de qualquer crédito. Valide o conjunto completo antes de aplicar a primeira mudança.

### Ao estender a integração

1. Declare qual lado produz o dado e se ele é um total, uma variação ou um estado atual.
2. Defina um ID estável, tipo e unidade de medida. Evite referências a cenas, objetos de apresentação ou recursos no pacote.
3. Atualize escrita, validação, leitura e recuperação. Teste equipe oposta, repetição e uma entrada inválida no fim de um lote.

Consulte [sincronização](SINCRONIZAÇÃO.md), [bots](BOTS.md) e [integração](../../tests/integracao.gd).

**Decisão relacionada** — [Escolha entre chamada, comando, sinal, fila e estado](../../padroes/DESACOPLAMENTO.md).
