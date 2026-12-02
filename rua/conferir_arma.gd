extends Node
## Ferramenta. **Rode esta cena (F6) depois de mexer nas armas, nas balas ou
## no que sai dos moveis.**
##
## Confere as sete coisas que fazem a arma **servir** a core mechanic em vez de
## competir com ela:
##
##  1. voce **comeca com ela** (30/09/2026): a Beretta nao esta em movel nenhum
##     do mapa, a partida abre com um pente - e so ele, desde 30/11/2026 -, e
##     as balas estao espalhadas por muitos moveis, todas do calibre de arma
##     que voce tem;
##  2. balas sao **equipamento e nao loot**: vao para o cinto, nao ocupam vaga
##     na mochila e nao se perdem no dia que deu errado;
##  3. **sem municao nao atira**, e atirar gasta;
##  4. o tiro **tira vida e nao mata de uma vez** (03/10/2026: o zumbi tem
##     vida; o 1o tiro fere, o ultimo derruba), e **parede corta o tiro** - e,
##     nas barreiras (21/10/2026), muro corta, grade e tapume nao;
##  5. o tiro **chama a horda** num raio maior que o chamado de um zumbi;
##  6. o zumbi baleado **nao renasce hoje** - senao atirar nao serviria de nada;
##  7. **as oito armas** da lista do Joao (05/10/2026) existem na ficha, tem
##     desenho e ferem; o `Q` so troca entre as que voce tem (30/11/2026: arma
##     se ganha em missao); e o corpo do zumbi **se vasculha** (item 4).
##
## A 6 e a que quebra sem dar erro: o povoamento por proximidade faz nascer
## zumbi perto de voce, e sem a anotacao ele repunha o que voce acabou de
## matar, dois segundos depois, para sempre.

const Construcao := preload("res://rua/construcao.gd")
const Mapa := preload("res://rua/mapa.gd")
const Arma := preload("res://rua/arma.gd")
const Zumbi := preload("res://rua/zumbi.gd")
const Mochila := preload("res://rua/mochila.gd")
const Camadas := preload("res://rua/camadas.gd")
const CENA_DA_RUA := preload("res://rua/rua.tscn")
const CENA_DA_HUD := preload("res://rua/hud.tscn")

## Quanto dura, no maximo, a gravacao de UM tiro (o revolver, o mais comprido,
## tem 1,5 s com a cauda).
const MAIOR_SOM_DE_TIRO := 1.6

var _falhas := 0

var _quadros := 0
var _feito := false

var _rua: Node
var _jogador: Node2D
var _arma: Arma
var _mochila: Mochila
var _cenario: Node

func _ready() -> void:
	_limpar()
	_rua = CENA_DA_RUA.instantiate()
	add_child(_rua)
	_jogador = _rua.get_node("Jogador")
	_arma = _rua.get_node("Jogador/Arma")
	_mochila = _rua.get_node("Mochila")
	_cenario = _rua.get_node("Cenario")
	# Esta ferramenta teleporta o jogador para montar cada cena; com o
	# povoamento ligado o cenario liberaria os zumbis que ela esta medindo.
	_cenario.povoa_por_proximidade = false
	_rua.get_node("Relogio").set_process(false)

## Em fases e em quadro de FISICA, e nao tudo de uma vez.
##
## O tiro e raycast, e **zumbi criado e baleado no mesmo quadro nao existe ainda
## para a fisica** - o servidor so conhece a posicao nova no passo seguinte. A
## primeira versao desta ferramenta media exatamente isso e acusava a arma de
## nao matar. E o mesmo motivo pelo qual o conferir_zumbi posiciona num quadro e
## consulta tres depois.
var _fase := 0

func _physics_process(_delta: float) -> void:
	_quadros += 1
	if _feito or _quadros < 4:
		return

	match _fase:
		0:
			_comeca_com_ela()
			_balas_sao_equipamento()
			_sem_municao_nao_atira()
			_passar()
		1: _preparar_o_tiro(); _passar()
		2: pass
		3: pass
		4: _conferir_o_tiro(); _passar()
		5: _preparar_a_parede(); _passar()
		6: pass
		7: pass
		8: _conferir_a_parede(); _passar()
		9: _preparar_os_materiais(); _passar()
		10: pass
		11: pass
		12: _conferir_os_materiais(); _passar()
		13: _preparar_as_armas(); _passar()
		14: pass
		15: pass
		16:
			_conferir_as_armas()
			_conferir_a_postura()
			_o_tiro_chama_a_horda()
			_o_baleado_nao_renasce()
			_feito = true
			_limpar()
			print("\n%s" % ("SEM PROBLEMAS" if _falhas == 0 else "%d PROBLEMA(S)" % _falhas))
			get_tree().quit(0 if _falhas == 0 else 1)
	if _fase in [2, 3, 6, 7, 10, 11, 14, 15]:
		_passar()

func _passar() -> void:
	_fase += 1

func _erro(texto: String) -> void:
	_falhas += 1
	print("  FALHA: " + texto)

## O estado de comeco de partida, que e o que o Travessia tem ao nascer.
func _limpar() -> void:
	Travessia.arma = Travessia.ARMA_DE_COMECO
	_ter_so(PackedStringArray([Travessia.ARMA_DE_COMECO]))
	Travessia.balas = Travessia.balas_de_comeco()
	Travessia.ingredientes.clear()
	Travessia.tem_a_cura = false
	Travessia.chegou_hoje.clear()
	Travessia.ficou_na_rua.clear()
	Travessia.moveis_vazios.clear()
	Travessia.fim_do_dia = Travessia.FimDoDia.PELA_PORTA

