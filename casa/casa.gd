extends Control
## O modo Casa, versao beta: ponto e clique em primeira pessoa, no molde de
## *No, I'm Not a Human* (Trioskaz, 2025).
##
## O que veio de la, e por que:
##
##  - **comodos fixos, e os objetos acendem sob o mouse.** Nao se anda: se clica
##    no que se quer usar, e numa porta para ir ao comodo dela;
##  - **a televisao, o radio e o olho magico** da porta da rua;
##  - **caixa de fala preta, letra de maquina, escolha que acende** - e a tela
##    toda em baixa resolucao.
##
## **Sem exame e sem energia (01/12/2026).** Do molde vinham tambem a energia
## por noite (as bolinhas do canto) e o exame por parte do corpo, com close
## recortado. O Joao, jogando: "tira essa mecanica de examinar, deixa a esposa
## com um desenho mais detalhado, mais animada, e faz ela ir piorando com o
## tempo". Sem o exame, que era a unica coisa que gastava, a energia nao
## contava mais nada, e saiu junto. O estado dela esta no desenho (ela e o
## quarto, em 6 degraus) e num texto ao entrar no quarto (casa/ela.gd).
##
## **As fotos entram como sao, sem filtro** (21/10/2026, Joao: "retire o filtro
## azul na parte interna da casa, deixa as imagens assim como estao"). Ate
## entao um shader (filtro.gdshader) lavava a tela num verde-azulado de noite,
## com grao e vinheta; saiu inteiro.
##
## A planta e das fotos da equipe e foi decidida em 16/10/2026 (ver
## comodos.gd): ela fica presa no quarto e ele dorme no sofa da sala.
##
## **A noite da campanha (30/11/2026).** O Joao tirou os documentos do jogo
## ("mata esse esquema de documentos") e a cura passou a sair de tres
## ingredientes que o doutor do hospital manda buscar, um por dia. A casa e
## onde isso se le: a noite abre dizendo o que entrou pela porta (ou o que
## ficou na rua), o radio do Antonio pega a transmissao do doutor - e ela que
## manda o jogador ao hospital, entao toca
## sozinha -, a bancada da cozinha junta os ingredientes, e com a cura em casa
## o quarto oferece da-la. Sairam o estudo de documento (e a energia que ele
## gastava) e os textos entre colchetes, que marcavam o que era da equipe de
## narrativa: **o texto esta escrito, e mora em casa/falas_da_casa.gd** -
## aqui e so quando cada um aparece.
##
## **A casa so le o Travessia**: `campanha`, `missao_feita`, `campanha_avisos`,
## `ingredientes`, `tem_a_cura`, `chegou_hoje`, `ficou_na_rua`. As regras que
## fecham a partida continuam la, sem mudar de ordem: a cura em casa e
## vitoria, e o prazo acaba no ultimo dia.
##
## **A ordem da cura (01/12/2026).** Joao, jogando: "o dialogo da cura nao
## deveria vir no primeiro dia, o jogador nem teve o choque de ver a situacao
## da namorada ainda, ele nao tem uma motivacao tao grande assim pra ir atras
## da cura". A transmissao tocava ao abrir a primeira noite, antes de ele ter
## posto o pe no quarto. Agora:
##
##  - **a primeira noite e dela**: a abertura aponta o quarto, a primeira
##    visita tem texto proprio (Falas.PRIMEIRA_VISITA) e o sofa nao deixa
##    dormir sem ve-la. Fica marcado em `campanha_avisos["viu_ela"]`;
##  - **a transmissao toca na noite em que a missao da farmacia fechou**, a
##    vespera do hospital - quando ela ja piorou um degrau (casa/ela.gd). Quem
##    falha a farmacia espera por ela;
##  - **o radio tem painel proprio** (casa/painel_do_radio.gd), com retrato,
##    onda e voz: "esse texto do radio tem muito pouco destaque".

const Comodos := preload("res://casa/comodos.gd")
const Ela := preload("res://casa/ela.gd")
const Desenho := preload("res://casa/desenho.gd")
const Falas := preload("res://casa/falas_da_casa.gd")
const PainelDoRadio := preload("res://casa/painel_do_radio.gd")

