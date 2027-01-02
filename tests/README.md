# Testes e critérios de entrega

[Voltar ao guia de agentes](../AGENTE_FULL.md)

Na raiz com `project.godot`, use o executável Godot 4.8. Se `godot` não estiver no PATH, use o caminho do executável. Importe ao preparar um checkout novo ou quando mudar recursos que dependem de importação.

```sh
godot --headless --import
godot --headless --script tests/modulos.gd
godot --headless --script tests/integracao.gd
```

Troque o último argumento pelo script desejado. Confira o marcador final de sucesso, as asserções e o log completo. Um processo encerrado com código zero pode ter registrado erros de script. Não considere um encerramento por tempo limite como aprovação.

| Mudança | Testes de referência |
| --- | --- |
| Dependências, definições, defesa, cura e mercado | [modulos.gd](modulos.gd) |
| Composição, ordens, atalhos e cerco | [combate.gd](combate.gd) e [cerco.gd](cerco.gd) |
| Consumo, efeitos de área e sincronização dos pergaminhos | [pergaminhos.gd](pergaminhos.gd), [integracao.gd](integracao.gd) e [bots_lan.gd](bots_lan.gd) |
| Marcha, mapa, coleta e animação | [movimento.gd](movimento.gd) e [visual.gd](visual.gd) |
| Reforços, projeção e estado de cliente | [integracao.gd](integracao.gd) e [projecao.gd](projecao.gd) |
| Menu, permissões, catálogo e avisos | [menu.gd](menu.gd), [regras.gd](regras.gd) e [erros.gd](erros.gd) |
| Árvores de habilidades e efeitos de início | [habilidades.gd](habilidades.gd) e [bots_lan.gd](bots_lan.gd) |
| Cliques, volumes e mudo | [audio.gd](audio.gd) usa uma configuração temporária na pasta .godot. |
| Decisões de bots e sala mista | [bots.gd](bots.gd) e [bots_lan.gd](bots_lan.gd) |
| Partida com processos separados | [local.gd](local.gd) inicia quatro instâncias de [lan.gd](lan.gd) com argumentos e logs próprios. Execute o lançador. |

### Como cobrir uma mudança

- Comece com uma entrada válida e confira o efeito observável. Adicione um caso limite e uma recusa sem efeitos parciais. Para uma regressão, reproduza a falha antes de corrigir.
- Use IDs e campos nomeados nas asserções de domínio. Reserve verificações de posições numéricas para testes específicos de compatibilidade. Não altere o recurso compartilhado durante o teste.
- As salas dos testes local, bots e bots_lan usam respectivamente os pares UDP 39426–39427, 39428–39429 e 39430–39431 para evitar conflitos com o jogo aberto. Registre falhas de ambiente separadamente. Em rede confira solicitação duplicada, simultânea, atrasada e reconexão quando aplicáveis.
- Complete com F5 pelo menu. Para cada erro afetado registre tela, código, texto, possibilidade de copiar, fechar e tentar novamente. Informe comandos, resultados e pendências em [DESENVOLVIMENTO.md](../DESENVOLVIMENTO.md). Diferencie processos locais de computadores distintos.

**Decisão relacionada** — [Cenários de regressão por tipo de alteração](../padroes/ANTIPADROES.md).
