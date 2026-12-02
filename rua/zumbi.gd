extends CharacterBody2D
## O zumbi. Escrito para servir a core mechanic: ele **existe para atrapalhar o
## vasculho**, e nao para ser um combate.
##
## O High Concept define tres coisas que estao implementadas aqui:
##
##  - **campo de visao** - ele nao sabe onde voce esta. Ve num cone, e parede
##    corta a linha de visao. Entrar numa casa quebra a perseguicao; ficar
##    dentro dela com ele tambem te encurrala;
##  - **horda** - quem enxerga voce chama quem esta perto. Um zumbi nao e
##    ameaca, tres sao;
##  - **pressao sobre a mesma acao** - o toque dele interrompe o vasculho, te
##    empurra e tira vida (DANO por toque; a vida voltou em 30/09/2026). Nao
##    existe atacar de volta; a resposta e sair de perto.
##
## Ele e **mais lento que voce andando** (82,5 contra 140, e 230 correndo). Da
## para sempre fugir, de proposito: o que ele tira nao e vida, e o tempo que
## voce precisava para terminar de vasculhar. (Isto e o zumbi comum. Desde
## 30/11/2026 ha tipos, e um deles, o corredor, passa de quem anda - mas
## nenhum passa de quem corre: fugir continua sempre possivel. Ver "Os
## tipos".)
##
## Nao reaproveita nada do `inimigo.gd` da cena de teste, que perseguia em
## linha reta a partir de qualquer distancia e atravessava o mapa inteiro.
##
## ## Ele nao te perde por ter te tocado (30/09/2026)
##
## Queixa do Joao: "quando eles me batem eles estao me perdendo". Era
## verdade, e por tres motivos que se somavam:
##
##  - a cara dele seguia a velocidade. No toque os dois corpos se empurram, a
##    velocidade dele vira para o lado, e voce saia do cone de 110 graus;
##  - fora do cone ele passava a PROCURANDO, e como "onde viu por ultimo" era
##    a 40 px dele, desistia no mesmo quadro - voltava a vagar com voce ao
##    lado;
##  - o empurrao te tira 65 px dele, o bastante para o cone sideways nao te
##    pegar de novo.
##
## Agora quem persegue **olha para voce**, e nao para onde esta andando (o cone
## so decide quem ainda nao te viu); quem acabou de te tocar continua sabendo
## onde voce esta por MEMORIA_DO_TOQUE segundos, parede ou nao; e quem chega
## onde te viu por ultimo e nao te acha **fica olhando em volta** por
## SEGUNDOS_OLHANDO_EM_VOLTA antes de desistir. Perder ele continua possivel:
## parede no meio e distancia. E o que o High Concept pede - entrar numa casa
## quebra a perseguicao -, so que agora e a casa que quebra, nao o tapa.
##
## ## A vida dele (03/10/2026)
##
## Pedido do Joao: "zumbi sofrendo dano e morrendo, eles devem ter uma vida".
## Ate aqui o tiro derrubava de uma vez (ver arma.gd). Agora ele tem
## VIDA_CHEIA, cada projetil tira o `dano` da arma (a Beretta, 20: cinco tiros
## "por enquanto", Joao, 05/10/2026 - vida e dano em unidade de vida, nao em
## balas), o tiro que nao mata o faz recuar e mostrar o dano, e o que mata o
## derruba **e o deixa parado, atordoado, enquanto a animacao do dano dura**
## (01/12/2026, ver SEGUNDOS_ATORDOADO). O corpo fica no chao SEGUNDOS_NO_CHAO e some - **a nao ser que ele
## carregue algo** (`inventario`): ai fica ate o fim do dia (regra dele,
## 05/10). **O corpo se vasculha** como um movel (segure E): o inventario dele
## e o `achados` de um vasculhavel que nasce em cima do corpo - hoje vazio,
## porque o que um zumbi carrega e decisao de mesa. As animacoes `dano`,
## `morrer` e `toque` entram pela folha (rua/boneco.gd, `tocar()`); enquanto
## nao existem, o codigo mostra um clarao vermelho, a queda de lado (parado na
## pose, nao andando - Joao, 05/10: "nao so ficar caminhando de lado no chao")
## e uma investida de INVESTIDA px no toque. Em 05/10 ele pediu as animacoes
## de ataque e de morto de verdade, geradas no PixelLab (rua/arte/zumbi/).
##
## ## Metade do tamanho e da velocidade (20/10/2026)
##
## Pedido do Joao: "o mundo ta muito pequeno, deixa o personagem e zumbis com
## metade do tamanho e metade da velocidade", com a camera mais perto (zoom 2,
## em jogador.gd). O corpo foi de 30 x 44 para 15 x 22, o desenho para escala
## 0,5 (rua/boneco.gd), as velocidades de 70/165 para 35/82,5, o toque de 48
## para 24 px. A vista (520), o chamado (700) e as distancias do vaguear e da
## chegada cairam pela metade junto, por decisao dele: na tela o zumbi ve, chama
## e anda como antes - so o mundo ficou duas vezes maior em volta dele.
##
## ## Os tipos (30/11/2026)
##
## Pedido do Joao: "quero que crie tipo de zumbies diferentes e mais fortes ou
## fracos pra termos dificuldade escalavel". Ate aqui todo zumbi era o mesmo, e
## a unica coisa que apertava de um dia para o outro era a quantidade. Agora
## cada zumbi e de um tipo (`TIPOS`, mais abaixo: o comum de sempre, o podre, o
## corredor, o parrudo e o vigia), e o que muda de um dia para o outro e a
## **mistura** deles (`MISTURA_POR_DIA`) - e esse o botao da dificuldade. O que
## era constante de todo zumbi (vida, dano, velocidade, vista, chamado) virou
## numero do tipo; as constantes continuam aqui e sao as do comum.

const TAMANHO := Vector2(15.0, 22.0)

const VELOCIDADE_VAGANDO := 35.0
const VELOCIDADE_PERSEGUINDO := 82.5

## Ate onde ele ve, e a abertura do cone. Parede corta a linha de visao.
const ALCANCE_DA_VISTA := 260.0
const ABERTURA_DA_VISTA := 110.0

## Quanto o alcance da vista cresce na noite fechada: 0.35 leva os 260 px a
## 351 px as 05:00, subindo aos poucos a partir das 19:00.
##
## **Nao e realismo** - zumbi nao ve melhor no escuro. E a mesma razao de a rua
## encher: a noite existe para te empurrar pra casa, e ficar invisivel andando
## a noite toda tiraria o aperto dela. Quem le o quanto de noite e o relogio.
const VISTA_A_MAIS_DE_NOITE := 0.35

## Quem enxerga o jogador avisa os zumbis vagando dentro deste raio. E o que
## faz horda se formar sem sistema de onda nenhum.
const ALCANCE_DO_CHAMADO := 350.0

## Quantos segundos ele aceita ficar **travado** antes de desistir e voltar a
## vagar. Travado = nao saiu do lugar, nao = nao chegou mais perto.
##
## Duas versoes anteriores estavam erradas e o teste pegou as duas:
##
##  - limite de tempo fixo (4 s) fazia ele desistir no meio do caminho, porque
##    atravessar a casa da calcada ate o quarto do fundo da 1085 px e leva 6,6 s
##    a 165 px/s. Entrar em casa virava abrigo garantido;
##  - distancia em linha reta ate o alvo tambem nao serve: contornando a casa
##    para chegar na porta, a linha reta AUMENTA, e ele desistia exatamente
##    quando estava fazendo a coisa certa.
##
## Distancia andada nao tem esses dois furos.
const SEGUNDOS_SEM_PROGRESSO := 3.0

