# Batalha do Fim

## Utilitários do Combatente

Objetivo — abrir a aba Utilitários com um pergaminho de Congelar, um de Queimar e um de Explosão de vento. A seleção destaca o pergaminho e mostra o raio na arena. O botão esquerdo lança e o direito cancela. O modelo valida o ponto, a fase e o estoque. O anfitrião confirma o consumo e transmite os efeitos. Verificar pausa, reconexão, cliques repetidos, fogo amigo, colisões no empurrão e as animações na janela.

No Godot 4.8, passaram `godot --headless -s tests/<nome>.gd` para `pergaminhos`, `combate`, `cerco`, `menu`, `movimento`, `integracao`, `visual`, `projecao`, `bots_lan` e `local`. Na janela aberta pela cena principal, foram confirmados a borda, a mira, o cancelamento sem consumo e os três efeitos. O cliente da sala mista confirmou o consumo e recebeu a área ativa. O teste de quatro processos registrou uma falha de retomada quando rodou em paralelo com a suíte e passou na repetição isolada. A rede foi validada em uma máquina. O protocolo 7 acrescentou as cargas e os efeitos aos quadros.

## Mapa das árvores de habilidades

Objetivo — substituir os cartões por nós circulares com informações ao passar o mouse e estender cada caminho para cinco profundidades. O mapa mostra a árvore da função atual. As ligações laterais permitem entrar em outro ramo a partir de um pré-requisito alternativo. O catálogo define as ligações e a sala valida cada distribuição. Verificar a travessia lateral, os cinco níveis, o reembolso e a edição da função ativa no lobby.

O mesmo perfil do apelido guarda as duas distribuições confirmadas. Ao criar ou entrar em uma sala, o anfitrião valida o perfil antes de aplicar os níveis. A retomada usa a distribuição congelada no elenco da partida.

No Godot 4.8, a janela aberta pelo menu confirmou a troca de função, a passagem de Manobra tática para Portão fortificado, o reembolso por clique direito e a recuperação das duas árvores ao reabrir o jogo. Passaram `godot --headless -s tests/<nome>.gd` para `habilidades`, `perfil`, `menu`, `regras`, `erros`, `combate`, `integracao`, `bots_lan` e `local`. A rede foi validada com processos na mesma máquina, incluindo o carregamento do perfil de um cliente ao entrar na sala. O protocolo 6 leva as distribuições no pedido de entrada.

## Árvores de habilidades da sala

Objetivo — mostrar à direita da sala a prévia clicável da árvore da função atual. Cada função tem 20 pontos e três caminhos com níveis e pré-requisitos. O participante revisa a distribuição no popup e o anfitrião valida antes de atualizar a sala. Ao iniciar, a partida entrega os efeitos confirmados aos motores. Verificar limites, troca de função, pedidos atrasados, economia inicial e atributos do combate em uma sala local e com cliente separado.

Cada árvore tem nove habilidades com limites de 5, 4 ou 3 níveis. Cada nível custa um ponto, e os nós seguintes exigem nível 2 no anterior. Os bônus iniciais são aplicados uma vez, na criação da partida. O protocolo 5 transmite as distribuições na sala.

No Godot 4.8, passaram `godot --headless -s tests/<nome>.gd` para `habilidades`, `menu`, `regras`, `erros`, `combate`, `modulos`, `integracao`, `movimento`, `projecao`, `cerco`, `bots_lan` e `local`. Pela janela aberta na cena principal, foram verificados o clique na prévia, os pré-requisitos, a edição das duas funções e os efeitos no início da partida. O teste com processos separados confirmou a aplicação do cliente no anfitrião e o mesmo efeito na projeção. A validação de rede usou uma máquina.

## Ciclo de dia e noite

Objetivo — mostrar Amanhecer (1 min), Dia (2 min), Anoitecer (1 min) e Noite (2 min) nos dois mapas e na barra da HUD. O relógio de combate já sincronizado pelo anfitrião determina a fase em partida. As fichas das tropas definem o alinhamento e a arena aplica o bônus ao dano. Amanhecer e Anoitecer têm dano base. Verificar todas as transições, dano e cura, pausa, projeção e troca de mapa no feudo.

No Godot 4.8, passaram `godot --headless -s tests/<nome>.gd` para `combate`, `cerco`, `modulos`, `integracao`, `menu`, `movimento`, `projecao`, `visual`, `bots_lan` e `local`. Na janela aberta pela cena principal, foram conferidas as quatro fases no feudo e no reino, a barra de progresso, a troca de mapa e a arena à noite. A rede foi validada em processos separados na mesma máquina. O teste de menu mostrou uma mensagem de recurso de áudio ainda em uso no encerramento. A importação gerou os UIDs e registrou o aviso de salvamento seguro do editor.

## Velocidade de marcha pela composição do batalhão

Objetivo — calcular a velocidade entre campos pela média das velocidades das unidades vivas. A marcha de infantaria conserva o ritmo anterior e a cavalaria deve chegar claramente mais cedo na mesma rota. O modelo de combate aplica a escala do mapa configurada no catálogo, e os clientes recebem a posição do anfitrião. Verificar batalhões lentos, rápidos e mistos na mesma rota.

