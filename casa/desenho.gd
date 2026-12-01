extends Node2D
## Desenha o comodo atual na tela baixa da casa: a foto da equipe
## (`res://casa/arte/<comodo>.png`, 1280 x 720, cortada em 16:9 por
## design/casa_fotos.js) e, por cima, o que a foto nao tem ou o que muda
## durante a noite - o olho magico, o radio, a TV ligada, os ingredientes da
## cura na bancada, ela no quarto - e o destaque sob o mouse.
## A foto entra como e, sem filtro (21/10/2026).
##
## Ate 16/10/2026 havia aqui um greybox de poligono e traco para cada comodo;
## com as seis fotos no lugar ele saiu. Sem a foto de um comodo a tela fica
## preta, e o clique continua funcionando.
##
## O traco e tremido de proposito (`_traco`): e a mao que desenhou, e e o que
## aproxima o desenho do traco torto de *No, I'm Not a Human*.
##
## **O quarto muda com ela (01/12/2026).** Joao, jogando: "faz ela ir piorando
## com o tempo, com no comeco o quarto limpo e ela ainda bem". O quarto tem uma
## foto por degrau (`quarto_<degrau>.png`, de design/sujar_quarto.js: do limpo,
## de cama feita, ao destruido) e ela e uma folha de quadros (`ela.png`, de
## design/desenhar_ela.js), animada - ver `_no_quarto`.
##
## Coordenadas na grade de 320 x 180 (comodos.gd). O no e escalado 4x dentro de
## um SubViewport de 1280 x 720: a foto entra 1:1, e o traco tem na tela a
## mesma grossura de quando era 2x em 640 x 360, esticado 2x.

const Comodos := preload("res://casa/comodos.gd")

var comodo := "entrada"
## O id do ponto sob o mouse, para acender.
var destaque := ""
var estagio := 0
var olho_magico := false
var zumbis_na_rua := 1
## Os ingredientes da cura que ja estao em casa, pelo nome
## (Travessia.ingredientes): cada um aparece na bancada da cozinha.
var ingredientes: Array = []
var tv_ligada := false

var _t := 0.0
## As fotos ja carregadas, por comodo. Precisa segurar a textura: o _draw so
## registra o comando, e uma textura que ninguem segura e liberada no fim dele
## - e a foto sai branca.
var _fotos := {}

const PRETO := Color("050706")
const TRACO := Color(0.05, 0.05, 0.04, 0.85)

## Nearest: as fotos entram 1:1, mas ela (uma folha de 88 x 128 por quadro) e
## ampliada ate meio bloco das fotos e tem que sair em pixel, nao borrada.
func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

func _process(delta: float) -> void:
	_t += delta
	_t_no_quarto += delta
	queue_redraw()

func _draw() -> void:
	if olho_magico:
		_olho_magico()
		return
	var foto := foto_de(comodo, estagio)
	if not _fotos.has(foto):
		_fotos[foto] = load(foto) if ResourceLoader.exists(foto) else null
	if _fotos[foto]:
		draw_texture_rect(_fotos[foto], Rect2(Vector2.ZERO, Comodos.TELA), false)
	else:
		draw_rect(Rect2(Vector2.ZERO, Comodos.TELA), PRETO)
	match comodo:
		"entrada": _na_entrada()
		"sala_tv": _na_sala()
		"cozinha": _na_cozinha()
		"quarto": _no_quarto()
	_destaque()

## A foto de um comodo. O quarto tem uma por degrau dela (01/12/2026).
static func foto_de(qual: String, degrau: int) -> String:
	if qual == "quarto":
		return "res://casa/arte/quarto_%d.png" % degrau
	return "res://casa/arte/%s.png" % qual

# --------------------------------------------------------------- utilitarios

## Ruido deterministico: o mesmo ponto sempre da o mesmo numero.
func _h(x: float, y: float, s := 0) -> float:
	return fposmod(sin(x * 12.9898 + y * 78.233 + float(s) * 37.719) * 43758.5453, 1.0)

func _poli(pts: Array, cor: Color) -> void:
	draw_colored_polygon(PackedVector2Array(pts), cor)

