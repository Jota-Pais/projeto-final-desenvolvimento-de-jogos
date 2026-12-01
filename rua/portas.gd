extends RefCounted
## A entrada de cada predio (01/12/2026, Joao, jogando: "a porta, nao ta nem um
## pouco perceptivel, nem de dentro ou de fora"). Ate aqui a porta era so o vao
## de 100 px na parede, e de fora, nas tres fachadas que o telhado esconde, um
## sprite de 24 x 14 px na beira do beiral.
##
## Agora toda entrada fala a mesma lingua, em tres camadas:
##
##  - **no chao** (este arquivo, desenhado pelo rua/detalhes_da_rua.gd, por
##    baixo de tudo): a calcada de entrada e o capacho do lado de fora; a
##    soleira clara no vao; os batentes; e, do lado de dentro, as duas folhas
##    abertas e o claro do dia entrando. E o que se ve com o telhado tirado -
##    de dentro, o vao deixa de ser so "onde a parede falha";
##  - **em cima** (rua/marquise.gd, um no por predio): a marquise sobre a porta,
##    que sai da parede para fora e por isso aparece mesmo quando a fachada
##    esta atras do telhado - alpendre de telha na casa, lona listrada no
##    comercio, chapa no galpao;
##  - **na fachada sul** (rua/telhado.gd, `_porta_de_frente`): a porta de
##    frente, aberta, com batente claro e a marquise dela.
##
## O que marca e forma e contraste, e nao placa: batente e soleira claros
## contra parede e telha escuras, e uma cobertura que quebra a linha do
## telhado. A luz quente continua sendo so da sua casa
## (rua/entrada_de_casa.gd).
##
## Nada aqui mexe em colisao nem na largura do vao: e so desenho.

const Construcao := preload("res://rua/construcao.gd")

const CONTORNO := Color(0.07, 0.06, 0.05, 0.9)
const BATENTE := Color("e6dfcd")
const SOLEIRA := Color("bdb6a6")
const JUNTA := Color("8d8779")
const CALCADA := Color("aaa69b")
const MADEIRA := Color("8a6240")
const MADEIRA_ESCURA := Color("5a3f27")
const CHAPA := Color("9aa0a2")
const VIDRO := Color("5d7280")
const ALUMINIO := Color("a9b1b3")
const CREME := Color("ded6c2")
## O claro do dia que entra pelo vao: neutro, quase branco. O ambar e da casa.
const LUZ_DO_DIA := Color(1.0, 0.97, 0.88)

## Quanto a marquise sai da parede, e quanto passa do vao de cada lado.
const FUNDO_DA_MARQUISE := 30.0
const ABA_DA_MARQUISE := 12.0
## A calcada de entrada: quanto sai da parede. Passa da marquise, para o
## capacho ficar a ceu aberto.
const FUNDO_DA_CALCADA := 64.0
const FUNDO_DA_CALCADA_SUL := 40.0
## A folha de porta aberta, vista de cima: comprimento e espessura.
const FOLHA := 44.0
const ESPESSURA_DA_FOLHA := 5.0

const _CASAS := ["casa", "casa_pequena", "mansao"]
const _GALPOES := ["galpao", "armazem", "garagem", "anexo", "eta", "predio_em_construcao", "prisao"]

## As lonas do comercio, desbotadas: [listra, valencia]. A outra listra e
## sempre o creme.
const LONAS := [
	[Color("8a4038"), Color("6b2f2a")],
	[Color("47627e"), Color("354a61")],
	[Color("557552"), Color("3f593d")],
	[Color("a88a44"), Color("7f6832")],
]

## Em que familia de porta o predio cai: "casa" (madeira, alpendre de telha),
## "galpao" (chapa) ou "comercio" (vidro e lona) - que e tambem o predio
## publico.
static func classe_de(construcao: Dictionary) -> String:
	var tipo: String = construcao["tipo"]
	if tipo in _CASAS or construcao.get("sua", false):
		return "casa"
	if tipo in _GALPOES:
		return "galpao"
	return "comercio"

