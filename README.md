# Batalha do Fim

Para desenvolver ou revisar o projeto, comece pelo [guia de agentes](AGENTE_FULL.md).

Abra `project.godot` no Godot 4.8 e pressione F5 para jogar em LAN. Crie uma sala e use três outras instâncias para entrar. Cada time precisa de um Gerenciador e um Combatente. Azul defende o Sul e Vermelho defende o Norte.

Para testar sozinho, crie uma sala, escolha seu time e sua função e clique três vezes em **Adicionar bot**. Os bots preenchem as combinações disponíveis. Use **Mudar time**, **Mudar função** ou **Remover** na linha de cada bot antes de iniciar. O botão **Iniciar partida** exige um jogador de cada função por time, contando os bots. Se não houver IPv4 privado, a sala funciona apenas na máquina local.

No Feudo, clique em **Enviar** para despachar o lanceiro inicial. Quando ele cruzar a saída, o Combatente poderá formar o primeiro batalhão. **Observar combate** permite acompanhar o campo sem dar ordens. **Ver feudo aliado** mostra os dados da economia ao Combatente. Em uma queda, entre novamente com o mesmo apelido.

A [estrutura dos módulos e o guia de balanceamento](src/balanceamento/README.md) indicam onde editar cada regra. Os contratos entre os módulos estão em [DESENVOLVIMENTO.md](DESENVOLVIMENTO.md).

Se uma ação falhar, use **Copiar relatório** ou **Ctrl+C** no aviso. O relatório de conexão pode incluir endereços IP e o ID da sala. Confira os dados antes de compartilhá-los. Feche com **Esc**, **Fechar** ou o **X** da janela para tentar novamente.

## Combate isolado

Abra `src/Combate/combate.tscn` e pressione F6 para usar a economia simulada e os controles de teste descritos abaixo. Para trabalhar somente no gerenciamento, use F6 em `src/Gerenciamento/feudo.tscn`.

1. Selecione Norte automático e inicie a batalha. O Norte tentará ocupar a Mina de ouro primeiro.
2. Clique em Novo batalhão, clique nos retratos da reserva para escolher até 32 unidades e clique em Formar. O batalhão começa defendendo o Castelo e já fica selecionado para receber ordens.
3. Com o batalhão selecionado, clique com o botão direito na Mina de ouro para enviar. O botão esquerdo abre o campo sem mover tropas. O olho aparece quando os dois lados enviam tropas. Clique nele para observar, inclusive durante a aproximação.
4. Selecione soldados aliados por clique ou arraste. Shift adiciona à seleção. Clique direito no terreno para mover ou em inimigo para focar. Clique na linha de um batalhão presente para selecioná-lo inteiro. Use **Enviar seleção** e clique com o botão direito no destino no mapa. Se parte do batalhão ficar para trás, o envio ocupa uma vaga livre. A seleção inteira pode sair mesmo sem vaga. Passe o mouse no terreno para ver a redução de dano.
5. Batalhões aliados se unem ao chegar ao mesmo campo. No mapa, selecione um batalhão e use **clique direito** na linha ou no marcador de outro para reuni-los no destino do segundo. No Castelo a união é manual. Cada formação nova aceita até 32 soldados e o time mantém no máximo 160 em campo.
6. Esc fecha a janela ou cancela uma seleção. F6 alterna entre os comandantes e desativa as novas ordens automáticas do Norte ao assumi-lo. As ordens emitidas continuam. Para reativar, volte ao Sul e clique em Norte manual.
7. As teclas **1 a 5** selecionam o batalhão pela posição na barra lateral. O retrato indica o tipo mais numeroso e o número mostra o total de sobreviventes. Passe o mouse sobre o marcador no mapa ou a linha na barra lateral para conferir a composição. Segure **Ctrl** e pressione outro número para unir batalhões que já estejam no mesmo local. As vagas livres são reutilizadas por novas formações.
8. Segure **Tab** para consultar recursos e tempos de espera. Clique com o botão direito na porta para enviar o batalhão ou as unidades selecionadas. **Q/W**, **E/R** e **A/S** correspondem aos pares de campos de cima para baixo, da esquerda para a direita. **D** aponta para o Castelo inimigo. As letras abrem a visão do campo sem emitir ordens de marcha.
9. Para atacar, selecione um batalhão no mapa e clique com o botão direito no Castelo adversário. Elimine a guarnição e reduza a vida do Castelo a zero. Os invasores avançam até a muralha entrar no alcance da arma e golpeiam a fortificação. Cada golpe reduz a vida do castelo. Duas torres fixas têm alcance de 10 hexágonos e causam 12 de dano antes da defesa de terreno a cada 3 segundos na velocidade padrão. Movimento tático, ataques, cura e dano de cerco rodam à metade do ritmo original. Menu encerra a partida.

