extends CanvasLayer
## O retorno ao jogador (30/11/2026): o que a tela e o som dizem quando ele
## consegue alguma coisa. Ate aqui pegar o item da missao e fechar a missao do
## dia so mudavam o texto do objetivo, la em cima - o momento que o dia inteiro
## persegue passava sem marca nenhuma. E o reforco positivo que a disciplina
## cobra ("boas praticas de game design"), e o que o jogador sente como "deu
## certo".
##
## **So escuta, nao muda regra nenhuma.** Quem decide o que e missao, o que
## entra na mochila e quando o dia esta ganho continua sendo a campanha
## (rua/campanha.gd), a mochila e o Travessia; este no so reage:
##
##  - **item de missao entrou na mochila** (o `guardou` dela, com o que nao e
##    bala nem pedra nem garrafa): um som curto e o nome do item subindo e
##    sumindo por cima do jogador ("+ agua benta"). Vale para o pepperoni do
##    tutorial tambem;
##  - **a missao do dia fechou na rua** (`Travessia.missao_feita` virou `true`
##    com a rua aberta: a farmacia, o hospital): uma faixa no meio da tela por
##    uns dois segundos, "Missao cumprida", com o som de fecho. Nas missoes que
##    fecham na porta de casa (os ingredientes) nao ha rua para mostrar a
##    faixa: fica so o som, que atravessa para a casa;
##  - **a cura entrou na mochila**: a mesma faixa, maior ("A cura");
##  - **uma arma nova** em `Travessia.armas` (a Doze, na manha da cachaca): o
##    som de engatilhar que ja existia.
##
## Os tres ingredientes que saem de casa na mochila no dia da entrega nao sao
## achado: nao tem retorno.
##
## Os sons `retorno/achou` e `retorno/missao` sao marcadores sintetizados
## (design/sintetizar_retorno.js), ate a equipe de som trocar.

const Construcao := preload("res://rua/construcao.gd")
const Arma := preload("res://rua/arma.gd")
const Interface := preload("res://rua/interface.gd")

const SOM_DE_ACHAR := "retorno/achou"
const SOM_DE_FECHO := "retorno/missao"
const SOM_DE_ESCOPETA := "armas/carregando_12"
const SOM_DE_ARMA := "armas/engatilhando_pistola"

const TEXTO_DA_MISSAO := "Missão cumprida"
const TEXTO_DE_VOLTAR := "volte para casa antes de escurecer"
const TEXTO_DA_CURA := "A cura"
const TEXTO_DE_LEVAR := "leve para casa"

## O nome do item por cima do jogador: quanto acima do meio dele nasce, quanto
## sobe e quanto dura (px de tela e segundos). Dois ao mesmo tempo se empilham.
const ACIMA_DO_JOGADOR := 74.0
const SUBIDA := 40.0
const SEGUNDOS_DO_TEXTO := 1.7
## O nome nasce maior e assenta: e o que da peso a "peguei" (01/12/2026).
const SEGUNDOS_DO_PULO := 0.18
const PULO := 0.4
const ENTRE_TEXTOS := 24.0
const COR_DO_ITEM := Color("e8b061")

## A faixa: onde fica (fracao da altura da tela), e quanto leva para entrar,
## ficar e sair.
const ALTURA_DA_FAIXA := 0.3
const FAIXA_ENTRA := 0.25
const FAIXA_FICA := 2.0
const FAIXA_SAI := 0.6
const COR_DA_FAIXA := Color(0.047, 0.039, 0.035, 0.62)
const COR_DO_TITULO := Color("e8d6a8")
const COR_DO_SUBTITULO := Color("b9ad98")

## Quantas vezes cada retorno disparou (as ferramentas de conferencia leem).
var itens_anunciados := 0
var faixas := 0
var armas_anunciadas := 0

var _jogador: Node2D
## Os nomes subindo agora: [{ "no": Label, "tempo": float }].
var _textos: Array[Dictionary] = []
var _faixa: Control
var _titulo: Label
var _subtitulo: Label
## Ha quanto tempo a faixa esta na tela; negativo, nao ha faixa.
var _tempo_da_faixa := -1.0
var _missao_vista := false
var _armas_vistas := 0