## Poe em `Travessia.armas` exatamente estas, na ordem.
func _ter_so(nomes: PackedStringArray) -> void:
	Travessia.armas.clear()
	for nome in nomes:
		Travessia.armas.append(nome)

func _moveis() -> Array[Node]:
	var lista: Array[Node] = []
	for filho in _cenario.get_children():
		if filho is Area2D and "achados" in filho:
			lista.append(filho)
	return lista

func _caixinhas_em(movel: Node) -> int:
	var n := 0
	for achado in movel.achados:
		if Construcao.e_municao(achado):
			n += 1
	return n

## Quantas caixinhas de cada calibre ha no movel.
func _caixinhas_por_calibre(movel: Node) -> Dictionary:
	var contagem := {}
	for achado in movel.achados:
		if Construcao.e_municao(achado):
			var calibre := Construcao.calibre_de(achado)
			contagem[calibre] = contagem.get(calibre, 0) + 1
	return contagem

# --- 1. voce comeca com ela -------------------------------------------------

func _comeca_com_ela() -> void:
	print("\n1. voce comeca com ela")
	# So a Beretta e um pente (a regra de design de 30/09/2026; de 05/10 a
	# 30/11/2026 o cinto nascia com 15 de cada calibre, para os testes).
	var cinto: Dictionary = Travessia.balas_de_comeco()
	if Travessia.BALAS_DE_COMECO <= 0:
		_erro("a partida comeca com %d balas - a arma nasce inutil" % Travessia.BALAS_DE_COMECO)
	elif cinto.size() != 1 or cinto.get(Travessia.CALIBRE_DE_COMECO, 0) != Travessia.BALAS_DE_COMECO:
		_erro("o cinto de comeco nao e so um pente de %s: %s" % [Travessia.CALIBRE_DE_COMECO, cinto])
	elif Travessia.armas.size() != 1 or Travessia.armas[0] != Travessia.ARMA_DE_COMECO:
		_erro("a partida nao comeca so com a %s: %s" % [Travessia.ARMA_DE_COMECO, Travessia.armas])
	else:
		print("  a partida abre com a Beretta e %d balas, e so" % Travessia.BALAS_DE_COMECO)

	# A HUD mostra a arma desde o primeiro quadro, sem precisar achar nada.
	var hud := CENA_DA_HUD.instantiate()
	add_child(hud)
	hud._process(0.0)
	var esquerda: String = (hud.get_node("Esquerda") as Label).text
	if not esquerda.contains("Beretta"):
		_erro("a HUD nao mostra a Beretta desde o comeco: \"%s\"" % esquerda)
	else:
		print("  a HUD diz \"%s\"" % esquerda)
	hud.free()

	# Nenhum movel tem a arma, nem nada que nao seja bala ou o que se arremessa
	# - o loot generico saiu do jogo em 30/09/2026, a pedra e a garrafa
	# entraram em 21/10/2026 (Joao: "vou criar alguns outros tipos de itens pra
	# serem encontrados") e os documentos sairam em 30/11/2026. O item de
	# missao nao nasce com o mapa: quem o poe e a campanha, que aqui nao roda.
	var com_balas := 0
	var estranhos := {}
	var calibres := {}
	for movel in _moveis():
		if _caixinhas_em(movel) > 0:
			com_balas += 1
		for achado in movel.achados:
			if Construcao.e_item_de_missao(achado):
				estranhos[achado] = true
			elif Construcao.e_municao(achado):
				calibres[Construcao.calibre_de(achado)] = true
	if not estranhos.is_empty():
		_erro("ha item que nao e bala nem arremessavel no mapa: %s" % ", ".join(estranhos.keys()))
	print("  balas em %d de %d moveis" % [com_balas, _moveis().size()])
	if com_balas < 2:
		_erro("as balas tem menos de duas fontes no mapa")
	# A caixinha e do calibre de uma arma que ele tem (30/11/2026): so com a
	# Beretta, o mapa inteiro rende 9mm - bala de arma que nao existe no jogo
	# nao e achado.
	if calibres.keys() != [Travessia.CALIBRE_DE_COMECO]:
		_erro("so com a Beretta, o mapa rende calibre que nao e o dela: %s" % ", ".join(calibres.keys()))
	else:
		print("  todas as caixinhas sao %s, o calibre da arma que ele tem" % Construcao.MUNICOES[Travessia.CALIBRE_DE_COMECO])

# --- 2. balas sao equipamento, nao loot ------------------------------------