## Quanto ele tem que andar nesse tempo para nao ser considerado travado.
const PASSO_MINIMO := 12.0

## Quanto tempo ele fica parado olhando em volta quando chega onde te viu por
## ultimo e nao te acha, antes de voltar a vagar (30/09/2026). Antes desistia
## no mesmo quadro em que chegava - e como "onde viu por ultimo" ficava a
## 40 px dele depois de um toque, desistia com voce do lado. Uma volta inteira
## da cara neste tempo: quem estiver no alcance e sem parede no meio e visto.
const SEGUNDOS_OLHANDO_EM_VOLTA := 2.0

## Por quanto tempo quem acabou de te tocar continua sabendo onde voce esta,
## mesmo sem te ver (30/09/2026). Quem encostou em voce nao precisa de olho:
## e o empurrao, o carro no meio ou a quina da casa nao fazem ele esquecer
## de uma vez.
const MEMORIA_DO_TOQUE := 2.0

const DISTANCIA_DO_TOQUE := 24.0
## O golpe: ele para SEGUNDOS_DO_GOLPE para bater (e a animacao `toque`, ou a
## investida de codigo: o boneco avanca INVESTIDA px do desenho - metade disso
## no mundo, com a escala do boneco - e volta em SEGUNDOS_DA_INVESTIDA).
## Proposta de 05/10/2026 - a parada e o que faz o golpe se ler como golpe, e e
## uma brecha de 0,3 s para sair de perto.
const SEGUNDOS_DO_GOLPE := 0.3
const INVESTIDA := 8.0
const SEGUNDOS_DA_INVESTIDA := 0.25
## Quanto de vida cada toque tira. 12 em 100: nove toques derrubam, e com a
## espera de 1,1 s entre toques um zumbi sozinho leva dez segundos para isso -
## tempo de sobra para sair de perto. Tres zumbis, nao.
const DANO := 12.0
## A espera continua existindo depois que a vida saiu (16/09/2026): sem ela o
## toque interromperia o vasculho todo quadro, e ficar encostado num zumbi seria
## indistinguivel de ficar longe dele - nos dois casos a barra nunca anda.
const ESPERA_ENTRE_TOQUES := 1.1

## A vida dele (03/10/2026), em unidade de vida. Ver o cabecalho; o dano de
## cada arma esta na ficha dela, em arma.gd.
const VIDA_CHEIA := 100.0
## O corpo como vasculhavel: quanto tempo leva para vasculhar (proposta) e o
## tamanho da zona em volta dele, mais ou menos o boneco deitado.
const SEGUNDOS_PARA_VASCULHAR_O_CORPO := 2.0
const TAMANHO_DO_CORPO := Vector2(35.0, 15.0)
const CENA_DO_VASCULHAVEL := preload("res://rua/vasculhavel.tscn")
## O tiro que nao mata: o quanto ele e jogado para tras (some em
## ESPERA_DO_RECUO s) e por quanto tempo fica vermelho.
const FORCA_DO_RECUO := 80.0
const ESPERA_DO_RECUO := 0.2
const SEGUNDOS_DO_DANO := 0.15
const COR_DO_DANO := Color(1.0, 0.35, 0.35)
## **Atordoado pelo tiro** (01/12/2026, Joao: "quando um zumbi leva um tiro ele
## deve ficar parado meio atordoado enquanto a animacao de levar o tiro
## durar"). Ate aqui o tiro que nao matava so o empurrava 0,2 s e ele seguia
## andando por cima da propria animacao de dano. Agora ele fica **parado pelo
## tempo da animacao `dano` da folha** (6 quadros a 8 por segundo: 0,75 s):
## nao anda, nao vira a cara e nao bate - e o golpe que estivesse dando e
## cortado. Outro tiro nesse tempo recomeca a animacao e a conta. Ele continua
## sabendo onde voce esta: passado o susto, volta a perseguir. Este numero so
## vale para uma folha sem a animacao (ai o que se ve e o clarao vermelho).
const SEGUNDOS_ATORDOADO := 0.75
## A morte: quanto demora a tombar, quanto tempo o corpo fica no chao (Joao,
## 05/10/2026: 60 s; com algo no `inventario`, ate o fim do dia) e quanto
## demora a sumir.
const SEGUNDOS_CAINDO := 0.3
const SEGUNDOS_NO_CHAO := 60.0
const SEGUNDOS_SUMINDO := 1.0
const COR_NO_CHAO := Color(0.55, 0.55, 0.55)
## A barra de vida: as mesmas cores da do jogador (jogador.gd), para ler igual.
const COR_DA_VIDA := Color("c0463c")
const COR_FUNDO_DA_VIDA := Color("241d1c")

const SEGUNDOS_ENTRE_RECALCULOS := 0.4
const TOLERANCIA_DO_PASSO := 26.0
## Sem caminho - o jogador do outro lado de um cerco (21/10/2026) -, ele espera
## isto antes de pedir de novo, empurrando a barreira enquanto isso. A busca que
## nao acha nada varre a janela inteira (uns 4 ms), e com o caminho vazio ela
## se repetia a cada quadro.
const SEGUNDOS_SEM_CAMINHO := 2.0

## As camadas de colisao (rua/camadas.gd): ele anda batendo em toda barreira e
## ve atraves de grade e alambrado.
const Camadas := preload("res://rua/camadas.gd")

## O gemido (som do Drive, 20/10/2026). Ele geme ao te ver - e o aviso de que
## a perseguicao comecou, antes de voce olhar para ele - e, vagando ou
## procurando, de vez em quando, entre GEMIDO_MINIMO e GEMIDO_MAXIMO segundos.
## Sai do ponto onde ele esta: alem de ALCANCE_DO_GEMIDO px nao se ouve, e e
## o que faz o som dizer de que lado ele vem. **Numeros: proposta.**
const GEMIDO_MINIMO := 6.0
const GEMIDO_MAXIMO := 16.0
const ALCANCE_DO_GEMIDO := 450.0

## Desenha o cone de visao na tela. **Auxilio de prototipo**, nao decisao de
## design: sem ver o cone nao da para entender por que ele te viu ou nao.
const MOSTRAR_A_VISTA := true

const COR_DA_VISTA := Color(0.85, 0.75, 0.45, 0.07)

## O boneco (rua/boneco.gd) desenha o zumbi desde 02/10/2026; ate entao era um
## retangulo verde que ficava ambar perseguindo. A cor saiu junto com ele:
## perseguir agora se ve no passo, que e o mesmo arrastar acelerado (ver
## _animar).
const Boneco := preload("res://rua/boneco.gd")

# ---------------------------------------------------------------------- tipos

