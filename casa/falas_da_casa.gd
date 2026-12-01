## Os textos da casa na campanha (30/11/2026). **So o texto** mora aqui -
## quando cada um aparece e com casa/casa.gd. Escritos como versao final a
## pedido do Joao ("escreve as frases como se fosse versao final, se precisar
## depois eu ajusto"); ate entao a casa mostrava, entre colchetes, que o texto
## era da equipe de narrativa.
##
## A casa e ponto e clique e fala numa caixa so, sem retrato: aqui cada texto
## e uma string, e "\n\n" abre paragrafo. Ele e o Fabiano e ela, a Leticia
## (Joao, 21/10/2026); a casa fala com o jogador por "voce".

# --- o radio ------------------------------------------------------------------

## O radio do Antonio, que ele deixa em cima da mesa da sala. Antes do fim do
## tutorial ele nao tem radio: o da sala so chia.
const RADIO_ESTATICA := "Só estática."

## **A transmissao da primeira noite**, o gancho da campanha: toca sozinha ao
## abrir a noite em que o tutorial acabou, logo depois da linha do dia - nao
## depende de o jogador clicar no radio. E o que manda ele ao hospital.
const TRANSMISSAO := (
	"O rádio que o Antônio te deu começa a chiar em cima da mesa. No meio do chiado, uma voz."
	+ "\n\n\"...alô? Alô, sobreviventes! Aqui fala o doutor Anderson Farias, direto do hospital."
	+ " Eu tenho a cura. Repito: eu TENHO a cura!\""
	+ "\n\n\"Só me faltam uns ingredientes. E alguém com as pernas boas. A minha esposa manda um abraço a todos.\""
	+ "\n\nA voz some no chiado. Você olha para a porta do quarto."
)

## O radio clicado depois da transmissao e antes de ele conhecer o doutor
## (missoes "farmacia" e "hospital"): a gravacao se repete.
const RADIO_ANTES_DO_DOUTOR := [
	"\"...repito: eu tenho a cura. Hospital, ala dos fundos. Venham de dentes limpos.\"\n\nÉ a mesma gravação de ontem, em volta.",
	"\"...a minha esposa manda um abraço a todos.\"\n\nA gravação recomeça.",
]

## O radio clicado nas noites dos ingredientes: os dois dividem o canal. Um
## por noite, na ordem; o ultimo fica.
const RADIO_DOS_DOIS := [
	"O doutor está cantando para a esposa. Bolero.\n\nO Antônio entra no canal: \"São onze da noite, doutor.\"\n\n\"A Vassília adora essa.\"",
	"\"Senhor do porão, o senhor por acaso joga xadrez?\"\n\n\"É bunker. E não.\"\n\n\"Uma pena. A Vassília também não. Ela nunca mexe as peças.\"",
	"\"Rapaz, se estiver ouvindo: descansa. Amanhã tem mais.\"\n\nPor um momento, o doutor parece só um médico.",
]

## O radio clicado na vespera da entrega, com os tres ingredientes em casa.
const RADIO_VESPERA := "\"É amanhã, querida. Amanhã você fica boa.\"\n\nEle não está falando com você. Você desliga o rádio."

## O radio clicado com a cura em casa.
const RADIO_COM_A_CURA := "O Antônio: \"E aí? Já deu pra ela?\"\n\nVocê olha para o frasco, e para a porta do quarto."

# --- a televisao --------------------------------------------------------------

## O boletim da noite, um por dia (o do dia 1 e o primeiro). A emissora roda
## sozinha: o que sobrou foi a programacao gravada. O ultimo fica.
const TV := [
	"\"As autoridades pedem calma e recomendam que a população permaneça em casa.\"\n\nO apresentador sorri para a câmera um segundo a mais do que devia.",
	"\"As autoridades continuam pedindo calma.\"\n\nÉ o boletim de ontem. Mudaram só a data no canto da tela.",
	"\"Em instantes, a previsão do tempo.\"\n\nA previsão do tempo não vem. Entra um comercial de colchão.",
	"O comercial de colchão, de novo. \"Durma como se não houvesse amanhã.\"",
	"\"As autoridades...\"\n\nA imagem trava no rosto do apresentador. Fica assim até você desligar.",
	"Barras coloridas e um apito comprido.\n\nEmbaixo, em letra branca: VOLTAMOS JÁ.",
	"Uma missa gravada. A igreja da praça, cheia.\n\nVocê reconhece alguns dos que estavam lá hoje. Estão mais magros agora.",
	"O comercial de colchão. Você já sabe de cor.",
	"A emissora está fora do ar. Na tela preta dá para ver a sala refletida, e você nela.",
	"Fora do ar.",
]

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

# --- ela ----------------------------------------------------------------------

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

## A porta do quarto, enquanto a cura nao vem. Um por estagio dela seria da
## casa/ela.gd; este e o que voce pensa ao sair de la.
const SAINDO_DO_QUARTO := "Você fecha a porta devagar, como se ela estivesse dormindo."