func _balas_sao_equipamento() -> void:
	print("\n2. balas sao equipamento, nao loot")
	var com_balas: Node = null
	for movel in _moveis():
		if _caixinhas_em(movel) > 0:
			com_balas = movel
			break
	if com_balas == null:
		return

	var caixinhas := _caixinhas_em(com_balas)
	var por_calibre := _caixinhas_por_calibre(com_balas)
	var balas_antes := Travessia.total_de_balas()
	var antes_por_calibre: Dictionary = Travessia.balas.duplicate()
	var vagas_antes := _mochila.quantos()
	com_balas._esvaziar()

	# Cada caixinha vai para o calibre dela (05/10/2026), e a soma bate.
	var calibre_errado := ""
	for calibre in por_calibre:
		var esperado_no_calibre: int = antes_por_calibre.get(calibre, 0) + por_calibre[calibre] * Construcao.MUNICAO_POR_ACHADO
		if Travessia.balas.get(calibre, 0) != esperado_no_calibre:
			calibre_errado = calibre
	var esperado := balas_antes + caixinhas * Construcao.MUNICAO_POR_ACHADO
	if Travessia.total_de_balas() != esperado:
		_erro("vasculhar %d caixinha(s) levou as balas de %d para %d, esperado %d"
			% [caixinhas, balas_antes, Travessia.total_de_balas(), esperado])
	elif not calibre_errado.is_empty():
		_erro("as balas %s nao foram para o calibre delas (cinto: %s)" % [calibre_errado, Travessia.balas])
	elif _mochila.quantos() != vagas_antes:
		_erro("as balas foram para a mochila")
	elif not com_balas.achados.is_empty():
		_erro("ficou coisa no movel depois do vasculho: %s" % ", ".join(com_balas.achados))
	else:
		print("  %s: %d caixinha(s) %s viraram %d balas no cinto, cada uma no seu calibre; a mochila continua com %d"
			% [com_balas.rotulo, caixinhas, por_calibre, caixinhas * Construcao.MUNICAO_POR_ACHADO, _mochila.quantos()])

	# E o dia que deu errado nao tira as balas.
	Travessia.municao = 12
	var cena_atual := get_tree().current_scene
	get_tree().current_scene = null
	Travessia.entrar_em_casa(Travessia.FimDoDia.AMANHECEU_NA_RUA)
	get_tree().current_scene = cena_atual
	for filho in get_tree().root.get_children():
		if filho.name == "Casa":
			filho.free()

	if Travessia.municao != 12:
		_erro("o dia que deu errado mexeu nas balas (%d) - o mapa nao repoe, isso e beco sem saida"
			% Travessia.municao)
	else:
		print("  amanhecer na rua perdeu a mochila e **nao** as balas")

# --- 3. sem municao nao atira -----------------------------------------------

func _sem_municao_nao_atira() -> void:
	print("\n3. a municao")
	Travessia.municao = 0
	_arma._espera = 0.0
	_arma._atirar()
	if Travessia.municao != 0:
		_erro("atirar com 0 balas mexeu na municao: %d" % Travessia.municao)
	else:
		print("  com 0 balas, atirar nao faz nada")

	Travessia.municao = 3
	_arma._espera = 0.0
	_arma._atirar()
	if Travessia.municao != 2:
		_erro("um tiro gastou %d balas" % (3 - Travessia.municao))
	else:
		print("  um tiro gasta uma bala; %d balas por caixinha achada"
			% Construcao.MUNICAO_POR_ACHADO)

# --- 4. o tiro mata, e a parede corta ---------------------------------------

var _alvo: Node2D

## Os dois **no mesmo quarto**, separados na horizontal: afastar na vertical
## poria o jogador do outro lado da parede.
func _preparar_o_tiro() -> void:
	print("\n4. o tiro")
	Travessia.municao = 9
	var casa := _uma_casa()
	if casa.is_empty():
		_erro("nao achei casa para conferir o tiro")
		return
	var alvo := Construcao.quartos_de(casa)[0].get_center()
	_alvo = _um_zumbi_em(alvo)
	# Ao longo da FACHADA, e nao sempre em x: numa casa de porta leste/oeste a
	# largura do quarto corre em y, nao em x.
	_jogador.global_position = alvo + Construcao.eixo_da_fachada(casa) * -220.0

## O 1o tiro tira o dano da arma e deixa de pe; os seguintes, ate a vida
## acabar, derrubam. O morto nao some na hora (fica no chao como corpo), entao
## o que se le e `morto`, e nao `is_queued_for_deletion`. E o corpo tem que
## ser vasculhavel (05/10/2026): sem caixa de movel e sem bloquear a passagem.
func _conferir_o_tiro() -> void:
	if _alvo == null:
		return
	_apontar_para(_alvo.global_position)
	if _alvo.tipo != "comum":
		_erro("o alvo do tiro e um '%s': a conta dos tiros e contra o comum" % _alvo.tipo)
	var vida_cheia: float = _alvo.vida_cheia
	var dano: float = _arma.ficha()["dano"]
	var tiros := int(ceilf(vida_cheia / dano))
	_arma._espera = 0.0
	_arma._atirar()
	if _alvo.morto:
		_erro("um tiro so derrubou - a vida do zumbi (%.0f) nao esta valendo" % vida_cheia)
	elif not is_equal_approx(_alvo.vida, vida_cheia - dano):
		_erro("o tiro na mira, a 220 px e sem parede, nao tirou vida (%.0f de %.0f)"
			% [_alvo.vida, vida_cheia])
	else:
		for i in tiros - 1:
			_arma._espera = 0.0
			_arma._atirar()
		if not _alvo.morto:
			_erro("%d tiros na mira nao derrubaram (vida %.0f de %.0f)"
				% [tiros, _alvo.vida, vida_cheia])
		else:
			print("  no mesmo quarto e na mira: o 1o tiro tirou %.0f de %.0f, o %do derrubou"
				% [dano, vida_cheia, tiros])
			_conferir_o_corpo()
	_alvo.queue_free()

func _conferir_o_corpo() -> void:
	var corpo := _alvo.get_node_or_null("Corpo")
	if corpo == null:
		_erro("o morto nao virou vasculhavel - nao da para acessar o inventario dele")
	elif corpo.solido or corpo.desenhar_caixa:
		_erro("o corpo do zumbi bloqueia a passagem ou desenha caixa de movel")
	elif corpo.achados != _alvo.inventario:
		_erro("o que sai do corpo nao e o inventario do zumbi")
	else:
		print("  o corpo se vasculha (\"%s\", %.1f s) e esta %s" % [corpo.rotulo, corpo.duracao,
			"vazio - nada no zumbi por enquanto" if corpo.achados.is_empty() else str(corpo.achados)])