## **Os tipos de zumbi** (30/11/2026). **E aqui que se mexe nos numeros.** Cada
## tipo diz a vida, o dano de um toque, a velocidade vagando e perseguindo, ate
## onde ve e quao aberto (o cone), de quao longe chama a horda ao te ver, e a
## escala e a tinta do boneco - a arte e a mesma folha para todos, e o que
## separa um do outro na tela e o tamanho, a cor e o cone. **Tem que dar para
## distinguir de relance, sem texto**: e a regra de clareza do furtivo (o
## jogador decide pelo que ve). Os numeros sao proposta.
##
##  - **comum** - o zumbi de sempre, numero por numero (as constantes acima);
##  - **podre** - o fraco: abaixo do comum em tudo. Tres tiros de 9mm, lento,
##    ve menos. Palido. E o que deixa os primeiros dias fora do bairro mais
##    leves;
##  - **corredor** - persegue mais rapido que voce andando (140) e mais devagar
##    que voce correndo (230): obriga a correr, e correr faz barulho. Fragil.
##    Avermelhado;
##  - **parrudo** - o forte: aguenta treze tiros de 9mm (a Doze 2 canos resolve
##    em quatro, de perto), bate forte e e **mais lento que o comum** - nao se
##    enfrenta, se contorna. Bem maior e escuro;
##  - **vigia** - o que complica o furtivo: ve mais longe e mais aberto, e
##    quando te ve chama a horda de mais longe. Fragil. Amarelado, e o cone
##    dele ja aparece maior, porque o cone e desenhado da vista.
##
## A escala e sobre a do boneco (rua/boneco.gd, 0,5). **So o parrudo sai de 1**:
## 1,5 e o que ainda le como pixel (3 px de tela a cada 2 do desenho); escala
## quebrada demais faz o desenho cintilar, e por isso o podre e o corredor nao
## encolhem - a tinta e o cone dizem quem sao.
const TIPOS := {
	"comum": {
		"vida": VIDA_CHEIA, "dano": DANO,
		"vagando": VELOCIDADE_VAGANDO, "perseguindo": VELOCIDADE_PERSEGUINDO,
		"vista": ALCANCE_DA_VISTA, "abertura": ABERTURA_DA_VISTA, "chamado": ALCANCE_DO_CHAMADO,
		"escala": 1.0, "tinta": Color(1.0, 1.0, 1.0),
	},
	"podre": {
		"vida": 60.0, "dano": 8.0,
		"vagando": 26.0, "perseguindo": 60.0,
		"vista": 220.0, "abertura": 100.0, "chamado": 260.0,
		"escala": 1.0, "tinta": Color(0.62, 0.74, 0.86),
	},
	"corredor": {
		"vida": 60.0, "dano": 10.0,
		"vagando": 42.0, "perseguindo": 165.0,
		"vista": 260.0, "abertura": 110.0, "chamado": 350.0,
		"escala": 1.0, "tinta": Color(1.0, 0.52, 0.45),
	},
	"parrudo": {
		"vida": 260.0, "dano": 30.0,
		"vagando": 28.0, "perseguindo": 66.0,
		"vista": 240.0, "abertura": 110.0, "chamado": 350.0,
		"escala": 1.5, "tinta": Color(0.5, 0.44, 0.62),
	},
	"vigia": {
		"vida": 60.0, "dano": 8.0,
		"vagando": 30.0, "perseguindo": 82.5,
		"vista": 360.0, "abertura": 140.0, "chamado": 600.0,
		"escala": 1.0, "tinta": Color(1.0, 0.9, 0.42),
	},
}

## A ordem em que os tipos entram no sorteio (e nas tabelas das ferramentas).
const ORDEM_DOS_TIPOS := ["comum", "podre", "corredor", "vigia", "parrudo"]

## **A mistura de cada dia: o botao da dificuldade** (30/11/2026). Uma linha
## por dia, do dia 1 em diante; a ultima vale dali para a frente. Cada linha
## diz que fracao dos zumbis da rua (o povoamento e os que a noite traz) e de
## cada tipo, e tem que somar 1.
##
## **O dia 1 e so comum**: e o tutorial, que ensina com um zumbi so, e e o que
## mantem as ferramentas de conferencia deterministicas. Dai o podre amacia a
## primeira saida do bairro (dia 2), o corredor entra no dia do hospital, o
## vigia no da igreja, o parrudo no do bar - que e quando o jogador ganha a
## Doze -, e do dia 7 em diante nao ha mais podre. Os zumbis de posto das
## missoes nao saem daqui: a campanha escolhe o tipo de cada um.
const MISTURA_POR_DIA := [
	{ "comum": 1.0 },
	{ "comum": 0.60, "podre": 0.40 },
	{ "comum": 0.55, "podre": 0.30, "corredor": 0.15 },
	{ "comum": 0.50, "podre": 0.20, "corredor": 0.20, "vigia": 0.10 },
	{ "comum": 0.45, "podre": 0.10, "corredor": 0.20, "vigia": 0.15, "parrudo": 0.10 },
	{ "comum": 0.40, "podre": 0.05, "corredor": 0.25, "vigia": 0.15, "parrudo": 0.15 },
	{ "comum": 0.35, "corredor": 0.25, "vigia": 0.20, "parrudo": 0.20 },
]

## A mistura do dia `dia` (tipo -> fracao).
static func mistura_do_dia(dia: int) -> Dictionary:
	return MISTURA_POR_DIA[clampi(dia, 1, MISTURA_POR_DIA.size()) - 1]

## O tipo de um zumbi da rua: sorteado da mistura do dia, **com um gerador
## proprio, de semente fixa por ponto e dia**. O mesmo ponto da o mesmo tipo
## no mesmo dia (voltar ao lugar nao troca quem estava la), e o sorteio dos
## moveis, que e de outro gerador, nao sente. `semente` e o indice do ponto de
## zumbi; quem a noite traz usa a ordem em que chegou.
static func tipo_sorteado(semente: int, dia: int) -> String:
	var mistura := mistura_do_dia(dia)
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash([20261130, dia, semente])
	# O primeiro numero de sementes vizinhas sai parecido: usa-se o segundo.
	sorteio.randf()
	var sorte := sorteio.randf()
	var soma := 0.0
	for qual in ORDEM_DOS_TIPOS:
		soma += float(mistura.get(qual, 0.0))
		if sorte < soma:
			return qual
	return "comum"

## Quanto um tipo aperta, com o comum valendo 1: a vida, o dano, a velocidade
## da perseguicao, o campo de visao (alcance x abertura) e o alcance do
## chamado, cada um medido contra o do comum e pesado. **Nao entra em regra
## nenhuma do jogo**: e a regua das ferramentas (rua/conferir_zumbi.gd,
## rua/conferir_campanha.gd), para a mistura de cada dia ter um numero so e
## dar para ver se a dificuldade sobe.
const PESOS_DA_AMEACA := { "vida": 0.2, "dano": 0.2, "perseguindo": 0.25, "campo": 0.2, "chamado": 0.15 }

static func ameaca_do_tipo(qual: String) -> float:
	var ficha: Dictionary = TIPOS[qual]
	var comum: Dictionary = TIPOS["comum"]
	var campo: float = (ficha["vista"] * ficha["abertura"]) / (comum["vista"] * comum["abertura"])
	return PESOS_DA_AMEACA["vida"] * ficha["vida"] / comum["vida"] \
		+ PESOS_DA_AMEACA["dano"] * ficha["dano"] / comum["dano"] \
		+ PESOS_DA_AMEACA["perseguindo"] * ficha["perseguindo"] / comum["perseguindo"] \
		+ PESOS_DA_AMEACA["campo"] * campo \
		+ PESOS_DA_AMEACA["chamado"] * ficha["chamado"] / comum["chamado"]

