extends Node
## Ferramenta. **Rode esta cena (F6) depois de mexer no zumbi, na navegacao ou
## no layout do bairro.**
##
## Confere as sete coisas que fazem o zumbi servir a core mechanic:
##
##  1. nenhum zumbi nasce dentro de parede;
##  2. a navegacao acha caminho da rua ate dentro de casa, do galpao e do
##     mercadinho - e de um canto do mapa ao outro;
##  3. parede corta a linha de visao, e ele nao ve pelas costas; nas
##     barreiras (21/10/2026), ve atraves de grade e nao de tapume nem muro;
##  4. ele persegue, toca, e o toque **interrompe o vasculho**;
##  5. ele **entra na casa** atras de voce;
##  6. quem enxerga chama a horda;
##  7. **os tipos e a mistura de cada dia** (30/11/2026): o comum e o zumbi de
##     sempre, cada tipo respeita o que promete (o corredor entre o andar e o
##     correr do jogador, o podre abaixo do comum em tudo, o parrudo aguentando
##     mais e mais lento, o vigia vendo mais longe), da para distinguir um do
##     outro pelo tamanho e pela tinta, a mistura de cada dia soma 1, o dia 1 e
##     so comum, o sorteio do tipo e o mesmo para o mesmo ponto e dia, e a
##     ameaca cresce do dia 2 ao 7;
##  8. **ele nao gruda em voce** (01/12/2026, Joao: "o zumbi grudou em mim, ele
##     me atacou de cima e quando corri ele ficou grudado em cima"): encostado
##     vindo do norte e depois de bater, quando o jogador corre ele fica para
##     tras, andando so o que a perna dele da;
##  9. **o tiro que nao mata o deixa atordoado** (01/12/2026, Joao: "quando um
##     zumbi leva um tiro ele deve ficar parado meio atordoado enquanto a
##     animacao de levar o tiro durar"): parado pelo tempo da animacao `dano`,
##     sem bater mesmo encostado; outro tiro recomeca a conta; depois ele volta
##     a perseguir.
##
## Existe porque essa classe de bug nao aparece lendo o codigo. Na primeira
## rodada achou tres, todos de comportamento e nao de erro em tela:
##
##  - desistencia por tempo fixo (4 s) fazia ele parar no meio do caminho, e
##    entrar em casa virava abrigo garantido;
##  - desistencia por distancia em linha reta era pior: contornando a casa para
##    chegar na porta a linha reta AUMENTA, e ele desistia justamente quando
##    estava fazendo a coisa certa;
##  - no fim do caminho ele devolvia direcao zero e ficava parado ate o proximo
##    recalculo, andando a menos da metade da velocidade dele.
##
## Conta quadro de FISICA, nao de laco: em headless o laco roda muito mais
## rapido que a fisica, e orcamento em quadro de laco nao quer dizer nada.

const Mapa := preload("res://rua/mapa.gd")
const Construcao := preload("res://rua/construcao.gd")
const CENA_DA_RUA := preload("res://rua/rua.tscn")
## So para o TAMANHO do corpo do zumbi - uma copia a mao ficava para tras quando
## ele encolheu (20/10/2026).
const Zumbi := preload("res://rua/zumbi.gd")
const Camadas := preload("res://rua/camadas.gd")
const Jogador := preload("res://rua/jogador.gd")
const Arma := preload("res://rua/arma.gd")
const Cenario := preload("res://rua/cenario.gd")
const Boneco := preload("res://rua/boneco.gd")

# Os estados do zumbi, na ordem do enum dele.
const VAGANDO := 0
const PERSEGUINDO := 1
const PROCURANDO := 2

var _bairro: Node
var _jogador: Node2D
var _zumbis: Array = []
var _nav: Node

var _fase := 0
var _quadros := 0
var _falhas := 0
## Separado do _quadros, que zera em toda troca de fase: um guard de partida em
## cima do _quadros engolia o primeiro quadro de cada fase, e as fases que
## posicionam no quadro 1 passavam por vazio.
var _partida := 0

## Se o zumbi encostou. **Vem do sinal, e nao da vida**: desde 16/09/2026 o
## jogador nao tem vida, e o toque nao deixa marca nenhuma em variavel - o que
## ele faz e empurrar e emitir `atingido`. Era por "a vida caiu de 100" que esta
## ferramenta sabia que o toque tinha acontecido.
var _foi_tocado := false

## O que a fase 6 viu acontecer ao longo dos 240 quadros, e nao no ultimo deles.
## Ver _conferir_horda().
var _horda_enxergou := false
var _horda_acordados := {}

func _ready() -> void:
	_bairro = CENA_DA_RUA.instantiate()
	add_child(_bairro)
	_jogador = _bairro.get_node("Jogador")
	_nav = _bairro.get_node("Cenario/Navegacao")
	# Desliga o povoamento por proximidade: esta ferramenta teleporta o jogador
	# para montar cada cena, e o cenario liberaria justamente os zumbis que ela
	# esta medindo. Os que nasceram no _ready ficam.
	_bairro.get_node("Cenario").povoa_por_proximidade = false
	for filho in _bairro.get_node("Cenario").get_children():
		if filho.is_in_group("zumbi"):
			_zumbis.append(filho)

func _physics_process(_delta: float) -> void:
	if _partida < 4:
		_partida += 1
		return
	_quadros += 1

	match _fase:
		0: _spawn(); _passar()
		1: _navegacao(); _passar()
		2: _linha_de_visao()
		3: _preparar_perseguicao()
		4: _conferir_perseguicao()
		5: _preparar_dentro_de_casa()
		6: _conferir_dentro_de_casa()
		7: _preparar_horda()
		8: _conferir_horda()
		9: _os_tipos(); _passar()
		10: _o_grude()
		11: _o_atordoado()
		12:
			print("\n%s" % ("SEM PROBLEMAS" if _falhas == 0 else "%d PROBLEMA(S)" % _falhas))
			get_tree().quit(0 if _falhas == 0 else 1)

## A construcao de teste do tipo pedido: a mais perto de onde o jogador nasce
## com a frente da porta livre - sem carro, bloco, predio ou arvore a ate
## 340 px do vao, e dentro do mundo (30/09/2026). Ate aqui era "a primeira da
## lista", e no mapa tracado do desenho a primeira casa tinha um carro parado
## na porta e a segunda dava de costas para a borda do mundo: a fase 2 media o
## estacionamento, e a 5 mandava o zumbi para fora do mapa.
##
## Pula a sua casa: ela nao se vasculha e nao tem movel.
func _uma_construcao(tipo: String) -> Dictionary:
	var arvores: Array = _bairro.get_node("Cenario")._arvores
	var achada := Mapa.construcao_com_a_frente_livre(tipo, Mapa.onde_o_jogador_nasce(), 340.0, 0.0, arvores)
	if achada.is_empty():
		_erro("nao ha %s nenhum(a) com a frente da porta livre para o teste" % tipo)
	return achada

## A construcao do tipo pedido mais PERTO de um ponto, e nao so a primeira do
## mapa inteiro (17/09/2026, P12) - use quando o teste depende de dois
## predios estarem na mesma janela de navegacao. Sem isto, "mercadinho" ou
## "galpao" podiam apontar para o outro lado do mapa toda vez que um lugar
## novo passasse a ter um predio daquele tipo antes na lista.
func _uma_construcao_perto(tipo: String, perto: Vector2) -> Dictionary:
	var melhor := {}
	var menor := INF
	for construcao in Mapa.mundo()["construcoes"]:
		if construcao["tipo"] != tipo or construcao.get("sua", false):
			continue
		var d: float = (construcao["rect"] as Rect2).get_center().distance_to(perto)
		if d < menor:
			menor = d
			melhor = construcao
	return melhor

