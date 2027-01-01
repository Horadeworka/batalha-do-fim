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

[estilo.gd](estilo.gd) concentra a aparência e [hud.gd](hud.gd) apresenta o inventário comum. O [relatório aliado](relatorio_feudo.gd) fica na aba Feudo da HUD de combate. A [coordenação da partida](../partida/partida.gd) fornece o resumo e o estoque da equipe e decide visibilidade, controle e pausa.

A [engrenagem](menu_sala.gd) no canto superior esquerdo abre as opções no lobby, no carregamento e durante a partida. O anfitrião vê **Fechar sala**. Os visitantes veem **Sair da sala** ou **Sair da partida**. O item emite `exit_requested`, e a tela usa o fluxo de saída da sessão.

Veja [áudio da interface](AUDIO.md) para controles de volume e cliques de botões nativos ou desenhados.

O [perfil local](../perfil/perfil.gd) é dono do arquivo `user://perfil.cfg`. O menu chama `load_nickname` na abertura e `save_nickname` ao criar ou buscar uma sala e ao fechar a janela. Um arquivo ausente, ilegível ou com apelido inválido deixa o campo vazio. Uma edição inválida preserva a última gravação válida. Uma falha de escrita gera um aviso no log e permite continuar usando o apelido na sessão. O [teste de perfil](../../tests/perfil.gd) cobre a leitura, a gravação e o preenchimento do campo.

**Teste** em [menu.gd](../../tests/menu.gd), [integracao.gd](../../tests/integracao.gd) e F5. Verifique as opções de anfitrião e visitante, o retorno ao menu e a troca de abas com o combate em andamento.

**Decisão relacionada** — [Fases, observadores e sinais](../../padroes/DESIGN.md).
