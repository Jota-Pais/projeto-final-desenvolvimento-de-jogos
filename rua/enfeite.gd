extends Node2D
## Um enfeite (21/10/2026): o que da vida a rua e as casas sem ser vasculho -
## mesa de plastico, guarda-sol, botijao, varal, poste, o forno da pizzaria.
## Desenhado por regra (Joao: "por regra, custo 0"), na vista inclinada dos
## muros: o tampo de cima e a frente de pe, com contorno preto fino e cor
## desbotada. Irmao do jogador no Y-sort, com a origem no pe.
##
## Quem diz onde cada um fica e o rua/arquitetura.gd (DECORACAO) e o
## rua/detalhes_da_rua.gd (postes); quem cria e o rua/cenario.gd, que tambem
## poe o corpo do que e `solido` na navegacao do zumbi.
##
## **A mobilia gerada** (21/10/2026, Joao: "o mesmo nivel de detalhamento nos
## moveis que voce teve nas casas, cada um pra sua situacao"): os tipos de
## MOBILIA tem desenho do PixelLab em rua/arte/objetos/mobilia/, de frente,
## como os moveis de vasculho - encostados numa parede norte. Com `olhando`
## para outro lado, aparecem as costas ou o lado, desenhados por regra na cor
## do proprio desenho (o mesmo do rua/vasculhavel.gd). Nada gira.

const Telhado := preload("res://rua/telhado.gd")

## A origem do no fica PE px acima do pe (rua/cenario.gd); o desenho e feito
## a partir do pe.
const PE := 10.0
const CONTORNO := Color(0.07, 0.06, 0.05, 0.9)
const SOMBRA := Color(0.0, 0.0, 0.0, 0.22)
const PLASTICO := Color("dcd8cc")
const MADEIRA := Color("7a5636")
const FERRO := Color("4a4c4e")

## A pegada (px de mundo) de quem tem corpo; quem nao esta aqui nao barra.
const PEGADAS := {
	"mesa_plastico": Vector2(30, 22),
	"fogao_industrial": Vector2(70, 32),
	"engradado": Vector2(26, 20),
	"botijao": Vector2(10, 6),
	"lenha": Vector2(60, 24),
	"lixeira": Vector2(18, 10),
	"churrasqueira": Vector2(46, 26),
	"tanque": Vector2(40, 24),
	"casinha_cachorro": Vector2(40, 32),
	"sacos_farinha": Vector2(50, 30),
	"freezer": Vector2(64, 32),
	"orelhao": Vector2(14, 14),
	# A mobilia gerada: a pegada do que e opaco no desenho, de frente.
	"mesa_toalha": Vector2(60, 30),
	"balcao": Vector2(128, 30),
	"forno_pizza": Vector2(66, 44),
	"bancada": Vector2(90, 28),
	"cama": Vector2(60, 74),
	"sofa": Vector2(86, 30),
	"rack_tv": Vector2(56, 22),
	"mesa_jantar": Vector2(56, 40),
	"pia_fogao": Vector2(86, 26),
	"mesa_bar": Vector2(58, 34),
	"mesa_escritorio": Vector2(60, 34),
	# Por regra, sob medida (o `tamanho` do pedido manda quando vem).
	"bancada_cozinha": Vector2(110, 26),
	"box_chuveiro": Vector2(44, 44),
	"vaso_sanitario": Vector2(18, 22),
	"pia_banheiro": Vector2(22, 14),
	"criado_mudo": Vector2(22, 16),
	"guarda_roupa": Vector2(70, 26),
	"cadeiras_espera": Vector2(66, 16),
	"grade_cela": Vector2(120, 6),
	"fogareiro": Vector2(18, 14),
	"bebedouro": Vector2(16, 14),
	# Os lugares das missoes da campanha (30/11/2026): a banca do vendedor de
	# melancia e a mesa do altar da igreja. A placa, as melancias soltas e as
	# garrafas nao tem corpo: nao fecham caminho de ninguem.
	"banca_melancia": Vector2(118, 34),
	"altar": Vector2(150, 36),
	# Os lugares das missoes por dentro (01/12/2026). Gondola, balcao, banco e
	# leito sao sob medida (o `tamanho` do pedido manda); o suporte de soro, a
	# cadeira de rodas, a banqueta e o que ficou no chao nao tem corpo.
	"gondola": Vector2(180, 26),
	"balcao_loja": Vector2(120, 28),
	"banco_igreja": Vector2(340, 18),
	"leito": Vector2(30, 62),
	"biombo": Vector2(54, 6),
	"balanca": Vector2(16, 12),
	"sinuca": Vector2(80, 44),
	"confessionario": Vector2(64, 30),
}

## Os tipos com desenho gerado (rua/arte/objetos/mobilia/<tipo>.png).
const MOBILIA := ["mesa_toalha", "balcao", "forno_pizza", "bancada", "cama", "sofa", "rack_tv",
	"mesa_jantar", "pia_fogao", "mesa_bar", "guarda_sol", "mesa_escritorio"]
const PASTA_DA_MOBILIA := "res://rua/arte/objetos/mobilia/"
## Os enfeites soltos com desenho do PixelLab (21/10/2026, noite; Joao: "3
## objetos no PixelLab", questionario: cadeira "Vermelha", lixeira "Conteiner
## verde"): rua/arte/objetos/<nome>.png, aparados no opaco, desenhados a meia
## escala - a do boneco, 1 pixel de desenho por pixel de tela com o zoom 2. A
## cadeira foi pedida com as quatro vistas numa imagem e vieram a de frente e a
## de lado (a do outro lado e ela espelhada); a de costas continua por regra.
const PASTA_DOS_SOLTOS := "res://rua/arte/objetos/"
const ESCALA_DOS_SOLTOS := 0.5
## As cores do botijao e da lixeira alem da que veio desenhada: o desenho e
## tingido (ver _tingido); alfa 0 e sem tinta - o azul e o verde do desenho.
const CORES_DO_BOTIJAO := [Color(0, 0, 0, 0), Color("7a7c7e"), Color("4f7f4f"), Color("a0503e")]
const LARANJA_DA_LIXEIRA := Color("b86a2a")
## As linhas do encosto no desenho da cadeira de frente (o resto e assento e
## pernas).
const ENCOSTO_DA_CADEIRA := 13.0

## Quanto um desenho pode subir alem da pegada: a espessura da parede atras
## (o mesmo do rua/vasculhavel.gd).
const FOLGA_SOBRE_A_PAREDE := 20.0

var tipo := ""
var variante := 0
## Para que lado o enfeite olha (cadeira, moto, a mobilia): um dos quatro
## LADOS. "sul" e de frente para a camera.
var olhando := "sul"
## O tamanho, para o que e sob medida (bancada, tapete, grade): em mundo, ja
## na orientacao dele. Zero = a pegada da tabela.
var tamanho := Vector2.ZERO

static var _texturas := {}
static var _medidas := {}
static var _soltos := {}

static func _textura(qual: String) -> Texture2D:
	if not qual in MOBILIA:
		return null
	if not _texturas.has(qual):
		var caminho: String = PASTA_DA_MOBILIA + qual + ".png"
		_texturas[qual] = load(caminho) if ResourceLoader.exists(caminho) else null
	return _texturas[qual]

## A pegada em mundo: a da tabela (ou o `tamanho` pedido), deitada quando o
## enfeite olha para um lado.
static func pegada_de(qual: String, para: String, pedido: Vector2) -> Vector2:
	if pedido != Vector2.ZERO:
		return pedido
	var p: Vector2 = PEGADAS.get(qual, Vector2.ZERO)
	return Vector2(p.y, p.x) if para == "leste" or para == "oeste" else p

## A cor media, a primeira e a ultima linha opaca do desenho, uma vez so.
static func _medir(textura: Texture2D) -> Dictionary:
	var chave := textura.resource_path
	if _medidas.has(chave):
		return _medidas[chave]
	var imagem := textura.get_image()
	var soma := Color(0, 0, 0, 0)
	var n := 0
	var topo := imagem.get_height()
	var fundo := 0
	for y in imagem.get_height():
		for x in imagem.get_width():
			var c := imagem.get_pixel(x, y)
			if c.a > 0.5:
				soma += c
				n += 1
				topo = mini(topo, y)
				fundo = maxi(fundo, y)
	var medida := { "cor": Color(soma.r / n, soma.g / n, soma.b / n) if n > 0 else MADEIRA,
		"topo": topo, "fundo": fundo }
	_medidas[chave] = medida
	return medida

func _ready() -> void:
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

static func solido(qual: String) -> bool:
	return PEGADAS.has(qual)

func _draw() -> void:
	draw_set_transform(Vector2(0.0, PE))
	var textura := _textura(tipo)
	if textura != null:
		_mobilia(textura)
		return
	match tipo:
		"bancada_cozinha": _bancada_cozinha()
		"box_chuveiro": _box_chuveiro()
		"vaso_sanitario": _vaso_sanitario()
		"pia_banheiro": _pia_banheiro()
		"criado_mudo": _criado_mudo()
		"guarda_roupa": _guarda_roupa()
		"tapete": _tapete()
		"roupas": _roupas()
		"colchao": _colchao()
		"grade_cela": _grade_cela()
		"cadeiras_espera": _cadeiras_espera()
		"papeis": _papeis()
		"fogareiro": _fogareiro()
		"bebedouro": _bebedouro()
		"latas": _latas()
		"mesa_plastico": _mesa_plastico()
		"cadeira_plastico": _cadeira_plastico()
		"cadeira": _cadeira(MADEIRA.lightened(0.1))
		"guarda_sol": _guarda_sol()
		"cavalete": _cavalete()
		"engradado": _engradado()
		"botijao": _botijao()
		"lenha": _lenha()
		"lixeira": _lixeira()
		"saco_de_lixo": _saco_de_lixo()
		"moto": _moto()
		"varal": _varal()
		"churrasqueira": _churrasqueira()
		"tanque": _tanque()
		"casinha_cachorro": _casinha_cachorro()
		"vaso": _vaso()
		"bicicleta": _bicicleta()
		"pneu": _pneu(Vector2.ZERO)
		"poste": _poste()
		"orelhao": _orelhao()
		"mastro": _mastro()
		"mesa_toalha": _mesa_toalha()
		"balcao": _balcao()
		"forno_pizza": _forno_pizza()
		"bancada": _bancada()
		"fogao_industrial": _fogao_industrial()
		"sacos_farinha": _sacos_farinha()
		"freezer": _freezer()
		"placa_pare": _placa_pare()
		"banca_melancia": _banca_melancia()
		"melancias": _melancias()
		"placa": _placa()
		"altar": _altar()
		"garrafas": _garrafas()
		"gondola": _gondola()
		"balcao_loja": _balcao_loja()
		"banco_igreja": _banco_igreja()
		"leito": _leito()
		"biombo": _biombo()
		"suporte_soro": _suporte_soro()
		"cadeira_de_rodas": _cadeira_de_rodas()
		"balanca": _balanca()
		"sinuca": _sinuca()
		"banqueta": _banqueta()
		"confessionario": _confessionario()
		"caixas_de_remedio": _caixas_de_remedio()

# --- ajudas ---------------------------------------------------------------------

func _caixa(base: Rect2, altura: float, cima: Color, frente: Color) -> void:
	## Uma caixa na vista inclinada: `base` e a pegada no chao (coordenada
	## local); o tampo sobe `altura` e a frente desce do tampo ate o chao.
	var tampo := Rect2(base.position - Vector2(0, altura), base.size)
	var face := Rect2(Vector2(base.position.x, base.end.y - altura), Vector2(base.size.x, altura))
	draw_rect(Rect2(base.position + Vector2(4, base.size.y - 2), Vector2(base.size.x, 5)), SOMBRA)
	draw_rect(face, frente)
	draw_rect(tampo, cima)
	draw_rect(face, CONTORNO, false, 1.0)
	draw_rect(tampo, CONTORNO, false, 1.0)

func _elipse(centro: Vector2, raios: Vector2, cor: Color, contorno := true) -> void:
	var pontos := PackedVector2Array()
	for k in 18:
		var a := TAU * k / 18.0
		pontos.append(centro + Vector2(cos(a) * raios.x, sin(a) * raios.y))
	draw_colored_polygon(pontos, cor)
	if contorno:
		pontos.append(pontos[0])
		draw_polyline(pontos, CONTORNO, 1.0)

func _sombra_redonda(raio: float) -> void:
	_elipse(Vector2(3, 2), Vector2(raio, raio * 0.45), SOMBRA, false)

# --- rua e quintal -----------------------------------------------------------------

func _mesa_plastico() -> void:
	if variante % 4 == 3:
		# Tombada de lado.
		draw_rect(Rect2(-16, -16, 32, 14), PLASTICO.darkened(0.05))
		draw_rect(Rect2(-16, -16, 32, 14), CONTORNO, false, 1.0)
		for x in [-12.0, 10.0]:
			draw_rect(Rect2(x, -2, 3, 8), PLASTICO.darkened(0.15))
		return
	_sombra_redonda(18.0)
	for x in [-13.0, 11.0]:
		draw_rect(Rect2(x, -14, 3, 14), PLASTICO.darkened(0.2))
		draw_rect(Rect2(x, -14, 3, 14), CONTORNO, false, 1.0)
	var tampo := Rect2(-16, -26, 32, 18)
	draw_rect(Rect2(tampo.position.x, tampo.end.y, tampo.size.x, 3), PLASTICO.darkened(0.12))
	draw_rect(tampo, PLASTICO)
	draw_rect(tampo.grow(-4), PLASTICO.darkened(0.05), false, 1.0)
	if variante % 3 == 1:
		draw_circle(Vector2(5, -19), 3.0, Color("6b3a1e"))
		draw_circle(Vector2(5, -19), 2.0, Color("c9a03a"))
	draw_rect(tampo, CONTORNO, false, 1.0)

