extends Control
## A tela de queda (01/12/2026). Joao, jogando: "quero uma tela de morte ou
## explicacao melhor, hoje eu morro e surjo na casa do nada, o que aconteceu?
## ou o jogo so volta pra antes de eu morrer? se for isso me avisa pelo menos".
##
## A regra nao mudou (travessia.gd, `Modo` e `FimDoDia`): na campanha, quando a
## vida zera ou a noite passa por cima dele, o dia acaba a forca e ele acorda
## em casa sem o que carregava. O que faltava era **dizer isso**. Entre a rua
## e a casa entra esta tela, que conta o que aconteceu e, uma linha por coisa,
## o que isso custou: o dia (o tempo NAO voltou), o que ficou na rua, o que
## continua com ele, o que acontece com a missao, e quanto falta do prazo.
##
## Quem abre e o `Travessia.entrar_em_casa`, quando o motivo nao e a porta; o E
## ou um clique seguem para a casa, que abre a noite como sempre. O modo
## hardcore nao passa por aqui: la cair e o fim da partida (fim_de_jogo.gd).
##
## So le o Travessia: a tela nao guarda nada, e fechar o jogo nela nao perde
## nada (o dia ja foi contado antes de ela abrir).

const Interface := preload("res://rua/interface.gd")
const Falas := preload("res://casa/falas_da_casa.gd")

## O titulo e o relato de cada jeito de o dia acabar a forca.
const TITULO_SEM_VIDA := "VOCÊ CAIU"
const RELATO_SEM_VIDA := "Eles te derrubaram no meio da rua.\nVocê não lembra de como se arrastou até a sua porta.\nLembra da tranca, e do chão da sala."
const TITULO_NA_RUA := "A NOITE TE PEGOU NA RUA"
const RELATO_NA_RUA := "Escureceu com você longe de casa, e de noite eles vêm em bando.\nVocê correu às cegas até achar a sua porta.\nO que carregava ficou pelo caminho."

## As linhas do que a queda custou. `%d` e o dia.
const O_DIA_FOI_GASTO := "O tempo não voltou: o dia %d foi gasto."
const NADA_NA_MOCHILA := "Você não carregava nada da missão."
const O_QUE_CONTINUA := "As armas e as balas continuam com você."
const A_MISSAO_REPETE := "A missão de hoje não fechou: amanhã ela se repete."
const A_MISSAO_VALE := "A missão de hoje já estava fechada, e continua valendo."
const FALTAM_DIAS := "Faltam %d dias para o prazo dela."
const FALTA_UM_DIA := "Falta 1 dia para o prazo dela."
const ERA_O_ULTIMO_DIA := "Hoje era o último dia do prazo dela."
const SEGUIR := "acordar em casa"

## Quanto a tela espera antes de aceitar o E (quem cai esta apertando tudo) e
## quanto leva para escurecer ao sair.
const ESPERA := 0.9
const SAIDA := 0.35

const COR_DO_FUNDO := Color("120e0c")
const LARGURA := 780.0

var _tempo := 0.0
var _saindo := false

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	Som.ambiente("")
	Som.musica("")
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.5)

func _process(delta: float) -> void:
	_tempo += delta
	queue_redraw()
	if not _saindo and pronta() and (Input.is_action_just_pressed("vasculhar") or Input.is_action_just_pressed("ui_accept")):
		seguir()

func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT and pronta():
		seguir()

## Se a tela ja aceita seguir.
func pronta() -> bool:
	return _tempo >= ESPERA

## Fecha a tela e abre a casa. Publico para as ferramentas de conferencia.
func seguir() -> void:
	if _saindo:
		return
	_saindo = true
	Som.tocar("porta", 1.0, 1)
	var some := create_tween()
	some.tween_property(self, "modulate:a", 0.0, SAIDA)
	some.tween_callback(func() -> void: get_tree().change_scene_to_file(Travessia.CENA_DA_CASA))

func _na_rua() -> bool:
	return Travessia.fim_do_dia == Travessia.FimDoDia.AMANHECEU_NA_RUA

func titulo() -> String:
	return TITULO_NA_RUA if _na_rua() else TITULO_SEM_VIDA

func relato() -> String:
	return RELATO_NA_RUA if _na_rua() else RELATO_SEM_VIDA

