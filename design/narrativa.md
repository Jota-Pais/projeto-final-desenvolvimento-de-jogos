# Narrativa — Você me amaria se eu fosse um zumbi?

Onde a história do jogo é escrita e mantida. Aberto em **16/09/2026**, no dia da
aula de narrativa.

Este arquivo é a **fonte da seção 2 do GDD** (*Narrativa*). O professor cobra
seis itens ali, e são as seis seções abaixo.

O High Concept, que foi a fonte do one-pager entregue em 09/09, **saiu da árvore
em 16/09/2026** — ele registrava uma entrega feita e ficava pedindo manutenção a
cada mudança do jogo. Continua no git, e o README diz como trazer de volta.

## Como escrever aqui — não precisa saber git

1. Abra este arquivo no GitHub:
   <https://github.com/Jota-Pais/projeto-final-desenvolvimento-de-jogos/blob/main/design/narrativa.md>
2. Clique no **lápis** (✏️, canto superior direito). Funciona no navegador do
   celular também.
3. Escreva e clique em **Commit changes** — é só isso, está salvo para todo
   mundo.

Escreva como você falaria. Formatação não importa; conteúdo importa. Apague o ⬜
da seção quando ela deixar de estar vazia.

**O que for decidido no WhatsApp só está decidido quando estiver aqui** — uma
linha, no mesmo dia. O resto vira scroll e ninguém acha em outubro.

**Quem cuida disto é a equipe de narrativa** — Renan Floriano e João Otávio
Benedet Zanette são os narrative designers. O que está escrito aqui é ponto de
partida para eles, não texto fechado.

> ⬜ **Nada neste arquivo foi decidido em grupo até agora.** O que está marcado
> como *proposta do João* saiu de conversa dele fora da mesa e precisa passar
> pela equipe. O que veio do High Concept de 03/09 está marcado como tal.
>
> Em 15/09/2026 o repositório foi limpo de uma invenção que estava registrada
> como se fosse decisão: seis documentos com título, conteúdo e lugar certo no
> mapa. Não escrever nada aqui com essa confiança sem a mesa ter passado por
> cima.

## 1. Plot

⬜ Uma frase: protagonista, desejo e problema.

O que já existe é a premissa do High Concept (03/09/2026, decidida em grupo):
apocalipse zumbi, a namorada do protagonista foi mordida e se transformou, ele a
trancou no porão em vez de abandoná-la e sai todo dia à rua atrás do que precisa
para desenvolver uma cura — com prazo.

**16/10/2026, decisão do João:** a casa das fotos da equipe não tem porão —
ela fica presa **no quarto**, acorrentada à cabeceira da cama, e ele dorme no
sofá da sala.

**21/10/2026, decisão do João:** ele é o **Fabiano** e ela, a **Letícia**, a
namorada dele. Os nomes entraram na cena inicial (`cena_inicial/`); as falas do
jogo continuam chamando ele de "Você".

**30/11/2026, decisão do João:** *"mata esse esquema de documentos"*. O
Fabiano não desenvolve cura nenhuma: quem diz saber a cura é um **doutor
maluco no hospital**, e o jogo passa a ser guiado — depois do dia 1, o jogador
é levado até o hospital, e de lá o doutor *"vai ir dando a missão pro jogador
ir indo atrás de cada item da criação da cura (pode ser coisas bem cômicas e
aleatórias) e ele vai ir guiando a aventura do jogador, o jogo vai acabar sendo
menos livre, mas é o jeito que a gente tem de conseguir finalizar ele a
tempo"*. O doutor também precisa da cura, para a "esposa" — *"que no futuro o
jogador vai descobrir que a esposa é só uma vassoura"*.

Em uma frase: **Fabiano quer curar a namorada, que foi mordida, e a única
receita que existe é a de um médico louco que manda buscar água benta, cachaça
e melancia.** Com isso o Fabiano não precisa de profissão nem de saber fazer
cura: ele só precisa das pernas.

## 2. Ideia controle

⬜ A moral: carga inicial, carga final, e como o personagem termina transformado.

O material está nos dois finais, que já são decisão de 03/09 e estão
implementados: a cura a tempo, ou o prazo esgotado com a derrota apresentada em
paródia de final feliz de casal.