const COR_TEXTO := Color("e3ebe7")
const COR_APAGADA := Color("5f6b67")
const COR_ESCOLHA := Color("4fd8c4")
const COR_CAIXA := Color(0.0, 0.0, 0.0, 0.9)
## Onde a caixa de fala comeca (px da janela de 1280 x 720), e quanto ela
## fica longe do pe da tela quando precisa subir para caber.
const TOPO_DA_CAIXA := 414.0
const FOLGA_DA_CAIXA := 16.0

var comodo := "entrada"

var _desenho: Node2D
var _tela: TextureRect
var _escuro: ColorRect
var _caixa: PanelContainer
var _fala: Label
var _escolhas: VBoxContainer
var _legenda: Label
var _topo: Label
var _radio: Control
var _fonte: SystemFont
## O que acontece quando uma fala SEM escolhas e fechada com um clique.
var _ao_fechar := Callable()
## Se o pensamento de quem sai do quarto ja apareceu nesta noite (uma vez so).
var _saiu_do_quarto := false
## Se ele ja entrou no quarto nesta noite: o estado dela aparece sozinho so na
## primeira entrada; depois, e clicando nela.
var _entrou_no_quarto := false

## O som da casa (20/10/2026, sons do Drive): o ambiente de dentro de fundo -
## o mesmo dos lugares da rua -, o som do botao ao passar o mouse num objeto
## ou numa escolha, a porta ao trocar de comodo e ao sair de manha, e a
## geladeira. A musica (01/12/2026) e o tema dela numa caixinha de musica
## (design/sintetizar_musica.js).
const SOM_DE_PASSAR := "menu/mouse_passar_botao"
const COMODOS_COM_PORTA := ["cozinha", "quarto"]

func _ready() -> void:
	Som.musica("musica/casa")
	Som.ambiente("ambiente_dentro_lugares")
	_montar()
	_desenho.estagio = Ela.estagio(Travessia.dia, Travessia.PRAZO_DA_CURA)
	_desenho.zumbis_na_rua = _zumbis_na_rua()
	_atualizar()
	_falar(a_abertura_diz(), [], _depois_da_abertura)

## O que abre a noite: a linha do dia e o que entrou pela porta. Enquanto ele
## nao viu a Leticia nesta partida, a abertura aponta o quarto - no lugar do
## "da rua nao veio nada", ou depois do que deu errado na rua.
func a_abertura_diz() -> String:
	var voltou := o_que_voltou()
	if falta_ve_la():
		if voltou == Falas.VOLTOU_SEM_NADA:
			voltou = Falas.AINDA_NAO_A_VIU
		else:
			voltou += "\n\n" + Falas.AINDA_NAO_A_VIU
	return _linha_do_dia() + "\n\n" + voltou

## Se ele ainda nao viu a Leticia nesta partida. So vale na campanha: sem ela
## (as ferramentas, que abrem a casa direto) nao ha primeira noite.
func falta_ve_la() -> bool:
	return Travessia.em_campanha() and not Travessia.campanha_avisos.has("viu_ela")

## Fechada a abertura da noite: na noite da transmissao, o radio toca
## sozinho, uma vez so na partida. Nao depende de clicar no radio, porque e
## ela que diz aonde ir amanha - objetivo que se perde num clique opcional
## deixa o jogador sem saber o que fazer.
func _depois_da_abertura() -> void:
	if toca_a_transmissao():
		Travessia.campanha_avisos["transmissao"] = true
		_radio.tocar(Falas.TRANSMISSAO)

## Se esta e a noite da transmissao: a missao da farmacia fechou hoje (a do
## hospital e a de amanha) e ela ainda nao tocou. A segunda metade e a rede:
## se por algum caminho o hospital virou a missao sem ela ter tocado, toca na
## primeira noite em que der.
func toca_a_transmissao() -> bool:
	if Travessia.campanha_avisos.has("transmissao"):
		return false
	return (Travessia.campanha == "farmacia" and Travessia.missao_feita) \
		or (Travessia.campanha == "hospital" and not Travessia.missao_feita)

# ------------------------------------------------------------------ a tela

