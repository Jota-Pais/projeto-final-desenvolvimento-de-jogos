## As falas da campanha (30/11/2026): do dia 2 ao fim do jogo. **So o texto**
## mora aqui - quando cada fala toca e com rua/campanha.gd, que e quem roda
## as missoes.
##
## A direcao e do Joao (30/11/2026): "mata esse esquema de documentos";
## depois do dia 1 o jogador e guiado ate o hospital, onde um doutor maluco
## diz saber a cura e precisa dela para a "esposa" - que no fim se descobre
## ser uma vassoura -, e vai mandando buscar cada item da cura, "coisas bem
## comicas e aleatorias". As palavras sao minhas, escritas como versao final
## a pedido dele ("escreve as frases como se fosse versao final, se precisar
## depois eu ajusto"), no tom do roteiro dele para o tutorial: o "pra", o
## "ta", o "muleque" do Antonio.
##
## O doutor e o **Dr. Anderson Farias**, o personagem da pasta `personagens`
## do Drive da equipe. A esposa e a **Vassilia**: passa por nome de gente ate
## a revelacao, e depois a piada esta no proprio nome. As pistas estao
## plantadas desde a primeira conversa (calada, dura, "magra que nem um cabo
## de vassoura").
##
## Como em rua/falas_do_tutorial.gd, toda fala e uma lista de [quem, linha];
## linhas seguidas do mesmo personagem saem na mesma caixa. O comentario de
## cada uma diz se e de perto (o jogo para) ou pelo radio (o jogo segue).

const QUEM_E_VOCE := "Você"
const QUEM_E_O_ANTONIO := "Antônio"
const QUEM_E_O_DOUTOR := "Dr. Farias"

## A voz de cada um enquanto a fala e escrita (som/personagens/). O doutor
## fica com a gravacao "veterano", que estava sem dono - palpite: troca-se
## aqui.
const VOZES := { QUEM_E_O_ANTONIO: "vizinho", QUEM_E_VOCE: "pp", QUEM_E_O_DOUTOR: "veterano" }

## Os nomes das coisas, como aparecem na mochila, no objetivo e nos avisos. Os
## tres ingredientes sao os de Travessia.INGREDIENTES, na mesma grafia.
const ANTIACIDO := "antiácido"
const AGUA_BENTA := "água benta"
const CACHACA := "cachaça"
const MELANCIA := "melancia"
const CURA := "cura"
const NOME_DA_ESPOSA := "Vassília"
const NOME_DO_ZE := "Zé"

## O objetivo do alto da tela, por passo de cada missao.
const OBJETIVOS := {
	"voltar": "Voltar para casa antes de escurecer",
	"farmacia_ir": "Buscar o antiácido do Antônio na Farmácia",
	"farmacia_voltar": "Levar o antiácido ao portão do Antônio",
	"hospital_ir": "Achar o doutor no Hospital",
	"agua_benta_ir": "Pegar a água benta na Igreja",
	"agua_benta_voltar": "Levar a água benta para casa",
	"cachaca_ir": "Buscar a cachaça no Bar do Zé",
	"cachaca_ze": "Tirar a cachaça do Zé",
	"cachaca_voltar": "Levar a cachaça para casa",
	"melancia_ir": "Achar uma melancia inteira no barraco do vendedor",
	"melancia_voltar": "Levar a melancia para casa, sem correr",
	"entrega_ir": "Levar os três ingredientes ao doutor",
	"entrega_de_novo": "Buscar outra dose da cura com o doutor",
	"entrega_voltar": "Levar a cura para casa",
	"sem_balas": "Sem balas: buscar munição",
	"sem_balas_portao": "Sem balas: pegar um pente no portão do Antônio",
}