Do Castelo Sul ao primeiro campo, quatro lanceiros chegaram em 6,70 s, três lanceiros com um cavaleiro em 5,60 s e quatro cavaleiros em 3,75 s. Na janela do Godot 4.8, a distância entre os dois batalhões puros passou de 100 pixels após dois segundos. Passaram `godot --headless -s tests/<nome>.gd` para `combate`, `movimento`, `integracao`, `modulos`, `projecao`, `bots`, `bots_lan` e `local`. A LAN foi exercitada em processos na mesma máquina. O formato dos pacotes é o mesmo. A nova escala de marcha altera a assinatura do catálogo usada na admissão.

## Navegação tática e previsão dos campos

Objetivo — permitir deslocamentos durante a renovação, mostrar os três próximos tipos no campo sob o cursor, usar Espaço para voltar ao mapa e contornar tropas sem deslocar aliados parados. A arena controla o movimento e a partida mantém a fila de cada campo. O adaptador transmite a previsão do anfitrião, e a interface exibe a mesma ordem. Verificar movimento e divisão durante a renovação, pausa da captura e dos ataques, correspondência entre previsão e transformação, projeção no cliente, atalho e desvios com bloqueios simples e compostos.

No Godot 4.8, passaram `godot --headless -s tests/<nome>.gd` para `combate`, `movimento`, `projecao`, `integracao`, `cerco`, `visual`, `menu`, `regras`, `bots_lan` e `local`. A partir da cena principal, o teste em janela confirmou movimento durante a renovação e retorno com Espaço e renderizou a previsão no mapa e no minimapa. A rede foi validada em processos na mesma máquina. A LAN entre dispositivos ficou pendente.

Em partidas sintéticas com ordens de cruzamento, a média da simulação passou de 0,42 para 1,43 ms por passo com 64 tropas e de 2,73 para 5,46 ms com 320 tropas. A medição headless usou 150 passos após 20 de aquecimento e excluiu renderização e rede. O passo do anfitrião é de 50 ms. O protocolo LAN passou à versão 4 para transmitir a previsão.

## Troca de time e retorno ao mapa

Objetivo — alinhar o botão com ícone de troca de time à função do jogador, mostrar o aviso somente quando faltar a composição exigida e colocar **Voltar ao mapa** no cabeçalho do combate. O lobby usa a composição confirmada pela sala, e a HUD navega pelo controlador de combate. Verificar o aviso em salas incompletas e completas, a troca de time e o retorno ao mapa a partir das três abas.

No Godot 4.8, passaram `godot --headless -s tests/<nome>.gd` para `menu`, `regras`, `erros`, `combate`, `integracao`, `bots_lan` e `local`. Na janela aberta pela cena principal, foram confirmados a troca de time nos dois sentidos, o aviso com vagas ou funções duplicadas e o retorno ao mapa pelas três abas, com o rascunho preservado. A rede foi validada com host e clientes em processos separados na mesma máquina. Fica pendente a LAN entre dispositivos. O editor registrou um erro de salvamento seguro durante a importação, e o jogo carregou e exibiu o ícone importado.

## Abas da HUD de combate e menu da sala

Objetivo — usar a lateral direita para recrutar, acompanhar e dividir os batalhões aliados e consultar o estoque e o relatório do feudo aliado. Os comandos de cada aba preservam o rascunho de recrutamento e a batalha segue visível. Uma engrenagem no alto à esquerda abre as opções da sala, com o fechamento restrito ao anfitrião. A interface de combate recebe os mesmos dados da partida, e a opção de saída chama o fluxo da sessão já existente. Verificar em `combate`, `integracao`, `menu` e `local`.

No Godot 4.8, passaram `godot --headless -s tests/<nome>.gd` para `combate`, `integracao`, `menu`, `projecao`, `bots`, `bots_lan` e `local`. Na janela, foram confirmados a abertura da engrenagem, o fechamento da sala, a consulta ao feudo, a divisão pela lateral e o retorno ao rascunho. A verificação LAN usou processos na mesma máquina.

## Botão direito para enviar pelo minimapa

Objetivo — apenas o botão direito emite ordens de envio pelo minimapa, inclusive para uma formação em andamento, uma seleção parcial ou um batalhão em marcha. O botão esquerdo preserva a seleção e permite observar outro campo quando não há tropas selecionadas. A regra fica na entrada do minimapa e é coberta por `tests/combate.gd`.

No Godot 4.8, `godot --headless -s tests/combate.gd` passou. Pela janela do jogo, o botão esquerdo permitiu observar um campo e preservou o rascunho e o destino da marcha. O botão direito enviou a formação e redirecionou o batalhão.

## Adição contínua ao montar um batalhão

Objetivo — um clique esquerdo na reserva adiciona uma unidade. Manter o botão pressionado repete a adição em intervalos cada vez menores até soltar, sair da célula ou atingir o estoque ou a capacidade. A repetição atua no rascunho e para ao pausar ou deixar o combate. O seletor `batalhao.gd` controla a cadência e usa `change` para aplicar a mesma validação de um clique. A cobertura está em `tests/combate.gd`.

No Godot 4.8, passaram `godot --headless -s tests/combate.gd` e `godot --headless -s tests/integracao.gd`. Pela janela, um clique mantido adicionou 15 lanceiros, e a ordem de envio formou o batalhão e debitou a reserva. O teste automatizado verificou aceleração, soltura, saída da célula, pausa, estoque e capacidade. A alteração atua na montagem local.