func _cadeira(cor: Color) -> void:
	if variante % 5 == 4:
		draw_rect(Rect2(-9, -8, 18, 9), cor.darkened(0.08))
		draw_rect(Rect2(-9, -8, 18, 9), CONTORNO, false, 1.0)
		draw_rect(Rect2(-9, -12, 18, 4), cor.darkened(0.2))
		return
	_sombra_redonda(9.0)
	var assento := Rect2(-8, -14, 16, 10)
	for x in [-7.0, 5.0]:
		draw_rect(Rect2(x, -6, 2, 6), cor.darkened(0.25))
	draw_rect(assento, cor)
	draw_rect(assento, CONTORNO, false, 1.0)
	# O encosto do lado oposto ao que ela olha.
	match olhando:
		"norte":
			draw_rect(Rect2(-8, -8, 16, 4), cor.darkened(0.1))
			draw_rect(Rect2(-8, -8, 16, 4), CONTORNO, false, 1.0)
		"leste":
			draw_rect(Rect2(-9, -24, 4, 18), cor.darkened(0.1))
			draw_rect(Rect2(-9, -24, 4, 18), CONTORNO, false, 1.0)
		"oeste":
			draw_rect(Rect2(5, -24, 4, 18), cor.darkened(0.1))
			draw_rect(Rect2(5, -24, 4, 18), CONTORNO, false, 1.0)
		_:
			draw_rect(Rect2(-8, -26, 16, 13), cor.darkened(0.05))
			draw_rect(Rect2(-6, -24, 12, 3), cor.darkened(0.15))
			draw_rect(Rect2(-8, -26, 16, 13), CONTORNO, false, 1.0)

## A cadeira de plastico do desenho: de frente olhando para o sul, de lado
## para leste e oeste (espelhada), tombada e a de lado deitada. De costas
## (olhando para o norte) e montada da de frente: o assento e as pernas no
## lugar e o encosto (as ENCOSTO_DA_CADEIRA linhas de cima do desenho) descido
## para a frente do assento, que e onde ele fica visto por tras.
func _cadeira_plastico() -> void:
	var frente := _solto("cadeira_plastico")
	if variante % 5 == 4:
		_deitado(_solto("cadeira_plastico_lado"), PI / 2.0)
		return
	if olhando == "norte":
		var k := ESCALA_DOS_SOLTOS
		var tam := frente.get_size()
		var e := ENCOSTO_DA_CADEIRA
		_sombra_redonda(tam.x * k * 0.5)
		draw_texture_rect_region(frente, Rect2(-tam.x * k / 2.0, (-tam.y + e) * k, tam.x * k, (tam.y - e) * k),
			Rect2(0.0, e, tam.x, tam.y - e))
		draw_texture_rect_region(frente, Rect2(-tam.x * k / 2.0, (-tam.y + e + 4.0) * k, tam.x * k, e * k),
			Rect2(0.0, 0.0, tam.x, e))
		return
	if olhando == "leste" or olhando == "oeste":
		_em_pe(_solto("cadeira_plastico_lado"), olhando == "oeste")
		return
	_em_pe(frente)

## Um enfeite solto deitado no chao: o desenho de pe girado de `angulo`, com o
## lado de baixo no chao.
func _deitado(desenho: Texture2D, angulo: float) -> void:
	var k := ESCALA_DOS_SOLTOS
	_elipse(Vector2(2.0, 0.0), Vector2(desenho.get_height() * k * 0.5, 3.0), SOMBRA, false)
	draw_set_transform(Vector2(0.0, PE - desenho.get_width() * k / 2.0), angulo, Vector2.ONE * k)
	draw_texture(desenho, -desenho.get_size() / 2.0)
	draw_set_transform(Vector2(0.0, PE))

## Um enfeite solto desenhado de pe: o pe do desenho no chao, centrado, com a
## sombra embaixo; `espelhar` vira para o outro lado.
func _em_pe(desenho: Texture2D, espelhar := false) -> void:
	var tamanho_no_mundo := desenho.get_size() * ESCALA_DOS_SOLTOS
	_sombra_redonda(tamanho_no_mundo.x * 0.5)
	var caixa := Rect2(Vector2(-tamanho_no_mundo.x / 2.0, -tamanho_no_mundo.y), tamanho_no_mundo)
	if espelhar:
		caixa = Rect2(Vector2(caixa.end.x, caixa.position.y), Vector2(-caixa.size.x, caixa.size.y))
	draw_texture_rect(desenho, caixa, false)

## O desenho solto `nome`, tingido de `cor` quando ela vem (alfa > 0): cada
## pixel guarda o claro e escuro dele e ganha a cor nova, e o contorno preto
## fica. Feito uma vez por cor.
static func _solto(nome: String, cor := Color(0, 0, 0, 0)) -> Texture2D:
	var chave := "%s#%s" % [nome, cor.to_html()]
	if _soltos.has(chave):
		return _soltos[chave]
	var caminho := PASTA_DOS_SOLTOS + nome + ".png"
	var textura: Texture2D = load(caminho)
	if cor.a > 0.0:
		textura = _tingido(textura, cor)
	_soltos[chave] = textura
	return textura

static func _tingido(textura: Texture2D, cor: Color) -> Texture2D:
	var imagem := textura.get_image()
	imagem.decompress()
	# O claro medio do desenho vira a cor pedida; o resto acompanha.
	var soma := 0.0
	var n := 0
	for y in imagem.get_height():
		for x in imagem.get_width():
			var c := imagem.get_pixel(x, y)
			if c.a > 0.5 and c.get_luminance() > 0.12:
				soma += c.get_luminance()
				n += 1
	var media := soma / maxf(1.0, float(n))
	for y in imagem.get_height():
		for x in imagem.get_width():
			var c := imagem.get_pixel(x, y)
			if c.a <= 0.0 or c.get_luminance() <= 0.12:
				continue
			var k := c.get_luminance() / media
			imagem.set_pixel(x, y, Color(minf(1.0, cor.r * k), minf(1.0, cor.g * k), minf(1.0, cor.b * k), c.a))
	return ImageTexture.create_from_image(imagem)

func _guarda_sol() -> void:
	_sombra_redonda(30.0)
	draw_line(Vector2(0, 0), Vector2(0, -46), FERRO, 2.0)
	var centro := Vector2(0, -50)
	var cores := [Color("b8473c"), Color("e3ddcf")] if variante % 2 == 0 else [Color("d1a83c"), Color("e3ddcf")]
	for k in 8:
		var a := TAU * k / 8.0
		var b := TAU * (k + 1) / 8.0
		var pontos := PackedVector2Array([centro, centro + Vector2(cos(a) * 34.0, sin(a) * 22.0),
			centro + Vector2(cos(b) * 34.0, sin(b) * 22.0)])
		var cor: Color = cores[k % 2]
		if sin((a + b) / 2.0) < 0.0:
			cor = cor.darkened(0.12)
		draw_colored_polygon(pontos, cor)
	var borda := PackedVector2Array()
	for k in 9:
		var a := TAU * k / 8.0
		borda.append(centro + Vector2(cos(a) * 34.0, sin(a) * 22.0))
	draw_polyline(borda, CONTORNO, 1.0)
	draw_circle(centro, 2.0, FERRO)

func _cavalete() -> void:
	_sombra_redonda(10.0)
	draw_line(Vector2(-9, 0), Vector2(-6, -26), MADEIRA, 2.0)
	draw_line(Vector2(9, 0), Vector2(6, -26), MADEIRA, 2.0)
	var quadro := Rect2(-10, -30, 20, 22)
	draw_rect(quadro, Color("2a3328"))
	draw_rect(quadro, MADEIRA, false, 2.0)
	draw_rect(quadro.grow(1.0), CONTORNO, false, 1.0)
	var fonte := ThemeDB.fallback_font
	draw_set_transform(Vector2(-8, -22 + PE), 0.0, Vector2(0.3, 0.3))
	draw_string(fonte, Vector2.ZERO, "PIZZA", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("e8e2d0"))
	draw_set_transform(Vector2(0.0, PE))
	for k in 3:
		draw_line(Vector2(-7, -16 + k * 3), Vector2(4 - k * 2, -16 + k * 3), Color(0.9, 0.88, 0.8, 0.7), 1.0)

func _engradado() -> void:
	var cores := [Color("c9a032"), Color("b8473c"), Color("3f6f8f")]
	var cor: Color = cores[variante % 3]
	var pilha := 1 + variante % 3
	for k in pilha:
		var base := Rect2(-13, -10 - k * 12, 26, 20)
		var face := Rect2(base.position.x, base.end.y - 12, base.size.x, 12)
		draw_rect(face, cor.darkened(0.1))
		for j in 4:
			draw_rect(Rect2(face.position.x + 3 + j * 6, face.position.y + 3, 3, 6), cor.darkened(0.45))
		draw_rect(face, CONTORNO, false, 1.0)
	var topo := Rect2(-13, -10 - pilha * 12 - 8 + 12, 26, 8)
	draw_rect(topo, cor)
	for j in 4:
		draw_circle(topo.position + Vector2(4 + j * 6, 4), 2.0, Color("3d2a18"))
	draw_rect(topo, CONTORNO, false, 1.0)

func _botijao() -> void:
	var desenho := _solto("botijao", CORES_DO_BOTIJAO[variante % 4])
	if variante % 5 == 4:
		# Deitado: o desenho de pe, girado.
		_elipse(Vector2(2, 0), Vector2(10, 3), SOMBRA, false)
		_deitado(desenho, -PI / 2.0)
		return
	_em_pe(desenho)

func _lenha() -> void:
	draw_rect(Rect2(-28, -4, 60, 6), SOMBRA)
	var face := Rect2(-30, -20, 60, 20)
	draw_rect(face, Color("4a3424"))
	for fila in 3:
		for k in 8:
			var c := Vector2(face.position.x + 4 + k * 7.4 + (fila % 2) * 3.5, face.position.y + 4 + fila * 6.4)
			draw_circle(c, 3.4, Color("9a7450"))
			draw_circle(c, 1.4, Color("6e4e32"))
	draw_rect(Rect2(-30, -30, 60, 10), Color("6a4a30"))
	for k in 6:
		draw_line(Vector2(-30, -28 + k * 1.6), Vector2(30, -28 + k * 1.6), Color("5a3e28"), 1.0)
	draw_rect(Rect2(-30, -30, 60, 30), CONTORNO, false, 1.0)

func _lixeira() -> void:
	_em_pe(_solto("lixeira", LARANJA_DA_LIXEIRA if variante % 2 == 1 else Color(0, 0, 0, 0)))
	if variante % 3 == 2:
		_saco_de_lixo_em(Vector2(14, 6))

func _saco_de_lixo() -> void:
	_saco_de_lixo_em(Vector2.ZERO)
	if variante % 2 == 1:
		_saco_de_lixo_em(Vector2(11, 3))

func _saco_de_lixo_em(p: Vector2) -> void:
	_elipse(p + Vector2(3, 1), Vector2(9, 4), SOMBRA, false)
	_elipse(p + Vector2(0, -7), Vector2(9, 8), Color("232527"))
	draw_line(p + Vector2(-4, -12), p + Vector2(1, -9), Color("4a4d50"), 1.0)
	draw_line(p + Vector2(-1, -15), p + Vector2(1, -18), Color("3a3c3e"), 2.0)

func _moto() -> void:
	# A moto de entrega caida, com o bau vermelho.
	draw_rect(Rect2(-22, -3, 46, 6), SOMBRA)
	_pneu(Vector2(-18, -6))
	_pneu(Vector2(18, -6))
	draw_line(Vector2(-18, -6), Vector2(18, -8), Color("8a1f1a"), 5.0)
	draw_line(Vector2(-18, -6), Vector2(18, -8), CONTORNO, 1.0)
	draw_line(Vector2(14, -10), Vector2(22, -18), Color("2a2a2a"), 2.0)
	var bau := Rect2(-30, -24, 20, 16)
	draw_rect(bau, Color("b8312a"))
	draw_rect(Rect2(bau.position.x + 3, bau.position.y + 4, 14, 3), Color("e9e2d0"))
	draw_rect(bau, CONTORNO, false, 1.0)

func _varal() -> void:
	draw_line(Vector2(-60, 0), Vector2(-60, -40), MADEIRA, 3.0)
	draw_line(Vector2(60, 0), Vector2(60, -40), MADEIRA, 3.0)
	var pontos := PackedVector2Array()
	for k in 13:
		var t := k / 12.0
		pontos.append(Vector2(-60 + 120 * t, -38 + sin(t * PI) * 5.0))
	draw_polyline(pontos, Color("d8d4c8"), 1.0)
	var roupas := [Color("b8473c"), Color("3e6fa0"), Color("e3ddcf"), Color("c9a032"), Color("4f7f4f")]
	for k in 5:
		var t := (k + 1) / 7.0 + (variante % 3) * 0.02
		var topo := Vector2(-60 + 120 * t, -38 + sin(t * PI) * 5.0)
		var cor: Color = roupas[(k + variante) % roupas.size()]
		var r := Rect2(topo + Vector2(-6, 0), Vector2(12, 14 if k % 2 == 0 else 18))
		draw_rect(r, cor)
		draw_rect(r, CONTORNO, false, 1.0)
	draw_line(Vector2(-58, 2), Vector2(62, 2), SOMBRA, 3.0)