## As duas cores da lona de um predio: a do lugar (verde na farmacia, vermelha
## no hospital) ou uma das quatro, sorteada pela posicao dele.
static func lona_de(construcao: Dictionary) -> Array:
	# Predio que ja tem toldo listrado na fachada inteira (a pizzaria): a
	# marquise da porta e lisa, creme com a barra vinho, para nao brigar.
	if (construcao.get("estilo", {}) as Dictionary).has("toldo"):
		return [CREME, Color("8a2f2a")]
	match construcao["tipo"]:
		"farmacia":
			return [Color("4f7d57"), Color("3a5f41")]
		"hospital":
			return [Color("94433c"), Color("70302b")]
	var r: Rect2 = construcao["rect"]
	return LONAS[Construcao.embaralhar("lona@%.0f,%.0f" % [r.position.x, r.position.y]) % LONAS.size()]

## Um retangulo dito a partir do meio do vao: de `de_e` a `ate_e` ao longo da
## fachada e de `de_n` a `ate_n` saindo dela (negativo e para dentro).
static func caixa(c: Vector2, e: Vector2, n: Vector2, de_e: float, ate_e: float, de_n: float, ate_n: float) -> Rect2:
	var a := c + e * de_e + n * de_n
	var b := c + e * ate_e + n * ate_n
	return Rect2(minf(a.x, b.x), minf(a.y, b.y), absf(b.x - a.x), absf(b.y - a.y)).abs()

## Quanto o toldo da fachada (o da pizzaria) cobre na frente da porta: a
## calcada e o capacho saem de baixo dele.
static func toldo_de(construcao: Dictionary) -> float:
	var estilo: Dictionary = construcao.get("estilo", {})
	if not estilo.has("toldo"):
		return 0.0
	return float((estilo["toldo"] as Dictionary).get("fundo", 44.0))

# --- no chao ------------------------------------------------------------------------

