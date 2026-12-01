extends Node2D
## A marquise sobre a porta de um predio (01/12/2026, Joao, jogando: "a porta,
## nao ta nem um pouco perceptivel, nem de dentro ou de fora").
##
## A porta que nao olha para o sul fica atras do telhado, e ate aqui o que a
## marcava era um sprite de 24 x 14 px na beira do beiral. A marquise sai da
## parede para fora, entao aparece de qualquer lado e quebra a linha do
## telhado: alpendre de telha com testeira clara na casa, lona listrada no
## comercio, chapa no galpao. O resto da entrada esta no chao (rua/portas.gd):
## a calcada, o capacho, a soleira, as folhas.
##
## E um no a parte, irmao do jogador no Y-sort como a cobertura da varanda
## (rua/cobertura.gd), e pelo mesmo motivo: com o jogador embaixo ela fica
## transparente, senao ele sumia justo na hora de entrar. Tambem por ser um
## no a parte ela continua la quando o telhado sai - de dentro, e a lona do
## outro lado do vao que diz por onde se sai.

const Construcao := preload("res://rua/construcao.gd")
const Arquitetura := preload("res://rua/arquitetura.gd")
const Telhado := preload("res://rua/telhado.gd")
const Portas := preload("res://rua/portas.gd")

const PE := 10.0
const TRANSPARENTE := 0.35

var construcao: Dictionary
var area := Rect2()

var _c := Vector2.ZERO
var _n := Vector2.DOWN
var _e := Vector2.RIGHT
var _meia := 0.0
var _fundo := 0.0
var _jogador: Node2D
var _transparente := false

func montar(qual: Dictionary) -> void:
	construcao = qual
	_c = Construcao.porta_de(qual)
	_n = Construcao.normal_de(qual)
	_e = Construcao.eixo_da_fachada(qual)
	_meia = Construcao.VAO / 2.0 + Portas.ABA_DA_MARQUISE
	_fundo = Portas.FUNDO_DA_MARQUISE
	# Predio com toldo na fachada inteira (a pizzaria): a marquise da porta
	# passa dele, senao sumia embaixo.
	var toldo := Portas.toldo_de(qual)
	if toldo > 0.0:
		_fundo = toldo + 12.0
	area = _caixa(-_meia, _meia, -2.0, _fundo)
	# Um px depois da cobertura da fachada, para empatar a favor da marquise.
	position = Vector2(0.0, area.end.y - PE + 2.0)
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

## Um retangulo da marquise: ao longo da fachada, e saindo da face de fora da
## parede (0 e a face; negativo entra na parede).
func _caixa(de_e: float, ate_e: float, de_n: float, ate_n: float) -> Rect2:
	var p := Construcao.PAREDE / 2.0
	return Portas.caixa(_c, _e, _n, de_e, ate_e, p + de_n, p + ate_n)

func _process(_delta: float) -> void:
	if _jogador == null:
		_jogador = get_tree().get_first_node_in_group("jogador") as Node2D
		if _jogador == null:
			return
	var embaixo := area.grow(4.0).has_point(_jogador.global_position)
	if embaixo != _transparente:
		_transparente = embaixo
		modulate.a = TRANSPARENTE if embaixo else 1.0

func _draw() -> void:
	# Tudo em coordenada de mundo.
	draw_set_transform(Vector2(0.0, -position.y))
	var beira := _caixa(-_meia, _meia, _fundo - 4.0, _fundo)
	var raiz := _caixa(-_meia, _meia, -2.0, 1.0)
	# A sombra no chao, para o nordeste: o sol vem do sudoeste.
	draw_rect(Rect2(area.position + Vector2(6.0, -5.0), area.size), Telhado.SOMBRA)
	match Portas.classe_de(construcao):
		"casa":
			_alpendre(beira, raiz)
		"galpao":
			draw_rect(area, Portas.CHAPA)
			var k := -_meia + 6.0
			while k < _meia:
				draw_rect(_caixa(k, k + 1.0, 0.0, _fundo - 4.0), Portas.CHAPA.darkened(0.22))
				k += 8.0
			# A beira pintada de ocre, gasta: e o que separa a chapa da marquise
			# da chapa do telhado do galpao.
			draw_rect(beira, Color("b0934a"))
			draw_rect(raiz, Portas.CHAPA.darkened(0.3))
		_:
			_lona(beira, raiz)
	draw_rect(area, Telhado.CONTORNO, false, 1.0)

