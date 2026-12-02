extends CanvasLayer
## A pausa (30/11/2026). Ate aqui o Esc so fechava a mochila e o mapa: nao
## havia como parar o jogo no meio do dia, rever os controles, baixar o som ou
## sair da partida sem fechar a janela.
##
## **Esc abre e fecha** um menu por cima do jogo parado, na rua e na casa (nao
## no titulo, na cena inicial nem no fim de jogo, que tem o Esc deles):
## Continuar, Volume, Como se joga, Voltar ao titulo e Sair do jogo. Setas
## escolhem, Enter confirma - e o mouse tambem.
##
## Autoload (project.godot), como a anotacao: vale em qualquer cena sem que
## nenhuma delas precise conhece-la. Monta a tela na primeira vez que abre.
##
## ## O que "parar" quer dizer aqui
##
##  - **a arvore para** (`get_tree().paused`), e com ela o jogador, os zumbis
##    e o relogio;
##  - **o tempo para** (`Engine.time_scale = 0`): o tutorial e a campanha
##    rodam com a arvore parada (PROCESS_MODE_ALWAYS, porque a fala de perto
##    para o jogo e eles esperam por ela) e contam o roteiro por timer e por
##    quadro de fisica - sem isto, pausar no meio da cena de abertura deixava
##    o roteiro andar sozinho com os bonecos parados. Com o tempo em zero, timer
##    nao vence e quadro de fisica nao vem: ao fechar, tudo continua de onde
##    estava;
##  - **a caixa de fala espera** (rua/caixa_de_fala.gd olha `aberta`): a linha
##    nao e escrita, o E nao avanca a conversa por tras do menu e a voz cala.
##
## Ao fechar, a arvore volta **ao estado em que estava ao abrir**, e nao a
## "rodando": a fala de perto tambem para a arvore, e abrir a pausa no meio de
## uma conversa nao pode soltar o jogo debaixo dela.
##
## O Esc que fecha a mochila ou o mapa e delas: com uma das duas abertas a
## pausa nao abre (o `_input` daqui vem antes do `_unhandled_input` delas, e
## ve a tela ainda aberta).
##
## O **volume** e do barramento mestre, de 0 a 10, e fica guardado em
## `user://opcoes.cfg` de uma sessao para a outra.

const TelaDaMochila := preload("res://rua/tela_da_mochila.gd")
const TelaDoMapa := preload("res://rua/tela_do_mapa.gd")
const Salvamento := preload("res://salvamento.gd")

## As cenas em que o Esc pausa.
const CENAS := ["res://rua/rua.tscn", "res://casa/casa.tscn"]

## De onde vem o tema dos botoes e o texto de "como se joga": a tela de
## titulo. Um texto so, num lugar so - quem mudar la muda aqui.
const CENA_DO_TITULO := "res://titulo.tscn"
const TEMA_NO_TITULO := "Conteudo"
const TEXTO_NO_TITULO := "Conteudo/ComoSeJoga/Texto"
const FONTE_DO_TITULO := "res://arte/titulo/Creepster-Regular.ttf"

const OPCOES := "user://opcoes.cfg"
const VOLUME_CHEIO := 10

const COR_DO_FUNDO := Color(0.047, 0.039, 0.035, 0.82)
const COR_DO_NOME := Color("e8b061")
const COR_DO_TEXTO := Color("d8cbb6")
const COR_DO_RODAPE := Color("8a7f70")
const SOM_DE_PASSAR := "menu/mouse_passar_botao"

## Se o menu esta aberto. A caixa de fala le.
var aberta := false

## So para as ferramentas de conferencia, que nao rodam com a rua como cena
## principal: liga a pausa em qualquer cena.
var sempre_vale := false

var _volume := VOLUME_CHEIO
var _estava_parado := false
var _escala_do_tempo := 1.0

var _tela: Control
var _principal: VBoxContainer
var _como_se_joga: VBoxContainer
var _confirma: VBoxContainer
var _nivel: Label
var _pergunta: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 90
	_ler_as_opcoes()
	_aplicar_o_volume()

## Se a cena `caminho` e uma em que o Esc pausa.
static func vale_em(caminho: String) -> bool:
	return caminho in CENAS

func vale_aqui() -> bool:
	if sempre_vale:
		return true
	var cena := get_tree().current_scene
	return cena != null and vale_em(cena.scene_file_path)