## A ameaca media de um zumbi da rua no dia `dia`, pela mistura dele.
static func ameaca_da_mistura(dia: int) -> float:
	var mistura := mistura_do_dia(dia)
	var soma := 0.0
	for qual in mistura:
		soma += float(mistura[qual]) * ameaca_do_tipo(qual)
	return soma

## O tipo deste zumbi e os numeros dele (ver `ser`). Nascem os do comum.
var tipo := "comum"
var vida_cheia := VIDA_CHEIA
var dano := DANO
var velocidade_vagando := VELOCIDADE_VAGANDO
var velocidade_perseguindo := VELOCIDADE_PERSEGUINDO
var vista := ALCANCE_DA_VISTA
var abertura := ABERTURA_DA_VISTA
var chamado := ALCANCE_DO_CHAMADO
var escala := 1.0
var tinta := Color(1.0, 1.0, 1.0)
## Onde o boneco fica dentro do no: com a escala do tipo ele cresce em volta
## do proprio centro, e isto devolve o pe a borda de baixo da caixa.
var _base_do_boneco := Vector2.ZERO

## Faz deste zumbi um `qual` (uma chave de TIPOS). Quem chama e o cenario, ao
## cria-lo - antes de ele entrar na cena, ou depois: os numeros valem na hora, e
## o boneco pega o tamanho e a tinta assim que existe. A vida vai junto se ele
## ainda esta inteiro.
func ser(qual: String) -> void:
	if not TIPOS.has(qual):
		push_warning("zumbi: tipo desconhecido '%s'" % qual)
		return
	var ficha: Dictionary = TIPOS[qual]
	var inteiro := is_equal_approx(vida, vida_cheia)
	tipo = qual
	vida_cheia = ficha["vida"]
	dano = ficha["dano"]
	velocidade_vagando = ficha["vagando"]
	velocidade_perseguindo = ficha["perseguindo"]
	vista = ficha["vista"]
	abertura = ficha["abertura"]
	chamado = ficha["chamado"]
	escala = ficha["escala"]
	tinta = ficha["tinta"]
	if inteiro:
		vida = vida_cheia
	if is_node_ready():
		_vestir_o_tipo()

## O boneco no tamanho e na tinta do tipo, com o pe na borda de baixo da caixa
## de colisao (que e a mesma para todos: e ela que passa na porta).
func _vestir_o_tipo() -> void:
	_boneco.scale = Vector2.ONE * Boneco.ESCALA * escala
	_base_do_boneco = Vector2(0.0, TAMANHO.y / 2.0 * (1.0 - escala))
	_boneco.position = _base_do_boneco
	if not morto:
		_boneco.modulate = tinta
	if _traje != null:
		_traje.scale = Vector2.ONE * escala
		_traje.position = _base_do_boneco


enum Estado { VAGANDO, PERSEGUINDO, PROCURANDO }

var _estado := Estado.VAGANDO
var _olhando := Vector2.RIGHT
var _jogador: Node2D
var _navegacao: Node
## O relogio, achado pelo grupo igual a navegacao. Pode ser nulo: numa cena de
## teste sem relogio ele so nao enxerga melhor, e nada mais muda.
var _relogio: Node

var _ultima_posicao := Vector2.ZERO
var _sem_progresso := 0.0
var _marca_do_progresso := Vector2.ZERO
## Os corpos que a linha de visao ignora: ele mesmo e os outros zumbis. Sem
## isto, um zumbi na frente do outro corta a visao do de tras e a horda para de
## funcionar justamente quando se junta.
var _ignorados: Array[RID] = []
var _espera_do_toque := 0.0
## Quanto ainda dura a memoria do ultimo toque (ver MEMORIA_DO_TOQUE).
var _memoria_do_toque := 0.0
## Quanto falta do golpe em andamento (ver SEGUNDOS_DO_GOLPE): parado batendo.
var _golpeando := 0.0
## Ha quanto tempo ele esta parado olhando em volta onde te viu por ultimo.
var _olhando_em_volta := 0.0
## Quanto falta do susto do tiro (ver SEGUNDOS_ATORDOADO): parado, sem bater.
var _atordoado := 0.0

var _caminho: PackedVector2Array
var _passo := 0
var _recalcular := 0.0
## A ultima busca nao achou caminho (ver SEGUNDOS_SEM_CAMINHO).
var _sem_caminho := false
var _alvo_de_vaguear := Vector2.ZERO
var _tempo_vagando := 0.0
## Quanto falta para o proximo gemido a toa. Comeca sorteado, para a horda
## nao gemer em coro no primeiro segundo.
var _proximo_gemido := randf_range(0.0, GEMIDO_MAXIMO)

## O posto (21/10/2026): o zumbi que o tutorial poe parado num ponto, olhando
## para um lado - o obstaculo das aulas do radio (Joao: "tem zumbis ali
## bloqueando o caminho, faz o seguinte..."). Vagando, ele fica ali e nao
## vaga; viu voce ou ouviu alguma coisa (`foi_chamado`), larga o posto de vez
## e e um zumbi como os outros. NAN = sem posto. Ver `guardar`.
var posto := Vector2(NAN, NAN)

var vida := VIDA_CHEIA
## Levou o tiro que mata: e um corpo no chao, fora do grupo "zumbi" e da fisica.
var morto := false
## O que ele carrega. Um corpo com algo aqui fica ate o fim do dia em vez de
## sumir em SEGUNDOS_NO_CHAO (Joao, 05/10/2026), e e isto que sai quando se
## vascula o corpo. Desde 30/11/2026 quem enche e a campanha, e so o de um: o
## Ze do Bar do Ze carrega a cachaca da cura (rua/campanha.gd). Os outros
## continuam de bolso vazio.
var inventario: Array[String] = []
var _recuo := Vector2.ZERO
var _clarao_do_dano: Tween

@onready var _boneco: Boneco = $Boneco


func _ready() -> void:
	add_to_group("zumbi")
	# A morte boa e a do oeste, espelhada para o leste (rua/boneco.gd,
	# acoes_de_um_lado): as outras direcoes sairam com braco sobrando.
	_boneco.acoes_de_um_lado = { "morrer": "oeste" }
	# **Sem chao** (01/12/2026, Joao: "o zumbi grudou em mim, ele me atacou de
	# cima e quando corri ele ficou grudado em cima"). O CharacterBody2D nasce
	# no modo de plataforma: quem encosta em outro corpo **por cima** esta "no
	# chao", e o chao que anda carrega quem esta em cima - o zumbi ao norte do
	# jogador ganhava a velocidade dele e ia junto, a 230 px/s, para onde ele
	# corresse. Vista de cima nao tem chao: e o modo solto. E nele o corpo so
	# desliza na parede a partir de um angulo (15 graus de fabrica): zero, para
	# ele continuar escorregando pela parede como sempre fez.
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	wall_min_slide_angle = 0.0
	collision_mask = Camadas.ANDAR
	var forma := RectangleShape2D.new()
	forma.size = TAMANHO
	($Colisao as CollisionShape2D).shape = forma
	_olhando = Vector2.from_angle(randf_range(0.0, TAU))
	_alvo_de_vaguear = global_position
	_vestir_o_tipo()