## Os avisos curtos embaixo do objetivo, que somem sozinhos.
const AVISOS := {
	"saida": "O bloqueio da avenida caiu: dá para sair do bairro",
	"antiacido": "Você pegou: antiácido",
	"pente": "Você recebeu: um pente de 9mm",
	"curado": "O doutor fez um curativo: vida cheia",
	"canal": "O doutor entrou no seu rádio",
	"agua_benta": "Você pegou: água benta",
	"cachaca": "Você pegou: a cachaça do Zé",
	"melancia": "Você pegou: uma melancia. Carregando, você não corre nem usa as mãos",
	"melancia_no_chao": "A melancia ficou no chão. Segure E para pegar de novo",
	"ingredientes": "Na mochila: água benta, cachaça e melancia",
	"doze": "Você recebeu: Doze 2 canos. Q troca de arma",
	"cura": "Você recebeu: a cura",
	"socorro": "O Antônio te deu: %d %s",
}

# --- o fim do dia 1 -----------------------------------------------------------

## De perto, no portao, logo depois da 9mm: fecha o tutorial no lugar do
## antigo "valeu por jogar a beta".
const DEPOIS_DA_9MM: Array = [
	["Antônio", "Agora some daqui e se tranca em casa antes de escurecer. De noite eles vêm em bando."],
	["Antônio", "E fica com o rádio. Vai que eu preciso de mais alguma coisa."],
]

# --- dia 2: a farmacia --------------------------------------------------------

## Pelo radio, de manha, na porta de casa. E aqui que o Fabiano conta da
## Leticia.
##
## **Sem doutor e sem cura (01/12/2026).** Joao, jogando: "o dialogo da cura
## nao deveria vir no primeiro dia, o jogador nem teve o choque de ver a
## situacao da namorada ainda". A transmissao do doutor saiu da primeira noite
## e toca na noite DESTE dia (casa/casa.gd), entao aqui ninguem sabe de cura:
## ele viu a Leticia ontem, conta ao Antonio, e o Antonio diz quanto tempo ela
## tem - os dez dias do prazo (Travessia.PRAZO_DA_CURA; o texto por extenso
## e conferido em casa/conferir_casa.tscn). O medico do radio passou para a
## manha do hospital.
const FARMACIA_MANHA: Array = [
	["Antônio", "Tá vivo, muleque? Ótimo. Escuta: a horda de ontem à noite passou por cima do bloqueio da avenida. Dá pra sair do bairro agora."],
	["Você", "Antônio... a minha namorada foi mordida."],
	["Antônio", "E você tá com ela DENTRO DE CASA?"],
	["Você", "Acorrentada na cama."],
	["Antônio", "Ah, bom. Acorrentada. Aí muda tudo."],
	["Você", "Ela ainda fala comigo. Deve ter um jeito de parar isso."],
	["Antônio", "Se tem, eu nunca vi. Dez dias, muleque: foi o que durou todo mundo que eu vi ser mordido."],
	["Antônio", "Mas parado aí você não ajuda ninguém. Hoje você vai até a farmácia da avenida e volta. Treino."],
	["Antônio", "E já que vai lá, me traz um antiácido. O pepperoni não caiu bem."],
]

## Pelo radio, quando ele passa do bloqueio caido e pisa na avenida.
const FARMACIA_SAIDA: Array = [
	["Antônio", "Isso. Agora segue a avenida pro noroeste. Ela passa na frente da farmácia e, lá no fim, do hospital."],
	["Antônio", "Aperta M se ficar perdido. O mapa marca aonde você tem que ir."],
]

## Pelo radio, no primeiro tiro que ele da na campanha.
const PRIMEIRO_TIRO: Array = [
	["Antônio", "Eu ouvi esse daqui! Cada tiro chama todo zumbi do quarteirão."],
	["Antônio", "Bala é pra emergência, não pra abrir caminho. Agora sai daí, que eles tão vindo."],
]

## Pelo radio, uma vez por dia, quando a tarde ja vai longe e ele ainda nao
## esta voltando.
const A_HORA: Array = [
	["Antônio", "Olha a hora, muleque. Depois que escurece eles vêm em bando. Se não der tempo, dá meia-volta e tenta amanhã."],
]

## Pelo radio, entrando na farmacia.
const FARMACIA_CHEGADA: Array = [
	["Antônio", "É aí. Segura E nas prateleiras e vasculha até achar."],
]

## Pelo radio, com o antiacido na mao.
const FARMACIA_PEGOU: Array = [
	["Você", "Achei o seu antiácido."],
	["Antônio", "Meu herói. Traz pro portão, e ligeiro, que tá queimando aqui."],
]