**30/11/2026 — a frase, proposta junto com a estrutura da campanha e aprovada
pelo João no mesmo dia:** *o amor que nega a realidade vira loucura; o que a
enfrenta, salva.* O doutor é o espelho do Fabiano: os dois guardam em casa uma
"esposa" que já não é quem era, e os dois se recusam a ir embora. O doutor é o
que o Fabiano vira se ficar só negando; o que separa um do outro é que o
Fabiano atravessa a cidade para mudar o que está acontecendo.

- **Carga inicial:** negativa. Ela mordida e acorrentada, ele sem saber o que
  fazer, sozinho.
- **Carga final:** positiva na vitória (a cura absurda funciona); na derrota, a
  paródia: ele vira o doutor, "felizes para sempre" do mesmo lado da porta.
- **A fala que carrega a ideia** é do doutor, no último dia: *"E se ela não
  melhorar?" — "Aí você faz o que eu faço, rapaz: fica do lado dela."*

## 3. Ambiente do jogo

Decidido em 03/09 e já implementado: os mesmos lugares todos os dias — a
geografia é fixa e o que muda é o estado do mundo, que vai ficando mais
apocalíptico. O tempo é contado em dias, com prazo (hoje 30 no protótipo).

O mapa existe e é 550 × 318 m, traçado do desenho do João (`urussanga.png`,
30/09/2026): floresta, milharal e fazenda a oeste; hospital, posto, hotel,
bar e parque industrial no meio; praça, igreja, escola, prefeitura, lojas e
mercado no centro; prisão, delegacia e campo ao sul. Descrito em
`../README.md`.

⬜ Época, país, o que aconteceu no mundo, e há quanto tempo.

## 4. Incidente incitante

**A mordida**, contada na cena inicial (21/10/2026, texto aprovado pelo João):
os dois fogem por um túnel, um zumbi rastejante morde a Letícia, o Fabiano a
leva no colo até em casa e promete, ao lado da cama, achar uma cura. Ele fica
porque prometeu.

O segundo empurrão é do dia 1 para o dia 2 (30/11/2026): na noite em que o
tutorial acaba, o rádio que o Antônio deu pega **a transmissão do doutor** —
*"eu tenho a cura"*. É o que dá ao Fabiano um lugar aonde ir.

## 5. Fluxo narrativo

**A campanha, decidida pelo João em 30/11/2026** (a estrutura dia a dia é
proposta minha, aprovada por ele no mesmo dia; as falas estão em
`rua/falas_da_campanha.gd` e `casa/falas_da_casa.gd`, escritas como versão
final a pedido dele, para ele ajustar). O prazo é de **10 dias** (eram 30); o
caminho usa sete, e os três de folga são os dias que podem dar errado. Cada
**dia é uma fase**, com uma missão só.

| Dia | Missão | Lugar | O que a história faz | Tensão (1 a 5) |
|---|---|---|---|---|
| — | cena inicial | o túnel, a casa | **incidente incitante**: a mordida e a promessa | 4 |
| 1 | o favor do Antônio (tutorial) | Cover Pizzaria | ele conhece o Antônio e ganha a 9mm | 2 |
| noite 1 | — | casa | **o gancho**: a transmissão do doutor | 3 |
| 2 | o antiácido do Antônio | Farmácia | ele conta da Letícia; primeira saída do bairro | 2 |
| 3 | achar o doutor | Hospital | **primeira virada**: existe uma receita. A "esposa" fica atrás do biombo | 3 |
| 4 | o santo: água benta | Igreja | os dois dividem o rádio e brigam | 3 |
| 5 | o forte: cachaça | Bar do Zé | a garrafa está com o Zé; a primeira vez que ele precisa matar | 4 |
| 6 | o doce: melancia | banca do vendedor | a volta mais longa, de mãos ocupadas | 4 |
| 7 | a entrega | Hospital, depois casa | **clímax**: a esposa é uma vassoura. Ele leva a cura assim mesmo | 5 |
| noite 7 | — | o quarto | **fechamento**: ele dá a cura a ela | 3 |

Entre um dia e outro, a casa é o vale da curva: o estágio dela andando, o
rádio, a TV. Se o prazo estoura antes da cura, o fechamento é o outro, a
paródia de final feliz.

**As pistas da vassoura** estão plantadas desde a primeira conversa, para a
revelação pagar: ela "fala baixo", "sempre foi discreta", está "calada, dura,
magra que nem um cabo de vassoura", "nunca mexe as peças" do xadrez — e o nome
dela é **Vassília**.