## Divisão de batalhão ao movimentar

Objetivo — ao selecionar um batalhão, iniciar com todos os sobreviventes marcados e os controles à direita. Arrastar para a esquerda reduz a seleção por classe até zero. Clicar no destino com uma seleção parcial movimenta apenas o destacamento escolhido. Com seleção completa, a ordem move o batalhão inteiro. Com seleção vazia, nenhuma ordem é enviada.

A interface de combate contém a seleção e envia IDs. O modelo valida local, destino, propriedade, seleção e vaga antes de dividir para uma ordem tática. Transferências entre campos usam a ordem `dispatch` existente. O adaptador de combate valida o comando integrado. A cobertura usa `test_division` em `tests/combate.gd` e `tests/integracao.gd`.

O protocolo LAN passou para a versão 3 para exigir suporte a `split_order` nos participantes. No Godot 4.8, passaram `combate`, `integracao`, `projecao`, `movimento`, `local` e `bots_lan` com `--headless -s tests/<nome>.gd`. A entrada pela janela do jogo também confirmou a divisão ao clicar no campo tático. Os testes de rede usaram processos na mesma máquina. A LAN entre dispositivos permanece pendente.

A inversão dos controles foi verificada com `--headless -s tests/combate.gd`, incluindo os extremos de seleção, e na janela do jogo, com a divisão ao clicar no destino.

## Apelido do perfil local

Objetivo — preencher o apelido ao reabrir o jogo. Critérios de aceite: salvar um apelido válido ao criar ou buscar uma sala ou ao fechar a janela, carregar a última gravação na tela inicial, permitir edição e manter o último valor salvo quando a edição for inválida. Um perfil ausente, ilegível ou com apelido inválido deve abrir com o campo vazio.

O módulo `src/perfil` contém a regra de formato compartilhada e a persistência com `ConfigFile`. O menu lê e grava o perfil. A sala reutiliza a regra de formato e mantém a autoridade sobre admissão. Os testes de referência são `perfil`, `menu`, `regras` e `erros`.

No Godot 4.8, passaram `perfil`, `regras`, `erros`, `local` e `bots_lan`. Quatro processos reiniciaram pela cena principal e confirmaram a primeira gravação, a alteração e a preservação após uma edição inválida. A janela principal abriu com OpenGL. Em `tests/menu.gd`, o erro da linha 76 ocorreu também com a versão anterior do menu. O teste de rede foi executado em processos na mesma máquina.

## Áudio da interface

Objetivo — reproduzir o clique fornecido nos botões do jogo e controlar volume geral e música no menu inicial. Validar mudo reversível, persistência local, ausência de cliques duplicados e funcionamento da HUD desenhada do combate.

O [guia de áudio](src/ui/AUDIO.md) descreve o painel, o Autoload e os canais Master e Music. O efeito usa o WAV fornecido. O menu inicial recebeu controles independentes de volume e mudo. A HUD de combate comunica seus cliques por sinal. A trilha ainda não foi adicionada.

No Godot 4.8, passaram os testes `audio`, `menu`, `erros`, `combate`, `modulos` e `integracao` com `godot --headless -s tests/<nome>.gd`. A captura OpenGL do menu em 1152 × 720 confirmou o posicionamento do painel. A reprodução foi verificada no reprodutor e nos canais do motor. O teste não avaliou a intensidade percebida nos alto-falantes.

## Formação com destino e espera por renovação

Objetivo — ignorar cliques fora do terreno tático, formar e enviar com um clique direito e permitir a espera em campos em renovação. A interface do Combate e o adaptador de Partida devem preservar estoque, limites e confirmação do host. Validar o fluxo no mapa, no Tab e com clientes separados.

O clique direito verifica a célula antes da marcação visual e da ordem. O comando `form` inclui o destino da marcha. O próprio castelo mantém o grupo em defesa. A renovação preserva as marchas em curso e suspende ações da arena. As tropas podem sair, mas a disputa e a captura só retomam com o próximo evento.

No Godot 4.8, executei `godot --headless --script tests/<nome>.gd` para combate, menu, integracao, movimento, cerco, projecao, modulos, bots, bots_lan e local. Todos passaram. Os testes cobrem muralha e célula válida, clique duplicado, recusa sem perder a prévia, seleção parcial, espera com dois times, retomada da captura e formação pelo mapa e Tab. A partida com quatro processos locais confirmou dois batalhões e reconexão. A inspeção visual com janela e a LAN entre dispositivos permanecem pendentes.

## Decisões de arquitetura para agentes

Objetivo — aplicar Game Programming Patterns aos quatro módulos e às estruturas compartilhadas. A mudança envolve apenas documentação. Critérios de aceite incluem orientar a escolha e a recusa de padrões, distinguir regras atuais de propostas, indicar testes e manter os guias alcançáveis desde AGENTE_FULL.md.

O [índice de decisões](padroes/README.md) relaciona os 19 padrões às responsabilidades existentes. Foram mantidos o combate sequencial e os relógios separados. Novas abstrações e otimizações dependem de um problema observado. O guia diferencia essas decisões das alternativas futuras.

