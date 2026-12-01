extends Area2D
## A porta da sua casa: a unica porta do mapa que nao se vasculha. Encoste e
## segure E para entrar e encerrar o dia na rua.
##
## E aqui que a rua acaba e a casa comeca. Esta porta nao sabe nada do que tem
## do outro lado - so chama Travessia.entrar_em_casa(). Quem for fazer o modo
## Casa nao precisa tocar neste arquivo.
##
## ## Ela fica na fachada, e nao la dentro (15/09/2026)
##
## Ate esta data a porta ficava num quarto do fundo - era a porta do porao, e
## para chegar nela voce entrava em casa, atravessava a sala e o corredor. A
## fantasia era boa e o ritmo era ruim: **chegar em casa e o alivio do ciclo**,
## e a travessia de comodo so adiava o alivio. Com zumbi atras, adiava dentro
## de casa, que e o pior lugar para descobrir que a porta ainda esta longe.
##
## Agora ela e o vao da fachada, pelo `Construcao.porta_de()` - a mesma porta
## que todo predio do mapa tem, so que nesta se entra em vez de se vasculhar. O
## lugar dela continua onde estava na historia (era o porao; desde 16/10/2026
## e o quarto): ele e do modo Casa, e e o que voce ve do outro lado.
##
## ## Ela e solida, e e por isso que ela e a unica entrada (16/09/2026)
##
## **Ela fecha o vao inteiro** (TAMANHO.x e o Construcao.VAO), e a sua casa nao
## tem outra abertura. Nao da para atravessar a porta a pe: o unico jeito de
## entrar e segurar E nela, e o que entra e a **cena da casa**, nao o interior
## do predio.
##
## Isso importa mais do que parece. Entrar em casa **encerra o dia na rua** - e
## a travessia entre os dois modos do jogo, e nao uma passagem de comodo. Se
## desse para atravessar o vao andando, o predio teria dois significados ao
## mesmo tempo: um lugar onde se anda e o gesto que acaba o dia. Como bloco
## solido, so sobra o gesto.
##
## Por isso tambem **o jogador nasce na calcada**, e nao la dentro: com a porta
## fechada, nascer dentro seria nascer trancado. Ver
## Mapa.onde_o_jogador_nasce().
##
## O interior da sua casa continua desenhado e continua embaixo do telhado -
## nunca se ve, e nao precisa: quem entra vai para o modo Casa, que e outra
## cena e outra arte.
##
## Segurar em vez de apertar e de proposito: e a chave na fechadura com zumbi
## chegando. Se atrapalhar, e so baixar a DURACAO.

## Segundos de E segurado para entrar. Bem menor que o de vasculhar uma porta
## alheia (5 s) - a sua chave voce tem.
const DURACAO := 1.2

## Mesmo motivo do ALCANCE do vasculhavel: tem que ser maior que a meia altura
## do jogador, senao nao existe lugar onde ele esteja fora da porta e dentro da
## zona ao mesmo tempo. Caiu de 60 para 30 com o corpo, em 20/10/2026.
const ALCANCE := 30.0

## Os avisos escritos no mundo, na mesma escala dos do vasculhavel: com o zoom 2
## da camera ficam do tamanho de antes na tela (20/10/2026).
const ESCALA_DO_AVISO := 0.5

## Na escala do vao de porta do bairro (Construcao.VAO): ela preenche o vao
## inteiro, e e por isso que a largura (a medida ao longo da fachada) e
## exatamente a de la.
##
## **Deixou de ser const em 17/09/2026** (porta em 4 direcoes): deitada
## (100 x 40) quando a fachada da sua casa e norte ou sul, em pe (40 x 100)
## quando e leste ou oeste. `orientar()` decide, chamada por
## `cenario._por_no_lugar` antes de montar as formas.
var TAMANHO := Vector2(100.0, 40.0)