func _passar() -> void:
	_fase += 1
	_quadros = 0

func _ao_ser_tocado() -> void:
	_foi_tocado = true

func _erro(texto: String) -> void:
	_falhas += 1
	print("  FALHA: " + texto)

## Tira do caminho os zumbis que a fase atual nao esta medindo. Vao para o canto
## noroeste do mundo, que sai do mapa e nao de uma coordenada escrita a mao -
## quando o mundo mudou de tamanho, a coordenada antiga virou o meio da mata.
func _longe_do_teste(menos: int) -> void:
	var canto := Mapa.MUNDO.position + Vector2(300.0, 300.0)
	for i in range(menos, _zumbis.size()):
		_zumbis[i].global_position = canto + Vector2(0.0, 60.0 * i)
		_zumbis[i]._estado = VAGANDO

# --- 1. nenhum zumbi nasce dentro de parede ---------------------------------

func _spawn() -> void:
	print("\n1. onde os %d zumbis nascem" % _zumbis.size())
	var espaco := get_viewport().find_world_2d().direct_space_state
	var forma := RectangleShape2D.new()
	forma.size = Zumbi.TAMANHO
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = forma
	var fora: Array[RID] = [_jogador.get_rid()]
	for z in _zumbis:
		fora.append(z.get_rid())
	consulta.exclude = fora

	var ruins := 0
	for onde in Mapa.mundo()["zumbis"]:
		consulta.transform = Transform2D(0.0, onde)
		if not espaco.intersect_shape(consulta, 1).is_empty():
			_erro("zumbi nasce em cima de colisao, em %s" % onde)
			ruins += 1
	if ruins == 0:
		print("  todos em lugar livre")

# --- 2. a navegacao acha o caminho para dentro das construcoes --------------

func _navegacao() -> void:
	print("\n2. navegacao")
	var casa := _uma_construcao("casa")
	# `normal_de`, e nao Vector2(0, N): antes disto (P2, 17/09/2026) supunha
	# fachada norte/sul; com a porta em 4 direcoes, a casa que `_uma_construcao`
	# achar pode ter fachada leste ou oeste.
	var rua := Construcao.porta_de(casa) + Construcao.normal_de(casa) * 300.0
	# A grade cobre so uma janela em volta do jogador e e remontada quando ele
	# anda. Pedir a janela aqui, em vez de contar com o _process ja ter rodado,
	# e o que faz esta conferencia medir a navegacao e nao o relogio de quadros.
	_nav.remontar_em(rua)
	# `_uma_construcao_perto`, e nao `_uma_construcao` (17/09/2026, P12): o
	# comercio mais perto DESTA rua, e nao so o primeiro do mapa - o bairro
	# tem um so, mas nada garante que continue sendo o primeiro da lista se
	# um lugar novo nascer antes dele.
	var alvos := {
		"sala": Construcao.quartos_de(casa)[0].get_center(),
		"quarto do fundo": Construcao.quartos_de(casa)[1].get_center(),
	}
	for nome in alvos:
		var caminho: PackedVector2Array = _nav.caminho(rua, alvos[nome])
		if caminho.is_empty():
			_erro("sem caminho da rua ate %s" % nome)
			continue
		var erro: float = caminho[-1].distance_to(alvos[nome])
		if erro > 60.0:
			_erro("caminho ate %s para a %.0f px do alvo" % [nome, erro])
			continue
		print("  rua -> %-18s %3d pontos, %.0f px" % [nome, caminho.size(), _tamanho(caminho)])

	# Um comercio, da frente da propria porta ate o salao - o mesmo criterio de
	# frente livre da casa (30/09/2026): o mercadinho mais perto da casa de
	# teste podia ter carro na porta ou estar fora da janela de navegacao.
	var comercio := _uma_construcao("comercio")
	var frente_do_comercio := Construcao.porta_de(comercio) + Construcao.normal_de(comercio) * 300.0
	_nav.remontar_em(frente_do_comercio)
	var alvo_do_comercio := Construcao.quartos_de(comercio)[0].get_center()
	var caminho_do_comercio: PackedVector2Array = _nav.caminho(frente_do_comercio, alvo_do_comercio)
	if caminho_do_comercio.is_empty():
		_erro("sem caminho da frente do comercio ate dentro dele")
	elif caminho_do_comercio[-1].distance_to(alvo_do_comercio) > 60.0:
		_erro("caminho ate o comercio para a %.0f px do alvo" % caminho_do_comercio[-1].distance_to(alvo_do_comercio))
	else:
		print("  frente -> %-17s %3d pontos, %.0f px"
			% ["comercio", caminho_do_comercio.size(), _tamanho(caminho_do_comercio)])
	_nav.remontar_em(rua)

	# O galpao, a partir da frente da PROPRIA porta dele (30/09/2026): o mapa
	# tracado tem galpao na fazenda, no posto e na estrada de terra, e nenhum
	# deles fica perto da casa de cima - testar a partir da mesma `rua` cairia
	# fora da janela de navegacao e "sem caminho" viraria falha permanente.
	var galpao := _uma_construcao("galpao")
	var frente_do_galpao := Construcao.porta_de(galpao) + Construcao.normal_de(galpao) * 300.0
	_nav.remontar_em(frente_do_galpao)
	var alvo_do_galpao := Construcao.quartos_de(galpao)[0].get_center()
	var caminho_do_galpao: PackedVector2Array = _nav.caminho(frente_do_galpao, alvo_do_galpao)
	if caminho_do_galpao.is_empty():
		_erro("sem caminho da frente do galpao ate dentro dele")
	else:
		var erro_do_galpao: float = caminho_do_galpao[-1].distance_to(alvo_do_galpao)
		if erro_do_galpao > 60.0:
			_erro("caminho ate o galpao para a %.0f px do alvo" % erro_do_galpao)
		else:
			print("  frente -> %-17s %3d pontos, %.0f px"
				% ["galpao", caminho_do_galpao.size(), _tamanho(caminho_do_galpao)])
	_nav.remontar_em(rua)

	# Da praca ate a porta de casa: um caminho longo, atravessando o miolo da
	# cidade. O alvo e a **soleira**, e nao a porta: desde 16/09/2026 a porta e
	# um corpo solido, e o zumbi que persegue voce ate em casa para na calcada.
	# Com o cerco do tutorial (21/10/2026) e a praca do lado de fora, o certo
	# e o contrario: o zumbi de la nao tem caminho ate a sua casa.
	var soleira := Mapa.onde_o_jogador_nasce()
	var praca := (Mapa.lugar("Praça")["rect"] as Rect2).get_center()
	_nav.remontar_em((praca + soleira) / 2.0)
	var longe: PackedVector2Array = _nav.caminho(praca, soleira)
	var cercada := Mapa.cerco_ligado and Mapa.dentro_do_cerco(soleira) and not Mapa.dentro_do_cerco(praca)
	if cercada:
		if not longe.is_empty():
			_erro("com o cerco ligado, o zumbi da praca acha caminho ate a sua casa")
		else:
			print("  praca -> casa             sem caminho: o cerco do tutorial segura")
	elif longe.is_empty():
		_erro("sem caminho da praca ate a porta de casa")
	else:
		print("  praca -> casa             %3d pontos, %.0f px" % [longe.size(), _tamanho(longe)])
	# Devolve a janela para onde o jogador esta, senao as fases seguintes medem
	# perseguicao com a grade montada no lugar errado.
	_nav.remontar_em(_jogador.global_position)