## 6. Personagens e design de elenco

### O protagonista

O **Fabiano** (nome do João, 21/10/2026). ⬜ Sem descrição. É quem o jogador
controla na rua.

### Ela

A **Letícia** (nome do João, 21/10/2026), a namorada dele. Mordida, transformada, presa no quarto (era o porão até 16/10/2026). É o prazo do jogo em
forma de pessoa, e não aparece na rua.

### O sobrevivente do búnquer — **proposta do João, 16/09/2026**

O primeiro NPC que o jogador encontra, e quem dá o tutorial.

- Sobrevivente **preparado demais**: o tipo que tinha búnquer em casa porque
  jurava que o apocalipse vinha. E veio.
- **Evita ao máximo o contato direto.** Ranzinza, extremamente desconfiado — e
  ajudando o jogador o tempo todo por baixo disso.
- Ajuda com **dicas de lugar e do que fazer**, e eventualmente com algum item.
- **Primeiro contato pela porta do búnquer**; depois ele entrega um **rádio**, e
  é por rádio que fala o resto do jogo. O item que ele dá é a personalidade
  dele: o jeito de ajudar sem abrir a porta.
- **Não quer nada em troca** — por enquanto. Se ele passa a cobrar, é decisão da
  equipe e muda o balanço do jogo.
- O peso dele é no **tutorial e no começo**. O jogo vai ter mais NPCs, e ele não
  precisa carregar o resto.
- **Em algum momento o protagonista pode contar a ele sobre a namorada.**

#### O roteiro do tutorial — conceito do João, 20/10/2026 (ainda não aplicado)

Texto para guiar o desenvolvimento quando o tutorial entrar; nada disto está
no jogo. Do jeito que o João escreveu, só com a digitação corrigida:

> o personagem vai ter vizinho antonio, ele vai ser que vai dar o tutorial do
> jogo via um radio.
>
> no primeiro do dia o personagem principal vai estar completamente perdido,
> sem saber pra onde ir ou o que fazer, e aí entra o antonio, antonio é um
> homem ranzinza, lunático e antissocial, ele sempre achou que ia acontecer um
> apocalipse zumbi, ele tinha um bunker, estoques de comida e agua, sempre se
> preparando e adivinha? ele estava certo! agora ele está completamente seguro
> e preparado para o apocalipse, mas não o seu vizinho.
>
> o personagem principal em uma cinematic (com a mesma arte do jogo) vai sair
> de casa meio assustado com a situação, mas sendo obrigado a fazer isso pra
> tentar encontrar uma solução pra infecção de sua namorada. ele vai estar
> andando e vai ser atacado por um zumbi, mas de repente o zumbi cai morto no
> chão, foi o vizinho esquisito. o personagem principal vai direto pra porta
> dele pedir ajuda. ele recusa. diz que nunca vai correr o risco de um
> infectado entrar na casa dele, e diz que o personagem principal não deveria
> andar por ai num apocalipse zumbi sem uma arma.
> mesmo sendo ranzinza o vizinho se comove com a situação, ele entrega um radio
> para o personagem principal e pronto, agora temos uma maneira imersiva de dar
> o tutorial do jogo.
>
> o vizinho vai pedir um favor para o personagem, ele vai ir até o mercado
> buscar alguma coisa pro antonio e isso vai servir como um tutorial, ele vai
> aprender a correr, agachar e se esconder de zumbis e quando o protagonista
> voltar ele vai ganhar uma 9mm de recompensa

Em passos, para quando virar código:

1. **Dia 1, cena de abertura** (cinematic com a arte do jogo): ele sai de casa
   assustado, por causa dela.
2. **O ataque:** um zumbi o pega na rua e cai morto — tiro do Antônio.
3. **A porta do búnquer:** ele pede ajuda; o Antônio recusa (não deixa
   infectado nenhum chegar perto), reclama que ele anda desarmado e, comovido,
   entrega o **rádio**. Daqui em diante o tutorial fala pelo rádio.
4. **O favor:** buscar alguma coisa no mercado - o Restaurante, ver abaixo -
   para o Antônio. No caminho, o rádio ensina **correr, agachar e se
   esconder** de zumbis.
5. **A volta:** entregar o que buscou e ganhar a **9mm**.

