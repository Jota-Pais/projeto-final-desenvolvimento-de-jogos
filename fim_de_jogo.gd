extends Control
## A tela de fim de jogo, nos dois desfechos que o High Concept declara.
##
## **A derrota e o diferencial do projeto**, e por isso ela nao e uma tela de
## game over: e uma **parodia de final feliz de casal**. O quadro diz que
## viveram felizes para sempre; a letra pequena diz que o prazo acabou, ela saiu
## do quarto e agora os dois estao do mesmo lado da porta. O jogo nunca fala a
## palavra "derrota" em cima - ela vem embaixo, em corpo pequeno, como um aviso
## legal.
##
## Isso e material direto para o pitch de investimentos, que pergunta pelo
## diferencial: o game over vestido de final feliz e a coisa mais vendavel que
## o jogo tem, e e de graca.
##
## **O retrato (01/12/2026, rodada 2).** Ate entao era uma tela so de texto. O
## texto e o tom ficaram onde estavam, na coluna da direita, e a esquerda
## ganhou um **porta-retrato**: o quarto e ela, desenhados pelo proprio
## casa/desenho.gd (a foto do degrau, a folha dela, animada - ela respira e
## olha para quem esta vendo) dentro de uma moldura dourada. Cada desfecho tem
## o seu, e a moldura e o "final feliz por fora":
##
##  - **a vitoria**: o quarto limpo e ela como no primeiro dia, sem corrente,
##    numa luz quente, com o frasco da cura no pe da moldura;
##  - **o prazo esgotado** ("e foram felizes para sempre"): o retrato de casal
##    com coracoes nos cantos - o quarto destruido, ela no ultimo degrau, sem
##    corrente, e ele de costas em primeiro plano, do mesmo lado da porta. A
##    caveira pequena no pe da moldura e a letra miuda;
##  - **a queda na rua** ("ate que a morte os separe"): ela sozinha, como
##    estava no dia em que ele caiu, ainda acorrentada, o vidro trincado e a
##    fita preta de luto no canto.
##
## Quem fizer arte de verdade troca o retrato; o que precisa sobreviver a essa
## troca e o tom - o final feliz por fora, o game over por dentro.

const Desenho := preload("res://casa/desenho.gd")
const Comodos := preload("res://casa/comodos.gd")
const Ela := preload("res://casa/ela.gd")
const Interface := preload("res://rua/interface.gd")

const COR_FELIZ := Color("e8b061")
const COR_CURA := Color("8fc08a")
const COR_CORPO := Color("d8cbb6")
const COR_LETRA_MIUDA := Color("8a7f70")
const COR_GAME_OVER := Color("c0463c")

## A moldura do retrato na tela de 1280 x 720 e o pedaco do quarto que cabe
## dentro dela, 1:1 (a foto do quarto tem o tamanho da tela): ela inteira, as
## pontas das correntes em cima e um pouco da cama embaixo.
const MOLDURA := Rect2(92, 90, 436, 540)
const BORDA_DA_MOLDURA := 20.0
const OURO := Color("b08a3e")
const OURO_CLARO := Color("e6c574")
const OURO_ESCURO := Color("5e4520")
## Onde o texto comeca, a direita do retrato.
const COLUNA_DO_TEXTO := 590.0

## O quarto desenhado fora da tela (o mesmo no da casa) e o controle que poe
## o pedaco dele na moldura.
var _quarto: SubViewport
var _desenho: Node2D
var _retrato: Control
var _tempo := 0.0

## O som das duas derrotas e o `possivel_game_over` do Drive - o nome diz que
## e candidato. A vitoria toca o tema dela com a harmonia em maior
## (01/12/2026; design/sintetizar_musica.js).
func _ready() -> void:
	Som.ambiente("")
	_montar_o_retrato()
	match Travessia.desfecho:
		Travessia.Desfecho.VITORIA:
			_vitoria()
			_desenho.estagio = 0
			_desenho.correntes = false
			Som.musica("musica/vitoria")
		Travessia.Desfecho.CAIU_NA_RUA:
			_caiu_na_rua_em_parodia()
			_desenho.estagio = Ela.estagio(Travessia.dia, Travessia.PRAZO_DA_CURA)
			Som.musica("possivel_game_over", false)
		_:
			_derrota_em_parodia()
			_desenho.estagio = Ela.ESTAGIOS - 1
			_desenho.correntes = false
			Som.musica("possivel_game_over", false)
	($Conteudo/Numeros as Label).text = _os_numeros()
	# A tela entra do escuro.
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.9)