func _tamanho(caminho: PackedVector2Array) -> float:
	var total := 0.0
	for i in range(1, caminho.size()):
		total += caminho[i - 1].distance_to(caminho[i])
	return total

# --- 3. parede corta a linha de visao ---------------------------------------

var _caso_da_visao := 0

## As barreiras de teste dos casos 3 a 5 (21/10/2026): uma de cada material,
## na praca, entre o zumbi e o jogador - o que a vista atravessa e o que ela
## nao atravessa (rua/camadas.gd).
const MATERIAIS_DA_VISTA := [
	{ "nome": "grade", "camada": Camadas.SO_CORPO, "ve": true },
	{ "nome": "tapume", "camada": Camadas.CORPO_E_VISAO, "ve": false },
	{ "nome": "muro", "camada": Camadas.SOLIDO, "ve": false },
	# A cobertura baixa (21/10/2026, o agachar do tutorial): de pe ele te ve por
	# cima; agachado, nao.
	{ "nome": "cobertura baixa, de pe", "camada": Camadas.COBERTURA_BAIXA, "ve": true },
	{ "nome": "cobertura baixa, agachado", "camada": Camadas.COBERTURA_BAIXA, "agachado": true, "ve": false },
]
var _barreira_de_teste: StaticBody2D

## Posiciona num quadro e consulta tres quadros depois: a linha de visao e
## raycast, e a fisica so ve a posicao nova no passo seguinte. O zumbi fica
## congelado, senao ele anda e sobrescreve o _olhando com a propria velocidade.
func _linha_de_visao() -> void:
	if _caso_da_visao == 0 and _quadros == 1:
		print("\n3. linha de visao")

	var casa := _uma_construcao("casa")
	var zumbi = _zumbis[0]
	var porta := Construcao.porta_de(casa)

	if _caso_da_visao >= 3:
		_vista_e_material(zumbi)
		return

	if _quadros == 1:
		zumbi.set_physics_process(false)
		zumbi.velocity = Vector2.ZERO
		var para_fora := Construcao.normal_de(casa)
		zumbi.global_position = porta + para_fora * 130.0
		# Olhando para DENTRO da casa (o contrario do normal, que sai por ela) -
		# antes escrito como Vector2.UP porque toda casa de teste era ao sul.
		zumbi._olhando = -para_fora
		match _caso_da_visao:
			0:
				# Um de cada lado da fachada, longe do vao da porta e bem dentro do
				# alcance da vista: so a parede pode cortar. Ate 20/10/2026 o
				# jogador ia para o quarto do fundo; com a vista pela metade ele
				# ficava longe demais, e o caso passava pela distancia.
				var ao_lado := Construcao.eixo_da_fachada(casa) * Construcao.frente_de(casa) * 0.3
				# Com a planta em L (21/10/2026), um dos lados da porta pode ser
				# varanda: o jogador vai para o lado que e casa.
				if not Construcao.contem(casa, porta + ao_lado - Construcao.normal_de(casa) * 60.0):
					ao_lado = -ao_lado
				zumbi.global_position = porta + ao_lado + para_fora * 60.0
				_jogador.global_position = porta + ao_lado - para_fora * 60.0
			1: _jogador.global_position = porta + para_fora * 45.0
			2:
				_jogador.global_position = porta + para_fora * 45.0
				zumbi._olhando = para_fora
		return
	if _quadros < 4:
		return

	var ve: bool = zumbi._ve_o_jogador()
	match _caso_da_visao:
		0:
			if ve: _erro("ve o jogador atraves da parede da fachada")
			else: print("  atras da parede: nao ve")
		1:
			if not ve: _erro("nao ve o jogador na frente da porta, a 45 px e na mira")
			else: print("  na frente da porta: ve")
		2:
			if ve: _erro("ve o jogador estando de costas")
			else: print("  de costas: nao ve")

	_caso_da_visao += 1
	_quadros = 0

## Os casos 3 a 5: na praca, o zumbi olhando para o jogador a 80 px, com uma
## barreira de teste do material no meio.
func _vista_e_material(zumbi: Node2D) -> void:
	var material: Dictionary = MATERIAIS_DA_VISTA[_caso_da_visao - 3]
	var meio := (Mapa.lugar("Praça")["rect"] as Rect2).get_center()
	if _quadros == 1:
		if _barreira_de_teste == null:
			_barreira_de_teste = StaticBody2D.new()
			_barreira_de_teste.collision_mask = 0
			var forma := CollisionShape2D.new()
			forma.shape = RectangleShape2D.new()
			(forma.shape as RectangleShape2D).size = Vector2(160.0, 6.0)
			_barreira_de_teste.add_child(forma)
			_bairro.add_child(_barreira_de_teste)
			_barreira_de_teste.global_position = meio
		_barreira_de_teste.collision_layer = material["camada"]
		_jogador.agachar(material.get("agachado", false))
		zumbi.global_position = meio + Vector2(0.0, 40.0)
		zumbi._olhando = Vector2.UP
		_jogador.global_position = meio + Vector2(0.0, -40.0)
		return
	if _quadros < 4:
		return
	var ve: bool = zumbi._ve_o_jogador()
	if ve != material["ve"]:
		_erro("atras de %s, o zumbi %s o jogador" % [material["nome"], "ve" if ve else "nao ve"])
	else:
		print("  atras de %s: %s" % [material["nome"], "ve" if ve else "nao ve"])
	_caso_da_visao += 1
	_quadros = 0
	if _caso_da_visao - 3 >= MATERIAIS_DA_VISTA.size():
		_jogador.agachar(false)
		_barreira_de_teste.queue_free()
		zumbi.set_physics_process(true)
		_passar()

# --- 4. persegue, toca, e o toque interrompe o vasculho ---------------------

var _movel: Area2D
var _distancia_inicial := 0.0
var _progresso_antes := 0.0
var _chegou_a_perseguir := false

func _preparar_perseguicao() -> void:
	print("\n4. perseguicao, toque e interrupcao do vasculho")
	# O carro mais PERTO de onde o jogador nasce, e nao o primeiro da lista: com
	# o mapa grande ha carro abandonado no posto, no patio da delegacia e no
	# estacionamento do mercado, e o primeiro da lista podia estar a 600 m de
	# qualquer zumbi que esta ferramenta tem em mao.
	var perto := INF
	for filho in _bairro.get_node("Cenario").get_children():
		if not (filho is Area2D and filho.rotulo == "Carro abandonado"):
			continue
		var d: float = (filho as Node2D).position.distance_to(_jogador.global_position)
		if d < perto:
			perto = d
			_movel = filho
	_jogador.global_position = _movel.position + Vector2(0.0, _movel.tamanho.y / 2.0 + 17.0)
	_foi_tocado = false
	if not _jogador.atingido.is_connected(_ao_ser_tocado):
		_jogador.atingido.connect(_ao_ser_tocado)
	_longe_do_teste(1)

	var zumbi = _zumbis[0]
	# A 210 px ele chega em ~2,3 s, antes dos 3,0 s do carro: mais longe, o carro
	# esvaziava antes do toque e a fase passava sem testar nada (20/10/2026,
	# com o zumbi na metade da velocidade - eram 420 px).
	zumbi.global_position = _jogador.global_position + Vector2(0.0, 210.0)
	# Chamado, ele vem. A perseguicao de verdade so comeca se ele ENXERGAR, que
	# e o que se confere adiante - sem o chamado o teste era sorteio, porque o
	# _olhando dele e sobrescrito pela propria velocidade todo quadro.
	zumbi._estado = VAGANDO
	zumbi.foi_chamado(_jogador.global_position)
	_distancia_inicial = zumbi.global_position.distance_to(_jogador.global_position)

	Input.action_press("vasculhar")
	_passar()

