extends RefCounted
## O traco comum da interface da rua (01/12/2026): as cores, os icones e os
## pedacos que a HUD (rua/hud.gd), a mochila aberta (rua/tela_da_mochila.gd) e
## a caixa de fala (rua/caixa_de_fala.gd) desenham igual - o painel escuro de
## canto arredondado, a tecla, o icone em pixel, o texto com contorno.
##
## Nasceu do pedido do Joao jogando ("quero uma hud de dentro do jogo muito
## mais bonita e visual, e mesma coisa com o inventario, pesquise como jogos
## profissionais fazem isso"). O que a pesquisa disse e virou regra aqui:
##
##  - **icone e forma no lugar de numero e frase** (The Long Dark trocou os
##    numeros por icones grandes que se leem de relance);
##  - **hierarquia**: o que decide a vida agora (vida, bala, luz do dia) e
##    grande e de cor forte; o resto e pequeno e apagado;
##  - **uma cor por tipo de informacao**, sempre a mesma: ambar e missao,
##    vermelho e perigo, verde e a cura, o verde-agua e o radio;
##  - **da para ler sem olhar**: forma grande, contraste de claro e escuro,
##    e o que muda pisca ou pula (visao periferica).
##
## E so desenho: quem chama passa o CanvasItem em que esta desenhando (dentro
## do `_draw` dele). Nada aqui guarda estado de jogo.

## O atlas de design/desenhar_hud.js: uma celula de 16 px por icone, nesta
## ordem. Mudou la, muda aqui.
const ATLAS := preload("res://rua/arte/hud/icones.png")
const CELULA := 16
const ICONE := {
	"coracao": 0, "bala": 1, "cartucho": 2, "pedra": 3, "garrafa": 4, "mochila": 5,
	"mapa": 6, "sol": 7, "lua": 8, "casa": 9, "alvo": 10, "radio": 11,
	"antiacido": 12, "agua_benta": 13, "cachaca": 14, "melancia": 15, "cura": 16,
	"pepperoni": 17, "caixa": 18, "mao": 19, "agachado": 20, "caveira": 21,
	"porta": 22,
}

## O icone de cada coisa que se carrega, pelo nome que o jogo usa. O que nao
## esta aqui sai como a caixa.
const ICONE_DO_ITEM := {
	"pepperoni": "pepperoni", "antiácido": "antiacido", "água benta": "agua_benta",
	"cachaça": "cachaca", "melancia": "melancia", "cura": "cura",
	"pedra": "pedra", "garrafa": "garrafa",
}

const FUNDO := Color(0.066, 0.055, 0.047, 0.84)
const FUNDO_FORTE := Color(0.066, 0.055, 0.047, 0.95)
const FUNDO_CLARO := Color(0.16, 0.135, 0.115, 0.92)
const BORDA := Color(0.909, 0.886, 0.839, 0.2)
const CREME := Color("e8e2d6")
const APAGADO := Color("9a9388")
const ESCURO := Color("5c564e")
const AMBAR := Color("e8b061")
const AMBAR_CLARO := Color("f6d79a")
const VERMELHO := Color("c0463c")
const VERMELHO_CLARO := Color("e2705f")
const VERDE := Color("8fc08a")
const AZUL := Color("a9cde8")
## A cor do radio: verde-agua de visor, que nao existe em mais nada na tela.
const RADIO := Color("7fd9c4")

static var _caixa: StyleBoxFlat
static var _nitidas := {}

## Um painel de canto arredondado. A caixa e uma so, reaproveitada: o desenho
## sai na hora da chamada, entao mudar a cor a cada quadro nao cria nada.
static func painel(tela: CanvasItem, r: Rect2, fundo := FUNDO, borda := BORDA,
		grossura := 1, raio := 5, sombra := 0) -> void:
	if _caixa == null:
		_caixa = StyleBoxFlat.new()
		_caixa.anti_aliasing = true
	_caixa.bg_color = fundo
	_caixa.border_color = borda
	_caixa.set_border_width_all(grossura)
	_caixa.set_corner_radius_all(raio)
	_caixa.shadow_size = sombra
	_caixa.shadow_color = Color(0.0, 0.0, 0.0, 0.35 * fundo.a)
	tela.draw_style_box(_caixa, r)

## A textura em pixel duro, qualquer que seja o filtro de quem desenha (o
## texto da mesma tela quer filtro liso; o pixel, nao).
static func nitida(textura: Texture2D) -> Texture2D:
	if not _nitidas.has(textura):
		var t := CanvasTexture.new()
		t.diffuse_texture = textura
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_nitidas[textura] = t
	return _nitidas[textura]

## Um icone do atlas, com o canto de cima em `onde`. `escala` inteira.
static func icone(tela: CanvasItem, nome: String, onde: Vector2, escala := 2.0, cor := Color.WHITE) -> void:
	var i: int = ICONE.get(nome, ICONE["caixa"])
	tela.draw_texture_rect_region(nitida(ATLAS), Rect2(onde.round(), Vector2.ONE * CELULA * escala),
		Rect2(i * CELULA, 0.0, CELULA, CELULA), cor)