## De perto, no portao do Antonio: a entrega e o pente. A ultima linha planta
## o radio da noite: e nesta que a transmissao do doutor toca.
const FARMACIA_ENTREGA: Array = [
	["Antônio", "Passa pra cá. Ahh... graças a Deus."],
	["Você", "Você comeu o pepperoni inteiro de uma vez, não comeu?"],
	["Antônio", "Não vem ao caso. Toma, pelo serviço: mais um pente."],
	["Antônio", "Agora vai ficar com a sua moça. E deixa esse rádio ligado: de noite, às vezes, ele pega coisa."],
]

# --- dia 3: o hospital --------------------------------------------------------

## Pelo radio, de manha. E aqui que ele conta ao Antonio do medico que pegou
## no radio na noite anterior (ate 01/12/2026 isso era na manha da farmacia,
## quando a transmissao tocava na primeira noite).
const HOSPITAL_MANHA: Array = [
	["Você", "Antônio, ontem à noite eu peguei um homem no rádio. Um médico. Ele disse que tem a cura."],
	["Antônio", "Ah, o Farias. O doutor do hospital. Louco de pedra, aquele ali."],
	["Você", "Louco ou não, é a única pista que eu tenho. Ela piorou."],
	["Antônio", "Então é hoje. Segue a avenida até o fim, passa da farmácia: é o prédio grande de tijolo, com o estacionamento na frente."],
	["Antônio", "O doido deve estar entocado lá dentro. Se ele pedir pra ver seus dentes, mostra e não discute."],
]

## Pelo radio, chegando ao estacionamento.
const HOSPITAL_ESTACIONAMENTO: Array = [
	["Antônio", "Tá vendo quantos? Estacionamento de hospital no dia do surto: tudo que é gente veio parar aí."],
	["Antônio", "Faz o seguinte: vai agachado por trás dos carros, de um em um. E não atira aqui nem por decreto."],
]

## De perto, dentro do hospital: o doutor. E a conversa que arma o resto do
## jogo - a receita, a esposa atras da cortina, o radio.
const HOSPITAL_DOUTOR: Array = [
	["Dr. Farias", "PARADO! Mostra os dentes."],
	["Você", "O quê?"],
	["Dr. Farias", "Os dentes! Zumbi não tem gengiva boa."],
	["Você", "...Assim?"],
	["Dr. Farias", "Hm. Tártaro, mas vivo. Pode chegar."],
	["Você", "O senhor é o doutor do rádio? O que tem a cura?"],
	["Dr. Farias", "Doutor Anderson Farias. E tenho, sim. Quer dizer: tenho a receita. Os ingredientes é que são o problema."],
	["Você", "Minha namorada foi mordida. Eu busco o que for preciso."],
	["Dr. Farias", "Eu sei como é, rapaz. A minha esposa também não anda nada bem."],
	["Dr. Farias", "Não é, Vassília?"],
	["Dr. Farias", "..."],
	["Dr. Farias", "Ela mandou um oi."],
	["Você", "Eu... não ouvi nada."],
	["Dr. Farias", "Ela fala baixo. Sempre foi discreta. E desde o surto, então: calada, dura, magra que nem um cabo de vassoura."],
	["Dr. Farias", "Mas vamos ao que interessa. O apocalipse desequilibra os três humores do corpo: o santo, o forte e o doce."],
	["Você", "Isso... é medicina?"],
	["Dr. Farias", "É medicina AVANÇADA. Primeiro o santo: água benta, da pia da igreja. Depois o forte: a cachaça do Bar do Zé. Por último o doce: uma melancia inteira."],
	["Você", "Água benta, cachaça e melancia."],
	["Dr. Farias", "Repetiu certinho. Vai longe, esse menino. Não é, querida?"],
	["Dr. Farias", "..."],
	["Dr. Farias", "Ela gostou de você."],
	["Dr. Farias", "Um de cada vez. Leva pra sua casa e guarda. Quando tiver os três, traz tudo junto: eu preparo duas doses, uma pra sua moça e uma pra minha Vassília."],
	["Dr. Farias", "E deixa eu ver esses arranhões. Fica quieto. Pronto, novo em folha."],
	["Dr. Farias", "Agora me dá esse rádio. Canal dois... feito. Daqui pra frente você me escuta também."],
]