func _conferir_perseguicao() -> void:
	var zumbi = _zumbis[0]
	if zumbi._estado == PERSEGUINDO:
		_chegou_a_perseguir = true

	if _quadros == 30:
		_progresso_antes = _movel._progresso
		if _progresso_antes <= 0.0:
			_erro("o vasculho nem comecou")
		else:
			print("  vasculho em andamento: %.2f s" % _progresso_antes)

	if _foi_tocado:
		if _chegou_a_perseguir:
			print("  enxergou e passou a perseguir")
		else:
			_erro("chegou em voce sem nunca enxergar (nao passou por PERSEGUINDO)")
		print("  tocou: aproximou %.0f px em %d quadros de fisica" % [
			_distancia_inicial - zumbi.global_position.distance_to(_jogador.global_position),
			_quadros])
		# Nao tem que ser zero: o jogador continua com o E segurado, entao o
		# vasculho reinicia no quadro seguinte. O que se confere e que voltou
		# para o comeco.
		if _movel._progresso > 0.15:
			_erro("o toque nao interrompeu o vasculho (%.2f -> %.2f)" % [
				_progresso_antes, _movel._progresso])
		else:
			print("  o toque zerou o vasculho (%.2f -> %.2f)" % [
				_progresso_antes, _movel._progresso])
		Input.action_release("vasculhar")
		_o_toque_tira_vida_e_zerar_acaba_o_dia(zumbi)
		_passar()
		return

	if _quadros > 900:
		_erro("nao chegou em 900 quadros (dist %.0f, estado %d)" % [
			zumbi.global_position.distance_to(_jogador.global_position), zumbi._estado])
		Input.action_release("vasculhar")
		_passar()

## A vida (de volta em 30/09/2026): o toque que acabou de acontecer tirou
## DANO, e zerar a vida acaba o dia na forca, com o jogador acordando em casa
## de vida cheia e a mochila ficando na rua.
func _o_toque_tira_vida_e_zerar_acaba_o_dia(zumbi: Node) -> void:
	var esperada: float = _jogador.VIDA_CHEIA - zumbi.DANO
	if not is_equal_approx(_jogador.vida, esperada):
		_erro("um toque deixou a vida em %.0f, esperado %.0f" % [_jogador.vida, esperada])
	else:
		print("  o toque tirou %.0f de vida (%.0f/%.0f)" % [zumbi.DANO, _jogador.vida, _jogador.VIDA_CHEIA])

	# Zerar: a Travessia troca de cena de verdade, entao a ferramenta sai de
	# "cena atual" pelo tempo da chamada e desmonta a casa que nasceu na raiz.
	_jogador.vida = zumbi.DANO
	var cena_atual := get_tree().current_scene
	get_tree().current_scene = null
	_jogador.levar_dano(zumbi.DANO, Vector2.RIGHT)
	get_tree().current_scene = cena_atual
	for filho in get_tree().root.get_children():
		if filho.name == "Casa":
			filho.free()

	if Travessia.fim_do_dia != Travessia.FimDoDia.SEM_VIDA:
		_erro("zerar a vida nao acabou o dia como SEM_VIDA (fim_do_dia = %d)" % Travessia.fim_do_dia)
	elif not is_equal_approx(_jogador.vida, _jogador.VIDA_CHEIA):
		_erro("depois de cair a vida devia voltar cheia, e esta em %.0f" % _jogador.vida)
	elif Travessia.desfecho == Travessia.Desfecho.CAIU_NA_RUA:
		_erro("na campanha, cair na rua acabou a PARTIDA, e devia custar so o dia")
	else:
		print("  campanha: zerar a vida acabou o dia na forca, e a vida voltou cheia")
	Travessia.fim_do_dia = Travessia.FimDoDia.PELA_PORTA
	Travessia.ficou_na_rua.clear()

	# No hardcore (Joao, 15/10/2026) cair e o fim da partida: a Travessia vai
	# para a tela do fim com o desfecho CAIU_NA_RUA, e nao para a casa.
	Travessia.modo = Travessia.Modo.HARDCORE
	_jogador.vida = zumbi.DANO
	get_tree().current_scene = null
	_jogador.levar_dano(zumbi.DANO, Vector2.RIGHT)
	get_tree().current_scene = cena_atual
	for filho in get_tree().root.get_children():
		if filho.name in ["Casa", "FimDeJogo"]:
			filho.free()
	if Travessia.desfecho != Travessia.Desfecho.CAIU_NA_RUA:
		_erro("no hardcore, zerar a vida nao acabou a partida (desfecho = %d)" % Travessia.desfecho)
	elif Travessia.fim_do_dia == Travessia.FimDoDia.SEM_VIDA:
		_erro("no hardcore, zerar a vida tambem mandou para casa")
	else:
		print("  hardcore: zerar a vida acabou a partida, sem passar pela casa")
	Travessia.modo = Travessia.Modo.CAMPANHA
	Travessia.desfecho = Travessia.Desfecho.VITORIA
	_jogador.vida = _jogador.VIDA_CHEIA

# --- 5. ele entra na casa atras de voce -------------------------------------

func _preparar_dentro_de_casa() -> void:
	print("\n5. o zumbi entra na casa atras de voce")
	var casa := _uma_construcao("casa")
	_jogador.global_position = Construcao.quartos_de(casa)[1].get_center()
	var zumbi = _zumbis[0]
	zumbi.global_position = Construcao.porta_de(casa) + Construcao.normal_de(casa) * 240.0
	# Zerar antes: foi_chamado() recusa quem ja esta perseguindo, e com razao -
	# quem esta em cima de voce nao troca de alvo por causa de um grito.
	zumbi._estado = VAGANDO
	zumbi.foi_chamado(_jogador.global_position)
	_passar()

func _conferir_dentro_de_casa() -> void:
	var zumbi = _zumbis[0]
	var casa: Rect2 = _uma_construcao("casa")["rect"]
	if casa.has_point(zumbi.global_position):
		print("  entrou pelo vao da porta em %d quadros de fisica, ate %s" % [
			_quadros, zumbi.global_position.round()])
		_passar()
		return
	if _quadros > 1200:
		_erro("nao entrou em 1200 quadros (esta em %s, estado %d, alvo %s)" % [
			zumbi.global_position.round(), zumbi._estado, zumbi._ultima_posicao.round()])
		_passar()

# --- 6. quem enxerga chama a horda ------------------------------------------

