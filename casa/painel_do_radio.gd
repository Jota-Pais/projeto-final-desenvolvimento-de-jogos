extends Control
## O radio da casa, em destaque (01/12/2026). Joao, jogando: "e de novo, esse
## texto do radio tem muito pouco destaque". Ate entao a transmissao do doutor
## - o gancho da campanha inteira - e o radio clicado saiam na caixa de fala
## comum, do tamanho e no canto de qualquer geladeira.
##
## Agora o radio tem tela propria, no molde das chamadas de codec de *Metal
## Gear Solid*, que sao uma camada da historia a parte da cena: o comodo
## escurece, sobe um painel largo com o selo RADIO, **o retrato de quem fala**
## (o do doutor e o do Antonio sao os da rua), o nome, uma onda que mexe
## enquanto a voz sai, e o texto escrito aos poucos com a voz do personagem
## (`Som.falar`). A narracao (quem "") sai sem retrato - no lugar dele fica o
## aparelho - e sem voz.
##
## **Uma faixa** desde 01/12/2026 (Joao: "faz as caixas de fala ocuparem a
## faixa inteira de parte de baixo da tela, mas sendo menos altas"): o painel
## vai de uma borda a outra, colado no pe, com 156 px de altura (eram 256, e
## 1040 de largura). O retrato tem 128 px, o dobro exato do desenho dele.
##
## Uma fala e uma lista de [quem, linha] (casa/falas_da_casa.gd). O clique e
## da casa, que o repassa a `clique`: com a linha sendo escrita, completa;
## inteira, passa a proxima; na ultima, fecha e chama o que vem depois.

const LETRAS_POR_SEGUNDO := 42.0
const SEGUNDOS_DE_ENTRADA := 0.22

## O retrato e a voz de cada um (os mesmos da rua: rua/falas_da_campanha.gd).
const RETRATOS := {
	"Dr. Farias": "res://rua/arte/doutor/retrato.png",
	"Antônio": "res://rua/arte/antonio/retrato.png",
}
const VOZES := { "Dr. Farias": "veterano", "Antônio": "vizinho" }
## O chiado que abre o painel (o mesmo do radio da rua).
const SOM_DE_ABRIR := "retorno/radio"

const PAINEL := Rect2(0, 564, 1280, 156)
const RETRATO := Rect2(18, 572, 140, 140)
const SELO := Vector2(178, 574)
const TEXTO := Rect2(178, 616, 1010, 94)
const ONDA := Rect2(942, 572, 316, 34)
const BARRAS_DA_ONDA := 46

const COR_FUNDO := Color(0.035, 0.05, 0.045, 0.97)
const COR_AMBAR := Color("e8b061")
const COR_FALA := Color("eef3ef")
const COR_NARRACAO := Color("9aa8a1")
const COR_VIDRO := Color("0d1512")

var aberto := false
## A fala em curso, para quem confere: a lista de [quem, linha] e em qual esta.
var falas: Array = []
var qual := 0

var _letras := 0.0
var _ao_fechar := Callable()
var _t := 0.0
var _entrada := 0.0
var _falando := false
## Se a pausa estava aberta no quadro anterior: ela cala a voz (pausa.gd), e
## ao fechar a linha que ainda esta sendo escrita volta a falar.
var _na_pausa := false
var _linha: Label
var _fonte: Font
var _retratos := {}

func _init(fonte: Font = null) -> void:
	_fonte = fonte

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = false
	_linha = Label.new()
	_linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_linha.position = TEXTO.position
	_linha.size = TEXTO.size
	_linha.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_linha.add_theme_font_size_override("font_size", 22)
	_linha.add_theme_constant_override("line_spacing", 4)
	if _fonte != null:
		_linha.add_theme_font_override("font", _fonte)
	add_child(_linha)
	for quem in RETRATOS:
		if ResourceLoader.exists(RETRATOS[quem]):
			_retratos[quem] = load(RETRATOS[quem])

## Abre o painel com a fala (lista de [quem, linha]). `ao_fechar` e chamado
## depois da ultima linha.
func tocar(o_que: Array, ao_fechar := Callable()) -> void:
	if o_que.is_empty():
		return
	falas = o_que
	_ao_fechar = ao_fechar
	aberto = true
	visible = true
	_entrada = 0.0
	Som.tocar(SOM_DE_ABRIR, 1.0, 1)
	_comecar(0)

