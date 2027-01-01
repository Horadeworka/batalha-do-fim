# Estoque, mercado e coleta

[Voltar ao guia de gerenciamento](../../../INSTRUÇÕES_GERENCIAMENTO.md)

[estoque.gd](estoque.gd) mantém o estoque por partida. Ao criar um gasto, consulte a falta de recursos e use `spend` no momento da execução. Uma falha deve preservar todos os saldos.

- **Mercado.** [mercado.gd](mercado.gd) consulta `buy_price` e `sell_price` diretamente no [recurso](../../balanceamento/catalogo/recurso.gd). Use `affordable`, `can_buy` e `can_sell` para calcular disponibilidade. A janela usa o mesmo modelo. Separe a ordem visual dos índices do estoque.
- **Construções.** [construcoes_coleta.gd](construcoes_coleta.gd) resolve os parceiros pelo ID. Ao alterar um lote, recalcule os vizinhos afetados. Valide terreno, ocupação e custo antes de gastar.
- **Madeira.** [madeira.gd](madeira.gd) distingue corte, transporte e processamento. Preserve carga em trânsito ao mudar a função do aldeão. A [rota](../mapa/README.md) fornece tempo de viagem. A economia decide o rendimento.

**Teste** compra sem ouro, venda acima do estoque, débito exato e recusa sem efeitos em [modulos.gd](../../../tests/modulos.gd). Para coleta, teste atribuição, retirada e retorno do trabalhador em [movimento.gd](../../../tests/movimento.gd).

**Decisão relacionada** — [Exemplo de teste com dois estoques independentes](../../../padroes/DESACOPLAMENTO.md).