func _preparar_horda() -> void:
	print("\n6. chamado da horda")
	# Um que vai enxergar o jogador, e tres vagando dentro do alcance do
	# chamado.
	# No meio da praca (30/09/2026): gramado aberto de 48 x 66 m, sem arvore,
	# sem predio e sem carro - linha de visao limpa para os quatro.
	_jogador.global_position = (Mapa.lugar("Praça")["rect"] as Rect2).get_center()
	_longe_do_teste(4)
	_zumbis[0].global_position = _jogador.global_position + Vector2(0.0, 150.0)
	_zumbis[0]._estado = VAGANDO
	# Os vizinhos ficam alem da vista do dia (260) do jogador e dentro do
	# chamado (350) do primeiro: so acordam se ele chamar. Antes um deles ficava
	# a 243 px, dentro da propria vista, e podia acordar sozinho.
	var vizinhos := [Vector2(-200.0, 230.0), Vector2(200.0, 230.0), Vector2(0.0, 300.0)]
	for i in range(1, 4):
		_zumbis[i].global_position = _jogador.global_position + vizinhos[i - 1]
		_zumbis[i]._estado = VAGANDO
	_zumbis[0].foi_chamado(_jogador.global_position)
	_passar()

## **Marca a cada quadro, e so julga no fim.** Ate 16/09/2026 esta conferencia
## lia o estado dos quatro zumbis uma vez so, no quadro 240 - e reprovava em
## cerca de metade das rodadas, dizendo "o primeiro zumbi nao chegou a enxergar
## o jogador".
##
## Ele enxergava, e no **quadro 2**. O que acontecia depois e que ele chegava em
## cima do jogador: a 21 px os dois corpos se empurram, a velocidade dele vira
## para o lado, e o `_olhando` sai da propria velocidade - o jogador sai do cone
## de 110 graus e ele cai para PROCURANDO. No quadro 240 o estado dele era
## legitimamente "procurando", e a pergunta que a ferramenta faz nao e essa:
## e se ele **chegou a** enxergar.
##
## Estado instantaneo nao responde pergunta sobre o que aconteceu. A fase 4 ja
## marcava assim (`_chegou_a_perseguir`); esta nao.
func _conferir_horda() -> void:
	if _zumbis[0]._estado == PERSEGUINDO:
		_horda_enxergou = true
	for i in range(1, 4):
		if _zumbis[i]._estado != VAGANDO:
			_horda_acordados[i] = true

	if _quadros < 240:
		return

	if not _horda_enxergou:
		_erro("o primeiro zumbi nao chegou a enxergar o jogador")
	elif _horda_acordados.is_empty():
		_erro("nenhum dos 3 vizinhos foi chamado")
	else:
		print("  1 enxergou e %d de 3 vizinhos vieram atras" % _horda_acordados.size())
	_passar()

# --- 8. ele nao gruda em voce (01/12/2026) -------------------------------------

## Para onde o jogador corre em cada rodada, com o zumbi em cima dele (ao
## norte). Para o norte nao: ai o zumbi esta no caminho, e parar nele e o certo.
const FUGAS_DO_GRUDE := [["leste", "andar_direita"], ["oeste", "andar_esquerda"], ["sul", "andar_baixo"]]
## Depois do golpe o jogador fica parado isto (0,67 s): e o tempo de o zumbi
## sair do golpe, andar o que o empurrao afastou e encostar o corpo no dele.
const QUADROS_PARADO_NO_GRUDE := 40
const QUADROS_FUGINDO_NO_GRUDE := 60
var _rodada_do_grude := -1
var _tocado_no_grude := -1
var _zumbi_antes_da_fuga := Vector2.ZERO
var _jogador_antes_da_fuga := Vector2.ZERO

## Do jeito que o Joao contou: o zumbi vem do norte perseguindo, bate, o
## jogador fica um instante parado e sai correndo. Um segundo depois o zumbi
## tem que ter ficado para tras, andando so o que a perna dele da. Ate
## 01/12/2026 ele ia junto, a 230 px/s: depois do golpe ele volta a andar para
## cima do jogador, o corpo dele encosta por cima no do jogador e, no modo de
## plataforma do Godot, quem encosta por cima esta "no chao" e e carregado.
func _o_grude() -> void:
	var zumbi = _zumbis[0]
	if _quadros == 1:
		_rodada_do_grude += 1
		if _rodada_do_grude == 0:
			print("\n8. ele nao gruda em voce")
			_longe_do_teste(1)
		if _rodada_do_grude >= FUGAS_DO_GRUDE.size():
			_passar()
			return
		var meio: Vector2 = (Mapa.lugar("Praça")["rect"] as Rect2).get_center()
		_jogador.global_position = meio
		_jogador.vida = _jogador.VIDA_CHEIA
		_jogador._empurrao = Vector2.ZERO
		_foi_tocado = false
		_tocado_no_grude = -1
		zumbi.global_position = meio + Vector2(0.0, -70.0)
		zumbi.vida = zumbi.vida_cheia
		zumbi._estado = VAGANDO
		zumbi._espera_do_toque = 0.0
		zumbi._golpeando = 0.0
		zumbi._memoria_do_toque = 0.0
		zumbi._recuo = Vector2.ZERO
		zumbi._caminho = PackedVector2Array()
		zumbi._recalcular = 0.0
		zumbi.foi_chamado(meio)
		return
	var fuga: Array = FUGAS_DO_GRUDE[_rodada_do_grude]
	if _tocado_no_grude < 0:
		if _foi_tocado:
			_tocado_no_grude = _quadros
		elif _quadros > 600:
			_erro("o zumbi vindo do norte nao chegou a bater em 600 quadros")
			_quadros = 0
		return
	if _quadros == _tocado_no_grude + QUADROS_PARADO_NO_GRUDE:
		_zumbi_antes_da_fuga = zumbi.global_position
		_jogador_antes_da_fuga = _jogador.global_position
		Input.action_press(fuga[1])
		Input.action_press("correr")
	elif _quadros == _tocado_no_grude + QUADROS_PARADO_NO_GRUDE + QUADROS_FUGINDO_NO_GRUDE:
		Input.action_release(fuga[1])
		Input.action_release("correr")
		var distancia: float = zumbi.global_position.distance_to(_jogador.global_position)
		var o_zumbi_andou: float = zumbi.global_position.distance_to(_zumbi_antes_da_fuga)
		var o_jogador_andou: float = _jogador.global_position.distance_to(_jogador_antes_da_fuga)
		# Em um segundo a perna dele da a velocidade de perseguir, e um pouco
		# de folga para o empurrao entre os dois corpos.
		var a_perna_da: float = zumbi.velocidade_perseguindo * 1.0 + 15.0
		if o_jogador_andou < 150.0:
			_erro("correndo para o %s o jogador so andou %.0f px em 1 s: o teste nao mediu a fuga" % [fuga[0], o_jogador_andou])
		elif o_zumbi_andou > a_perna_da:
			_erro("zumbi por cima, jogador correndo para o %s: o zumbi andou %.0f px em 1 s (a perna dele da %.0f) - foi carregado" % [
				fuga[0], o_zumbi_andou, a_perna_da])
		elif distancia < 110.0:
			_erro("zumbi por cima, jogador correndo para o %s: 1 s depois ele esta a %.0f px - grudado" % [fuga[0], distancia])
		else:
			print("  jogador correndo para o %s: 1 s depois o zumbi ficou %.0f px para tras (andou %.0f, o jogador %.0f)" % [
				fuga[0], distancia, o_zumbi_andou, o_jogador_andou])
		_quadros = 0