# Tom quente, que e a cor do modo Casa na direcao de arte. Numa rua inteira
# cinza e a pista mais barata de "e aqui que voce volta".
#
# **Refeita em 01/12/2026** (Joao: "a porta, nao ta nem um pouco perceptivel,
# nem de dentro ou de fora"). Era um retangulo de luz chapado, o sprite de
# porta dos outros predios ampliado e um "sua casa" a 45% de opacidade. Agora
# e a unica porta da rua com luz acesa: o claro ambar que vaza para a calcada
# em leque e respira devagar, as duas folhas de madeira quente com batente, as
# duas arandelas, e a placa "SUA CASA" - que vira o aviso de segurar E, com a
# tecla desenhada, quando ele chega. O alpendre, a calcada e o capacho sao os
# de todo predio (rua/portas.gd).
const COR_DA_LUZ := Color(1.0, 0.76, 0.4)
const COR_DA_FOLHA := Color("b8743f")
const COR_DO_BATENTE := Color("f1dfb9")
const COR_DA_ARANDELA := Color("ffd98a")
const COR_DA_BARRA := Color("e8b061")
const COR_FUNDO_DA_BARRA := Color("2a211a")
const COR_DO_AVISO := Color("f2ddba")
const CONTORNO := Color(0.07, 0.06, 0.05, 0.9)
## Ate onde o claro da porta chega na calcada: para fora e para os lados.
const ALCANCE_DA_LUZ := Vector2(150.0, 125.0)
## O vetor que sai da fachada, por lado.
const NORMAIS := { "norte": Vector2(0.0, -1.0), "sul": Vector2(0.0, 1.0), "leste": Vector2(1.0, 0.0), "oeste": Vector2(-1.0, 0.0) }

## So para perguntar se o E agora e de um movel (20/10/2026): zona de E que
## cruza a de um movel fica com o movel. Ver Vasculhavel._com_o_jogador.
const Vasculhavel := preload("res://rua/vasculhavel.gd")
## So para a guarda do `aberta`/`aberto` (01/12/2026, achado da revisao): com
## a mochila aberta, o E larga o item escolhido, e com o mapa aberto ele nao e
## para fazer nada. Sem a guarda, quem largava coisa encostado na porta enchia
## a barra dela junto e, 1,2 s depois, entrava em casa e acabava o dia com a
## tela aberta. E a mesma guarda do rua/vasculhavel.gd.
const TelaDaMochila := preload("res://rua/tela_da_mochila.gd")
const TelaDoMapa := preload("res://rua/tela_do_mapa.gd")

var _progresso := 0.0
var _jogador_dentro := false
var _entrando := false
## O E que enche a porta tem que ter sido apertado aqui, com a porta livre:
## quem vinha segurando E num movel e acabou de esvaziar ele nao entra em casa
## sem querer, 1,2 s depois.
var _segurando := false
## A porta livre: o jogador na zona e nenhum movel com o E dele.
var _livre := false
## Para que lado a fachada olha - e para la que a luz vaza, e o aviso vai para
## o outro lado, o de dentro, que e onde o boneco nao fica.
var _lado := "sul"
## O relogio da luz, que respira.
var _tempo := 0.0

func _ready() -> void:
	_montar_formas()
	body_entered.connect(_ao_entrar)
	body_exited.connect(_ao_sair)

## Chamado por `cenario._por_no_lugar` antes de posicionar a porta: decide se
## o vao e deitado ou em pe, e remonta as formas de colisao com o tamanho novo.
func orientar(porta_da_casa: String) -> void:
	_lado = porta_da_casa
	TAMANHO = Vector2(40.0, 100.0) if (porta_da_casa == "leste" or porta_da_casa == "oeste") \
		else Vector2(100.0, 40.0)
	_montar_formas()
	queue_redraw()

func _process(delta: float) -> void:
	# A luz respira o tempo todo: redesenha a cada quadro (e um no so).
	_tempo += delta
	queue_redraw()
	if _entrando:
		return

	var antes := _progresso
	var estava_livre := _livre
	# Com a mochila ou o mapa na frente a porta nao esta livre: o segurar zera
	# (logo abaixo), e o E dessas telas nao conta para entrar em casa.
	_livre = _jogador_dentro and not Vasculhavel.ha_o_que_vasculhar_aqui() \
		and not TelaDaMochila.aberta and not TelaDoMapa.aberto
	if _livre and Input.is_action_just_pressed("vasculhar"):
		_segurando = true
	if not _livre or not Input.is_action_pressed("vasculhar"):
		_segurando = false
	if _segurando:
		_progresso += delta
		if _progresso >= DURACAO:
			_entrar()
			return
	elif _progresso > 0.0:
		# A porta de casa zera ao soltar, ao contrario do vasculhavel: nao ha
		# nada a acumular numa fechadura.
		_progresso = 0.0

	if _progresso != antes or _livre != estava_livre:
		queue_redraw()

