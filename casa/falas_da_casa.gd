## Os textos da casa na campanha (30/11/2026). **So o texto** mora aqui -
## quando cada um aparece e com casa/casa.gd. Escritos como versao final a
## pedido do Joao ("escreve as frases como se fosse versao final, se precisar
## depois eu ajusto"); ate entao a casa mostrava, entre colchetes, que o texto
## era da equipe de narrativa.
##
## A casa e ponto e clique e fala numa caixa so, sem retrato: ali cada texto
## e uma string, e "\n\n" abre paragrafo. **O radio e a excecao** (01/12/2026):
## tem painel proprio, com retrato e voz (casa/painel_do_radio.gd), e por isso
## cada fala dele e uma lista de [quem, linha], como as da rua
## (rua/falas_da_campanha.gd) - quem "" e a narracao. Ele e o Fabiano e ela,
## a Leticia (Joao, 21/10/2026); a casa fala com o jogador por "voce".
##
## **A ordem da cura (01/12/2026).** Joao, jogando: "o dialogo da cura nao
## deveria vir no primeiro dia, o jogador nem teve o choque de ver a situacao
## da namorada ainda". A primeira noite passou a ser dela - a abertura leva ao
## quarto, e o sofa nao deixa dormir sem ve-la -, e a transmissao do doutor so
## toca na noite em que a missao da farmacia fechou, a vespera do hospital.

# --- o radio ------------------------------------------------------------------

const QUEM_E_O_ANTONIO := "Antônio"
const QUEM_E_O_DOUTOR := "Dr. Farias"

## O radio do Antonio, que ele deixa em cima do rack da sala. Antes do fim do
## tutorial ele nao tem radio: o da sala so chia.
const RADIO_ESTATICA := [["", "Só estática."]]

## O radio clicado antes da transmissao (a missao da farmacia por fazer): so
## o Antonio, falando sozinho no canal dele. Nada de doutor nem de cura.
const RADIO_SO_O_ANTONIO := [
	[
		["", "O rádio que o Antônio te deu. Um canal só, e nele só ele."],
		["Antônio", "Câmbio. Tô vivo, tô com azia e tô de olho na rua. Câmbio."],
		["", "Ele não espera resposta."],
	],
	[
		["Antônio", "...e não inventa de sair de noite, muleque. De noite eles vêm em bando."],
		["", "Depois, só chiado."],
	],
]

## **A transmissao**, o gancho da campanha: toca sozinha ao abrir a noite em
## que a missao da farmacia fechou, logo depois da linha do dia - nao depende
## de o jogador clicar no radio. E o que manda ele ao hospital.
const TRANSMISSAO := [
	["", "O rádio que o Antônio te deu começa a chiar em cima do rack. No meio do chiado, uma voz que não é a dele."],
	["Dr. Farias", "...alô? Alô, sobreviventes! Aqui fala o doutor Anderson Farias, direto do hospital."],
	["Dr. Farias", "Eu tenho a cura. Repito: eu TENHO a cura!"],
	["Dr. Farias", "Só me faltam uns ingredientes. E alguém com as pernas boas."],
	["Dr. Farias", "A minha esposa manda um abraço a todos."],
	["", "A voz some no chiado. Você olha para a porta do quarto."],
]

## O radio clicado depois da transmissao e antes de ele conhecer o doutor (a
## noite dela e a missao do hospital): a gravacao se repete.
const RADIO_ANTES_DO_DOUTOR := [
	[
		["Dr. Farias", "...repito: eu tenho a cura. Hospital, ala dos fundos. Venham de dentes limpos."],
		["", "É a mesma gravação, dando a volta."],
	],
	[
		["Dr. Farias", "...a minha esposa manda um abraço a todos."],
		["", "A gravação recomeça."],
	],
]

## O radio clicado nas noites dos ingredientes: os dois dividem o canal. Um
## por noite, na ordem; o ultimo fica.
const RADIO_DOS_DOIS := [
	[
		["", "O doutor está cantando para a esposa. Bolero."],
		["Antônio", "São onze da noite, doutor."],
		["Dr. Farias", "A Vassília adora essa."],
	],
	[
		["Dr. Farias", "Senhor do porão, o senhor por acaso joga xadrez?"],
		["Antônio", "É bunker. E não."],
		["Dr. Farias", "Uma pena. A Vassília também não. Ela nunca mexe as peças."],
	],
	[
		["Dr. Farias", "Rapaz, se estiver ouvindo: descansa. Amanhã tem mais."],
		["", "Por um momento, o doutor parece só um médico."],
	],
]

