extends Control
## O menu do jogo (Joao, 15/10/2026: "o jogo merecia um menu tambem"). E a
## cena principal do projeto: nome do jogo, Jogar, Como se joga e Sair. Jogar
## abre a escolha do modo (Travessia.Modo: campanha ou hardcore) e so entao a
## partida comeca: a cena inicial (cena_inicial/), e depois a rua. Recomecar,
## no fim de jogo, volta para ca.
##
## E uma tela SO de texto, como a casa e o fim de jogo: quem fizer arte troca
## isto por uma de verdade. O que precisa sobreviver a troca e o caminho -
## Jogar, modo, cena inicial, rua - e o preco de cair na rua dito em cada
## modo.
##
## **Continuar e Creditos (01/12/2026).** O Joao: "quero que o jogo tenha
## save, pra continuar partidas em mais de um dia" e "quero creditos". Com
## partida gravada (salvamento.gd) o menu abre em **Continuar**, que diz em que
## dia e onde ela parou, e o "Jogar" vira "Nova partida": escolhido o modo,
## **uma pergunta antes de apagar a que esta gravada**. E este menu que liga a
## gravacao (`Salvamento.ligado`): so quem passa por ele esta jogando de
## verdade. "Creditos" abre a cena dos creditos (creditos.tscn), que volta
## para ca.
##
## Cinco paineis no mesmo VBox, um visivel por vez: Principal, Modos,
## ComoSeJoga e Confirma. Esc volta ao principal; o foco nasce no primeiro
## botao de cada painel, entao setas e Enter bastam. Nada aqui e tipado com
## Travessia de proposito: a ferramenta que captura a tela roda sem os
## autoloads.

const Salvamento := preload("res://salvamento.gd")

## Onde a faixa escura de baixo comeca (fracao da altura): a de sempre deixa
## a capa aparecer; com partida gravada o menu tem um botao a mais, e mais
## alto; a alta e para o painel de como se joga, que e comprido.
const FAIXA_BAIXA := 0.56
const FAIXA_COM_PARTIDA := 0.48
const FAIXA_ALTA := 0.27

const CENA_DOS_CREDITOS := "res://creditos.tscn"
## O recado que a cena dos creditos le para saber que veio daqui, e nao de um
## fim de partida (fica na arvore, que e o que atravessa a troca de cena).
const VEIO_DO_TITULO := "creditos_do_titulo"

const NOME_DO_MODO := ["campanha", "hardcore"]

@onready var _principal: VBoxContainer = $Conteudo/Principal
@onready var _modos: VBoxContainer = $Conteudo/Modos
@onready var _como_se_joga: VBoxContainer = $Conteudo/ComoSeJoga
@onready var _confirma: VBoxContainer = $Conteudo/Confirma
@onready var _continuar: Button = $Conteudo/Principal/Continuar
@onready var _jogar: Button = $Conteudo/Principal/Jogar

## Se ha partida gravada que da para continuar, e o modo escolhido enquanto a
## pergunta de apagar esta na tela.
var _ha_partida := false
var _modo_escolhido := 0

func _ready() -> void:
	_continuar.pressed.connect(_continuar_a_partida)
	_jogar.pressed.connect(_mostrar.bind(_modos))
	($Conteudo/Principal/ComoSeJoga as Button).pressed.connect(_mostrar.bind(_como_se_joga))
	($Conteudo/Principal/Creditos as Button).pressed.connect(_abrir_os_creditos)
	($Conteudo/Principal/Sair as Button).pressed.connect(get_tree().quit)
	($Conteudo/Modos/Botoes/Campanha as Button).pressed.connect(_comecar.bind(0))
	($Conteudo/Modos/Botoes/Hardcore as Button).pressed.connect(_comecar.bind(1))
	($Conteudo/Modos/Voltar as Button).pressed.connect(_mostrar.bind(_principal))
	($Conteudo/ComoSeJoga/Voltar as Button).pressed.connect(_mostrar.bind(_principal))
	($Conteudo/Confirma/Botoes/Voltar as Button).pressed.connect(_mostrar.bind(_principal))
	($Conteudo/Confirma/Botoes/Apagar as Button).pressed.connect(_apagar_e_comecar)
	# Sem a cena dos creditos no projeto, o botao dela nao aparece.
	($Conteudo/Principal/Creditos as Button).visible = ResourceLoader.exists(CENA_DOS_CREDITOS)
	_ver_a_partida_gravada()
	_mostrar(_principal)
	_ligar_o_som()