var _casa_da_parede: Dictionary

## Da rua, com a parede da fachada no meio: o alvo na sala, logo atras dela e
## longe do vao da porta, e o jogador na calcada, do outro lado. Ate 20/10/2026
## o alvo ficava no quarto do fundo; com o alcance pela metade o jogador teve
## de chegar a porta, o raio passava pelo vao e quem parava o tiro era a
## estante da sala - a fase media o movel, nao a parede.
func _preparar_a_parede() -> void:
	var casa := _uma_casa()
	if casa.is_empty():
		return
	_casa_da_parede = casa
	var porta := Construcao.porta_de(casa)
	var para_fora := Construcao.normal_de(casa)
	var ao_lado := Construcao.eixo_da_fachada(casa) * Construcao.frente_de(casa) * 0.3
	_alvo = _um_zumbi_em(porta + ao_lado - para_fora * 60.0)
	_jogador.global_position = porta + ao_lado + para_fora * 60.0

func _conferir_a_parede() -> void:
	if _alvo == null:
		return
	# A prova de que e a parede que esta no meio: o primeiro obstaculo do raio,
	# sem o jogador e sem o alvo, cai numa parede de fora da casa de teste.
	var consulta := PhysicsRayQueryParameters2D.create(_jogador.global_position, _alvo.global_position)
	consulta.exclude = [_jogador.get_rid(), _alvo.get_rid()]
	var batida := get_viewport().find_world_2d().direct_space_state.intersect_ray(consulta)
	var na_parede := false
	if not batida.is_empty():
		for parede in Construcao.paredes_externas(_casa_da_parede):
			if parede.grow(1.0).has_point(batida["position"]):
				na_parede = true
	if not na_parede:
		_erro("entre o jogador e o alvo nao e a parede da fachada que esta no meio - a fase nao mede a parede")
		_alvo.queue_free()
		return
	_apontar_para(_alvo.global_position)
	_arma._espera = 0.0
	_arma._atirar()
	if _alvo.vida < _alvo.VIDA_CHEIA:
		_erro("o tiro atravessou a parede da fachada e feriu quem estava na sala")
	else:
		print("  atras da parede da fachada: o tiro para nela")
	_alvo.queue_free()

## O tiro e os materiais (21/10/2026): tres barreiras de teste na praca, uma de
## cada material, cada uma com um zumbi atras. O tiro passa pela grade e pelo
## tapume - chapa fina - e para no muro (rua/camadas.gd).
const MATERIAIS_DO_TIRO := [
	{ "nome": "grade", "camada": Camadas.SO_CORPO, "passa": true },
	{ "nome": "tapume", "camada": Camadas.CORPO_E_VISAO, "passa": true },
	{ "nome": "muro", "camada": Camadas.SOLIDO, "passa": false },
	# A cobertura baixa (21/10/2026): de pe a bala passa por cima; agachado, para.
	{ "nome": "cobertura baixa, atirando de pe", "camada": Camadas.COBERTURA_BAIXA, "passa": true },
	{ "nome": "cobertura baixa, atirando agachado", "camada": Camadas.COBERTURA_BAIXA, "agachado": true, "passa": false },
]
var _materiais: Array = []

func _preparar_os_materiais() -> void:
	print("\n4b. o tiro e os materiais")
	# Um tiro por material, de pente cheio: sem bala o "parou" seria falta de
	# municao, e nao a barreira.
	Travessia.municao = 15
	var meio := (Mapa.lugar("Praça")["rect"] as Rect2).get_center()
	for i in MATERIAIS_DO_TIRO.size():
		var onde := meio + Vector2(-600.0 + 300.0 * i, 0.0)
		var barreira := StaticBody2D.new()
		barreira.collision_layer = MATERIAIS_DO_TIRO[i]["camada"]
		barreira.collision_mask = 0
		var forma := CollisionShape2D.new()
		forma.shape = RectangleShape2D.new()
		(forma.shape as RectangleShape2D).size = Vector2(160.0, 6.0)
		barreira.add_child(forma)
		_rua.add_child(barreira)
		barreira.global_position = onde
		_materiais.append({ "barreira": barreira, "alvo": _um_zumbi_em(onde + Vector2(0.0, 50.0)), "onde": onde })

func _conferir_os_materiais() -> void:
	for i in _materiais.size():
		var m: Dictionary = _materiais[i]
		var material: Dictionary = MATERIAIS_DO_TIRO[i]
		var alvo: Node2D = m["alvo"]
		_jogador.global_position = (m["onde"] as Vector2) + Vector2(0.0, -50.0)
		_jogador.agachar(material.get("agachado", false))
		_apontar_para(alvo.global_position)
		_arma._espera = 0.0
		_arma._atirar()
		_jogador.agachar(false)
		var passou: bool = alvo.vida < alvo.VIDA_CHEIA
		if passou != material["passa"]:
			_erro("atras de %s, o tiro %s" % [material["nome"], "passou" if passou else "parou"])
		else:
			print("  atras de %s: o tiro %s" % [material["nome"], "passa" if passou else "para"])
		(m["barreira"] as Node).queue_free()
		alvo.queue_free()