## O radio clicado na vespera da entrega, com os tres ingredientes em casa.
const RADIO_VESPERA := [
	["Dr. Farias", "É amanhã, querida. Amanhã você fica boa."],
	["", "Ele não está falando com você. Você desliga o rádio."],
]

## O radio clicado com a cura em casa.
const RADIO_COM_A_CURA := [
	["Antônio", "E aí? Já deu pra ela?"],
	["", "Você olha para o frasco, e para a porta do quarto."],
]

# --- a televisao --------------------------------------------------------------

## O boletim da noite, um por dia (o do dia 1 e o primeiro). A emissora roda
## sozinha: o que sobrou foi a programacao gravada. O ultimo fica.
##
## **Nenhum boletim fala de "hoje"** (01/12/2026): a lista anda pelo numero do
## dia, e o dia em que cada missao cai muda com cada dia perdido. O da missa
## dizia "voce reconhece alguns dos que estavam la hoje" na noite do dia 7,
## fosse ele aonde fosse - o Joao ouviu isso tendo ido ao bar. A frase que
## depende do dia dele esta em `TV_DA_MISSA`, que so sai se ele entrou na
## igreja hoje (Travessia.lugares_de_hoje).
const TV := [
	"\"As autoridades pedem calma e recomendam que a população permaneça em casa.\"\n\nO apresentador sorri para a câmera um segundo a mais do que devia.",
	"\"As autoridades continuam pedindo calma.\"\n\nÉ o boletim de ontem. Mudaram só a data no canto da tela.",
	"\"Em instantes, a previsão do tempo.\"\n\nA previsão do tempo não vem. Entra um comercial de colchão.",
	"O comercial de colchão, de novo. \"Durma como se não houvesse amanhã.\"",
	"\"As autoridades...\"\n\nA imagem trava no rosto do apresentador. Fica assim até você desligar.",
	"Barras coloridas e um apito comprido.\n\nEmbaixo, em letra branca: VOLTAMOS JÁ.",
	"Uma missa gravada. A igreja da praça, cheia, num domingo de antes de tudo.\n\nNinguém ali olha para trás.",
	"O comercial de colchão. Você já sabe de cor.",
	"A emissora está fora do ar. Na tela preta dá para ver a sala refletida, e você nela.",
	"Fora do ar.",
]

## O boletim da noite em que ele entrou na igreja (no lugar do do dia): e o
## unico que fala de hoje, e por isso so sai nesse dia. `LUGAR_DA_MISSA` e o
## nome que o mapa da a igreja (rua/campanha.gd, NOME_DA_IGREJA).
const LUGAR_DA_MISSA := "Igreja"
const TV_DA_MISSA := "Uma missa gravada. A igreja da praça, cheia.\n\nVocê reconhece alguns dos que estavam lá hoje. Estão mais magros agora."

# --- os objetos ---------------------------------------------------------------

## Os porta-retratos da sala.
const FOTO := (
	"Você e a Letícia na praia, um verão antes de tudo."
	+ "\n\nEla saiu de olho fechado, como em toda foto. Você nunca conseguiu tirar uma em que ela não estivesse rindo."
)

## A geladeira, conforme o que ja chegou em casa.
const GELADEIRA_VAZIA := "Vazia. Só a luz acende."
const GELADEIRA_COM_A_MELANCIA := "Vazia. Você tentou guardar a melancia aqui, mas ela não coube nem tirando as prateleiras. Ficou na bancada."

## A bancada da cozinha, onde os ingredientes esperam. `%s` e a lista do que
## ja esta nela e a do que falta.
const BANCADA_VAZIA := "A bancada da cozinha. Era aqui que vocês tomavam café."
const BANCADA_SEM_RECEITA := "A bancada da cozinha. Era aqui que vocês tomavam café.\n\nAgora é onde você pensa no que fazer."
## Com a receita na cabeca e nada na bancada ainda. `%s` e a lista do que
## falta.
const BANCADA_COM_A_RECEITA := "A bancada da cozinha, limpa e vazia. É aqui que a receita do doutor vai se juntar.\n\nFalta: %s."
const BANCADA_COM_INGREDIENTES := "Na bancada: %s.\n\nFalta: %s."
const BANCADA_COMPLETA := "Na bancada: a água benta, a cachaça e a melancia.\n\nÉ a receita inteira do doutor. Falta levar para ele preparar."
const BANCADA_COM_A_CURA := "A bancada está vazia de novo. O frasco está no seu bolso."
## O doutor ja recebeu os tres e a dose que ele fez se perdeu no caminho de
## casa: nao ha o que juntar de novo, e voltar la.
const BANCADA_DEPOIS_DA_ENTREGA := "A bancada está vazia de novo. Os ingredientes ficaram com o doutor, e a dose que ele preparou ficou na rua.\n\nAmanhã é voltar ao hospital."