## Pelo radio, saindo do hospital: os dois se conhecem.
const HOSPITAL_SAINDO: Array = [
	["Antônio", "E aí, o doido te atendeu?"],
	["Você", "Atendeu. Ele quer água benta, cachaça e melancia."],
	["Antônio", "...Isso é a cura ou a festa de São João?"],
	["Dr. Farias", "Eu estou ouvindo, senhor do porão."],
	["Antônio", "É BUNKER! E quem deixou esse sujeito entrar no meu canal?"],
]

# --- dia 4: a agua benta ------------------------------------------------------

## Pelo radio, de manha.
const AGUA_BENTA_MANHA: Array = [
	["Dr. Farias", "Bom dia, rapaz! Hoje é o santo: a água benta. A igreja fica do lado da praça, pro nordeste da sua casa."],
	["Antônio", "A missa de domingo nunca acabou lá dentro. Tá cheio deles, parados, virados pro altar."],
	["Dr. Farias", "A pia fica lá na frente, do lado do altar. Vasculha ela e enche o frasco."],
]

## Pelo radio, chegando a porta da igreja.
const AGUA_BENTA_PORTA: Array = [
	["Antônio", "Eles tão de costas pra porta. Faz o seguinte: aperta C, entra agachado e vai pelas laterais, atrás dos bancos."],
	["Antônio", "E nada de tiro. Lá dentro o eco chama o bairro inteiro."],
]

## Pelo radio, com a agua benta na mochila.
const AGUA_BENTA_PEGOU: Array = [
	["Você", "Peguei a água benta."],
	["Dr. Farias", "Benzeu-se antes? Não? Tudo bem, funciona igual."],
	["Antônio", "Sai do jeito que entrou: agachado e de bico calado. E leva isso pra casa."],
]

# --- dia 5: a cachaca ---------------------------------------------------------

## Pelo radio, de manha. No fim dela o jogador recebe a Doze 2 canos (o aviso
## "doze"): a recompensa da agua benta chega no dia em que a missao pede mais
## que a 9mm.
const CACHACA_MANHA: Array = [
	["Dr. Farias", "Hoje é o forte: a cachaça do Bar do Zé. Fica depois do hospital, pro oeste, na beira da estrada."],
	["Antônio", "O Zé. Me devia quarenta reais, o desgraçado."],
	["Dr. Farias", "Tem que ser a dele. O Zé guardava uma garrafa especial e não largava dela por nada."],
	["Antônio", "Antes de sair, olha na sua calçada: joguei um presente por cima do muro. Hoje você vai precisar de mais que a 9mm."],
]

## Pelo radio, entrando no bar.
const CACHACA_CHEGADA: Array = [
	["Antônio", "Bar é bom por um motivo: garrafa vazia é o que não falta. Pega umas, que elas fazem mais barulho que pedra."],
]

## Pelo radio, quando ele vasculha o bar e nao acha a cachaca (ou chega perto
## do balcao): a virada da missao.
const CACHACA_E_O_ZE: Array = [
	["Você", "Aqui só tem garrafa vazia."],
	["Dr. Farias", "Eu avisei: ele não largava dela. Procura o Zé."],
	["Antônio", "O de avental, atrás do balcão. Ele não vai te entregar por bem."],
	["Antônio", "Vai ter que ser no tiro. E depois do tiro você vasculha ele e corre, que vão vir todos."],
]

## Pelo radio, com a cachaca na mochila.
const CACHACA_PEGOU: Array = [
	["Você", "Peguei. Tava na mão dele."],
	["Antônio", "Então os quarenta reais tão pagos. Descansa em paz, Zé."],
	["Dr. Farias", "Não bebe no caminho! É remédio."],
]

# --- dia 6: a melancia --------------------------------------------------------

## Pelo radio, de manha.
const MELANCIA_MANHA: Array = [
	["Dr. Farias", "Por último, o doce! Uma melancia. Inteira, sem rachadura nenhuma."],
	["Antônio", "Tinha um vendedor de melancia na estrada do posto, depois do hospital. O barraco dele ainda tá lá."],
	["Dr. Farias", "Noventa e dois por cento água, oito por cento esperança. É o ingrediente mais importante."],
]