# --- 9. o tiro que nao mata o deixa atordoado (01/12/2026) ---------------------

## O recuo do tiro dura 0,2 s (12 quadros): a partir daqui ele tem que estar
## parado de verdade.
const QUADROS_DO_RECUO := 14
var _atordoado_em := Vector2.ZERO
## Enorme ate o tiro sair: as contas de quadro abaixo partem dele.
var _quadros_do_susto := 100000
var _mexeu_atordoado := 0.0

## Tres medidas, uma depois da outra, com o mesmo zumbi no meio da praca:
##  a) vindo atras do jogador, leva um tiro: depois do recuo nao sai do lugar
##     ate a animacao acabar, e ai volta a andar para o jogador;
##  b) leva o segundo tiro no meio do susto: a conta recomeca;
##  c) encostado no jogador e atordoado, nao bate; passado o susto, bate.
func _o_atordoado() -> void:
	var zumbi = _zumbis[0]
	var meio: Vector2 = (Mapa.lugar("Praça")["rect"] as Rect2).get_center()
	if _quadros == 1:
		print("\n9. o tiro que nao mata o deixa atordoado")
		_longe_do_teste(1)
		_jogador.global_position = meio
		_jogador.vida = _jogador.VIDA_CHEIA
		_jogador._empurrao = Vector2.ZERO
		zumbi.global_position = meio + Vector2(0.0, 170.0)
		zumbi.vida = zumbi.vida_cheia
		zumbi._estado = VAGANDO
		zumbi._espera_do_toque = 0.0
		zumbi._golpeando = 0.0
		zumbi._memoria_do_toque = 0.0
		zumbi._recuo = Vector2.ZERO
		zumbi._caminho = PackedVector2Array()
		zumbi._recalcular = 0.0
		zumbi.foi_chamado(meio)
		return
	if _quadros == 30:
		# a) Ja vem andando: o tiro (20 de vida, a Beretta) nao mata.
		if zumbi.velocity.length() < 20.0:
			_erro("o zumbi chamado nao estava andando para o jogador (%.0f px/s)" % zumbi.velocity.length())
		zumbi.levar_tiro(20.0, Vector2.DOWN)
		_quadros_do_susto = roundi(zumbi._atordoado * 60.0) if "_atordoado" in zumbi else 0
		if _quadros_do_susto < 20:
			_erro("o tiro que nao mata nao deixou o zumbi atordoado (%d quadros de susto)" % _quadros_do_susto)
			_quadros_do_susto = 45
		_mexeu_atordoado = 0.0
	elif _quadros == 30 + QUADROS_DO_RECUO:
		_atordoado_em = zumbi.global_position
	elif _quadros > 30 + QUADROS_DO_RECUO and _quadros < 30 + _quadros_do_susto - 1:
		_mexeu_atordoado = maxf(_mexeu_atordoado, zumbi.global_position.distance_to(_atordoado_em))
	elif _quadros == 30 + _quadros_do_susto - 1:
		if _mexeu_atordoado > 1.5:
			_erro("atordoado pelo tiro, o zumbi andou %.1f px (devia ficar parado %d quadros)" % [_mexeu_atordoado, _quadros_do_susto])
		else:
			print("  levou o tiro e ficou parado %d quadros (%.2f s), andando %.1f px depois do recuo" % [
				_quadros_do_susto, _quadros_do_susto / 60.0, _mexeu_atordoado])
	elif _quadros == 30 + _quadros_do_susto + 30:
		var voltou: float = _atordoado_em.distance_to(_jogador.global_position) - zumbi.global_position.distance_to(_jogador.global_position)
		if voltou < 15.0:
			_erro("passado o susto o zumbi nao voltou a perseguir (chegou %.0f px mais perto em 0,5 s)" % voltou)
		else:
			print("  passado o susto, voltou a perseguir (%.0f px mais perto em 0,5 s)" % voltou)
		# b) Dois tiros: o segundo, no meio do susto, recomeca a conta.
		zumbi.levar_tiro(20.0, Vector2.DOWN)
	elif _quadros == 30 + _quadros_do_susto + 30 + 30:
		zumbi.levar_tiro(20.0, Vector2.DOWN)
	elif _quadros == 30 + _quadros_do_susto + 30 + 30 + QUADROS_DO_RECUO:
		_atordoado_em = zumbi.global_position
	elif _quadros == 30 + _quadros_do_susto + 30 + 30 + _quadros_do_susto - 2:
		# 30 quadros depois do primeiro destes dois o susto dele ja teria acabado.
		var andou: float = zumbi.global_position.distance_to(_atordoado_em)
		if andou > 1.5 or not (zumbi.has_method("atordoado") and zumbi.atordoado()):
			_erro("o segundo tiro, no meio do susto, nao recomecou a conta (andou %.1f px)" % andou)
		else:
			print("  o segundo tiro no meio do susto recomecou a conta")
		# c) Encostado e atordoado: nao bate.
		_jogador.global_position = meio
		_jogador._empurrao = Vector2.ZERO
		zumbi.global_position = meio + Vector2(0.0, 22.0)
		zumbi.vida = zumbi.vida_cheia
		zumbi._espera_do_toque = 0.0
		zumbi._recuo = Vector2.ZERO
		zumbi.levar_tiro(20.0, Vector2.ZERO)
		_foi_tocado = false
	elif _quadros == 30 + _quadros_do_susto + 30 + 30 + _quadros_do_susto - 2 + _quadros_do_susto - 3:
		if _foi_tocado:
			_erro("atordoado e encostado no jogador, o zumbi bateu")
		else:
			print("  encostado no jogador e atordoado, nao bateu")
	elif _quadros > 30 + _quadros_do_susto + 30 + 30 + _quadros_do_susto - 2 + _quadros_do_susto - 3:
		if _foi_tocado:
			print("  passado o susto, bateu")
			zumbi.vida = zumbi.vida_cheia
			_jogador.vida = _jogador.VIDA_CHEIA
			_passar()
		elif _quadros > 30 + _quadros_do_susto * 3 + 200:
			_erro("passado o susto, o zumbi encostado nao bateu em 2 s")
			_passar()

# --- 7. os tipos e a mistura de cada dia (30/11/2026) ------------------------

## Os campos que todo tipo tem que ter (rua/zumbi.gd, TIPOS).
const CAMPOS_DO_TIPO := ["vida", "dano", "vagando", "perseguindo", "vista", "abertura", "chamado", "escala", "tinta"]
## Quao diferentes duas tintas tem que ser (distancia no cubo RGB) para dois
## tipos do mesmo tamanho se distinguirem de relance.
const TINTAS_DIFERENTES := 0.3
## Quanto a fracao sorteada de um tipo pode fugir da mistura, em 2000 sorteios.
const FOLGA_DO_SORTEIO := 0.04

