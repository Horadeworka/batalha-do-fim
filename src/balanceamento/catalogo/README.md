# Definições, catálogo e validação

[Guia de balanceamento](../README.md) · [Combate](../../../INSTRUÇÕES_COMBATE.md) · [Gerenciamento](../../../INSTRUÇÕES_GERENCIAMENTO.md)

- [catalogo.tres](../catalogo.tres) reúne referências. [catalogo/catalogo.gd](catalogo.gd) define o recurso, valida dependências e calcula a assinatura. [balanceamento/catalogo.gd](../catalogo.gd) prepara os dados de leitura da ajuda.
- [definicao.gd](definicao.gd) contém campos de produção comuns a [unidade](unidade.gd) e [tecnologia](tecnologia.gd). [combate.gd](combate.gd) descreve capacidades militares. Cada [defesa](defesa.gd) referencia um [terreno](terreno.gd).
- [recurso.gd](recurso.gd) reúne identificação, estoque inicial, ícone e preços. [casa.gd](casa.gd) e [construcao_coleta.gd](../gerenciamento/construcao_coleta.gd) descrevem construções com funções distintas.

## Mudança de esquema

1. Para alterar um valor existente, edite o arquivo da entidade conforme o [mapa dos dados](../README.md). Para introduzir uma propriedade, escolha o tipo que a possui e explicite unidade, intervalo e valor inicial.
2. Atualize os recursos afetados. Preserve IDs, relações e índices do protocolo. Valide campos obrigatórios, referências, duplicações e ciclos em `validate` ou `validate_dependencies` antes de iniciar a partida.
3. Confira os consumidores. Uma classe militar afeta o índice, as formações, a simulação isolada e os [atlas](../../../tools/README.md). Dados compartilhados ficam no recurso da entidade.
4. Teste com uma cópia profunda. Alterar a cópia não pode mudar o original. Mudanças em atributos exportados de jogo devem alterar a assinatura. A textura fica fora da comparação.

Rode [modulos.gd](../../../tests/modulos.gd) e [bots_lan.gd](../../../tests/bots_lan.gd) quando afetar a compatibilidade. Para títulos ou descrições, confira a ajuda em F5.

**Decisão relacionada** — [Compartilhamento de definições e isolamento de instâncias](../../../padroes/DESIGN.md).