func _physics_process(delta: float) -> void:
	if _jogador == null:
		# Pelo grupo, para nao depender de onde o jogador esta na arvore.
		_jogador = get_tree().get_first_node_in_group("jogador") as Node2D
		if _jogador == null:
			return
	if _navegacao == null:
		_navegacao = get_tree().get_first_node_in_group("navegacao")
	if _ignorados.is_empty():
		# Preenchido aqui e nao no _ready por dois motivos: no _ready do
		# primeiro zumbi os outros ainda nao existem, e a noite traz mais - o
		# cenario zera esta lista a cada um que chega.
		_ignorados.append(get_rid())
		for outro in get_tree().get_nodes_in_group("zumbi"):
			if outro != self:
				_ignorados.append((outro as CollisionObject2D).get_rid())
		# O cone ignora os mesmos e mais o jogador: ele nao faz sombra em si.
		_fora_do_cone = _ignorados.duplicate()
		if _jogador is CollisionObject2D:
			_fora_do_cone.append((_jogador as CollisionObject2D).get_rid())

	_espera_do_toque = maxf(0.0, _espera_do_toque - delta)
	_memoria_do_toque = maxf(0.0, _memoria_do_toque - delta)
	_golpeando = maxf(0.0, _golpeando - delta)
	_atordoado = maxf(0.0, _atordoado - delta)
	_decidir(delta)

	var direcao := _direcao_do_estado(delta)
	var velocidade := velocidade_vagando if _estado == Estado.VAGANDO else velocidade_perseguindo
	velocity = direcao * velocidade + _recuo
	move_and_slide()
	_recuo = _recuo.move_toward(Vector2.ZERO, FORCA_DO_RECUO / ESPERA_DO_RECUO * delta)

	_virar(delta)
	_animar()
	_medir_o_cone()
	_tocar_no_jogador()
	_proximo_gemido -= delta
	if _proximo_gemido <= 0.0 and _estado != Estado.PERSEGUINDO:
		_gemer()
	queue_redraw()
	if _traje != null:
		_traje.queue_redraw()

func _gemer() -> void:
	_proximo_gemido = randf_range(GEMIDO_MINIMO, GEMIDO_MAXIMO)
	# Longe demais para se ouvir, nem cria o som (21/10/2026): com dezenas de
	# zumbis vivos em volta, cada gemido sem ninguem para ouvir era um no
	# tocando no vazio. Quem ouve e a camera, que esta no jogador.
	if _jogador == null or global_position.distance_to(_jogador.global_position) > ALCANCE_DO_GEMIDO:
		return
	Som.tocar_em("zumbi", global_position, ALCANCE_DO_GEMIDO, randf_range(0.85, 1.15))

## Para onde a cara aponta, por estado. **Quem persegue olha para voce**, e
## nao para onde esta andando: ate 30/09/2026 a cara seguia a velocidade, e no
## toque os dois corpos se empurram, a velocidade vira para o lado e voce saia
## do cone - ele te perdia por ter te alcancado. Quem procura olha para onde
## vai, e parado no lugar da volta na cara. Quem vaga olha para onde anda.
func _virar(delta: float) -> void:
	if _atordoado > 0.0:
		# Atordoado, a cara fica onde estava: e a pose do susto.
		return
	match _estado:
		Estado.PERSEGUINDO:
			_olhando = global_position.direction_to(_jogador.global_position)
		Estado.PROCURANDO:
			if _chegou_onde_viu():
				_olhando = _olhando.rotated(TAU * delta / SEGUNDOS_OLHANDO_EM_VOLTA)
			else:
				_olhando = global_position.direction_to(_ultima_posicao)
		_:
			if velocity.length() > 4.0:
				_olhando = velocity.normalized()

## O que o boneco mostra: o `vagar` olhando para `_olhando`, no ritmo da
## velocidade - perseguir e o mesmo arrastar acelerado (decidido 30/09/2026;
## se nao bastar, `scary-walk` custa 8 geracoes). Parado, olhando em volta onde
## te viu por ultimo, e a rotacao parada, que gira junto com a cara.
func _animar() -> void:
	var rapidez := velocity.length()
	if rapidez < 4.0:
		_boneco.mostrar("parado", _olhando)
		return
	# O ritmo e medido contra o vagar do comum, para o tipo se ver no passo: o
	# podre se arrasta mais devagar, o corredor mais depressa. Com teto: a
	# 165 px/s o `vagar` rodaria a quase cinco vezes e viraria um borrao.
	_boneco.mostrar("vagar", _olhando, minf(rapidez / VELOCIDADE_VAGANDO, RITMO_MAXIMO))

func _chegou_onde_viu() -> bool:

	return global_position.distance_to(_ultima_posicao) < 20.0

# --------------------------------------------------------------------- decisao

func _decidir(delta: float) -> void:
	# Quem acabou de te tocar sabe onde voce esta, parede ou nao.
	if _ve_o_jogador() or _memoria_do_toque > 0.0:
		if _estado != Estado.PERSEGUINDO:
			_chamar_a_horda()
			_gemer()
		_estado = Estado.PERSEGUINDO
		posto = Vector2(NAN, NAN)
		_ultima_posicao = _jogador.global_position
		return

	if _estado == Estado.PERSEGUINDO:
		# Perdeu de vista: continua indo para onde viu por ultimo.
		_comecar_a_procurar()
		return

	if _estado != Estado.PROCURANDO:
		return

	if _chegou_onde_viu():
		# Chegou onde viu por ultimo e nao achou ninguem: olha em volta um
		# pouco antes de desistir. A cara gira em `_virar`; aqui so se conta
		# o tempo.
		_olhando_em_volta += delta
		if _olhando_em_volta > SEGUNDOS_OLHANDO_EM_VOLTA:
			_desistir()
		return
	if global_position.distance_to(_marca_do_progresso) > PASSO_MINIMO:
		_marca_do_progresso = global_position
		_sem_progresso = 0.0
		return
	_sem_progresso += delta
	if _sem_progresso > SEGUNDOS_SEM_PROGRESSO:
		_desistir()

func _comecar_a_procurar() -> void:
	_estado = Estado.PROCURANDO
	_sem_progresso = 0.0
	_olhando_em_volta = 0.0
	_marca_do_progresso = global_position

func _desistir() -> void:
	_estado = Estado.VAGANDO
	_caminho = PackedVector2Array()
	_recalcular = 0.0

## Ve num cone, e **parede corta**. E o que faz entrar numa casa quebrar a
## perseguicao - e o que faz ficar dentro dela com ele nao quebrar.
## Ate onde ele ve agora, contando a noite.
##
## O relogio e procurado aqui, e nao no _physics_process, porque isto e
## publico: a ferramenta de conferencia pergunta antes de o primeiro quadro de
## fisica rodar, e antes desta mudanca a resposta vinha como se fosse dia. Foi
## a unica falha de verdade que a conferencia da noite achou.
func alcance_da_vista() -> float:
	if _relogio == null:
		_relogio = get_tree().get_first_node_in_group("relogio")
	if _relogio == null:
		return vista
	return vista * (1.0 + VISTA_A_MAIS_DE_NOITE * _relogio.noite())