## A casa de teste: a mais perto de onde o jogador nasce com a frente livre e
## com pelo menos 560 px de fachada - o tiro da fase 4 e dado de 220 px de
## lado dentro da sala, e numa casa estreita o jogador nasceria dentro da
## parede.
func _uma_casa() -> Dictionary:
	var arvores: Array = _cenario._arvores
	return Mapa.construcao_com_a_frente_livre("casa", Mapa.onde_o_jogador_nasce(), 340.0, 560.0, arvores)

## **Um comum, dito** (30/11/2026): desde que o zumbi tem tipo (rua/zumbi.gd,
## TIPOS), as contas daqui - o quinto tiro da Beretta derruba, cada arma tira
## o dano da ficha - sao contra o zumbi de sempre, e nao contra o que a
## mistura do dia sortear.
func _um_zumbi_em(onde: Vector2) -> Node2D:
	var zumbi = _cenario._criar_zumbi(onde, -1, "comum")
	# set_physics_process(false): sem isto ele anda entre o posicionamento e o
	# tiro, e o teste passa a medir sorte.
	zumbi.set_physics_process(false)
	zumbi.velocity = Vector2.ZERO
	return zumbi

func _apontar_para(onde: Vector2) -> void:
	_arma._mira = (onde - _arma.global_position).normalized()

# --- 7. as oito armas -------------------------------------------------------

var _alvo_das_armas: Node2D

## A distancia do alvo das oito armas. Eram 220 px ate 20/10/2026: com o zumbi
## pela metade, a 220 ele ocupava metade do angulo, e a Fireagle (5 graus de
## desvio) errava uma rodada em cinco.
const DISTANCIA_DAS_ARMAS := 110.0

## Um zumbi a DISTANCIA_DAS_ARMAS do jogador, na praca, para cada arma atirar
## nele.
func _preparar_as_armas() -> void:
	_jogador.global_position = (Mapa.lugar("Praça")["rect"] as Rect2).get_center()
	_alvo_das_armas = _um_zumbi_em(_jogador.global_position + Vector2(0.0, DISTANCIA_DAS_ARMAS))

## A lista do Joao (05/10/2026). Cada arma existe na ficha, tem desenho em
## rua/arte/armas/ e, na mao, fere o zumbi a 110 px - a escopeta com pelo menos
## um dos projeteis. A vida do alvo volta a cada tiro, para cada arma medir do
## zero; no fim a Beretta volta para a mao.
func _conferir_as_armas() -> void:
	print("\n7. as oito armas")
	var lista := ["Revólver 38", "Beretta 9mm", "Doze 2 canos", "Benelli semiauto",
		"CTT40", "Fireagle 9mm", "Fall", "M4"]
	for nome in lista:
		if not Arma.ARMAS.has(nome):
			_erro("a arma \"%s\" da lista nao esta na ficha" % nome)
	if Arma.ARMAS.size() != lista.size():
		_erro("a ficha tem %d armas; a lista do Joao tem %d" % [Arma.ARMAS.size(), lista.size()])
	if _alvo_das_armas == null:
		return

	var desenho := _arma.get_node("Desenho") as Sprite2D
	# Cada arma atira com a municao do calibre dela, entao todos levam balas.
	for calibre in Construcao.MUNICOES:
		Travessia.balas[calibre] = 99
	_apontar_para(_alvo_das_armas.global_position)
	for nome in Arma.ORDEM:
		if not Arma.ARMAS.has(nome):
			continue
		_arma.trocar(nome)
		var ficha: Dictionary = Arma.ARMAS[nome]
		if desenho.texture == null:
			_erro("%s: sem desenho em rua/arte/armas/%s.png" % [nome, ficha["desenho"]])
			continue
		# Os pontos do desenho (01/12/2026, com as armas redesenhadas maiores):
		# a mao no cabo, a boca do cano, o apoio da outra mao nas longas e a
		# janela do estojo tem que estar na ficha e cair dentro do desenho -
		# e deles que saem os bracos, o clarao e o estojo (rua/bracos.gd).
		var tamanho := Vector2(desenho.texture.get_size())
		for ponto in ["mao", "boca", "apoio", "janela"]:
			if not ficha.has(ponto):
				continue
			var p: Vector2 = ficha[ponto]
			if p.x < 0.0 or p.y < 0.0 or p.x >= tamanho.x or p.y >= tamanho.y:
				_erro("%s: o ponto `%s` %s esta fora do desenho de %s" % [nome, ponto, p, tamanho])
		if not ficha.has("boca"):
			_erro("%s: a ficha nao diz onde e a boca do cano" % nome)
		if ficha["classe"] != "curta" and not ficha.has("apoio"):
			_erro("%s: arma longa sem o ponto de apoio da outra mao" % nome)
		if ficha["estojo"] and not ficha.has("janela"):
			_erro("%s: cospe estojo e a ficha nao diz por onde" % nome)
		# O som do disparo existe e e **um tiro so** (01/12/2026, Joao: "a doze
		# 2 canos ta fazendo 3 sons de tiro quando deveria ser de 1 tiro so" - a
		# gravacao do Drive tinha tres tiros em 3,7 s).
		var disparo := Som.carregar("armas/" + String(ficha["som"]))
		if disparo == null:
			_erro("%s: nao ha som/armas/%s" % [nome, ficha["som"]])
		elif disparo.get_length() > MAIOR_SOM_DE_TIRO:
			_erro("%s: o som do tiro (armas/%s) dura %.1f s - e mais de um tiro na gravacao" % [nome, ficha["som"], disparo.get_length()])
		var antes: float = _alvo_das_armas.vida
		var calibre: String = ficha["municao"]
		var balas_antes: int = Travessia.balas[calibre]
		_arma._espera = 0.0
		_arma._atirar()
		# O que se ve do tiro: a arma erguida na hora e o chute da mola.
		if _arma._recuo <= 0.0 or _arma._subida <= 0.0 or _arma.erguida() < 1.0:
			_erro("%s: o tiro nao ergueu a arma ou nao deu o coice (recuo %.1f, subida %.2f, erguida %.2f)" % [
				nome, _arma._recuo, _arma._subida, _arma.erguida()])
		var tirou: float = antes - _alvo_das_armas.vida
		var maximo := float(ficha["dano"]) * int(ficha["projeteis"])
		if not Construcao.MUNICOES.has(calibre):
			_erro("%s: o calibre \"%s\" nao tem municao em Construcao.MUNICOES" % [nome, calibre])
		elif Travessia.balas[calibre] != balas_antes - 1:
			_erro("%s: o tiro nao gastou uma bala %s (%d -> %d)" % [nome, calibre, balas_antes, Travessia.balas[calibre]])
		elif tirou <= 0.0:
			_erro("%s: o tiro a %.0f px nao feriu" % [nome, DISTANCIA_DAS_ARMAS])
		elif tirou > maximo + 0.01:
			_erro("%s: tirou %.0f, mais que %d x %.0f" % [nome, tirou, ficha["projeteis"], ficha["dano"]])
		else:
			print("  %s (%s, %s): %d x %.0f de dano, %s, tirou %.0f; desenho %d x %d" % [
				nome, ficha["classe"], Construcao.MUNICOES[calibre], ficha["projeteis"], ficha["dano"],
				"automatica" if ficha["automatica"] else "um tiro por clique", tirou,
				desenho.texture.get_width(), desenho.texture.get_height()])
		_alvo_das_armas.vida = _alvo_das_armas.VIDA_CHEIA
	_arma.trocar(Travessia.ARMA_DE_COMECO)
	if Travessia.arma != Travessia.ARMA_DE_COMECO:
		_erro("a Beretta nao voltou para a mao depois da troca")
	_alvo_das_armas.queue_free()
	_o_q_troca_entre_as_que_ele_tem()
	# O cinto e as armas de volta ao comeco, para os testes seguintes.
	Travessia.balas = Travessia.balas_de_comeco()
	_ter_so(PackedStringArray([Travessia.ARMA_DE_COMECO]))