func _montar() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_fonte = SystemFont.new()
	_fonte.font_names = PackedStringArray(["Consolas", "Lucida Console", "Courier New", "Monospace"])

	# 1280 x 720, o tamanho da janela: as fotos (casa/arte/) entram 1:1, e o
	# desenho a 4x tem na tela a mesma grossura de traco de antes.
	var quadro := SubViewport.new()
	quadro.size = Vector2i(Comodos.TELA * 4.0)
	quadro.disable_3d = true
	quadro.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(quadro)
	_desenho = Desenho.new()
	_desenho.scale = Vector2(4, 4)
	quadro.add_child(_desenho)

	_tela = TextureRect.new()
	_tela.texture = quadro.get_texture()
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tela.stretch_mode = TextureRect.STRETCH_SCALE
	_tela.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tela)

	_escuro = ColorRect.new()
	_escuro.color = Color.BLACK
	_escuro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_escuro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_escuro.modulate.a = 0.0
	add_child(_escuro)

	_topo = _rotulo(14, Color(COR_TEXTO, 0.7))
	_topo.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_topo.position = Vector2(-340, 18)
	_topo.size = Vector2(320, 20)
	_topo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_topo)

	_legenda = _rotulo(17, COR_TEXTO)
	_legenda.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_legenda.position = Vector2(-300, -54)
	_legenda.size = Vector2(600, 24)
	_legenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_legenda.add_theme_color_override("font_shadow_color", Color.BLACK)
	_legenda.add_theme_constant_override("shadow_offset_x", 2)
	_legenda.add_theme_constant_override("shadow_offset_y", 2)
	add_child(_legenda)

	_caixa = PanelContainer.new()
	_caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caixa.position = Vector2(756, TOPO_DA_CAIXA)
	_caixa.custom_minimum_size = Vector2(484, 0)
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = COR_CAIXA
	fundo.set_content_margin_all(16)
	_caixa.add_theme_stylebox_override("panel", fundo)
	add_child(_caixa)
	var coluna := VBoxContainer.new()
	coluna.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coluna.add_theme_constant_override("separation", 12)
	_caixa.add_child(coluna)
	_fala = _rotulo(17, COR_TEXTO)
	_fala.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fala.custom_minimum_size = Vector2(452, 0)
	coluna.add_child(_fala)
	_escolhas = VBoxContainer.new()
	_escolhas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_escolhas.add_theme_constant_override("separation", 6)
	coluna.add_child(_escolhas)

	# O radio, por cima de tudo.
	_radio = PainelDoRadio.new(_fonte)
	add_child(_radio)

func _rotulo(tamanho: int, cor: Color) -> Label:
	var rotulo := Label.new()
	rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotulo.add_theme_font_override("font", _fonte)
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	return rotulo

func _atualizar() -> void:
	_desenho.comodo = comodo
	_desenho.ingredientes = Travessia.ingredientes.duplicate()
	var faltam := Travessia.dias_restantes()
	_topo.text = "noite do dia %d   ·   %s" % [
		Travessia.dia,
		"último dia" if faltam == 0 else ("falta 1 dia" if faltam == 1 else "faltam %d dias" % faltam),
	]

# ------------------------------------------------------------------ a fala

## Abre a caixa de fala. Sem `opcoes`, um clique em qualquer lugar fecha e
## chama `ao_fechar`. Cada opcao e { texto, acao: Callable, apagada: bool }.
func _falar(texto: String, opcoes: Array = [], ao_fechar := Callable()) -> void:
	_fala.text = texto
	for velho in _escolhas.get_children():
		_escolhas.remove_child(velho)
		velho.queue_free()
	for opcao in opcoes:
		_escolhas.add_child(_botao(opcao))
	_ao_fechar = ao_fechar
	_caixa.visible = true
	_caixa.reset_size()
	# A caixa sobe quando nao cabe embaixo (o texto da primeira visita ao
	# quarto, ou o estado dela com tres escolhas).
	_caixa.position.y = minf(TOPO_DA_CAIXA, Comodos.TELA.y * 4.0 - FOLGA_DA_CAIXA - _caixa.size.y)
	_legenda.text = ""
	_desenho.destaque = ""