func _input(evento: InputEvent) -> void:
	if not evento.is_action_pressed("ui_cancel"):
		return
	if aberta:
		# Num painel de dentro, o Esc volta ao principal; no principal, fecha.
		if _principal.visible:
			fechar()
		else:
			_mostrar(_principal)
		get_viewport().set_input_as_handled()
		return
	if not vale_aqui():
		return
	# Este Esc e da mochila ou do mapa: fecha a tela, nao abre a pausa.
	if TelaDaMochila.aberta or TelaDoMapa.aberto:
		return
	abrir()
	get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	# A cena trocou com o menu aberto (nao deveria: esta tudo parado): solta.
	if aberta and not vale_aqui():
		fechar()

func abrir() -> void:
	if aberta:
		return
	if _tela == null:
		_montar()
	aberta = true
	_estava_parado = get_tree().paused
	_escala_do_tempo = Engine.time_scale
	get_tree().paused = true
	Engine.time_scale = 0.0
	Som.calar_a_voz()
	_tela.visible = true
	_mostrar(_principal)

func fechar() -> void:
	if not aberta:
		return
	aberta = false
	_tela.visible = false
	Engine.time_scale = _escala_do_tempo
	get_tree().paused = _estava_parado

# --- o volume ---------------------------------------------------------------

func nivel_do_volume() -> int:
	return _volume

## Um passo para cima (+1) ou para baixo (-1), dentro de 0..VOLUME_CHEIO.
func mudar_o_volume(passo: int) -> void:
	_volume = clampi(_volume + passo, 0, VOLUME_CHEIO)
	_aplicar_o_volume()
	_guardar_as_opcoes()
	if _nivel != null:
		_nivel.text = _texto_do_volume()

func _aplicar_o_volume() -> void:
	var mestre := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(mestre, _volume == 0)
	if _volume > 0:
		AudioServer.set_bus_volume_db(mestre, linear_to_db(float(_volume) / float(VOLUME_CHEIO)))

func _texto_do_volume() -> String:
	return "Volume   %d%%" % (_volume * 100 / VOLUME_CHEIO)

func _ler_as_opcoes() -> void:
	var arquivo := ConfigFile.new()
	if arquivo.load(OPCOES) == OK:
		_volume = clampi(int(arquivo.get_value("som", "volume", VOLUME_CHEIO)), 0, VOLUME_CHEIO)

## Sem tela (as ferramentas) nada se grava: teste nao mexe na opcao de quem
## joga.
func _guardar_as_opcoes() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var arquivo := ConfigFile.new()
	arquivo.set_value("som", "volume", _volume)
	arquivo.save(OPCOES)

# --- a tela -----------------------------------------------------------------

func _montar() -> void:
	# O tema dos botoes e o texto de como se joga saem da tela de titulo, sem
	# po-la na arvore: fora dela o _ready dela nao roda (nem a musica do menu).
	var tema: Theme = null
	var como := ""
	var titulo := (load(CENA_DO_TITULO) as PackedScene).instantiate()
	var com_tema := titulo.get_node_or_null(TEMA_NO_TITULO) as Control
	if com_tema != null:
		tema = com_tema.theme
	var texto := titulo.get_node_or_null(TEXTO_NO_TITULO) as Label
	if texto != null:
		como = texto.text
	titulo.free()

	_tela = Control.new()
	_tela.name = "Tela"
	_tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_STOP
	_tela.theme = tema
	_tela.visible = false
	add_child(_tela)

	var fundo := ColorRect.new()
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.color = COR_DO_FUNDO
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tela.add_child(fundo)

	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tela.add_child(centro)

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 18)
	centro.add_child(coluna)

	var nome := Label.new()
	nome.text = "Pausa"
	nome.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if ResourceLoader.exists(FONTE_DO_TITULO):
		nome.add_theme_font_override("font", load(FONTE_DO_TITULO))
	nome.add_theme_font_size_override("font_size", 60)
	nome.add_theme_color_override("font_color", COR_DO_NOME)
	nome.add_theme_color_override("font_outline_color", Color(0.047, 0.039, 0.035))
	nome.add_theme_constant_override("outline_size", 8)
	coluna.add_child(nome)

	# O principal.
	_principal = _painel(coluna)
	_botao(_principal, "Continuar", fechar)
	var volume := HBoxContainer.new()
	volume.alignment = BoxContainer.ALIGNMENT_CENTER
	volume.add_theme_constant_override("separation", 10)
	_principal.add_child(volume)
	_botao(volume, "–", mudar_o_volume.bind(-1), Vector2(46, 46))
	_nivel = Label.new()
	_nivel.text = _texto_do_volume()
	_nivel.custom_minimum_size = Vector2(208, 46)
	_nivel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nivel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_nivel.add_theme_font_size_override("font_size", 20)
	_nivel.add_theme_color_override("font_color", COR_DO_TEXTO)
	volume.add_child(_nivel)
	_botao(volume, "+", mudar_o_volume.bind(1), Vector2(46, 46))
	_botao(_principal, "Como se joga", func() -> void: _mostrar(_como_se_joga))
	_botao(_principal, "Voltar ao título", func() -> void: _mostrar(_confirma))
	_botao(_principal, "Sair do jogo", _sair)

	# Como se joga: o texto do titulo.
	_como_se_joga = _painel(coluna)
	var regras := Label.new()
	regras.text = como
	regras.custom_minimum_size = Vector2(1000, 0)
	regras.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	regras.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	regras.add_theme_font_size_override("font_size", 15)
	regras.add_theme_color_override("font_color", COR_DO_TEXTO)
	_como_se_joga.add_child(regras)
	_botao(_como_se_joga, "Voltar", func() -> void: _mostrar(_principal), Vector2(200, 38), 16)

	# Voltar ao titulo perde o que nao foi gravado: pede confirmacao. O texto
	# se acerta ao mostrar (texto_de_voltar).
	_confirma = _painel(coluna)
	var pergunta := Label.new()
	_pergunta = pergunta
	pergunta.text = texto_de_voltar()
	pergunta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pergunta.add_theme_font_size_override("font_size", 20)
	pergunta.add_theme_color_override("font_color", COR_DO_TEXTO)
	_confirma.add_child(pergunta)
	_botao(_confirma, "Continuar jogando", func() -> void: _mostrar(_principal))
	_botao(_confirma, "Voltar ao título", _voltar_ao_titulo)

	var rodape := Label.new()
	rodape.text = "setas escolhem, Enter confirma, Esc volta"
	rodape.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rodape.add_theme_font_size_override("font_size", 13)
	rodape.add_theme_color_override("font_color", COR_DO_RODAPE)
	coluna.add_child(rodape)