func _process(delta: float) -> void:
	_tempo += delta
	_retrato.queue_redraw()

## Monta o quarto fora da tela e abre a coluna do texto a direita do retrato.
func _montar_o_retrato() -> void:
	_quarto = SubViewport.new()
	_quarto.size = Vector2i(Comodos.TELA * 4.0)
	_quarto.disable_3d = true
	_quarto.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_quarto)
	_desenho = Desenho.new()
	_desenho.scale = Vector2(4, 4)
	_desenho.comodo = "quarto"
	_desenho.pistas = false
	_quarto.add_child(_desenho)
	_desenho.entrou_no_quarto()

	_retrato = Control.new()
	_retrato.set_anchors_preset(Control.PRESET_FULL_RECT)
	_retrato.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_retrato.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_retrato.draw.connect(_desenhar_o_retrato)
	add_child(_retrato)
	move_child(_retrato, 1)

	var conteudo := $Conteudo as Control
	conteudo.offset_left = COLUNA_DO_TEXTO
	conteudo.offset_right = -70.0

## O porta-retrato: a sombra na parede, a moldura dourada, o quarto com ela
## dentro, a luz do desfecho por cima e o que cada um pendura na moldura.
func _desenhar_o_retrato() -> void:
	var t := _retrato
	var desfecho := Travessia.desfecho
	var m := MOLDURA
	var dentro := m.grow(-BORDA_DA_MOLDURA)
	Interface.painel(t, m.grow(5.0), Color(0.0, 0.0, 0.0, 0.55), Color(0, 0, 0, 0), 0, 4, 22)
	t.draw_rect(m, OURO_ESCURO)
	t.draw_rect(m.grow(-3.0), OURO)
	t.draw_rect(m.grow(-7.0), OURO_CLARO, false, 2.0)
	t.draw_rect(m.grow(-12.0), OURO_ESCURO)
	t.draw_rect(m.grow(-15.0), OURO, false, 2.0)
	t.draw_rect(dentro.grow(2.0), Color("15100c"))
	# As cantoneiras: um quadrado claro em cada canto da moldura.
	for canto in [m.position, Vector2(m.end.x, m.position.y), m.end, Vector2(m.position.x, m.end.y)]:
		t.draw_rect(Rect2(canto - Vector2(9, 9), Vector2(18, 18)), OURO_ESCURO)
		t.draw_rect(Rect2(canto - Vector2(6, 6), Vector2(12, 12)), OURO_CLARO)

	# O quarto: ela no meio, 1:1 com a foto.
	var pes := Comodos.PES_DELA * 4.0
	var corte := Rect2(Vector2(pes.x - dentro.size.x / 2.0, pes.y + 34.0 - dentro.size.y).round(), dentro.size)
	t.draw_texture_rect_region(_quarto.get_texture(), dentro, corte)

	match desfecho:
		Travessia.Desfecho.VITORIA:
			# A luz da manha: quente, vinda de cima.
			_degrade(dentro, Color(1.0, 0.86, 0.55, 0.2), Color(1.0, 0.86, 0.55, 0.02))
		Travessia.Desfecho.CAIU_NA_RUA:
			_degrade(dentro, Color(0.16, 0.2, 0.3, 0.18), Color(0.05, 0.07, 0.12, 0.5))
		_:
			_degrade(dentro, Color(0.1, 0.22, 0.1, 0.08), Color(0.03, 0.08, 0.03, 0.42))
			_ele_de_costas(dentro)
	# O escuro nas bordas do retrato, como foto antiga.
	for k in 5:
		t.draw_rect(dentro.grow(-k * 3.0), Color(0.0, 0.0, 0.0, 0.11), false, 6.0)

	match desfecho:
		Travessia.Desfecho.VITORIA:
			_plaqueta(m, "cura", Color(0.12, 0.2, 0.13, 1.0), Interface.VERDE)
		Travessia.Desfecho.CAIU_NA_RUA:
			_vidro_trincado(dentro)
			# A fita de luto, atravessada no canto de cima.
			var c := Vector2(m.end.x, m.position.y)
			t.draw_colored_polygon([c + Vector2(-96, -6), c + Vector2(-62, -6), c + Vector2(6, 62), c + Vector2(6, 96)], Color("0c0a09"))
			t.draw_polyline([c + Vector2(-92, -6), c + Vector2(6, 92)], Color(1, 1, 1, 0.08), 2.0)
			_plaqueta(m, "caveira", Color("1a1513"), Interface.VERMELHO)
		_:
			# O retrato de casal: um coracao em cada canto de cima, batendo.
			var bate := 1.0 + 0.08 * maxf(0.0, sin(_tempo * 4.4))
			for canto in [m.position, Vector2(m.end.x, m.position.y)]:
				var lado := 32.0 * bate
				t.draw_texture_rect_region(Interface.nitida(Interface.ATLAS), Rect2(canto - Vector2(lado, lado) / 2.0, Vector2(lado, lado)),
					Rect2(Interface.ICONE["coracao"] * Interface.CELULA, 0, Interface.CELULA, Interface.CELULA))
			_plaqueta(m, "caveira", Color("1a1513"), Interface.VERMELHO)