O que isso pede que o jogo ainda não tem: cena roteirizada na rua, conversa
na porta (o "sistema só de conversa" de "Os outros NPCs"), falas de rádio na
tela, missão de buscar e entregar, **agachar** (não existe) e uma regra de
**se esconder** (hoje só existe a visão em cone cortada por parede). Já
existe: correr (Shift), a visão do zumbi, o tiro e a Beretta 9mm.

**Decidido pelo João em 21/10/2026, para a entrega do tutorial:**

- **A cena de abertura** é na rua perto da casa do Antônio: o protagonista
  anda meio sem rumo, um zumbi o pega desprevenido e o Antônio o mata,
  salvando o protagonista.
- **O tutorial tem dois dias.** O dia 1 é o do roteiro acima (portão,
  rádio, o favor no Restaurante, a 9mm); o **dia 2** é para explorar um pouco
  e ter a chance de usar a arma.
- **Agachar:** *"eu me escondo, quem eu vejo não"* — agachado atrás de
  cobertura, o zumbi não te vê; você continua vendo ele.
- **O dia 1 começa desarmado**: a 9mm é a recompensa do favor.
- **As falas** (o portão, o rádio, o que o Antônio pede no Restaurante) são
  do João, a escrever.
- Nenhum zumbi colado na sua casa no começo.
- **A casa do Antônio** é a mais fortificada do bairro e fica ao lado da sua
  (João, 20/10/2026): a vizinha colada a leste, na mesma calçada (prédio 36
  do traçado, no ponto (1214, 647) do desenho). Ainda sem rótulo no mapa.
- **O "mercado" do favor é o Restaurante** (João, 20/10/2026), que fica dentro
  da região do tutorial; o Mercado do mapa fica fora dela.
- **A cena de abertura e o caminho** (João, 21/10/2026, à noite): a cena é na
  arte do jogo, sem o jogador no controle; ele anda devagar e apreensivo pela
  rua, dá de cara com um zumbi que o ataca, e o tiro do Antônio o salva e
  começa a conversa. Depois dela o Antônio entrega a missão e o rádio, e no
  caminho até a pizzaria vai ensinando pelo rádio como o zumbi funciona: não
  fazer barulho perto, não entrar no campo de visão, agachar, e jogar pedra
  ou garrafa para chamar a atenção dele para outro lugar.
- **Pedra, garrafa e a mão** (João, 21/10/2026): pedra se pega no chão,
  garrafa se acha vasculhando — *"não quero mais que qualquer coisa que ele
  vasculhar ache balas, vou criar alguns outros tipos de itens"*. O scroll
  escolhe o que está na mão (arma, pedra, garrafa, depois equipamento
  médico) e o botão esquerdo usa; a pedra se segura para jogar mais longe,
  até um limite, e daí em diante segurar é só a mira.
- **O barulho** (João, 21/10/2026): *"correr perto chama e andar muito perto
  também chama, só agachado não chamaria de maneira nenhuma, em troca de ser
  mais lento"*.
- **O Restaurante é a Cover Pizzaria** (João, 21/10/2026): *"muda pra Cover
  Pizzaria, e pelo nome sim o restaurante será uma pizzaria"*. Salão na
  frente, cozinha com forno a lenha e depósito no fundo; o letreiro está no
  toldo da fachada.

⬜ **A personalidade aprofundada é trabalho da equipe de narrativa** — fala,
história dele, o que ele sabe. O nome (Antônio) e o tipo (ranzinza, lunático,
antissocial, búnquer com estoque) são do João, 20/10/2026.

⬜ **Ele sai de cena em algum momento?** Morre, vira zumbi, fecha a porta de
vez, ou simplesmente continua no rádio até o fim? Em aberto.

⬜ **Contar da namorada é escolha do jogador ou cena marcada?** A diferença não
é de texto, é de código: escolha exige diálogo com opções e um estado que lembra
o que foi dito; cena marcada é um roteiro que dispara num dia e sai barato. A
equipe decide o que quer, e daí sai o que eu programo.