## Pelo radio, chegando a banca (01/12/2026). Joao, jogando: "nao fez muito
## sentido a parte de pegar a melancia, cheio de melancia na rua, por que eu
## peguei uma la dentro na caixa?". As da banca e as que rolaram para a rua
## estao ao sol desde o surto: racharam e apodreceram (rua/enfeite.gd as
## desenha assim). O doutor pediu uma inteira, e as inteiras o vendedor
## guardava na caixa fechada, dentro do barraco.
const MELANCIA_CHEGADA: Array = [
	["Você", "Tem melancia pra todo lado aqui. Qual eu levo?"],
	["Dr. Farias", "Nenhuma dessas! Olha direito: estão no sol desde o surto. Racharam todas."],
	["Antônio", "O vendedor guardava as boas lá dentro, em caixa fechada. Vasculha o barraco."],
]

## Pelo radio, com a melancia nos bracos: a virada da missao.
const MELANCIA_PEGOU: Array = [
	["Você", "Peguei. É pesada."],
	["Dr. Farias", "Com as duas mãos, rapaz! Se cair, racha, e melancia rachada não cura nem resfriado."],
	["Antônio", "Tradução: você não corre e não atira até chegar em casa. Vai pelas beiradas, agachado perto deles."],
	["Antônio", "Se apertar, larga ela no chão. Resolve o problema e volta pra buscar."],
]

## Pelo radio, a primeira vez que ele larga a melancia.
const MELANCIA_LARGOU: Array = [
	["Dr. Farias", "Você LARGOU a melancia?"],
	["Antônio", "Deixa o menino trabalhar, doutor."],
]

# --- dia 7: a entrega ---------------------------------------------------------

## Pelo radio, de manha, saindo de casa com os tres ingredientes.
const ENTREGA_MANHA: Array = [
	["Dr. Farias", "É hoje! Traz os três. A Vassília já pôs até o vestido bom."],
	["Antônio", "Amarra a melancia nas costas dessa vez, gênio."],
	["Você", "...Dava pra ter feito isso ontem?"],
	["Antônio", "Dava. Você não perguntou."],
	["Antônio", "E toma cuidado: cada noite que passa tem mais deles na rua. Hoje a avenida tá um formigueiro."],
]

## De perto, no hospital: o doutor prepara a cura. Depois desta ele anda ate a
## maca.
const ENTREGA_PREPARO: Array = [
	["Dr. Farias", "Chegou! E trouxe tudo! Deixa eu ver... água benta, cachaça, melancia. Perfeito."],
	["Dr. Farias", "Agora é só bater tudo junto. Não repara no barulho."],
	["Dr. Farias", "Pronto. Duas doses. Uma pra sua moça, uma pra minha esposa."],
	["Dr. Farias", "Primeiro as damas. Vem, vou te apresentar. Querida, o rapaz chegou!"],
]

## De perto, ao lado da maca: a revelacao.
const ENTREGA_REVELACAO: Array = [
	["Você", "Doutor... isso é uma vassoura."],
	["Dr. Farias", "Mais respeito! É a Vassília. Trinta anos de casados."],
	["Você", "É uma vassoura de peruca."],
	["Dr. Farias", "Ela emagreceu muito, eu sei. Mas olha só: uma gota... pronto. Viu? Viu a cor voltando?"],
	["Você", "...Não."],
	["Dr. Farias", "Você não conhece ela como eu conheço."],
	["Antônio", "Deixa eu ver se entendi. Você atravessou a cidade atrás da receita de um homem casado com uma vassoura."],
	["Você", "Não fala nada."],
	["Antônio", "Vassília. VASSília. Como é que eu não peguei essa?"],
	["Dr. Farias", "Toma a sua dose. Uma colher... não, o frasco inteiro. Medicina avançada."],
	["Você", "Doutor... e se ela não melhorar?"],
	["Dr. Farias", "Aí você faz o que eu faço, rapaz: fica do lado dela."],
]