func _ve_o_jogador() -> bool:
	var para := _jogador.global_position - global_position
	if para.length() > alcance_da_vista():
		return false
	if absf(rad_to_deg(para.angle_to(_olhando))) > abertura / 2.0:
		return false

	# Agachado, a cobertura baixa (cacamba, carro, entulho, sacos) tambem corta
	# a vista - de pe ele te ve por cima dela (21/10/2026, rua/camadas.gd).
	var mascara := Camadas.VISTA
	if _jogador.get("agachado"):
		mascara |= Camadas.COBERTURA_BAIXA
	var consulta := PhysicsRayQueryParameters2D.create(
		global_position, _jogador.global_position, mascara)
	consulta.exclude = _ignorados
	var batida := get_world_2d().direct_space_state.intersect_ray(consulta)
	# Se a primeira coisa no caminho nao e o jogador, tem parede (ou movel) no
	# meio.
	return not batida.is_empty() and batida["collider"] == _jogador

## Avisa quem esta vagando por perto. Um zumbi vira tres sem sistema de onda.
func _chamar_a_horda() -> void:
	for outro in get_tree().get_nodes_in_group("zumbi"):
		if outro == self or not outro is Node2D:
			continue
		if global_position.distance_to((outro as Node2D).global_position) > chamado:
			continue
		outro.foi_chamado(_jogador.global_position)

## Emitido quando o tiro que mata acerta. O cenario escuta para nao fazer
## nascer outro no mesmo lugar hoje - senao atirar seria inutil.
signal morreu

## Levou um tiro: tira `quanto` da vida. `direcao_do_tiro` e para onde a bala
## ia, e e para la que ele recua ou tomba. O tiro que nao mata mostra o dano, o
## que mata derruba (ver "A vida dele" no cabecalho). Um corpo no chao nao leva
## tiro: saiu do grupo "zumbi" e da fisica.
func levar_tiro(quanto: float, direcao_do_tiro := Vector2.ZERO) -> void:
	if morto:
		return
	vida = maxf(0.0, vida - quanto)
	if vida > 0.0:
		_sofrer(direcao_do_tiro)
	else:
		_morrer(direcao_do_tiro)

## O tiro que nao mata: recua um pouco e mostra o dano - a animacao `dano` se
## a folha tiver, senao o clarao vermelho que volta ao normal em
## SEGUNDOS_DO_DANO (proposta de 03/10/2026). Ele nao precisa "saber" que foi
## baleado: o estrondo ja chama todo mundo, ele incluido.
func _sofrer(direcao_do_tiro: Vector2) -> void:
	_recuo = direcao_do_tiro * FORCA_DO_RECUO
	# O susto: para, e o golpe que estivesse dando nao sai (ver
	# SEGUNDOS_ATORDOADO).
	_golpeando = 0.0
	_atordoado = SEGUNDOS_ATORDOADO
	queue_redraw()
	if _boneco.tocar("dano", _olhando):
		# Do primeiro quadro, mesmo que o tiro anterior ainda estivesse nela, e
		# parado pelo tempo que ela dura.
		_boneco.set_frame_and_progress(0, 0.0)
		_atordoado = _duracao_do_que_o_boneco_toca()
		return
	if _clarao_do_dano != null:
		_clarao_do_dano.kill()
	_boneco.modulate = COR_DO_DANO
	_clarao_do_dano = create_tween()
	_clarao_do_dano.tween_property(_boneco, "modulate", tinta, SEGUNDOS_DO_DANO)

## Quanto dura, em segundos, a animacao que o boneco esta tocando (a soma dos
## quadros pela velocidade dela na folha).
func _duracao_do_que_o_boneco_toca() -> float:
	var folha := _boneco.sprite_frames
	var nome := _boneco.animation
	if folha == null or not folha.has_animation(nome):
		return SEGUNDOS_ATORDOADO
	var por_segundo := folha.get_animation_speed(nome)
	if por_segundo <= 0.0:
		return SEGUNDOS_ATORDOADO
	var quadros := 0.0
	for i in folha.get_frame_count(nome):
		quadros += folha.get_frame_duration(nome, i)
	return quadros / por_segundo

## Se ele esta atordoado por um tiro agora (as ferramentas de conferencia leem).
func atordoado() -> bool:
	return _atordoado > 0.0

## O tiro que mata. Ele vira corpo: sai do grupo "zumbi" (ninguem mais o chama,
## conta ou acerta), a colisao some (o raio da arma e a linha de visao dos
## outros passam por cima, e o jogador anda por cima dele) e a fisica para. A
## animacao `morrer` toca se a folha tiver; senao ele tomba (`_cair`). Depois
## de SEGUNDOS_NO_CHAO o corpo some em SEGUNDOS_SUMINDO - se nao carrega nada;
## com algo no `inventario` fica ate a cena da rua acabar com o dia. O tween e
## do no: morre com ele se a cena trocar antes.
##
## O corpo e vasculhavel (05/10/2026, Joao: "faz com que tenha como acessar o
## inventario dele"): nasce um `Vasculhavel` em cima dele com `achados` sendo
## o proprio `inventario` - o mesmo objeto, nao copia -, sem caixa desenhada
## (o desenho e o boneco caido) e sem corpo solido (anda-se por cima). Quem o
## liga a mochila e ao relogio e o cenario, no sinal `morreu`, como faz com os
## moveis - por isso o corpo nasce antes do sinal.
func _morrer(direcao_do_tiro: Vector2) -> void:
	morto = true
	remove_from_group("zumbi")
	collision_layer = 0
	collision_mask = 0
	velocity = Vector2.ZERO
	set_physics_process(false)
	queue_redraw()
	if _traje != null:
		# O avental e o nome nao deitam com o corpo: somem.
		_traje.queue_redraw()
	var corpo := CENA_DO_VASCULHAVEL.instantiate()
	corpo.name = "Corpo"
	corpo.rotulo = "corpo"
	corpo.duracao = SEGUNDOS_PARA_VASCULHAR_O_CORPO
	corpo.tamanho = TAMANHO_DO_CORPO
	corpo.solido = false
	corpo.desenhar_caixa = false
	corpo.achados = inventario
	add_child(corpo)
	morreu.emit()
	if _clarao_do_dano != null:
		_clarao_do_dano.kill()
	var queda := create_tween()
	var com_a_folha := _boneco.tocar("morrer", _olhando)
	if not com_a_folha:
		# Sem `morrer` na folha, o corpo para na pose parada antes de tombar:
		# tombar com o `vagar` rodando deixava o morto "caminhando de lado no
		# chao" (Joao, 05/10/2026).
		_boneco.mostrar("parado", _olhando)
		_cair(queda, direcao_do_tiro)
		queda.tween_callback(_deitar)
	if not inventario.is_empty():
		# O corpo que carrega algo fica: sem a espera e o sumico. Com a queda da
		# folha o tween ficaria sem passo nenhum, e tween vazio e erro no console
		# (30/11/2026: o Ze foi o primeiro zumbi a morrer carregando alguma coisa).
		if com_a_folha:
			queda.kill()
		return
	queda.tween_interval(SEGUNDOS_NO_CHAO)
	queda.tween_property(_boneco, "modulate:a", 0.0, SEGUNDOS_SUMINDO)
	queda.tween_callback(queue_free)