func _churrasqueira() -> void:
	_caixa(Rect2(-23, -13, 46, 26), 24.0, Color("6a5a4c"), Color("9a5a3e"))
	draw_texture_rect(Telhado.PAREDES["tijolo"], Rect2(-23, -11, 46, 24), true, Color(0.85, 0.8, 0.78))
	draw_rect(Rect2(-17, -6, 34, 10), Color("1a1512"))
	for k in 5:
		draw_line(Vector2(-16 + k * 8, -5), Vector2(-16 + k * 8, 3), Color("6a6a6a"), 1.0)
	draw_rect(Rect2(-23, -11, 46, 24), CONTORNO, false, 1.0)
	draw_rect(Rect2(10, -52, 10, 16), Color("9a5a3e"))
	draw_rect(Rect2(10, -52, 10, 16), CONTORNO, false, 1.0)

func _tanque() -> void:
	draw_rect(Rect2(-16, -10, 4, 10), Color("8a8780"))
	draw_rect(Rect2(12, -10, 4, 10), Color("8a8780"))
	_caixa(Rect2(-20, -22, 40, 14), 10.0, Color("c9c5bb"), Color("a9a59c"))
	draw_rect(Rect2(-16, -30, 32, 8), Color("8fa0a8"))
	draw_line(Vector2(-12, -28), Vector2(12, -28), Color("b0c2ca"), 1.0)
	draw_rect(Rect2(-16, -30, 32, 8), CONTORNO, false, 1.0)

func _casinha_cachorro() -> void:
	_caixa(Rect2(-20, -16, 40, 32), 20.0, MADEIRA, MADEIRA.darkened(0.15))
	var telhado := PackedVector2Array([Vector2(-23, -36), Vector2(0, -52), Vector2(23, -36)])
	draw_colored_polygon(telhado, Color("8a4a32"))
	telhado.append(telhado[0])
	draw_polyline(telhado, CONTORNO, 1.0)
	draw_rect(Rect2(-7, -12, 14, 12), Color("1a1512"))
	draw_line(Vector2(20, -6), Vector2(42, 4), Color("8a8c8e"), 1.0)
	draw_circle(Vector2(40, 6), 5.0, Color("5a5c5e"))

func _vaso() -> void:
	_sombra_redonda(9.0)
	draw_rect(Rect2(-8, -12, 16, 12), Color("a4583c"))
	draw_rect(Rect2(-9, -14, 18, 3), Color("b8684a"))
	draw_rect(Rect2(-8, -14, 16, 14), CONTORNO, false, 1.0)
	var verde := Color("4f6b32") if variante % 3 else Color("6b5a32")
	for k in 7:
		var a := -PI * 0.9 + PI * 0.8 * k / 6.0
		draw_line(Vector2(0, -14), Vector2(cos(a) * 12.0, -14 + sin(a) * 14.0), verde, 2.0)

func _bicicleta() -> void:
	draw_arc(Vector2(-12, -6), 8.0, 0.0, TAU, 14, Color("2a2a2a"), 2.0)
	draw_arc(Vector2(12, -6), 8.0, 0.0, TAU, 14, Color("2a2a2a"), 2.0)
	draw_line(Vector2(-12, -6), Vector2(0, -14), Color("3e6fa0"), 2.0)
	draw_line(Vector2(0, -14), Vector2(12, -6), Color("3e6fa0"), 2.0)
	draw_line(Vector2(-12, -6), Vector2(2, -6), Color("3e6fa0"), 2.0)
	draw_line(Vector2(10, -16), Vector2(14, -18), Color("2a2a2a"), 2.0)

func _pneu(p: Vector2) -> void:
	draw_circle(p, 8.0, Color("1e1d1c"))
	draw_circle(p, 3.5, Color("4a4846"))
	draw_arc(p, 8.0, 0.0, TAU, 16, CONTORNO, 1.0)

## O poste de concreto da rua: alto (9 m, na regua do boneco), com a cruzeta,
## os isoladores e, em alguns, o transformador e o braco da luz. Os fios sao
## do rua/detalhes_da_rua.gd, por cima de tudo.
const ALTURA_DO_POSTE := 170.0

func _poste() -> void:
	_elipse(Vector2(10, 2), Vector2(14, 4), SOMBRA, false)
	var concreto := Color("a8a59c")
	draw_rect(Rect2(-4, -ALTURA_DO_POSTE, 8, ALTURA_DO_POSTE), concreto)
	draw_rect(Rect2(1, -ALTURA_DO_POSTE, 3, ALTURA_DO_POSTE), concreto.darkened(0.15))
	draw_rect(Rect2(-4, -ALTURA_DO_POSTE, 8, ALTURA_DO_POSTE), CONTORNO, false, 1.0)
	# A cruzeta e os isoladores.
	var y := -ALTURA_DO_POSTE + 10.0
	draw_rect(Rect2(-26, y, 52, 4), Color("5e4e3a"))
	draw_rect(Rect2(-26, y, 52, 4), CONTORNO, false, 1.0)
	for x in [-22.0, 0.0, 22.0]:
		draw_rect(Rect2(x - 2, y - 5, 4, 5), Color("6a8a6a"))
	if variante % 3 == 0:
		# O transformador.
		var t := Rect2(5, -ALTURA_DO_POSTE + 30.0, 16, 22)
		draw_rect(t, Color("6f7476"))
		draw_rect(Rect2(t.position.x, t.position.y, 4, t.size.y), Color("858a8c"))
		draw_rect(t, CONTORNO, false, 1.0)
	if variante % 2 == 0:
		# O braco da luz, para a rua.
		draw_line(Vector2(0, -ALTURA_DO_POSTE + 40.0), Vector2(-30, -ALTURA_DO_POSTE + 30.0), Color("5a5c5e"), 2.0)
		draw_rect(Rect2(-38, -ALTURA_DO_POSTE + 27.0, 12, 5), Color("3a3c3e"))
		draw_rect(Rect2(-37, -ALTURA_DO_POSTE + 31.0, 10, 2), Color("d8d2b0"))
	# Cartaz velho colado e a placa do numero.
	draw_rect(Rect2(-4, -60, 8, 10), Color("c9b98a"))
	draw_rect(Rect2(-3, -36, 6, 5), Color("2a3a5a"))

func _orelhao() -> void:
	_sombra_redonda(12.0)
	draw_line(Vector2(0, 0), Vector2(0, -26), Color("6a6c6e"), 3.0)
	var casco := PackedVector2Array()
	for k in 13:
		var a := PI + PI * k / 12.0
		casco.append(Vector2(cos(a) * 14.0, -40.0 + sin(a) * 18.0))
	casco.append(Vector2(14, -26))
	casco.append(Vector2(-14, -26))
	draw_colored_polygon(casco, Color("d07a2a"))
	_elipse(Vector2(0, -34), Vector2(9, 8), Color("4a3a2a"))
	draw_rect(Rect2(-4, -36, 8, 8), Color("5a6a7a"))
	casco.append(casco[0])
	draw_polyline(casco, CONTORNO, 1.0)

func _mastro() -> void:
	_sombra_redonda(8.0)
	draw_rect(Rect2(-8, -6, 16, 6), Color("b9b5aa"))
	draw_line(Vector2(0, -4), Vector2(0, -130), Color("9a9c9e"), 2.0)
	var b := Rect2(1, -128, 40, 26)
	draw_rect(b, Color("3f8a4a"))
	draw_colored_polygon(PackedVector2Array([b.position + Vector2(20, 3), b.position + Vector2(37, 13),
		b.position + Vector2(20, 23), b.position + Vector2(3, 13)]), Color("e0c23a"))
	draw_circle(b.get_center(), 6.0, Color("2f4a8a"))
	draw_rect(b, CONTORNO, false, 1.0)

func _placa_pare() -> void:
	draw_line(Vector2(0, 0), Vector2(0, -50), Color("8a8c8e"), 2.0)
	var oito := PackedVector2Array()
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		oito.append(Vector2(cos(a) * 11.0, -58.0 + sin(a) * 11.0))
	draw_colored_polygon(oito, Color("b8312a"))
	oito.append(oito[0])
	draw_polyline(oito, CONTORNO, 1.0)
	draw_line(Vector2(-6, -58), Vector2(6, -58), Color("e8e2d0"), 2.0)

# --- a pizzaria por dentro --------------------------------------------------------

func _mesa_toalha() -> void:
	var cadeira := MADEIRA.lightened(0.1)
	for p in [Vector2(-26, -4), Vector2(26, -4)]:
		draw_rect(Rect2(p.x - 6, p.y - 12, 12, 12), cadeira)
		draw_rect(Rect2(p.x - 6, p.y - 12, 12, 12), CONTORNO, false, 1.0)
	draw_rect(Rect2(-6, -38, 12, 6), cadeira.darkened(0.1))
	draw_rect(Rect2(-22, -12, 44, 14), SOMBRA)
	var tampo := Rect2(-20, -32, 40, 26)
	draw_rect(tampo, Color("e8e2d2"))
	for x in 5:
		for y in 4:
			if (x + y) % 2 == 0:
				draw_rect(Rect2(tampo.position.x + x * 8, tampo.position.y + y * 6.5, 8, 6.5), Color("b23a30"))
	draw_rect(Rect2(tampo.position.x, tampo.end.y, tampo.size.x, 5), Color("a23028"))
	draw_rect(tampo, CONTORNO, false, 1.0)
	if variante % 3 == 0:
		draw_circle(tampo.get_center() + Vector2(-4, 0), 6.0, Color("d9b067"))
		draw_circle(tampo.get_center() + Vector2(-4, 0), 4.5, Color("c0452c"))
	draw_rect(Rect2(-6, 2, 12, 8), cadeira.darkened(0.1))
	draw_rect(Rect2(-6, 2, 12, 8), CONTORNO, false, 1.0)

func _balcao() -> void:
	_caixa(Rect2(-75, -15, 150, 30), 26.0, Color("8a6a4a"), Color("6a4a30"))
	for k in 5:
		draw_line(Vector2(-75 + k * 30, -11), Vector2(-75 + k * 30, 15), Color("5a3e28"), 1.0)
	# A caixa registradora e a vitrine.
	draw_rect(Rect2(40, -52, 22, 14), Color("3a3c3e"))
	draw_rect(Rect2(42, -50, 10, 5), Color("6a8a6a"))
	draw_rect(Rect2(40, -52, 22, 14), CONTORNO, false, 1.0)
	draw_rect(Rect2(-60, -48, 60, 10), Color(0.7, 0.85, 0.9, 0.5))
	draw_rect(Rect2(-60, -48, 60, 10), CONTORNO, false, 1.0)

func _forno_pizza() -> void:
	# A base de tijolo e a cupula, com a boca escura virada para o salao.
	var base := Rect2(-42, -30, 84, 30)
	draw_rect(Rect2(base.position + Vector2(5, base.size.y - 2), Vector2(base.size.x, 6)), SOMBRA)
	draw_texture_rect(Telhado.PAREDES["tijolo"], base, true, Color(0.9, 0.82, 0.78))
	draw_rect(base, CONTORNO, false, 1.0)
	_elipse(Vector2(0, -42), Vector2(38, 26), Color("a4583c"))
	_elipse(Vector2(-4, -46), Vector2(28, 18), Color("b8684a"), false)
	for k in 6:
		var a := PI + PI * k / 5.0
		draw_line(Vector2(cos(a) * 30.0, -42 + sin(a) * 20.0), Vector2(cos(a) * 38.0, -42 + sin(a) * 26.0), Color("7a3a24"), 1.0)
	var boca := PackedVector2Array()
	for k in 9:
		var a := PI + PI * k / 8.0
		boca.append(Vector2(cos(a) * 12.0, -24 + sin(a) * 12.0))
	draw_colored_polygon(boca, Color("120c08"))
	draw_circle(Vector2(0, -26), 4.0, Color(0.9, 0.45, 0.15, 0.35))
	draw_rect(Rect2(18, -76, 8, 18), Color("5a5c5e"))
	draw_rect(Rect2(18, -76, 8, 18), CONTORNO, false, 1.0)

func _bancada() -> void:
	_caixa(Rect2(-48, -15, 96, 30), 22.0, Color("b9bcbd"), Color("8f9293"))
	for k in 4:
		draw_circle(Vector2(-30 + k * 16, -27), 5.0, Color("e6dcc4"))
	_elipse(Vector2(28, -28), Vector2(14, 6), Color(0.95, 0.93, 0.88, 0.7), false)
	draw_line(Vector2(-40, -33), Vector2(-20, -24), Color("8a6a4a"), 3.0)

func _fogao_industrial() -> void:
	_caixa(Rect2(-35, -16, 70, 32), 20.0, Color("3a3c3e"), Color("8f9293"))
	for k in 4:
		draw_arc(Vector2(-24 + k * 16, -28), 5.0, 0.0, TAU, 10, Color("6a6c6e"), 2.0)
	draw_rect(Rect2(-30, -2, 60, 10), Color("6f7273"))

func _sacos_farinha() -> void:
	for k in 4:
		var p := Vector2(-16 + (k % 2) * 22, -6 - (k / 2) * 10)
		var r := Rect2(p - Vector2(12, 8), Vector2(24, 14))
		draw_rect(r, Color("e6e0d0"))
		draw_rect(Rect2(r.position.x + 4, r.position.y + 4, 14, 3), Color("b23a30"))
		draw_rect(r, CONTORNO, false, 1.0)