## O clique: completa a linha que esta sendo escrita, ou passa adiante.
func clique() -> void:
	if not aberto:
		return
	if _letras < _total():
		_letras = _total()
		_acertar_o_texto()
		return
	if qual + 1 < falas.size():
		_comecar(qual + 1)
		return
	fechar()
	var depois := _ao_fechar
	_ao_fechar = Callable()
	if depois.is_valid():
		depois.call()

## Fecha sem chamar o que vem depois (a casa trocando de cena, por exemplo).
func fechar() -> void:
	_calar()
	aberto = false
	visible = false

func quem_fala() -> String:
	return falas[qual][0] if aberto else ""

func _comecar(i: int) -> void:
	_calar()
	qual = i
	_letras = 0.0
	_linha.text = falas[qual][1]
	_linha.visible_characters = 0
	var quem: String = falas[qual][0]
	_linha.add_theme_color_override("font_color", COR_NARRACAO if quem == "" else COR_FALA)
	if VOZES.has(quem):
		_falando = true
		Som.falar(VOZES[quem])
	queue_redraw()

func _total() -> float:
	return float((falas[qual][1] as String).length())

func _acertar_o_texto() -> void:
	_linha.visible_characters = int(_letras)
	if _letras >= _total():
		_linha.visible_characters = -1
		_calar()

func _calar() -> void:
	if _falando:
		_falando = false
		Som.calar_a_voz()

func _process(delta: float) -> void:
	if not aberto:
		return
	if Pausa.aberta != _na_pausa:
		_na_pausa = Pausa.aberta
		var quem: String = falas[qual][0]
		if not _na_pausa and _falando and VOZES.has(quem):
			Som.falar(VOZES[quem])
	_t += delta
	_entrada = minf(1.0, _entrada + delta / SEGUNDOS_DE_ENTRADA)
	if _letras < _total():
		_letras = minf(_total(), _letras + delta * LETRAS_POR_SEGUNDO)
		_acertar_o_texto()
	# O painel sobe do pe da tela e o texto vem junto.
	_linha.position = TEXTO.position + Vector2(0, _desce())
	_linha.modulate.a = _entrada
	queue_redraw()

func _desce() -> float:
	return (1.0 - _entrada) * (1.0 - _entrada) * 60.0

## Ruido que nao muda de um quadro para o outro: a barra `i` no instante `t`.
func _h(i: float, t: float) -> float:
	return fposmod(sin(i * 12.9898 + t * 78.233) * 43758.5453, 1.0)