func _painel(dentro_de: Node) -> VBoxContainer:
	var painel := VBoxContainer.new()
	painel.alignment = BoxContainer.ALIGNMENT_CENTER
	painel.add_theme_constant_override("separation", 10)
	dentro_de.add_child(painel)
	return painel

func _botao(dentro_de: Node, texto: String, ao_apertar: Callable,
		tamanho := Vector2(320, 46), letra := 20) -> Button:
	var botao := Button.new()
	botao.text = texto
	botao.custom_minimum_size = tamanho
	botao.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	botao.add_theme_font_size_override("font_size", letra)
	botao.pressed.connect(ao_apertar)
	# O mesmo som do titulo ao passar de botao em botao, de mouse ou de seta.
	var passar: Callable = Som.tocar.bind(SOM_DE_PASSAR, 1.0, 1)
	botao.mouse_entered.connect(passar)
	botao.focus_entered.connect(passar)
	dentro_de.add_child(botao)
	return botao

## Mostra um painel e esconde os outros; o foco vai para o primeiro botao
## dele, para o teclado ja funcionar.
func _mostrar(painel: VBoxContainer) -> void:
	if painel == _confirma:
		_pergunta.text = texto_de_voltar()
	for p in [_principal, _como_se_joga, _confirma]:
		p.visible = p == painel
	var primeiro := _primeiro_botao(painel)
	if primeiro != null:
		primeiro.grab_focus()

func _primeiro_botao(no: Node) -> Button:
	for filho in no.get_children():
		if filho is Button:
			return filho
		var dentro := _primeiro_botao(filho)
		if dentro != null:
			return dentro
	return null

## A pergunta antes de voltar ao titulo. Com a partida gravando (salvamento.gd)
## ela nao se perde: o "Continuar" do titulo volta a manha deste dia, na rua,
## ou o comeco desta noite, na casa. Perde-se so o que foi feito desde entao
## (02/12/2026: o texto dizia que a partida inteira se perdia).
func texto_de_voltar() -> String:
	if not Salvamento.ligado:
		return "Voltar ao título?\nA partida em andamento se perde."
	var cena := get_tree().current_scene
	if cena != null and cena.scene_file_path == "res://casa/casa.tscn":
		return "Voltar ao título?\nA partida continua do começo desta noite."
	return "Voltar ao título?\nO que você fez hoje se perde:\na partida continua da manhã deste dia."

## De volta ao titulo: Travessia.recomecar zera a memoria, e o "Continuar" le
## a gravacao de volta. O jogo volta a rodar antes de a cena trocar - o titulo
## nao pode nascer parado.
func _voltar_ao_titulo() -> void:
	fechar()
	get_tree().paused = false
	Travessia.recomecar()

func _sair() -> void:
	get_tree().quit()