Validação desta revisão — percurso de 32 documentos e 372 links locais, com verificação de capitalização, e conferência das referências aos 20 capítulos consultados, incluindo a introdução sobre arquitetura. Os três exemplos extraídos dos guias foram executados juntos em script temporário com `godot --headless -s .godot/patterns_demo.gd --quit-after 12` no Godot 4.8. Resultado `EXEMPLOS OK` para comando, cura e estoques independentes. `git diff --check` passou. A revisão não mudou a lógica do jogo. F5, LAN e a suíte completa ficaram fora do escopo.

## Árvore de instruções para manutenção

O [guia de agentes](AGENTE_FULL.md) organiza a leitura por Combate, Gerenciamento, Partida e Menu. O objetivo é localizar a responsabilidade, o contrato e os testes de cada funcionalidade antes de alterar o código. A árvore inclui os guias compartilhados de requisitos, balanceamento, movimento, rede, testes e ferramentas.

A verificação de navegação percorreu os 25 documentos da árvore desde a raiz e conferiu os 252 links locais quanto a existência e capitalização, incluindo nomes acentuados. A entrada no README do projeto também foi conferida. A alteração é exclusivamente documental. Não houve execução do jogo nesta etapa.

## Revisão de estruturas e dependências

Objetivo de manutenção — remover tabelas paralelas de atributos, posições numéricas sem significado e regras duplicadas. Preservar os valores do catálogo, a jogabilidade e o formato dos pacotes. Os módulos envolvidos são Combate, Gerenciamento, balanceamento e os adaptadores de partida. Critérios de aceite incluem identidade dos recursos, consistência das defesas, compras e vendas e sincronização entre processos no Godot 4.8.

As definições de tropas e recursos alimentam diretamente os modelos e a interface. `src/Combate/modelo/troops.gd` aplica dano, defesa e cura. `src/Combate/modelo/match.gd` define os locais e `src/Combate/modelo/arena.gd` define os eventos. Em `src/partida/combate.gd`, cada campo tem nome e posição estável. Os campos opcionais de terreno e alvo permanecem no fim dos pacotes. `src/Gerenciamento/economia/mercado.gd` calcula o limite de compra para a interface e a transação.

O gerador `tools/atlas.py` passou a agrupar os dados pelo ID de cada tropa. A comparação em diretórios temporários confirmou pixels idênticos para os dez atlas de unidades e o atlas do campo, com as mesmas sequências e tempos por quadro. Pillow foi instalado apenas na pasta temporária do projeto. Os testes de módulos cobrem defesas em ordem diferente, modificadores de dano, cura, preços e referências visuais. A integração confere a sincronização de alvos em atualizações completas e parciais.

## Catálogo compartilhado no Godot

O objetivo é editar cada atributo uma vez e manter os motores independentes. `src/balanceamento/catalogo.tres` reúne os recursos tipados por entidade. O [guia](src/balanceamento/README.md) descreve os arquivos e a edição no Inspetor. Os adaptadores do combate, a produção e a economia do feudo, a ajuda e a HUD consultam essas definições.

Para as tropas militares, foram mantidos os PV e os tempos por hexágono do combate. O aldeão usa 0,50 s por hexágono no feudo e na coleta de madeira. `src/Gerenciamento/feudo.gd` carrega diretamente o catálogo comum. `src/Combate/modelo/troops.gd` gera os índices no carregamento. `src/sessao/sessao.gd` recusa dados divergentes com `SALA-107`.

No Godot 4.8 em modo headless, as cenas de menu, combate e feudo abriram sem erros. `tests/modulos.gd` conferiu a vida inicial das oito tropas recrutáveis em ambos os motores e a validação de defesas. A comparação com os dados anteriores confirmou os atributos de combate das dez classes e as 40 defesas. Passaram os testes de menu, regras, integração, movimento, combate, projeção, cerco, visual, erros, bots e rede. A LAN foi simulada com processos na mesma máquina e portas alternativas. A verificação manual em máquinas distintas continua pendente.

## Organização modular

O [guia de balanceamento](src/balanceamento/README.md) documenta os módulos e os arquivos de configuração. Os custos das cinco construções principais no catálogo foram alinhados aos valores que a cena aplicava em partida. Os 44 UIDs de scripts e shader movidos foram preservados.

Validação no Godot 4.8. Importação com `--headless --import` e início separado de menu, combate e feudo com `--quit-after 6`. Passaram os scripts de tests/ executados com `--headless -s` para modulos, menu, regras, integracao, movimento, combate, projecao, erros, cerco, visual, bots, bots_lan e local. As portas 38426 e 38427 estavam ocupadas. A validação de salas usou 48426 e 48427 temporariamente na mesma máquina. Portas originais restauradas. Não houve teste em dispositivos separados.

Objetivo e aceite. Separar Combate, Gerenciamento e balanceamento sem alterar as regras, preservar os UIDs do Godot e revisar cenas, scripts, testes, ferramentas e documentação. Validar importação, motores independentes, fluxo pelo menu e integração local.

## Escolha visual de tropas

Objetivo e aceite. Na criação de batalhão, substituir campos e botões de quantidade por uma grade de reserva e uma lista de até 32 unidades. Exibir saldo, esgotados em cinza, clique esquerdo para incluir e direito para retirar, remoção individual na lista. Preservar perfis, repetição e confirmação pelo servidor. Escopo em src/Combate/combate.gd, src/ui e testes do combate.