func _freezer() -> void:
	_caixa(Rect2(-32, -16, 64, 32), 26.0, Color("dcdcd6"), Color("c2c2bc"))
	draw_rect(Rect2(-28, -40, 56, 12), Color(0.6, 0.75, 0.82, 0.6))
	draw_rect(Rect2(-28, -40, 56, 12), CONTORNO, false, 1.0)

# --- a mobilia (21/10/2026) ----------------------------------------------------

## A pegada deste enfeite em mundo, com o pe no meio da borda de baixo.
func _base() -> Rect2:
	var p := pegada_de(tipo, olhando, tamanho)
	return Rect2(-p.x / 2.0, -p.y, p.x, p.y)

## O desenho gerado: de frente, o opaco de baixo no pe e no maximo a folga da
## parede acima da pegada; de costas ou de lado, a caixa na cor dele.
func _mobilia(textura: Texture2D) -> void:
	var medida := _medir(textura)
	var base := _base()
	if tipo == "rack_tv" and olhando == "norte":
		_tv_de_costas(base)
		return
	if olhando != "sul" and solido(tipo):
		_caixa_de_costas_ou_de_lado(base, medida["cor"], float(medida["fundo"] - medida["topo"] + 1) - base.size.y)
		return
	var tam := textura.get_size()
	var fundo := float(medida["fundo"]) + 1.0
	var topo := float(medida["topo"])
	var y := -fundo
	# Desenho mais alto que pegada + parede desce para dentro da sala.
	y = maxf(y, base.position.y - FOLGA_SOBRE_A_PAREDE - topo)
	draw_rect(Rect2(base.position.x + 3.0, -3.0, base.size.x, 5.0), SOMBRA)
	draw_texture(textura, Vector2(roundf(-tam.x / 2.0), roundf(y)))

## A TV de tubo vista de tras, virada para o sofa: o rack baixo de madeira e,
## em cima, o fundo da TV - a caixa cinza que afina, com a grade de ventilacao
## e o fio caindo.
func _tv_de_costas(base: Rect2) -> void:
	var rack := Rect2(base.position.x, base.end.y - 14.0, base.size.x, 14.0)
	draw_rect(Rect2(base.position.x + 3.0, -2.0, base.size.x, 4.0), SOMBRA)
	draw_rect(Rect2(base.position - Vector2(0, 14), base.size), MADEIRA.lightened(0.05))
	draw_rect(rack, MADEIRA.darkened(0.25))
	draw_rect(rack, CONTORNO, false, 1.0)
	draw_rect(Rect2(base.position - Vector2(0, 14), base.size), CONTORNO, false, 1.0)
	var meio := Vector2(0.0, base.position.y - 14.0 + base.size.y * 0.5)
	var fundo := PackedVector2Array([meio + Vector2(-20, 4), meio + Vector2(20, 4), meio + Vector2(14, -30), meio + Vector2(-14, -30)])
	draw_colored_polygon(fundo, Color("4a4c4a"))
	draw_colored_polygon(PackedVector2Array([meio + Vector2(-14, -30), meio + Vector2(14, -30), meio + Vector2(10, -36), meio + Vector2(-10, -36)]), Color("5e605e"))
	for k in 4:
		draw_line(meio + Vector2(-8, -24 + k * 5), meio + Vector2(8, -24 + k * 5), Color("2e302e"), 1.0)
	fundo.append(fundo[0])
	draw_polyline(fundo, CONTORNO, 1.0)
	draw_line(meio + Vector2(6, 4), meio + Vector2(12, 14), Color("1e1e1e"), 1.0)

func _caixa_de_costas_ou_de_lado(base: Rect2, cor: Color, altura: float) -> void:
	altura = clampf(altura, 10.0, 56.0)
	var cima := Rect2(base.position - Vector2(0.0, altura), base.size)
	var face := Rect2(Vector2(base.position.x, base.end.y - altura), Vector2(base.size.x, altura))
	draw_rect(Rect2(base.position.x + 3.0, -2.0, base.size.x, 4.0), SOMBRA)
	draw_rect(face, cor.darkened(0.28))
	draw_rect(cima, cor.lightened(0.08))
	draw_rect(cima.grow(-3.0), cor, false, 1.0)
	if olhando == "norte":
		for k in 2:
			var x := face.position.x + face.size.x * float(k + 1) / 3.0
			draw_line(Vector2(x, face.position.y + 2.0), Vector2(x, face.end.y - 2.0), cor.darkened(0.45), 1.0)
	else:
		draw_rect(Rect2(face.position.x, face.end.y - 4.0, face.size.x, 4.0), cor.darkened(0.45))
		var frente := cima.position.x + (cima.size.x - 2.0 if olhando == "leste" else 0.0)
		draw_rect(Rect2(frente, cima.position.y, 2.0, cima.size.y), cor.lightened(0.3))
	draw_rect(face, CONTORNO, false, 1.0)
	draw_rect(cima, CONTORNO, false, 1.0)

## A bancada da cozinha, sob medida e encostada na parede: tampo de granito
## com a cuba de inox (louca suja dentro) e o fogao de quatro bocas com a
## panela; a frente de armario so aparece quando ela olha para o sul.
func _bancada_cozinha() -> void:
	var base := _base()
	var altura := 20.0
	var cima := Rect2(base.position - Vector2(0.0, altura), base.size)
	var face := Rect2(Vector2(base.position.x, base.end.y - altura), Vector2(base.size.x, altura))
	draw_rect(Rect2(base.position.x + 3.0, -2.0, base.size.x, 4.0), SOMBRA)
	var armario := Color("cfc7b4")
	draw_rect(face, armario.darkened(0.12))
	if olhando == "sul":
		var portas := maxi(2, int(face.size.x / 22.0))
		for k in portas:
			var r := Rect2(face.position.x + 2.0 + k * (face.size.x - 4.0) / portas, face.position.y + 3.0,
				(face.size.x - 4.0) / portas - 2.0, face.size.y - 6.0)
			draw_rect(r, armario.darkened(0.04))
			draw_rect(r, armario.darkened(0.3), false, 1.0)
			draw_rect(Rect2(r.get_center() + Vector2(-2, -6), Vector2(4, 1)), Color("6a6a66"))
			if k == portas - 1 and variante % 2 == 0:
				# A porta que ficou aberta: o escuro de dentro.
				draw_rect(r.grow(-1.0), Color("2a241e"))
	draw_rect(Rect2(face.position.x, face.end.y - 3.0, face.size.x, 3.0), Color("3a332c"))
	draw_rect(cima, Color("7f7b74"))
	var semente := int(absf(base.position.x) * 3.0 + base.size.y * 7.0)
	for k in 30:
		var p := cima.position + Vector2(float((semente * (k + 3)) % 97) / 97.0, float((semente * (k + 11)) % 89) / 89.0) * cima.size
		draw_rect(Rect2(p, Vector2(1, 1)), Color("a29e96") if k % 2 else Color("5e5a54"))
	var deitada := cima.size.x >= cima.size.y
	var ao_longo := cima.size.x if deitada else cima.size.y
	var de_lado := cima.size.y if deitada else cima.size.x
	var onde := func(t: float) -> Vector2:
		return cima.position + (Vector2(ao_longo * t, de_lado * 0.5) if deitada else Vector2(de_lado * 0.5, ao_longo * t))
	# A cuba, com a louca.
	var cuba: Vector2 = onde.call(0.28)
	var tam_cuba := Vector2(24, 14) if deitada else Vector2(14, 24)
	draw_rect(Rect2(cuba - tam_cuba / 2.0, tam_cuba), Color("b7bcbf"))
	draw_rect(Rect2(cuba - tam_cuba / 2.0 + Vector2(2, 2), tam_cuba - Vector2(4, 4)), Color("8c9296"))
	draw_circle(cuba + Vector2(-3, 1), 3.0, Color("d8d4c8"))
	draw_circle(cuba + Vector2(3, -1), 3.0, Color("c9b38a"))
	draw_rect(Rect2(cuba - tam_cuba / 2.0, tam_cuba), CONTORNO, false, 1.0)
	# O fogao, com a panela esquecida.
	var fogao: Vector2 = onde.call(0.72)
	var tam_fogao := Vector2(26, 18) if deitada else Vector2(18, 26)
	draw_rect(Rect2(fogao - tam_fogao / 2.0, tam_fogao), Color("e3dfd4"))
	draw_rect(Rect2(fogao - tam_fogao / 2.0 + Vector2(2, 2), tam_fogao - Vector2(4, 4)), Color("2e2e2c"))
	for dx in [-1.0, 1.0]:
		for dy in [-1.0, 1.0]:
			var b := fogao + Vector2(dx * tam_fogao.x / 4.5, dy * tam_fogao.y / 4.5)
			draw_arc(b, 3.0, 0.0, TAU, 8, Color("6a6a66"), 1.0)
	draw_circle(fogao + Vector2(tam_fogao.x / 4.5, -tam_fogao.y / 4.5), 4.0, Color("4a4c4e"))
	draw_rect(Rect2(fogao - tam_fogao / 2.0, tam_fogao), CONTORNO, false, 1.0)
	draw_rect(cima, CONTORNO, false, 1.0)
	draw_rect(face, CONTORNO, false, 1.0)

## O box: o piso de azulejo pequeno, o ralo, o vidro e o chuveiro na parede.
func _box_chuveiro() -> void:
	var base := _base()
	draw_rect(base, Color("c9cfd0"))
	var x := base.position.x
	while x < base.end.x:
		draw_line(Vector2(x, base.position.y), Vector2(x, base.end.y), Color("9aa2a4"), 1.0)
		x += 6.0
	var y := base.position.y
	while y < base.end.y:
		draw_line(Vector2(base.position.x, y), Vector2(base.end.x, y), Color("9aa2a4"), 1.0)
		y += 6.0
	draw_circle(base.get_center(), 3.0, Color("5a6266"))
	draw_circle(base.get_center() + Vector2(6, -8), 6.0, Color(0.2, 0.1, 0.05, 0.25))
	# O chuveiro na parede de tras e o cano.
	draw_line(Vector2(0, base.position.y - 26.0), Vector2(0, base.position.y - 6.0), Color("8a8e90"), 2.0)
	draw_circle(Vector2(0, base.position.y - 6.0), 4.0, Color("b0b4b6"))
	# O vidro da frente, de pe: um quadro com reflexo.
	var vidro := Rect2(base.position.x, base.end.y - 46.0, base.size.x, 46.0)
	draw_rect(vidro, Color(0.75, 0.88, 0.92, 0.18))
	draw_line(vidro.position + Vector2(6, 40), vidro.position + Vector2(20, 6), Color(1, 1, 1, 0.3), 2.0)
	draw_rect(vidro, Color("9aa0a2"), false, 1.0)
	draw_rect(base, CONTORNO, false, 1.0)

func _vaso_sanitario() -> void:
	var base := _base()
	var branco := Color("e6e3da")
	draw_rect(Rect2(base.position.x + 1, base.position.y - 12, base.size.x - 2, 10), branco.darkened(0.06))
	draw_rect(Rect2(base.position.x + 1, base.position.y - 16, base.size.x - 2, 5), branco)
	draw_rect(Rect2(base.position.x + 1, base.position.y - 16, base.size.x - 2, 14), CONTORNO, false, 1.0)
	_elipse(Vector2(0, base.position.y + 10), Vector2(8, 9), branco)
	_elipse(Vector2(0, base.position.y + 11), Vector2(5, 6), Color("8fa3a8"))
	draw_rect(Rect2(-4, -6, 8, 6), branco.darkened(0.15))

func _pia_banheiro() -> void:
	var base := _base()
	# O espelho na parede, por cima da pia.
	var espelho := Rect2(-9, base.position.y - 40.0, 18, 16)
	draw_rect(espelho, Color("7f97a0"))
	draw_line(espelho.position + Vector2(3, 13), espelho.position + Vector2(12, 3), Color(1, 1, 1, 0.35), 1.0)
	draw_line(espelho.position + Vector2(10, 2), espelho.position + Vector2(16, 12), Color("2a2a2a"), 1.0)
	draw_rect(espelho, CONTORNO, false, 1.0)
	draw_rect(Rect2(-3, -14, 6, 14), Color("d8d4ca"))
	draw_rect(Rect2(-3, -14, 6, 14), CONTORNO, false, 1.0)
	_elipse(Vector2(0, -16), Vector2(11, 6), Color("e6e3da"))
	_elipse(Vector2(0, -16), Vector2(7, 3), Color("a8b4b8"))

func _criado_mudo() -> void:
	var base := _base()
	_caixa(base, 16.0, MADEIRA.lightened(0.08), MADEIRA)
	draw_rect(Rect2(base.position.x + 3, base.end.y - 11, base.size.x - 6, 6), MADEIRA.darkened(0.2), false, 1.0)
	# O abajur, de cupula torta.
	draw_line(Vector2(-4, base.position.y - 14), Vector2(-4, base.position.y - 24), Color("3a3a38"), 1.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-10, base.position.y - 24), Vector2(2, base.position.y - 26),
		Vector2(0, base.position.y - 34), Vector2(-8, base.position.y - 33)]), Color("c9b98a"))

