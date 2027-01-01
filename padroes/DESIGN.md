# Design de ações, estados e instâncias

[Índice de decisões](README.md) · [Guia de agentes](../AGENTE_FULL.md) · [Testes](../tests/README.md)

## Command e Observer

**Hoje.** A [interface de combate](../src/Combate/combate.gd) emite intenções. O [bot](../src/Combate/bot.gd) produz comandos aceitos pelo mesmo caminho de validação na partida integrada. A [fila de treino](../src/Gerenciamento/producao/fila.gd) emite `trained` após concluir um pedido.

**Decisão.** Um comando pode ser recusado. Um evento relata algo que aconteceu. Use o comando quando o remetente precisa pedir uma mudança. Use um sinal quando consumidores independentes precisam reagir ao resultado. Para uma consulta com retorno imediato, prefira uma chamada direta.

Exemplo de envio no controlador de combate integrado, com a composição já preparada.

```gdscript
func solicitar_formacao(destino: int) -> void:
    if linked and not observer and draft:
        send_to(destino)
```

O método `send_to` reúne o destino `site` e a cópia de `counts` no mesmo comando `form`. O remetente conserva o rascunho até a confirmação. A cópia separa a intenção da próxima edição. O host obtém a equipe do participante e valida tipo, tamanho, estoque e limites. Centralize a recusa no [adaptador](../src/partida/combate.gd). Uma classe por comando só se justifica se houver comportamento próprio, como histórico ou reversão.

Conecte sinais na montagem do consumidor. Em componentes reutilizados, remova a ligação antiga ao trocar de origem. Finalize a mutação antes de emitir, pois o ouvinte pode consultar o modelo imediatamente. Em [integração](../tests/integracao.gd), confira que um pedido recusado preserva a reserva. Ao reabrir a janela, um clique deve produzir uma única operação.

## State

**Hoje.** A [sala](../src/sessao/sala.gd) mantém uma fase e uma revisão. Preserve os valores transmitidos. Uma transição nova precisa de origem, condição, efeito e caso de recusa.

| Origem | Pedido e condição | Resultado |
| --- | --- | --- |
| `lobby` | Host inicia com revisão atual e composição completa | `countdown` e nova rodada |
| `countdown` | Participante conectado cancela na revisão atual | `lobby` e confirmações limpas |
| `loading` | Última confirmação válida da rodada, com elenco completo | `playing` |
| `loading` | Confirmação repetida ou de outra rodada | Nenhum avanço |

**Decisão.** Para estados exclusivos locais, comece por um enum e uma função de transição. Separe dimensões independentes. Um combatente pode estar com o relatório aberto durante a batalha. Isso não cria uma nova fase da sala. Extraia objetos de estado apenas quando entrada, atualização e saída concentrarem comportamentos distintos. Cubra transições válidas e inválidas em [regras](../tests/regras.gd).

## Flyweight, Prototype e Singleton

- **Compartilhar.** Imagens, atributos e defesas pertencem à [definição](../src/balanceamento/catalogo/README.md). Cada soldado mantém vida atual, alvo e posição. Trate o recurso carregado como somente leitura em partida.
- **Criar.** Use `T.create` para obter estado novo. Clonar um soldado vivo pode transportar vida reduzida, alvo e ID. Reserve a cópia profunda para uma variante independente, como o catálogo de teste em [modulos.gd](../tests/modulos.gd).
- **Isolar.** Estoque, partida, relógios e seleção pertencem às instâncias. Uma única janela de erro por raiz tem um escopo definido. Isso não justifica um Autoload global para guardar o estado de jogo. Teste duas partidas no mesmo processo e encerre uma sem afetar a outra.

**Leitura no original** — [Command](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/command.markdown) · [Observer](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/observer.markdown) · [State](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/state.markdown) · [Flyweight](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/flyweight.markdown) · [Prototype](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/prototype.markdown) · [Singleton](https://raw.githubusercontent.com/munificent/game-programming-patterns/master/book/singleton.markdown)