## Um traco a mao: a reta quebrada em pedacos e cada emenda deslocada um
## pouco para o lado.
func _traco(a: Vector2, b: Vector2, cor := TRACO, largura := 1.0, semente := 0, tremor := 0.6) -> void:
	var n := maxi(1, int(a.distance_to(b) / 5.0))
	var normal := (b - a).orthogonal().normalized()
	var pts := PackedVector2Array()
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		if i > 0 and i < n:
			p += normal * (_h(p.x, p.y, semente) - 0.5) * 2.0 * tremor
		pts.append(p)
	draw_polyline(pts, cor, largura)

func _contorno_de(pts: Array, cor := TRACO, largura := 1.0, semente := 0, tremor := 0.6) -> void:
	for i in pts.size():
		_traco(pts[i], pts[(i + 1) % pts.size()], cor, largura, semente + i, tremor)

func _contorno(r: Rect2, cor := TRACO, largura := 1.0, semente := 0) -> void:
	_contorno_de([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)],
		cor, largura, semente)

func _bloco(r: Rect2, cor: Color, semente := 0) -> void:
	draw_rect(r, cor)
	_contorno(r, TRACO, 1.0, semente)

## Sujeira: pontos e manchas espalhados, sempre nos mesmos lugares.
func _manchas(r: Rect2, cor: Color, quantas: int, semente: int) -> void:
	for i in quantas:
		var x := r.position.x + _h(i, 1.3, semente) * r.size.x
		var y := r.position.y + _h(i, 7.1, semente) * r.size.y
		var t := 1.0 + floorf(_h(i, 3.7, semente) * 2.6)
		draw_rect(Rect2(x, y, t, t), cor)