## O guarda-roupa de MDF branco, tres portas e o espelho do meio: alto, de
## frente, encostado na parede norte do quarto.
func _guarda_roupa() -> void:
	var base := _base()
	var altura := 64.0
	var cima := Rect2(base.position - Vector2(0.0, altura), base.size)
	var face := Rect2(Vector2(base.position.x, base.end.y - altura), Vector2(base.size.x, altura))
	draw_rect(Rect2(base.position.x + 3.0, -2.0, base.size.x, 4.0), SOMBRA)
	var mdf := Color("d6d0c2")
	draw_rect(face, mdf.darkened(0.08))
	var terco := face.size.x / 3.0
	for k in 3:
		var r := Rect2(face.position.x + k * terco + 1.0, face.position.y + 2.0, terco - 2.0, face.size.y - 6.0)
		draw_rect(r, Color("8fa0a6") if k == 1 else mdf)
		if k == 1:
			draw_line(r.position + Vector2(3, r.size.y - 6), r.position + Vector2(r.size.x - 4, 8), Color(1, 1, 1, 0.3), 2.0)
		draw_rect(r, mdf.darkened(0.3), false, 1.0)
		draw_rect(Rect2(r.position.x + (r.size.x - 3.0 if k == 0 else 1.0), r.get_center().y - 4.0, 2, 8), Color("6a6a66"))
	if variante % 2 == 0:
		# Uma porta aberta e a roupa caindo.
		var aberta := Rect2(face.position.x + 1.0, face.position.y + 2.0, terco - 2.0, face.size.y - 6.0)
		draw_rect(aberta, Color("2a241e"))
		draw_rect(Rect2(aberta.position.x + 3, aberta.position.y + 6, 8, 20), Color("6a7a9a"))
		draw_rect(Rect2(aberta.position.x + 12, aberta.position.y + 8, 7, 16), Color("9a5a4a"))
	draw_rect(cima, mdf.lightened(0.05))
	draw_rect(face, CONTORNO, false, 1.0)
	draw_rect(cima, CONTORNO, false, 1.0)

func _tapete() -> void:
	var base := _base()
	var cores := [Color("7a4a3a"), Color("4a5a6a"), Color("6a6a4a")]
	var cor: Color = cores[variante % cores.size()]
	draw_rect(base, cor)
	draw_rect(base.grow(-4.0), cor.lightened(0.15), false, 2.0)
	draw_rect(base.grow(-8.0), cor.darkened(0.15), false, 1.0)
	for k in 3:
		draw_circle(base.get_center() + Vector2(-10 + k * 10, 0), 3.0, cor.lightened(0.25))
	draw_circle(base.get_center() + Vector2(8, 4), 6.0, Color(0.15, 0.1, 0.06, 0.25))
	draw_rect(base, CONTORNO, false, 1.0)

func _roupas() -> void:
	var cores := [Color("6a7a9a"), Color("9a5a4a"), Color("d8d4c8"), Color("4a5a3a")]
	for k in 4:
		var p := Vector2(-14 + k * 9, -4 - (k % 2) * 6)
		var cor: Color = cores[(k + variante) % cores.size()]
		draw_colored_polygon(PackedVector2Array([p, p + Vector2(10, -2), p + Vector2(12, 6), p + Vector2(1, 8)]), cor)
		draw_polyline(PackedVector2Array([p, p + Vector2(10, -2), p + Vector2(12, 6), p + Vector2(1, 8), p]), CONTORNO, 1.0)

func _colchao() -> void:
	var base := _base()
	var r := Rect2(base.position - Vector2(0, 6), base.size)
	draw_rect(Rect2(r.position.x, r.end.y, r.size.x, 6), Color("8a8270"))
	draw_rect(r, Color("b8b09a"))
	var y := r.position.y + 4.0
	while y < r.end.y:
		draw_line(Vector2(r.position.x + 2, y), Vector2(r.end.x - 2, y), Color("a39b84"), 1.0)
		y += 8.0
	draw_circle(r.get_center() + Vector2(-6, 8), 9.0, Color(0.35, 0.25, 0.12, 0.35))
	# O cobertor embolado.
	draw_colored_polygon(PackedVector2Array([r.position + Vector2(4, r.size.y * 0.45), r.position + Vector2(r.size.x - 2, r.size.y * 0.38),
		r.end - Vector2(6, 10), Vector2(r.position.x + 8, r.end.y - 4)]), Color("5a6a4a"))
	draw_rect(r, CONTORNO, false, 1.0)

## A grade da cela: barras de pe ao longo da pegada, com a porta aberta no
## meio (variante 1) para ninguem ficar preso sem querer.
func _grade_cela() -> void:
	var base := _base()
	var altura := 52.0
	var ao_longo_x := base.size.x >= base.size.y
	var comprimento := base.size.x if ao_longo_x else base.size.y
	var t := 0.0
	while t <= comprimento:
		var porta := variante % 2 == 1 and absf(t - comprimento / 2.0) < 16.0
		if not porta:
			var p := base.position + (Vector2(t, base.size.y) if ao_longo_x else Vector2(base.size.x / 2.0, t))
			draw_line(p, p - Vector2(0, altura), Color("3a3c3e"), 2.0)
		t += 6.0
	var a := base.position + (Vector2(0, base.size.y) if ao_longo_x else Vector2(base.size.x / 2.0, 0))
	var b := a + (Vector2(comprimento, 0) if ao_longo_x else Vector2(0, comprimento))
	for h in [altura, altura * 0.5, 2.0]:
		draw_line(a - Vector2(0, h), b - Vector2(0, h), Color("4a4c4e"), 2.0)

func _cadeiras_espera() -> void:
	var base := _base()
	if olhando == "norte":
		# De costas, viradas para as mesas: o assento em cima e o encosto
		# embaixo, de costas para a camera.
		draw_rect(Rect2(base.position.x, -4, base.size.x, 3), Color("5a5c5e"))
		for k in 3:
			var x := base.position.x + 2.0 + k * (base.size.x - 4.0) / 3.0
			var w := (base.size.x - 4.0) / 3.0 - 2.0
			draw_rect(Rect2(x, -26, w, 10), Color("3f6a8f"))
			draw_rect(Rect2(x, -18, w, 14), Color("2f4f6a"))
			draw_line(Vector2(x + 2, -15), Vector2(x + w - 2, -15), Color("25405a"), 1.0)
			draw_rect(Rect2(x, -26, w, 22), CONTORNO, false, 1.0)
		return
	draw_rect(Rect2(base.position.x, -4, base.size.x, 3), Color("5a5c5e"))
	for k in 3:
		var x := base.position.x + 2.0 + k * (base.size.x - 4.0) / 3.0
		var w := (base.size.x - 4.0) / 3.0 - 2.0
		draw_rect(Rect2(x, -18, w, 10), Color("3f6a8f"))
		draw_rect(Rect2(x, -30, w, 12), Color("355a7a"))
		draw_rect(Rect2(x, -30, w, 22), CONTORNO, false, 1.0)

func _papeis() -> void:
	for k in 7:
		var p := Vector2(-20 + (k * 13) % 40, -6 - (k * 7) % 14)
		var dir := Vector2(cos(k * 1.7), sin(k * 1.7))
		var lado := Vector2(-dir.y, dir.x)
		var folha := PackedVector2Array([p, p + dir * 9.0, p + dir * 9.0 + lado * 7.0, p + lado * 7.0])
		draw_colored_polygon(folha, Color(0.88, 0.86, 0.8, 0.95))
		draw_line(p + lado * 2.0, p + dir * 7.0 + lado * 2.0, Color(0.3, 0.3, 0.35, 0.6), 1.0)

## O bebedouro de galao: o corpo branco e o galao azul, meio vazio.
func _bebedouro() -> void:
	var base := _base()
	_caixa(base, 26.0, Color("d8d4ca"), Color("c2beb4"))
	draw_rect(Rect2(base.position.x + 2, base.end.y - 18, 4, 3), Color("3e6fa0"))
	draw_rect(Rect2(base.end.x - 6, base.end.y - 18, 4, 3), Color("b8473c"))
	var galao := Rect2(base.position.x + 1, base.position.y - 46, base.size.x - 2, 20)
	draw_rect(galao, Color(0.55, 0.72, 0.85, 0.85))
	draw_rect(Rect2(galao.position.x, galao.position.y, galao.size.x, 8), Color(0.75, 0.85, 0.9, 0.6))
	draw_rect(galao, CONTORNO, false, 1.0)

func _fogareiro() -> void:
	_sombra_redonda(9.0)
	draw_rect(Rect2(-8, -10, 16, 10), Color("4a4c4e"))
	draw_arc(Vector2(0, -12), 6.0, 0.0, TAU, 10, Color("8a8c8e"), 2.0)
	draw_rect(Rect2(10, -14, 8, 14), Color("3e6fa0"))
	draw_rect(Rect2(-8, -10, 16, 10), CONTORNO, false, 1.0)

func _latas() -> void:
	for k in 5:
		var p := Vector2(-12 + k * 6, -2 - (k % 2) * 5)
		draw_rect(Rect2(p - Vector2(2, 5), Vector2(5, 6)), [Color("a83a32"), Color("c9a032"), Color("8a8c8e")][k % 3] as Color)
		draw_rect(Rect2(p - Vector2(2, 5), Vector2(5, 6)), CONTORNO, false, 1.0)

# --- os lugares das missoes (30/11/2026) -----------------------------------------
#
# A campanha manda o jogador a cinco lugares fora da regiao do tutorial, e cada
# um ganhou o enfeite que o faz se reconhecer de perto (os de longe estao no
# telhado: rua/telhado.gd): a banca do vendedor de melancia, a placa em poste
# da entrada, o altar da igreja, as garrafas do bar.

## Uma melancia inteira: a casca rajada, com o brilho de um lado.
##
## **As da rua estao podres** (02/12/2026). O Joao, jogando: "nao fez muito
## sentido a parte de pegar a melancia, cheio de melancia na rua, por que eu
## peguei uma la dentro na caixa?". As da banca e as que rolaram dela ficaram
## dias no sol: casca parda e murcha, rachada, com a polpa escura aparecendo e
## mosca em volta. **A inteira e verde so existe no caixote** (a variante 2 de
## `_melancias`, que e a do deposito), e e por isso que e la que se pega.
func _melancia(c: Vector2, raios := Vector2(9.0, 7.0), podre := false) -> void:
	if podre:
		_melancia_podre(c, raios)
		return
	_elipse(c, raios, Color("2f5634"))
	for k in 3:
		var x := c.x - raios.x * 0.5 + raios.x * 0.5 * float(k)
		draw_line(Vector2(x, c.y - raios.y * 0.72), Vector2(x + 1.0, c.y + raios.y * 0.72), Color("56784a"), 1.0)
	draw_line(c + Vector2(-raios.x * 0.5, -raios.y * 0.45), c + Vector2(-raios.x * 0.1, -raios.y * 0.62), Color(0.8, 0.9, 0.75, 0.45), 1.0)

## A melancia que apodreceu: mais baixa (murchou), parda, com manchas, uma
## rachadura de polpa escura e duas moscas. O que muda de uma para a outra sai
## da posicao dela, para a fileira da banca nao ser um carimbo.
func _melancia_podre(c: Vector2, raios: Vector2) -> void:
	var qual := absi(int(c.x * 3.0 + c.y * 7.0))
	var murcha := Vector2(raios.x, raios.y * 0.88)
	c.y += raios.y * 0.12
	_elipse(c, murcha, Color("4d4a2c"))
	# As manchas escuras do podre.
	_elipse(c + Vector2(murcha.x * (0.35 if qual % 2 == 0 else -0.3), murcha.y * 0.15), murcha * 0.42, Color("332d1b"), false)
	_elipse(c + Vector2(-murcha.x * 0.25, -murcha.y * 0.3), murcha * 0.25, Color("5f5a38"), false)
	# A rachadura, em ziguezague, com a polpa passada dentro.
	var de := c + Vector2(-murcha.x * 0.45, -murcha.y * 0.55)
	var pontos := PackedVector2Array([de])
	for k in 4:
		de += Vector2(murcha.x * 0.22, murcha.y * (0.42 if (k + qual) % 2 == 0 else 0.12))
		pontos.append(de)
	draw_polyline(pontos, Color("5a231c"), 2.0)
	draw_polyline(pontos, Color("1e1512"), 1.0)
	# As moscas.
	draw_rect(Rect2(c + Vector2(murcha.x * 0.7, -murcha.y - 3.0 - float(qual % 3)), Vector2(1, 1)), Color("15110d"))
	draw_rect(Rect2(c + Vector2(-murcha.x * 0.2, -murcha.y - 5.0 + float(qual % 2)), Vector2(1, 1)), Color("15110d"))

## A melancia partida: a meia-lua vermelha com a casca e as sementes. Podre, a
## polpa escureceu e a casca amarelou.
func _melancia_aberta(c: Vector2, raio := 9.0, podre := false) -> void:
	var casca := PackedVector2Array()
	var polpa := PackedVector2Array()
	for k in 9:
		var a := PI * float(k) / 8.0
		casca.append(c + Vector2(cos(a) * raio, sin(a) * raio * 0.8))
		polpa.append(c + Vector2(cos(a) * (raio - 2.0), sin(a) * (raio - 2.0) * 0.8))
	draw_colored_polygon(casca, Color("a8a070") if podre else Color("c9c79a"))
	draw_colored_polygon(polpa, Color("5e2a22") if podre else Color("a04038"))
	if podre:
		_elipse(c + Vector2(-raio * 0.2, raio * 0.3), Vector2(raio * 0.35, raio * 0.2), Color("33201a"), false)
	for k in 4:
		draw_rect(Rect2(c + Vector2(-5.0 + float(k) * 3.2, 1.5 + float(k % 2) * 1.5), Vector2(1, 1)), Color("1e1512"))
	casca.append(casca[0])
	draw_polyline(casca, CONTORNO, 1.0)
	draw_line(c + Vector2(-raio, 0.0), c + Vector2(raio, 0.0), Color("4d4a2c") if podre else Color("2f5634"), 1.0)
	if podre:
		draw_rect(Rect2(c + Vector2(raio * 0.4, -3.0), Vector2(1, 1)), Color("15110d"))