## O alpendre da casa: a mesma telha do telhado dela, um tom mais clara, com a
## testeira clara em volta - e a testeira que separa o alpendre do telhado.
func _alpendre(beira: Rect2, raiz: Rect2) -> void:
	var estilo := Arquitetura.estilo_de(construcao)
	var t: Dictionary = estilo["telhado"]
	# Sempre de telha de barro: na casa de fibrocimento ou de laje o alpendre
	# cinza sumia contra o telhado cinza.
	var material: String = t.get("material", "romana")
	if material not in ["romana", "colonial"]:
		material = "colonial"
	var textura: Texture2D = Telhado.MATERIAIS.get(material, Telhado.MATERIAIS["romana"])
	var tom: Color = Arquitetura.TONS.get(t.get("tom", "nova"), Color.WHITE)
	var cor := tom.lightened(0.12) * float(Telhado.LUZ.get(construcao["porta"], 1.0))
	cor.a = 1.0
	# A textura girada para a queda apontar para fora da casa.
	var pontos := PackedVector2Array([area.position, Vector2(area.end.x, area.position.y), area.end, Vector2(area.position.x, area.end.y)])
	var uvs := PackedVector2Array()
	for ponto in pontos:
		var uv := ponto
		match construcao["porta"]:
			"norte":
				uv = Vector2(ponto.x, -ponto.y)
			"leste":
				uv = Vector2(-ponto.y, ponto.x)
			"oeste":
				uv = Vector2(ponto.y, -ponto.x)
		uvs.append(uv / textura.get_size())
	draw_polygon(pontos, PackedColorArray([cor]), uvs, textura)
	for lado: float in [-1.0, 1.0]:
		draw_rect(_caixa(lado * _meia - 1.5, lado * _meia + 1.5, -2.0, _fundo), Portas.BATENTE)
	draw_rect(beira, Portas.BATENTE)
	draw_rect(raiz, Portas.BATENTE.darkened(0.2))

## A lona do comercio: listras no sentido de quem entra, a barra escura na
## beira de fora e a franja em meia-lua, como a do toldo da pizzaria.
func _lona(beira: Rect2, raiz: Rect2) -> void:
	var lona := Portas.lona_de(construcao)
	var k := -_meia
	var listra := 0
	while k < _meia:
		draw_rect(_caixa(k, minf(k + 10.0, _meia), -2.0, _fundo), lona[0] if listra % 2 == 0 else Portas.CREME)
		k += 10.0
		listra += 1
	if lona[0] == Portas.CREME:
		# A lona lisa: duas listras finas perto das pontas, para nao ficar um
		# pano branco.
		for lado: float in [-1.0, 1.0]:
			draw_rect(_caixa(lado * (_meia - 12.0) - 2.0, lado * (_meia - 12.0) + 2.0, -2.0, _fundo), lona[1])
			draw_rect(_caixa(lado * (_meia - 20.0) - 1.0, lado * (_meia - 20.0) + 1.0, -2.0, _fundo), lona[1])
	draw_rect(beira, lona[1])
	# A franja, em meia-lua, para fora.
	var p := Construcao.PAREDE / 2.0
	k = -_meia + 5.0
	while k < _meia:
		var centro := _c + _e * k + _n * (p + _fundo)
		draw_circle(centro, 4.0, lona[1])
		draw_arc(centro, 4.0, 0.0, TAU, 10, Telhado.CONTORNO, 1.0)
		k += 10.0
	draw_rect(beira, lona[1])
	draw_rect(raiz, Color(0, 0, 0, 0.25))
	# O vinco do meio, onde a lona dobra para cair.
	draw_rect(_caixa(-_meia, _meia, _fundo * 0.55, _fundo * 0.55 + 1.0), Color(0, 0, 0, 0.12))