## Um degrade de cima para baixo dentro de `r`.
func _degrade(r: Rect2, em_cima: Color, embaixo: Color) -> void:
	_retrato.draw_polygon([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)],
		[em_cima, em_cima, embaixo, embaixo])

## A plaqueta no pe da moldura, com um icone: o frasco na vitoria, a caveira
## pequena nas duas derrotas - a letra miuda do retrato.
func _plaqueta(m: Rect2, icone: String, fundo: Color, borda: Color) -> void:
	var r := Rect2(m.get_center().x - 22.0, m.end.y - 14.0, 44.0, 40.0)
	Interface.painel(_retrato, r, fundo, borda, 2, 6, 6)
	Interface.icone(_retrato, icone, r.position + Vector2(6.0, 4.0), 2.0)

## Ele, de costas, em primeiro plano no canto do retrato: o capuz e os ombros
## em silhueta, com um fio de luz esverdeada do lado dela. E o "do mesmo lado
## da porta" do texto.
func _ele_de_costas(dentro: Rect2) -> void:
	var t := _retrato
	var base := Vector2(dentro.end.x - 118.0, dentro.end.y)
	var escuro := Color("0b0f0a")
	var luz := Color(0.42, 0.55, 0.36, 0.55)
	var ombros := PackedVector2Array()
	for i in 13:
		var a := PI + PI * i / 12.0
		ombros.append(base + Vector2(cos(a) * 128.0, sin(a) * 96.0))
	var capuz := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		capuz.append(base + Vector2(4.0, -128.0) + Vector2(cos(a) * 50.0, sin(a) * 60.0))
	# Corta o que passa da moldura.
	for forma in [ombros, capuz]:
		for pedaco in Geometry2D.intersect_polygons(forma, PackedVector2Array([dentro.position, Vector2(dentro.end.x, dentro.position.y), dentro.end, Vector2(dentro.position.x, dentro.end.y)])):
			t.draw_colored_polygon(pedaco, escuro)
	# O fio de luz: a beira esquerda do capuz e do ombro, do lado dela.
	var beira := PackedVector2Array()
	for i in 9:
		var a := PI * 0.62 + PI * 0.72 * i / 8.0
		beira.append(base + Vector2(4.0, -128.0) + Vector2(cos(a) * 50.0, sin(a) * 60.0))
	t.draw_polyline(beira, luz, 2.0)
	var ombro := PackedVector2Array()
	for i in 6:
		var a := PI + PI * 0.36 * i / 5.0
		ombro.append(base + Vector2(cos(a) * 128.0, sin(a) * 96.0))
	t.draw_polyline(ombro, luz, 2.0)