## Le a partida gravada e acerta o menu por ela: com partida, "Continuar"
## aparece dizendo onde ela parou, e o "Jogar" passa a se chamar "Nova partida".
func _ver_a_partida_gravada() -> void:
	var travessia := get_node_or_null("/root/Travessia")
	_ha_partida = travessia != null and travessia.has_method("ha_partida_para_continuar") \
		and bool(travessia.ha_partida_para_continuar())
	_continuar.visible = _ha_partida
	_jogar.text = "Nova partida" if _ha_partida else "Jogar"
	if not _ha_partida:
		return
	var resumo := Salvamento.resumo()
	_continuar.text = "Continuar\n%s" % _onde_parou(resumo)
	($Conteudo/Confirma/Pergunta as Label).text = (
		"Já existe uma partida gravada: %s.\nComeçar outra apaga essa." % _onde_parou(resumo))

## "dia 5  ·  noite, em casa  ·  campanha": o que o "Continuar" diz.
func _onde_parou(resumo: Dictionary) -> String:
	var onde := "noite, em casa" if resumo.get("onde", "") == Salvamento.NA_CASA else "manhã, na rua"
	var modo := clampi(int(resumo.get("modo", 0)), 0, NOME_DO_MODO.size() - 1)
	return "dia %d  ·  %s  ·  %s" % [int(resumo.get("dia", 1)), onde, NOME_DO_MODO[modo]]

## A musica do menu e o som de passar pelo botao - de mouse ou de seta, que
## e o foco andando. O Som e buscado pelo caminho, como o Travessia (ver o
## cabecalho): sem os autoloads a tela fica muda em vez de nao abrir.
func _ligar_o_som() -> void:
	var som := get_node_or_null("/root/Som")
	if som == null:
		return
	som.musica("menu/menu")
	som.ambiente("")
	for botao in find_children("*", "Button", true, false):
		var passar: Callable = som.tocar.bind("menu/mouse_passar_botao", 1.0, 1)
		(botao as Button).mouse_entered.connect(passar)
		(botao as Button).focus_entered.connect(passar)

func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel") and not _principal.visible:
		_mostrar(_principal)

## Mostra um painel e esconde os outros; o foco vai para o primeiro botao
## dele, para o teclado ja funcionar.
func _mostrar(painel: VBoxContainer) -> void:
	for p in [_principal, _modos, _como_se_joga, _confirma]:
		p.visible = p == painel
	# O "como se joga" e mais alto que a faixa escura de baixo: a faixa e o
	# conteudo sobem juntos, senao o texto cai em cima da capa e some. Com
	# partida gravada o principal tambem pede um pouco mais.
	var topo := FAIXA_COM_PARTIDA if _ha_partida else FAIXA_BAIXA
	if painel == _como_se_joga:
		topo = FAIXA_ALTA
	($Faixa as ColorRect).anchor_top = topo
	($Conteudo as VBoxContainer).anchor_top = topo
	var primeiro := _primeiro_botao(painel)
	# Na pergunta de apagar, o foco nasce no "Voltar": Enter sem ler nao apaga.
	if painel == _confirma:
		primeiro = $Conteudo/Confirma/Botoes/Voltar as Button
	if primeiro != null:
		primeiro.grab_focus()

## O primeiro Button visivel dentro de `no`, em profundidade - ou null.
func _primeiro_botao(no: Node) -> Button:
	for filho in no.get_children():
		if filho is Button and (filho as Button).visible:
			return filho
		var dentro := _primeiro_botao(filho)
		if dentro != null:
			return dentro
	return null

## `modo` e o valor de Travessia.Modo (0 campanha, 1 hardcore) - inteiro
## cru, e o autoload buscado pelo caminho, para esta cena compilar sem ele
## (ver o cabecalho). Com partida gravada, antes vem a pergunta.
func _comecar(modo: int) -> void:
	_modo_escolhido = modo
	if _ha_partida:
		_mostrar(_confirma)
		return
	_apagar_e_comecar()

## A partida nova: a gravada (se havia) some, e a gravacao fica ligada.
func _apagar_e_comecar() -> void:
	Salvamento.apagar()
	Salvamento.ligado = true
	get_node("/root/Travessia").comecar_partida(_modo_escolhido)

## "Continuar": a partida gravada, na cena em que parou. Se o arquivo deixou
## de servir entre o menu abrir e o clique, o botao some e o menu fica.
func _continuar_a_partida() -> void:
	Salvamento.ligado = true
	if not bool(get_node("/root/Travessia").continuar_partida()):
		_ver_a_partida_gravada()
		_mostrar(_principal)

func _abrir_os_creditos() -> void:
	get_tree().set_meta(VEIO_DO_TITULO, true)
	get_tree().change_scene_to_file(CENA_DOS_CREDITOS)