func _botao(opcao: Dictionary) -> Button:
	var botao := Button.new()
	botao.text = opcao["texto"]
	botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
	botao.disabled = opcao.get("apagada", false)
	botao.focus_mode = Control.FOCUS_NONE
	botao.add_theme_font_override("font", _fonte)
	botao.add_theme_font_size_override("font_size", 16)
	botao.add_theme_color_override("font_color", COR_TEXTO)
	botao.add_theme_color_override("font_hover_color", Color.BLACK)
	botao.add_theme_color_override("font_pressed_color", Color.BLACK)
	botao.add_theme_color_override("font_disabled_color", COR_APAGADA)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.05, 0.07, 0.06, 1.0)
	normal.border_color = Color(COR_TEXTO, 0.35)
	normal.set_border_width_all(1)
	normal.set_content_margin_all(8)
	var aceso := normal.duplicate() as StyleBoxFlat
	aceso.bg_color = COR_ESCOLHA
	aceso.border_color = COR_ESCOLHA
	var apagado := normal.duplicate() as StyleBoxFlat
	apagado.border_color = Color(COR_APAGADA, 0.4)
	botao.add_theme_stylebox_override("normal", normal)
	botao.add_theme_stylebox_override("hover", aceso)
	botao.add_theme_stylebox_override("pressed", aceso)
	botao.add_theme_stylebox_override("disabled", apagado)
	botao.mouse_entered.connect(func() -> void:
		if not botao.disabled:
			Som.tocar(SOM_DE_PASSAR, 1.0, 1))
	var acao: Callable = opcao["acao"]
	botao.pressed.connect(func() -> void:
		_fechar_fala()
		acao.call())
	return botao

func _fechar_fala() -> void:
	_caixa.visible = false
	_desenho.olho_magico = false

func _nada() -> void:
	pass

# ---------------------------------------------------------------- o mouse

func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion:
		_passar(evento.position)
	elif evento is InputEventMouseButton and evento.pressed \
			and evento.button_index == MOUSE_BUTTON_LEFT:
		# Com o radio aberto o clique e dele: completa a linha ou passa adiante.
		if _radio.aberto:
			_radio.clique()
			return
		if _caixa.visible:
			if _escolhas.get_child_count() == 0:
				var depois := _ao_fechar
				_fechar_fala()
				if depois.is_valid():
					depois.call()
			return
		var ponto := Comodos.ponto_em(comodo, _na_tela(evento.position))
		if not ponto.is_empty():
			_clicar(ponto)

## De pixel da janela para a grade de 320 x 180.
func _na_tela(pos: Vector2) -> Vector2:
	return pos / size * Comodos.TELA

func _passar(pos: Vector2) -> void:
	if _caixa.visible or _radio.aberto:
		return
	var ponto := Comodos.ponto_em(comodo, _na_tela(pos))
	# Soa so ao acender um objeto novo, nao a cada pixel em cima dele.
	if not ponto.is_empty() and ponto["id"] != _desenho.destaque:
		Som.tocar(SOM_DE_PASSAR, 1.0, 1)
	_desenho.destaque = ponto.get("id", "")
	_legenda.text = ponto.get("nome", "")
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if not ponto.is_empty() else Control.CURSOR_ARROW

func _clicar(ponto: Dictionary) -> void:
	if ponto.has("vai"):
		_ir(ponto["vai"])
		return
	match ponto["id"]:
		"porta_da_rua": _porta_da_rua()
		"olho_magico": _olho_magico()
		"tv": _televisao()
		"radio": _radio.tocar(o_radio_diz())
		"geladeira": _geladeira()
		"bancada": _bancada()
		"foto": _falar(Falas.FOTO)
		"sofa": _sofa()
		"ela": _ela()

