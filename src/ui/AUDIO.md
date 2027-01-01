# Áudio da interface

[Guia de menu](../../INSTRUÇÕES_MENU.md) · [Decisões de desacoplamento](../../padroes/DESACOPLAMENTO.md)

[volume.gd](volume.gd) monta os dois controles no menu inicial. [audio.gd](audio.gd) é um Autoload de escopo local à aplicação. Ele mantém o reprodutor ativo ao trocar de página, sem participar do estado da sala ou dos motores.

- O canal `Master` em [default_bus_layout.tres](../../default_bus_layout.tres) controla a saída geral. O canal `Music` passa pelo `Master`. Direcione os futuros reprodutores de trilha para `Music`. Mantenha os efeitos fora desse canal.
- O clique usa [button.wav](../../recursos_oficiais/audio/interface/button.wav). Botões nativos, abas e itens de menus de opções são conectados na entrada na árvore. O mesmo controle reutilizado deve ter uma única ligação.
- Para botões desenhados, emita `ui_clicked` no nó da interface ao reconhecer uma ação válida, como em [combate.gd](../Combate/combate.gd). Evite emitir também em botões nativos. Uma atualização de rede, comando de bot ou clique vazio não é um clique de interface.
- Os volumes e os estados de mudo são salvos em `user://audio.cfg` após uma breve espera. Silenciar preserva o nível. Arrastar o controle reativa o canal. O ícone com nível zero restaura 100%.

Rode [audio.gd](../../tests/audio.gd) para conferir o roteamento, a persistência em arquivo de teste e as ativações. Em F5 confira a intensidade do efeito no hardware local e a transição entre páginas.
