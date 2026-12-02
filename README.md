# Você me amaria se eu fosse um zumbi?

MVP de um jogo digital em **Godot 4**, feito em equipe para a disciplina de
Desenvolvimento de Jogos — Engenharia de Software, SATC 2026.2.
Prof. Me. Fabiano Naspolini de Oliveira.

Apocalipse zumbi. A namorada do protagonista foi mordida e está presa no
quarto; ele tem dez dias para conseguir a cura, e quem diz ter a receita é um
doutor maluco entocado no hospital. O jogo alterna dois modos a cada dia — a
**rua**, top-down, onde está o gameplay, e a **casa**, ponto e clique, onde
está a narrativa.

## Como rodar

1. Baixe o **Godot 4.7.2 stable**, build padrão (não a .NET/C# — o projeto é em
   GDScript): <https://godotengine.org/download>. É portátil, não tem instalador.
   O jogo é desenhado em 1280 × 720 e escala com a janela (`canvas_items`,
   proporção mantida): maximizado ou em tela cheia, tudo cresce junto, e a rua
   mostra o mesmo pedaço do mapa em qualquer tamanho.
2. Abra o `project.godot` desta pasta.
3. **F5** roda o jogo: abre na tela de título, onde se escolhe o modo. **F6**
   roda a cena aberta (`rua/rua.tscn` pula o título, o tutorial e as missões:
   é a rua livre, armado, com o bairro cercado).

O código se escreve no editor de script do próprio Godot. Quem preferir VS Code
pode ligar o editor externo com a extensão `godot-tools`, mas cena continua
sendo editada no Godot.

## Como se joga

| tecla | o quê |
|---|---|
| `WASD` / setas | andar |
| `Shift` | correr |
| `C` | agachar e levantar — agachado você não faz barulho, e atrás de cobertura baixa (carro, entulho, sacos) o zumbi não te vê; anda mais devagar |
| `E` (segurar) | vasculhar um móvel ou o corpo de um zumbi, pegar pedra do chão (e o que você largou), entrar em casa |
| scroll do mouse | trocar o que está na mão: a arma, a pedra, a garrafa |
| mouse | mirar |
| botão esquerdo | usar o que está na mão: com a arma, atirar; com a pedra ou a garrafa, segurar para mirar mais longe e soltar para jogar |
| `Q` | trocar de arma, entre as que você tem. Com uma só, não faz nada |
| `Tab` | abrir a mochila: o item da missão que você carrega e o cinto (armas e balas). `W`/`S` escolhem a linha, `E` larga no chão. O jogo não para |
| `M` | abrir o mapa: só o que você já viu, o resto debaixo da neblina, com o objetivo marcado; o scroll aproxima, `M` ou `Esc` fecha. O jogo não para |
| `Esc` | **a pausa**, na rua e na casa: Continuar, Volume, Como se joga, Voltar ao título e Sair do jogo. Setas e `Enter`, ou o mouse. Voltar ao título pede confirmação e não perde a partida: o "Continuar" volta à manhã do dia (ou ao começo da noite, na casa). Com a mochila ou o mapa abertos, o `Esc` fecha a tela e não pausa |
| `E` / `Esc` na cena inicial | `E` completa o texto que está sendo escrito, ou passa para o próximo; `Esc` pula a cena e vai direto para a rua |
| `F9` | **só em teste**: a tecla de anotação do playtest. Grava a tela e uma linha de contexto (dia, hora, missão, posição) na pasta `anotacoes-zumbi` da Área de Trabalho — ver `anotacao.gd` |

O dia começa com você na calçada, em frente à sua casa. O dia tem 420 s de luz
(07:00 às 19:00) e **vasculhar gasta luz em dobro**. Volte à porta de casa antes
de anoitecer e segure `E` nela: só entra em casa o que passou por ali.

**O jogo é guiado** (30/11/2026). O dia 1 é o tutorial; do dia 2 em diante o
rádio dá **uma missão por dia**: o que buscar e onde, com o objetivo no alto da
tela e uma seta apontando. Primeiro a farmácia, depois o hospital, onde o
doutor dá a receita da cura; daí um ingrediente por dia — **água benta, cachaça
e melancia** —, que só vale quando entra em casa pela porta; e no fim os três
voltam ao doutor, que entrega a cura. Dada a ela, no quarto, a partida está
ganha. O prazo é de **10 dias**: o caminho usa sete, e cada dia que dá errado
(cair, amanhecer na rua, perder o que carregava) repete a missão e come a
folga.

Você começa armado, com uma **Beretta 9mm** e um pente — menos na partida que
começa pelo título, em que o **tutorial** dá a arma no fim do dia 1. O que o
vasculho rende são **balas**, **garrafas** e o **item da missão** do dia, que
está num móvel marcado em âmbar — e no chão há **pedras** para pegar. Pedra e
garrafa se jogam para chamar o zumbi para longe: onde cai faz barulho, e o
zumbi perto vai ver. O que cada móvel rende está em `Construcao.RENDE`
(proposta). **O barulho:** correr perto de um zumbi o chama, andar colado
também; agachado, nunca.

**Os zumbis não são todos iguais.** São cinco tipos, e dá para saber qual é
qual de relance, pela cor, pelo tamanho e pela luz que cada um joga no chão (a
vista dele): o **comum**, o **podre** (azulado, lento e fraco), o **corredor**
(vermelho: te alcança andando, não correndo), o **vigia** (amarelo: a luz dele
é maior, e quando te vê chama os outros de longe) e o **parrudo** (grande e
escuro: não se enfrenta com a 9mm, se contorna). No dia 1 só há comuns; os
outros entram com os dias. Agachado atrás de cobertura baixa, a luz deles para
na cobertura: o que a luz não alcança, eles não veem.

Pegar o item da missão toca um som e mostra o nome dele por cima de você;
missão fechada na rua mostra **"Missão cumprida"**; e o rádio dá um chiado
antes de falar.

Dentro de casa é **só mouse**: o que dá para usar acende quando o mouse passa, e
clicar numa porta leva ao cômodo dela. Na primeira noite é preciso ver a
Letícia no quarto antes de dormir. O sofá encerra a noite.

## O que existe hoje

- **A rua** é jogável de ponta a ponta: mapa de 550 × 318 m traçado do desenho
  do João (`design/urussanga.png` — a cidade inteira, da floresta à prisão, com
  cada prédio nomeado), vasculhar, zumbi, relógio, mochila, armas, e o dia
  fechando pela porta de casa. Cada mancha do desenho virou polígono de chão
  ou retângulo de prédio; o detalhe feito um a um está na região do tutorial,
  e o resto do mapa sai por regra.