## Troca de comodo com um piscar de preto, como porta que abre.
func _ir(destino: String) -> void:
	# Virar na sala ou ir ao corredor nao passa por porta; entrar e sair da
	# cozinha e do quarto, sim.
	if destino in COMODOS_COM_PORTA or comodo in COMODOS_COM_PORTA:
		Som.tocar("porta", randf_range(0.95, 1.05), 1)
	var saindo_do_quarto := comodo == "quarto" and destino != "quarto"
	comodo = destino
	_desenho.destaque = ""
	_legenda.text = ""
	_atualizar()
	_escuro.modulate.a = 1.0
	create_tween().tween_property(_escuro, "modulate:a", 0.0, 0.3)
	# O que ele pensa ao fechar a porta dela: uma vez por noite, e so
	# enquanto a cura nao veio.
	if saindo_do_quarto and not _saiu_do_quarto and not Travessia.tem_a_cura:
		_saiu_do_quarto = true
		_falar(Falas.SAINDO_DO_QUARTO)
	if destino == "quarto":
		_ao_entrar_no_quarto()

## Entrar no quarto: ela vira o rosto (casa/desenho.gd) e, na primeira entrada
## da noite, a casa diz como ela esta hoje - o que antes ficava atras do
## exame. A primeira entrada da partida e a do choque, com texto proprio.
func _ao_entrar_no_quarto() -> void:
	_desenho.entrou_no_quarto()
	if falta_ve_la():
		Travessia.campanha_avisos["viu_ela"] = true
		_entrou_no_quarto = true
		_falar(Falas.PRIMEIRA_VISITA)
	elif not _entrou_no_quarto:
		_entrou_no_quarto = true
		_falar(como_ela_esta())

## O estado dela hoje, em texto (casa/ela.gd).
func como_ela_esta() -> String:
	return Ela.ESTADO[_desenho.estagio]

# ------------------------------------------------------------ os objetos

func _porta_da_rua() -> void:
	_falar("A porta da rua, trancada por dentro. Só se abre de manhã, para sair.")

## Quantos se ve pelo olho magico. So o que da para ver da porta, e nao a
## contagem da rua - a casa nao conhece a rua, conhece o Travessia.
func _zumbis_na_rua() -> int:
	return clampi(2 + Travessia.dia / 2, 2, 16)

func _olho_magico() -> void:
	_desenho.olho_magico = true
	var n := _zumbis_na_rua()
	_falar("Pelo olho mágico, a rua. Dá para contar %d deles daqui." % n)

## O boletim da noite, um por dia; o ultimo fica.
func _televisao() -> void:
	_desenho.tv_ligada = true
	_falar(a_tv_diz())

func a_tv_diz() -> String:
	return Falas.TV[clampi(Travessia.dia - 1, 0, Falas.TV.size() - 1)]

## Se ele ja conhece o doutor: a missao do hospital fechou (hoje ou antes).
## Dai em diante ele sabe a receita, e o doutor divide o radio com o Antonio.
func conhece_o_doutor() -> bool:
	var hospital := Travessia.MISSOES.find("hospital")
	var agora := Travessia.MISSOES.find(Travessia.campanha)
	return agora > hospital or (agora == hospital and Travessia.missao_feita)

## Se o doutor ja ficou com os tres ingredientes: a missao da entrega so vira
## a corrente com os tres em casa, entao na entrega sem eles (e sem a cura) e
## porque ele ja os recebeu - e a dose que fez se perdeu no caminho.
func _o_doutor_ja_recebeu() -> bool:
	return Travessia.campanha == "entrega" and not Travessia.tem_os_ingredientes() \
		and not Travessia.tem_a_cura

## O radio da sala, conforme onde a campanha esta: so chiado antes dela (ele
## nem tem o radio do Antonio), a gravacao do doutor ate conhece-lo, os dois
## dividindo o canal nas noites dos ingredientes (um trecho por ingrediente
## que ja chegou; o ultimo fica), a vespera com os tres em casa, e a cura.
## Antes da transmissao (a missao da farmacia por fazer) so o Antonio fala
## nele. Devolve a fala como lista de [quem, linha], para o painel do radio.
func o_radio_diz() -> Array:
	if not Travessia.em_campanha():
		return Falas.RADIO_ESTATICA
	if Travessia.tem_a_cura:
		return Falas.RADIO_COM_A_CURA
	if Travessia.tem_os_ingredientes() or Travessia.campanha == "entrega":
		return Falas.RADIO_VESPERA
	if not conhece_o_doutor():
		if not Travessia.campanha_avisos.has("transmissao"):
			return Falas.RADIO_SO_O_ANTONIO[Travessia.dia % Falas.RADIO_SO_O_ANTONIO.size()]
		return Falas.RADIO_ANTES_DO_DOUTOR[Travessia.dia % Falas.RADIO_ANTES_DO_DOUTOR.size()]
	return Falas.RADIO_DOS_DOIS[mini(Travessia.ingredientes.size(), Falas.RADIO_DOS_DOIS.size() - 1)]

