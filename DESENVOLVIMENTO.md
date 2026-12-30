# Batalha do Fim

## Integração LAN

Objetivo e aceite definidos antes das alterações a partir de 2fc54c4d. Preservar a execução avulsa de main.tscn e game/feudo.tscn, abrir cada papel pelo lobby, entregar expedições apenas ao time correto, restringir comandos, pausar e restaurar o estado após uma queda. Validar com Godot 4.8, testes de regras e quatro processos locais. Escopo em src/partida, src/sessao, src/ui, pontos de entrada de Combate e Feudo e tests. Sem mudanças rastreadas prévias.

### Contratos de integração

Cada equipe pode abrir a própria cena com F6. Os módulos de domínio não importam um ao outro nem conhecem RPCs. Ao modificar a estrutura de dados de um módulo, atualize seu adaptador e o teste de ida e volta em `tests/integracao.gd`.

| Responsável | Entrada | Saída |
| --- | --- | --- |
| Sessão em `src/sessao/sessao.gd` | Identidade ENet, elenco, geração e revisão | `state` controla pausa, `receive` entrega pedidos ao host, `consume` entrega respostas aos clientes |
| Coordenador em `src/partida/partida.gd` | Pedidos do jogador e dados dos adaptadores | Sinais `submit`, `deliver` e `exit_requested` para a sessão |
| Combate em `src/partida/combate.gd` | `execute(team, cmd)`, `reinforce(team, kind, count)` | `snapshot(full)` para `display`, `benefits(team)` para o feudo, `winner` para o resultado |
| Feudo em `src/partida/feudo.gd` | Sinal `troop_departed(kind)` da cena, `rewards(benefits)` e `restore(data)` | `save()` devolve estado restaurável, contadores acumulados por tipo e relatório aliado |
| Interface em `src/ui/partida.gd` | Time, papel, estado e relatório | Solicitações de alternância de visão e saída |

O host identifica o time pelo remetente. Só CombatPlayer envia `form(counts)`, `send(group, site)` e `order(site, ids, cell)`. Os IDs de unidades são válidos na partida atual. Só MngPlayer envia `estate(data)`. A chave combina ID da sala e geração da partida. A revisão do elenco invalida ações pendentes em uma pausa. Todas as instâncias devem usar a mesma versão dos contratos.

O host avança o combate em passos de 50 ms e envia projeções a cada 100 ms. O primeiro quadro e a retomada incluem terreno. O gerenciador simula o feudo e envia um ponto de restauração a cada 350 ms. A última atualização recebida é mantida em memória pelo host. Uma queda pode perder alterações ainda em trânsito. A economia pressupõe uma LAN de confiança, pois o host não reproduz cada gasto do gerenciador.

O catálogo militar atual do Feudo contém apenas `spearman`. Para adicionar tropas, registre o ID em `combate.gd::TROOPS` com o índice de `src/troops.gd`. A diferença entre contadores de expedições evita duplicação. Ouro e aldeões de caravanas são creditados pelo total acumulado. A pedreira concede 10% à taxa básica de pedra com pesquisa. O aldeão da vila usa a definição atual de trabalhador do Feudo.

### Estrutura inicial
 
- src/ui desenha as páginas e encaminha ações ao motor em src/sessao.
- src/sessao concentra descoberta UDP, transporte ENet e regras puras da sala.
- src/balanceamento fornece o catálogo provisório. src/partida recebe uma cópia do elenco por partida.
- tests cobre regras e instâncias locais. Dependências visuais em assets, do projeto Wesnoth.
- Primeiro IPv4 privado em ordem lexical. Descoberta por broadcast com origem nessa interface. Sem seleção manual.
- Git inicial com dois documentos removidos e instruções novas em src, preservados.

## Execução

Abra project.godot no Godot 4.8 e pressione F5. O anfitrião usa UDP 38426 para descoberta e 38427 para ENet. Os participantes precisam estar na mesma rede com broadcast permitido. O jogo escolhe o primeiro IPv4 privado em ordem lexical. Para exportar, inclua src/balanceamento/dados.json no filtro de arquivos adicionais.

## Validação local

Na raiz do projeto, substitua godot pelo caminho do executável se necessário.

```sh
godot --headless --quit-after 6
godot --headless -s tests/regras.gd --quit-after 5
godot --headless -s tests/integracao.gd --quit-after 10
godot --headless -s src/test.gd --quit-after 100
godot --headless -s tests/local.gd
```

O primeiro comando abriu a cena principal. O segundo imprimiu REGRAS OK, incluindo pedidos repetidos, revisões desatualizadas e confirmação de outra partida. O aviso de descrição incompleta para o ID erro é proposital.

O último comando iniciou quatro processos locais pela cena principal. Os registros em .godot/{Host,Ana,Bia,Caio}.log mostraram o mesmo identificador de partida. Apelido repetido manteve o cliente na busca com aviso e permitiu voltar para corrigir. A ausência temporária gerou aviso na sala e preservou o lugar após o retorno. Um cliente cancelou a contagem. Na segunda tentativa, sair durante a carga devolveu os demais à sala e permitiu reentrada. Na terceira, todos confirmaram. Ao fechar a sala, os clientes voltaram ao menu com o motivo.

Os testes de integração cobriram o host como gerenciador, permissões, ordens táticas, coleta, treinamento, restauração da fila, recompensas, vitória e reinício limpo. A suíte isolada do Combate retornou PASS. Em quatro processos, ambos os times despacharam o lanceiro inicial e formaram batalhões. Um gerenciador saiu durante o jogo, o host pausou e o mesmo apelido retomou o Feudo sem duplicar a tropa.

Falta validar o visual em janela, broadcast entre máquinas, múltiplas interfaces, expiração de anúncios, sala cheia durante a busca, reconexão por outro IP e concorrência sob latência real.
