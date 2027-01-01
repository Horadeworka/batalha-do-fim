# Páginas e interface compartilhada

[Voltar ao guia de menu](../../INSTRUÇÕES_MENU.md)

[menu.gd](menu.gd) concentra navegação e renderização. `session.changed` dispara `render`. `session.problem` encaminha falhas ao [diálogo comum](ERROS.md). Ao criar uma página, defina entrada, retorno, foco inicial e o que acontece se a sessão mudar durante a exibição.

| Página | Onde editar | Cuidados |
| --- | --- | --- |
| Início | `menu`, `choose`, `balance_ready` | Preserve apelido, teclado e validação antes de criar ou buscar. |
| Ajuda | `help_page`, `help_entry` | Monte as abas com o [catálogo de leitura](../balanceamento/catalogo.gd). Não repita títulos ou descrições. |
| Busca | `search_page` | Considere anúncio vencido e solicitação pendente. A [sessão](../sessao/README.md) decide a conexão. |
| Sala | `lobby`, `player_slot` | Nick local amarelo, IP ao passar o mouse, botão de bot no slot livre e controles sujeitos às permissões. |
| Carregamento | `loading` | Aguarde o estado confirmado. Preserve o retorno em cancelamento. |

[estilo.gd](estilo.gd) concentra a aparência e [hud.gd](hud.gd) apresenta o inventário comum. [partida.gd](partida.gd) nesta pasta desenha o relatório e emite intenções de alternância e saída. A [coordenação da partida](../partida/partida.gd) decide visibilidade, controle e pausa. O relatório aliado deve manter a batalha visível e em andamento.

Veja [áudio da interface](AUDIO.md) para controles de volume e cliques de botões nativos ou desenhados.

**Teste** em [menu.gd](../../tests/menu.gd) e F5. Repita ida e volta entre páginas. Verifique foco, sinais duplicados, rolagem, nick longo, atalhos e se o relatório oculto também oculta o inventário.

**Decisão relacionada** — [Fases, observadores e sinais](../../padroes/DESIGN.md).