## Pelo radio, saindo do hospital com a cura.
const ENTREGA_SAINDO: Array = [
	["Antônio", "Olha, muleque: cachaça com melancia e água de igreja. Pior do que ela já tá, não fica."],
	["Antônio", "Leva isso pra casa. E me conta amanhã se funcionou."],
]

## De perto, no hospital, se ele perdeu a cura no caminho e voltou para
## buscar outra dose.
const ENTREGA_DE_NOVO: Array = [
	["Dr. Farias", "Perdeu a dose? Ainda bem que eu fiz de sobra. Era pra tomar com a Vassília no nosso aniversário."],
	["Dr. Farias", "Toma. E dessa vez segura firme."],
]

# --- o que vale para qualquer dia ---------------------------------------------

## Pelo radio, de manha, quando a missao de ontem nao fechou e o dia repete.
## Uma por vez, na ordem; a ultima fica. As duas primeiras sao do Antonio
## (01/12/2026): o doutor so entra no radio na vespera do hospital, e quem
## repete a farmacia duas vezes nao pode ouvir a voz dele antes disso.
const DE_NOVO: Array = [
	[["Antônio", "Ontem não deu. Acontece. Hoje você faz a mesma coisa, só que direito."]],
	[["Antônio", "De novo. E dessa vez volta inteiro e antes de escurecer."]],
	[["Dr. Farias", "Rapaz, eu não quero apressar ninguém, mas a minha Vassília não tem o dia todo."]],
	[["Antônio", "Tá virando rotina, muleque. Vai e volta. Sem inventar."]],
]

## Pelo radio, de manha, quando faltam dois dias ou menos para o prazo.
const PRAZO_CURTO: Array = [
	["Dr. Farias", "Rapaz, pelo que você me contou da sua moça, ela não tem muito mais tempo. É agora ou nunca."],
]

## **Sem bala** (01/12/2026). Joao, jogando: "e como eu mato o seu ze sem balas
## na arma? o jogo deveria prever isso e se eu tiver sem bala ele me guia ate
## mais balas ou uma arma nova". Pelo radio, uma vez por dia, na hora em que
## ele fica sem bala para todas as armas que carrega (rua/campanha.gd,
## `_olhar_as_balas`). A primeira manda ao portao do Antonio, que e a saida
## que sempre existe; a segunda, a um lugar com municao que o mapa conhece.
const SEM_BALA_PORTAO: Array = [
	["Você", "Antônio, acabou a munição."],
	["Antônio", "Zerou? Eu avisei: bala é pra emergência."],
	["Antônio", "Passa no meu portão que eu te jogo um pente. Um só, e é o de hoje."],
]
const SEM_BALA_MAPA: Array = [
	["Você", "Antônio, acabou a munição."],
	["Antônio", "Zerou? Eu avisei: bala é pra emergência."],
	["Antônio", "Segue a seta: é o lugar mais perto onde eu sei que sobrou coisa. Se apertar, passa no meu portão que eu te jogo um pente."],
]

## Pelo radio, quando ele zera de novo no mesmo dia, ja com o pente do portao
## gasto: com outro lugar para ir, e sem nenhum.
const SEM_BALA_DE_NOVO: Array = [
	["Antônio", "De novo zerado? Hoje eu não tenho mais pente. Segue a seta: lá ainda sobrou coisa."],
]
const SEM_BALA_E_SEM_PENTE: Array = [
	["Antônio", "De novo zerado? Hoje eu não tenho mais pente, muleque. Sai daí agachado e volta amanhã."],
]

## De perto, no portao: o pente de socorro, uma vez por dia, so para quem
## chega sem bala nenhuma.
const SOCORRO_DO_ANTONIO: Array = [
	["Antônio", "Toma. E escuta: cada tiro derruba um e chama dez."],
	["Antônio", "Hoje não tem mais. Faz valer."],
]

## Pelo radio, na rua, quando a missao do dia ja esta ganha e so falta voltar
## para casa (as que fecham longe de casa: a farmacia e o hospital ja tem a
## deixa na propria conversa; esta e a reserva).
const VOLTAR: Array = [
	["Antônio", "Por hoje chega. Volta pra casa antes de escurecer."],
]