func _entrar() -> void:
	_entrando = true
	print("Entrou em casa - fim do dia %d" % Travessia.dia)
	# O Som e autoload: a porta bate aqui e termina de bater ja na casa.
	Som.tocar("porta")
	# O unico jeito bom de acabar o dia, e o unico que passa por aqui.
	Travessia.entrar_em_casa(Travessia.FimDoDia.PELA_PORTA)

## A zona de deteccao e o corpo solido. O corpo tem o tamanho do vao inteiro:
## e ele que faz a porta ser a unica entrada, em vez de um enfeite no meio de
## uma passagem aberta.
func _montar_formas() -> void:
	var deteccao := RectangleShape2D.new()
	deteccao.size = TAMANHO + Vector2.ONE * ALCANCE * 2.0
	($Deteccao as CollisionShape2D).shape = deteccao

	var corpo := RectangleShape2D.new()
	corpo.size = TAMANHO
	($Corpo/Colisao as CollisionShape2D).shape = corpo

func _ao_entrar(corpo: Node2D) -> void:
	if not corpo.is_in_group("jogador"):
		return
	_jogador_dentro = true
	queue_redraw()

func _ao_sair(corpo: Node2D) -> void:
	if not corpo.is_in_group("jogador"):
		return
	_jogador_dentro = false
	queue_redraw()