# --- 8. a postura ------------------------------------------------------------

## Poe o jogador mirando parado para `direcao`, com a arma erguida e a troca
## de mao ja terminada, e refaz a pose.
func _mirar_parado(bracos: Node, direcao: Vector2) -> void:
	var d := direcao.normalized()
	_jogador._olhando = d
	_arma._mira = d
	_arma._angulo_da_mira = d.angle()
	_arma._apontada = d
	_arma.erguer = true
	_arma._erguida = 1.0
	bracos.posar()
	bracos._lado_suave = bracos._lado
	bracos.posar()
	_arma._posar()

## O que se ve da arma na mao (rodada 2, 01/12/2026). Mirando reto para o
## norte a mao tem que ficar **ao lado do capuz** (12 px de meia largura), e
## nao atras dele, onde a arma sumia; perto da vertical uma tremida da mira nao
## troca a arma de mao, e passar com folga para o outro lado troca; agachado a
## mao erguida desce com os ombros; e a Doze de dois canos abre depois do
## segundo tiro de cada par, e so dele, levando a boca do cano e a mao de apoio
## junto, e fecha.
func _conferir_a_postura() -> void:
	print("\n8. a postura")
	var bracos := _jogador.get_node("Boneco/Bracos")
	_arma.trocar(Travessia.ARMA_DE_COMECO)
	_mirar_parado(bracos, Vector2.UP)
	var ao_norte: Vector2 = _arma.mao_na_folha
	if absf(ao_norte.x) < 14.0:
		_erro("mirando para o norte a mao da arma fica atras do capuz (x %.1f)" % ao_norte.x)
	var lado: float = bracos._lado
	_mirar_parado(bracos, Vector2(-0.15 * lado, -1.0))
	if bracos._lado != lado:
		_erro("uma tremida de 8 graus perto da vertical trocou a arma de mao")
	_mirar_parado(bracos, Vector2(-0.6 * lado, -1.0))
	if bracos._lado == lado:
		_erro("a mira passou 30 graus para o outro lado e a arma nao trocou de mao")
	elif signf(_arma.mao_na_folha.x) != -signf(ao_norte.x):
		_erro("a arma trocou de mao e a mao nao mudou de lado (x %.1f)" % _arma.mao_na_folha.x)
	_mirar_parado(bracos, Vector2.RIGHT)
	var de_pe: float = _arma.mao_na_folha.y
	bracos._agachou = bracos.OMBRO_AGACHADO
	_mirar_parado(bracos, Vector2.RIGHT)
	var agachado: float = _arma.mao_na_folha.y
	bracos._agachou = 0.0
	if agachado - de_pe < 12.0:
		_erro("agachado a mao erguida so desce %.1f px: a pistola fica na cara dele" % (agachado - de_pe))
	else:
		print("  ao norte a mao fica a %.0f px do meio; agachado desce %.0f px" % [absf(ao_norte.x), agachado - de_pe])
	_as_duas_maos_e_nenhum_braco_a_mais(bracos)

	_arma.trocar("Doze 2 canos")
	Travessia.balas["12"] = 9
	var canos := _arma.get_node("Desenho/Canos") as Sprite2D
	_mirar_parado(bracos, Vector2.RIGHT)
	_arma._tiros_no_cano = 0
	_arma._quebra = 0.0
	_arma._espera = 0.0
	_arma._atirar()
	if _arma._quebra > 0.0:
		_erro("a Doze abriu ja no primeiro tiro")
	_arma._espera = 0.0
	_arma._atirar()
	if _arma._quebra <= 0.0:
		_erro("a Doze nao abriu depois do segundo tiro")
	elif Arma.SEGUNDOS_DA_QUEBRA >= float(Arma.ARMAS["Doze 2 canos"]["espera"]):
		_erro("o gesto de abrir a Doze dura mais que a espera entre tiros dela")
	else:
		var boca_fechada: Vector2 = _arma.boca_do_cano()
		_arma._quebra = Arma.SEGUNDOS_DA_QUEBRA * 0.5
		_arma._posar()
		var boca_aberta: Vector2 = _arma.boca_do_cano()
		if _arma.abertura_da_quebra() < 0.9 or not canos.visible:
			_erro("no meio do gesto a Doze devia estar aberta (%.2f, canos %s)" % [_arma.abertura_da_quebra(), canos.visible])
		elif boca_aberta.y - boca_fechada.y < 8.0:
			_erro("a Doze abriu e a boca do cano nao desceu (%.1f px)" % (boca_aberta.y - boca_fechada.y))
		_arma._quebra = 0.0
		_arma._posar()
		if canos.visible or (_arma.get_node("Desenho") as Sprite2D).region_enabled:
			_erro("a Doze fechou e o desenho continua partido em dois")
		else:
			print("  a Doze abre no segundo tiro (a boca desce %.0f px) e fecha em %.2f s" % [
				boca_aberta.y - boca_fechada.y, Arma.SEGUNDOS_DA_QUEBRA])
	_arma._tiros_no_cano = 0
	_arma.erguer = false
	_arma.trocar(Travessia.ARMA_DE_COMECO)
	Travessia.balas = Travessia.balas_de_comeco()

