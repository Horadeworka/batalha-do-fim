# Primeira etapa
Objetivo e aceite definidos antes da implementação. Entrar pelo project.godot no Godot 4.8, navegar pelas cinco telas, descobrir salas, sincronizar quatro vagas via ENet, validar times e papéis, cancelar a contagem e aguardar quatro confirmações. Sem motores de combate ou gerenciamento.
 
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
godot --headless -s tests/local.gd
```

O primeiro comando abriu a cena principal. O segundo imprimiu REGRAS OK, incluindo pedidos repetidos, revisões desatualizadas e confirmação de outra partida. O aviso de descrição incompleta para o ID erro é proposital.

O último comando iniciou quatro processos locais pela cena principal. Os registros em .godot/{Host,Ana,Bia,Caio}.log mostraram o mesmo identificador de partida. Apelido repetido manteve o cliente na busca com aviso e permitiu voltar para corrigir. A ausência temporária gerou aviso na sala e preservou o lugar após o retorno. Um cliente cancelou a contagem. Na segunda tentativa, sair durante a carga devolveu os demais à sala e permitiu reentrada. Na terceira, todos confirmaram. Ao fechar a sala, os clientes voltaram ao menu com o motivo.

O carregamento confirma a preparação local da tela. Substituir a espera de 350 ms pelo sinal de prontidão dos motores futuros. A sessão cria o estado de partida sem iniciar simulação. O catálogo inicial é ilustrativo.

Falta validar o visual em janela, broadcast entre máquinas, múltiplas interfaces, expiração de anúncios, sala cheia durante a busca, reconexão por outro IP e concorrência sob latência real. A pausa e a retomada em combate dependem da próxima etapa.