## A banca do vendedor de melancia: o tabuleiro de tabua com as melancias
## empilhadas, os paus e a lona listrada por cima. E o marco do lugar mais
## longe da campanha - tem que se ver de longe que e ali.
func _banca_melancia() -> void:
	var base := Rect2(-59, -34, 118, 34)
	var altura := 18.0
	draw_rect(Rect2(base.position.x + 5.0, -3.0, base.size.x, 7.0), SOMBRA)
	# Os paus de tras, atras do tabuleiro.
	for x in [-56.0, 53.0]:
		draw_rect(Rect2(x, -104.0, 3.0, 54.0), MADEIRA.darkened(0.25))
	_caixa(base, altura, MADEIRA.lightened(0.08), MADEIRA.darkened(0.12))
	# As tabuas do tampo e da frente.
	for k in 5:
		var x := base.position.x + float(k + 1) * base.size.x / 6.0
		draw_line(Vector2(x, base.position.y - altura), Vector2(x, base.end.y - altura), MADEIRA.darkened(0.2), 1.0)
		draw_line(Vector2(x, base.end.y - altura), Vector2(x, base.end.y), MADEIRA.darkened(0.3), 1.0)
	# O preco pintado na frente, a cal.
	var fonte := ThemeDB.fallback_font
	draw_set_transform(Vector2(-22.0, -5.0 + PE), 0.0, Vector2(0.4, 0.4))
	draw_string(fonte, Vector2.ZERO, "R$ 5 CADA", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.9, 0.88, 0.8, 0.8))
	draw_set_transform(Vector2(0.0, PE))
	# As melancias: a fileira de tras, a da frente, e uma partida para mostrar.
	# Podres: a banca ficou dias no sol (ver _melancia).
	for k in 5:
		_melancia(Vector2(-44.0 + float(k) * 21.0, -44.0), Vector2(10.0, 8.0), true)
	for k in 4:
		_melancia(Vector2(-34.0 + float(k) * 21.0, -31.0), Vector2(10.0, 8.0), true)
	_melancia(Vector2(-23.0, -53.0), Vector2(9.0, 7.0), true)
	_melancia(Vector2(19.0, -53.0), Vector2(9.0, 7.0), true)
	_melancia_aberta(Vector2(46.0, -30.0), 9.0, true)
	# Os paus da frente e a lona: verde e branca, desbotada, com um rasgo.
	for x in [-59.0, 56.0]:
		draw_rect(Rect2(x, -98.0, 3.0, 64.0 - altura), MADEIRA.darkened(0.1))
		draw_rect(Rect2(x, -98.0, 3.0, 64.0 - altura), CONTORNO, false, 1.0)
	var lona := Rect2(-66, -112, 132, 22)
	var listras := [Color("4f7a52"), Color("d8d2bf")]
	var x_da_listra := lona.position.x
	var k_da_listra := 0
	while x_da_listra < lona.end.x:
		var cor: Color = listras[k_da_listra % 2]
		var largura := minf(12.0, lona.end.x - x_da_listra)
		draw_rect(Rect2(x_da_listra, lona.position.y, largura, lona.size.y), cor)
		draw_circle(Vector2(x_da_listra + largura / 2.0, lona.end.y), 6.0, cor.darkened(0.12))
		x_da_listra += 12.0
		k_da_listra += 1
	draw_rect(Rect2(lona.position.x, lona.position.y, lona.size.x, 5.0), Color(0, 0, 0, 0.16))
	draw_colored_polygon(PackedVector2Array([Vector2(20, -112), Vector2(31, -112), Vector2(24, -98)]), Color(0.1, 0.08, 0.06, 0.55))
	draw_rect(lona, CONTORNO, false, 1.0)

## As melancias soltas no chao, ao lado da banca: as que rolaram, uma partida
## e, em algumas, o caixote de feira. As soltas estao podres; as do caixote
## (variante 2, a do deposito) sao as unicas inteiras (ver _melancia).
func _melancias() -> void:
	_sombra_redonda(20.0)
	if variante % 3 == 2:
		var caixote := Rect2(-16, -14, 32, 14)
		draw_rect(caixote, MADEIRA.darkened(0.1))
		for k in 3:
			draw_line(Vector2(caixote.position.x, caixote.position.y + 3.0 + float(k) * 4.0), Vector2(caixote.end.x, caixote.position.y + 3.0 + float(k) * 4.0), MADEIRA.darkened(0.35), 1.0)
		draw_rect(caixote, CONTORNO, false, 1.0)
		_melancia(Vector2(-6.0, -18.0))
		_melancia(Vector2(8.0, -17.0))
		return
	_melancia(Vector2(-12.0, -6.0), Vector2(9.0, 7.0), true)
	_melancia(Vector2(6.0, -9.0), Vector2(9.0, 7.0), true)
	if variante % 2 == 0:
		_melancia(Vector2(-2.0, -17.0), Vector2(9.0, 7.0), true)
		_melancia_aberta(Vector2(22.0, -5.0), 8.0, true)
	else:
		_melancia_aberta(Vector2(-26.0, -3.0), 8.0, true)
		# A polpa esmagada no chao.
		_elipse(Vector2(20.0, -1.0), Vector2(8.0, 3.0), Color(0.55, 0.2, 0.18, 0.55), false)

## A placa em poste, na calcada: a variante diz qual (PLACAS). E o que marca a
## entrada de quem chega pelo lado em que a fachada nao aparece.
const PLACAS := [
	{ "texto": "MELANCIA", "fundo": Color("d8d2bf"), "letra": Color("3f6a44"), "seta": true },
	{ "texto": "EMERGÊNCIA", "fundo": Color("d9d4c6"), "letra": Color("8f3a34"), "seta": false },
	{ "texto": "FARMÁCIA", "fundo": Color("d9d4c6"), "letra": Color("3f6a4a"), "seta": false },
	{ "texto": "BAR DO ZÉ", "fundo": Color("c9b262"), "letra": Color("7a2c26"), "seta": false },
]

func _placa() -> void:
	var qual: Dictionary = PLACAS[variante % PLACAS.size()]
	var fonte := ThemeDB.fallback_font
	var corpo := 20
	var escala := 0.5
	var texto: String = qual["texto"]
	var largura := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x * escala + 12.0
	var chapa := Rect2(-largura / 2.0, -66.0, largura, 18.0)
	_elipse(Vector2(4, 1), Vector2(10, 3), SOMBRA, false)
	for x in [-largura * 0.3, largura * 0.3]:
		draw_rect(Rect2(x - 1.5, -50.0, 3.0, 50.0), FERRO)
	draw_rect(chapa, qual["fundo"])
	draw_line(Vector2(chapa.position.x + 6.0, chapa.end.y), Vector2(chapa.position.x + 7.0, chapa.end.y + 8.0), Color(0.42, 0.25, 0.14, 0.5), 2.0)
	draw_rect(chapa, CONTORNO, false, 1.0)
	draw_set_transform(Vector2(chapa.position.x + 6.0, chapa.end.y - 5.0 + PE), 0.0, Vector2.ONE * escala)
	draw_string(fonte, Vector2.ZERO, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, corpo, qual["letra"])
	draw_set_transform(Vector2(0.0, PE))
	if qual["seta"]:
		# A seta embaixo da chapa, para o lado que o enfeite olha.
		var para := -1.0 if olhando == "oeste" else 1.0
		var seta := Rect2(-14.0, -44.0, 28.0, 9.0)
		draw_rect(seta, qual["fundo"])
		draw_rect(seta, CONTORNO, false, 1.0)
		draw_line(Vector2(-8.0 * para, -39.5), Vector2(8.0 * para, -39.5), qual["letra"], 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(11.0 * para, -39.5), Vector2(5.0 * para, -43.0), Vector2(5.0 * para, -36.0)]), qual["letra"])

## O altar da igreja, encostado na parede do fundo: o estrado de dois degraus,
## o tapete, a mesa com a toalha, os castiçais e a cruz na parede. E para onde
## os fieis da missao da agua benta estao virados.
func _altar() -> void:
	# O estrado e o tapete ficam no chao, maiores que a pegada da mesa.
	var estrado := Rect2(-128, -58, 256, 82)
	draw_rect(estrado, Color("6a655c"))
	draw_rect(estrado, CONTORNO, false, 1.0)
	var degrau := Rect2(-112, -54, 224, 66)
	draw_rect(degrau, Color("7a746a"))
	draw_rect(degrau, Color(0.07, 0.06, 0.05, 0.5), false, 1.0)
	var tapete := Rect2(-34, -4, 68, 28)
	draw_rect(tapete, Color("5e2a28"))
	draw_rect(tapete.grow(-3.0), Color("8a743e"), false, 1.0)
	# A cruz na parede, por tras da mesa.
	var haste := Rect2(-5, -106, 10, 52)
	var travessa := Rect2(-20, -94, 40, 8)
	draw_rect(haste.grow(1.0), CONTORNO)
	draw_rect(travessa.grow(1.0), CONTORNO)
	draw_rect(haste, MADEIRA.darkened(0.3))
	draw_rect(travessa, MADEIRA.darkened(0.3))
	draw_line(Vector2(-3, -105), Vector2(-3, -56), MADEIRA.darkened(0.05), 1.0)
	# A mesa, com a toalha branca encardida caindo na frente.
	var base := Rect2(-75, -36, 150, 36)
	var altura := 22.0
	_caixa(base, altura, Color("cfcabb"), Color("b9b3a3"))
	draw_rect(Rect2(base.position.x, base.end.y - altura, base.size.x, 4.0), Color("8a743e"))
	draw_rect(Rect2(-30, base.end.y - altura + 4.0, 60, altura - 4.0), Color("d8d3c5"))
	draw_rect(Rect2(-3, base.end.y - altura + 7.0, 6, 12), Color("6e2e2a"))
	draw_rect(Rect2(-8, base.end.y - altura + 10.0, 16, 4), Color("6e2e2a"))
	# Os castiçais, dois de cada lado, e o livro aberto no meio.
	for x in [-62.0, -46.0, 46.0, 62.0]:
		draw_rect(Rect2(x - 2.0, -62.0, 4.0, 3.0), Color("8a743e"))
		draw_rect(Rect2(x - 1.0, -74.0, 2.0, 12.0), Color("8a743e"))
		draw_rect(Rect2(x - 1.5, -82.0, 3.0, 8.0), Color("d8d2bf"))
		draw_rect(Rect2(x - 1.5, -82.0, 3.0, 8.0), CONTORNO, false, 1.0)
	draw_rect(Rect2(-13, -52, 26, 10), Color("ddd8ca"))
	draw_line(Vector2(0, -52), Vector2(0, -42), Color("8a8478"), 1.0)
	draw_rect(Rect2(-13, -52, 26, 10), CONTORNO, false, 1.0)

## As garrafas largadas no chao do bar: em pe, deitadas, e os cacos.
func _garrafas() -> void:
	var vidros := [Color("4a6a44"), Color("6a4a2a"), Color("5a6e72")]
	for k in 4:
		var p := Vector2(-14.0 + float(k) * 9.0 + float((variante + k) % 3), -1.0 - float((k + variante) % 2) * 5.0)
		var cor: Color = vidros[(k + variante) % vidros.size()]
		if (k + variante) % 3 == 0:
			# Deitada.
			draw_rect(Rect2(p + Vector2(-5, -3), Vector2(9, 4)), cor)
			draw_rect(Rect2(p + Vector2(4, -2), Vector2(4, 2)), cor.darkened(0.15))
			draw_rect(Rect2(p + Vector2(-5, -3), Vector2(9, 4)), CONTORNO, false, 1.0)
		else:
			draw_rect(Rect2(p + Vector2(-2, -9), Vector2(4, 9)), cor)
			draw_rect(Rect2(p + Vector2(-1, -14), Vector2(2, 5)), cor.darkened(0.1))
			draw_rect(Rect2(p + Vector2(-2, -6), Vector2(4, 3)), Color("c9c2a8"))
			draw_rect(Rect2(p + Vector2(-2, -9), Vector2(4, 9)), CONTORNO, false, 1.0)
	for k in 3:
		draw_rect(Rect2(Vector2(10.0 + float(k) * 4.0, 2.0 - float(k % 2) * 3.0), Vector2(2, 1)), Color(0.6, 0.75, 0.6, 0.7))

# --- os lugares das missoes por dentro (01/12/2026) -------------------------------
#
# Joao, jogando: "o interno da farmacia e so um galpao gigante sem nada". A
# Farmacia, o Hospital, o Bar do Ze e a Igreja ganharam mobilia escrita a mao
# (rua/arquitetura.gd), e estes sao os enfeites dela - por regra, na mesma
# vista dos outros (o tampo em cima, a frente embaixo), nenhum girado. Cada
# lugar tem o objeto que diz que lugar e: a gondola e a balanca da farmacia, o
# leito do hospital, a sinuca do bar, o banco da igreja.