## As duas maos na arma curta e nenhum braco a mais (02/12/2026, frente MIRA.
## O Joao: "mirar tambem ta deixando ele com 3 bracos, e ele ta segurando a
## arma com uma mao so"). Com a curta erguida as duas maos estao na arma; de
## lado e na diagonal a mao do desenho, que ficava pendurada no quadril, e
## coberta pelo shader do boneco; de frente e de costas os dois bracos do
## desenho somem pela mascara; e com a arma baixa nada disso acontece - ela
## fica na mao que o desenho ja tem.
func _as_duas_maos_e_nenhum_braco_a_mais(bracos: Node) -> void:
	var boneco := _jogador.get_node("Boneco")
	for arquivo in ["res://rua/arte/jogador/bracos.png", "res://rua/arte/jogador/remendos.png"]:
		if not ResourceLoader.exists(arquivo):
			_erro("falta %s (design/apagar_bracos.js grava)" % arquivo)
			return
	var falhou := false
	for caso in [[Vector2.RIGHT, "de lado"], [Vector2(1.0, 1.0), "na diagonal de frente"], [Vector2(-1.0, -1.0), "na diagonal de costas"]]:
		boneco.mostrar("parado", (caso[0] as Vector2).normalized())
		_mirar_parado(bracos, caso[0])
		bracos._apagar()
		bracos._cobrir()
		if bracos.maos_na_arma() != 2:
			_erro("%s, a curta erguida esta em %d mao(s), e nao nas duas" % [caso[1], bracos.maos_na_arma()])
			falhou = true
		if bracos.maos_cobertas() < 1:
			_erro("%s, com a arma erguida a mao do desenho continua pendurada (nenhuma coberta)" % caso[1])
			falhou = true
	for caso in [[Vector2.DOWN, "de frente"], [Vector2.UP, "de costas"]]:
		boneco.mostrar("parado", caso[0])
		_mirar_parado(bracos, caso[0])
		bracos._apagar()
		bracos._cobrir()
		if bracos.bracos_apagados() != Vector2.ONE:
			_erro("%s, com a curta erguida nas duas maos os bracos do desenho nao somem os dois (%s)" % [caso[1], bracos.bracos_apagados()])
			falhou = true
	# A arma baixa: uma mao, a do desenho, e o desenho inteiro.
	boneco.mostrar("parado", Vector2.RIGHT)
	_mirar_parado(bracos, Vector2.RIGHT)
	_arma.erguer = false
	_arma._erguida = 0.0
	bracos.posar()
	bracos._apagar()
	bracos._cobrir()
	if bracos.maos_na_arma() != 1 or bracos.maos_cobertas() != 0 or bracos.bracos_apagados() != Vector2.ZERO:
		_erro("com a curta baixa era para ser uma mao, sem cobrir nem apagar nada (%d mao(s), %d coberta(s), %s)" % [
			bracos.maos_na_arma(), bracos.maos_cobertas(), bracos.bracos_apagados()])
		falhou = true
	if not falhou:
		print("  a curta erguida fica nas duas maos; a mao do desenho e coberta de lado e os bracos somem de frente e de costas")