## A geladeira. Ate 30/09/2026 listava o que veio da rua e ficou guardado;
## desde 30/11/2026 so muda com a melancia em casa.
## O som da geladeira e o mesmo ao abrir e ao fechar: fecha quando a fala
## fecha.
func _geladeira() -> void:
	Som.tocar("geladeira")
	_falar(a_geladeira_diz(), [], Som.tocar.bind("geladeira"))

func a_geladeira_diz() -> String:
	return Falas.GELADEIRA_COM_A_MELANCIA if "melancia" in Travessia.ingredientes else Falas.GELADEIRA_VAZIA

## A bancada da cozinha, onde os ingredientes esperam o dia da entrega. Era
## "a pesquisa", com os documentos para estudar, ate 30/11/2026. Nao tem
## escolha: e so olhar o que ja chegou e o que falta.
func _bancada() -> void:
	_falar(a_bancada_diz())

func a_bancada_diz() -> String:
	if Travessia.tem_a_cura:
		return Falas.BANCADA_COM_A_CURA
	if not Travessia.em_campanha():
		return Falas.BANCADA_VAZIA
	if _o_doutor_ja_recebeu():
		return Falas.BANCADA_DEPOIS_DA_ENTREGA
	if not conhece_o_doutor():
		return Falas.BANCADA_SEM_RECEITA
	if Travessia.tem_os_ingredientes():
		return Falas.BANCADA_COMPLETA
	var faltam := _lista(Travessia.ingredientes_que_faltam())
	if Travessia.ingredientes.is_empty():
		return Falas.BANCADA_COM_A_RECEITA % faltam
	# Na ordem da receita, e nao na que chegaram.
	var tem: Array[String] = []
	for ingrediente in Travessia.INGREDIENTES:
		if ingrediente in Travessia.ingredientes:
			tem.append(ingrediente)
	return Falas.BANCADA_COM_INGREDIENTES % [_lista(tem), faltam]

## Uma lista de itens numa frase: "a agua benta, a cachaca do Ze e a
## melancia". O item sem nome de frase (nao deveria haver) sai como e.
func _lista(itens: Array) -> String:
	var nomes := PackedStringArray()
	for item in itens:
		nomes.append(Falas.NOME_NA_FRASE.get(item, item))
	if nomes.size() <= 1:
		return "" if nomes.is_empty() else nomes[0]
	return ", ".join(nomes.slice(0, nomes.size() - 1)) + " e " + nomes[nomes.size() - 1]

## Dar a cura a ela: do quarto ou do sofa, que leva ao quarto. O texto, e no
## clique que o fecha, a vitoria.
func _dar_a_cura() -> void:
	if comodo != "quarto":
		_ir("quarto")
	_falar(Falas.CURA_DADA, [], _terminar_a_cura)

func _terminar_a_cura() -> void:
	Travessia.acabar_o_jogo(Travessia.Desfecho.VITORIA)

## O sofa da sala, onde ele dorme (16/10/2026: o quarto e dela). Enquanto ele
## nao a viu nesta partida, o sofa manda ao quarto: a primeira noite e dela.
func _sofa() -> void:
	if oferece_terminar_a_cura():
		_falar(Falas.SOFA_COM_A_CURA, [
			{ "texto": Falas.DAR_A_CURA, "acao": _dar_a_cura },
			{ "texto": "Ainda não", "acao": _nada },
		])
		return
	if falta_ve_la():
		_falar(Falas.SOFA_ANTES_DE_VE_LA)
		return
	if Travessia.e_o_ultimo_dia():
		_falar("Hoje era o último dia do prazo. Se dormir, acabou.", [
			{ "texto": "Dormir", "acao": encerrar_a_noite },
			{ "texto": "Ainda não", "acao": _nada },
		])
		return
	_falar("Dormir até de manhã?", [
		{ "texto": "Dormir", "acao": encerrar_a_noite },
		{ "texto": "Ainda não", "acao": _nada },
	])