Validação no Godot 4.8 com --headless -s tests/combate.gd, tests/menu.gd e tests/integracao.gd. Passaram os cliques pelo viewport, bloqueio por falta de estoque e capacidade, remoção individual, perfis, repetição e criação do grupo. Capturas em 1152 × 720 com 14 e 32 membros.

## Relatório do Feudo no combate

A barra do combate fica reservada às tropas. O relatório em src/ui/partida.gd incorpora o estoque da HUD e usa fundo com 79% de opacidade. Abrir o relatório mantém a visualização ativa. A pausa de rede continua desativando o combate. O Feudo mantém o estoque na barra própria.

Godot 4.8 com --headless -s tests/menu.gd, tests/integracao.gd, tests/combate.gd e tests/local.gd passou, incluindo quatro processos locais. Em janela, o relógio avançou e a visualização continuou processando com o relatório aberto e fechado.

## Demais telas

Objetivo e aceite. Unificar busca, carregamento, janelas do Feudo, erros e avisos de partida com a paleta e tipografia do jogo. Preservar os fluxos LAN, ações, atalhos e a HUD. Alterações em src/ui, src/Gerenciamento/interface, src/Combate/combate.gd, art e testes. Validar pelo menu, clientes locais e capturas no Godot.

Validação no Godot 4.8. Executados com --headless -s os testes menu, erros, regras, integracao, movimento, bots, bots_lan e local em tests/ e tests/combate.gd. Todos passaram. O teste local usa quatro processos na mesma máquina. Capturas em 1152 × 720 com busca vazia e preenchida, carregamento parcial simulado, mercado, academia, coleta, castelo, fila do quartel e menu de simulação. Não houve validação em computadores separados.

## Ajuda

Objetivo e aceite. Separar Recursos e Personagens em abas no Guia do Feudo, preservar as descrições do catálogo e a navegação de volta. A tela em src/ui/menu.gd usa art/ajuda.png, os ícones da HUD e os sprites do catálogo. Cada aba tem rolagem própria.

Validação no Godot 4.8 com --headless -s tests/menu.gd e tests/regras.gd. Ambos passaram. Conferência visual nas duas abas em 1152 × 720 com quatro recursos e dois personagens.

## Sala de espera

Objetivo e aceite. Usar art/sala.png na sala e no carregamento, manter a saída no canto superior direito, identificar o jogador local em amarelo e mostrar IP apenas ao passar sobre o apelido. Em src/ui/menu.gd, cada vaga recebe os comandos permitidos. Em src/sessao/sala.gd e sessao.gd, a posição da vaga independe da função. O anfitrião pode preencher a segunda vaga antes da primeira. A revisão da sala e a disponibilidade da vaga são verificadas antes de criar o bot.

Validação no Godot 4.8 com --headless -s tests/<nome>.gd. menu, regras, bots, bots_lan e local passaram. O teste local executa lan.gd em quatro processos na mesma máquina, incluindo recusa de apelido repetido, trocas, cancelamento, reconexão e encerramento. Capturas em 1152 × 720 com uma e quatro vagas ocupadas. Sem teste em dispositivos distintos.

## HUD lateral

Implementação concluída. `src/ui/hud.gd` desenha o cabeçalho comum com seis SVGs de `art/hud`. O adaptador envia os totais aliados ao Combate. Na simulação isolada, um traço indica um recurso ausente. Os comandos específicos ficam em cada módulo.

Validação no Godot 4.8. Menu com comparação dos estoques, regras, integração, combate, bots, sala mista e LAN local com quatro processos passaram. Capturas conferidas em 1152 × 720 no Feudo, Combate e formação.

Objetivo e aceite. Manter os recursos e comandos nos 350 pixels à direita do Feudo e do Combate. Usar o mesmo cabeçalho com ícones legíveis, valores do próprio time e nomes de recursos. Preservar janelas, formação e troca de visão. Escopo em src/ui, art/hud, src/Gerenciamento, src/Combate/combate.gd, adaptadores e testes no Godot 4.8. Manter as alterações de movimentação em andamento.

## Movimento hexagonal

Objetivo e aceite. Compartilhar vizinhança, busca de caminhos, ocupação, interpolação e marcha entre Feudo e arenas. Manter as regras de coleta, despacho, combate, pausa e restauração. Validar com Godot 4.8 nos módulos de movimento, nas duas cenas e na sessão. Preservar alterações locais no projeto e nas instruções.

O módulo `src/movimento/grade.gd` define colunas ímpares deslocadas, coordenadas, vizinhos, distância, destinos de grupo, busca em largura e deslocamento contínuo. Cada agente reserva a célula em `cell` e percorre o trecho em `pos`. A fase da marcha avança pela distância percorrida. O desenho de `src/movimento/marcha.gd` usa essa fase e a direção horizontal para orientar e inclinar o sprite.

O Feudo configura obstáculos e saídas em `src/Gerenciamento/mapa/navegacao.gd`. Os aldeões liberam a célula ao entrar na fonte. A restauração reconstrói a ocupação e mantém a posição parcial. Nas arenas, a simulação preserva o alcance e os intervalos originais por tipo de tropa. A tela interpola a posição a cada quadro, inclusive entre atualizações da LAN. O mapa estratégico de batalhões mantém o deslocamento entre locais.

Execute `godot --headless -s tests/movimento.gd --quit-after 30` e confira MOVIMENTO OK. O teste cobre vizinhança, bloqueios, mudança de destino, restauração durante um passo, grupos, coleta, expedições e interpolação em uma réplica de cliente.