## `Q` (30/11/2026): com uma arma so nao troca; com duas, vai e volta; com as
## oito, da a volta inteira na ordem em que foram ganhas. E `ganhar_arma` poe
## a arma na lista com as balas dela, sem trocar a que esta na mao.
func _o_q_troca_entre_as_que_ele_tem() -> void:
	_ter_so(PackedStringArray([Travessia.ARMA_DE_COMECO]))
	_arma.trocar(Travessia.ARMA_DE_COMECO)
	if _arma.proxima_arma() != "":
		_erro("so com a Beretta, o Q trocaria para \"%s\"" % _arma.proxima_arma())
		return

	var doze := "Doze 2 canos"
	var calibre: String = Arma.ARMAS[doze]["municao"]
	var cartuchos_antes: int = Travessia.balas.get(calibre, 0)
	Travessia.ganhar_arma(doze, 8)
	if Travessia.arma != Travessia.ARMA_DE_COMECO:
		_erro("ganhar a %s trocou a arma na mao" % doze)
	elif Travessia.balas.get(calibre, 0) != cartuchos_antes + 8:
		_erro("a %s nao veio com os 8 cartuchos (%d -> %d)" % [doze, cartuchos_antes, Travessia.balas.get(calibre, 0)])
	elif _arma.proxima_arma() != doze:
		_erro("com a Beretta e a Doze, o Q nao vai para a Doze: \"%s\"" % _arma.proxima_arma())
	else:
		_arma.trocar(doze)
		if _arma.proxima_arma() != Travessia.ARMA_DE_COMECO:
			_erro("da Doze, o Q nao volta para a Beretta: \"%s\"" % _arma.proxima_arma())
	_arma.trocar(Travessia.ARMA_DE_COMECO)

	# As oito: a volta inteira, uma vez cada, e de volta a primeira.
	_ter_so(PackedStringArray(Arma.ORDEM))
	_arma.trocar(Arma.ORDEM[0])
	var vistas := {}
	for _vez in Arma.ORDEM.size():
		vistas[Travessia.arma] = true
		_arma.trocar(_arma.proxima_arma())
	if vistas.size() != Arma.ORDEM.size() or Travessia.arma != Arma.ORDEM[0]:
		_erro("com as oito, o Q nao deu a volta inteira: passou por %d e parou em \"%s\""
			% [vistas.size(), Travessia.arma])
	else:
		print("  o Q: nada com uma arma so, vai e volta com duas, a volta inteira com as %d" % vistas.size())
	_arma.trocar(Travessia.ARMA_DE_COMECO)

# --- 5. o tiro chama a horda ------------------------------------------------

## **O custo do tiro.** Ele resolve um problema e cria um maior, e e o que faz a
## arma continuar sendo pressao sobre a mesma acao em vez de aliviar a pressao.
func _o_tiro_chama_a_horda() -> void:
	print("\n5. o estrondo")
	var estrondo: float = _arma.ficha()["estrondo"]
	if estrondo <= Zumbi.ALCANCE_DO_CHAMADO:
		_erro("o estrondo (%.0f) nao alcanca mais longe que o chamado de um zumbi (%.0f)"
			% [estrondo, Zumbi.ALCANCE_DO_CHAMADO])

	# No meio da praca: o estrondo e so um raio, nao precisa de linha de visao,
	# mas o jogador e os dois zumbis tem que nascer em chao livre, e a praca e
	# o maior gramado aberto do mapa. O de perto fica a dois tercos do estrondo
	# (era 1.200 px escrito a mao ate o estrondo cair pela metade, 20/10/2026).
	_jogador.global_position = (Mapa.lugar("Praça")["rect"] as Rect2).get_center()
	var perto_px := estrondo * 2.0 / 3.0
	var perto := _um_zumbi_em(_jogador.global_position + Vector2(0.0, perto_px))
	var longe := _um_zumbi_em(_jogador.global_position
		+ Vector2(0.0, estrondo + 900.0))
	perto._estado = 0
	longe._estado = 0

	Travessia.municao = 5
	_arma._espera = 0.0
	_apontar_para(_jogador.global_position + Vector2(1000.0, 0.0))
	_arma._atirar()

	if perto._estado == 0:
		_erro("o zumbi a %.0f px nao ouviu o tiro" % perto_px)
	elif longe._estado != 0:
		_erro("o zumbi a %.0f px ouviu um tiro que nao devia alcancar"
			% estrondo)
	else:
		print("  a %.0f px veio; a %.0f px nao ouviu"
			% [perto_px, estrondo + 900.0])
	perto.queue_free()
	longe.queue_free()

# --- 6. o baleado nao renasce hoje ------------------------------------------

func _o_baleado_nao_renasce() -> void:
	print("\n6. o baleado nao renasce hoje")
	_cenario.povoa_por_proximidade = true
	var pontos: Array = _cenario._pontos_de_zumbi
	if pontos.is_empty():
		_erro("o mapa nao tem ponto de povoamento")
		return

	# Leva o jogador para o primeiro ponto e deixa o cenario povoar.
	_jogador.global_position = pontos[0] + Vector2(300.0, 0.0)
	_cenario._povoar_em_volta()
	var vivos_antes := get_tree().get_nodes_in_group("zumbi").size()
	if not _cenario._zumbis_vivos.has(0):
		_erro("o cenario nao fez nascer zumbi no ponto 0 com o jogador do lado")
		return

	# Um tiro com a vida inteira: o que importa aqui e o ponto, nao a conta.
	var baleado: Node = _cenario._zumbis_vivos[0]
	baleado.levar_tiro(baleado.VIDA_CHEIA, Vector2.RIGHT)
	_cenario._povoar_em_volta()
	_cenario._povoar_em_volta()

	if _cenario._zumbis_vivos.has(0) and not (_cenario._zumbis_vivos[0] as Node).morto:
		_erro("o zumbi baleado renasceu no mesmo ponto - atirar nao serve de nada")
	else:
		print("  o ponto ficou limpo pelo resto do dia (%d vivos antes)" % vivos_antes)
	baleado.queue_free()
	_cenario.povoa_por_proximidade = false
