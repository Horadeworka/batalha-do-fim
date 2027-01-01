# Avisos persistentes e diagnóstico

[Voltar ao guia de menu](../../INSTRUÇÕES_MENU.md)

Use [erro.gd](erro.gd) para falhas que precisam de diagnóstico. A chamada `present(source, error_id, heading_text, reason, log_text)` usa a janela principal e preserva o aviso ao mudar de página.

1. Identifique a operação que falhou. Procure o código em [codigos_erro.gd](codigos_erro.gd). Para uma nova causa, registre um identificador único e a origem. Preserve os códigos publicados ao mover arquivos.
2. Explique o que falhou, a causa conhecida e como tentar de novo. No log, inclua apenas contexto útil. Evite segredos e dados pessoais desnecessários. Relatórios de conexão podem conter IP e ID da sala.
3. Recupere o estado da ação. Libere controles pendentes e ignore respostas atrasadas de uma sessão encerrada. O diálogo deve continuar disponível para cópia até o usuário fechá-lo.

**Exemplo.** `SALA-107` indica divergência de balanceamento durante a admissão. Confira se o cliente volta à busca, consegue copiar o relatório e pode entrar após corrigir a configuração.

Rode [erros.gd](../../tests/erros.gd) e [bots_lan.gd](../../tests/bots_lan.gd). Em F5 teste dois avisos seguidos, troca de página, botão de cópia, Ctrl+C, Esc e fechamento pela janela.

**Decisão relacionada** — [Deduplicação e duração dos eventos enfileirados](../../padroes/DESACOPLAMENTO.md).