func _ready() -> void:
	# Na camada da HUD, por cima dela (vem depois na cena) e **por baixo da
	# mochila aberta** (camada 2): ate 01/12/2026 era a 2, e o "+ item" e a
	# faixa "Missao cumprida" saiam por cima da mochila de quem a abria logo
	# depois de pegar o item, tapando os slots.
	layer = 1
	_missao_vista = Travessia.missao_feita
	_armas_vistas = Travessia.armas.size()
	_montar_a_faixa()
	_jogador = get_tree().get_first_node_in_group("jogador") as Node2D
	var mochila := get_tree().get_first_node_in_group("mochila")
	if mochila != null and mochila.has_signal("guardou"):
		mochila.guardou.connect(_ao_guardar)
	Travessia.chegou_em_casa.connect(_ao_chegar_em_casa)

func _process(delta: float) -> void:
	if not is_instance_valid(_jogador):
		_jogador = get_tree().get_first_node_in_group("jogador") as Node2D
	# A missao do dia fechou com a rua aberta.
	if Travessia.missao_feita and not _missao_vista:
		_missao_vista = true
		_mostrar_a_faixa(TEXTO_DA_MISSAO, TEXTO_DE_VOLTAR, false)
	elif not Travessia.missao_feita:
		_missao_vista = false
	# Uma arma nova.
	while _armas_vistas < Travessia.armas.size():
		_anunciar_a_arma(Travessia.armas[_armas_vistas])
		_armas_vistas += 1
	_armas_vistas = mini(_armas_vistas, Travessia.armas.size())
	_subir_os_textos(delta)
	_passar_a_faixa(delta)

# --- o item de missao -------------------------------------------------------

## Ligado no `guardou` da mochila: tudo o que entra nela ou no cinto passa por
## aqui, e so o item de missao tem retorno.
func _ao_guardar(achado: String) -> void:
	if not Construcao.e_item_de_missao(achado):
		return
	if achado == Travessia.CURA:
		_mostrar_a_faixa(TEXTO_DA_CURA, TEXTO_DE_LEVAR, true)
		return
	# No dia da entrega os tres ingredientes saem de casa na mochila: nao foram
	# achados hoje.
	if Travessia.campanha == "entrega" and achado in Travessia.INGREDIENTES:
		return
	itens_anunciados += 1
	Som.tocar(SOM_DE_ACHAR, 1.0, 1)
	_subir("+ " + achado, achado)

## `item`, quando vem, poe o icone dele (rua/interface.gd, 01/12/2026) a
## esquerda do nome: o que entrou na mochila se reconhece pela figura, a mesma
## que aparece no canto da HUD e na mochila aberta.
func _subir(texto: String, item := "") -> void:
	var no := Label.new()
	no.text = texto
	no.add_theme_font_size_override("font_size", 20)
	no.add_theme_color_override("font_color", COR_DO_ITEM)
	no.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	no.add_theme_constant_override("outline_size", 5)
	no.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if item != "":
		var figura := TextureRect.new()
		var recorte := AtlasTexture.new()
		recorte.atlas = Interface.ATLAS
		var celula := float(Interface.CELULA)
		var qual: int = Interface.ICONE[Interface.ICONE_DO_ITEM.get(item, "caixa")]
		recorte.region = Rect2(qual * celula, 0.0, celula, celula)
		figura.texture = recorte
		figura.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		figura.mouse_filter = Control.MOUSE_FILTER_IGNORE
		figura.size = Vector2.ONE * celula * 2.0
		figura.position = Vector2(-celula * 2.0 - 6.0, -2.0)
		no.add_child(figura)
	add_child(no)
	_textos.append({ "no": no, "tempo": 0.0 })
	_subir_os_textos(0.0)

func textos_no_ar() -> int:
	return _textos.size()

## Cada nome sobe e some por cima do jogador, acompanhando ele na tela.
func _subir_os_textos(delta: float) -> void:
	var onde := _jogador_na_tela()
	var i := 0
	while i < _textos.size():
		var texto: Dictionary = _textos[i]
		var no := texto["no"] as Label
		texto["tempo"] = float(texto["tempo"]) + delta
		var f := float(texto["tempo"]) / SEGUNDOS_DO_TEXTO
		if f >= 1.0:
			no.queue_free()
			_textos.remove_at(i)
			continue
		# Os mais novos nascem embaixo; os de antes ja subiram.
		var acima := ACIMA_DO_JOGADOR + SUBIDA * f + ENTRE_TEXTOS * float(_textos.size() - 1 - i)
		var tamanho := no.get_minimum_size()
		no.position = onde + Vector2(-tamanho.x / 2.0, -acima)
		no.pivot_offset = tamanho / 2.0
		var novo := clampf(float(texto["tempo"]) / SEGUNDOS_DO_PULO, 0.0, 1.0)
		no.scale = Vector2.ONE * (1.0 + PULO * (1.0 - novo) * (1.0 - novo))
		no.modulate.a = 1.0 if f < 0.6 else 1.0 - (f - 0.6) / 0.4
		i += 1