## O icone de um item pelo nome dele no jogo.
static func icone_do_item(tela: CanvasItem, item: String, onde: Vector2, escala := 2.0, cor := Color.WHITE) -> void:
	icone(tela, ICONE_DO_ITEM.get(item, "caixa"), onde, escala, cor)

## Uma textura em pixel (o sprite de uma arma, um retrato) centrada em `r`,
## na maior escala inteira que couber.
static func pixel_em(tela: CanvasItem, textura: Texture2D, r: Rect2, cor := Color.WHITE, maior_escala := 8.0) -> void:
	if textura == null:
		return
	var t := textura.get_size()
	var escala := clampf(floorf(minf(r.size.x / t.x, r.size.y / t.y)), 1.0, maior_escala)
	var onde := (r.position + (r.size - t * escala) / 2.0).round()
	tela.draw_texture_rect(nitida(textura), Rect2(onde, t * escala), false, cor)

## Texto com contorno escuro, legivel em cima de qualquer chao. `onde` e o
## canto de cima a esquerda da linha. Devolve a largura.
static func texto(tela: CanvasItem, onde: Vector2, o_que: String, tamanho := 16, cor := CREME,
		contorno := 4, alinhar := HORIZONTAL_ALIGNMENT_LEFT, largura := -1.0) -> float:
	var fonte := ThemeDB.fallback_font
	var base := onde + Vector2(0.0, fonte.get_ascent(tamanho))
	if contorno > 0:
		tela.draw_string_outline(fonte, base, o_que, alinhar, largura, tamanho, contorno, Color(0.0, 0.0, 0.0, 0.8 * cor.a))
	tela.draw_string(fonte, base, o_que, alinhar, largura, tamanho, cor)
	return largura_do_texto(o_que, tamanho)

static func largura_do_texto(o_que: String, tamanho := 16) -> float:
	return ThemeDB.fallback_font.get_string_size(o_que, HORIZONTAL_ALIGNMENT_LEFT, -1.0, tamanho).x

static func altura_do_texto(tamanho := 16) -> float:
	return ThemeDB.fallback_font.get_height(tamanho)

## Uma tecla desenhada ("Tab", "M", "E"), com o canto de cima em `onde`.
## Devolve a largura dela, para quem alinha uma fila.
static func tecla(tela: CanvasItem, onde: Vector2, letra: String, tamanho := 12, cor := CREME) -> float:
	var largura := maxf(20.0, largura_do_texto(letra, tamanho) + 12.0)
	var altura := altura_do_texto(tamanho) + 5.0
	var r := Rect2(onde.round(), Vector2(largura, altura))
	# A tecla tem corpo: a base mais escura embaixo e o topo claro por cima.
	painel(tela, Rect2(r.position + Vector2(0.0, 2.0), r.size), Color(0.02, 0.02, 0.02, 0.9 * cor.a), Color(0, 0, 0, 0), 0, 4)
	painel(tela, r, Color(0.23, 0.21, 0.19, 0.96 * cor.a), Color(cor.r, cor.g, cor.b, 0.55 * cor.a), 1, 4)
	texto(tela, r.position + Vector2(0.0, 2.0), letra, tamanho, cor, 0, HORIZONTAL_ALIGNMENT_CENTER, largura)
	return largura

static func largura_da_tecla(letra: String, tamanho := 12) -> float:
	return maxf(20.0, largura_do_texto(letra, tamanho) + 12.0)

## Um slot: a casa quadrada onde mora um icone. Aceso (o que esta na mao, o
## que esta escolhido) ganha moldura ambar e fundo mais claro.
static func slot(tela: CanvasItem, r: Rect2, aceso := false, cor := AMBAR, alfa := 1.0) -> void:
	if aceso:
		painel(tela, r, Color(FUNDO_CLARO.r, FUNDO_CLARO.g, FUNDO_CLARO.b, FUNDO_CLARO.a * alfa),
			Color(cor.r, cor.g, cor.b, alfa), 2, 6, 4)
	else:
		painel(tela, r, Color(FUNDO.r, FUNDO.g, FUNDO.b, FUNDO.a * alfa), Color(BORDA.r, BORDA.g, BORDA.b, BORDA.a * alfa), 1, 6, 3)

## Um paragrafo que quebra em `largura`, com o canto de cima em `onde`.
## Devolve a altura que ocupou.
static func paragrafo(tela: CanvasItem, onde: Vector2, o_que: String, largura: float, tamanho := 14, cor := CREME,
		alinhar := HORIZONTAL_ALIGNMENT_LEFT) -> float:
	var fonte := ThemeDB.fallback_font
	tela.draw_multiline_string(fonte, onde + Vector2(0.0, fonte.get_ascent(tamanho)), o_que, alinhar, largura, tamanho, -1, cor)
	return fonte.get_multiline_string_size(o_que, alinhar, largura, tamanho).y