## Tudo que marca a entrada no chao de um predio. `ci` e quem desenha (o
## rua/detalhes_da_rua.gd), em coordenada de mundo.
static func no_chao(ci: CanvasItem, construcao: Dictionary) -> void:
	var c := Construcao.porta_de(construcao)
	var n := Construcao.normal_de(construcao)
	var e := Construcao.eixo_da_fachada(construcao)
	var meio := Construcao.VAO / 2.0
	var p := Construcao.PAREDE / 2.0
	var classe := classe_de(construcao)
	var sua: bool = construcao.get("sua", false)
	var fechada: bool = construcao.get("selada", false)

	# A casa selada (a do Antonio) nao convida ninguem: sem calcada, sem
	# capacho e sem marquise (rua/telhados.gd) - so as folhas fechadas no vao,
	# com as tabuas pregadas.
	if fechada:
		_porta_fechada(ci, c, e, n)
		return

	# A calcada de entrada: a laje clara que leva ate a porta.
	var fundo := FUNDO_DA_CALCADA_SUL if construcao["porta"] == "sul" else FUNDO_DA_CALCADA
	fundo = maxf(fundo, toldo_de(construcao) + 36.0)
	var calcada := caixa(c, e, n, -meio - ABA_DA_MARQUISE, meio + ABA_DA_MARQUISE, p, p + fundo)
	ci.draw_rect(calcada, CALCADA)
	ci.draw_rect(calcada.grow(-3.0), CALCADA.lightened(0.07))
	# As juntas, atravessadas no sentido de quem entra.
	for k: float in [-1.0, 1.0]:
		var junta := caixa(c, e, n, k * 21.0 - 0.5, k * 21.0 + 0.5, p + 2.0, p + fundo - 2.0)
		ci.draw_rect(junta, Color(JUNTA, 0.55))
	ci.draw_rect(calcada, CONTORNO, false, 1.0)

	# O capacho: logo depois da linha da marquise (ou do toldo), a ceu aberto.
	var de_capacho := p + 6.0 if construcao["porta"] == "sul" else p + maxf(FUNDO_DA_MARQUISE, toldo_de(construcao)) + 5.0
	_capacho(ci, caixa(c, e, n, -29.0, 29.0, de_capacho, de_capacho + 22.0), classe, sua)

	# A sua casa para aqui: o vao dela e a porta macica do
	# rua/entrada_de_casa.gd, e o que tem dentro nunca se ve.
	if sua:
		return

	# A soleira: a pedra clara no vao, de parede a parede. De dentro, e o que
	# faz o vao ser um lugar e nao uma falha na parede.
	var soleira := caixa(c, e, n, -meio, meio, -p, p)
	ci.draw_rect(soleira, SOLEIRA)
	for k: float in [-25.0, 0.0, 25.0]:
		ci.draw_rect(caixa(c, e, n, k - 0.5, k + 0.5, -p, p), Color(JUNTA, 0.7))
	# O degrau: a beira de fora mais clara, a de dentro na sombra.
	ci.draw_rect(caixa(c, e, n, -meio, meio, p - 3.0, p), SOLEIRA.lightened(0.18))
	ci.draw_rect(caixa(c, e, n, -meio, meio, -p, -p + 2.0), Color(0.0, 0.0, 0.0, 0.22))
	ci.draw_rect(soleira, CONTORNO, false, 1.0)

	# O claro do dia entrando: um leque que abre para dentro e some.
	var alcance := minf(120.0, Construcao.profundidade_de(construcao) * 0.4)
	var perto := Color(LUZ_DO_DIA, 0.27)
	var longe := Color(LUZ_DO_DIA, 0.0)
	ci.draw_polygon(PackedVector2Array([
		c + e * -meio + n * -p, c + e * meio + n * -p,
		c + e * (meio + 36.0) + n * (-p - alcance), c + e * (-meio - 36.0) + n * (-p - alcance)]),
		PackedColorArray([perto, perto, longe, longe]))

	# As duas folhas, abertas para dentro e encostadas no batente.
	for lado: float in [-1.0, 1.0]:
		_folha(ci, c, e, n, lado, classe)

	# Os batentes, por ultimo: passam um pouco da parede para dentro (para
	# fora nao: na fachada sul apareciam como dois toquinhos no pe da parede).
	for lado: float in [-1.0, 1.0]:
		var batente := caixa(c, e, n, lado * meio - 3.0, lado * meio + 3.0, -p - 3.0, p)
		ci.draw_rect(batente, BATENTE)
		ci.draw_rect(batente, CONTORNO, false, 1.0)

## O capacho: fibra de coco na casa, borracha vinho no comercio - retangulo
## com borda e miolo, que e o que separa capacho de mancha no chao.
static func _capacho(ci: CanvasItem, r: Rect2, classe: String, sua: bool) -> void:
	var cor := Color("8f6f42")
	if classe == "comercio":
		cor = Color("80382f")
	elif classe == "galpao":
		cor = Color("4a4d4e")
	if sua:
		cor = Color("b0703a")
	ci.draw_rect(Rect2(r.position + Vector2(1.0, 2.0), r.size), Color(0.0, 0.0, 0.0, 0.25))
	ci.draw_rect(r, cor.darkened(0.35))
	ci.draw_rect(r.grow(-2.0), cor)
	ci.draw_rect(r.grow(-5.0), cor.lightened(0.16), false, 1.0)
	ci.draw_rect(r, CONTORNO, false, 1.0)