## Formação rápida

Em **Novo batalhão**, escolha **Equilíbrio**, **Ataque** ou **Defesa** para preencher até 32 vagas conforme a reserva. Ataque favorece cavalaria, arqueiros e magos. Defesa prioriza guerreiros, lanceiros e cura. As quantidades ajustadas manualmente são mínimos ao trocar de perfil. Guardiões só entram por escolha manual ou ao repetir uma formação.

**Repetir último** substitui a prévia pela última composição formada por esse lado na partida, limitada ao estoque de cada classe. **Limpar** zera a prévia e os mínimos. Só **Formar** consome tropas.

## Regras experimentais

- Partida local com dois comandantes alternáveis. Os dois papéis econômicos são simulados. Cada lado recebe de zero a seis unidades de cada classe básica a cada quatro segundos. Os recursos são contadores independentes da produção aleatória.
- Eliminar o último inimigo conquista o campo imediatamente. Sem combate, a captura exige 10 segundos. A vitória libera o bônus ou despacha a carroça na hora. O campo fica neutro e indisponível por 30 segundos. Tropas presentes podem sair e as que ainda estão a caminho retornam ao próprio Castelo. Outro evento surge no mesmo local ao fim do prazo. O bônus da pedreira dura 30 segundos. O santuário fortalece as unidades presentes na conquista. A fortaleza concede uma vaga por 60 segundos. Ao expirar, se houver cinco batalhões, os sobreviventes do mais recente retornam ao buffer.
- Mina, vila e quartel voltam a oferecer recompensas após 32 segundos. Ouro e superaldeões só contam na chegada da carroça. Cada superaldeão acrescenta três unidades por segundo a cada recurso. Guardiões entram diretamente na reserva.
- O controle automático do Norte segue uma sequência simples para testes. Sem rede, persistência ou integração com outro jogador econômico.

## Código

Em src, economy.gd controla reserva e receitas. Para integrar a economia, substitua a geração aleatória por chamadas a receive(batch), na ordem de troops.gd. match.gd controla movimento estratégico, captura e vitória. arena.gd simula os hexágonos independentemente da interface. canvas.gd contém desenho compartilhado, tactics.gd apresenta a arena e main.gd coordena menu, entradas e mapa.

Após importar o projeto, execute `godot --headless --script tests/combate.gd --quit-after 20` na raiz. Procure PASS na saída.

## Arte

Os quatro PNG em art foram copiados de assets/data/core/images/terrain do Battle for Wesnoth (grass/green, grass/dry, hills/regular e forest/pine-tile). Lato-Bold veio de assets/fonts. Consulte assets/COPYING, assets/copyrights.csv e assets/fonts/COPYING para os créditos e licenças. assets/.gdignore evita importar toda a biblioteca de referência.


## Combate tático em pixel art

O Godot importa os atlas em `art/batalha`. Para regenerar as imagens e o catálogo, execute `python tools/atlas.py` na raiz com Pillow e NumPy e reimporte no Godot. Os originais são do Battle for Wesnoth em `assets/data/core/images`. A autoria por arquivo e as licenças ficam em `assets/copyrights.csv`, `assets/COPYING` e `recursos_oficiais/wesnoth/CREDITOS.md`. O gerador aplica a paleta de equipe, agrupa quadros e suaviza as bordas do terreno. Na exportação, inclua todos os recursos de `art/batalha`, carregados por caminho dinâmico.

Todos os participantes da LAN devem usar a mesma versão. A projeção de combate agora inclui um histórico curto de golpes e o alvo opcional de uma ordem.