## O que a queda custou, uma linha por coisa: [icone, texto, cor]. So le o
## Travessia, que a mochila da rua ja acertou antes de a tela abrir.
func custos() -> Array:
	var linhas := []
	linhas.append(["sol", O_DIA_FOI_GASTO % Travessia.dia, Interface.CREME])
	# Ingrediente que ja era da bancada (o dia da entrega) nao se perde: ver
	# Travessia.perdido_na_rua.
	var perdido := Travessia.perdido_na_rua()
	var a_salvo := Travessia.ingredientes_a_salvo()
	if perdido.is_empty() and not a_salvo:
		linhas.append(["mochila", NADA_NA_MOCHILA, Interface.APAGADO])
	if a_salvo:
		linhas.append(["mochila", Falas.INGREDIENTES_A_SALVO, Interface.CREME])
	if not perdido.is_empty():
		var nomes := PackedStringArray()
		for item in perdido:
			nomes.append(Falas.NOME_NA_FRASE.get(item, item))
		var lista := nomes[0]
		if nomes.size() > 1:
			lista = ", ".join(nomes.slice(0, nomes.size() - 1)) + " e " + nomes[nomes.size() - 1]
		linhas.append([Interface.ICONE_DO_ITEM.get(perdido[0], "mochila"), Falas.FICOU_NA_RUA % lista, Interface.AMBAR_CLARO])
	linhas.append(["bala", O_QUE_CONTINUA, Interface.CREME])
	if Travessia.em_campanha():
		linhas.append(["alvo", A_MISSAO_VALE if Travessia.missao_feita else A_MISSAO_REPETE, Interface.CREME])
	var faltam := Travessia.dias_restantes()
	if faltam > 1:
		linhas.append(["lua", FALTAM_DIAS % faltam, Interface.AMBAR if faltam <= 3 else Interface.CREME])
	elif faltam == 1:
		linhas.append(["lua", FALTA_UM_DIA, Interface.VERMELHO_CLARO])
	else:
		linhas.append(["caveira", ERA_O_ULTIMO_DIA, Interface.VERMELHO_CLARO])
	return linhas

func _draw() -> void:
	var tela := size
	draw_rect(Rect2(Vector2.ZERO, tela), COR_DO_FUNDO)
	# A borda da tela em vermelho, respirando: e o mesmo vermelho do golpe na HUD.
	var forca := 0.3 + 0.08 * sin(_tempo * 2.2)
	var cor := Color(0.62, 0.09, 0.07, forca)
	var nada := Color(0.62, 0.09, 0.07, 0.0)
	var b := 190.0
	draw_polygon([Vector2.ZERO, Vector2(tela.x, 0.0), Vector2(tela.x, b), Vector2(0.0, b)], [cor, cor, nada, nada])
	draw_polygon([Vector2(0.0, tela.y - b), Vector2(tela.x, tela.y - b), tela, Vector2(0.0, tela.y)], [nada, nada, cor, cor])
	draw_polygon([Vector2.ZERO, Vector2(b, 0.0), Vector2(b, tela.y), Vector2(0.0, tela.y)], [cor, nada, nada, cor])
	draw_polygon([Vector2(tela.x - b, 0.0), Vector2(tela.x, 0.0), tela, Vector2(tela.x - b, tela.y)], [nada, cor, cor, nada])

	var x := roundf((tela.x - LARGURA) / 2.0)
	var y := 84.0
	var cor_do_titulo := Interface.AZUL if _na_rua() else Interface.VERMELHO_CLARO
	Interface.icone(self, "lua" if _na_rua() else "caveira", Vector2(tela.x / 2.0 - 24.0, y), 3.0, cor_do_titulo)
	y += 60.0
	Interface.texto(self, Vector2(x, y), titulo(), 42, cor_do_titulo, 6, HORIZONTAL_ALIGNMENT_CENTER, LARGURA)
	y += 68.0
	y += Interface.paragrafo(self, Vector2(x, y), relato(), LARGURA, 18, Interface.CREME, HORIZONTAL_ALIGNMENT_CENTER)
	y += 30.0

	# O que custou: um painel, uma linha por coisa.
	var linhas := custos()
	var altura_da_linha := 44.0
	var painel := Rect2(x, y, LARGURA, 22.0 + linhas.size() * altura_da_linha)
	Interface.painel(self, painel, Interface.FUNDO_FORTE, Color(Interface.CREME, 0.22), 1, 8, 10)
	Interface.painel(self, Rect2(painel.position, Vector2(painel.size.x, 4.0)), Color(cor_do_titulo, 0.8), Color(0, 0, 0, 0), 0, 3)
	var ly := painel.position.y + 16.0
	for linha in linhas:
		Interface.icone(self, String(linha[0]), Vector2(x + 22.0, ly), 2.0)
		Interface.texto(self, Vector2(x + 70.0, ly + 5.0), String(linha[1]), 17, linha[2] as Color, 0)
		ly += altura_da_linha

	# O que fazer agora: a tecla, piscando depois da espera.
	if pronta():
		var pisca := 0.65 + 0.35 * sin(_tempo * 5.0)
		var largura := Interface.largura_da_tecla("E", 15) + 10.0 + Interface.largura_do_texto(SEGUIR, 17)
		var tx := roundf((tela.x - largura) / 2.0)
		var ty := painel.end.y + 34.0
		var da_tecla := Interface.tecla(self, Vector2(tx, ty), "E", 15, Color(Interface.AMBAR_CLARO, pisca))
		Interface.texto(self, Vector2(tx + da_tecla + 10.0, ty + 3.0), SEGUIR, 17, Color(Interface.CREME, 0.7 + 0.3 * pisca), 0)