## Um numero estavel por enfeite (a posicao dele no mundo e a variante), para
## o que e sorteado no desenho nao mudar de um quadro para o outro.
func _semente() -> int:
	return int(absf(position.x) * 3.0 + absf(position.y) * 7.0) + variante * 131

## O tampo e a frente de uma caixa de `altura` sobre a `base`.
func _tampo(base: Rect2, altura: float) -> Rect2:
	return Rect2(base.position - Vector2(0.0, altura), base.size)

func _frente(base: Rect2, altura: float) -> Rect2:
	return Rect2(Vector2(base.position.x, base.end.y - altura), Vector2(base.size.x, altura))

## A gondola: a estante baixa de aco que fica no meio da loja, com o pouco que
## o saque deixou. Sob medida. Deitada (leste-oeste) mostra a face com as
## tabuas; de pe (norte-sul), o tampo comprido e a ponta.
func _gondola() -> void:
	var base := _base()
	var altura := 24.0
	var aco := Color("7d8386")
	var cima := _tampo(base, altura)
	var face := _frente(base, altura)
	var s := _semente()
	var cores := [Color("8e4438"), Color("44597a"), Color("556e4c"), Color("b08a3e"), Color("d6d2c4")]
	draw_rect(Rect2(base.position.x + 3.0, -2.0, base.size.x, 5.0), SOMBRA)
	draw_rect(face, Color("2b2f33"))
	if base.size.x >= base.size.y:
		# As duas tabuas e o rodape, e a mercadoria que sobrou em cada uma.
		for linha in 3:
			var chao := face.end.y - 2.0 if linha == 2 else face.position.y + 7.0 + float(linha) * 7.0
			if linha < 2:
				draw_line(Vector2(face.position.x, chao), Vector2(face.end.x, chao), aco, 1.0)
			var x := face.position.x + 4.0
			var k := 0
			while x < face.end.x - 8.0:
				var h := absi(s * (linha * 7 + 3) + k * 37 + k * k * 11) % 100
				if h < 48:
					x += 7.0 + float(h % 10)
				else:
					var largo := 3.0 + float(h % 4)
					var alto := 4.0 + float(h % 3)
					draw_rect(Rect2(x, chao - alto, largo, alto), cores[h % cores.size()])
					x += largo + 1.0
				k += 1
		draw_rect(Rect2(face.position.x, face.end.y - 2.0, face.size.x, 2.0), aco.darkened(0.45))
		var vaos := maxf(1.0, roundf(face.size.x / 60.0))
		for k in int(vaos) + 1:
			var x_do_montante := face.position.x + (face.size.x - 2.0) * float(k) / vaos
			draw_rect(Rect2(x_do_montante, face.position.y, 2.0, face.size.y), aco.darkened(0.2))
	else:
		# A ponta: a chapa lisa com a etiqueta de preco.
		draw_rect(face, aco.darkened(0.25))
		draw_rect(Rect2(face.get_center() + Vector2(-5.0, -3.0), Vector2(10.0, 6.0)), Color("d8d2bf"))
	draw_rect(cima, aco)
	draw_rect(Rect2(cima.position, Vector2(cima.size.x, 2.0)), aco.lightened(0.18))
	if base.size.x >= base.size.y:
		draw_line(Vector2(cima.position.x, cima.get_center().y), Vector2(cima.end.x, cima.get_center().y), aco.darkened(0.25), 1.0)
	else:
		draw_line(Vector2(cima.get_center().x, cima.position.y), Vector2(cima.get_center().x, cima.end.y), aco.darkened(0.25), 1.0)
		# De pe, a mercadoria aparece de cima, dos dois lados da espinha.
		var y := cima.position.y + 5.0
		var k := 0
		while y < cima.end.y - 6.0:
			var h := absi(s * 5 + k * 41 + k * k * 7) % 100
			if h >= 50:
				var lado := -1.0 if h % 2 == 0 else 1.0
				draw_rect(Rect2(cima.get_center().x + lado * cima.size.x * 0.25 - 3.0, y, 6.0, 4.0 + float(h % 3)), cores[h % cores.size()])
			y += 8.0
			k += 1
	draw_rect(face, CONTORNO, false, 1.0)
	draw_rect(cima, CONTORNO, false, 1.0)

## A registradora, o monitor de tubo e os copos: o que fica em cima de um
## balcao. `c` e onde o objeto pousa no tampo.
func _registradora(c: Vector2) -> void:
	var corpo := Rect2(c + Vector2(-8.0, -13.0), Vector2(16.0, 11.0))
	draw_rect(corpo, Color("3a3c3e"))
	draw_rect(Rect2(corpo.position + Vector2(2.0, 2.0), Vector2(7.0, 3.0)), Color("6f9a6a"))
	for k in 6:
		draw_rect(Rect2(corpo.position + Vector2(2.0 + float(k % 3) * 3.0, 6.0 + float(k / 3) * 2.0), Vector2(2.0, 1.0)), Color("a8aaa6"))
	draw_rect(Rect2(corpo.position.x - 1.0, corpo.end.y, corpo.size.x + 2.0, 3.0), Color("2a2c2e"))
	draw_rect(corpo, CONTORNO, false, 1.0)

func _monitor(c: Vector2) -> void:
	var corpo := Rect2(c + Vector2(-8.0, -16.0), Vector2(16.0, 13.0))
	draw_rect(corpo, Color("c9c2ac"))
	draw_rect(corpo.grow(-2.0), Color("26302c"))
	draw_line(corpo.position + Vector2(4.0, 9.0), corpo.position + Vector2(9.0, 4.0), Color(0.6, 0.9, 0.7, 0.35), 1.0)
	draw_rect(Rect2(c + Vector2(-4.0, -3.0), Vector2(8.0, 2.0)), Color("a39c88"))
	draw_rect(corpo, CONTORNO, false, 1.0)

func _copos(c: Vector2, quantos: int) -> void:
	for k in quantos:
		var p := c + Vector2(-8.0 + float(k) * 6.0, -float((k * 3) % 4))
		if k % 3 == 1:
			draw_rect(Rect2(p + Vector2(-1.5, -11.0), Vector2(3.0, 9.0)), Color("6a4a2a"))
			draw_rect(Rect2(p + Vector2(-0.5, -14.0), Vector2(1.0, 3.0)), Color("6a4a2a"))
		else:
			draw_rect(Rect2(p + Vector2(-2.0, -6.0), Vector2(4.0, 5.0)), Color(0.8, 0.88, 0.9, 0.75))
			draw_rect(Rect2(p + Vector2(-2.0, -6.0), Vector2(4.0, 5.0)), Color(0.2, 0.25, 0.28, 0.7), false, 1.0)

## O balcao de loja, sob medida. A variante diz de onde: 0 a farmacia (tampo
## claro, vitrine de vidro e a registradora), 1 a recepcao do hospital
## (formica, o monitor e a papelada), 2 o bar (madeira, copos e garrafas).
## De 3 em diante repete, com o que fica em cima em outro lugar. De pe
## (norte-sul) aparece o tampo comprido e a ponta.
func _balcao_loja() -> void:
	var base := _base()
	var altura := 22.0
	var qual := variante % 3
	var tampo: Color = [Color("d6cdb4"), Color("b3ac9a"), Color("7a5636")][qual]
	var frente: Color = [Color("5f8468"), Color("76828b"), Color("5a3e28")][qual]
	_caixa(base, altura, tampo, frente)
	var cima := _tampo(base, altura)
	var face := _frente(base, altura)
	var deitado := base.size.x >= base.size.y
	if deitado:
		if qual == 0:
			# A vitrine: o vidro, a prateleira de dentro e duas caixinhas esquecidas.
			var vidro := Rect2(face.position.x + 5.0, face.position.y + 4.0, face.size.x * 0.6, face.size.y - 9.0)
			draw_rect(vidro, Color("2f3a3a"))
			draw_rect(Rect2(vidro.position + Vector2(6.0, vidro.size.y - 5.0), Vector2(6.0, 4.0)), Color("d6d2c4"))
			draw_rect(Rect2(vidro.position + Vector2(vidro.size.x * 0.6, vidro.size.y - 6.0), Vector2(5.0, 5.0)), Color("8e4438"))
			draw_rect(vidro, Color(0.72, 0.86, 0.9, 0.25))
			draw_line(vidro.position + Vector2(4.0, vidro.size.y - 2.0), vidro.position + Vector2(14.0, 2.0), Color(1, 1, 1, 0.3), 1.0)
			draw_rect(vidro, CONTORNO, false, 1.0)
		else:
			var paineis := maxi(2, int(face.size.x / 28.0))
			for k in range(1, paineis):
				var x := face.position.x + face.size.x * float(k) / float(paineis)
				draw_line(Vector2(x, face.position.y + 2.0), Vector2(x, face.end.y - 3.0), frente.darkened(0.3), 1.0)
		draw_rect(Rect2(face.position.x, face.end.y - 3.0, face.size.x, 3.0), frente.darkened(0.4))
	draw_rect(Rect2(cima.position, Vector2(cima.size.x, 2.0)), tampo.lightened(0.15))
	if not deitado:
		# De pe, a beira da frente (o lado para onde ele olha) na cor da frente:
		# e o que faz o tampo comprido se ler como balcao, e nao como pilar.
		var beira := Rect2(cima.end.x - 5.0 if olhando == "leste" else cima.position.x, cima.position.y, 5.0, cima.size.y)
		draw_rect(beira, frente)
		draw_rect(beira, CONTORNO, false, 1.0)
	var ao_longo := cima.size.x if deitado else cima.size.y
	var onde := func(t: float) -> Vector2:
		return cima.position + (Vector2(ao_longo * t, cima.size.y * 0.75) if deitado else Vector2(cima.size.x * 0.5, ao_longo * t))
	var troca := variante >= 3
	match qual:
		0:
			if not troca:
				_registradora(onde.call(0.8))
			var papel: Vector2 = onde.call(0.6 if troca else 0.35)
			draw_rect(Rect2(papel + Vector2(-5.0, -8.0), Vector2(9.0, 6.0)), Color("ddd8ca"))
			draw_rect(Rect2(papel + Vector2(6.0, -9.0), Vector2(5.0, 7.0)), Color("d6d2c4"))
			draw_rect(Rect2(papel + Vector2(6.0, -7.0), Vector2(5.0, 2.0)), Color("5f8468"))
		1:
			_monitor(onde.call(0.7 if troca else 0.3))
			var papel: Vector2 = onde.call(0.3 if troca else 0.65)
			for k in 3:
				var folha := Rect2(papel + Vector2(-8.0 + float(k) * 5.0, -9.0 + float(k % 2) * 2.0), Vector2(8.0, 6.0))
				draw_rect(folha, Color(0.88, 0.86, 0.8))
				draw_rect(folha, Color(0.3, 0.3, 0.3, 0.5), false, 1.0)
		2:
			_copos(onde.call(0.3), 4)
			_copos(onde.call(0.7), 3)

## O banco da igreja, sob medida, virado para o altar (o norte): de quem vem
## da porta aparecem as costas do encosto e, por cima, a beira do assento.
func _banco_igreja() -> void:
	var base := _base()
	var madeira := Color("5a4632")
	var encosto := 20.0
	draw_rect(Rect2(base.position.x + 3.0, -2.0, base.size.x, 5.0), SOMBRA)
	var assento := Rect2(base.position.x, base.position.y - 9.0, base.size.x, base.size.y - 4.0)
	draw_rect(assento, madeira.lightened(0.16))
	draw_rect(assento, CONTORNO, false, 1.0)
	var costas := Rect2(base.position.x, base.end.y - encosto, base.size.x, encosto)
	draw_rect(costas, madeira.darkened(0.12))
	draw_rect(Rect2(costas.position.x, costas.position.y - 3.0, costas.size.x, 3.0), madeira.lightened(0.06))
	var x := costas.position.x + 24.0
	while x < costas.end.x - 6.0:
		draw_line(Vector2(x, costas.position.y + 1.0), Vector2(x, costas.end.y - 1.0), madeira.darkened(0.35), 1.0)
		x += 24.0
	draw_rect(Rect2(costas.position.x, costas.position.y - 3.0, costas.size.x, costas.size.y + 3.0), CONTORNO, false, 1.0)
	# As duas pontas, mais altas, com o braco.
	for ponta_x in [costas.position.x, costas.end.x - 5.0]:
		var ponta := Rect2(ponta_x, costas.position.y - 7.0, 5.0, encosto + 7.0)
		draw_rect(ponta, madeira.darkened(0.25))
		draw_rect(ponta, CONTORNO, false, 1.0)