## Menu inicial

O menu mantém o apelido e quatro botões centralizados. A opção **Testar gerenciamento** inicia o Feudo sem sala. Use **Enviar** e alterne para o combate para formar e comandar batalhões. O teste local usa os mesmos adaptadores de combate e economia da LAN. O comando `godot --headless -s tests/menu.gd --quit-after 150` verifica layout, despacho, formação, movimento e retorno ao menu.

O wallpaper foi gerado com os retratos konrad-elvish.webp, delfador.webp, lisar.webp e kalenz.webp da pasta assets/data/campaigns/Heir_To_The_Throne/images/portraits como referências.

## Diagnóstico de erros

Objetivo e aceite dos códigos. Cada aviso deve exibir um identificador estável e a origem no relatório copiável, inclusive quando a recusa vem do host. Validar códigos distintos e preservar códigos nativos do Godot. Escopo em src/ui, src/sessao, src/partida, src/Gerenciamento e tests. Preservar o novo menu e as alterações locais.

Objetivo e aceite. Exibir falhas em um diálogo persistente, preservar o motivo recebido e os dados da conexão durante a atualização da busca, copiar o relatório completo e permitir nova tentativa após fechar. Escopo em src/ui, src/sessao, catálogo, Feudo e testes do Godot 4.8. Preservar as alterações existentes dos bots e do projeto.

Use `preload("res://src/ui/erro.gd").present(self, codigo, titulo, motivo, detalhes)` na interface. A sessão emite `problem` com os mesmos quatro campos. O diálogo pertence à janela principal, deduplica avisos iguais e enfileira os demais. Não inclua segredos nos detalhes. Os relatórios de conexão incluem IPs, portas e o ID da sala. O jogador decide se deseja copiá-los. Mensagens de progresso e requisitos de ações desabilitadas permanecem na própria tela.

Procure o código em `src/ui/codigos_erro.gd` para identificar o arquivo, a função e a condição que gerou o aviso. Os prefixos são LAN, SALA, MENU, COMB, FEUDO e UI. Por exemplo, LAN-205 indica que o servidor não respondeu e LAN-206 indica que a conexão foi estabelecida, mas a entrada não foi confirmada. SALA-103 identifica a recusa pelo host por apelido em uso. Preserve o código mesmo ao traduzir a mensagem ou mover a regra. Ao criar uma falha nova, registre um código inédito. O teste `tests/erros.gd` verifica o formato e a existência das funções, além do texto do relatório e da fila de avisos.

O comando `godot --headless -s tests/erros.gd` validou o timeout de cinco segundos, a permanência na busca, a fila e o fechamento. A suíte `tests/local.gd` validou a recusa por apelido duplicado e a nova tentativa em quatro instâncias locais. O modo headless testa o atalho sem suporte à área de transferência. Para validar a cópia no Windows, abra o menu, tente criar uma sala sem apelido, pressione Ctrl+C e cole em um editor de texto. O aviso deve continuar aberto até Esc, Fechar ou o X da janela.

## Bots de teste

Objetivo e aceite a partir de de3fa580. O anfitrião deve preencher as vagas, ajustar times e funções, remover bots e jogar sozinho com três bots. A sala valida as vagas e o carregamento. O motor da partida executa as decisões no host com as regras de produção, movimento e combate existentes. Escopo em src/sessao, src/ui/menu.gd, src/partida, src/Gerenciamento/feudo.gd e tests. Preservar as edições locais em project.godot e nas instruções dos agentes.

Somente o host cria e edita bots. IDs negativos são locais e ficam fora do transporte ENet. A sala replica os papéis e o host confirma o carregamento dos bots. O controlador em `src/partida/bots.gd` usa o relógio da partida, consulta os adaptadores a cada meio segundo e envia as decisões pela mesma validação de time e função dos humanos. A produção usa o Feudo sem interface e sem estoque extra. O combatente disputa o quartel, ataca o portão e tenta reunir 16 soldados nas próximas ondas.

Validação no Godot 4.8 a partir da cena principal

- `godot --headless -s tests/bots.gd` testa o host com três bots nos dois papéis. A simulação acelerada verificou coleta, construção, pesquisa, envio, formação e ataque ao portão.
- `godot --headless -s tests/bots_lan.gd` abre um segundo processo local. O visitante viu os dois bots sem os controles do host, recebeu tropas e saiu. O relógio dos feudos parou na pausa.
- `tests/regras.gd` cobre permissões, apelidos, lotação, revisões repetidas e bloqueio durante a contagem.

## Integração LAN

Objetivo e aceite definidos antes das alterações a partir de 2fc54c4d. Preservar a execução avulsa de src/Combate/combate.tscn e src/Gerenciamento/feudo.tscn, abrir cada papel pelo lobby, entregar expedições apenas ao time correto, restringir comandos, pausar e restaurar o estado após uma queda. Validar com Godot 4.8, testes de regras e quatro processos locais. Escopo em src/partida, src/sessao, src/ui, pontos de entrada de Combate e Feudo e tests. Sem mudanças rastreadas prévias.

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