func _draw() -> void:
	if not aberto:
		return
	var quem: String = falas[qual][0]
	var desce := Vector2(0, _desce())
	# O comodo escurece: o que importa agora e o radio.
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.5 * _entrada))

	var painel := Rect2(PAINEL.position + desce, PAINEL.size)
	# A faixa: a sombra por cima dela, o fundo e o fio ambar em cima.
	draw_rect(Rect2(painel.position - Vector2(0, 6), Vector2(painel.size.x, 6)), Color(0, 0, 0, 0.4 * _entrada))
	draw_rect(Rect2(painel.position, Vector2(painel.size.x, painel.size.y + 60.0)), Color(COR_FUNDO, COR_FUNDO.a * _entrada))
	draw_rect(Rect2(painel.position, Vector2(painel.size.x, 2)), Color(COR_AMBAR, 0.9 * _entrada))

	# O retrato de quem fala, atras de um vidro com linhas de varredura; na
	# narracao, o aparelho.
	var vidro := Rect2(RETRATO.position + desce, RETRATO.size)
	draw_rect(vidro, COR_VIDRO)
	if _retratos.has(quem):
		draw_texture_rect(_retratos[quem], vidro.grow(-6), false, Color(1, 1, 1, _entrada))
	else:
		_o_aparelho(vidro)
	var y := vidro.position.y + 1.0
	while y < vidro.end.y:
		draw_rect(Rect2(vidro.position.x, y, vidro.size.x, 1.0), Color(0, 0, 0, 0.22))
		y += 4.0
	var faixa := vidro.position.y + fposmod(_t * 46.0, vidro.size.y - 14.0)
	draw_rect(Rect2(vidro.position.x, faixa, vidro.size.x, 14.0), Color(0.8, 1.0, 0.9, 0.05))
	draw_rect(vidro, Color(COR_AMBAR, 0.85 * _entrada), false, 2.0)

	# O selo, a luz de recepcao e o nome.
	var selo := Rect2(SELO + desce, Vector2(96, 30))
	draw_rect(selo, Color(COR_AMBAR, _entrada))
	_escrever("RÁDIO", selo.position + Vector2(11, 23), 21, Color(0.05, 0.05, 0.04, _entrada))
	var luz := selo.position + Vector2(selo.size.x + 20, 15)
	var acesa := _falando and fposmod(_t, 0.5) < 0.32
	draw_circle(luz, 6.0, Color("d0453a") if acesa else Color("4a1f1b"))
	draw_arc(luz, 7.0, 0, TAU, 20, Color(0, 0, 0, 0.6), 1.0)
	var nome := quem if quem != "" else "chiado"
	_escrever(nome, luz + Vector2(18, 8), 22, Color(COR_AMBAR if quem != "" else COR_NARRACAO, _entrada))

	# A onda: alta enquanto a voz sai, um fio de chiado no resto do tempo.
	var onda := Rect2(ONDA.position + desce, ONDA.size)
	var passo := onda.size.x / BARRAS_DA_ONDA
	var meio := onda.get_center().y
	for i in BARRAS_DA_ONDA:
		var forca := 0.08 + 0.08 * _h(i, floorf(_t * 14.0))
		if _falando:
			var corpo := 0.5 + 0.5 * sin(_t * 9.0 + i * 0.55)
			forca = 0.18 + 0.82 * corpo * _h(i, floorf(_t * 16.0))
		var alto := maxf(2.0, forca * onda.size.y)
		draw_rect(Rect2(onda.position.x + i * passo, meio - alto * 0.5, passo - 2.0, alto),
			Color(COR_AMBAR, (0.9 if _falando else 0.45) * _entrada))

	# A deixa de clicar, quando a linha esta inteira.
	if _letras >= _total() and fposmod(_t, 0.9) < 0.55:
		var p := painel.end - Vector2(34, 26)
		draw_colored_polygon(PackedVector2Array([p, p + Vector2(16, 0), p + Vector2(8, 10)]), COR_AMBAR)
	_escrever("%d/%d" % [qual + 1, falas.size()], painel.end - Vector2(96, 16), 14, Color(COR_NARRACAO, 0.7 * _entrada))

## O aparelho, no lugar do retrato quando ninguem fala: a caixa, a grade do
## alto-falante, o botao e a antena.
func _o_aparelho(vidro: Rect2) -> void:
	var c := vidro.get_center() + Vector2(-6, 14)
	var caixa := Rect2(c - Vector2(56, 34), Vector2(112, 68))
	draw_rect(caixa, Color("3b3027"))
	draw_rect(caixa, Color("15110d"), false, 3.0)
	for i in 6:
		for j in 5:
			draw_rect(Rect2(caixa.position + Vector2(10 + i * 9, 12 + j * 9), Vector2(5, 5)), Color("15110d"))
	draw_circle(caixa.position + Vector2(88, 24), 10.0, Color("8a7a58"))
	draw_circle(caixa.position + Vector2(88, 24), 4.0, Color("3b3027"))
	draw_rect(Rect2(caixa.position + Vector2(74, 46), Vector2(28, 8)), Color("15110d"))
	var luz := Color("7fd08a") if fposmod(_t, 1.2) < 0.7 else Color("2c4a30")
	draw_rect(Rect2(caixa.position + Vector2(76, 48), Vector2(6, 4)), luz)
	draw_line(caixa.position + Vector2(98, 0), caixa.position + Vector2(116, -34), Color("7a7a70"), 3.0)
	draw_circle(caixa.position + Vector2(116, -34), 4.0, Color("7a7a70"))

func _escrever(texto: String, onde: Vector2, tamanho: int, cor: Color) -> void:
	var fonte := _fonte if _fonte != null else ThemeDB.fallback_font
	draw_string(fonte, onde, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