func _jogador_na_tela() -> Vector2:
	if not is_instance_valid(_jogador):
		return get_viewport().get_visible_rect().size / 2.0
	return get_viewport().get_canvas_transform() * _jogador.global_position

# --- a faixa ----------------------------------------------------------------

func _montar_a_faixa() -> void:
	_faixa = Control.new()
	_faixa.name = "Faixa"
	_faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_faixa.anchor_left = 0.0
	_faixa.anchor_right = 1.0
	_faixa.anchor_top = ALTURA_DA_FAIXA
	_faixa.anchor_bottom = ALTURA_DA_FAIXA
	_faixa.offset_top = -44.0
	_faixa.offset_bottom = 44.0
	_faixa.visible = false
	add_child(_faixa)
	var fundo := ColorRect.new()
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.color = COR_DA_FAIXA
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_faixa.add_child(fundo)
	var coluna := VBoxContainer.new()
	coluna.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	coluna.alignment = BoxContainer.ALIGNMENT_CENTER
	coluna.add_theme_constant_override("separation", 2)
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_faixa.add_child(coluna)
	_titulo = Label.new()
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.add_theme_color_override("font_color", COR_DO_TITULO)
	_titulo.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	_titulo.add_theme_constant_override("outline_size", 5)
	coluna.add_child(_titulo)
	_subtitulo = Label.new()
	_subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitulo.add_theme_font_size_override("font_size", 16)
	_subtitulo.add_theme_color_override("font_color", COR_DO_SUBTITULO)
	_subtitulo.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	_subtitulo.add_theme_constant_override("outline_size", 4)
	coluna.add_child(_subtitulo)

func _mostrar_a_faixa(titulo: String, subtitulo: String, grande: bool) -> void:
	faixas += 1
	_titulo.text = titulo
	_titulo.add_theme_font_size_override("font_size", 36 if grande else 28)
	_subtitulo.text = subtitulo
	_tempo_da_faixa = 0.0
	_faixa.modulate.a = 0.0
	_faixa.visible = true
	Som.tocar(SOM_DE_FECHO, 1.0, 1)

func faixa_na_tela() -> bool:
	return _faixa.visible

func _passar_a_faixa(delta: float) -> void:
	if _tempo_da_faixa < 0.0:
		return
	_tempo_da_faixa += delta
	var t := _tempo_da_faixa
	if t < FAIXA_ENTRA:
		_faixa.modulate.a = t / FAIXA_ENTRA
	elif t < FAIXA_ENTRA + FAIXA_FICA:
		_faixa.modulate.a = 1.0
	elif t < FAIXA_ENTRA + FAIXA_FICA + FAIXA_SAI:
		_faixa.modulate.a = 1.0 - (t - FAIXA_ENTRA - FAIXA_FICA) / FAIXA_SAI
	else:
		_faixa.visible = false
		_tempo_da_faixa = -1.0

## O dia acabou pela porta e a mochila ja entregou (ela escuta este sinal
## antes: vem antes na cena). Se foi isso que fechou a missao - o ingrediente
## do dia, a cura -, a rua esta fechando e nao ha onde por a faixa: fica o som
## de fecho, que o Som leva para dentro de casa.
func _ao_chegar_em_casa() -> void:
	if Travessia.missao_feita and not _missao_vista:
		_missao_vista = true
		Som.tocar(SOM_DE_FECHO, 1.0, 1)

# --- a arma nova --------------------------------------------------------------

func _anunciar_a_arma(qual: String) -> void:
	armas_anunciadas += 1
	var escopeta: bool = Arma.ARMAS.get(qual, {}).get("classe", "") == "escopeta"
	Som.tocar(SOM_DE_ESCOPETA if escopeta else SOM_DE_ARMA, 1.0, 1)
