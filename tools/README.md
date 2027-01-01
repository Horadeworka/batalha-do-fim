# Ferramentas de arte

[Guia de combate](../INSTRUÇÕES_COMBATE.md) · [Renderização](../src/Combate/visual/README.md)

Use Python com Pillow e NumPy a partir da raiz do projeto. Confira os arquivos locais e a origem das imagens antes de executar um gerador. Os scripts escrevem sobre os próprios destinos.

| Ferramenta | Entrada e saída |
| --- | --- |
| [atlas.py](atlas.py) | Agrupa as sequências por ID de unidade, consulta os índices das fichas e gera `art/batalha/` e [catalogo.gd](../src/Combate/visual/catalogo.gd). |
| [reino.py](reino.py) | Compõe o mapa, muralhas, castelos e miniaturas em `art/reino/`. |

Ao adicionar uma classe, confira ID, pasta do sprite, duração de cada quadro, momento de contato e variações de direção. Mantenha os dados editáveis no gerador. Uma correção feita apenas na saída se perde na execução seguinte.

Para uma refatoração sem mudança artística, gere em cópia isolada e compare dimensões, pixels e sequências com a versão de referência. Para uma alteração visual intencional, inspecione os arquivos modificados, reimporte e rode [visual.gd](../tests/visual.gd). Confira os dois times em F5.

**Decisão relacionada** — [Compatibilidade entre classe, capacidade e animação](../padroes/COMPORTAMENTO.md).

O gerador reino.py reproduz as composições antigas de referência. O jogo carrega as pinturas independentes vale_pintado.png, fortificacoes.png e locais.png de art/reino, além de pradaria.png e serra.png de art/batalha. Os geradores antigos não sobrescrevem essas pinturas. Veja a [composição dos cenários](../src/Combate/visual/README.md).