O quartel oferece oito tipos de tropa. Mantenha os IDs de `src/balanceamento/catalogo.tres` alinhados com `TROOPS` em `src/Combate/modelo/troops.gd`. Apenas os aldeões usam vagas de moradia. A diferença entre contadores de expedições evita duplicação. Ouro e aldeões de caravanas são creditados pelo total acumulado. A pedreira concede 10% à taxa básica de pedra com pesquisa. O aldeão da vila usa a definição atual de trabalhador do Feudo.

A partir da integração de db799c67, quadros da partida também confirmam a atividade do host. A sessão sinaliza silêncio após 3 segundos fora do carregamento e encerra a conexão após 10 segundos sem dados. O pedido inicial de entrada mantém o limite de 5 segundos. LAN-301 indica silêncio e LAN-305 identifica uma desconexão comunicada pelo ENet.

### Estrutura inicial
 
- src/ui desenha as páginas e encaminha ações ao motor em src/sessao.
- src/sessao concentra descoberta UDP, transporte ENet e regras puras da sala.
- src/balanceamento fornece o catálogo provisório. src/partida recebe uma cópia do elenco por partida.
- tests cobre regras e instâncias locais. Dependências visuais em assets, do projeto Wesnoth.
- Primeiro IPv4 privado em ordem lexical. Descoberta por broadcast com origem nessa interface. Sem seleção manual.
- Git inicial com dois documentos removidos e instruções novas em src, preservados.

## Execução

Abra project.godot no Godot 4.8 e pressione F5. O anfitrião usa UDP 38426 para descoberta e 38427 para ENet. Os participantes precisam estar na mesma rede com broadcast permitido. O jogo escolhe o primeiro IPv4 privado em ordem lexical.

## Validação local

Na raiz do projeto, substitua godot pelo caminho do executável se necessário.

```sh
godot --headless --quit-after 6
godot --headless -s tests/regras.gd --quit-after 5
godot --headless -s tests/integracao.gd --quit-after 10
godot --headless -s tests/combate.gd --quit-after 100
godot --headless -s tests/local.gd
```

O primeiro comando abriu a cena principal. O segundo imprimiu REGRAS OK, incluindo pedidos repetidos, revisões desatualizadas e confirmação de outra partida. O aviso de descrição incompleta para o ID erro é proposital.

O último comando iniciou quatro processos locais pela cena principal. Os registros em .godot/{Host,Ana,Bia,Caio}.log mostraram o mesmo identificador de partida. Apelido repetido manteve o cliente na busca com aviso e permitiu voltar para corrigir. A ausência temporária gerou aviso na sala e preservou o lugar após o retorno. Um cliente cancelou a contagem. Na segunda tentativa, sair durante a carga devolveu os demais à sala e permitiu reentrada. Na terceira, todos confirmaram. Ao fechar a sala, os clientes voltaram ao menu com o motivo.

Os testes de integração cobriram o host como gerenciador, permissões, ordens táticas, coleta, treinamento, restauração da fila, recompensas, vitória e reinício limpo. A suíte isolada do Combate retornou PASS. Em quatro processos, ambos os times despacharam o lanceiro inicial e formaram batalhões. Um gerenciador saiu durante o jogo, o host pausou e o mesmo apelido retomou o Feudo sem duplicar a tropa.

Falta validar o visual em janela, broadcast entre máquinas, múltiplas interfaces, expiração de anúncios, sala cheia durante a busca, reconexão por outro IP e concorrência sob latência real.

## Apresentação tática local

A simulação em `src/Combate/modelo/arena.gd` mantém eventos por 120 ms de tempo de combate. Cada entrada registra sequência, instante, atacante (zero para torre), vítima, origem, destino e cura. A projeção de soldado leva ID, classe, vida, célula, destino e, quando houver, ID do alvo. A tela consome apenas as sequências novas do campo aberto. A abertura ignora o histórico já recebido. A simulação não espera o contato visual.

`src/Combate/visual/combate_visual.gd` interpola apenas a arena visível, mantém a ordenação vertical entre quadros e limita a 96 projéteis e 32 corpos. As texturas são solicitadas em segundo plano, até uma por classe mais o cenário. O cache guarda até oito malhas estáticas. A mudança de tema ou uma nova projeção completa invalida a malha correspondente. Ao sair, só permanecem os recursos reutilizáveis.

`tools/atlas.py` indexa os PNG numerados e as quatro linhas de 16 quadros por classe em `units/w2-walk/loyalists`. As cadências foram adaptadas dos arquivos em `assets/data/core/units/humans`. Há defesa e ataque para as dez classes. O arqueiro usa o arco, o lanceiro alterna estocada e arremesso e o mago branco serve ao curandeiro. Esgrimista, lanceiro, mago, curandeiro e cavaleiro de lança usam sequências próprias de morte. As outras classes caem na pose de defesa. O guardião respira na pose base. O santuário usa orbes e halos.

Execute `godot --headless -s tests/projecao.gd` para validar deduplicação, restauração do alvo, troca de tema e inatividade fora da tela. Execute `godot --windowed --resolution 1440x900 --disable-vsync -s tests/visual.gd` para renderizar capturas em `.godot` e medir a cena local com os dois exércitos. O ensaio usa formações sintéticas, passo visual de 1/60 s e um passo lógico a cada três quadros. A medição de 320 soldados usa 180 quadros após 60 de aquecimento. A memória é a estática informada pelo Godot. A contagem de objetos inclui toda a árvore e os recursos. Os testes de LAN com vários processos rodam separadamente.