## O leito de hospital visto de cima, sob medida: de pe, a cabeceira ao norte;
## deitado, a oeste. Variante: 0 o lencol revirado, 1 a mancha, 2 alguem que
## ficou debaixo do lencol, 3 o colchao nu.
func _leito() -> void:
	var base := _base()
	var alto := 9.0
	var de_pe := base.size.y >= base.size.x
	var aco := Color("8f9599")
	draw_rect(Rect2(base.position.x + 3.0, -3.0, base.size.x, 5.0), SOMBRA)
	# As pernas e o estrado, de frente.
	var face := _frente(base, alto)
	draw_rect(face, Color("26282a"))
	draw_rect(Rect2(face.position, Vector2(face.size.x, 3.0)), aco.darkened(0.2))
	for x in [face.position.x, face.end.x - 2.0]:
		draw_rect(Rect2(x, face.position.y, 2.0, face.size.y), aco.darkened(0.35))
	var colchao := _tampo(base, alto)
	# A grade da cabeceira, atras do colchao.
	if de_pe:
		var grade := Rect2(colchao.position.x, colchao.position.y - 11.0, colchao.size.x, 11.0)
		draw_rect(grade, aco, false, 2.0)
		draw_line(Vector2(grade.get_center().x, grade.position.y), Vector2(grade.get_center().x, grade.end.y), aco, 1.0)
	else:
		var cabeceira := Rect2(colchao.position.x - 2.0, colchao.position.y - 9.0, 3.0, colchao.size.y + 9.0)
		draw_rect(cabeceira, aco)
		draw_rect(cabeceira, CONTORNO, false, 1.0)
	var lencol := Color("c9cbc2") if variante % 4 != 3 else Color("a9a591")
	draw_rect(colchao, lencol)
	draw_rect(colchao.grow(-2.0), lencol.lightened(0.08))
	# O travesseiro, na cabeceira.
	var travesseiro := Rect2(colchao.position + Vector2(4.0, 3.0), Vector2(colchao.size.x - 8.0, 11.0))
	if not de_pe:
		travesseiro = Rect2(colchao.position + Vector2(3.0, 4.0), Vector2(11.0, colchao.size.y - 8.0))
	draw_rect(travesseiro, Color("e4e5dc"))
	draw_rect(travesseiro, Color("9ea199"), false, 1.0)
	var meio := colchao.get_center() + (Vector2(0.0, 8.0) if de_pe else Vector2(8.0, 0.0))
	match variante % 4:
		0:
			# O lencol puxado para um lado.
			var dobra := PackedVector2Array([meio + Vector2(-10.0, -4.0), meio + Vector2(11.0, -9.0), meio + Vector2(12.0, 12.0), meio + Vector2(-8.0, 14.0)])
			draw_colored_polygon(dobra, Color("aeb5b0"))
			draw_line(dobra[0], dobra[1], Color("8d948f"), 1.0)
		1:
			draw_circle(meio + Vector2(-2.0, -2.0), 7.0, Color("7a3a30"))
			draw_circle(meio + Vector2(4.0, 4.0), 4.0, Color("8a4a3a"))
			draw_circle(meio + Vector2(-3.0, -3.0), 3.0, Color("5e2a24"))
		2:
			# O vulto debaixo do lencol: a cabeca, o tronco e os pes.
			var ao_longo := Vector2(0.0, 1.0) if de_pe else Vector2(1.0, 0.0)
			var de_lado := Vector2(ao_longo.y, ao_longo.x)
			var comprido := colchao.size.y if de_pe else colchao.size.x
			var inicio := colchao.get_center() - ao_longo * (comprido * 0.5 - 8.0)
			_elipse(inicio, de_lado * 5.0 + ao_longo * 5.0, Color("dfe1d8"), false)
			_elipse(inicio + ao_longo * 20.0, de_lado * 9.0 + ao_longo * 16.0, Color("d6d8cf"), false)
			_elipse(inicio + ao_longo * 42.0, de_lado * 6.0 + ao_longo * 6.0, Color("dfe1d8"), false)
			draw_circle(inicio + ao_longo * 14.0 + de_lado * 3.0, 3.0, Color(0.48, 0.2, 0.17, 0.7))
		3:
			draw_circle(meio + Vector2(2.0, 0.0), 9.0, Color(0.3, 0.2, 0.1, 0.35))
			draw_circle(meio + Vector2(-4.0, 6.0), 5.0, Color(0.3, 0.2, 0.1, 0.3))
	draw_rect(colchao, CONTORNO, false, 1.0)
	draw_rect(face, CONTORNO, false, 1.0)

## O biombo: tres folhas de pano verde-claro em armacao de aco.
func _biombo() -> void:
	var base := _base()
	var altura := 44.0
	draw_rect(Rect2(base.position.x + 3.0, -2.0, base.size.x, 4.0), SOMBRA)
	var folha := base.size.x / 3.0
	for k in 3:
		var r := Rect2(base.position.x + folha * float(k), -altura - float(k % 2) * 3.0, folha, altura - 4.0)
		draw_rect(r, Color("9db3a4") if k % 2 == 0 else Color("8ea596"))
		draw_line(r.position + Vector2(folha * 0.5, 2.0), r.position + Vector2(folha * 0.5, r.size.y - 2.0), Color(0, 0, 0, 0.1), 1.0)
		draw_rect(r, Color("5a6064"), false, 1.0)
		for x in [r.position.x + 1.0, r.end.x - 1.0]:
			draw_line(Vector2(x, r.end.y), Vector2(x, 0.0), Color("5a6064"), 1.0)
	if variante % 2 == 1:
		draw_circle(Vector2(base.position.x + folha * 1.4, -altura * 0.45), 5.0, Color(0.48, 0.2, 0.17, 0.55))

## O suporte de soro: a haste, o gancho e a bolsa pendurada.
func _suporte_soro() -> void:
	_elipse(Vector2(1.0, 0.0), Vector2(7.0, 2.5), SOMBRA, false)
	draw_line(Vector2(-6.0, 0.0), Vector2(6.0, 0.0), Color("5a6064"), 2.0)
	draw_line(Vector2(0.0, 0.0), Vector2(0.0, -46.0), Color("8f9599"), 1.0)
	draw_line(Vector2(-5.0, -46.0), Vector2(5.0, -46.0), Color("8f9599"), 1.0)
	var bolsa := Rect2(2.0, -45.0, 6.0, 10.0)
	draw_rect(bolsa, Color(0.82, 0.86, 0.8, 0.9))
	draw_rect(Rect2(bolsa.position.x, bolsa.position.y + 6.0, bolsa.size.x, 4.0), Color(0.75, 0.72, 0.5, 0.9))
	draw_rect(bolsa, CONTORNO, false, 1.0)
	draw_line(Vector2(5.0, -35.0), Vector2(4.0, -14.0), Color(0.8, 0.84, 0.8, 0.7), 1.0)

## A cadeira de rodas, de lado: a roda grande, o assento e a manopla.
func _cadeira_de_rodas() -> void:
	var para := -1.0 if variante % 2 == 1 else 1.0
	_elipse(Vector2(1.0, 0.0), Vector2(10.0, 3.0), SOMBRA, false)
	draw_rect(Rect2(-6.0, -17.0, 12.0, 4.0), Color("2f4f6a"))
	draw_rect(Rect2(-6.0 if para > 0.0 else 4.0, -27.0, 2.0, 12.0), Color("2f4f6a"))
	draw_line(Vector2(-6.0 * para, -27.0), Vector2(-10.0 * para, -28.0), Color("3a3c3e"), 2.0)
	draw_arc(Vector2(-2.0 * para, -8.0), 8.0, 0.0, TAU, 14, Color("2a2c2e"), 2.0)
	draw_arc(Vector2(-2.0 * para, -8.0), 5.0, 0.0, TAU, 10, Color("8f9599"), 1.0)
	draw_arc(Vector2(8.0 * para, -3.0), 3.0, 0.0, TAU, 8, Color("2a2c2e"), 2.0)
	draw_line(Vector2(6.0 * para, -14.0), Vector2(8.0 * para, -5.0), Color("8f9599"), 1.0)

## A balanca de farmacia: a base, a coluna e o mostrador redondo. E o objeto
## que toda farmacia de bairro tem na porta.
func _balanca() -> void:
	var base := _base()
	_caixa(base, 4.0, Color("6a7074"), Color("43484b"))
	var coluna := Rect2(-2.0, -46.0, 4.0, 42.0 - base.size.y * 0.5)
	draw_rect(coluna, Color("c9c6ba"))
	draw_rect(coluna, CONTORNO, false, 1.0)
	draw_circle(Vector2(0.0, -50.0), 8.0, Color("d8d4c6"))
	draw_arc(Vector2(0.0, -50.0), 8.0, 0.0, TAU, 16, CONTORNO, 1.0)
	draw_line(Vector2(0.0, -50.0), Vector2(4.0, -55.0), Color("a83a32"), 1.0)
	draw_rect(Rect2(-5.0, -41.0, 10.0, 4.0), Color("5f8468"))

## A mesa de sinuca do boteco: a moldura de madeira, o feltro, as cacapas, as
## bolas que ficaram e o taco largado em cima.
func _sinuca() -> void:
	var base := _base()
	var altura := 18.0
	_caixa(base, altura, MADEIRA, MADEIRA.darkened(0.3))
	var cima := _tampo(base, altura)
	var feltro := cima.grow(-5.0)
	draw_rect(feltro, Color("3f6a4a"))
	draw_rect(feltro, Color("2f4f38"), false, 1.0)
	for fx in [0.0, 0.5, 1.0]:
		for fy in [0.0, 1.0]:
			draw_circle(feltro.position + Vector2(feltro.size.x * fx, feltro.size.y * fy), 3.0, Color("14110e"))
	var bolas := [Color("d8d4c6"), Color("a83a32"), Color("c9a03a"), Color("2f4a8a"), Color("1a1a1a")]
	for k in bolas.size():
		draw_circle(feltro.position + Vector2(feltro.size.x * (0.2 + 0.15 * float(k)), feltro.size.y * (0.35 + 0.3 * float((k * 2) % 3) / 2.0)), 2.0, bolas[k])
	draw_line(feltro.position + Vector2(feltro.size.x * 0.3, feltro.size.y + 3.0), feltro.position + Vector2(feltro.size.x * 0.95, -2.0), Color("b08a5e"), 1.0)
	var face := _frente(base, altura)
	for x in [face.position.x + 3.0, face.end.x - 7.0]:
		draw_rect(Rect2(x, face.position.y + 4.0, 4.0, face.size.y - 4.0), MADEIRA.darkened(0.45))

## A banqueta do balcao: o assento redondo e os pes.
func _banqueta() -> void:
	_elipse(Vector2(1.0, 0.0), Vector2(6.0, 2.0), SOMBRA, false)
	for x in [-4.0, 3.0]:
		draw_line(Vector2(x, 0.0), Vector2(x * 0.6, -14.0), Color("4a4c4e"), 1.0)
	draw_line(Vector2(-3.0, -6.0), Vector2(3.0, -6.0), Color("4a4c4e"), 1.0)
	_elipse(Vector2(0.0, -15.0), Vector2(6.0, 3.0), Color("7a2c26") if variante % 2 == 0 else Color("4a4c4e"))

## O confessionario: o armario alto de madeira escura, a cortina roxa no meio
## e a cruz em cima.
func _confessionario() -> void:
	var base := _base()
	var altura := 58.0
	var madeira := Color("4e3826")
	_caixa(base, altura, madeira.lightened(0.1), madeira)
	var face := _frente(base, altura)
	var terco := face.size.x / 3.0
	for k in 3:
		var r := Rect2(face.position.x + terco * float(k) + 2.0, face.position.y + 5.0, terco - 4.0, face.size.y - 10.0)
		if k == 1:
			draw_rect(r, Color("4a2a3e"))
			for d in 3:
				draw_line(r.position + Vector2(3.0 + float(d) * 5.0, 1.0), r.position + Vector2(2.0 + float(d) * 5.0, r.size.y - 1.0), Color("36202e"), 1.0)
		else:
			draw_rect(r, madeira.darkened(0.2))
			draw_rect(Rect2(r.position + Vector2(3.0, 6.0), Vector2(r.size.x - 6.0, 12.0)), Color("1e1612"))
			for d in 3:
				draw_line(r.position + Vector2(3.0, 9.0 + float(d) * 3.0), r.position + Vector2(r.size.x - 3.0, 9.0 + float(d) * 3.0), madeira, 1.0)
		draw_rect(r, CONTORNO, false, 1.0)
	var topo := face.position.y - base.size.y
	draw_rect(Rect2(-1.5, topo - 14.0, 3.0, 14.0), Color("8a743e"))
	draw_rect(Rect2(-5.0, topo - 10.0, 10.0, 3.0), Color("8a743e"))

## O que o saque largou no chao da farmacia: caixinhas de remedio, cartelas
## e um frasco rolado. Sem corpo: e so chao.
func _caixas_de_remedio() -> void:
	var s := _semente()
	var faixas := [Color("5f8468"), Color("8e4438"), Color("44597a"), Color("b08a3e")]
	for k in 6:
		var h := absi(s * (k + 3) * 17 + k * 53) % 1000
		var p := Vector2(-22.0 + float(h % 44), -2.0 - float((h / 44) % 16))
		match k % 3:
			0:
				draw_rect(Rect2(p, Vector2(8.0, 5.0)), Color("d6d2c4"))
				draw_rect(Rect2(p + Vector2(0.0, 1.0), Vector2(8.0, 2.0)), faixas[h % faixas.size()])
				draw_rect(Rect2(p, Vector2(8.0, 5.0)), Color(0.1, 0.09, 0.08, 0.6), false, 1.0)
			1:
				draw_rect(Rect2(p, Vector2(7.0, 4.0)), Color("a9b0b3"))
				for b in 3:
					draw_rect(Rect2(p + Vector2(1.0 + float(b) * 2.0, 1.0), Vector2(1.0, 2.0)), Color("e6e3da"))
			2:
				draw_rect(Rect2(p, Vector2(6.0, 3.0)), Color("8a5a2e"))
				draw_rect(Rect2(p + Vector2(6.0, 0.5), Vector2(2.0, 2.0)), Color("d6d2c4"))