func _os_tipos() -> void:
	print("\n7. os tipos e a mistura de cada dia")
	var tipos: Dictionary = Zumbi.TIPOS
	var comum: Dictionary = tipos["comum"]

	# Todo tipo esta na ordem do sorteio e tem todos os campos.
	for qual in tipos:
		if not qual in Zumbi.ORDEM_DOS_TIPOS:
			_erro("o tipo '%s' nao esta em ORDEM_DOS_TIPOS: nunca seria sorteado" % qual)
		for campo in CAMPOS_DO_TIPO:
			if not (tipos[qual] as Dictionary).has(campo):
				_erro("o tipo '%s' nao tem '%s'" % [qual, campo])
	for qual in Zumbi.ORDEM_DOS_TIPOS:
		if not tipos.has(qual):
			_erro("ORDEM_DOS_TIPOS cita '%s', que nao existe em TIPOS" % qual)
	if _falhas > 0:
		return

	print("  tipo       vida  dano  vaga  persegue  vista  abertura  chamado  escala  ameaca")
	for qual in Zumbi.ORDEM_DOS_TIPOS:
		var f: Dictionary = tipos[qual]
		print("  %-9s %5.0f %5.0f %5.1f %9.1f %6.0f %9.0f %8.0f %7.2f %7.2f" % [qual, f["vida"], f["dano"],
			f["vagando"], f["perseguindo"], f["vista"], f["abertura"], f["chamado"], f["escala"],
			Zumbi.ameaca_do_tipo(qual)])

	# O comum e o zumbi de sempre, numero por numero.
	var de_sempre := {
		"vida": Zumbi.VIDA_CHEIA, "dano": Zumbi.DANO, "vagando": Zumbi.VELOCIDADE_VAGANDO,
		"perseguindo": Zumbi.VELOCIDADE_PERSEGUINDO, "vista": Zumbi.ALCANCE_DA_VISTA,
		"abertura": Zumbi.ABERTURA_DA_VISTA, "chamado": Zumbi.ALCANCE_DO_CHAMADO, "escala": 1.0,
	}
	for campo in de_sempre:
		if not is_equal_approx(float(comum[campo]), float(de_sempre[campo])):
			_erro("o comum mudou: '%s' e %s e era %s" % [campo, comum[campo], de_sempre[campo]])
	if (comum["tinta"] as Color) != Color(1.0, 1.0, 1.0):
		_erro("o comum ganhou tinta: era o boneco como ele e")

	# O que cada tipo promete.
	var podre: Dictionary = tipos["podre"]
	for campo in ["vida", "dano", "vagando", "perseguindo", "vista", "abertura", "chamado"]:
		if float(podre[campo]) >= float(comum[campo]):
			_erro("o podre nao esta abaixo do comum em '%s' (%s contra %s)" % [campo, podre[campo], comum[campo]])
	var corredor: Dictionary = tipos["corredor"]
	if float(corredor["perseguindo"]) <= Jogador.VELOCIDADE or float(corredor["perseguindo"]) >= Jogador.VELOCIDADE_CORRENDO:
		_erro("o corredor persegue a %.1f: tinha que ficar entre o andar (%.0f) e o correr (%.0f) do jogador" % [
			corredor["perseguindo"], Jogador.VELOCIDADE, Jogador.VELOCIDADE_CORRENDO])
	var parrudo: Dictionary = tipos["parrudo"]
	if float(parrudo["vida"]) <= float(comum["vida"]) or float(parrudo["dano"]) <= float(comum["dano"]):
		_erro("o parrudo nao aguenta nem bate mais que o comum")
	if float(parrudo["perseguindo"]) >= float(comum["perseguindo"]):
		_erro("o parrudo persegue a %.1f: tinha que ser mais lento que o comum (%.1f), para dar para contornar" % [
			parrudo["perseguindo"], comum["perseguindo"]])
	var vigia: Dictionary = tipos["vigia"]
	for campo in ["vista", "abertura", "chamado"]:
		if float(vigia[campo]) <= float(comum[campo]):
			_erro("o vigia nao passa do comum em '%s' (%s contra %s)" % [campo, vigia[campo], comum[campo]])
	# Ninguem alcanca quem corre: fugir tem que continuar possivel.
	for qual in tipos:
		if float(tipos[qual]["perseguindo"]) >= Jogador.VELOCIDADE_CORRENDO:
			_erro("o %s persegue a %.1f, mais que o jogador correndo (%.0f): nao da para fugir" % [
				qual, tipos[qual]["perseguindo"], Jogador.VELOCIDADE_CORRENDO])

	# Quantos tiros cada tipo aguenta, com a 9mm e com a Doze de perto.
	var beretta: Dictionary = Arma.ARMAS["Beretta 9mm"]
	var doze: Dictionary = Arma.ARMAS["Doze 2 canos"]
	var dano_da_beretta: float = float(beretta["dano"]) * float(beretta["projeteis"])
	var dano_da_doze: float = float(doze["dano"]) * float(doze["projeteis"])
	var linha := "  tiros para derrubar (9mm / Doze de perto):"
	for qual in Zumbi.ORDEM_DOS_TIPOS:
		linha += "  %s %d/%d" % [qual, ceili(float(tipos[qual]["vida"]) / dano_da_beretta),
			ceili(float(tipos[qual]["vida"]) / dano_da_doze)]
	print(linha)
	if ceili(float(parrudo["vida"]) / dano_da_beretta) < 10:
		_erro("o parrudo cai com menos de 10 tiros de 9mm: nao e o que pede mais que a 9mm")
	if ceili(float(parrudo["vida"]) / dano_da_doze) > 4:
		_erro("o parrudo pede mais de 4 tiros da Doze de perto: a arma que o jogador ganha para ele nao resolve")

	# Da para distinguir de relance: dois tipos nunca tem o mesmo tamanho e a
	# tinta parecida.
	for i in Zumbi.ORDEM_DOS_TIPOS.size():
		for j in range(i + 1, Zumbi.ORDEM_DOS_TIPOS.size()):
			var a: Dictionary = tipos[Zumbi.ORDEM_DOS_TIPOS[i]]
			var b: Dictionary = tipos[Zumbi.ORDEM_DOS_TIPOS[j]]
			var ta: Color = a["tinta"]
			var tb: Color = b["tinta"]
			var longe := Vector3(ta.r - tb.r, ta.g - tb.g, ta.b - tb.b).length()
			if is_equal_approx(float(a["escala"]), float(b["escala"])) and longe < TINTAS_DIFERENTES:
				_erro("%s e %s tem o mesmo tamanho e tinta parecida (%.2f): nao se distinguem de relance" % [
					Zumbi.ORDEM_DOS_TIPOS[i], Zumbi.ORDEM_DOS_TIPOS[j], longe])

	_os_tipos_no_jogo()
	_a_mistura_de_cada_dia()