## Clicar nela: como ela esta hoje e o que da para fazer - falar com ela, que
## nao custa nada (casa/ela.gd), e dar a cura, quando ela ja chegou em casa.
func _ela() -> void:
	var opcoes := []
	if oferece_terminar_a_cura():
		opcoes.append({ "texto": Falas.DAR_A_CURA, "acao": _dar_a_cura })
	opcoes.append({ "texto": Falas.FALAR_COM_ELA, "acao": _falar_com_ela })
	opcoes.append({ "texto": Falas.SAIR_DE_PERTO, "acao": _nada })
	_falar(como_ela_esta(), opcoes)

func _falar_com_ela() -> void:
	_falar(Ela.CONVERSA[_desenho.estagio])

# ------------------------------------------------------ as regras da noite

## Se a casa oferece dar a cura agora: ela ja entrou em casa. A regra e do
## Travessia.
func oferece_terminar_a_cura() -> bool:
	return Travessia.a_cura_esta_pronta()

## Fim da noite. **A ordem das tres regras e o que decide a partida**, e e a
## mesma desde o lugar reservado: a vitoria vem antes do prazo (cura pronta no
## ultimo dia e cura a tempo), e so depois o prazo se esgota.
func encerrar_a_noite() -> void:
	if Travessia.a_cura_esta_pronta():
		Travessia.acabar_o_jogo(Travessia.Desfecho.VITORIA)
		return
	if Travessia.e_o_ultimo_dia():
		Travessia.acabar_o_jogo(Travessia.Desfecho.PRAZO_ESGOTADO)
		return
	Som.tocar("porta")
	Travessia.sair_para_a_rua()

## A linha que abre a noite: como o dia acabou e quanto falta.
func _linha_do_dia() -> String:
	var faltam := Travessia.dias_restantes()
	var quanto := "Hoje era o último dia."
	if faltam == 1:
		quanto = "Falta 1 dia para o prazo."
	elif faltam > 1:
		quanto = "Faltam %d dias para o prazo." % faltam
	var como := "Você trancou a porta."
	match Travessia.fim_do_dia:
		Travessia.FimDoDia.AMANHECEU_NA_RUA:
			como = "Amanheceu com você na rua."
		Travessia.FimDoDia.SEM_VIDA:
			como = "Você não aguentou o dia."
	return "Dia %d. %s %s" % [Travessia.dia, como, quanto]

## O que entrou em casa hoje - ou o que ficou na rua, se o dia acabou mal.
## So le o Travessia (as ferramentas chamam sem a casa estar na arvore).
##
## O que fica na rua volta para onde estava: no dia seguinte a missao repete
## e o item esta de novo no lugar dele (rua/campanha.gd) - e o que o texto
## avisa, para o dia perdido nao parecer partida perdida.
func o_que_voltou() -> String:
	if Travessia.fim_do_dia != Travessia.FimDoDia.PELA_PORTA:
		if Travessia.ficou_na_rua.is_empty():
			return Falas.FICOU_NA_RUA_NADA
		return Falas.FICOU_NA_RUA % _lista(Travessia.ficou_na_rua)
	if Travessia.CURA in Travessia.chegou_hoje:
		return Falas.VOLTOU_COM_A_CURA
	var trouxe: Array[String] = []
	for item in Travessia.chegou_hoje:
		if item in Travessia.INGREDIENTES:
			trouxe.append(item)
	# Mais de um de uma vez so acontece no dia da entrega, quando ele sai com
	# os tres e volta sem chegar ao doutor.
	if trouxe.size() > 1:
		return Falas.VOLTOU_COM_OS_INGREDIENTES
	if trouxe.size() == 1:
		return Falas.VOLTOU_COM % _lista(trouxe)
	# As missoes que fecham longe de casa: nada entra pela porta, mas o dia
	# valeu.
	if Travessia.missao_feita:
		match Travessia.campanha:
			"farmacia": return Falas.VOLTOU_DA_FARMACIA
			"hospital": return Falas.VOLTOU_DO_HOSPITAL
	return Falas.VOLTOU_SEM_NADA