## Como cada ingrediente e chamado numa frase ("a agua benta", "a cachaca do
## Ze").
const NOME_NA_FRASE := {
	"água benta": "a água benta",
	"cachaça": "a cachaça do Zé",
	"melancia": "a melancia",
	"cura": "a cura",
	"antiácido": "o antiácido",
}

# --- a noite que abre ---------------------------------------------------------

## O que entrou em casa hoje, depois da linha do dia. `%s` e o nome do item
## na frase.
const VOLTOU_COM := "Você trouxe %s. Está na bancada da cozinha."
## No dia da entrega ele saiu com os tres e voltou sem chegar ao doutor.
const VOLTOU_COM_OS_INGREDIENTES := "Você voltou com os três ingredientes. Estão de novo na bancada, esperando o doutor."
const VOLTOU_COM_A_CURA := "O frasco do doutor está no seu bolso. Cheira a cachaça e a melancia.\n\nEla está no quarto."
const VOLTOU_SEM_NADA := "Da rua não veio nada."
## A missao do dia fechou longe de casa (a farmacia, o hospital).
const VOLTOU_DA_FARMACIA := "O Antônio tem o antiácido dele, e você tem mais um pente."
const VOLTOU_DO_HOSPITAL := "Água benta, cachaça e melancia. Você repete a receita em voz baixa, para não esquecer."
## O dia deu errado com alguma coisa na mochila. `%s` e o nome do item na
## frase.
const FICOU_NA_RUA := "Ficou na rua: %s. Amanhã vai ser preciso buscar de novo."
const FICOU_NA_RUA_NADA := "Você não carregava nada. Não havia o que perder, a não ser o dia."
## O dia da entrega deu errado com os ingredientes na mochila: eles ja eram
## da bancada, e amanha a campanha poe de novo na mochila (Travessia.ingredientes_a_salvo).
## Texto **proposta** (Claude, 02/12/2026): a equipe decide a frase.
const INGREDIENTES_A_SALVO := "Os ingredientes não se perderam: amanhã eles saem da bancada de novo."

# --- ela ----------------------------------------------------------------------

## Os dias do prazo, como os textos abaixo (e a manha da farmacia, em
## rua/falas_da_campanha.gd) dizem por extenso: e daqui que o jogador fica
## sabendo o que o "faltam N dias" conta. Se Travessia.PRAZO_DA_CURA mudar,
## o casa/conferir_casa.tscn acusa e o texto muda junto.
const DIAS_DO_PRAZO_NO_TEXTO := 10

## Enquanto ele nao a viu nesta partida, a noite abre com isto no lugar do
## "da rua nao veio nada": e o que leva ao quarto.
const AINDA_NAO_A_VIU := "A casa está quieta. No fim do corredor, a porta do quarto está encostada.\n\nA Letícia está lá."

## O sofa, enquanto ele nao a viu: a primeira noite e dela.
const SOFA_ANTES_DE_VE_LA := "Você não vai conseguir dormir sem ver como ela está.\n\nO quarto fica no fim do corredor."

## A primeira vez que ele entra no quarto na partida: o choque. Depois dela,
## entrar mostra o estado de hoje (`ESTADO`, em casa/ela.gd).
const PRIMEIRA_VISITA := (
	"A Letícia está na cama, acorrentada à cabeceira. Foi ela quem pediu a corrente, antes de a febre subir."
	+ "\n\nO curativo na perna já manchou. Ela te olha, tenta um sorriso e esconde as mãos, para você não ver que tremem."
	+ "\n\nVocê viu acontecer com os vizinhos: da mordida ao fim, dez dias."
)

## As escolhas ao clicar nela.
const FALAR_COM_ELA := "Falar com ela"
const SAIR_DE_PERTO := "Sair de perto"

## A escolha que aparece no quarto com a cura em casa, e o que acontece antes
## da tela de fim.
const DAR_A_CURA := "Dar a cura a ela"
const CURA_DADA := (
	"Você segura o queixo dela e vira o frasco inteiro, como o doutor mandou."
	+ "\n\nEla tosse. Puxa a corrente. Fica quieta."
	+ "\n\nVocê conta até dez."
)

## O sofa, com a cura em casa: dormir sem dar a cura nao faz sentido.
const SOFA_COM_A_CURA := "O frasco está no seu bolso e ela está no quarto. Dormir pode esperar."

## A porta do quarto, enquanto a cura nao vem: o que voce pensa ao sair de la.
const SAINDO_DO_QUARTO := "Você fecha a porta devagar, como se ela estivesse dormindo."