## Um zumbi de cada tipo, criado como o cenario cria: os numeros valem nele, o
## boneco veste o tamanho e a tinta com o pe na borda de baixo da caixa, e o
## parrudo aguenta os tiros que a tabela diz.
func _os_tipos_no_jogo() -> void:
	var cenario := _bairro.get_node("Cenario")
	var canto := Mapa.MUNDO.position + Vector2(900.0, 300.0)
	var i := 0
	for qual in Zumbi.ORDEM_DOS_TIPOS:
		i += 1
		var ficha: Dictionary = Zumbi.TIPOS[qual]
		var zumbi = cenario._criar_zumbi(canto + Vector2(120.0 * i, 0.0), -1, qual)
		if zumbi.tipo != qual or not is_equal_approx(zumbi.vida, float(ficha["vida"])) \
				or not is_equal_approx(zumbi.dano, float(ficha["dano"])) \
				or not is_equal_approx(zumbi.velocidade_perseguindo, float(ficha["perseguindo"])) \
				or not is_equal_approx(zumbi.vista, float(ficha["vista"])) \
				or not is_equal_approx(zumbi.chamado, float(ficha["chamado"])):
			_erro("o zumbi criado como '%s' nao ficou com os numeros do tipo" % qual)
		if not is_equal_approx(zumbi.alcance_da_vista(), float(ficha["vista"])):
			_erro("o %s ve a %.0f de dia, e o tipo diz %.0f" % [qual, zumbi.alcance_da_vista(), ficha["vista"]])
		var boneco: Node2D = zumbi.get_node("Boneco")
		if not is_equal_approx(boneco.scale.x, Boneco.ESCALA * float(ficha["escala"])):
			_erro("o boneco do %s esta em escala %.2f, e seria %.2f" % [qual, boneco.scale.x, Boneco.ESCALA * float(ficha["escala"])])
		if boneco.modulate != (ficha["tinta"] as Color):
			_erro("o boneco do %s nao pegou a tinta do tipo" % qual)
		# O pe (o boneco desenha o pe da rotacao sul a `pe` px do desenho abaixo
		# do centro dele) na borda de baixo da caixa de colisao.
		var pe: float = boneco.position.y + float(boneco.get("pe")) * boneco.scale.y
		if absf(pe - Zumbi.TAMANHO.y / 2.0) > 0.01:
			_erro("o pe do %s esta em %.2f, e a borda de baixo da caixa e %.2f" % [qual, pe, Zumbi.TAMANHO.y / 2.0])
		# Os tiros de 9mm que ele aguenta: o ultimo derruba, o penultimo nao.
		var tiros := ceili(float(ficha["vida"]) / 20.0)
		for _n in tiros - 1:
			zumbi.levar_tiro(20.0, Vector2.RIGHT)
		if zumbi.morto:
			_erro("o %s caiu antes do %do tiro de 9mm" % [qual, tiros])
		zumbi.levar_tiro(20.0, Vector2.RIGHT)
		if not zumbi.morto:
			_erro("o %s nao caiu no %do tiro de 9mm" % [qual, tiros])
		zumbi.queue_free()
	# Sem dizer o tipo, quem chama de fora recebe um comum - em qualquer dia.
	var dia := Travessia.dia
	Travessia.dia = 7
	var de_fora = cenario._criar_zumbi(canto + Vector2(0.0, 200.0))
	Travessia.dia = dia
	if de_fora.tipo != "comum":
		_erro("_criar_zumbi sem tipo deu um '%s' no dia 7: o zumbi de posto do tutorial tem que ser comum" % de_fora.tipo)
	de_fora.queue_free()
	if _falhas == 0:
		print("  um de cada tipo: numeros, tamanho, tinta e pe no lugar; cada um cai no tiro que a tabela diz")

## A mistura de cada dia, o sorteio e a ameaca.
func _a_mistura_de_cada_dia() -> void:
	var dias: int = Zumbi.MISTURA_POR_DIA.size()
	print("  dia   " + "  ".join(Zumbi.ORDEM_DOS_TIPOS) + "   pontos  ameaca media  ameaca do dia")
	var pontos: int = Mapa.mundo()["zumbis"].size()
	var anterior := -INF
	for dia in range(1, Travessia.PRAZO_DA_CURA + 1):
		var mistura: Dictionary = Zumbi.mistura_do_dia(dia)
		var soma := 0.0
		for qual in mistura:
			if not Zumbi.TIPOS.has(qual):
				_erro("a mistura do dia %d cita '%s', que nao e tipo" % [dia, qual])
			soma += float(mistura[qual])
		if absf(soma - 1.0) > 0.001:
			_erro("a mistura do dia %d soma %.3f, e tinha que somar 1" % [dia, soma])
		var na_rua := pontos + Cenario.zumbis_a_mais_no_dia(pontos, dia, Travessia.PRAZO_DA_CURA)
		var ameaca := float(na_rua) * Zumbi.ameaca_da_mistura(dia)
		var fracoes := ""
		for qual in Zumbi.ORDEM_DOS_TIPOS:
			fracoes += "%7.0f%%" % (float(mistura.get(qual, 0.0)) * 100.0)
		print("  %3d %s %8d %13.2f %14.1f" % [dia, fracoes, na_rua, Zumbi.ameaca_da_mistura(dia), ameaca])
		# Do dia 2 ao 7 a rua so aperta. (O dia 2 pode ser mais leve que o 1: e a
		# primeira saida do bairro, e o podre esta la para isso.)
		if dia >= 3 and dia <= 7 and ameaca <= anterior:
			_erro("a ameaca do dia %d (%.1f) nao passa a do dia %d (%.1f)" % [dia, ameaca, dia - 1, anterior])
		anterior = ameaca
	# O dia 1 e so comum; depois do ultimo dia da tabela vale o ultimo.
	var primeiro: Dictionary = Zumbi.mistura_do_dia(1)
	if primeiro.size() != 1 or not is_equal_approx(float(primeiro.get("comum", 0.0)), 1.0):
		_erro("o dia 1 nao e so comum: o tutorial e as ferramentas contam com isso")
	if Zumbi.mistura_do_dia(dias + 5) != Zumbi.mistura_do_dia(dias):
		_erro("depois do dia %d a mistura nao e a do ultimo dia da tabela" % dias)
	for semente in 200:
		if Zumbi.tipo_sorteado(semente, 1) != "comum":
			_erro("o sorteio do dia 1 deu '%s' para o ponto %d" % [Zumbi.tipo_sorteado(semente, 1), semente])
			break

	# O sorteio: o mesmo ponto no mesmo dia da o mesmo tipo, e as fracoes
	# sorteadas batem com a mistura.
	for dia in range(2, dias + 1):
		var contagem := {}
		for semente in 2000:
			var qual: String = Zumbi.tipo_sorteado(semente, dia)
			if qual != Zumbi.tipo_sorteado(semente, dia):
				_erro("o ponto %d deu dois tipos no dia %d" % [semente, dia])
				break
			contagem[qual] = int(contagem.get(qual, 0)) + 1
		var mistura: Dictionary = Zumbi.mistura_do_dia(dia)
		for qual in Zumbi.ORDEM_DOS_TIPOS:
			var sorteada := float(contagem.get(qual, 0)) / 2000.0
			var pedida := float(mistura.get(qual, 0.0))
			if absf(sorteada - pedida) > FOLGA_DO_SORTEIO:
				_erro("no dia %d o sorteio deu %.0f%% de %s, e a mistura pede %.0f%%" % [
					dia, sorteada * 100.0, qual, pedida * 100.0])
	# Um dia nao repete o sorteio do outro: senao o mesmo ponto teria o mesmo
	# zumbi a semana inteira.
	var iguais := 0
	for semente in 400:
		if Zumbi.tipo_sorteado(semente, 6) == Zumbi.tipo_sorteado(semente, 7):
			iguais += 1
	if iguais > 360:
		_erro("o sorteio do dia 6 e o do dia 7 deram o mesmo tipo em %d de 400 pontos" % iguais)
	if _falhas == 0:
		print("  cada mistura soma 1, o dia 1 e so comum, o sorteio e estavel e bate com a mistura, e a ameaca cresce do dia 2 ao 7")