## Mapa do reino e cerco

O mapa usa `src/Combate/interface/reino.gd` e as composições de `art/reino`, geradas por `python tools/reino.py` com Pillow e NumPy a partir de `assets/data/core/images` do Battle for Wesnoth. Créditos e licenças em `assets/copyrights.csv` e `assets/COPYING`. O desenho das estradas e pontes é decorativo. As coordenadas e as distâncias de marcha permanecem as mesmas.

A captura normal leva 10 segundos. Vencer a última tropa inimiga continua garantindo captura imediata. Após eliminar a guarnição, cada invasor se aproxima dentro do alcance da própria arma. O curandeiro prioriza aliados feridos ao alcance. A muralha compartilha os 1.000 PV do castelo e só recebe dano nos golpes. Para manter a taxa nominal anterior por atacante ativo, cada golpe vale duas vezes o intervalo lógico de ataque. O alvo zero identifica a muralha no histórico de combate. As duas torres continuam disparando de forma independente.

Execute `godot --windowed --resolution 1440x900 -s tests/cerco.gd` para verificar alcances, ataques nos dois lados, efeitos e saída do campo. As capturas ficam em `.godot/reino.png`, `.godot/cerco.png` e `.godot/invasao.png`.

## Ordens e batalhões
Objetivo e aceite — carregar o catálogo sem erros, manter uma montagem, reunir aliados na chegada, dividir por classe sem perder soldados, enviar pelo minimapa e responder no próximo passo sem grade visível. Dependências — sprites locais de Wesnoth, modelo e interface de Combate, adaptador de Partida e projeção. Verificar com Godot 4.8, entrada principal e testes de combate, visual e integração.

O catálogo dependia de duas texturas sob assets/.gdignore. As cópias importáveis ficam em recursos_oficiais/wesnoth/tropas. A lista de campos usa a arte já importada do reino. O painel de inventário só é instanciado em feudos com interface.

O anfitrião valida split por equipe, local, grupo, vaga e IDs vivos. Uma nova chegada aliada reúne os grupos, também na base. Ctrl + direito propõe metade se não houve ajuste manual. Recusa local mantém o painel editável e explica o limite. A recusa remota usa COMB-106 no aviso da partida, que pode ser fechado para repetir. A grade permanece interna e as ordens respeitam a recarga e o passo em curso.

Godot 4.8 no Windows — importação e abertura normal aprovadas. Executados com --headless --script tests/<nome>.gd os testes modulos, combate, movimento, visual, cerco, integracao, projecao, menu, regras, audio, erros, bots, local e bots_lan. Todos atingiram os marcadores de sucesso. Regras provoca um aviso de catálogo inválido de propósito. Repetidos os testes de bot e áudio após corrigir objetos de HUD sem pai e o encerramento durante o clique. Sala mista validada sem limite artificial de quadros. Rede testada em processos locais com reconexão, sem computadores distintos. Cerco conferido em janela 1440×900, com rota inimiga e painel de divisão em .godot/cerco.png.

## Seleção permanente e movimento livre
Aceite — a reserva fica visível antes e depois de cada envio, a divisão fica à esquerda e a marcha segue o ponto clicado sem passos hexagonais. Alterar interface, arena, projeção de Partida e testes de trajetória e controles. Preservar a navegação do feudo.

A reserva substitui a tela intermediária. A divisão é recolhível à esquerda. A arena deixou de usar a grade hexagonal e agora recebe destinos em pixels e alvos por ID. A versão 2 do protocolo distingue os novos quadros na entrada da sala. Todos os participantes precisam desta versão. A navegação do feudo permanece intacta.

Validação em Godot 4.8 com --headless -s tests/<nome>.gd. Movimento, combate, projeção, integração, módulos, áudio, cerco, visual, bots, local e bots_lan passaram. O teste de movimento cobre segmentos horizontais e diagonais, destino fracionário, velocidade e projeção. A entrada principal abriu e o teste de cerco em janela 1440×900 gerou .godot/cerco.png. Uma instância do jogo ocupava as portas padrão. Os testes de rede passaram em processos locais com portas dedicadas, incluindo reentrada. Não testado em máquinas distintas.

## Montagem sem troca de campo
Manter a arena visível ao editar e confirmar um batalhão. Ajustar o controlador de combate, a reserva e os destinos pelo minimapa e Tab. Validar o campo ativo e a ordem enviada em tests/combate.gd.
Godot 4.8 --headless -s tests/combate.gd passou, incluindo confirmação por Tab, envio pelo minimapa, repetição e recusa sem sair do campo. git diff --check passou.
Arte dos mapas — substituir as montagens repetidas por muralhas contínuas, castelos e locais redesenhados com base nos sprites locais. Validar os dois times, terreno e leitura das unidades nas cenas de reino e combate. Manter a lógica da arena.
Godot 4.8 em 1440×900 — importação e entrada principal sem erros. Testes cerco e visual em janela, projecao e combate em modo headless aprovados. Conferidas as capturas em .godot. Ajustado o marco do santuário para evitar sobreposição com o minimapa. No teste gráfico, 64 unidades ficaram em 17,2 ms por quadro e a carga de 320 em 41,0 ms por quadro. Sem alteração de simulação ou rede nesta etapa.