## A queda de codigo, enquanto nao ha `morrer` na folha: o boneco tomba de lado
## em SEGUNDOS_CAINDO (a cabeca vai para onde a bala ia) e escurece. Boneco em
## pe deitado a 90 graus e o truque de sempre do top-down; de frente ou de
## costas nao ha como deitar sem desenho novo, entao tiro vindo do norte ou do
## sul tomba para um lado qualquer.
func _cair(queda: Tween, direcao_do_tiro: Vector2) -> void:
	var lado := signf(direcao_do_tiro.x)
	if absf(direcao_do_tiro.x) < 0.3:
		lado = 1.0 if randf() < 0.5 else -1.0
	_lado_da_queda = lado
	queda.tween_property(_boneco, "rotation", lado * TAU / 4.0, SEGUNDOS_CAINDO).set_ease(Tween.EASE_IN)
	queda.parallel().tween_property(_boneco, "modulate", COR_NO_CHAO, SEGUNDOS_CAINDO)

## Para que lado a queda de codigo tombou: +1 cabeca para a direita, -1 para a
## esquerda.
var _lado_da_queda := 1.0

## No fim da queda de codigo, se a folha tem o morto no chao - o ultimo quadro
## do `morrer` no sul (gerado em 05/10/2026) -, o boneco passa a ser esse
## quadro: um corpo deitado vale para as oito direcoes, porque no chao nao ha
## perspectiva nova. Esse quadro deita com a cabeca para a esquerda; se a
## queda tombou para a direita, espelha. A rotacao da queda volta a zero,
## porque o quadro ja esta deitado. Sem ele, fica a pose parada deitada.
## Desde 14/10/2026 o `morrer` existe nas oito direcoes, entao isto so roda
## com uma folha que nao o tenha (uma variante do Renan ainda sem a queda).
func _deitar() -> void:
	if not _boneco.ultimo_quadro("morrer", Vector2.DOWN):
		return
	_boneco.rotation = 0.0
	_boneco.flip_h = _lado_da_queda > 0.0

## Chamado pelo cenario quando nasce zumbi novo - a noite traz mais. A lista se
## refaz no proximo quadro de fisica.
func esquecer_quem_ignorar() -> void:
	_ignorados.clear()

## Chamado por outro zumbi que enxergou o jogador.
func foi_chamado(onde: Vector2) -> void:
	if _estado == Estado.PERSEGUINDO:
		return
	posto = Vector2(NAN, NAN)
	_ultima_posicao = onde
	_caminho = PackedVector2Array()
	_recalcular = 0.0
	_comecar_a_procurar()

# ------------------------------------------------------------------ movimento

func _direcao_do_estado(delta: float) -> Vector2:
	if _atordoado > 0.0:
		# Atordoado pelo tiro: parado (o recuo ainda o empurra um pouco).
		return Vector2.ZERO
	if _golpeando > 0.0:
		# Parado batendo (ver SEGUNDOS_DO_GOLPE).
		return Vector2.ZERO
	if _estado == Estado.VAGANDO:
		return _vaguear(delta)
	if _estado == Estado.PROCURANDO and _chegou_onde_viu():
		# Parado, olhando em volta.
		return Vector2.ZERO
	return _seguir(delta, _ultima_posicao)

## Fica de posto em `onde`, olhando para `olhando` (ver `posto`). Quem chama
## e o tutorial, logo depois de criar o zumbi.
func guardar(onde: Vector2, olhando: Vector2) -> void:
	posto = onde
	global_position = onde
	_olhando = olhando.normalized()

func de_posto() -> bool:
	return not is_nan(posto.x)

## O zumbi com nome (30/11/2026, a campanha): o Ze do Bar do Ze, que carrega a
## cachaca da cura no `inventario`. Tem o mesmo corpo dos outros - a folha e
## uma so - e o que o separa da horda e o avental por cima do boneco e o nome
## em cima da cabeca, para o jogador saber em quem o objetivo esta apontando.
## Desenhado num filho depois do boneco (o `_draw` deste no sai por baixo do
## desenho dele); de costas o avental nao aparece, e no chao some.
var nome_proprio := ""
var _traje: Node2D
var _cor_do_avental := Color("d8d2c2")

func vestir(nome: String, cor_do_avental := Color("d8d2c2")) -> void:
	nome_proprio = nome
	_cor_do_avental = cor_do_avental
	if _traje != null:
		return
	_traje = Node2D.new()
	_traje.name = "Traje"
	# No tamanho do tipo, como o boneco: o Ze e um parrudo (ver `_vestir_o_tipo`).
	_traje.scale = Vector2.ONE * escala
	_traje.position = _base_do_boneco
	add_child(_traje)
	_traje.draw.connect(_desenhar_o_traje)

func _desenhar_o_traje() -> void:
	if morto:
		return
	# De frente ou de lado: o avental cobre o peito e a cintura (o boneco tem
	# uns 37 px de altura no mundo e o pe em +11).
	if _olhando.y > -0.3:
		var lado := clampf(_olhando.x, -1.0, 1.0) * 2.0
		_traje.draw_rect(Rect2(-4.0 + lado, -13.0, 8.0, 12.0), _cor_do_avental)
		_traje.draw_rect(Rect2(-4.0 + lado, -13.0, 8.0, 12.0), Color(0.07, 0.06, 0.05, 0.8), false, 0.5)
		_traje.draw_line(Vector2(-3.0 + lado, -13.0), Vector2(-2.0 + lado, -18.0), _cor_do_avental, 1.0)
		_traje.draw_line(Vector2(3.0 + lado, -13.0), Vector2(2.0 + lado, -18.0), _cor_do_avental, 1.0)
	if nome_proprio == "":
		return
	# O nome, na escala dos avisos do mundo (fonte 14 a 0,5: nitido no zoom 2).
	var fonte := ThemeDB.fallback_font
	var largura := fonte.get_string_size(nome_proprio, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	_traje.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * 0.5)
	var em := Vector2(-largura / 2.0, -78.0)
	_traje.draw_string_outline(fonte, em, nome_proprio, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color(0, 0, 0, 0.85))
	_traje.draw_string(fonte, em, nome_proprio, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("e8d6a8"))
	_traje.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Arrasta-se sem rumo, mudando de alvo de vez em quando ou quando trava. Sem
## caminho: zumbi vagando esbarrar na parede e virar e o comportamento certo.
## De posto, nao sai do lugar (a cara fica onde `guardar` a pos: parado, o
## `_virar` nao mexe nela).
func _vaguear(delta: float) -> Vector2:
	if de_posto():
		return Vector2.ZERO
	_tempo_vagando -= delta
	var chegou := global_position.distance_to(_alvo_de_vaguear) < 20.0
	if _tempo_vagando <= 0.0 or chegou or (velocity.length() < 4.0 and _tempo_vagando < 2.2):
		_tempo_vagando = randf_range(2.5, 6.0)
		_alvo_de_vaguear = global_position + Vector2.from_angle(randf_range(0.0, TAU)) * randf_range(60.0, 210.0)
	return global_position.direction_to(_alvo_de_vaguear)