**30/11/2026, com a campanha:** o Antônio continua no rádio até o fim, e é
quem traduz o doutor para o jogador ("tradução: você não corre e não atira").
O Fabiano conta da namorada **em cena marcada**, na manhã do dia 2 (*"E você tá
com ela DENTRO DE CASA?" — "Acorrentada na cama." — "Ah, bom. Acorrentada. Aí
muda tudo."*). Os favores dele são sempre miúdos e para ele mesmo: o pepperoni
no dia 1, o antiácido no dia 2, porque comeu o pepperoni inteiro.

### O doutor do hospital — **Dr. Anderson Farias** (João, 30/11/2026)

O personagem da pasta `personagens/dr_AF` do Drive da equipe: quarentão, cabelo
curto, jaqueta de couro com gola de pelo. O retrato da caixa de fala é a
própria arte da equipe, reduzida.

- **Médico de verdade, louco de verdade.** Entocado no hospital desde o surto,
  transmite pelo rádio que tem a cura. Recebe o Fabiano mandando mostrar os
  dentes ("zumbi não tem gengiva boa").
- **A medicina dele é "avançada"**: o apocalipse desequilibra os três humores
  do corpo — o santo, o forte e o doce —, e a cura são **água benta, cachaça e
  melancia**, batidas juntas.
- **Fala com a esposa o tempo todo**, e responde por ela: "Não é, querida?
  ... Ela gostou de você."
- **É gentil.** Cura os arranhões do Fabiano, entra no rádio para guiar, fez
  dose de sobra "pra tomar com a Vassília no nosso aniversário".
- **É o espelho do Fabiano** (ver a ideia controle): a diferença entre os dois
  é o que o jogo tem a dizer.

### A Vassília

A "esposa" do doutor, trinta anos de casados: **uma vassoura de peruca**,
deitada numa maca atrás de um biombo, com o rosto que ele pintou na piaçava.
O jogador só a vê no último dia. O nome passa por nome de gente até a
revelação; depois, a piada está nele (o Antônio: *"Vassília. VASSília. Como é
que eu não peguei essa?"*).

### O Zé

O dono do Bar do Zé, agora zumbi, de avental atrás do balcão — ainda agarrado
à garrafa especial que "não largava por nada". Devia quarenta reais ao
Antônio. Não fala: é o primeiro zumbi com nome, e a cachaça só sai dele morto.

### Os outros NPCs

Com a campanha (30/11/2026) o elenco que fala fechou em três: o Fabiano, o
Antônio e o doutor. A conversa já é um sistema só, usado pelos três — de
perto, com o jogo parado, e pelo rádio, com o jogo andando
(`rua/caixa_de_fala.gd`). Sobram duas vozes gravadas sem dono em
`som/personagens/` ("mulher" e "velho"), para quando houver quem fale.

### Design de elenco

**30/11/2026:** um homem comum entre dois lunáticos. O Fabiano é o sério da
dupla cômica duas vezes — com o Antônio, que se preparou a vida inteira e só
pensa em pepperoni, e com o doutor, que tem a resposta e é casado com uma
vassoura. Os dois lunáticos não se suportam e dividem o mesmo canal de rádio
("Eu estou ouvindo, senhor do porão." — "É BUNKER!"), e é dessa briga que sai
a orientação do jogador: o doutor diz o que buscar, o Antônio diz como
sobreviver à busca. Ela, a Letícia, não fala: é o prazo.

*Leitura do João, ainda não levada à mesa:* o sobrevivente do búnquer é o
contraste do protagonista — um se preparou e sobreviveu sozinho, o outro não se
preparou e se recusa a ficar sozinho. Um escolheu a porta fechada; o outro
trancou alguém atrás de uma e não vai embora.

## O que a narrativa ainda não tem, e é bom não esquecer

- **Os documentos saíram do jogo em 30/11/2026**, a pedido do João. Eram
  placeholders numerados desde 15/09; no lugar deles entraram os três
  ingredientes da cura.
- **A casa é onde a narrativa acontece** pelo High Concept: desde 30/11/2026
  cada noite tem o rádio (a transmissão do doutor, os dois brigando no canal),
  o boletim da TV, a foto do casal e os ingredientes se juntando na bancada.
  O desenho dela no quarto continua provisório, feito em código.
- ⬜ **Época, país e o que aconteceu no mundo** continuam em aberto. As falas
  não dão nome à cidade.
- ⬜ **O hospital por dentro.** A equipe desenhou no Drive um hospital de ponto
  e clique (corredores, quartos, cantina, um porão "trancado até o Dr. F dar a
  chave"). Não entrou: no jogo o hospital é o prédio da rua, e o doutor está
  num cômodo dele.