func _elipse(c: Vector2, rx: float, ry: float, n := 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts

func _brilho(c: Vector2, raio: float, cor: Color, camadas := 6) -> void:
	for k in camadas:
		draw_circle(c, raio * (1.0 - float(k) / camadas), Color(cor, cor.a / camadas * 1.6))

# ------------------------------------------------- por cima das fotos

## O olho magico na porta da rua. A foto nao tem: e um ponto de metal no meio
## da folha, na altura do olho.
func _na_entrada() -> void:
	var c := Comodos.OLHO_MAGICO
	draw_circle(c, 1.9, Color("15120f"))
	draw_circle(c, 1.2, Color("7d7867"))
	draw_circle(c, 0.6, Color("0d0c0a"))
	draw_circle(c + Vector2(-0.5, -0.5), 0.35, Color("d8d3bb"))

## A sala vista da TV: o radio no rack (a foto nao tem radio) e, com a TV
## ligada, a estatica na tela.
func _na_sala() -> void:
	var r := Comodos.RADIO
	_bloco(r, Color("3b3027"), 30)
	for i in 5:
		for j in 2:
			draw_rect(Rect2(r.position.x + 3 + i * 2.5, r.position.y + 3 + j * 3, 1, 1), Color("15110d"))
	draw_circle(r.position + Vector2(r.size.x - 5, r.size.y * 0.5), 2.4, Color("8a7a58"))
	_traco(r.position + Vector2(r.size.x - 3, 0), r.position + Vector2(r.size.x + 7, -16), Color("7a7a70"), 1.0, 31, 0.2)
	if not tv_ligada:
		return
	# A tela e o quadrilatero medido na foto (Comodos.TELA_DA_TV): a estatica
	# fica dentro dele, a faixa que rola e cortada nele.
	var tela := PackedVector2Array(Comodos.TELA_DA_TV)
	var caixa := Rect2(tela[0], Vector2.ZERO)
	for p in tela:
		caixa = caixa.expand(p)
	draw_colored_polygon(tela, Color("6f7c78"))
	for i in 400:
		var ponto := caixa.position + Vector2(randf(), randf()) * caixa.size
		if Geometry2D.is_point_in_polygon(ponto, tela):
			draw_rect(Rect2(ponto, Vector2.ONE), Color(0, 0, 0, 0.7))
	var faixa := caixa.position.y + fposmod(_t * 18.0, caixa.size.y)
	var listra := PackedVector2Array([Vector2(caixa.position.x, faixa), Vector2(caixa.end.x, faixa),
		Vector2(caixa.end.x, faixa + 2.0), Vector2(caixa.position.x, faixa + 2.0)])
	for pedaco in Geometry2D.intersect_polygons(listra, tela):
		draw_colored_polygon(pedaco, Color(1, 1, 1, 0.25))
	draw_rect(Rect2(tela[0] + Vector2(6, 7), Vector2(30, 4)), Color("d8e0d8"))
	_brilho((tela[0] + tela[2]) / 2.0, 70.0, Color(0.8, 1.0, 0.95, 0.2))

## Os ingredientes da cura na bancada da cozinha (30/11/2026): o frasco de
## agua benta, a garrafa de cachaca e a melancia, cada um quando ja chegou em
## casa, no lugar dele (Comodos.INGREDIENTES_NA_BANCADA). Ate entao eram os
## papeis da pesquisa, um por documento. Do fundo para a frente, para o de
## tras nao tapar o da frente.
func _na_cozinha() -> void:
	var ordem: Array = []
	for nome in Comodos.INGREDIENTES_NA_BANCADA:
		if nome in ingredientes:
			ordem.append(nome)
	ordem.sort_custom(func(a: String, b: String) -> bool:
		return Comodos.INGREDIENTES_NA_BANCADA[a].y < Comodos.INGREDIENTES_NA_BANCADA[b].y)
	for nome in ordem:
		var p: Vector2 = Comodos.INGREDIENTES_NA_BANCADA[nome]
		match nome:
			"água benta": _frasco(p)
			"cachaça": _garrafa(p)
			"melancia": _melancia(p)

## A sombra de um objeto pousado no granito.
func _sombra(p: Vector2, meia_largura: float) -> void:
	_poli(Array(_elipse(p + Vector2(1.0, 0.5), meia_largura, 1.8, 16)), Color(0, 0, 0, 0.4))

## O frasco de agua benta: vidro claro, rolha, e a cruz no rotulo, que e o
## que diz de onde ele veio.
func _frasco(p: Vector2) -> void:
	_sombra(p, 4.5)
	_bloco(Rect2(p + Vector2(-3.5, -9), Vector2(7, 9)), Color("7d8a80"), 60)
	draw_rect(Rect2(p + Vector2(-2.5, -3), Vector2(5, 2)), Color("98a79c"))
	_bloco(Rect2(p + Vector2(-1.5, -12), Vector2(3, 3)), Color("7d8a80"), 61)
	draw_rect(Rect2(p + Vector2(-1.5, -14), Vector2(3, 2)), Color("6a4c30"))
	draw_rect(Rect2(p + Vector2(-2.5, -8), Vector2(5, 5)), Color("c4bca4"))
	draw_rect(Rect2(p + Vector2(-0.5, -7.5), Vector2(1, 4)), Color("33241d"))
	draw_rect(Rect2(p + Vector2(-1.5, -6.5), Vector2(3, 1)), Color("33241d"))

## A garrafa do Ze: vidro escuro, rotulo claro e tampa vermelha.
func _garrafa(p: Vector2) -> void:
	_sombra(p, 5.0)
	_bloco(Rect2(p + Vector2(-3.5, -15), Vector2(7, 15)), Color("474a2c"), 62)
	_poli([p + Vector2(-3.5, -15), p + Vector2(3.5, -15), p + Vector2(1.5, -18), p + Vector2(-1.5, -18)], Color("474a2c"))
	_bloco(Rect2(p + Vector2(-1.5, -23), Vector2(3, 5)), Color("474a2c"), 63)
	draw_rect(Rect2(p + Vector2(-2, -24.5), Vector2(4, 1.5)), Color("7a2620"))
	draw_rect(Rect2(p + Vector2(-3.5, -11), Vector2(7, 6)), Color("b8a97e"))
	for k in 2:
		draw_line(p + Vector2(-2, -9 + k * 2), p + Vector2(2, -9 + k * 2), Color("5a4a34"), 1.0)
	draw_line(p + Vector2(-2.5, -14), p + Vector2(-2.5, -1.5), Color(1, 1, 1, 0.15), 1.0)

## A melancia: inteira, com as listras escuras de ponta a ponta.
func _melancia(p: Vector2) -> void:
	var rx := 12.0
	var ry := 8.5
	var c := p + Vector2(0, -ry)
	_sombra(p, rx * 0.9)
	_poli(Array(_elipse(c, rx, ry)), Color("2b4129"))
	# As listras sao os meridianos dela: mais juntas na beira, como numa bola.
	for k in range(-2, 3):
		var listra := PackedVector2Array()
		for i in 9:
			var t := -0.94 + 1.88 * i / 8.0
			listra.append(c + Vector2(rx * sin(k * 0.5) * sqrt(1.0 - t * t), ry * t))
		draw_polyline(listra, Color("1a2d1c"), 1.4)
	_poli(Array(_elipse(c + Vector2(-4, -3.5), 3.5, 1.6, 12)), Color(1, 1, 1, 0.1))
	_contorno_de(Array(_elipse(c, rx, ry, 18)), TRACO, 1.0, 64, 0.3)

## Ela, no quarto: ajoelhada na cama, entre as duas correntes da parede, um
## pulso preso em cada uma.
##
## **Uma folha de quadros, e nao mais um boneco montado aqui (01/12/2026).**
## Ate entao ela era um boneco de 36 x 52 blocos desenhado em codigo neste
## arquivo, provisorio desde 16/10/2026, em 4 degraus. O Joao pediu "um
## desenho mais detalhado, mais animada", piorando com o tempo. A folha e a de
## design/desenhar_ela.js: 88 x 128 por quadro, **meio bloco da foto por
## pixel** (o dobro do detalhe), uma linha por degrau e oito quadros em cada:
## 0-1 olhando para fora, 2 virando, 3-4 olhando para quem entrou, 5 piscando,
## 6-7 puxando as correntes.
##
## A animacao e daqui (`_quadro_dela`), e tudo nela aperta com o degrau:
##
##  - **ela vira o rosto para quem entra** (`entrou_no_quarto`): comeca olhando
##    para fora - nos ultimos degraus, de cabeca caida - e levanta os olhos;
##  - **respira**, cada vez mais curto (de 3,4 s a 1,1 s por folego);
##  - **pisca**, ate o degrau em que nao pisca mais - dai e um tranco;
##  - **puxa as correntes**: um ajeitar de maos a cada 11 s no primeiro degrau,
##    o bote quase sem parar no ultimo. As correntes, desenhadas aqui da ponta
##    da parede ao pulso, esticam junto;
##  - **treme**, do terceiro degrau em diante.
##
## **Entre um quadro e outro ela nao fica parada (01/12/2026, rodada 2).** Na
## sequencia de quadros os primeiros degraus pareciam foto: entre um puxao e
## outro (9 a 11 s) so havia a troca de um pixel do folego e a piscada. Por
## cima dos quadros entram dois movimentos continuos, feitos aqui: **o corpo
## cresce um nada a partir dos joelhos** no ritmo do folego (`RESPIRO`), e
## **ela balanca devagar para os lados** (`BALANCO`), como quem se segura
## acordada. Os dois encolhem ou aceleram com o degrau; o tremor vem por cima.
const FOLHA_DELA := "res://casa/arte/ela.png"
const DADOS_DELA := "res://casa/arte/ela.json"

## Quanto dura um folego, quanto ela demora para olhar quem entrou, de quanto
## em quanto tempo puxa as correntes e por quanto tempo, de quanto em quanto
## pisca e quanto treme (em unidades da tela), por degrau.
const FOLEGO := [3.4, 3.0, 2.6, 2.0, 1.5, 1.1]
const DEMORA_A_OLHAR := [2.0, 1.9, 1.7, 1.7, 1.2, 0.8]
const PUXA_A_CADA := [11.0, 9.0, 6.5, 4.5, 3.0, 1.9]
const PUXA_POR := [0.5, 0.5, 0.6, 0.7, 0.8, 0.9]
const PISCA_A_CADA := [3.7, 4.3, 5.1, 2.3, 1.7, 1.3]
const TREMOR := [0.0, 0.0, 0.25, 0.4, 0.6, 0.9]
## Quanto o corpo cresce no auge do folego (fracao da altura), quanto ela
## balanca para cada lado (unidades da tela) e de quanto em quanto tempo.
const RESPIRO := [0.012, 0.012, 0.013, 0.015, 0.017, 0.02]
const BALANCO := [0.45, 0.5, 0.6, 0.7, 0.6, 0.5]
const BALANCO_A_CADA := [6.5, 6.0, 5.2, 4.4, 3.6, 2.8]
## Quanto a corrente cai no meio quando esta frouxa (unidades da tela).
const BARRIGA_DA_CORRENTE := 7.0

## A casa chama quando ele entra no quarto: ela vira o rosto para a porta.
func entrou_no_quarto() -> void:
	_t_no_quarto = 0.0

## Se as correntes dela (da parede ao pulso) aparecem. A tela de fim desliga
## nos desfechos em que ela ja nao esta presa (fim_de_jogo.gd).
var correntes := true

## Ha quanto tempo ele esta no quarto, em segundos.
var _t_no_quarto := 0.0
## A folha (a textura, e a imagem dela para tirar o contorno) e o que o
## design/desenhar_ela.js mediu: tamanho do quadro e os pulsos de cada um.
var _folha_dela: Texture2D
var _imagem_dela: Image
var _dados_dela := {}
## De qual estagio e o contorno dela que esta em Comodos.contornos_vivos.
var _estagio_do_contorno := -1

func _carregar_ela() -> bool:
	if _folha_dela != null:
		return true
	if not ResourceLoader.exists(FOLHA_DELA) or not FileAccess.file_exists(DADOS_DELA):
		return false
	var lido = JSON.parse_string(FileAccess.get_file_as_string(DADOS_DELA))
	if not lido is Dictionary:
		return false
	_dados_dela = lido
	_folha_dela = load(FOLHA_DELA)
	_imagem_dela = _folha_dela.get_image()
	return true

## O tamanho de um pixel dela na tela: meio bloco da foto.
func _pixel_dela() -> float:
	return Comodos.BLOCO_DA_FOTO * 0.5

## O canto de cima do quadro dela na tela (a base dele, no meio, e
## Comodos.PES_DELA).
func _origem_dela() -> Vector2:
	return Comodos.PES_DELA - Vector2(float(_dados_dela["largura"]) * 0.5, float(_dados_dela["altura"])) * _pixel_dela()

## O quadro da folha para o instante `t` (segundos desde que ele entrou no
## quarto) no degrau `s`. Fora do _draw para o conferir_casa poder chamar.
static func quadro_dela(s: int, t: float) -> int:
	var respira := 1 if fposmod(t, FOLEGO[s]) > FOLEGO[s] * 0.5 else 0
	# Entrou: ela ainda olha para fora, vira, e so entao olha.
	if t < DEMORA_A_OLHAR[s]:
		return respira
	if t < DEMORA_A_OLHAR[s] + 0.22:
		return 2
	# O puxao, no fim de cada ciclo: o quadro mais forte fica no meio dele.
	var no_ciclo := fposmod(t - DEMORA_A_OLHAR[s], PUXA_A_CADA[s])
	var comeca: float = PUXA_A_CADA[s] - PUXA_POR[s]
	if no_ciclo > comeca:
		var k: float = (no_ciclo - comeca) / PUXA_POR[s]
		return 7 if k > 0.3 and k < 0.75 else 6
	if fposmod(t + 1.3, PISCA_A_CADA[s]) < 0.13:
		return 5
	return 3 + respira

func _no_quarto() -> void:
	if not _carregar_ela():
		return
	preparar_o_contorno_dela()
	var px := _pixel_dela()
	var largura := int(_dados_dela["largura"])
	var altura := int(_dados_dela["altura"])
	var quadro := quadro_dela(estagio, _t_no_quarto)
	var origem := _origem_dela()
	# O tremor: um pulo para o lado algumas vezes por segundo.
	if TREMOR[estagio] > 0.0:
		var passo := floorf(_t * 13.0)
		origem += Vector2(_h(passo, 1.0, 70) - 0.5, (_h(passo, 2.0, 71) - 0.5) * 0.5) * 2.0 * TREMOR[estagio]
	# O balanco: devagar, para os lados, com os joelhos no lugar (quem balanca
	# e o corpo; a base quase nao sai de onde esta).
	origem.x += sin(_t * TAU / BALANCO_A_CADA[estagio]) * BALANCO[estagio]
	# O folego: o corpo cresce a partir dos joelhos e volta, sem degrau.
	var folego := 0.5 - 0.5 * cos(TAU * fposmod(_t_no_quarto, FOLEGO[estagio]) / FOLEGO[estagio])
	var estica: float = 1.0 + RESPIRO[estagio] * folego
	var topo := origem.y - float(altura) * px * (estica - 1.0)
	_poli(Array(_elipse(Comodos.PES_DELA + Vector2(0, 1), 30, 4.5)), Color(0, 0, 0, 0.4))
	# As correntes vem primeiro: da ponta da parede ao pulso, por tras dela.
	# Esticadas nos quadros de puxar, com barriga no resto do tempo.
	var frouxa := 0.0 if quadro == 7 else (0.25 if quadro == 6 else 1.0)
	var pulsos: Array = _dados_dela["pulsos"][estagio][quadro]
	for i in (2 if correntes else 0):
		var pulso := Vector2(origem.x, topo) + (Vector2(float(pulsos[i][0]), float(pulsos[i][1]) * estica) + Vector2(0.5, 0.5)) * px
		_corrente(Comodos.PONTAS_NA_PAREDE[i], pulso, frouxa)
	draw_texture_rect_region(_folha_dela, Rect2(Vector2(origem.x, topo), Vector2(largura, float(altura) * estica) * px),
		Rect2(quadro * largura, estagio * altura, largura, altura))

## Uma corrente de elos de `de` ate `ate`, em blocos do tamanho do pixel da
## foto (as correntes da foto sao assim). `frouxa` e quanto ela cai no meio:
## 1 pendurada, 0 esticada. O comprimento do arco que ela faz frouxa nao
## muda de um quadro para o outro, entao a barriga some quando o pulso se
## afasta da parede.
func _corrente(de: Vector2, ate: Vector2, frouxa := 1.0) -> void:
	var b := Comodos.BLOCO_DA_FOTO
	var n := maxi(2, int(de.distance_to(ate) / b))
	for i in n + 1:
		var t := float(i) / n
		var p := de.lerp(ate, t) + Vector2(0, sin(t * PI) * BARRIGA_DA_CORRENTE * frouxa)
		draw_rect(Rect2(p - Vector2(b, b) * 0.5, Vector2(b, b)), _elo(0) if i % 2 == 0 else _elo(1))
		if i % 2 == 0:
			draw_rect(Rect2(p - Vector2(b, b) * 0.5, Vector2(b, b * 0.4)), _elo(2))

## A cor de um elo (0 escuro, 1 medio, 2 o brilho de cima): aco no comeco,
## ferrugem no fim, no passo das correntes da parede (design/sujar_quarto.js,
## FERRUGEM). Em cor de ferrugem desde o primeiro dia, sobre o painel escuro,
## elas se liam como sangue escorrido (01/12/2026).
const ELO_DE_ACO := [Color("565b61"), Color("7d838a"), Color("a4aab0")]
const ELO_DE_FERRUGEM := [Color("4a2c22"), Color("70463a"), Color("86584a")]
const FERRUGEM := [0.0, 0.25, 0.55, 1.0, 1.0, 1.0]

func _elo(qual: int) -> Color:
	return (ELO_DE_ACO[qual] as Color).lerp(ELO_DE_FERRUGEM[qual], FERRUGEM[estagio])

## O contorno do clique "ela" e o dela, do quadro em que ela olha para quem
## entrou (21/10/2026): refeito quando o estagio muda, em
## Comodos.contornos_vivos. Fora do _draw (o conferir_casa chama direto).
func preparar_o_contorno_dela() -> void:
	if _estagio_do_contorno == estagio or not _carregar_ela():
		return
	_estagio_do_contorno = estagio
	var largura := int(_dados_dela["largura"])
	var altura := int(_dados_dela["altura"])
	var parada := _imagem_dela.get_region(Rect2i(3 * largura, estagio * altura, largura, altura))
	Comodos.contornos_vivos["ela"] = _contorno_dela(parada, _origem_dela(), _pixel_dela())

## A silhueta dela (o alfa do desenho, contorno escuro incluido) na grade da
## tela: e onde o clique "ela" pega e o destaque acende. So o pedaco maior:
## um fio de cabelo solto nao e lugar de clicar.
func _contorno_dela(im: Image, origem: Vector2, pixel: float) -> Array:
	var mapa := BitMap.new()
	mapa.create_from_image_alpha(im, 0.05)
	var maior := PackedVector2Array()
	for poligono in mapa.opaque_to_polygons(Rect2i(0, 0, im.get_width(), im.get_height()), 1.2):
		if (poligono as PackedVector2Array).size() > maior.size():
			maior = poligono
	var na_tela := PackedVector2Array()
	for p in maior:
		na_tela.append(origem + p * pixel)
	return [na_tela] if na_tela.size() >= 3 else []

# -------------------------------------------------------------- destaque

## O que acende sob o mouse. O vao de voltar vira uma seta; o resto ganha
## contorno claro, tremido como o resto do desenho - na silhueta do objeto
## (Comodos.contorno_de), um pouco para fora dela, para o traco nao cobrir a
## borda que a foto ja tem.
##
## **Em ambar, e com pista (01/12/2026, rodada 2).** O contorno era branco
## esverdeado; passou ao ambar que a rua usa para "isto e seu para usar". O
## vao de voltar saiu daqui: e uma aba que a casa desenha por cima
## (casa/casa.gd). E o que se clica ganhou uma pista quando o mouse esta
## longe - um anel pequeno que pulsa devagar no meio do objeto (um losango, se
## e passagem para outro comodo) -, porque sem ela so se descobria o que
## acende passando o mouse pela foto inteira. Ela nao tem pista: no quarto,
## ela e a tela.
const COR_DO_DESTAQUE := Color("f6d79a")
## A casa desliga as pistas enquanto fala.
var pistas := true

func _destaque() -> void:
	for ponto in Comodos.COMODOS[comodo]["pontos"]:
		var r: Rect2 = ponto["rect"]
		var aceso: bool = ponto["id"] == destaque
		if r == Comodos.VOLTAR:
			continue
		if not aceso:
			if pistas and ponto["id"] != "ela":
				_pista(ponto)
			continue
		var partes := Comodos.contorno_de(ponto)
		if partes.is_empty():
			draw_rect(r.grow(1), Color(COR_DO_DESTAQUE, 0.09))
			_contorno(r.grow(1.5), Color(COR_DO_DESTAQUE, 0.9), 1.0, 99)
			continue
		for parte in partes:
			var fora := Geometry2D.offset_polygon(parte, 1.0, Geometry2D.JOIN_ROUND)
			var borda: PackedVector2Array = fora[0] if not fora.is_empty() else parte
			draw_colored_polygon(borda, Color(COR_DO_DESTAQUE, 0.09))
			_contorno_de(Array(borda), Color(COR_DO_DESTAQUE, 0.9), 1.0, 99, 0.35)

## A pista de um ponto: no meio da primeira parte do contorno dele (ou do
## retangulo), cada uma pulsando fora de passo com as outras.
func _pista(ponto: Dictionary) -> void:
	var caixa: Rect2 = ponto["rect"]
	if ponto.has("partes"):
		var parte := PackedVector2Array(ponto["partes"][0])
		caixa = Rect2(parte[0], Vector2.ZERO)
		for p in parte:
			caixa = caixa.expand(p)
	var c := caixa.get_center()
	var pulso := 0.5 + 0.5 * sin(_t * 2.2 + c.x * 0.13)
	var cor := Color(COR_DO_DESTAQUE, 0.3 + 0.4 * pulso)
	var sombra := Color(0.0, 0.0, 0.0, 0.35)
	if ponto.has("vai"):
		var d := 2.6 + 0.5 * pulso
		var losango := PackedVector2Array([c + Vector2(0, -d), c + Vector2(d, 0), c + Vector2(0, d), c + Vector2(-d, 0), c + Vector2(0, -d)])
		draw_polyline(losango, sombra, 1.6)
		draw_polyline(losango, cor, 0.8)
	else:
		draw_arc(c, 2.4 + 0.6 * pulso, 0.0, TAU, 16, sombra, 1.6)
		draw_arc(c, 2.4 + 0.6 * pulso, 0.0, TAU, 16, cor, 0.8)
		draw_circle(c, 0.7, cor)

# ------------------------------------------------------------- olho magico

## A rua pela lente do olho magico: o bairro de noite e quantos deles estao
## la fora. Nao e a rua de verdade - e so o que da para ver da porta.
func _olho_magico() -> void:
	draw_rect(Rect2(Vector2.ZERO, Comodos.TELA), PRETO)
	var c := Vector2(160, 90)
	var raio := 70.0
	draw_circle(c, raio, Color("15231f"))
	# Casas do outro lado da rua.
	for i in 7:
		var x := 84.0 + i * 24.0
		var alto := 16.0 + _h(i, 1, 3) * 14.0
		_poli([Vector2(x, 104 - alto), Vector2(x + 11, 94 - alto), Vector2(x + 22, 104 - alto),
			Vector2(x + 22, 104), Vector2(x, 104)], Color("0c1411"))
		if _h(i, 2, 3) > 0.6:
			draw_rect(Rect2(x + 7, 104 - alto * 0.6, 4, 4), Color("2c3a30"))
	# A rua e a calcada.
	_poli([Vector2(40, 180), Vector2(280, 180), Vector2(196, 104), Vector2(124, 104)], Color("262a24"))
	_poli([Vector2(60, 104), Vector2(260, 104), Vector2(270, 112), Vector2(50, 112)], Color("30342c"))
	# O poste.
	_traco(Vector2(214, 110), Vector2(214, 50), Color("0a0e0c"), 2.0, 3, 0.3)
	_poli([Vector2(211, 52), Vector2(217, 52), Vector2(246, 120), Vector2(182, 120)], Color(0.85, 0.95, 0.75, 0.08))
	draw_circle(Vector2(214, 52), 2.0, Color("e0e8c0"))
	# Eles.
	for i in zumbis_na_rua:
		var fundo := _h(i, 4, 9)
		var p := Vector2(96.0 + _h(i, 5, 9) * 128.0, 106.0 + fundo * 42.0)
		var e := lerpf(0.45, 1.25, fundo)
		var cor := Color("070a08")
		_poli([p + Vector2(-3, 0) * e, p + Vector2(3, 0) * e, p + Vector2(2.5, -11) * e, p + Vector2(-2.5, -11) * e], cor)
		draw_circle(p + Vector2(0.8, -13) * e, 2.2 * e, cor)
		_traco(p + Vector2(-2.5, -10) * e, p + Vector2(-4.5, -3) * e, cor, maxf(1.0, e), i, 0.3)
		_traco(p + Vector2(2.5, -10) * e, p + Vector2(5, -4) * e, cor, maxf(1.0, e), i + 50, 0.3)
	# A varanda, em primeiro plano.
	for k in 5:
		draw_line(Vector2(0, 150 + k * 7), Vector2(320, 150 + k * 7), Color("3a3228"), 2.0)
	# A lente: borda escura que fecha em circulo, e o resto preto.
	for k in 10:
		draw_arc(c, raio - k * 2.5, 0, TAU, 64, Color(0, 0, 0, 0.13), 3.0)
	draw_arc(c, raio + 60.0, 0, TAU, 96, PRETO, 120.0)
