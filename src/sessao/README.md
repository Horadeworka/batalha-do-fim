# Sessão LAN e regras da sala

[Voltar ao guia de partida](../../INSTRUÇÕES_PARTIDA.md)

[Voltar ao menu](../../INSTRUÇÕES_MENU.md) · [Requisitos de sala](../Estrutura/Manejamento%20de%20salas.txt)

| Camada | Responsabilidade |
| --- | --- |
| [lan.gd](lan.gd) | Descoberta UDP, anúncio e atualização da lista. Porta padrão 38426. |
| [sessao.gd](sessao.gd) | ENet, entrada, RPCs, sincronização e encerramento. Porta padrão 38427. |
| [sala.gd](sala.gd) | Participantes, assentos, revisão, funções, transições e confirmação. |

### Alterar uma ação do lobby

1. Escreva a regra em `act` ou `edit_bot` e confira ator, fase, revisão e destino. Somente o host administra bots. `complete` verifica a composição antes do início.
2. Passe a solicitação pela sessão. Recalcule permissões ao receber uma atualização. Se dois usuários disputarem o mesmo slot, a segunda ação deve ser julgada pelo estado vigente.
3. Atualize [player_slot e lobby](../ui/menu.gd) pelo estado confirmado. Uma falha deve manter o usuário na tela adequada e usar o [aviso comum](../ui/ERROS.md).

### Conexão e início

Separe anúncio de sala, conexão ENet e admissão. A sala pode desaparecer entre descoberta e entrada. Compare a assinatura do catálogo na admissão. Respeite as fases `lobby`, `countdown`, `loading`, `playing` e `paused`. Uma confirmação antiga ou repetida não deve iniciar outra rodada. Em queda, preserve a possibilidade de [retomada](../partida/SINCRONIZAÇÃO.md).

Rode [regras](../../tests/regras.gd) antes de [rede local](../../tests/local.gd). Verifique apelido repetido, sala cheia, anúncio expirado, cancelamento, confirmação em atraso, reconexão e saída do host. Registre o código, a tela e o caminho para tentar novamente.

O pedido `skills` inclui a função, os níveis por ID e a revisão do lobby. A sala valida a função, a fase, o orçamento e os pré-requisitos. A sessão identifica o participante pelo remetente. O elenco confirmado mantém uma distribuição por função, preservada nas trocas de time e na retomada da mesma partida. [Testes de habilidades](../../tests/habilidades.gd).

A entrada de um novo participante aceita as duas distribuições do perfil. O anfitrião reaplica a validação e ignora distribuições incompatíveis. Uma reconexão recupera o elenco confirmado da sala. [Teste do perfil](../../tests/perfil.gd).

**Decisão relacionada** — [Tabela de transições e rejeições do lobby](../../padroes/DESIGN.md).