## Uma folha de porta vista de cima: a tabua em pe, aberta para dentro, com a
## dobradica no batente e o puxador na ponta.
static func _folha(ci: CanvasItem, c: Vector2, e: Vector2, n: Vector2, lado: float, classe: String) -> void:
	var meio := Construcao.VAO / 2.0
	var p := Construcao.PAREDE / 2.0
	var de := lado * meio - (ESPESSURA_DA_FOLHA if lado > 0.0 else 0.0)
	var folha := caixa(c, e, n, de, de + ESPESSURA_DA_FOLHA, -p - FOLHA, -p)
	var cor := MADEIRA
	if classe == "comercio":
		cor = ALUMINIO
	elif classe == "galpao":
		cor = CHAPA
	# A sombra da folha no piso, para o lado de dentro do vao.
	var sombra := caixa(c, e, n, de - lado * 4.0, de - lado * 4.0 + ESPESSURA_DA_FOLHA, -p - FOLHA + 3.0, -p)
	ci.draw_rect(sombra, Color(0.0, 0.0, 0.0, 0.22))
	ci.draw_rect(folha, cor)
	if classe == "comercio":
		# Porta de vidro: o miolo azulado entre os dois perfis.
		ci.draw_rect(caixa(c, e, n, de + 1.5, de + ESPESSURA_DA_FOLHA - 1.5, -p - FOLHA + 4.0, -p - 4.0), VIDRO)
	else:
		ci.draw_rect(caixa(c, e, n, de + 1.0, de + 2.0, -p - FOLHA + 2.0, -p - 2.0), cor.lightened(0.2))
	ci.draw_rect(folha, CONTORNO, false, 1.0)
	# O puxador, na ponta que fica solta.
	var puxador := c + e * (de + ESPESSURA_DA_FOLHA / 2.0 - lado * 4.0) + n * (-p - FOLHA + 6.0)
	ci.draw_rect(Rect2(puxador - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), Color("c9b26a"))

## A porta da casa selada (a do Antonio): as duas folhas fechadas no vao, com
## as tabuas pregadas por cima.
static func _porta_fechada(ci: CanvasItem, c: Vector2, e: Vector2, n: Vector2) -> void:
	var meio := Construcao.VAO / 2.0
	var p := Construcao.PAREDE / 2.0
	var vao := caixa(c, e, n, -meio, meio, -p, p)
	ci.draw_rect(vao, MADEIRA_ESCURA)
	ci.draw_rect(caixa(c, e, n, -meio + 2.0, -1.0, -p + 3.0, p - 3.0), MADEIRA.darkened(0.15))
	ci.draw_rect(caixa(c, e, n, 1.0, meio - 2.0, -p + 3.0, p - 3.0), MADEIRA.darkened(0.15))
	for k: float in [-26.0, 24.0]:
		var tabua := caixa(c, e, n, k - 5.0, k + 5.0, -p - 4.0, p)
		ci.draw_rect(tabua, Color("9a7a52"))
		ci.draw_rect(tabua, CONTORNO, false, 1.0)
	ci.draw_rect(vao, CONTORNO, false, 1.0)

## Os batentes de um vao de dentro (a passagem entre dois comodos): um em cada
## ponta, claros como os da entrada, e a soleira fina entre eles.
static func vao_de_dentro(ci: CanvasItem, vao: Rect2) -> void:
	var deitado := vao.size.x >= vao.size.y
	var linha := Color(SOLEIRA, 0.5)
	if deitado:
		ci.draw_rect(Rect2(vao.position.x, vao.position.y, vao.size.x, 1.0), linha)
		ci.draw_rect(Rect2(vao.position.x, vao.end.y - 1.0, vao.size.x, 1.0), linha)
	else:
		ci.draw_rect(Rect2(vao.position.x, vao.position.y, 1.0, vao.size.y), linha)
		ci.draw_rect(Rect2(vao.end.x - 1.0, vao.position.y, 1.0, vao.size.y), linha)
	for ponta: float in [0.0, 1.0]:
		var batente: Rect2
		if deitado:
			batente = Rect2(vao.position.x + vao.size.x * ponta - 2.5, vao.position.y - 2.0, 5.0, vao.size.y + 4.0)
		else:
			batente = Rect2(vao.position.x - 2.0, vao.position.y + vao.size.y * ponta - 2.5, vao.size.x + 4.0, 5.0)
		ci.draw_rect(batente, BATENTE.darkened(0.08))
		ci.draw_rect(batente, CONTORNO, false, 1.0)