## Segue o caminho da grade A*. E isto que faz ele achar o vao da porta em vez
## de encalhar na parede da frente.
func _seguir(delta: float, destino: Vector2) -> Vector2:
	if _navegacao == null:
		return global_position.direction_to(destino)

	_recalcular -= delta
	if _recalcular <= 0.0 or (_caminho.is_empty() and not _sem_caminho):
		_caminho = _navegacao.caminho(global_position, destino)
		_sem_caminho = _caminho.is_empty()
		_recalcular = SEGUNDOS_SEM_CAMINHO if _sem_caminho else SEGUNDOS_ENTRE_RECALCULOS
		_passo = 0

	while _passo < _caminho.size() and global_position.distance_to(_caminho[_passo]) < TOLERANCIA_DO_PASSO:
		_passo += 1
	if _passo >= _caminho.size():
		# Acabou o caminho: vai reto no destino. Devolver ZERO aqui fazia ele
		# parar por ate SEGUNDOS_ENTRE_RECALCULOS a cada vez que chegava na
		# ponta, e ele andava a menos da metade da velocidade dele.
		return global_position.direction_to(destino)
	return global_position.direction_to(_caminho[_passo])

# --------------------------------------------------------------------- toque

## Nao existe atacar de volta. O toque tira vida, empurra e interrompe o
## vasculho, e a resposta e sair de perto.
func _tocar_no_jogador() -> void:
	if _espera_do_toque > 0.0 or _atordoado > 0.0:
		return
	if global_position.distance_to(_jogador.global_position) > DISTANCIA_DO_TOQUE:
		return
	_espera_do_toque = ESPERA_ENTRE_TOQUES
	_memoria_do_toque = MEMORIA_DO_TOQUE
	_jogador.levar_dano(dano, global_position.direction_to(_jogador.global_position))
	_golpear()

## O golpe que se ve: ele para por SEGUNDOS_DO_GOLPE e toca a animacao
## `toque` se a folha tiver (pedida pelo Joao em 05/10/2026: "uma animacao de
## ataque pro zumbi"); senao, a investida de codigo - o boneco avanca INVESTIDA
## px na direcao da cara e volta.
func _golpear() -> void:
	_golpeando = SEGUNDOS_DO_GOLPE
	if _boneco.tocar("toque", _olhando):
		return
	var investida := create_tween()
	investida.tween_property(_boneco, "position",
		_base_do_boneco + _olhando * INVESTIDA * Boneco.ESCALA, SEGUNDOS_DA_INVESTIDA / 2.0) \
		.set_ease(Tween.EASE_OUT)
	investida.tween_property(_boneco, "position", _base_do_boneco, SEGUNDOS_DA_INVESTIDA / 2.0)

# -------------------------------------------------------------------- desenho

## O cone de visao e a barra de vida: o corpo e a cara sao o boneco. O cone
## continua sendo auxilio de prototipo (MOSTRAR_A_VISTA). Um corpo no chao nao
## desenha nada.
func _draw() -> void:
	if morto:
		return
	if MOSTRAR_A_VISTA and _estado != Estado.PERSEGUINDO:
		_desenhar_o_cone()
	if vida < vida_cheia:
		_desenhar_a_vida()

## Barra de vida em cima da cabeca, so depois do primeiro tiro - a mesma do
## jogador, no mesmo lugar e do mesmo tamanho (proposta de 03/10/2026; metade
## em 20/10, junto com o boneco: com o zoom 2 fica do tamanho de antes na tela).
func _desenhar_a_vida() -> void:
	# Em cima da cabeca do tipo: -33 no comum, mais alto no parrudo, que tambem
	# ganha a barra mais larga.
	var barra := Rect2(-8.0 * escala, TAMANHO.y / 2.0 - 44.0 * escala, 16.0 * escala, 2.5)
	draw_rect(barra, COR_FUNDO_DA_VIDA)
	var cheio := barra
	cheio.size.x = barra.size.x * (vida / vida_cheia)
	draw_rect(cheio, COR_DA_VIDA)


## **O cone mostra o que ele ve de voce como voce esta** (30/11/2026). Ate
## aqui era um leque cheio, desenhado por cima de parede e de cobertura: dentro
## da igreja o cone passava por cima dos bancos e parecia que os zumbis viam
## quem estava agachado atras deles - e nao viam (`_ve_o_jogador`). Agora cada
## raio do leque para no que para a vista: parede e chapa sempre, e a cobertura
## baixa **quando voce esta agachado**. De pe, o cone passa por cima do carro,
## porque de pe ele te ve por cima do carro; agachado, o cone acaba no carro. O
## desenho passou a dizer a regra.
##
## Medido no quadro de fisica (os raios sao consulta de fisica) e so para quem
## esta perto o bastante para o cone aparecer na tela; desenhado triangulo a
## triangulo, sem triangulacao - raio encostado em parede da leque degenerado,
## e poligono degenerado e erro no console.
const RAIOS_DO_CONE := 24
## A meia diagonal da tela, em px de mundo, quando nao ha camera para medir
## (1280 x 720 com zoom 2 da 367).
const MEIA_TELA := 380.0
## O teto do ritmo do `vagar` (ver `_animar`): o comum perseguindo roda a 2,36.
const RITMO_MAXIMO := 3.4

var _cone := PackedVector2Array()
var _consulta_do_cone: PhysicsRayQueryParameters2D
## Quem os raios do cone ignoram: os de `_ignorados` e o jogador.
var _fora_do_cone: Array[RID] = []

func _medir_o_cone() -> void:
	_cone = PackedVector2Array()
	if not MOSTRAR_A_VISTA or morto or _estado == Estado.PERSEGUINDO:
		return
	var alcance := alcance_da_vista()
	if global_position.distance_to(_centro_da_tela()) > alcance + _meia_tela():
		return
	if _consulta_do_cone == null:
		_consulta_do_cone = PhysicsRayQueryParameters2D.new()
	var mascara := Camadas.VISTA
	if _jogador.get("agachado"):
		mascara |= Camadas.COBERTURA_BAIXA
	_consulta_do_cone.collision_mask = mascara
	_consulta_do_cone.exclude = _fora_do_cone
	_consulta_do_cone.from = global_position
	var espaco := get_world_2d().direct_space_state
	var meio := _olhando.angle()
	var metade := deg_to_rad(abertura / 2.0)
	_cone.append(Vector2.ZERO)
	for i in RAIOS_DO_CONE + 1:
		var direcao := Vector2.from_angle(meio - metade + metade * 2.0 * float(i) / float(RAIOS_DO_CONE))
		_consulta_do_cone.to = global_position + direcao * alcance
		var batida := espaco.intersect_ray(_consulta_do_cone)
		var ate := alcance
		if not batida.is_empty():
			ate = global_position.distance_to(batida["position"])
		_cone.append(direcao.rotated(-rotation) * ate)

## O meio do que a camera mostra: o jogador, mais para onde a cena de roteiro
## levou a camera. Sem camera, o jogador.
func _centro_da_tela() -> Vector2:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return _jogador.global_position
	return camera.get_screen_center_position()

## Ate onde da tela um cone pode aparecer: a meia diagonal do que a camera
## mostra.
func _meia_tela() -> float:
	var camera := get_viewport().get_camera_2d()
	if camera == null or camera.zoom.x <= 0.0:
		return MEIA_TELA
	var tela := get_viewport_rect().size
	if tela.x < 2.0:
		return MEIA_TELA
	return tela.length() / 2.0 / camera.zoom.x

func _desenhar_o_cone() -> void:
	if _cone.size() < 3:
		return
	var cores := PackedColorArray([COR_DA_VISTA, COR_DA_VISTA, COR_DA_VISTA])
	var sem_uv := PackedVector2Array()
	for i in range(1, _cone.size() - 1):
		draw_primitive(PackedVector2Array([_cone[0], _cone[i], _cone[i + 1]]), cores, sem_uv)
