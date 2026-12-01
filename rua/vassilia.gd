extends Node2D
## A maca da Vassilia (30/11/2026, a campanha): a "esposa" do doutor, na
## recepcao do hospital. Ate a cena da entrega fica atras de um biombo; quando
## ele sai, o que esta deitado na maca, de peruca e coberto ate o cabo, e uma
## vassoura - a revelacao que o Joao pediu ("no futuro o jogador vai descobrir
## que a esposa e so uma vassoura"). Quem decide quando e a campanha
## (rua/campanha.gd); aqui e so o desenho.
##
## A maca e o biombo sao desenhados por regra; a Vassilia e o sprite
## rua/arte/objetos/vassilia.png (74 x 26, a peruca na ponta esquerda), no
## tamanho dos moveis da rua (escala 1): a meia escala a piacava e o cabo nao
## se liam, e a piada depende de ver que e uma vassoura. O lencol e o do
## proprio desenho, que deixa o cabo a mostra. Sem o arquivo, sai um
## provisorio de codigo.
## Nada aqui e solido: a maca fica encostada na parede e ninguem precisa
## contorna-la.

const DESENHO := "res://rua/arte/objetos/vassilia.png"

## Onde o Fabiano e o doutor param na cena, a partir da maca (px de mundo): ele
## de frente para ela, o doutor do lado dos pes.
const AO_LADO := Vector2(-6.0, 62.0)
const DO_DOUTOR := Vector2(68.0, 32.0)

const MEIA_MACA := Vector2(46.0, 18.0)
const COR_DO_FERRO := Color("5d6468")
const COR_DO_COLCHAO := Color("d9d6cc")
const COR_DO_TRAVESSEIRO := Color("f0eee6")
const COR_DO_TRACO := Color(0.07, 0.06, 0.05, 0.8)
const COR_DO_BIOMBO := Color("c9d6d0")
const COR_DA_DOBRA := Color("a9b8b2")

var _desenho: Texture2D
var _biombo: Node2D

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if ResourceLoader.exists(DESENHO):
		_desenho = load(DESENHO) as Texture2D

## Poe (ou nao) o biombo na frente da maca. Sem ele a vassoura esta a mostra:
## e como o hospital fica depois da cena, nos dias em que se volta la.
func com_biombo(sim: bool) -> void:
	if is_instance_valid(_biombo):
		_biombo.queue_free()
		_biombo = null
	if not sim:
		return
	_biombo = Node2D.new()
	_biombo.name = "Biombo"
	_biombo.draw.connect(_desenhar_o_biombo)
	add_child(_biombo)

func tem_biombo() -> bool:
	return is_instance_valid(_biombo)

## O biombo corre para o lado e some: a revelacao. Espera-se com `await`.
func tirar_o_biombo() -> void:
	if not is_instance_valid(_biombo):
		return
	Som.tocar("porta", 1.25, 1)
	var passo := create_tween()
	passo.tween_property(_biombo, "position:x", 118.0, 0.9).set_trans(Tween.TRANS_SINE)
	passo.parallel().tween_property(_biombo, "modulate:a", 0.0, 0.9).set_ease(Tween.EASE_IN)
	await passo.finished
	if is_instance_valid(_biombo):
		_biombo.queue_free()
	_biombo = null

func _draw() -> void:
	# A maca: os pes de ferro, o colchao, o travesseiro a esquerda e o lencol.
	draw_rect(Rect2(-MEIA_MACA.x, -MEIA_MACA.y, MEIA_MACA.x * 2.0, MEIA_MACA.y * 2.0 + 5.0), COR_DO_FERRO)
	draw_rect(Rect2(-MEIA_MACA, MEIA_MACA * 2.0), COR_DO_COLCHAO)
	draw_rect(Rect2(-MEIA_MACA.x + 3.0, -MEIA_MACA.y + 4.0, 24.0, MEIA_MACA.y * 2.0 - 8.0), COR_DO_TRAVESSEIRO)
	# Ela, com a peruca no travesseiro.
	if _desenho != null:
		var tamanho := _desenho.get_size()
		draw_texture_rect(_desenho, Rect2(Vector2(-MEIA_MACA.x + 7.0, -tamanho.y / 2.0), tamanho), false)
	else:
		draw_line(Vector2(-10.0, 0.0), Vector2(28.0, 0.0), Color("b9a37a"), 2.0)
		draw_circle(Vector2(-20.0, 0.0), 7.0, Color("6a4a2c"))
	draw_rect(Rect2(-MEIA_MACA, MEIA_MACA * 2.0), COR_DO_TRACO, false, 1.0)

## O biombo de tres folhas, na vista inclinada: de pe na frente da maca,
## tapando ela inteira.
func _desenhar_o_biombo() -> void:
	var base := MEIA_MACA.y + 9.0
	var altura := 64.0
	var largura := 36.0
	for i in 3:
		var x := -MEIA_MACA.x - 7.0 + largura * float(i)
		var sobe := 3.0 if i % 2 == 1 else 0.0
		var folha := Rect2(x, base - altura - sobe, largura, altura)
		_biombo.draw_rect(folha, COR_DO_BIOMBO if i % 2 == 0 else COR_DA_DOBRA)
		_biombo.draw_rect(folha, COR_DO_TRACO, false, 1.0)
		_biombo.draw_line(folha.position + Vector2(0.0, altura), folha.position + Vector2(0.0, altura + 4.0), COR_DO_FERRO, 2.0)
		_biombo.draw_line(folha.end, folha.end + Vector2(0.0, 4.0), COR_DO_FERRO, 2.0)