- **A campanha** (30/11/2026, decisão do João: "mata esse esquema de
  documentos") é o jogo do dia 2 em diante, guiado pelo rádio — `rua/campanha.gd`
  roda a missão do dia e `rua/falas_da_campanha.gd` tem o texto. São seis, uma
  por dia, e cada uma tem um lugar e uma virada só:
  - **a farmácia** — o antiácido do Antônio, entregue no portão dele em troca
    de um pente. É a primeira saída do bairro: um zumbi de posto na avenida,
    em que atirar é o jeito fácil, e o rádio diz o que o tiro custa;
  - **o hospital** — dois comuns de posto na porta e três entre os carros; lá
    dentro, o **Dr. Anderson Farias**, que manda mostrar os dentes, dá a
    receita, faz um curativo (vida cheia) e entra no rádio. A "esposa" dele
    fica atrás de um biombo;
  - **a água benta** — a Igreja cheia deles, doze **podres** em fileiras,
    virados para o altar. A pia fica no fundo: só se chega agachado, pelo
    corredor lateral, com os bancos de cobertura;
  - **a cachaça** — a garrafa está com o Zé, o zumbi de avental do Bar do Zé,
    que é um **parrudo**: é matar e vasculhar o corpo. São treze tiros de 9mm
    ou quatro da Doze 2 canos de perto, e é por isso que o Antônio dá a Doze
    naquela manhã, com oito cartuchos;
  - **a melancia** — na banca do vendedor, a missão mais longe. Carregando, você
    não corre nem usa as mãos; largar pela mochila devolve os dois;
  - **a entrega** — os três ingredientes saem de casa na mochila; a porta do
    hospital agora tem um **parrudo** e um **vigia** (o caminho rente à parede
    continua fora da vista dos dois); o doutor prepara a cura e apresenta a
    esposa, a **Vassília**: uma vassoura de peruca. A cura vai para casa, e a
    noite é dela.

  O item da missão é reposto a cada dia em que ela repete, então perder o dia
  nunca deixa a partida sem saída. A rua piora com os dias, na medida do prazo
  de 10, de dois jeitos: tem **mais zumbis** (+9 % dos pontos do mapa no dia 2,
  +53 % no dia 7; a noite traz 14 no dia 1 e 21 no dia 7) e tem **zumbis
  piores** (a mistura de tipos de cada dia, abaixo). **Ninguém jogou a campanha
  inteira à mão ainda** — a dificuldade de cada missão e todos os números são
  proposta.
- **Os tipos de zumbi** (30/11/2026, a pedido do João: "tipos de zumbis
  diferentes e mais fortes ou fracos pra termos dificuldade escalável"). A arte
  é a mesma folha para todos; o que separa um do outro é a tinta, o tamanho e o
  cone da vista. **Os números moram numa tabela só, `Zumbi.TIPOS`, em
  `rua/zumbi.gd`** — é lá que se mexe:

  | tipo | vida | dano | persegue | vista | chama a horda de | tiros (9mm / Doze de perto) | como se reconhece |
  |---|---|---|---|---|---|---|---|
  | comum | 100 | 12 | 82,5 | 260 px, 110° | 350 px | 5 / 2 | o de sempre, número por número |
  | podre | 60 | 8 | 60 | 220 px, 100° | 260 px | 3 / 1 | azulado e pálido; abaixo do comum em tudo |
  | corredor | 60 | 10 | 165 | 260 px, 110° | 350 px | 3 / 1 | avermelhado; mais rápido que você andando (140), mais lento que correndo (230) |
  | vigia | 60 | 8 | 82,5 | 360 px, 140° | 600 px | 3 / 1 | amarelado, com o cone maior |
  | parrudo | 260 | 30 | 66 | 240 px, 110° | 350 px | 13 / 4 | uma vez e meia o tamanho, escuro; mais lento que o comum |

  **A mistura de cada dia é o botão da dificuldade** (`Zumbi.MISTURA_POR_DIA`,
  uma linha por dia; a última vale dali em diante). O tipo de cada zumbi da rua
  e da noite sai dela, com um gerador próprio de semente fixa por ponto e dia —
  o mesmo ponto dá o mesmo tipo no mesmo dia, e o sorteio dos móveis não muda:

  | dia | comum | podre | corredor | vigia | parrudo |
  |---|---|---|---|---|---|
  | 1 (o tutorial) | 100 % | — | — | — | — |
  | 2 | 60 % | 40 % | — | — | — |
  | 3 | 55 % | 30 % | 15 % | — | — |
  | 4 | 50 % | 20 % | 20 % | 10 % | — |
  | 5 | 45 % | 10 % | 20 % | 15 % | 10 % |
  | 6 | 40 % | 5 % | 25 % | 15 % | 15 % |
  | 7 em diante | 35 % | — | 25 % | 20 % | 20 % |

  Os zumbis de posto não saem da mistura: o tutorial põe comuns, e a campanha
  escolhe o tipo de cada um (as constantes no alto de `rua/campanha.gd`).
  **O cone mostra o que ele vê de você como você está**: cada raio para em
  parede e chapa e, com você agachado, também na cobertura baixa — dentro da
  igreja, o cone de cada fiel acaba no banco da frente.
- **O retorno e a pausa** (30/11/2026). `rua/retorno.gd` só escuta, sem mudar
  regra: item de missão na mochila toca um som e sobe o nome dele por cima do
  jogador; missão fechada na rua mostra a faixa "Missão cumprida"; a cura
  mostra a faixa dela; arma nova toca o engatilhar. O rádio chia antes de
  falar. O `Esc` abre **a pausa** (`pausa.gd`), na rua e na casa, com volume e
  o "Como se joga" do título. Os três sons novos são **marcadores
  sintetizados**, como os do arremesso, e ninguém os ouviu ainda.
- **Os lugares das missões são marcos** (30/11/2026): a campanha manda o
  jogador a cinco prédios fora da região do tutorial, e cada um se reconhece de
  longe, por fora (por dentro eles foram mobiliados em 01/12/2026, mais abaixo)
  (`rua/arquitetura.gd`). O **Hospital** é de tijolo, três andares de janelas
  em fileira, letreiro com cruz vermelha, cruz pintada na laje do lado da
  entrada e letreiros em pé no telhado; a **Farmácia**, branca de barrado
  verde, com vitrines saqueadas e cruz verde na quina da laje; a **Igreja** tem
  oitão, rosácea, vitrais, porta alta em arco, cruz no alto, torre sineira e,
  por dentro, o altar na parede do fundo; o **Bar do Zé**, fachada amarela, com
  mesas, guarda-sóis, engradados e garrafas no pátio; e o **Vendedor de
  melancia** tem a banca de lona listrada com as melancias empilhadas, a placa
  com seta na calçada e "MELANCIA" na fachada e no telhado.
- **A interface da rua é desenhada** (01/12/2026, pedido do João jogando:
  "quero uma hud muito mais bonita e visual, e mesma coisa com o inventário").
  `rua/hud.gd` desenha o dia com um marcador por dia do prazo, a luz do dia
  como trilha do sol à lua, os três ingredientes da cura em slots, o objetivo
  numa placa que pula quando muda, a vida em barra (com rastro e tremor no
  golpe) e a mão em três slots — a arma com o sprite e as balas contadas, a
  pedra e a garrafa. A mochila aberta (`rua/tela_da_mochila.gd`, `Tab`) mostra
  os itens de missão em slots, o cinto e a ficha do que está escolhido. **A
  fala de rádio** (`rua/caixa_de_fala.gd`) tem cor própria, aba "RÁDIO" com
  equalizador e retrato em visor. O traço comum está em `rua/interface.gd` e
  os 22 ícones em `rua/arte/hud/icones.png`, desenhados por
  `design/desenhar_hud.js`. Os Labels antigos da HUD continuam na cena com o
  texto de antes, invisíveis: as ferramentas de conferência leem.
- **A porta de cada prédio** (01/12/2026: "a porta, não tá nem um pouco
  perceptível, nem de dentro ou de fora"). Toda entrada fala a mesma língua, em
  três camadas. **No chão** (`rua/portas.gd`, desenhado pelo
  `rua/detalhes_da_rua.gd`): a calçada de entrada e o capacho do lado de fora,
  a soleira clara no vão, os batentes e, do lado de dentro, as duas folhas
  abertas e o claro do dia entrando; os vãos entre cômodos ganham batente
  também. **Em cima** (`rua/marquise.gd`, um nó por prédio): a marquise sobre a
  porta que o telhado esconde — alpendre de telha na casa, lona listrada no
  comércio, chapa no galpão —, que fica transparente com o jogador embaixo.
  **Na fachada sul** (`rua/telhado.gd`): a porta de frente, aberta, com batente
  claro e marquise. A porta da sua casa (`rua/entrada_de_casa.gd`) é a única
  com luz acesa: o claro âmbar em leque, as arandelas, a placa "SUA CASA" e,
  com você na porta, a tecla E desenhada. A casa selada do Antônio não tem
  nada disso. É só desenho: colisão, largura do vão e navegação não mudaram.
- **Os lugares das missões por dentro** (01/12/2026: "o interno da farmácia é
  só um galpão gigante sem nada e esses itens não tão numa posição certa"). A
  Farmácia, o Hospital, a Igreja, o Bar do Zé e o barraco do vendedor de
  melancia têm mobília escrita à mão em `rua/arquitetura.gd`, como os prédios
  da região do tutorial: a farmácia com balcão de atendimento, gôndolas, caixa
  e depósito; o hospital com recepção, enfermaria e sala de curativos; o bar
  com o balcão e a sinuca; a igreja com os bancos e o confessionário. O que a
  campanha põe em cada um (a maca da Vassília e o doutor, o Zé, os fiéis e a
  pia) tem lugar guardado, anotado no comentário de cada prédio. Os enfeites
  são por regra (`rua/enfeite.gd`), e a prateleira, o arquivo e a maca foram
  redesenhados de frente por `design/desenhar_mobilia.js`. Móvel de prédio com
  porta a leste ou a oeste não gira mais: mostra o lado. **A geladeira do
  salão da Cover Pizzaria saiu.** A identidade dos móveis mudou
  (`Mapa.IMPRESSAO_ESPERADA`, versão 11 do mapa).
- **A arma na mão tem postura** (01/12/2026: "ela só tá grudada na mão dele
  sem nenhuma física ou lógica"). As oito armas foram redesenhadas maiores
  (`design/desenhar_armas.js`; a pistola tem 18 px, o fuzil 46) e a ficha em
  `rua/arma.gd` diz, em pixel do desenho, onde ficam a mão, o apoio da outra
  mão, a boca do cano e a janela do estojo. Andando, a arma vai **baixa**, de
  cano para o chão; **mirando** — botão direito segurado, ou o tiro e meio
  segundo depois dele — ela sobe para o peito e segue o mouse de forma
  contínua. O `rua/bracos.gd` desenha os braços do ombro até a empunhadura
  (uma mão na curta, duas na longa) e a arma fica na mão do lado para onde
  aponta. O tiro tem **mola**: a arma recua e o cano sobe na hora,
  proporcional ao `coice` da ficha, e voltam amortecidos; trocar de arma (`Q`)
  tem gesto. Nada disso muda regra: de onde o tiro sai, dano, alcance e
  estrondo são os de antes. **Números de postura e de mola são proposta.**
- **A segunda passada do mesmo dia** (01/12/2026, João: "imagino que tenha
  mais trabalho a ser feito; se sim pode seguir com ele") foi sobre o que
  ficou fraco na primeira:
  - **A casa.** O quarto do primeiro dia é limpo de verdade: nos três
    primeiros degraus o `design/sujar_quarto.js` alisa o grão da foto, limpa
    as paredes, abre as sombras, acende o abajur e pinta as correntes de aço,
    que enferrujam com os dias (antes, cor de ferrugem, pareciam sangue na
    parede). A interface da casa fala a língua da rua (`rua/interface.gd`): o
    marcador da noite é o painel do dia da HUD, a caixa de fala e as escolhas
    têm o painel e o âmbar, o que está sob o mouse acende com o nome numa
    placa, e o que se clica tem uma pista pequena que pulsa. **As três telas
    de fim** (`fim_de_jogo.gd`) ganharam um porta-retrato com o quarto e ela,
    desenhados pelo `casa/desenho.gd`. Ela respira por inteiro e balança
    devagar entre um quadro e outro.
  - **A arma.** Mirando para o norte a mão sai para o lado do capuz e o cano
    passa ao lado da cabeça, em vez de sumir atrás dela; a arma só troca de
    mão quando a mira passa uns 15 graus para o outro lado. Agachado, os
    ombros descem e a pistola erguida fica abaixo do queixo. **A Doze 2 canos
    abre** depois do segundo tiro de cada par (`dobra` na ficha): os canos
    caem, os cartuchos saltam e ela fecha dentro da espera dela, com o som de
    carregar — só desenho e som. O arremesso usa o mesmo braço de dois ossos.
    O Antônio continua com a animação da folha dele.
  - **A interface da rua.** Dentro de um prédio com a porta fora da tela, a
    HUD mostra **a seta de saída**. Com a melancia nos braços, o canto da mão
    diz "mãos ocupadas". A mochila quebra o cinto em linhas quando há mais
    armas e calibres do que cabem numa fila. **O mapa do `M`** usa o painel
    da mochila, traz o objetivo de hoje no cabeçalho e a legenda com ícones;
    **o lugar da missão aparece sempre**, com alfinete e nome, mesmo debaixo
    da neblina (decisão da frente, o João pode vetar).
  - **O que uma revisão de código achou e foi consertado:** a pausa não
    calava a voz de quem falava (o tween que a calava não anda com o tempo
    zerado); com o mapa aberto o botão esquerdo atirava e o direito erguia a
    arma; a porta de casa aceitava o `E` com a mochila ou o mapa aberto e
    acabava o dia; a manhã repetida antes do hospital repetia a mesma fala; e
    a ficha da Doze estourava o painel da mochila.
  - **Um robô jogou a partida inteira** entrando em casa pelo caminho do
    jogador: o sofá não deixa dormir na primeira noite sem a visita ao
    quarto, a transmissão espera a farmácia fechar e toca uma vez só, a cura
    se dá no quarto e a partida seguinte começa zerada. Na rua ele é levado
    aos lugares: confere regra e sequência, não dificuldade.
- **A terceira passada do mesmo dia** (01/12/2026, à noite) veio de dois
  recados do João, jogando:
  - **"Faz as caixas de fala ocuparem a faixa inteira de parte de baixo da
    tela, mas sendo menos altas."** As quatro caixas de fala do jogo viraram
    uma faixa de borda a borda, colada no pé da tela, com um fio da cor de
    quem fala em cima. Na rua (`rua/caixa_de_fala.gd`) ela tem 150 px de
    altura (eram 222, num vão de 744 px entre os cantos da HUD), o retrato
    tem 128 px, o dobro exato do desenho, e todas as falas cabem em duas
    linhas. Como a faixa passa por onde ficam a vida, a mão e a mochila, **os
    cantos de baixo da HUD sobem para cima dela** enquanto ela está na tela
    (`rua/hud.gd`), e descem quando fecha: pelo rádio o jogo segue, e a vida
    tem que continuar à vista. A aba "RÁDIO" foi para o meio da faixa. Na
    casa (`casa/casa.gd`) a caixa era um bloco de 484 px no canto, que
    crescia para cima; agora é a faixa, com as escolhas lado a lado embaixo
    do texto. O rádio da casa (`casa/painel_do_radio.gd`) tem 156 px de
    altura (eram 256), e a caixa da abertura é a tarja de baixo inteira.
  - **"A animação do personagem jogando pedra e garrafa tá deixando ele com
    3 braços."** O braço erguido era desenhado por código e o do desenho
    continuava caído do lado do corpo: o remendo só cobria a mão. Pintar por
    cima não apaga silhueta, então são duas saídas (`rua/bracos.gd`). **De
    frente e de costas**, o braço que o código ergue **some do desenho**: um
    shader no boneco apaga os pixels dele, lidos de uma máscara
    (`rua/arte/jogador/bracos.png`) que o `design/apagar_bracos.js` gera
    achando o braço em cada quadro. **De lado e na diagonal**, o braço do
    desenho fica por cima do tronco e apagar abriria um buraco: ali quem joga
    é **o braço de trás**, desenhado atrás do boneco, e o desenho não é
    tocado. O mesmo defeito existia, mais discreto, com a arma erguida de
    frente e de costas, e saiu junto: a curta apaga o braço dela, a longa os
    dois. De quebra, **agachado, a garrafa parada era desenhada em cima do
    rosto** olhando para a esquerda: o rosto abaixado entrava na tabela das
    mãos (`design/achar_as_maos.js`), e não entra mais.
- **Nada do que entrou em 01/12/2026 foi jogado antes de entrar**: HUD,
  portas, interiores, arma, casa e música foram conferidos por foto parada e
  pelas ferramentas de conferência. Animação, ritmo e som são proposta.
- **A casa** (`casa/casa.tscn`): ponto e clique em primeira pessoa no molde de
  *No, I'm Not a Human*, **em cima das fotos que a equipe tirou e pixelou**
  (16/10/2026) — entrada, sala (vista da TV e vista do sofá, virando entre
  elas), corredor, cozinha e quarto; sem porão. Ela fica presa no quarto,
  acorrentada à cabeceira, e ele dorme no sofá. A noite abre dizendo o que
  entrou pela porta, ou o que ficou na rua. **A primeira noite é da Letícia**
  (01/12/2026, João: "o diálogo da cura não deveria vir no primeiro dia, o
  jogador nem teve o choque de ver a situação da namorada ainda"): a abertura
  leva ao quarto, a primeira visita tem texto próprio e o sofá não deixa
  dormir sem vê-la. **A transmissão do doutor** só toca na noite em que a
  missão da farmácia fecha, véspera do hospital, num **painel de rádio**
  próprio (`casa/painel_do_radio.gd`: retrato, selo, onda, texto com voz), o
  mesmo do rádio clicado. O rádio muda com o ponto da campanha, a TV tem um
  boletim por dia, a foto tem legenda, a **bancada da cozinha mostra os
  ingredientes** que já chegaram, e com a cura em casa o quarto oferece dá-la.
  **Saíram o exame por parte do corpo e a energia da noite** (01/12/2026:
  "tira essa mecânica de examinar"): o estado dela está no desenho e num texto
  ao entrar no quarto (`casa/ela.gd`), e clicar nela oferece "falar com ela".
  **Ela e o quarto têm 6 degraus** e pioram nos dias 2, 4, 6, 8 e 10: ela é a
  folha `casa/arte/ela.png` (88 × 128 por quadro, 8 quadros por degrau, de
  `design/desenhar_ela.js`), animada em `casa/desenho.gd` — vira o rosto para
  quem entra, respira, pisca, treme e puxa as correntes, cada vez mais; o
  quarto é `casa/arte/quarto_0…5.png`, de `design/sujar_quarto.js`, da cama
  feita ao quarto destruído. Todo o texto está em `casa/falas_da_casa.gd`,
  escrito como versão final a pedido do João, para ele ajustar. Desenhos por
  regra, ritmo e textos são proposta.
- **O áudio entrou** (20/10/2026), com os sons da pasta `sons` do Drive da
  equipe: música no menu, tiro de cada arma, estojo, impacto, clique sem bala,
  engatilhar ao trocar (`Q`), passos (na rua e no piso de dentro), ambiente
  dentro dos lugares e na casa, gemido do zumbi (de onde ele está), dano,
  porta, geladeira, botão sob o mouse e o game over. As vozes de
  `personagens/` tocam enquanto a fala é escrita (o Antônio, o protagonista e,
  com a gravação "veterano", o doutor); ficou de fora
  `NAO_USAR_MOMENTANEAMENTE`. **Volumes são proposta** — estão todos em
  `Som.VOLUME`. **A música do jogo** (01/12/2026, pedido do João) é um tema só,
  o dela, em quatro arranjos: piano na cena inicial, pizzicato na rua,
  caixinha de música na casa e a harmonia em maior na vitória. É **sintetizada
  por regra** (`design/sintetizar_musica.js`) e **ninguém ouviu antes de
  entrar**: é marcador, como os outros sons sintetizados. No mesmo dia saíram
  os gemidos de zumbi da cena inicial. As fotos da casa ficam em
  `casa/arte/<cômodo>.png`
  (1280 × 720, cortadas em 16:9 de `design/casa-equipe/` por
  `design/casa_fotos.js`); o quarto é a foto da equipe refeita macabra
  (gerador + `design/sujar_quarto.js`).
- **O tutorial se passa na região rosa** em volta da sua casa (21/10/2026, a
  pedido do João). Ela é cercada pelo caos, não por bloqueio oficial — carros
  jogados, ônibus tombado, caçamba, entulho —, e o cerco **fica fechado no dia
  1**. Com a campanha, do dia 2 em diante, **as saídas abrem**
  (`Mapa.cerco_aberto`): somem a linha de entulho e o que atravessava a rua em
  três bocas — a rua que sobe, a rua nordeste e a avenida para o noroeste —, e
  o resto do cerco fica de cenário. Lá dentro ninguém corta terreno: cada lote
  tem muro, grade, alambrado, tábua ou tapume, e cada material diz se deixa ver
  e atirar através (`rua/camadas.gd`). Com você dentro, a noite traz a horda
  para dentro do cerco. **A peça sem arte do PixelLab ainda sai cinza.** A casa
  colada a leste da sua é a do Antônio, o vizinho do roteiro do tutorial
  (`design/narrativa.md`): selada, ninguém entra.
- **A cena inicial** (21/10/2026, a pedido do João: "uma cutscene no começo do
  jogo, sem ser na arte do jogo") vem entre a escolha do modo e a rua: seis
  quadros — a fuga pelo túnel, o zumbi rastejante, a mordida, o Fabiano levando
  a Letícia no colo, a chegada em casa e a promessa na cama —, contados numa
  caixa de texto em terceira pessoa, com o texto aprovado por ele e fechando
  com o Fabiano indo atrás da cura. **A arte é do Renan**, aprovada pelo João
  em 21/10/2026, e foi feita a partir do storyboard dele, que era só o
  conceito. Do quadro 1 para o 2, que têm o mesmo enquadramento, a troca é uma
  fusão sem escurecer: o zumbi rastejante aparece na mesma cena.
- **O tutorial** (21/10/2026, entrega de 22/10) é a partida que começa pelo
  título, no dia 1, desarmado: a cena de abertura (você anda pela
  calçada na frente da sua casa, um zumbi sai correndo do terreno ao lado, você
  foge para a rua e o Antônio abre o portão e o mata), a
  conversa no portão (o roteiro do João: o susto, o portão fechando, o rádio
  por cima do muro e o favor em troca de uma arma), a apresentação pelo rádio
  (você é o Fabiano; ele, o "Rei do Apocalipse"), o caminho até a Cover
  Pizzaria, em que cada aula vem de um obstáculo de zumbis de posto e toca uma
  de cada vez, quando a de antes acabou (como eles veem, o barulho e agachar,
  o aviso da porta, pegar a pedra, arremessar para tirar o zumbi da porta), a
  piada do pepperoni na chegada, o vasculho, e a volta ao portão, que dá a
  9mm; ali o Antônio manda você se trancar em casa antes de escurecer, o
  tutorial acaba e **a campanha começa na manhã seguinte**. A conversa do
  portão é o roteiro do João; as aulas do caminho e a volta ao portão são
  proposta, no estilo que ele pediu.
- **A arquitetura** (21/10/2026, a pedido do João: "que o restaurante realmente
  se pareça com um restaurante, que as casas não sejam só quadrados iguais").
  Todo prédio tem telhado de verdade e a fachada sul de frente, na vista
  inclinada dos muros. Os da região do tutorial foram feitos um por um
  (`rua/arquitetura.gd`): casas em L com varanda, garagem e área de serviço,
  oitão com a porta, a casa-búnquer do Antônio, a Delegacia em L com bandeira, o
  Prédio abandonado de quatro andares com a quina desabada, e a **Cover
  Pizzaria** (era o Restaurante) com toldo, deck, salão de toalha xadrez e
  forno a lenha. As ruas de lá ganharam faixa, poste com fiação, bueiro,
  mancha e lixo. Tudo por regra, sem custo de geração.

## As regras que o código implementa

- **Cada dia é uma fase, com uma missão só** (30/11/2026). As missões vêm na
  ordem de `Travessia.MISSOES` — farmácia, hospital, água benta, cachaça,
  melancia, entrega —, e a de amanhã só é a próxima se a de hoje fechou
  (`Travessia.missao_feita`); senão o dia seguinte repete a mesma, e quem anda
  é só o prazo. A farmácia fecha na entrega ao Antônio e o hospital na conversa
  com o doutor; os ingredientes e a cura fecham quando **entram em casa pela
  porta**.
- **A partida acaba na vitória ou na derrota** — ver `fim_de_jogo.gd`. A cura
  em casa é a vitória, e vem antes do prazo: dada a ela no último dia, ainda
  ganha. Passar do último dos **10 dias** sem a cura é a derrota, apresentada
  em paródia de final feliz de casal. O caminho da campanha usa sete dias; os
  três de folga são os que podem dar errado.
- **O item da missão volta para onde estava.** Perdido num dia que deu errado,
  ou largado no chão, ele é reposto no lugar dele a cada dia em que a missão
  repete — perder o dia nunca deixa a partida sem saída. **Os ingredientes
  ficam em casa**: no dia da entrega a rua põe os três na mochila e só os tira
  da bancada quando o doutor recebe; e, se a cura se perder no caminho, o
  doutor dá outra dose.
- **Dois modos, escolhidos na tela de título** (15/10/2026): na **campanha**,
  cair sem vida na rua custa o dia — você acorda em casa sem o que carregava;
  no **hardcore**, cair acaba a partida, com uma terceira tela de fim no mesmo
  tom de paródia. É a única diferença entre os dois (`Travessia.modo`); as
  missões são as mesmas nos dois.
- **A core mechanic é vasculhar sob pressão**, e a pressão vem de três lugares
  em cima da mesma ação: o zumbi cobra tempo, o relógio cobra luz e o prazo
  cobra dia. Nenhuma missão traz mecânica nova: cada uma recombina o que o
  tutorial ensinou (andar e correr, agachar, vasculhar, arremessar, atirar,
  voltar para casa) — a da melancia tira dois verbos em vez de pôr um. (A
  quarta pressão, as 12 vagas da mochila cobrando escolha, saiu em 30/09/2026
  junto com o loot genérico: vaga que nunca falta não é regra.)
- **Há vida; não há fome nem água.** A camada de sobrevivência saiu do jogo em
  16/09/2026, por decisão de mesa, e a vida voltou em 30/09/2026 a pedido do
  João, como era: 100 pontos, cada toque do zumbi comum tira 12 (o do podre e
  o do vigia, 8; o do corredor, 10; o do parrudo, 30), e zerar acaba o dia
  na força — você acorda em casa de vida cheia, e a mochila fica na rua. O toque
  também empurra e interrompe o vasculho. Fome e água continuam fora.
- **O mundo esvazia e não repõe.** Móvel vasculhado ontem nasce vazio hoje —
  balas e garrafas não voltam. A exceção é o item da missão, que a campanha
  põe de novo no móvel a cada dia em que ela repete.
- **A porta da fachada é a única entrada da sua casa.** Ela é sólida e fecha o
  vão inteiro: não se atravessa a pé. O único jeito de entrar é segurar `E`
  nela — e o que se entra é a cena da casa, não o interior do prédio. É por isso
  que o jogador nasce na calçada, e é a única construção do mapa assim.
- **Só entra em casa o que passou por essa porta.** Amanhecer na rua ou cair
  sem vida custa o dia e o que estava na mochila não entra: a casa diz o que
  ficou na rua, e é preciso buscar de novo. Menos os ingredientes que já
  estavam na bancada (o dia da entrega): esses não se perdem, saem de novo na
  mochila no dia seguinte, e a queda e a casa dizem isso
  (`Travessia.perdido_na_rua`). São os três únicos jeitos de um
  dia acabar (no hardcore, cair acaba a partida em vez do dia).
- **A mochila carrega o item da missão** (30/11/2026): o antiácido, a água
  benta, a cachaça, a melancia, a cura. Tudo o que o vasculho rende e não é
  bala (vai para o cinto) nem pedra ou garrafa (vão para a mão) entra nela, sem
  limite de vaga. Dá para largar no chão e pegar de volta. O móvel, a pilha ou
  o corpo que guarda um item de missão tem uma **marca âmbar** em cima.
- **A melancia tira o correr e a mão.** Enquanto ela está na mochila, na missão
  dela, você não corre e não usa arma, pedra nem garrafa; largá-la pela mochila
  devolve tudo, e ela fica no chão para pegar de novo. No dia da entrega vai
  amarrada nas costas e não pesa.
- **Você começa armado, com uma Beretta 9mm e um pente** (30/09/2026) — na
  partida que começa pelo título, é o tutorial que dá a arma. Balas são
  equipamento: não ocupam vaga e não se perdem no dia que deu errado. O zumbi
  comum tem 100 de vida e o tiro da Beretta tira 20 — cinco tiros (05/10/2026:
  vida e dano se contam em unidade de vida, não em balas; a vida de cada tipo
  está em `Zumbi.TIPOS`) — e o tiro chama a horda.
  O corpo fica 60 s no chão, ou até o fim do dia se carregar algo, e se
  vasculha como um móvel; hoje só um zumbi carrega alguma coisa, o Zé, com a
  cachaça. **Arma se ganha em missão** (30/11/2026): a ficha tem oito (lista do
  João, 05/10/2026: Revólver 38, Beretta 9mm, Doze 2 canos, Benelli semiauto,
  CTT40, Fireagle 9mm, Fall e M4), sempre na mão como sprite à parte, mas no
  jogo de hoje só duas aparecem — a Beretta e a **Doze 2 canos**, que o
  Antônio dá na manhã da cachaça com oito cartuchos —, e o `Q` troca entre as
  que estão em `Travessia.armas`. Os números de cada uma são proposta. **A
  munição é por calibre** (05/10), e a caixinha do vasculho só sai **do
  calibre de arma que você tem** (proposta de 30/11; voltar aos seis é uma
  linha em `cenario._calibres_do_vasculho`); a HUD mostra as balas da arma na
  mão e a tela da mochila lista o cinto inteiro.
- **A rua piora com os dias, na medida do prazo** (30/11/2026): os zumbis a
  mais se espalham pelo mapa inteiro, e não mais em volta de casa, porque a
  campanha manda o jogador para longe — +9 % dos pontos no dia 2, +53 % no dia
  7, +80 % no último; e a noite traz 14 no dia 1 e 24 no último
  (`Cenario.zumbis_a_mais_no_dia` e `zumbis_da_noite_no_dia`, calibradas em
  `Travessia.PRAZO_DA_CURA`). O caminho a pé de casa ao Hospital, que corta
  por dentro das quadras, tem seis pontos de zumbi só dele em
  `Mapa.ZUMBIS_NA_RUA`, a uns 250 px de um lado e do outro: a vista deles cruza
  o caminho, sem nenhum parado em cima dele.
- **O zumbi tem tipo, e o tipo é a outra metade da dificuldade** (30/11/2026).
  Cada zumbi é instância de um dos cinco de `Zumbi.TIPOS` (`ser(tipo)`): a
  vida, o dano do toque, a velocidade vagando e perseguindo, o alcance e a
  abertura da vista, de quão longe chama a horda ao te ver, a escala e a tinta.
  O comum é o zumbi de antes, número por número. Três restrições seguram a
  tabela, e o `conferir_zumbi` cobra as três: o **corredor** persegue entre o
  seu andar e o seu correr; o **podre** fica abaixo do comum em tudo; o
  **parrudo** aguenta mais e é mais lento que o comum. Quem escolhe o tipo dos
  zumbis da rua e da noite é a mistura do dia (`Zumbi.MISTURA_POR_DIA`, o dia 1
  só comum); quem chama `cenario._criar_zumbi` sem dizer o tipo recebe um
  comum, em qualquer dia. A audição não varia por tipo: todos ouvem passo e
  tiro igual, e a caixa de colisão do parrudo é a dos outros — só o desenho é
  maior.
- **O cone é a regra desenhada.** Ele mostra o que o zumbi vê de você como você
  está: para em parede e chapa sempre, e na cobertura baixa só com você
  agachado. De pé, o cone passa por cima do carro, porque de pé ele te vê por
  cima do carro.
- **A pausa para a árvore e o tempo.** O `Esc` põe `get_tree().paused` e
  `Engine.time_scale = 0`: o tutorial e a campanha rodam com a árvore parada
  (a fala de perto para o jogo e eles esperam por ela) e contam o roteiro por
  timer e por quadro de física, então só com `paused` o roteiro andava sozinho
  por trás do menu. Ao fechar, a árvore volta ao estado em que estava ao abrir,
  e não a "rodando" — abrir a pausa no meio de uma conversa não solta o jogo.

## Os arquivos

O layout do mapa é **dado, não cena**: não existe `mapa.tscn`.

| arquivo | o quê |
|---|---|
| `travessia.gd` | autoload. O dia, o prazo de 10 dias, **a campanha** (a ordem das missões em `MISSOES`, qual está correndo, se fechou, os ingredientes que já estão em casa, a cura), as balas por calibre e as armas ganhas, o que entrou em casa hoje e o que ficou na rua — o **único** lugar onde a rua e a casa se encontram. É quem faz a campanha andar de manhã (`sair_para_a_rua`) e quem abre as saídas do bairro (`_acertar_o_cerco`) |
| `anotacao.gd` | autoload. **A tecla de anotação do playtest** (`F9`): grava a tela e uma linha em `notas.txt` (dia, hora do jogo, missão, cena, posição, vida, balas) na pasta `anotacoes-zumbi` da Área de Trabalho. Só fica ligada rodando pelo editor ou, no jogo exportado, com um arquivo `anotar.txt` ao lado do `.exe`; no build de entrega o `F9` não faz nada |
| `pausa.gd` | autoload. **A pausa** (30/11/2026): o `Esc` abre e fecha um menu por cima do jogo parado, na rua e na casa (não no título, na cena inicial nem no fim de jogo) — Continuar, Volume (o barramento mestre, de 0 a 10, guardado em `user://opcoes.cfg`), Como se joga (o texto lido do `titulo.tscn`, sem cópia), Voltar ao título (com confirmação; `Travessia.recomecar()`) e Sair do jogo. Para a árvore **e** o tempo (`Engine.time_scale = 0`), e devolve os dois como achou; com a mochila ou o mapa abertos, não abre |
| `som.gd` | autoload. **O áudio**: `Som.tocar("armas/Beretta")` para efeito, `Som.tocar_em(nome, ponto)` para o que sai de um lugar do mundo, `Som.musica` e `Som.ambiente` para os loops (com fade, atravessando a troca de cena), e o volume de cada som. Também **a voz da caixa de fala** (`Som.falar(voz)` / `Som.calar_a_voz()`): um trecho sorteado da voz enquanto a linha é escrita. Headless fica mudo |
| `som/` | os sons, na mesma árvore da pasta `sons` do Drive (raiz, `armas/`, `menu/`, `personagens/`), com os nomes sem acento; `arremesso/` e `retorno/` não vieram do Drive: são marcadores sintetizados por regra. As vozes de `personagens/` vieram em m4a, que o Godot não abre: estão convertidas para wav e cortadas nos trechos de fala de cada gravação (`vizinho_1`, `pp_1`, ...), com o volume igualado. Som novo = largar o arquivo aqui e chamar pelo caminho sem extensão; o som do tiro de cada arma é o `som` da ficha em `rua/arma.gd` |
| `design/urussanga.png` | **o desenho do mapa**, feito pelo João — a fonte de tudo o que está na rua |
| `design/tracar_desenho.js` | lê o desenho, separa cada cor numa classe (grama, mata, pavimento, asfalto, milho, terra, água; vermelho, marrom e cinza são prédio), apaga texto e linha fina e escreve o traçado. `node design/tracar_desenho.js`, sem dependência |
| `rua/mapa_tracado.json` | o traçado: polígonos de chão, retângulos de prédio, blocos sólidos e veículos, em px do desenho. **Gerado — não editar à mão** |
| `rua/mapa.gd` | **o que cada coisa é**: os ROTULOS (nome, tipo, a sua casa) apontados por coordenada do desenho, a ESCALA (24 px de mundo por px do desenho) e a montagem do mundo. O cerco do tutorial tem dois interruptores: `cerco_ligado` (ele existe) e `cerco_aberto` (30/11/2026: as peças marcadas com `"abre": true` em `BARREIRAS` e `BARRICADAS` saem, e dá para sair do bairro). `ZUMBIS_NA_RUA` são os pontos de zumbi soltos na rua, em px do desenho — os seis últimos ladeiam o caminho a pé de casa ao Hospital |
| `rua/construcao.gd` | as regras de uma construção qualquer (parede, vão de porta, quarto), que móvel vai em cada quarto e o que sai de um móvel (balas e garrafas, em `RENDE`); `e_item_de_missao` diz o que a mochila carrega — tudo o que não é munição nem coisa de arremessar. Desde 21/10/2026, a **planta com recortes**: cantos tirados do retângulo, e a casa vira L ou T — parede, piso, quarto e "estar dentro" seguem a forma (`recortes_de`, `contem`, `volumes_de`). Desde 22/10/2026, `vaos_internos`: os vãos de passagem das paredes de dentro, achados nas próprias paredes (vale para o banheiro também) |
| `rua/cenario.gd` | desenha o chão e gera colisão, móveis e árvores a partir do mapa; povoa a rua de zumbis, com **a escalada por dia** calibrada no prazo (`zumbis_a_mais_no_dia`, `zumbis_da_noite_no_dia`) e **o tipo de cada um** sorteado da mistura do dia (`Zumbi.tipo_sorteado`, semente por ponto e dia); `_criar_zumbi(onde, indice, tipo)` cria um, comum se o tipo não vier; sorteia o que cada móvel rende, com a caixinha de balas só do calibre de arma que ele tem (`_calibres_do_vasculho`); e põe no chão a pilha do que a mochila larga |
| `rua/vasculhavel.gd` | **a core mechanic**: barra que enche enquanto `E` estiver segurado. Desde 21/10/2026 o móvel sabe para onde olha (`olhando`): de frente é o desenho gerado (encostado na parede norte); de costas ou de lado, uma caixa na cor do desenho — nada mais gira. `receber(item)` põe um item nele, e o que guarda **item de missão** ganha uma marca âmbar em cima até ser vasculhado (30/11/2026) |
| `rua/jogador.gd` | andar e correr, e para onde ele olha (para onde anda; para o mouse enquanto atira) — quem lê a tecla de vasculhar é o próprio móvel. Agachar (`C`) toca o `agachado` da folha uma vez e para abaixado; andando agachado, o `agachado_andando` (PixelLab, 21/10/2026). `carregando_peso()` (30/11/2026): com a melancia na mochila, na missão dela, ele não corre |
| `rua/zumbi.gd` | **os tipos** (30/11/2026): `TIPOS` é a tabela dos cinco — comum, podre, corredor, vigia, parrudo —, com vida, dano, velocidades, vista, chamado, escala e tinta, e **é onde se mexe nos números**; `MISTURA_POR_DIA` é a fração de cada tipo em cada dia, o botão da dificuldade; `tipo_sorteado(semente, dia)` tira um tipo dela, `ser(tipo)` veste o zumbi do tipo, e `ameaca_do_tipo` dá o peso que as ferramentas somam. E o zumbi em si: visão em cone cortada por parede — e pela cobertura baixa quando o jogador está agachado, no que ele vê e no cone desenhado (24 raios, medidos só para quem está perto da tela) —, chamado de horda, toque que interrompe; a vida dele, o tiro que fere e o que derruba (corpo no chão, que se vasculha: o que estiver no `inventario` sai dali); o **posto** (`guardar`): o zumbi que o tutorial e a campanha põem parado olhando para um lado, até te ver ou ouvir; e `vestir(nome)` (30/11/2026): o avental e o nome em cima da cabeça do Zé, o único zumbi com nome |
| `rua/boneco.gd` | **a arte entrando**: lê a folha PNG + JSON que o PixelLab exporta e vira `AnimatedSprite2D`, uma animação por ação e direção (`andar_sul`, `vagar_noroeste`…), pé na caixa de colisão, escala 0,5 (20/10/2026: jogador e zumbi com metade do tamanho e da velocidade, câmera com zoom 2 — na tela o boneco fica como antes e o mundo, duas vezes maior). `mostrar()` para o que repete, `tocar()` para o que acontece uma vez (`atirar`, `dano`, `morrer`) — e devolve `false` se a folha não tem, para o código mostrar uma versão de graça. O jogador e o zumbi têm um |
| `rua/arte/<quem>/` | a folha de sprites de cada personagem, como o PixelLab exporta (PNG + JSON de layout): jogador com `andar`; zumbi com `vagar`, `toque` (ataque, 8 direções) e `morrer` (só no sul — o último quadro serve de morto no chão para as outras). **Gerada — não editar à mão**: retoque é no servidor |
| `rua/arte/armas/` | um PNG por arma (de 17 × 10 a 46 × 11 px desde 01/12/2026), desenhado à mão em texto por `design/desenhar_armas.js`; trocável, mantendo o pixel do cabo da ficha |
| `rua/chao.gd` | **o chão em tiles** (14/10): lê o raster dos vértices (`rua/chao_tracado.png` + `.json`) e os tilesets Wang de `rua/arte/chao/`, escolhe o tile de cada célula pelos quatro cantos e pinta o TileMap inteiro ao abrir, em menos de um segundo. Vem antes do Cenario na cena, que por isso não pinta mais os polígonos do chão |
| `rua/chao_tracado.png` + `.json` | a classe de chão de cada vértice da grade de 32 px, gerada por `design/rasterizar_chao.js` a partir do mapa traçado. **Gerado — rodar de novo quando o desenho do mapa mudar** |
| `rua/arte/chao/` | os oito tilesets do chão, gerados no PixelLab (PNG 4×4 + JSON com `bounding_box` e `corners`) e retocados na paleta de fim do mundo, listados em `tilesets.json`; `paleta.json` é o retoque (tabelas por terreno mais a regra geral), para o próximo tileset sair igual |
| `design/rasterizar_chao.js` | rasteriza o mapa traçado na grade de tiles: `node design/rasterizar_chao.js`, sem dependência, ~20 s |
| `rua/ruas.gd` | **o chão da cidade** por cima do TileMap: desde 21/10/2026 pinta as camadas do `chao_da_cidade.gd` — o cinza claro de baldio por baixo, o quintal, o pátio e o baldio de cada prédio, o lote de grama do desenho, a calçada, a rua e o meio-fio de concreto com sarjeta — e a grama em volta do mapa, para a câmera da beira não ver o vazio |
| `design/tracar_ruas.js` | **refaz as ruas e a calçada a partir do desenho** (21/10/2026): o eixo de cada rua (esqueleto do asfalto) com a largura dela e trecho reto, a rua de largura constante com raio de meio-fio na esquina e rotatória redonda, a calçada de 2,5 m ao longo de toda rua, e o resto do cinza claro dividido pelo prédio mais perto (até 10 m). No desenho o cinza claro é a cidade em volta, não calçada — antes ele virava um mar de lajota. Escreve `rua/chao_da_cidade.json`. `node design/tracar_ruas.js`, ~10 s, depois do `tracar_desenho.js` |
| `rua/chao_da_cidade.json` | as camadas do chão da cidade em triângulos (o furo já resolvido), os eixos das ruas, as rotatórias e o meio-fio, em px do desenho. **Gerado — rodar `tracar_ruas.js` de novo quando o desenho mudar** |
| `rua/chao_da_cidade.gd` | lê o JSON e entrega as camadas em mundo; diz qual é o chão de cada resto de prédio pelo tipo da construção mais perto (quintal na casa, baldio no abandonado, pátio no resto) e responde `classe_em` para a faixa, o poste e a sujeira irem ao chão certo |
| `design/earcut.js` | triangula polígono com furo (o algoritmo do earcut): o Godot só triangula polígono simples |
| `design/desenhar_chao_da_cidade.js` | os ladrilhos `rua/arte/chao/cidade-*.png` por regra, sem emenda: o asfalto sem o xadrez de antes, a lajota da calçada, o cimentado do pátio, o quintal (grama rala e terra) e o terreno baldio (terra, mato, caco) |
| `rua/arte/chao/cheio-<classe>.png` | o ladrilho de 256 × 256 do tile cheio de cada classe, com as variações do chao.gd, que `ruas.gd` usa como textura; gerado por `design/ladrilhar_cheio.gd` (`Godot --headless --path . --script design/ladrilhar_cheio.gd`) |
| `design/paleta_de_classe.js` | gera um grupo de `paleta.json` a partir do tileset bruto de uma classe que a regra geral deixa com a cor errada (a água veio lodo verde, a mata v2 veio roxa): matiz e saturação fixos, valor por regra; os argumentos estão no cabeçalho do script. Depois, `retocar_chao.gd` |
| `rua/arte/barreiras/` | a arte dos muros, cercas e barricadas (21/10/2026), gerada no PixelLab a partir de um molde pintado: por tipo, `<tipo>-face.png` (um período de pilar a pilar, repetido ao longo do muro), `<tipo>-topo.png` e, se tem, `<tipo>-pilar.png`; e um sprite em pé por objeto solto (`onibus.png`, `cacamba.png`, `monte_entulho.png`), desenhado no tamanho dele. Gerados: muro de reboco, muro de bloco, tapume de zinco, cerca de tábuas, portão de chapa, grade sobre mureta, sacos de areia, o poste do alambrado e o ônibus; **por regra** (o próprio molde pintado, porque o gerado não prestou): a faixa de entulho, a tela do alambrado, a caçamba e o monte de entulho. Tipo sem arquivo aqui sai cinza (hoje só o arame farpado, que o mapa não usa). O muro de reboco é um só e ganha a cor de cada lote (`cor` no dado: branco, amarelo, rosa, verde-água); o ônibus queimado sai escurecido. Cada geração está registrada em `projeto-final/arte-rua.md` |
| `rua/arte/objetos/` | os sprites dos objetos da rua e dos móveis (árvores, carro, motorhome, mato, bomba, móveis), um PNG por tipo, que `vasculhavel.gd` e `cenario.gd` procuram pelo nome; a caixa de papelão sai de `desenhar_texturas.js` |
| `design/recortar_fundo.gd` | tira o fundo chapado de um sprite gerado que veio com fundo apesar do pedido (inunda a partir das bordas): `Godot --headless --path . --script design/recortar_fundo.gd -- <entrada.png> <saida.png> [tolerância]` |
| `design/juntar_folha.js` | junta linhas de animação de uma folha nova do PixelLab (outra conta) na folha antiga do mesmo boneco: `node design/juntar_folha.js <antiga.json> <nova.json> <saida.json> [animação...]`; `nova@direção=velha` troca só aquela direção, com outro nome (22/10/2026) |
| `design/espelhar_linha.js` | acrescenta numa folha uma linha de animação espelhada de outra direção (o agachado de nordeste é o de noroeste espelhado): `node design/espelhar_linha.js <folha.json> <animação> <direção_de> <animação_nova> <direção_nova>` |
| `design/desenhar_texturas.js` | desenha por regra as texturas dos prédios (parede, piso, telha, zinco, laje, 64 × 64, emendáveis) e os sprites de porta e janela: `node design/desenhar_texturas.js rua/arte/predios` |
| `design/desenhar_arquitetura.js` | desenha por regra as texturas da arquitetura de 21/10/2026: telha romana, telha colonial, fibrocimento, reboco (claro, para a tinta de cada casa), tijolo à vista e bloco. Na textura de telhado a água cai para baixo; o `telhado.gd` gira para cada lado: `node design/desenhar_arquitetura.js rua/arte/predios` |
| `rua/arte/predios/` | as texturas e sprites acima; o cenário repete piso e parede nos retângulos de cada prédio, e os telhados (`rua/telhado.gd`) usam telha, fibrocimento, zinco ou laje conforme o estilo de cada um |
| `design/retocar_chao.gd` | aplica `rua/arte/chao/paleta.json` a um tileset recém-gerado e lista as cores que não conhece: `Godot --headless --script design/retocar_chao.gd -- entrada.png rua/arte/chao/paleta.json saida.png` |
| `design/desenhar_armas.js` | desenha as oito armas em pixel a partir de um texto e grava os PNG: `node design/desenhar_armas.js rua/arte/armas`, sem dependência |
| `design/desenhar_vassilia.js` | desenha por regra a Vassília — uma vassoura de peruca deitada, com o rosto pintado na piaçava e o lençol por cima do cabo — e grava `rua/arte/objetos/vassilia.png`: `node design/desenhar_vassilia.js rua/arte/objetos`, sem dependência |

| `rua/navegacao.gd` | grade A* — é o que faz o zumbi achar o vão da porta. Muro e cerca entram como segmento, e não como o retângulo que os envolve (21/10/2026). `acrescentar_obstaculo` (30/11/2026) recebe o que chega depois de a cena montada: os bancos que a campanha põe na igreja |
| `rua/barreira.gd` | **muros, cercas e barricadas** (21/10/2026): as regras de cada material — o que segura, a espessura da colisão, a altura da face —, o corte dos vãos e o desenho provisório de cada peça, em cinza, na vista inclinada. Por onde cada uma passa está em `mapa.gd` (`BARREIRAS`, `BARRICADAS` e a `REGIAO_DO_TUTORIAL`) |
| `rua/camadas.gd` | as camadas de colisão: o que barra o corpo, o que barra a vista do zumbi e o que barra o tiro — grade e alambrado seguram só o corpo; tábua e zinco tapam a vista, mas a bala atravessa. A **cobertura baixa** (carro, entulho, sacos de areia) só esconde quem está agachado atrás dela: eu me escondo, quem eu vejo não |
| `rua/relogio.gd` | a luz do dia, o custo do vasculho e a noite |
| `rua/mochila.gd` | os itens de missão que você carrega (`itens`, `guardar`, `tem`, `tirar`, `largar`), as balas indo para o cinto e a pedra e a garrafa para a mão, e o que atravessa o fim do dia: pela porta, entrega ao `Travessia.receber`; de outro jeito, fica na rua |
| `rua/tela_da_mochila.gd` | a tela do `Tab`, com o mundo rodando atrás, em slots desde 01/12/2026: os itens de missão, o cinto com as armas ganhas, as balas por calibre, a pedra e a garrafa, a ficha do que está escolhido (com barras de dano, alcance e barulho para arma) e a faixa da receita do doutor quando ela já é conhecida; `W`/`S` ou `A`/`D` escolhem, `E` larga o item da mochila; com o rádio falando, o painel sobe para caber acima dele |
| `rua/tela_do_mapa.gd` | **o mapa do `M`** (21/10/2026): o desenho simples da cidade (rua, calçada, grama, prédio, muro) com neblina no que nunca passou na tela, enquadrando o que já se viu; marca você, a sua casa, os nomes dos lugares vistos e o objetivo de quem estiver rodando, o tutorial ou a campanha. O mundo roda atrás, como na mochila. É também quem marca o visto, a cada quadro, pelo que a câmera mostra **Refeito no visual em 01/12/2026**: painel e cabeçalho da mochila, o objetivo de hoje escrito em cima, legenda com ícones e teclas desenhadas; o lugar da missão aparece sempre, com alfinete e nome, mesmo debaixo da neblina, e fora da janela vira seta na borda com os metros; o scroll aproxima do jogador. |
| `rua/mapa_visto.gd` | a grade do que já se viu (célula de 32 px), guardada em `Travessia.mapa_visto`: atravessa os dias e zera na partida nova; já no formato da textura da neblina |
| `rua/mao.gd` | **a mão** (21/10/2026): o scroll troca o que está na mão (`Travessia.na_mao`) e o botão esquerdo usa; com a pedra ou a garrafa, segurar carrega a distância até o limite e desenha a mira (o arco, o alvo e até onde o barulho chama), e soltar joga. Carregando a melancia (`jogador.carregando_peso`), a mão fica vazia e não usa nada |
| `rua/arremessado.gd` | a pedra ou a garrafa no ar e onde ela cai: o barulho chama todo zumbi perto (`foi_chamado`, o mesmo do tiro); a garrafa chama de mais longe e deixa cacos |
| `rua/bracos.gd` | **os braços e a arma na mão** (refeito em 01/12/2026): dois ossos com cotovelo do ombro até a empunhadura, uma mão na arma curta e duas na longa (a de apoio no guarda-mão); a arma fica na mão do lado para onde aponta, espelha para a esquerda e vai para trás do corpo ao mirar para cima. A mão de cada quadro da folha continua vindo de `rua/arte/jogador/maos.json` Na segunda passada: mirando para o norte a mão sai para o lado do capuz; a troca de mão tem folga de uns 15 graus e leva 0,14 s; agachado os ombros descem 17 px; o arremesso arma a mão para trás conforme a carga (`mao.carga()`). Na terceira passada (**o fim dos três braços**): de frente e de costas o braço do desenho que o código ergue some por um shader no boneco, com a máscara `rua/arte/jogador/bracos.png`; de lado e na diagonal o arremesso é do braço de trás, desenhado atrás do boneco (o nó `BracoDeTras`). |
| `design/assentar_os_pes.js` | desce os quadros das animações do PixelLab até o pé bater no pé da rotação parada da mesma direção (os modelos de animação redesenham o boneco mais alto): `node design/assentar_os_pes.js <folha.json> agachado:por-quadro agachado_andando`. Rodar depois de juntar animação nova |
| `design/achar_as_maos.js` | acha a mão do jogador em cada quadro da folha (a mancha de pele abaixo do pescoço) e grava `rua/arte/jogador/maos.json`, que o `bracos.gd` lê: `node design/achar_as_maos.js rua/arte/jogador/Jogador_rua-Idle.json`. Rodar de novo quando a folha mudar Nos quadros agachados deixa de fora o rosto, que desce abaixo da linha do pescoço (01/12/2026). |
| `design/apagar_bracos.js` | acha, em cada quadro de frente e de costas da folha do jogador, os pixels de cada braço caído (desce do ombro pela manga, até a mão) e grava a máscara `rua/arte/jogador/bracos.png` (vermelho, o braço da esquerda da tela; verde, o da direita) e `bracos.json` (quais cada quadro tem), que o `bracos.gd` usa para apagar do desenho o braço que o código ergue: `node design/apagar_bracos.js rua/arte/jogador/Jogador_rua-Idle.json [conferencia.png]`. Com o segundo argumento grava as linhas de sul e norte com o que sai pintado de rosa. Rodar de novo quando a folha mudar |
| `design/sintetizar_arremesso.js` | os sons do arremesso (o assobio, a pedra no chão, a garrafa quebrando) sintetizados por regra em `som/arremesso/` — marcadores até a equipe de som trocar pelo arquivo de verdade |
| `design/sintetizar_retorno.js` | os sons do retorno ao jogador, sintetizados por regra em `som/retorno/` (`achou`, `missao`, `radio`): notas graves, sem brilho, no clima do jogo. Marcadores, como os do arremesso — trocar é substituir o `.wav`. `node design/sintetizar_retorno.js som/retorno`, sem dependência |
| `design/sintetizar_musica.js` | a música do jogo, sintetizada por regra em `som/musica/`: o mesmo tema de dezesseis compassos em quatro arranjos (`abertura`, `rua`, `casa`, `vitoria`), cada um rendido em círculo para o loop fechar sem costura e gravado com o loop dentro do `.wav`. Marcadores — trocar é pôr um arquivo com o mesmo nome (um `.mp3` ao lado ganha do `.wav`). `node design/sintetizar_musica.js som/musica`, sem dependência |
| `design/desenhar_hud.js` | os 22 ícones da interface da rua (coração, bala, pedra, garrafa, sol, lua, os ingredientes, a mochila, o mapa...) desenhados em pixel por regra e gravados em `rua/arte/hud/icones.png`: `node design/desenhar_hud.js rua/arte/hud`, sem dependência |
| `design/desenhar_mobilia.js` | redesenha por regra, de frente, os móveis de vasculho que destoavam (`prateleira`, `arquivo`, `maca`) em `rua/arte/objetos/`: `node design/desenhar_mobilia.js rua/arte/objetos`, sem dependência |
| `design/desenhar_ela.js` | desenha a Letícia por regra, degrau a degrau (pele, olhos, boca, veias, cabelo, camisola, curativo e postura), e grava a folha `casa/arte/ela.png` com `ela.json`: 88 × 128 por quadro, 8 quadros por degrau, 6 degraus. Sem dependência |
| `rua/arma.gd` | a arma na mão: a ficha das oito (dano em unidade de vida, projéteis, espera, automática ou não, alcance, estrondo, desenho), o sprite apontado para onde ele olha, o tiro, o coice e o estrondo chamando a horda; `Q` troca entre as armas de `Travessia.armas` (`proxima_arma`), e com uma só não faz nada **Desde 01/12/2026**: a ficha diz, em pixel do desenho, onde ficam a `mao`, o `apoio` (só as longas), a `boca` e a `janela` do estojo; a arma tem duas posturas (baixa andando; erguida e seguindo o mouse, com ângulo suavizado, enquanto mira — botão direito ou o tiro e meio segundo depois dele), coice de mola proporcional ao `coice` e gesto de troca. Na segunda passada: a Doze 2 canos abre depois do segundo tiro de cada par (`dobra` na ficha), e com o mapa aberto não se atira. |
| `rua/hud.gd` | a HUD da rua, **desenhada** desde 01/12/2026: no topo, o dia com um marcador por dia do prazo, a luz do dia como trilha do sol à lua (pisca perto de anoitecer; de noite vira o avanço da noite) e os três ingredientes em slots, depois de a receita ser conhecida; a placa do objetivo, que pula quando muda, e a do aviso; embaixo à esquerda, a vida em barra, a arma com o sprite e as balas contadas, e a pedra e a garrafa em slots; embaixo à direita, a mochila e o mapa como botões com a tecla desenhada e o item de missão carregado. Lê o texto dos Labels de objetivo e aviso do tutorial e da campanha e os apaga pela transparência; os Labels antigos (`Topo`, `Esquerda`, `Direita`) seguem na cena, invisíveis, porque as ferramentas de conferência leem Na segunda passada de 01/12: **a seta de saída** (dentro de prédio com a porta fora da tela, uma seta clara na beira com a plaquinha "saída"), o painel "mãos ocupadas" com a melancia nos braços, e a letra do objetivo e do recado encolhendo para caber. Na terceira passada de 01/12: os cantos de baixo **sobem para cima da caixa de fala** enquanto ela está na tela (`_acompanhar_a_fala`, no sinal de quadro da árvore, porque a fala de perto para o jogo), e a moldura da seta de saída sobe junto. |
| `rua/interface.gd` | o traço comum da interface da rua (01/12/2026): painel, slot, tecla desenhada, barra e os ícones de `rua/arte/hud/icones.png` (22, desenhados por `design/desenhar_hud.js`), usados pela HUD, pela mochila, pela caixa de fala e pelo retorno |
| `rua/caixa_de_fala.gd` | **a caixa de fala** (20/10/2026): toda fala sai numa caixa embaixo da tela, com nome, retrato e o texto sendo escrito. `falar()` é de perto — o jogo para e o E avança —; `pelo_radio()` não para o jogo, e as linhas passam sozinhas. O texto das falas é da narrativa: quem chama manda as linhas e a voz (a de cada personagem em `VOZES`, em `rua/falas_do_tutorial.gd` e `rua/falas_da_campanha.gd`), que toca enquanto a linha é escrita. Maior desde 21/10/2026, a pedido do João. **O rádio chia antes de falar** (30/11/2026): um chiado curto (`som/retorno/radio`) quando ele começa, não a cada fala emendada nem na fala de perto, e a escrita e a voz esperam por ele. Com a pausa aberta, a caixa espera: a linha não é escrita e o `E` não avança. Está na rua, escondida até alguém falar **Desde 01/12/2026 a fala de rádio tem painel próprio**: cor só dela, aba "RÁDIO" com equalizador que mexe enquanto a voz fala, retrato com linhas de visor, barra do tempo da linha, contador de linhas e entrada animada; a fala de perto ganhou moldura âmbar e a tecla E desenhada. **Uma faixa desde a terceira passada de 01/12/2026**: de borda a borda, colada no pé da tela, com 150 px de altura, retrato de 128 px e a aba do rádio no meio; `altura_na_tela()` diz à HUD quanto os cantos de baixo têm que subir. |
| `rua/retorno.gd` | **o retorno ao jogador** (30/11/2026), o nó `Retorno` da rua. Só escuta, não muda regra: item de missão na mochila (o `guardou` dela) toca `retorno/achou` e sobe o nome por cima do jogador; `Travessia.missao_feita` virando `true` com a rua aberta mostra a faixa "Missão cumprida" com `retorno/missao`; a cura na mochila mostra a faixa dela; arma nova em `Travessia.armas` toca o engatilhar. Missão que fecha na porta de casa fica só com o som, e os ingredientes que saem de casa no dia da entrega não têm retorno |
| `rua/tutorial.gd` | **o tutorial** (21/10/2026): quando cada etapa e cada fala acontece — a cena de abertura sob roteiro, o objetivo no alto da tela com a seta, os obstáculos do caminho (`OBSTACULOS`, zumbis de posto que puxam cada aula do rádio), o item do favor na geladeira da Cover Pizzaria, a chegada, a 9mm e o fim, que chama `Travessia.comecar_a_campanha()` e deixa o objetivo de voltar para casa. A etapa mora em `Travessia.tutorial` e atravessa os dias |
| `rua/falas_do_tutorial.gd` | **o texto das falas do tutorial**, e só ele — e o nome do item do favor (pepperoni). É aqui que o texto do João entra: o roteiro da conversa dele já está, as aulas do caminho são proposta. O que o Antônio diz depois da 9mm é da campanha (`DEPOIS_DA_9MM`) |
| `rua/campanha.gd` | **a campanha** (30/11/2026): o nó `Campanha` da rua, que roda a missão do dia (`Travessia.campanha`) e some quando não há campanha. Quando cada fala toca, o objetivo no alto da tela com a seta, os avisos curtos, e o que cada missão põe na rua — o item no móvel (reposto a cada dia em que ela repete), os zumbis de posto, o Antônio no portão, o doutor e a maca no hospital, as fileiras e os bancos na igreja, o Zé no bar, a caixa de melancias na banca, a cena da revelação. Os lugares são achados **pelo nome** no mapa, e o que vai neles sai de regra; o único ponto escrito à mão é o zumbi da avenida. O tipo dos zumbis de posto de cada missão está em constantes no alto do arquivo (`GUARDAS_DO_HOSPITAL`, `GUARDAS_DA_ENTREGA`, `TIPO_DOS_FIEIS`, `TIPO_DO_ZE`). Missão que fecha longe de casa liga `Travessia.missao_feita`; as dos ingredientes e a da cura fecham sozinhas quando o item entra pela porta |
| `rua/falas_da_campanha.gd` | **o texto das falas da campanha**, e só ele: as falas de cada missão (o comentário de cada uma diz se é de perto ou pelo rádio, e quando toca), os objetivos (`OBJETIVOS`), os avisos (`AVISOS`), os nomes dos itens e as vozes. Escrito como versão final a pedido do João (30/11/2026), para ele ajustar |
| `rua/doutor.gd` | o Dr. Anderson Farias na rua: parado na recepção do hospital, vira para quem chega e, na cena da entrega, desliza até a maca. Usa a folha de `rua/arte/doutor/`; enquanto ela não existe, a do Antônio com outra tinta |
| `rua/vassilia.gd` | a maca da Vassília, a "esposa" do doutor: a maca e o biombo desenhados por regra, a vassoura de `rua/arte/objetos/vassilia.png`. Até a cena da entrega o biombo fica na frente; `tirar_o_biombo` é a revelação |
| `rua/arte/doutor/` | o retrato de 64 px do doutor na caixa de fala — **a arte do Dr. Anderson Farias feita pela equipe** (pasta `personagens/dr_AF` do Drive), cortada no rosto e reduzida. A folha do boneco (`Doutor_rua-Idle.json` + `.png`, do PixelLab, com a mesma chamada do elenco) **ainda está por vir**: o código troca sozinho quando o arquivo existir |
| `rua/antonio.gd` | o Antônio na rua: parado no quintal dele, vira para o alvo e atira (clarão e som); quem decide quando é o roteiro. Desde 21/10/2026 a folha tem o `atirar` para noroeste (PixelLab): `mirar` ergue a pistola e para mirando, `atirar_em` repete o coice com o clarão na boca do cano, `baixar_a_arma` volta ao parado |
| `rua/arte/antonio/` | a folha do Antônio na rua (`Antonio_rua-Idle`, parado em 8 direções, gerada no PixelLab) e o retrato de 64 px da caixa de fala |
| `rua/arte/jogador/retrato.png` | o retrato do protagonista na caixa de fala (21/10/2026, assustado), gerado no PixelLab a partir do busto da rotação sul; a íris saiu cinza e foi pintada do verde da folha |
| `rua/telhados.gd` | cria um telhado por construção e as coberturas, e esconde o telhado da construção em que você está |
| `rua/marquise.gd` | a marquise sobre a porta de cada prédio (01/12/2026), um nó por prédio criado pelo `rua/telhados.gd`: alpendre de telha na casa, lona listrada no comércio, chapa no galpão; fica transparente com o jogador embaixo e continua lá quando o telhado some, marcando a saída vista de dentro |
| `rua/telhado.gd` | **o telhado e a fachada de uma construção** (21/10/2026), na vista inclinada dos muros: telhado de duas águas, quatro águas, meia-água ou laje, com cumeeira, beiral e oitão; a fachada sul de frente, com a tinta, o barrado, as janelas por andar (grade, cortina, tábua, quebrada, chapa), a porta e o letreiro; e o que fica em cima (caixa d'água, antena, placa solar, chaminé, lona, buraco, mato). Desde 30/11/2026, o que os lugares das missões pediram: em cima, o `letreiro` em pé no telhado, a `cruz_no_piso` pintada na laje, a `cruz_luminosa` e a `torre_sineira`; na fachada, as janelas `vitral` e `vitrine`, a `rosacea` e a `cruz` no oitão, a porta de igreja, e o letreiro com posição, cores, corpo e símbolo — a janela que cairia debaixo dele não é desenhada. É um nó do Y-sort: quem passa na frente aparece na frente |
| `rua/cobertura.gd` | a varanda, a garagem, a área de serviço, a lona e o pergolado em cima de um recorte da planta, e o toldo listrado da fachada; fica transparente com você embaixo |
| `rua/arquitetura.gd` | **o estilo de cada prédio**: os da região do tutorial um por um (planta, telhado, fachada, extras, enfeites — a Cover Pizzaria com salão, cozinha e forno a lenha), e o resto do mapa por regra do tipo, com variação sorteada. **A mobília** dos prédios da região também mora aqui (21/10/2026): cada móvel no cômodo e na parede que fazem sentido (sala com sofá e TV, cozinha com geladeira e bancada, quarto com cama e cômoda, banheiro com parede e porta, as celas da Delegacia), com o piso de cada cômodo. Fora da região, os móveis ainda nascem pela regra antiga (`posicoes_de_movel`). **Os cinco lugares das missões** (30/11/2026) — Hospital, Farmácia, Igreja, Bar do Zé e Vendedor de melancia — também têm entrada própria em `PREDIOS`, mas **só com telhado, fachada, extras e enfeites**: sem recorte, mobília, parede nem piso, porque a campanha acha portas, cômodos e móveis em tempo de execução e a identidade dos móveis (`Mapa.IMPRESSAO_ESPERADA`) não pode mudar |
| `rua/arte/objetos/` (`cadeira_plastico`, `cadeira_plastico_lado`, `botijao`, `lixeira`) | os enfeites soltos gerados no PixelLab em 21/10/2026, aparados no opaco e desenhados a meia escala pelo `enfeite.gd`; o botijão e a lixeira ganham as outras cores tingidas no código, e a cadeira de costas e a tombada são montadas das duas vistas que vieram |
| `rua/arte/objetos/mobilia/` | os móveis gerados no PixelLab em 21/10/2026 (cama, sofá, rack com TV, mesa de jantar, pia com fogão, mesa da pizzaria, balcão, forno a lenha, bancada de massa, mesa de bar, guarda-sol, mesa da delegacia), de frente, como os móveis de vasculho; a chamada de cada um está no `arte-rua.md` |
| `rua/enfeite.gd` | os enfeites desenhados por regra: mesa e cadeira de plástico, guarda-sol, cavalete, botijão, lenha, lixeira, varal, churrasqueira, poste, orelhão, mastro, e por dentro da pizzaria mesa de toalha xadrez, balcão, forno, bancada; e, para os lugares das missões (30/11/2026), a `banca_melancia` e o `altar` (com pegada) e as `melancias`, a `placa` e as `garrafas` (sem). Os que têm pegada são cobertura baixa e entram na navegação |
| `rua/detalhes_da_rua.gd` | o chão com detalhe: no mapa inteiro, a faixa amarela no eixo de toda rua de mão dupla, o remendo, a rachadura, a mancha e o bueiro do asfalto, a lajota que falta e o mato na junta da calçada (mais perto do baldio) e o rebaixo do meio-fio na frente de cada portão; na região do tutorial, a faixa de pedestre, o lixo espalhado, o piso de cada recorte (lajota, deck, cimento, entulho) e onde ficam os postes (na calçada, a um palmo do meio-fio). Nos prédios com piso feito à mão, também o piso de dentro de cada cômodo e, desde 22/10/2026, o dos vãos das paredes de dentro (sem ele o vão mostrava o chão de base, escuro como a parede, e parecia parede) |
| `rua/portas.gd` | a porta no chão (01/12/2026), desenhada pelo `rua/detalhes_da_rua.gd`: calçada de entrada e capacho fora, soleira clara e batentes no vão, as duas folhas abertas e o claro do dia dentro; batente nos vãos entre cômodos. Só desenho, sem colisão |
| `rua/fiacao.gd` | os fios de poste em poste e os que descem para as casas, por cima de tudo |
| `rua/entrada_de_casa.gd` | a porta da fachada da sua casa: sólida, e a única entrada. Segure `E` e o dia encerra |
| `casa/casa.gd` | o modo Casa: a fala, o clique e as regras da noite (a cura em casa é vitória, o prazo acaba no último dia). **A noite da campanha**: a abertura com o que entrou pela porta ou ficou na rua; a primeira noite, em que é preciso ver a Letícia antes de dormir (`campanha_avisos["viu_ela"]`); a transmissão do doutor tocando sozinha na noite em que a missão da farmácia fecha; o rádio por estado, a TV por dia, a bancada com os ingredientes, o texto do estado dela ao entrar no quarto, "falar com ela" e "Dar a cura a ela". Desde 01/12/2026 não há exame nem energia. Só lê o `Travessia`; o texto não mora aqui |
| `casa/painel_do_radio.gd` | o rádio da casa em destaque (01/12/2026): o cômodo escurece e sobe um painel largo com selo RÁDIO, retrato de quem fala, luz de recepção, onda animada e o texto escrito aos poucos com a voz do personagem; serve à transmissão do doutor e ao rádio clicado Desde a terceira passada é uma faixa de borda a borda no pé da tela, com 156 px de altura. |
| `casa/falas_da_casa.gd` | **o texto da casa**, e só ele (30/11/2026): a transmissão, o rádio em cada ponto da campanha, os boletins da TV, a foto, a geladeira, a bancada, o que voltou da rua, a cura. O comentário de cada constante diz quando ela aparece. Escrito como versão final a pedido do João, para ele ajustar |
| `casa/comodos.gd` | **onde** fica cada coisa clicável em cada cômodo — dado, não cena, como o mapa da rua. O ponto da cozinha é a `bancada`, e `INGREDIENTES_NA_BANCADA` diz onde cada ingrediente é desenhado nela. Desde 21/10/2026 cada objeto tem o **contorno** da silhueta dele na foto (traçado em cima da foto e conferido com zoom), e é nele que o clique pega e o destaque acende; o porta-retratos tem duas partes, uma por moldura |
| `casa/desenho.gd` | a foto de cada cômodo, como ela é, sem filtro, e o que vai por cima dela (olho mágico, rádio, TV ligada na tela medida da foto, os ingredientes que já chegaram à bancada — o frasco, a garrafa, a melancia —, ela no quarto), o destaque sob o mouse no contorno do objeto e a vista do olho mágico. **Ela é animada aqui** (01/12/2026), a partir da folha `casa/arte/ela.png`: vira o rosto para quem entra, respira, pisca, treme e puxa as correntes, mais a cada degrau; o quarto troca de foto com o degrau (`casa/arte/quarto_0…5.png`). O contorno dela sai do próprio desenho (o alfa) Na segunda passada: o painel da noite, a placa do nome e as pistas do que se clica; o fôlego e o balanço dela entre os quadros; e o porta-retrato das telas de fim, que o `fim_de_jogo.gd` pede. |
| `casa/arte/<cômodo>.png` | as fotos da casa, 1280 × 720. **Geradas — não editar à mão**: `node design/casa_fotos.js` corta de `design/casa-equipe/` (a altura do corte de cada uma está no script) |
| `design/sujar_quarto.js` | gera os seis degraus do quarto, `casa/arte/quarto_0.png` a `quarto_5.png`, a partir de `design/casa-equipe/quarto_colado.png`: da cama feita e sem sangue ao quarto destruído (escuro, mofo, sangue, arranhões e marcas de mão), com os do meio por regra |
| `casa/ela.gd` | o degrau da transformação dela ao longo do prazo e o texto do estado de hoje. **Seis degraus** desde 01/12/2026: o dia 1 é o único em que ela ainda está bem, e ela piora nos dias 2, 4, 6, 8 e 10. O exame por parte do corpo saiu |
| `titulo.tscn` + `titulo.gd` | **a cena principal, o menu**: Jogar (que abre a escolha entre campanha e hardcore), Como se joga e Sair, sobre a capa. O texto do "Como se joga" mora no `titulo.tscn` (a pausa lê o mesmo texto de lá), que **fica em LF no disco**: em CRLF o Label pula uma linha a cada linha (vale também para `fim_de_jogo.tscn` e `rua/hud.tscn`) |
| `arte/titulo/` | a capa do menu (`capa.png`, 320 × 180 gerada no PixelLab, mostrada ×4) e a fonte do título, Creepster, com a licença OFL ao lado |
| `cena_inicial/cena_inicial.tscn` + `.gd` | **a cena inicial** (21/10/2026), entre o título e a rua: seis quadros com a câmera andando devagar (o movimento de cada um em `QUADROS`), troca com fade (do 1 para o 2, fusão), tarjas e a caixa de texto embaixo. O texto de cada quadro (aprovado pelo João) e os sons, que são os de `som/`, estão em `QUADROS`; a fala do Fabiano sai com a voz do PP, a mesma do "Você" no jogo. Anda sozinha, no tempo de leitura das falas do rádio; `E` adianta, `Esc` pula. `Travessia.comecar_partida` abre ela, e ela abre a rua |
| `cena_inicial/arte/<n>.jpg` | a arte de cada quadro, de 1 a 6, **do Renan** (21/10/2026, aprovada pelo João): 1376 × 768, que na janela do jogo sai praticamente 1:1. Arte nova entra no mesmo lugar, em `.jpg` ou `.png`: 16:9, de 1280 × 720 para cima, sem legenda (o texto é da cena). As tarjas tapam 12 % em cima e embaixo, então o que importa fica no meio |
| `fim_de_jogo.gd` | as três telas de fim de partida: a cura dada, o prazo esgotado e, no hardcore, a queda na rua. A linha de números diz os dias, os ingredientes (ou a cura) e as balas |

Mudar o mapa = mexer no **desenho** e rodar `node design/tracar_desenho.js` e
`node design/tracar_ruas.js`;
mudar o que uma coisa **é** (nome, tipo, a sua casa) = `ROTULOS` em
`mapa.gd`. Mudar o que sai dos móveis = `construcao.gd`. Mudar um muro, uma
cerca ou uma barricada = `BARREIRAS` e `BARRICADAS` em `mapa.gd`, e rodar o
`conferir_mapa`, que prova que o cerco do tutorial fecha no dia 1, e o
`conferir_campanha`, que prova que com as saídas abertas (`cerco_aberto`) dá
para ir a pé de casa a cada lugar das missões. Mudar uma missão = `campanha.gd`;
mudar uma fala = `falas_da_campanha.gd` ou `casa/falas_da_casa.gd`; mudar a
ordem das missões ou o prazo = `travessia.gd`. **Mudar a dificuldade** = os
números de cada tipo em `Zumbi.TIPOS` e a fração de cada um por dia em
`Zumbi.MISTURA_POR_DIA` (`rua/zumbi.gd`), e rodar o `conferir_zumbi`, que cobra
as restrições, e o `conferir_campanha`, que imprime a ameaça de cada missão;
quantos zumbis há por dia é do `cenario.gd`, e onde eles nascem, de
`Mapa.ZUMBIS_NA_RUA`. Mudar a cara de um prédio = `arquitetura.gd`.

### Como o desenho vira mapa

- **Cada cor é uma classe.** Verde-escuro é grama, verde-claro é mata (com
  árvore sólida), cinza-claro é pavimento, cinza-escuro é asfalto, amarelo é
  milho, laranja é terra, ciano é água (sólida). Vermelho, marrom e cinza são
  prédio. Texto branco e linha fina são apagados.
- **Prédio é retângulo axial.** O jogo só sabe prédio reto (parede, quarto,
  móvel, telhado contam com isso), então cada mancha vira um ou mais
  retângulos — prédio torto vira um reto do mesmo tamanho no mesmo centro, L
  vira dois — e a mancha inteira continua pintada por baixo como lote. A porta
  fica do lado com mais chão aberto na frente; empate decide pelo asfalto mais
  perto.
- **Prédio pequeno demais para três quartos vira um quarto só**
  (`Mapa.FUNDO_MINIMO_PARA_TRES_QUARTOS`): abaixo de 340 px de fundo a estante
  da sala fechava a casa inteira.
- **O rótulo cai na mancha mais justa que contém o ponto.** Se o ponto do
  rótulo não cai em prédio nenhum, ele é um lugar (zona), com `rect` próprio ou
  o polígono de chão que o contém. Um rótulo pode trazer `rect` e `porta` à
  mão, para a mancha que o traçador não cortou bem (o Restaurante do desenho,
  hoje a Cover Pizzaria).
- **Ponto de teste é por nome, nunca por coordenada.** `Mapa.lugar(nome)`,
  `Mapa.ponto_do_png(ponto)`, `Mapa.construcao_com_a_frente_livre(...)` — uma
  coordenada escrita à mão silenciosamente passa a medir mato quando o desenho
  muda.
- **Árvore desenhada é árvore sólida.** Nada é só decoração: o que aparece no
  `_draw()` tem o obstáculo correspondente.

**A sua casa** é a casa marrom ao sul da avenida diagonal, entre as Lojas e a
Delegacia, a oeste da rotatória — o João a marcou no retrato do mapa em
20/10/2026. Os lugares das missões são os do próprio desenho, achados pelo
nome: a Farmácia, o Hospital, a Igreja, o Bar do Zé e o Vendedor de melancia.

## As ferramentas (F6)

Cenas que não são o jogo: rodam, imprimem um relatório e saem. **Rode a que
corresponde ao que você mexeu** — elas pegam a classe de bug que não aparece
jogando dois minutos.

| cena | confere | ~tempo |
|---|---|---|
| `rua/conferir_mapa.tscn` | a fase 0 (o dado: todo tipo existe, prédio cabe no mundo e em si, prédio não pisa em prédio, porta abre para chão livre, uma sua casa, todo rótulo nomeou algo, o dado das barreiras) mais, com o cerco do dia 1, que ele fecha e que lá dentro tudo se alcança; e, com o cerco desligado, que dá para chegar a pé em todo lugar com nome, todo móvel e todo quarto; a sua casa e a do Antônio são a exceção e têm que estar seladas; o mapa nasce sem item de missão nenhum (quem põe é a campanha); a identidade dos móveis bate com `Mapa.IMPRESSAO_ESPERADA` | ~20 s |
| `rua/conferir_construcao.tscn` | o mesmo prédio sintético nas 4 orientações — paredes fecham o anel do retângulo, os 3 quartos são disjuntos, a entrada de carro sai pela normal | segundos |
| `rua/conferir_zumbi.tscn` | visão, parede cortando a visão, chamado de horda e toque; e **os tipos e a mistura de cada dia**: o comum é o zumbi de sempre, cada tipo respeita o que promete (o corredor entre o andar e o correr do jogador, o podre abaixo do comum em tudo, o parrudo aguentando mais e mais lento, o vigia vendo mais longe), dá para distinguir um do outro pelo tamanho e pela tinta, um de cada tipo cai no número certo de tiros, a mistura de cada dia soma 1, o dia 1 é só comum, o sorteio do tipo é o mesmo para o mesmo ponto e dia, e a ameaça cresce do dia 2 ao 7 | ~15 s |
| `rua/conferir_relogio.tscn` | a luz do dia, o vasculho gastando em dobro, a noite e o aviso |
| `rua/conferir_mochila.tscn` | o item de missão vai do móvel para a mochila (com a marca acendendo e apagando), as balas para o cinto e a pedra e a garrafa para a mão; larga e pega de volta; pela porta, o ingrediente vai para a bancada e só o do dia fecha a missão, e a cura liga `tem_a_cura`; no dia que deu errado, o que carregava fica na rua e os ingredientes de casa não se perdem; o mundo não repondo, quanto o mapa rende, a HUD e a tela da mochila | ~20 s |
| `rua/conferir_arma.tscn` | você começa com a Beretta e um pente só, balas são equipamento e só do calibre de arma que você tem, o tiro fere e o quinto derruba (contra um zumbi comum, explicitamente), o corpo se vasculha, a parede corta, o estrondo chama a horda, o baleado não renasce, as oito armas existem na ficha e ferem, o `Q` só troca entre as que você tem |
| `rua/conferir_fim.tscn` | a campanha cabe no prazo (sete dias de caminho em dez) e anda uma missão por dia, só quando a de ontem fechou; a cura em casa é vitória, mesmo no último dia, e ingrediente não é cura; passar do prazo sem ela é a derrota em paródia; a rua piora com os dias, de dia e de noite; recomeçar zera tudo, inclusive a campanha, os ingredientes e as armas | ~12 s |
| `rua/conferir_campanha.tscn` | **a campanha, missão por missão**, sem ninguém no teclado. Primeiro o orçamento de tempo: a ida e volta a pé de cada missão, com as saídas do cerco abertas, e quanto isso leva andando e agachado contra os 420 s do dia. Depois cada uma numa rua nova: a fala da manhã toca, o objetivo diz o passo certo, o item está onde a missão diz e vai para a mochila, os gatilhos tocam uma vez e a missão fecha do jeito dela — a farmácia repõe o item no dia que repete; o hospital tem os zumbis da porta, o doutor, o biombo de pé e a vida cheia; na igreja, agachado pelo corredor ninguém vê e de pé vê; o Zé só entrega a cachaça morto; a melancia tira o correr e a mão, e largar devolve; a entrega troca os três ingredientes pela cura, tira o biombo e, perdida a cura, o doutor dá outra dose. Confere também **o tipo dos zumbis de cada missão** (os fiéis podres, o Zé parrudo e a conta de tiros dele, a porta do hospital nos dois dias, com o caminho rente à parede fora do cone) e imprime **a tabela de ameaça por missão** — no dia em que cada uma cai no caminho crítico, quantos zumbis de cada tipo ficam à vista do caminho a pé de casa até o lugar, os de posto, e um número só de ameaça: é o dado do gráfico de ritmo | ~90 s |
| `rua/conferir_retorno.tscn` | os três sons do retorno existem; o item de missão que entra na mochila tem retorno uma vez (o nome sobe e some), e bala, garrafa e os ingredientes que saem de casa no dia da entrega não têm; a missão que fecha na rua mostra a faixa uma vez, a cura mostra a dela, a que fecha na porta de casa não mostra, e a arma nova é anunciada uma vez; o rádio chia quando começa a falar, não a cada fala emendada nem na fala de perto; **a pausa** só vale na rua e na casa, o `Esc` abre e fecha, para a árvore e o tempo e devolve os dois como achou (inclusive no meio de uma fala de perto), o `Esc` que fecha a mochila ou o mapa não a abre, e o volume fica entre 0 e 10; os cantos da HUD não passam para baixo da caixa de fala | ~16 s |
| `cena_inicial/conferir_cena_inicial.tscn` | a partida nova abre a cena inicial, com o tutorial na abertura e desarmado; o `E` completa o texto e o segundo passa adiante; o `Esc` para a cena ali e abre a rua; sem ninguém no teclado, os oito textos dos seis quadros aparecem inteiros e na ordem, e no fim a rua abre na abertura do tutorial; a arte de cada quadro é 16:9 e tem 1280 × 720 ou mais | ~15 s |
| `rua/conferir_tutorial.tscn` | o tutorial de ponta a ponta, sem ninguém no teclado: o zumbi da abertura corre atrás do jogador e o Antônio o mata do portão, o objetivo não entrega a piada antes da chegada, os zumbis de posto estão no lugar (longe de casa, longe um do outro, parados) e as aulas tocam uma de cada vez (a do barulho espera passar do primeiro, o arremesso espera pegar a pedra), o da porta larga o posto com o barulho, entrar na pizzaria toca a chegada, o item está na geladeira da Cover Pizzaria, a entrega dá a Beretta com um pente, o tutorial acaba e a campanha começa: o objetivo é voltar para casa, e o dia seguinte é o da primeira missão, com as saídas do bairro abertas | ~40 s |
| `rua/conferir_tela_do_mapa.tscn` | o que passa na tela fica visto e o longe não; andar descobre o caminho; o `M` abre e fecha sem parar o jogo; sob roteiro o mapa não abre; o dia seguinte lembra e a partida nova esquece | segundos |
| `rua/conferir_arremesso.tscn` | o scroll passa pelo que dá para ter na mão; a pedra gasta e chama o zumbi perto, e só ele; o passo chama (correndo de mais longe, andando só colado, agachado nunca); o monte de pedras rende pedra | segundos |
| `rua/conferir_falas.tscn` | os dois jeitos de falar (de perto o jogo para, o E completa e avança, e o jogo só volta com o E solto; pelo rádio o jogo segue e as linhas passam sozinhas) e a fila | segundos |
| `casa/conferir_casa.tscn` | os pontos de clique cabem na tela, todo cômodo se alcança, todo objeto responde (sem campanha, no meio dela e com a cura em casa), **a noite da campanha** (a primeira noite pede a visita ao quarto; a transmissão toca sozinha, uma vez, na noite em que a farmácia fechou; o rádio muda com a campanha; a bancada mostra o que chegou; a abertura diz o que entrou ou ficou na rua; a TV tem um boletim por dia), **a cura** (com ela o quarto e o sofá oferecem dar e isso é a vitória; sem ela no último dia, dormir é a derrota), nenhum texto da casa tem colchete, o estágio dela anda com o prazo e o último só aparece no fim, todo cômodo tem foto, e o contorno de cada objeto cabe na tela, fica fora da faixa de voltar e responde por ele | segundos |
| `rua/retratar_mapa.tscn` | **gera** a imagem legendada do mapa em `design/mapa.png` — com `-- --regiao=oeste` (ou `centro`/`leste`, ou o nome de um lugar) na linha de comando, gera só aquele recorte em `design/mapa-<regiao>.png`. Para comparar com o desenho de origem |
| `rua/conferir_arte.tscn` (abre janela — rodar com `--position -4000,-4000` para ela ficar fora da tela e sem foco) | **mostra** PNGs de sprite sobre o greybox, na escala do jogo e ao lado do jogador, e salva a tela — `-- --sprites=a.png;b.png --saida=x.png`; `--zumbis` deixa os zumbis na figura. É o passo "olhar antes de aprovar" da arte; aceita `@escala` por sprite para mock de tamanho. Não roda em headless | segundos |
| `rua/recolorir_arte.gd` | **troca cores exatas** em todos os PNG de uma pasta, em cima do arquivo — `--headless -s res://rua/recolorir_arte.gd -- --pasta=... --trocas=DE:PARA;... [--faixa=y0:y1] [--ensaio]`. É o retoque de paleta (o olho verde do jogador), que se roda depois de cada download porque o servidor não sabe dele | segundos |

Todos rodam por F6 no editor **e** headless, com código de saída (0 = passou,
1 = achou problema) — dá para rodar sem abrir o editor:

```
Godot_v4.7.2-stable_win64_console.exe --path . --headless res://rua/conferir_mapa.tscn
```

`conferir_regressao_construcao.tscn` e `conferir_quadras.tscn` existiram até
P14: provaram, respectivamente, que a reescrita da construção em 4 direções
não mexeu em norte/sul (regressão bit a bit contra as 91 construções de
então) e que quadra → lote → prédio fecha sem sobreposição antes de
`lugares.gd` passar a consumir. Cumpriram o papel pontual e saíram do
repositório — o resultado ficou nos conferidores que continuam.

## O design

| arquivo | o quê |
|---|---|
| [`design/narrativa.md`](design/narrativa.md) | a história: elenco, lore, fluxo narrativo. É a fonte da seção 2 do GDD |
| `design/urussanga.png` | o desenho do mapa, do João (30/09/2026). É o que a rua tem que parecer; `design/mapa.png` é o que ela parece hoje |

## Combinados de Git

1. **Uma cena, um dono por vez.** `.tscn` é texto e até mergeia, mas conflito em
   cena grande custa mais tempo do que combinar antes.
2. **Cada fase em arquivo separado**, para duas pessoas nunca editarem o mesmo
   arquivo de nível.
3. O cache do Godot (`.godot/`) e os builds exportados estão no `.gitignore` —
   não commitar.

## Sobre este arquivo

Ele descreve **como o projeto está e como mexer nele** — não o histórico de como
chegou aqui. Por que uma decisão foi tomada e o que havia antes está no
`git log` e nos comentários do próprio código, que é onde não envelhece sozinho.