func _draw() -> void:
	var n: Vector2 = NORMAIS.get(_lado, Vector2.DOWN)
	var e := Vector2(absf(n.y), absf(n.x))
	var meio := maxf(TAMANHO.x, TAMANHO.y) / 2.0
	# Meia espessura da parede (Construcao.PAREDE / 2): a folha fica nela.
	var p := 10.0

	# A luz vazando da porta para a calcada, do lado de fora: um leque que
	# nasce na soleira e some, em vez do retangulo chapado de antes. Ate
	# 20/10/2026 ia sempre para +y ou +x, e a casa de porta norte ficava com a
	# luz dentro dela, por cima do telhado.
	var pulso := 0.86 + 0.14 * sin(_tempo * 2.1)
	var foco := n * (p + 2.0)
	var no_foco := Color(COR_DA_LUZ, 0.72 * pulso)
	var na_borda := Color(COR_DA_LUZ, 0.0)
	var fatias := 16
	for fatia in fatias:
		var a := -PI / 2.0 + PI * float(fatia) / float(fatias)
		var b := -PI / 2.0 + PI * float(fatia + 1) / float(fatias)
		draw_polygon(PackedVector2Array([foco,
			foco + n * cos(a) * ALCANCE_DA_LUZ.x + e * sin(a) * ALCANCE_DA_LUZ.y,
			foco + n * cos(b) * ALCANCE_DA_LUZ.x + e * sin(b) * ALCANCE_DA_LUZ.y]),
			PackedColorArray([no_foco, na_borda, na_borda]))

	# O batente e as duas folhas fechadas, vistas de cima: madeira quente, com
	# a almofada e o puxador de cada uma. Fechada porque e a unica porta que
	# nao se atravessa andando.
	var batente := _caixa(e, n, -meio - 4.0, meio + 4.0, -p - 4.0, p + 4.0)
	draw_rect(Rect2(batente.position + Vector2(2.0, 3.0), batente.size), Color(0.0, 0.0, 0.0, 0.3))
	draw_rect(batente, COR_DO_BATENTE)
	draw_rect(batente, CONTORNO, false, 1.0)
	for lado: float in [-1.0, 1.0]:
		var de: float = -meio if lado < 0.0 else 1.0
		var folha := _caixa(e, n, de, de + meio - 1.0, -p, p)
		draw_rect(folha, COR_DA_FOLHA)
		draw_rect(folha.grow(-4.0), COR_DA_FOLHA.darkened(0.22), false, 1.0)
		draw_rect(_caixa(e, n, de, de + meio - 1.0, p - 3.0, p), COR_DA_FOLHA.lightened(0.18))
		draw_rect(folha, CONTORNO, false, 1.0)
		var puxador := e * (-lado * 6.0) + n * 1.0
		draw_rect(Rect2(puxador - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), Color("e9cf7a"))
		draw_rect(Rect2(puxador - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), CONTORNO, false, 1.0)
		# A arandela acesa de cada lado da porta.
		var arandela := e * (lado * (meio + 12.0)) + n * (p + 3.0)
		draw_circle(arandela, 13.0, Color(COR_DA_ARANDELA, 0.16 * pulso))
		draw_circle(arandela, 7.0, Color(COR_DA_ARANDELA, 0.3 * pulso))
		draw_rect(Rect2(arandela - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), COR_DA_ARANDELA)
		draw_rect(Rect2(arandela - Vector2(3.0, 3.0), Vector2(6.0, 6.0)), CONTORNO, false, 1.0)

	var fonte := ThemeDB.fallback_font
	# Daqui para baixo e aviso: origem na borda da porta do lado de dentro
	# (a de cima, menos na porta norte, que e a de baixo), cada unidade vale
	# ESCALA_DO_AVISO px de mundo. Do lado de fora ele cairia em cima do boneco.
	var k := ESCALA_DO_AVISO
	var desce := _lado == "norte"
	draw_set_transform(Vector2(0.0, TAMANHO.y / 2.0 if desce else -TAMANHO.y / 2.0), 0.0, Vector2.ONE * k)

	# A placa: "SUA CASA" o tempo todo; com ele na porta, a tecla e o que fazer.
	var texto := "segure para entrar" if _livre else "SUA CASA"
	var corpo := 18
	var largura_do_texto := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x
	var tecla := 30.0 if _livre else 0.0
	var largura := largura_do_texto + tecla + 28.0
	var alto := 34.0
	var topo := 12.0 if desce else -12.0 - alto
	var placa := Rect2(-largura / 2.0, topo, largura, alto)
	draw_rect(Rect2(placa.position + Vector2(3.0, 4.0), placa.size), Color(0.0, 0.0, 0.0, 0.35))
	draw_rect(placa, Color(COR_FUNDO_DA_BARRA, 0.92))
	draw_rect(placa, COR_DA_BARRA, false, 2.0)
	var x := placa.position.x + 14.0
	if _livre:
		# A tecla E, desenhada como tecla.
		var botao := Rect2(x, placa.position.y + 5.0, 24.0, 24.0)
		draw_rect(Rect2(botao.position + Vector2(0.0, 2.0), botao.size), COR_DA_BARRA.darkened(0.45))
		draw_rect(botao, COR_DA_BARRA)
		draw_rect(botao, Color(0.0, 0.0, 0.0, 0.6), false, 1.0)
		draw_string(fonte, botao.position + Vector2(6.0, 19.0), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, corpo, COR_FUNDO_DA_BARRA)
		x += tecla
	draw_string(fonte, Vector2(x, placa.position.y + 24.0), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo, COR_DO_AVISO)

	# A barra da chave girando, colada na placa.
	if _progresso > 0.0:
		var barra := Rect2(placa.position.x, placa.end.y + 4.0 if desce else placa.position.y - 14.0, largura, 10.0)
		draw_rect(barra, COR_FUNDO_DA_BARRA)
		var cheio := barra
		cheio.size.x = largura * (_progresso / DURACAO)
		draw_rect(cheio, COR_DA_BARRA)
		draw_rect(barra, Color(0.0, 0.0, 0.0, 0.6), false, 1.0)
	draw_set_transform(Vector2.ZERO)

## Um retangulo dito a partir do meio da porta: ao longo da fachada (`e`) e
## saindo dela (`n`; negativo e para dentro).
func _caixa(e: Vector2, n: Vector2, de_e: float, ate_e: float, de_n: float, ate_n: float) -> Rect2:
	var a := e * de_e + n * de_n
	var b := e * ate_e + n * ate_n
	return Rect2(minf(a.x, b.x), minf(a.y, b.y), absf(b.x - a.x), absf(b.y - a.y))
