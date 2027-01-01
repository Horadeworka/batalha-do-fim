# Menu · Páginas, sala e interface comum

[Árvore de instruções](AGENTE_FULL.md) · [Requisitos](src/Estrutura/README.md) · [Testes](tests/README.md)

[menu.tscn](src/ui/menu.tscn) é a entrada normal do jogo. [menu.gd](src/ui/menu.gd) concentra a navegação. O menu pede ações à sessão e desenha o estado recebido. Mantenha as regras dos times e das funções na sala.

| Funcionalidade | Guia de trabalho | Ponto de atenção |
| --- | --- | --- |
| Entrada, ajuda, pesquisa de salas e carregamento | [Páginas e componentes](src/ui/README.md) | Preserve navegação, foco e retorno. |
| Textos, retratos e recursos da ajuda | [Catálogo](src/balanceamento/catalogo/README.md) | Reutilize as definições do jogo. |
| Slots, bots, troca de time, conexão | [Sessão e sala](src/sessao/README.md) | Mostre a ação autorizada e espere confirmação. |
| Volume, mudo e som de clique | [Áudio da interface](src/ui/AUDIO.md) | Encaminhe a trilha ao canal Music e mantenha os efeitos independentes. |
| Falhas, códigos e relatórios | [Avisos de erro](src/ui/ERROS.md) | Mantenha a mensagem disponível até o fechamento. |
| HUD, detalhes do aliado e alternância | [Partida](INSTRUÇÕES_PARTIDA.md), [HUD de combate](src/Combate/interface/README.md) e [painel do feudo](src/Gerenciamento/interface/README.md) | Componentes comuns cuidam da aparência. Cada motor fornece os próprios dados. |

## Decisões de arquitetura

- [Design](padroes/DESIGN.md) orienta a modelagem de fases exclusivas, sinais e permissões. Preserve a separação entre página visível e fase confirmada da sala.
- [Desacoplamento](padroes/DESACOPLAMENTO.md) explica a fila de erros e a duração dos consumidores. O aviso deve sobreviver à página que iniciou a operação.
- Para reduzir atualizações da HUD, siga os critérios de [otimização](padroes/OTIMIZACAO.md). Verifique a primeira exibição após uma mudança de equipe ou restauração.

## Aplicação e testes

**Exemplo de mudança.** Para adicionar uma opção no slot do jogador, confira primeiro a permissão em `sala.gd`. Encaminhe a intenção pela sessão e atualize o slot após a resposta. Uma recusa deve manter a composição original e permitir outra tentativa.

Em F5 percorra entrada, ajuda, busca, sala e retorno. Teste teclado, mouse, textos longos e janelas menores. Rode `menu.gd`, `regras.gd` e `erros.gd` em `tests/`. Para mudanças de sala, valide também com clientes separados.