## O vidro trincado: riscos claros saindo de um ponto, cada um com um desvio.
func _vidro_trincado(dentro: Rect2) -> void:
	var t := _retrato
	var c := dentro.position + dentro.size * Vector2(0.7, 0.3)
	for i in 7:
		var a := TAU * i / 7.0 + 0.4
		var p := c
		var risco := PackedVector2Array([p])
		for k in 5:
			a += sin(float(i * 7 + k * 3)) * 0.35
			p += Vector2(cos(a), sin(a)) * (34.0 + 12.0 * k)
			p = p.clamp(dentro.position, dentro.end)
			risco.append(p)
		t.draw_polyline(risco, Color(1.0, 1.0, 1.0, 0.28), 1.0)
		t.draw_polyline(risco, Color(0.0, 0.0, 0.0, 0.25), 3.0)
		t.draw_polyline(risco, Color(1.0, 1.0, 1.0, 0.3), 1.0)

func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("vasculhar") or evento.is_action_pressed("ui_accept"):
		Travessia.recomecar()

func _vitoria() -> void:
	var titulo := $Conteudo/Titulo as Label
	titulo.text = "A CURA FICOU PRONTA"
	titulo.add_theme_color_override("font_color", COR_CURA)

	# A ultima linha e do doutor (30/11/2026): a cura e a receita dele, e a
	# "esposa" dele e uma vassoura - a piada fecha junto com a partida.
	($Conteudo/Corpo as Label).text = (
		"Ela abriu os olhos e chamou você pelo nome.\n\n"
		+ "Lá fora o bairro continua sendo o que é. Aqui dentro, não.\n\n"
		+ "No hospital, o doutor jura que a Vassília também melhorou."
	)

	var rodape := $Conteudo/Rodape as Label
	rodape.text = "você ganhou — a cura ficou pronta antes do prazo"
	rodape.add_theme_color_override("font_color", COR_LETRA_MIUDA)

## O quadro e de final feliz e o texto tambem - o que aconteceu de verdade so
## aparece se voce ler. E a piada, e ela e a peca inteira: nao escrever
## "derrota" em lugar nenhum grande e o que faz ela funcionar.
func _derrota_em_parodia() -> void:
	var titulo := $Conteudo/Titulo as Label
	titulo.text = "E FORAM FELIZES PARA SEMPRE"
	titulo.add_theme_color_override("font_color", COR_FELIZ)

	($Conteudo/Corpo as Label).text = (
		"O prazo acabou. Ela saiu do quarto, e você não correu.\n\n"
		+ "Agora vocês têm todo o tempo do mundo e nada mais para curar.\n"
		+ "Os dois seguem juntos — do mesmo lado da porta."
	)

	var rodape := $Conteudo/Rodape as Label
	rodape.text = "game over — o prazo da cura se esgotou"
	rodape.add_theme_color_override("font_color", COR_GAME_OVER)

## O terceiro desfecho, so do modo hardcore (15/10/2026): cair na rua. O mesmo
## truque da derrota - voto de casamento em cima, game over na letra miuda.
## O texto e proposta minha; a narrativa e da equipe.
func _caiu_na_rua_em_parodia() -> void:
	var titulo := $Conteudo/Titulo as Label
	titulo.text = "ATÉ QUE A MORTE OS SEPARE"
	titulo.add_theme_color_override("font_color", COR_FELIZ)

	($Conteudo/Corpo as Label).text = (
		"Você caiu na rua e não voltou.\n\n"
		+ "Ela continua no quarto, esperando o único que sabia o caminho de casa."
	)

	var rodape := $Conteudo/Rodape as Label
	rodape.text = "game over — você caiu na rua, e no modo hardcore ninguém acorda em casa"
	rodape.add_theme_color_override("font_color", COR_GAME_OVER)

## Os numeros da partida: os dias, ate onde a receita chegou e as balas que
## sobraram. Com a cura em casa a receita esta fechada, e e ela que aparece;
## senao, quantos dos tres ingredientes chegaram (ate 30/11/2026 eram os
## documentos da pesquisa).
func _os_numeros() -> String:
	var receita := "a cura"
	if not Travessia.tem_a_cura:
		receita = "%d de %d ingredientes" % [Travessia.ingredientes.size(), Travessia.INGREDIENTES.size()]
	return "%d dia%s   ·   %s   ·   %d balas no cinto" % [
		Travessia.dia,
		"" if Travessia.dia == 1 else "s",
		receita,
		Travessia.total_de_balas(),
	]
