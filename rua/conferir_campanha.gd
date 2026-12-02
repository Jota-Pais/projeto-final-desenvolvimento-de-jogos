extends Node
## Ferramenta. **Rode esta cena (F6) depois de mexer na campanha, nas falas
## dela, nos lugares das missoes ou no cerco aberto.**
##
## Roda as seis missoes da campanha (rua/campanha.gd) sem ninguem no teclado -
## cada uma numa rua nova, com `Travessia.campanha` posto a mao e o jogador
## levado aos lugares - e confere, em cada uma: a fala da manha toca; o
## objetivo diz o passo certo; o item esta onde a missao diz e vai para a
## mochila; os gatilhos tocam uma vez; a missao fecha do jeito dela (numa
## conversa, ou no `Travessia.receber` com o item); e o que so ela tem:
##
##  - farmacia: a entrega no portao tira o antiacido e da o pente; **repetir o
##    dia repoe o item**, mesmo no movel ja vasculhado;
##  - hospital: os zumbis da porta, o doutor na recepcao, o biombo de pe, a
##    vida cheia;
##  - agua_benta: as fileiras de posto viradas para o altar; **agachado pelo
##    corredor ninguem ve, de pe ve**; a pia no fundo;
##  - cachaca: a Doze de manha; o bar nao tem a cachaca, o Ze tem, e **so
##    morto** ele entrega;
##  - melancia: carregando, **nao corre e a mao fica vazia**; largar devolve os
##    dois e a pilha no chao devolve a melancia;
##  - entrega: os tres ingredientes saem de casa na mochila, a cena troca os
##    tres pela cura e tira o biombo; a cura em casa liga `tem_a_cura`; e,
##    perdida, o doutor da outra dose.
##
## Antes de tudo, o **orcamento de tempo**: para cada missao, a ida e volta a pe
## pela grade do mundo inteiro com o cerco aberto, e quanto isso leva andando e
## agachado contra os 420 s de luz do dia. Missao que nao cabe no dia e
## problema de desenho, e ninguem descobre jogando dois minutos.
##
## E, desde 30/11/2026, **os tipos e a ameaca**: cada zumbi de missao e do
## tipo que a campanha diz (rua/zumbi.gd, TIPOS: a porta do hospital com dois
## comuns e, no dia da entrega, com um parrudo e um vigia; os fieis podres; o
## Ze parrudo, e a Doze que chega de manha da conta dele), o caminho rente a
## parede do hospital fica fora do cone dos guardas nos dois dias, e no fim
## sai **a tabela de ameaca por missao**: no dia em que cada uma cai no
## caminho critico, quantos zumbis de cada tipo ficam perto do caminho a pe de
## casa ate o lugar (a menos da vista deles), os de posto da missao, e um
## numero so. E o dado do grafico de ritmo.
##
## Espera por condicao com limite de tempo real, como o conferir_tutorial.

const CENA_DA_RUA := preload("res://rua/rua.tscn")
const Mapa := preload("res://rua/mapa.gd")
const Construcao := preload("res://rua/construcao.gd")
const Camadas := preload("res://rua/camadas.gd")
const Falas := preload("res://rua/falas_da_campanha.gd")
const Tutorial := preload("res://rua/tutorial.gd")
const Campanha := preload("res://rua/campanha.gd")
const CaixaDeFala := preload("res://rua/caixa_de_fala.gd")
const Jogador := preload("res://rua/jogador.gd")
const Relogio := preload("res://rua/relogio.gd")
const Zumbi := preload("res://rua/zumbi.gd")
const Arma := preload("res://rua/arma.gd")

## A grade do orcamento: o mundo inteiro, em celulas deste lado.
const PASSO := 32.0
const CORPO := Vector2(14.0, 20.0)
## Quanto do dia a ida e volta andando pode gastar sem a missao ficar
## apertada demais (o resto e para ir agachado onde precisa e vasculhar).
const TETO_ANDANDO := 0.6

var _rua: Node
var _falhas := 0
var _jogador: Node2D
var _campanha: Node
var _mochila: Node
var _caixa: Node
## Quanto alem da propria vista um zumbi da rua ainda conta como vizinho do
## caminho (px de mundo, 15 m): nao ve quem passa, mas vagando chega la - cada
## zumbi anda de 60 a 210 px por vez, sem rumo, o dia inteiro.
const VIZINHANCA := 600.0

## A grade do mundo inteiro, montada no orcamento e guardada para a tabela de
## ameaca: o caminho a pe de casa ate cada lugar.
var _grade: AStarGrid2D
## Uma linha por missao, na ordem em que foram medidas (ver `_anotar_a_ameaca`).
var _ameacas: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _conferir()
	print("\n%s" % ("SEM PROBLEMAS" if _falhas == 0 else "%d PROBLEMA(S)" % _falhas))
	_zerar_o_travessia()
	Mapa.cerco_aberto = false
	Mapa.remontar()
	get_tree().paused = false
	get_tree().quit(0 if _falhas == 0 else 1)

func _process(_delta: float) -> void:
	# O jogador da ferramenta nao morre: cair na rua trocaria de cena e levaria
	# a conferencia embora.
	if is_instance_valid(_jogador):
		_jogador.vida = Jogador.VIDA_CHEIA

func _erro(texto: String) -> void:
	_falhas += 1
	print("  FALHA: " + texto)

func _zerar_o_travessia() -> void:
	Travessia.dia = 1
	Travessia.campanha = ""
	Travessia.missao_feita = false
	Travessia.campanha_avisos.clear()
	Travessia.ingredientes.clear()
	Travessia.tem_a_cura = false
	Travessia.chegou_hoje.clear()
	Travessia.ficou_na_rua.clear()
	Travessia.lugares_de_hoje.clear()
	Travessia.tutorial = ""
	Travessia.tutorial_avisos.clear()
	Travessia.armado = true
	Travessia.na_mao = "arma"
	Travessia.arma = Travessia.ARMA_DE_COMECO
	Travessia.armas = [Travessia.ARMA_DE_COMECO] as Array[String]
	Travessia.balas = Travessia.balas_de_comeco()
	Travessia.arremessaveis = { "pedra": 0, "garrafa": 0 }
	Travessia.moveis_vazios.clear()

## Uma rua nova, no dia `dia`, com a missao `missao` correndo e o cerco aberto
## como o Travessia abre na campanha. Espera a campanha ficar pronta.
func _montar_a_rua(missao: String, dia: int) -> bool:
	if _rua != null:
		remove_child(_rua)
		_rua.queue_free()
		await get_tree().process_frame
	get_tree().paused = false
	Travessia.dia = dia
	Travessia.campanha = missao
	Travessia.missao_feita = false
	Mapa.cerco_aberto = missao != ""
	Mapa.remontar()
	_rua = CENA_DA_RUA.instantiate()
	add_child(_rua)
	_jogador = _rua.get_node("Jogador")
	_campanha = _rua.get_node_or_null("Campanha")
	_mochila = _rua.get_node("Mochila")
	_caixa = _rua.get_node("CaixaDeFala")
	(_rua.get_node("Relogio") as Relogio).encerra_o_dia = false
	if missao == "":
		await get_tree().process_frame
		await get_tree().physics_frame
		await get_tree().physics_frame
		return true
	if not await _esperar(func() -> bool: return is_instance_valid(_campanha) and _campanha._pronta, 30.0):
		_erro("a campanha nao ficou pronta na missao '%s'" % missao)
		return false
	return true

## Espera `condicao` virar verdade, ou `segundos` de relogio de verdade.
func _esperar(condicao: Callable, segundos: float) -> bool:
	var fim := Time.get_ticks_msec() + int(segundos * 1000.0)
	while not condicao.call():
		if Time.get_ticks_msec() > fim:
			return false
		await get_tree().process_frame
	return true

## Aperta e solta o E ate a fala de perto fechar e o jogo voltar.
func _passar_as_falas(segundos: float) -> void:
	var fim := Time.get_ticks_msec() + int(segundos * 1000.0)
	while Time.get_ticks_msec() < fim:
		if not CaixaDeFala.aberta and not get_tree().paused:
			return
		Input.action_press("vasculhar")
		await get_tree().process_frame
		await get_tree().process_frame
		Input.action_release("vasculhar")
		await get_tree().process_frame
		await get_tree().process_frame

## Passa as falas de perto ate `condicao`, ou `segundos`.
func _conversar_ate(condicao: Callable, segundos: float) -> bool:
	var fim := Time.get_ticks_msec() + int(segundos * 1000.0)
	while not condicao.call():
		if Time.get_ticks_msec() > fim:
			return false
		await _passar_as_falas(1.0)
		await get_tree().process_frame
	return true

func _aviso(chave: String) -> bool:
	return Travessia.campanha_avisos.has(chave)

func _esperar_aviso(chave: String, depois_de: String) -> void:
	if not await _esperar(func() -> bool: return _aviso(chave), 3.0):
		_erro("%s nao tocou '%s'" % [depois_de, chave])

func _objetivo_e(chave: String, quando: String) -> void:
	# O objetivo sai do estado a cada quadro: um quadro para ele assentar.
	await get_tree().process_frame
	await get_tree().process_frame
	var esperado: String = Falas.OBJETIVOS[chave]
	if _campanha._objetivo.text != esperado:
		_erro("%s o objetivo devia ser '%s' e e '%s'" % [quando, esperado, _campanha._objetivo.text])

func _construcao(nome: String) -> Dictionary:
	for c in Mapa.mundo()["construcoes"]:
		if c.get("nome", "") == nome:
			return c
	return {}

## O dia acabou pela porta de casa, sem trocar de cena: o que a mochila
## carrega chega ao Travessia.
func _entrar_em_casa() -> void:
	Travessia.fim_do_dia = Travessia.FimDoDia.PELA_PORTA
	Travessia.receber(_mochila.itens)

func _conferir() -> void:
	_zerar_o_travessia()
	print("0. o orcamento de tempo de cada missao")
	if await _montar_a_rua("farmacia", 2):
		_orcamento()

	print("\n1. a farmacia")
	_zerar_o_travessia()
	await _a_farmacia()
	print("\n2. o hospital")
	await _o_hospital()
	print("\n3. a agua benta")
	await _a_agua_benta()
	print("\n4. a cachaca")
	await _a_cachaca()
	print("\n5. a melancia")
	await _a_melancia()
	print("\n6. a entrega")
	await _a_entrega()
	print("\n7. a ordem das missoes")
	_a_ordem()
	print("\n8. a ameaca no caminho de cada missao")
	_a_tabela_de_ameaca()
	print("\n9. quem fala de hoje")
	_o_hoje()

# --- 9. quem fala de hoje -----------------------------------------------------

## Todo texto dentro de um valor de constante (as falas sao listas de
## [quem, linha], as vezes uma lista delas).
func _os_textos_de(valor: Variant, saida: Array) -> void:
	if valor is String:
		saida.append(valor)
	elif valor is Array:
		for v in valor:
			_os_textos_de(v, saida)
	elif valor is Dictionary:
		for v in (valor as Dictionary).values():
			_os_textos_de(v, saida)

## **Nenhuma fala da rua diz "hoje" fora da manha da missao dela** (01/12/2026,
## Joao: "a fala do radio sobre a igreja tocou num dia que fui no bar e nao na
## igreja, mas falou de 'hoje' como se fosse no mesmo dia"). A manha de uma
## missao so toca no primeiro dia dela, entao o "hoje" dela e sempre verdade;
## o "de novo" e o "por hoje chega" valem para qualquer dia. Fala de hoje em
## qualquer outro lugar depende de em que dia ela cai, e o dia muda com cada
## dia perdido.
func _o_hoje() -> void:
	var podem := []
	for manha in Campanha.MANHAS.values():
		_os_textos_de(manha, podem)
	_os_textos_de(Falas.DE_NOVO, podem)
	_os_textos_de(Falas.VOLTAR, podem)
	# O pente de socorro e um por dia, seja o dia que for: o "hoje" dele e
	# sempre o de agora.
	for socorro in [Falas.SEM_BALA_PORTAO, Falas.SEM_BALA_DE_NOVO, Falas.SEM_BALA_E_SEM_PENTE, Falas.SOCORRO_DO_ANTONIO]:
		_os_textos_de(socorro, podem)
	var todas := []
	var constantes: Dictionary = (Falas as Script).get_script_constant_map()
	for nome in constantes:
		_os_textos_de(constantes[nome], todas)
	var de_hoje := 0
	for linha in todas:
		if not "hoje" in (linha as String).to_lower():
			continue
		de_hoje += 1
		if not linha in podem:
			_erro("uma fala da rua diz 'hoje' fora da manha da missao dela: %s" % linha)
	if de_hoje == 0:
		_erro("nenhuma fala da rua diz 'hoje': a conferencia nao esta lendo as falas")
	print("  %d linhas da rua falam de hoje, todas na manha da missao delas ou validas em qualquer dia" % de_hoje)

# --- 0. o orcamento -----------------------------------------------------------

## A grade do mundo inteiro, pela fisica (o que barra quem anda), e o caminho
## da porta de casa ate a frente de cada lugar.
func _orcamento() -> void:
	var espaco := get_viewport().find_world_2d().direct_space_state
	var forma := RectangleShape2D.new()
	forma.size = CORPO
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = forma
	consulta.collide_with_areas = false
	consulta.collision_mask = Camadas.ANDAR
	var grade := AStarGrid2D.new()
	grade.region = Rect2i(Vector2i.ZERO, Vector2i((Mapa.MUNDO.size / PASSO).ceil()))
	grade.cell_size = Vector2.ONE * PASSO
	grade.offset = Vector2.ONE * PASSO / 2.0
	grade.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grade.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grade.update()
	for c in grade.region.size.x:
		for l in grade.region.size.y:
			consulta.transform = Transform2D(0.0, Vector2(c, l) * PASSO + Vector2.ONE * PASSO / 2.0)
			for batida in espaco.intersect_shape(consulta, 4):
				# Zumbi e jogador nao sao parede: so corpo parado conta.
				if not (batida["collider"] is CharacterBody2D):
					grade.set_point_solid(Vector2i(c, l), true)
					break

	_grade = grade
	var casa := Mapa.onde_o_jogador_nasce()
	var portao := Mapa.ponto_do_png(Tutorial.CONVERSA_NO_PORTAO)
	var lugares := _lugares()
	var dia := Relogio.DURACAO_DO_DIA
	print("  %-11s %-22s %6s %10s %9s %10s %7s" % ["missao", "lugar", "ida", "ida+volta", "andando", "agachado", "do dia"])
	for missao in Travessia.MISSOES:
		var c := _construcao(lugares[missao])
		if c.is_empty():
			_erro("o mapa nao tem '%s', o lugar da missao '%s'" % [lugares[missao], missao])
			continue
		var frente := Construcao.porta_de(c) + Construcao.normal_de(c) * 60.0
		var ida := _metros(grade, casa, frente)
		if ida <= 0.0:
			_erro("com o cerco aberto nao ha caminho a pe de casa ate '%s'" % lugares[missao])
			continue
		var total := ida * 2.0
		if missao == "farmacia":
			# A volta passa no portao do Antonio antes de casa.
			total = ida + _metros(grade, frente, portao) + _metros(grade, portao, casa)
		var andando := total * 40.0 / Jogador.VELOCIDADE
		var agachado := total * 40.0 / Jogador.VELOCIDADE_AGACHADO
		print("  %-11s %-22s %4.0f m %8.0f m %7.0f s %8.0f s %6.0f%%" % [
			missao, lugares[missao], ida, total, andando, agachado, andando / dia * 100.0])
		if andando > dia * TETO_ANDANDO:
			_erro("a missao '%s' gasta %.0f%% do dia so andando (teto %.0f%%)" % [
				missao, andando / dia * 100.0, TETO_ANDANDO * 100.0])
	print("  o dia tem %.0f s de luz; andando a %.1f m/s, agachado a %.2f m/s" % [
		dia, Jogador.VELOCIDADE / 40.0, Jogador.VELOCIDADE_AGACHADO / 40.0])

## O lugar de cada missao, pelo nome da construcao no mapa.
func _lugares() -> Dictionary:
	return {
		"farmacia": Campanha.NOME_DA_FARMACIA,
		"hospital": Campanha.NOME_DO_HOSPITAL,
		"agua_benta": Campanha.NOME_DA_IGREJA,
		"cachaca": Campanha.NOME_DO_BAR,
		"melancia": Campanha.NOME_DA_BANCA,
		"entrega": Campanha.NOME_DO_HOSPITAL,
	}

## O comprimento do caminho da grade entre dois pontos, em metros; 0 sem
## caminho.
func _metros(grade: AStarGrid2D, de: Vector2, ate: Vector2) -> float:
	var caminho := grade.get_point_path(_livre_perto(grade, de), _livre_perto(grade, ate))
	var px := 0.0
	for i in range(1, caminho.size()):
		px += caminho[i - 1].distance_to(caminho[i])
	return px / 40.0

func _livre_perto(grade: AStarGrid2D, ponto: Vector2) -> Vector2i:
	var centro := Vector2i((ponto / PASSO).floor())
	for raio in 8:
		for dx in range(-raio, raio + 1):
			for dy in range(-raio, raio + 1):
				var c := centro + Vector2i(dx, dy)
				if grade.region.has_point(c) and not grade.is_point_solid(c):
					return c
	return centro

# --- 1. a farmacia ------------------------------------------------------------

func _a_farmacia() -> void:
	if not await _montar_a_rua("farmacia", 2):
		return
	if not _aviso("manha:farmacia"):
		_erro("a fala da manha da farmacia nao tocou")
	await _objetivo_e("farmacia_ir", "de manha")
	var movel: Node2D = _campanha._movel_do_item
	if movel == null or not Falas.ANTIACIDO in movel.achados:
		_erro("o antiacido nao esta em movel nenhum da Farmacia")
		return
	print("  o antiacido esta em '%s', em %s (%s)" % [movel.rotulo, movel.position, Mapa.lugar_em(movel.position)])
	_anotar_a_ameaca("farmacia")
	var da_avenida: Array = _campanha._zumbis_de_posto
	_os_tipos_de(da_avenida, ["comum"], "o zumbi da avenida")
	if da_avenida.size() != 1 or not da_avenida[0].de_posto():
		_erro("o zumbi de posto da avenida nao esta la (%d de posto)" % da_avenida.size())
	elif Mapa.dentro_do_cerco((da_avenida[0] as Node2D).global_position):
		_erro("o zumbi da avenida ficou dentro da regiao do tutorial")
	else:
		print("  um zumbi de posto na avenida, a %.0f m da porta de casa" % (
			(da_avenida[0] as Node2D).global_position.distance_to(Mapa.onde_fica_a_porta_de_casa()) / 40.0))
	# Sair do bairro: a fala da saida, com o radio livre.
	_caixa.calar_o_radio()
	var farmacia := _construcao(Campanha.NOME_DA_FARMACIA)
	_jogador.global_position = Construcao.porta_de(farmacia) + Construcao.normal_de(farmacia) * 200.0
	await _esperar_aviso("saida", "sair da regiao do tutorial")
	# Entrar na farmacia: a chegada.
	_caixa.calar_o_radio()
	_jogador.global_position = movel.global_position + Construcao.normal_de(farmacia) * 60.0
	await _esperar_aviso("farmacia_chegada", "entrar na farmacia")
	movel._esvaziar()
	if not _mochila.tem(Falas.ANTIACIDO):
		_erro("vasculhar o movel nao pos o antiacido na mochila")
		return
	await _objetivo_e("farmacia_voltar", "com o antiacido")
	# No portao do Antonio: a entrega e o pente.
	var balas_antes: int = Travessia.balas.get(Travessia.CALIBRE_DE_COMECO, 0)
	_jogador.global_position = Mapa.ponto_do_png(Tutorial.CONVERSA_NO_PORTAO) + Vector2(0.0, -20.0)
	if not await _esperar(func() -> bool: return CaixaDeFala.aberta, 3.0):
		_erro("chegar ao portao com o antiacido nao abriu a conversa")
	if not await _conversar_ate(func() -> bool: return Travessia.missao_feita, 20.0):
		_erro("a entrega do antiacido nao fechou a missao")
		return
	await _esperar(func() -> bool: return not _jogador.no_roteiro, 3.0)
	var ganhou: int = Travessia.balas.get(Travessia.CALIBRE_DE_COMECO, 0) - balas_antes
	if _mochila.tem(Falas.ANTIACIDO) or ganhou != Campanha.BALAS_DO_PENTE:
		_erro("a entrega devia tirar o antiacido e dar %d balas (ficou %s, deu %d)" % [
			Campanha.BALAS_DO_PENTE, _mochila.tem(Falas.ANTIACIDO), ganhou])
	else:
		print("  entregue no portao: +%d balas, missao feita" % ganhou)
	await _objetivo_e("voltar", "com a missao feita")

	# O dia que deu errado: a missao repete e o item esta de novo no lugar,
	# mesmo com o movel ja vasculhado ontem.
	Travessia.moveis_vazios.clear()
	if not await _montar_a_rua("farmacia", 3):
		return
	movel = _campanha._movel_do_item
	movel._esvaziar()
	var chaves := Travessia.moveis_vazios.size()
	if not await _montar_a_rua("farmacia", 4):
		return
	movel = _campanha._movel_do_item
	if chaves == 0:
		_erro("vasculhar o movel do antiacido nao o anotou como vazio (o teste da repeticao nao mede nada)")
	elif movel == null or not Falas.ANTIACIDO in movel.achados:
		_erro("no dia em que a missao repete o antiacido nao voltou para o movel")
	else:
		print("  repetindo o dia, o antiacido volta para '%s' (vasculhado ontem)" % movel.rotulo)
	if int(Travessia.campanha_avisos.get("de_novo", 0)) < 1:
		_erro("a manha do dia repetido nao tocou a fala de 'de novo'")
	await _objetivo_e("farmacia_ir", "no dia repetido")

# --- 2. o hospital ------------------------------------------------------------

func _o_hospital() -> void:
	if not await _montar_a_rua("hospital", 3):
		return
	if not _aviso("manha:hospital"):
		_erro("a fala da manha do hospital nao tocou")
	await _objetivo_e("hospital_ir", "de manha")
	var hospital := _construcao(Campanha.NOME_DO_HOSPITAL)
	var doutor: Node2D = _campanha._doutor
	if not is_instance_valid(doutor) or not Construcao.contem(hospital, doutor.global_position):
		_erro("o doutor nao esta dentro do hospital")
		return
	_anotar_a_ameaca("hospital")
	var guardas: Array = _campanha._guardas
	_os_tipos_de(guardas, Campanha.GUARDAS_DO_HOSPITAL, "os zumbis da porta do hospital")
	_rente_a_parede(hospital, guardas)
	var de_posto := 0
	for zumbi in _campanha._zumbis_de_posto:
		if is_instance_valid(zumbi) and zumbi.de_posto():
			de_posto += 1
	if guardas.size() != 2:
		_erro("os dois zumbis da porta do hospital nao estao la (%d)" % guardas.size())
	if de_posto < 3:
		_erro("so %d zumbi(s) de posto no hospital (dois na porta e os dos carros)" % de_posto)
	if not _campanha._maca.tem_biombo():
		_erro("no dia do doutor a maca da esposa devia estar atras do biombo")
	print("  o doutor na recepcao, a %.0f m da porta; %d zumbis de posto (%d na porta); a esposa atras do biombo" % [
		doutor.global_position.distance_to(Construcao.porta_de(hospital)) / 40.0, de_posto, guardas.size()])
	# Nenhum zumbi de posto dentro do hospital: la dentro e o doutor (a parede
	# corta a vista dos de fora).
	for zumbi in _campanha._zumbis_de_posto:
		if Construcao.contem(hospital, (zumbi as Node2D).global_position):
			_erro("um zumbi de posto dentro do hospital, a %.0f px do doutor" % (
				(zumbi as Node2D).global_position.distance_to(doutor.global_position)))
	# Chegando: a fala do estacionamento.
	_caixa.calar_o_radio()
	_jogador.global_position = Construcao.porta_de(hospital) + Construcao.normal_de(hospital) * 500.0
	await _esperar_aviso("hospital_estacionamento", "chegar perto do hospital")
	# Com o doutor: a conversa, a vida cheia e a missao feita.
	_jogador.vida = 40.0
	set_process(false)
	_jogador.global_position = doutor.global_position + Vector2(0.0, 40.0)
	if not await _esperar(func() -> bool: return CaixaDeFala.aberta, 3.0):
		_erro("chegar ao doutor nao abriu a conversa")
	if not await _conversar_ate(func() -> bool: return Travessia.missao_feita, 40.0):
		_erro("a conversa com o doutor nao fechou a missao")
		set_process(true)
		return
	if not is_equal_approx(_jogador.vida, Jogador.VIDA_CHEIA):
		_erro("o doutor devia deixar a vida cheia (ficou %.0f)" % _jogador.vida)
	else:
		print("  a conversa fechou a missao e deixou a vida cheia")
	set_process(true)
	await _esperar(func() -> bool: return not _jogador.no_roteiro, 3.0)
	await _objetivo_e("voltar", "depois do doutor")
	_caixa.calar_o_radio()
	_jogador.global_position = Construcao.porta_de(hospital) + Construcao.normal_de(hospital) * 500.0
	await _esperar_aviso("hospital_saindo", "sair do hospital")

# --- 3. a agua benta ----------------------------------------------------------

func _a_agua_benta() -> void:
	if not await _montar_a_rua("agua_benta", 4):
		return
	if not _aviso("manha:agua_benta"):
		_erro("a fala da manha da agua benta nao tocou")
	await _objetivo_e("agua_benta_ir", "de manha")
	var igreja := _construcao(Campanha.NOME_DA_IGREJA)
	var pia: Node2D = _campanha._movel_do_item
	if pia == null or not Falas.AGUA_BENTA in pia.achados or not Construcao.contem(igreja, pia.global_position):
		_erro("a agua benta nao esta num vasculhavel dentro da Igreja")
		return
	var altar := -Construcao.normal_de(igreja)
	var fileiras: Array = _campanha._zumbis_de_posto
	var certos := 0
	for zumbi in fileiras:
		if zumbi.de_posto() and Construcao.contem(igreja, (zumbi as Node2D).global_position) \
				and (zumbi._olhando as Vector2).dot(altar) > 0.9:
			certos += 1
	_anotar_a_ameaca("agua_benta")
	_os_tipos_de(fileiras, [Campanha.TIPO_DOS_FIEIS], "os fieis da igreja")
	var esperados: int = Campanha.FILEIRAS_DA_IGREJA * Campanha.COLUNAS_DA_IGREJA
	if certos != esperados:
		_erro("%d de %d zumbis de posto na igreja, virados para o altar" % [certos, esperados])
	if _campanha._bancos.size() != Campanha.FILEIRAS_DA_IGREJA:
		_erro("%d banco(s) na igreja, deviam ser %d" % [_campanha._bancos.size(), Campanha.FILEIRAS_DA_IGREJA])
	print("  '%s' no fundo, a %.0f m da porta; %d zumbis em %d fileiras, com %d bancos" % [
		pia.rotulo, pia.global_position.distance_to(Construcao.porta_de(igreja)) / 40.0, certos,
		Campanha.FILEIRAS_DA_IGREJA, _campanha._bancos.size()])
	# A fala da porta.
	_caixa.calar_o_radio()
	_jogador.global_position = Construcao.porta_de(igreja) + Construcao.normal_de(igreja) * 120.0
	await _esperar_aviso("agua_benta_porta", "chegar a porta da igreja")
	# Da porta para fora ele ainda nao entrou: a casa nao pode falar da igreja
	# como se ele tivesse estado la hoje (01/12/2026, o boletim da missa).
	if Campanha.NOME_DA_IGREJA in Travessia.lugares_de_hoje:
		_erro("ele esta na calcada e a igreja ja consta como visitada hoje")
	await _o_corredor_da_igreja(igreja, fileiras, pia)
	_jogador.global_position = pia.global_position + Construcao.normal_de(igreja) * 60.0
	if not await _esperar(func() -> bool: return Campanha.NOME_DA_IGREJA in Travessia.lugares_de_hoje, 3.0):
		_erro("ele entrou na igreja e ela nao consta em Travessia.lugares_de_hoje (%s)" % [Travessia.lugares_de_hoje])
	# A pia.
	pia._esvaziar()
	if not _mochila.tem(Falas.AGUA_BENTA):
		_erro("vasculhar a pia nao pos a agua benta na mochila")
		return
	await _objetivo_e("agua_benta_voltar", "com a agua benta")
	_entrar_em_casa()
	if not Travessia.missao_feita or not Falas.AGUA_BENTA in Travessia.ingredientes:
		_erro("a agua benta entrando em casa nao fechou a missao (feita %s, em casa %s)" % [
			Travessia.missao_feita, Travessia.ingredientes])
	else:
		print("  a agua benta entrou em casa e fechou a missao")

## O corredor lateral: agachado, do fundo da igreja ate a pia, ninguem ve - os
## bancos cortam a vista; de pe no mesmo corredor, alguem ve. E a virada da
## missao, e ela e geometria: um banco fora do lugar e a missao vira roleta.
func _o_corredor_da_igreja(igreja: Dictionary, fileiras: Array, pia: Node2D) -> void:
	var rect: Rect2 = igreja["rect"]
	var porta: String = igreja["porta"]
	var fundo := Construcao.profundidade_de(igreja)
	var x := Construcao.PAREDE + Campanha.CORREDOR_DA_IGREJA / 2.0
	# Agachado, da porta ate a pia, um passo por quadro de fisica: os zumbis
	# olham de verdade (rua/zumbi.gd, `_decidir`), e nenhum pode largar o posto.
	_jogador.agachar(true)
	var passos := 0
	var visto_agachado := 0
	var y := fundo - Construcao.PAREDE - 60.0
	while y > Construcao.PAREDE + 90.0:
		_jogador.global_position = Construcao._ao_mundo(rect, porta, Vector2(x, y))
		await get_tree().physics_frame
		await get_tree().physics_frame
		passos += 1
		for zumbi in fileiras:
			if not zumbi.de_posto():
				visto_agachado += 1
				break
		if visto_agachado > 0:
			break
		y -= 16.0
	if visto_agachado > 0:
		_erro("agachado pelo corredor da igreja um zumbi largou o posto, a %.0f px do fundo" % y)
		return
	# De pe, no mesmo corredor, na frente da fileira de tras: alguem ve.
	_jogador.agachar(false)
	_jogador.global_position = Construcao._ao_mundo(rect, porta, Vector2(
		x, fundo - Construcao.PAREDE - Campanha.DA_PORTA_A_FILEIRA - 150.0))
	var visto_de_pe := await _esperar(func() -> bool:
		for zumbi in fileiras:
			if not zumbi.de_posto():
				return true
		return false, 3.0)
	_jogador.global_position = pia.global_position + Vector2(0.0, 40.0)
	_jogador.agachar(true)
	if not visto_de_pe:
		_erro("de pe pelo corredor da igreja ninguem ve: os bancos nao fazem diferenca")
	else:
		print("  pelo corredor, agachado: %d passos sem ninguem largar o posto; de pe: visto" % passos)

# --- 4. a cachaca -------------------------------------------------------------

func _a_cachaca() -> void:
	Travessia.ingredientes = [Falas.AGUA_BENTA] as Array[String]
	if not await _montar_a_rua("cachaca", 5):
		return
	if not _aviso("manha:cachaca"):
		_erro("a fala da manha da cachaca nao tocou")
	if not Campanha.ARMA_DO_ZE in Travessia.armas or Travessia.balas.get("12", 0) < Campanha.CARTUCHOS_DA_DOZE:
		_erro("a manha da cachaca devia dar a %s com %d cartuchos (armas %s, %d cartuchos)" % [
			Campanha.ARMA_DO_ZE, Campanha.CARTUCHOS_DA_DOZE, Travessia.armas, Travessia.balas.get("12", 0)])
	else:
		print("  de manha chegou a %s, com %d cartuchos" % [Campanha.ARMA_DO_ZE, Travessia.balas.get("12", 0)])
	await _objetivo_e("cachaca_ir", "de manha")
	var bar := _construcao(Campanha.NOME_DO_BAR)
	var ze: Node2D = _campanha._ze
	if not is_instance_valid(ze) or not ze.de_posto() or not Falas.CACHACA in ze.inventario \
			or ze.nome_proprio != Falas.NOME_DO_ZE or not Construcao.contem(bar, ze.global_position):
		_erro("o Ze nao esta de posto dentro do bar, com nome e com a cachaca")
		return
	_anotar_a_ameaca("cachaca")
	_os_tipos_de([ze], [Campanha.TIPO_DO_ZE], "o Ze")
	var doze: Dictionary = Arma.ARMAS[Campanha.ARMA_DO_ZE]
	var tiros_da_doze := ceili(float(ze.vida_cheia) / (float(doze["dano"]) * float(doze["projeteis"])))
	var tiros_da_9mm := ceili(float(ze.vida_cheia) / float(Arma.ARMAS[Travessia.ARMA_DE_COMECO]["dano"]))
	if tiros_da_doze > Campanha.CARTUCHOS_DA_DOZE:
		_erro("o Ze pede %d tiros da %s de perto, e a manha so da %d cartuchos" % [
			tiros_da_doze, Campanha.ARMA_DO_ZE, Campanha.CARTUCHOS_DA_DOZE])
	elif float(tiros_da_9mm) <= float(Travessia.BALAS_DE_COMECO) / 2.0:
		_erro("o Ze cai com %d tiros de 9mm: nao e ele que pede a %s" % [tiros_da_9mm, Campanha.ARMA_DO_ZE])
	else:
		print("  o Ze e um %s: %d tiros de 9mm, ou %d da %s de perto (a manha da %d cartuchos)" % [
			ze.tipo, tiros_da_9mm, tiros_da_doze, Campanha.ARMA_DO_ZE, Campanha.CARTUCHOS_DA_DOZE])
	var garrafas := 0
	var moveis: Array[Node2D] = _campanha._moveis_de(bar)
	for movel in moveis:
		if "garrafa" in movel.achados:
			garrafas += 1
		if Falas.CACHACA in movel.achados:
			_erro("a cachaca esta num movel do bar: devia estar so com o Ze")
	if garrafas < mini(Campanha.GARRAFAS_DO_BAR, moveis.size()):
		_erro("so %d movel(is) do bar com garrafa" % garrafas)
	print("  o %s de posto no bar, com a cachaca; %d moveis com garrafa" % [ze.nome_proprio, garrafas])
	await _sem_bala_diante_do_ze()
	# Vasculhar o bar nao da a cachaca, e e a virada: o radio manda atras do Ze.
	_caixa.calar_o_radio()
	moveis[0]._esvaziar()
	if _mochila.tem(Falas.CACHACA):
		_erro("vasculhar um movel do bar deu a cachaca")
	await _esperar_aviso("ze", "vasculhar o bar sem achar a cachaca")
	await _objetivo_e("cachaca_ze", "depois da virada")
	# So morto ele entrega.
	ze.levar_tiro(1000.0, Vector2.LEFT)
	var corpo := ze.get_node_or_null("Corpo")
	if not ze.morto or corpo == null:
		_erro("o Ze nao virou corpo vasculhavel")
		return
	corpo._esvaziar()
	if not _mochila.tem(Falas.CACHACA):
		_erro("vasculhar o corpo do Ze nao pos a cachaca na mochila")
		return
	await _objetivo_e("cachaca_voltar", "com a cachaca")
	_entrar_em_casa()
	if not Travessia.missao_feita or not Falas.CACHACA in Travessia.ingredientes:
		_erro("a cachaca entrando em casa nao fechou a missao")
	else:
		print("  morto e vasculhado, o Ze entregou; a cachaca entrou em casa e fechou a missao")

## **Sem bala, o jogo guia** (01/12/2026, Joao: "e como eu mato o seu ze sem
## balas na arma? o jogo deveria prever isso"). No dia do Ze, zerada a municao:
## o radio avisa, o objetivo passa a ser a municao (com a seta num lugar de
## verdade), o portao do Antonio da um pente - uma vez por dia - e o objetivo
## volta para a missao. No fim devolve as balas que a manha tinha dado.
func _sem_bala_diante_do_ze() -> void:
	var antes: Dictionary = Travessia.balas.duplicate()
	var onde_estava: Vector2 = _jogador.global_position
	_caixa.calar_o_radio()
	await _esperar(func() -> bool: return not _campanha._na_manha, 3.0)
	if _campanha._hoje.has("sem_bala"):
		_erro("com bala no cinto o radio ja avisou que ela acabou")
	for calibre in Travessia.balas:
		Travessia.balas[calibre] = 0
	if not await _esperar(func() -> bool: return _campanha._hoje.has("sem_bala"), 3.0):
		_erro("sem bala nenhuma no dia do Ze, o radio nao avisou")
	await get_tree().process_frame
	await get_tree().process_frame
	var objetivo: String = _campanha._objetivo.text
	if not objetivo in [Falas.OBJETIVOS["sem_balas_portao"], Falas.OBJETIVOS["sem_balas"]]:
		_erro("sem bala diante do Ze o objetivo devia mandar buscar municao e e '%s'" % objetivo)
	var alvo: Vector2 = _campanha.alvo_do_objetivo()
	if not alvo.is_finite():
		_erro("sem bala, a seta do objetivo nao aponta para lugar nenhum")
	# O portao do Antonio: o pente de socorro, e o objetivo volta para a missao.
	_caixa.calar_o_radio()
	_jogador.global_position = Mapa.ponto_do_png(Tutorial.CONVERSA_NO_PORTAO) + Vector2(0.0, -20.0)
	if not await _conversar_ate(func() -> bool: return Travessia.municao > 0, 20.0):
		_erro("no portao do Antonio sem bala, ele nao deu o pente de socorro")
	await _esperar(func() -> bool: return not _jogador.no_roteiro and not get_tree().paused, 5.0)
	var dadas: int = Travessia.municao
	await _objetivo_e("cachaca_ir", "com o pente de socorro")
	# Uma vez por dia: zerando de novo, o portao nao da outro.
	for calibre in Travessia.balas:
		Travessia.balas[calibre] = 0
	if not await _esperar(func() -> bool: return _campanha._hoje.has("sem_bala_de_novo"), 3.0):
		_erro("zerando de novo no mesmo dia, o radio nao disse que hoje nao tem mais pente")
	await get_tree().create_timer(0.6).timeout
	if Travessia.municao > 0 and not Travessia.has_method("onde_ha_balas"):
		_erro("o portao do Antonio deu um segundo pente no mesmo dia")
	_caixa.calar_o_radio()
	Travessia.balas = antes
	_jogador.global_position = onde_estava
	await get_tree().process_frame
	await get_tree().process_frame
	print("  sem bala diante do Ze: o radio avisa, o objetivo manda a '%s', o portao da %d balas uma vez no dia" % [objetivo, dadas])

# --- 5. a melancia ------------------------------------------------------------

func _a_melancia() -> void:
	Travessia.ingredientes = [Falas.AGUA_BENTA, Falas.CACHACA] as Array[String]
	if not await _montar_a_rua("melancia", 6):
		return
	if not _aviso("manha:melancia"):
		_erro("a fala da manha da melancia nao tocou")
	_anotar_a_ameaca("melancia")
	await _objetivo_e("melancia_ir", "de manha")
	var caixa: Node2D = _campanha._movel_do_item
	if caixa == null or not Falas.MELANCIA in caixa.achados:
		_erro("a melancia nao esta em movel nenhum da banca")
		return
	print("  a melancia esta em '%s' (%s)" % [caixa.rotulo, Mapa.lugar_em(caixa.position)])
	if _aviso("melancia_chegada"):
		_erro("o radio falou das melancias da banca antes de ele chegar la")
	_jogador.global_position = caixa.global_position + Vector2(70.0, 0.0)
	await get_tree().physics_frame
	# Chegando, o radio diz por que nao serve nenhuma das que estao a vista
	# (01/12/2026: "cheio de melancia na rua, por que eu peguei uma la dentro?").
	await _esperar_aviso("melancia_chegada", "chegar a banca de melancia")
	if _jogador.carregando_peso():
		_erro("sem a melancia ele ja esta carregando peso")
	caixa._esvaziar()
	if not _mochila.tem(Falas.MELANCIA):
		_erro("vasculhar a caixa nao pos a melancia na mochila")
		return
	await _objetivo_e("melancia_voltar", "com a melancia")
	# Carregando: nao corre e a mao fica vazia.
	var correndo := await _velocidade_correndo()
	await get_tree().process_frame
	if not _jogador.carregando_peso() or correndo > Jogador.VELOCIDADE + 1.0 or Travessia.na_mao != "":
		_erro("com a melancia ele devia andar (%.0f px/s) e ficar de mao vazia ('%s')" % [correndo, Travessia.na_mao])
	else:
		print("  carregando: correr da %.0f px/s (andar e %.0f) e a mao fica vazia" % [correndo, Jogador.VELOCIDADE])
	# Largar devolve o correr e a mao, e a melancia fica no chao.
	_caixa.calar_o_radio()
	_mochila.largar(_mochila.tudo().find(Falas.MELANCIA))
	await get_tree().process_frame
	await get_tree().process_frame
	correndo = await _velocidade_correndo()
	await get_tree().process_frame
	var pilha: Node = null
	for no in get_tree().get_nodes_in_group("largado"):
		if Falas.MELANCIA in no.achados:
			pilha = no
	if _jogador.carregando_peso() or correndo < Jogador.VELOCIDADE_CORRENDO - 1.0 or Travessia.na_mao != "arma":
		_erro("largada a melancia ele devia correr (%.0f px/s) e ter a arma na mao ('%s')" % [correndo, Travessia.na_mao])
	elif pilha == null:
		_erro("a melancia largada nao ficou numa pilha no chao")
	else:
		print("  largada: corre a %.0f px/s, a arma volta para a mao e a melancia fica no chao" % correndo)
	await _esperar_aviso("melancia_largou", "largar a melancia")
	if pilha == null:
		return
	pilha._esvaziar()
	if not _mochila.tem(Falas.MELANCIA):
		_erro("pegar a pilha do chao nao devolveu a melancia a mochila")
		return
	_entrar_em_casa()
	if not Travessia.missao_feita or not Travessia.tem_os_ingredientes():
		_erro("a melancia entrando em casa nao fechou a missao nem a receita (%s)" % [Travessia.ingredientes])
	else:
		print("  a melancia entrou em casa: os tres ingredientes na bancada")

## Aperta correr para a direita por uns quadros de fisica e devolve a
## velocidade que saiu.
func _velocidade_correndo() -> float:
	Input.action_press("correr")
	Input.action_press("andar_direita")
	var maior := 0.0
	for i in 6:
		await get_tree().physics_frame
		maior = maxf(maior, (_jogador as CharacterBody2D).velocity.length())
	Input.action_release("correr")
	Input.action_release("andar_direita")
	await get_tree().physics_frame
	return maior

# --- 6. a entrega -------------------------------------------------------------

func _a_entrega() -> void:
	Travessia.ingredientes = Travessia.INGREDIENTES.duplicate()
	if not await _montar_a_rua("entrega", 7):
		return
	if not _aviso("manha:entrega"):
		_erro("a fala da manha da entrega nao tocou")
	var faltou := false
	for ingrediente in Travessia.INGREDIENTES:
		if not _mochila.tem(ingrediente):
			faltou = true
	if faltou:
		_erro("de manha os tres ingredientes deviam sair de casa na mochila (%s)" % [_mochila.tudo()])
	if _jogador.carregando_peso():
		_erro("no dia da entrega a melancia nao devia pesar")
	await _objetivo_e("entrega_ir", "de manha")
	var doutor: Node2D = _campanha._doutor
	if not is_instance_valid(doutor) or not _campanha._maca.tem_biombo():
		_erro("no dia da entrega o doutor e o biombo deviam estar no hospital")
		return
	_anotar_a_ameaca("entrega")
	var porta_da_entrega: Array = _campanha._guardas
	_os_tipos_de(porta_da_entrega, Campanha.GUARDAS_DA_ENTREGA, "os zumbis da porta no dia da entrega")
	_rente_a_parede(_construcao(Campanha.NOME_DO_HOSPITAL), porta_da_entrega)
	# A cena: o preparo, a maca, o biombo saindo, a revelacao, a cura.
	_jogador.global_position = doutor.global_position + Vector2(0.0, 40.0)
	if not await _esperar(func() -> bool: return CaixaDeFala.aberta, 3.0):
		_erro("chegar ao doutor com os tres ingredientes nao abriu a conversa")
	if not await _conversar_ate(func() -> bool: return _mochila.tem(Travessia.CURA), 90.0):
		_erro("a cena da entrega nao chegou a cura")
		return
	await _esperar(func() -> bool: return not _jogador.no_roteiro, 5.0)
	var sobrou := false
	for ingrediente in Travessia.INGREDIENTES:
		if _mochila.tem(ingrediente):
			sobrou = true
	if sobrou or not Travessia.ingredientes.is_empty() or not _aviso("cura_feita"):
		_erro("a entrega devia trocar os tres ingredientes pela cura (mochila %s, em casa %s)" % [
			_mochila.tudo(), Travessia.ingredientes])
	elif _campanha._maca.tem_biombo():
		_erro("depois da cena o biombo continua na frente da maca")
	elif _jogador.no_roteiro:
		_erro("depois da cena o jogador continua sob roteiro")
	else:
		print("  a cena trocou os tres ingredientes pela cura e tirou o biombo")
	await _objetivo_e("entrega_voltar", "com a cura")
	var hospital := _construcao(Campanha.NOME_DO_HOSPITAL)
	_caixa.calar_o_radio()
	_jogador.global_position = Construcao.porta_de(hospital) + Construcao.normal_de(hospital) * 500.0
	if not await _esperar(func() -> bool: return _campanha._hoje.has("entrega_saindo"), 3.0):
		_erro("sair do hospital com a cura nao tocou a fala da saida")

	# A cura que se perdeu num dia que deu errado: outra dose.
	if not await _montar_a_rua("entrega", 8):
		return
	if _campanha._maca.tem_biombo():
		_erro("depois da revelacao o biombo voltou no dia seguinte")
	await _objetivo_e("entrega_de_novo", "sem a cura, no dia seguinte")
	doutor = _campanha._doutor
	_jogador.global_position = doutor.global_position + Vector2(0.0, 40.0)
	if not await _conversar_ate(func() -> bool: return _mochila.tem(Travessia.CURA), 30.0):
		_erro("o doutor nao deu outra dose")
		return
	print("  perdida a cura, o doutor da outra dose")
	_entrar_em_casa()
	if not Travessia.tem_a_cura or not Travessia.missao_feita or not Travessia.a_cura_esta_pronta():
		_erro("a cura entrando em casa nao fechou a partida (tem %s, feita %s)" % [
			Travessia.tem_a_cura, Travessia.missao_feita])
	else:
		print("  a cura entrou em casa: a noite e dela")

# --- 7. a ordem ---------------------------------------------------------------

## O fim do tutorial comeca a campanha pela primeira missao, e cada missao
## feita leva a proxima; a ultima fica.
func _a_ordem() -> void:
	_zerar_o_travessia()
	Travessia.comecar_a_campanha()
	if Travessia.campanha != Travessia.MISSOES[0]:
		_erro("a campanha nao comeca pela '%s'" % Travessia.MISSOES[0])
	var passou: Array[String] = []
	for i in Travessia.MISSOES.size():
		passou.append(Travessia.campanha)
		Travessia.campanha = Travessia.proxima_missao()
	if passou != Travessia.MISSOES or Travessia.campanha != Travessia.MISSOES[-1]:
		_erro("a ordem das missoes nao bate: %s" % [passou])
	else:
		print("  %s" % " -> ".join(passou))
	for missao in Travessia.MISSOES:
		if not Campanha.MANHAS.has(missao):
			_erro("a missao '%s' nao tem fala da manha" % missao)

# --- os tipos das missoes e a ameaca (30/11/2026) -----------------------------

## Os zumbis de `quais` sao dos tipos de `tipos`, na ordem (um tipo so vale
## para todos).
func _os_tipos_de(quais: Array, tipos: Array, quem: String) -> void:
	var achados: Array[String] = []
	var certo := true
	for i in quais.size():
		var zumbi = quais[i]
		if not is_instance_valid(zumbi):
			continue
		achados.append(zumbi.tipo)
		if zumbi.tipo != tipos[mini(i, tipos.size() - 1)]:
			certo = false
	if not certo:
		_erro("%s: os tipos sao %s e deviam ser %s" % [quem, achados, tipos])
	elif not achados.is_empty():
		print("  %s: %s" % [quem, ", ".join(achados)])

## **O furtivo continua possivel na porta do hospital**: o caminho rente a
## parede, da quina ate o vao, fica fora do cone dos guardas - eles olham para
## fora, e o cone de nenhum dos tipos (nem o do vigia, de 140 graus) dobra para
## tras. E de frente, de pe na rua, alguem ve: a porta nao esta de graca.
## Geometria pura, pelo posto, pelo olhar e pela vista de dia de cada um - nao
## depende de quem a horda acordou no meio da conferencia.
func _rente_a_parede(hospital: Dictionary, guardas: Array) -> void:
	if hospital.is_empty() or guardas.is_empty():
		return
	var porta := Construcao.porta_de(hospital)
	var fora := Construcao.normal_de(hospital)
	var ao_longo := Construcao.eixo_da_fachada(hospital)
	var vistos := 0
	for passo in range(-20, 21):
		var ponto := porta + fora * 24.0 + ao_longo * (20.0 * float(passo))
		for zumbi in guardas:
			if is_instance_valid(zumbi) and _no_cone(zumbi, ponto):
				vistos += 1
	var de_frente := false
	for zumbi in guardas:
		if is_instance_valid(zumbi) and _no_cone(zumbi, porta + fora * 200.0):
			de_frente = true
	if vistos > 0:
		_erro("rente a parede do hospital ha %d ponto(s) dentro do cone de um guarda: o furtivo nao passa" % vistos)
	elif not de_frente:
		_erro("de frente para a porta do hospital, a 5 m, nenhum guarda ve: a porta esta de graca")
	else:
		print("  rente a parede, da quina ao vao, fora do cone dos guardas; de frente, a 5 m, eles veem")

## Se `ponto` cai no cone de um zumbi de posto: dentro da vista de dia do tipo
## dele e da abertura, para onde ele olha. Sem parede: e o pior caso.
func _no_cone(zumbi: Node2D, ponto: Vector2) -> bool:
	var para: Vector2 = ponto - zumbi.global_position
	if para.length() > float(zumbi.vista):
		return false
	return absf(rad_to_deg(para.angle_to(zumbi._olhando))) <= float(zumbi.abertura) / 2.0

## Uma linha da tabela de ameaca, para a missao que acabou de ser montada no
## dia dela: os zumbis da rua a menos da propria vista do caminho a pe de casa
## ate a frente do lugar (pelos pontos de zumbi do dia e pelo tipo que cada um
## sorteia - sem os que cederam a vez aos de posto), mais os de posto da
## missao, que estao la de qualquer jeito.
func _anotar_a_ameaca(missao: String) -> void:
	if _grade == null:
		return
	var c := _construcao(_lugares()[missao])
	if c.is_empty():
		return
	var casa := Mapa.onde_o_jogador_nasce()
	var frente := Construcao.porta_de(c) + Construcao.normal_de(c) * 60.0
	var caminho := _grade.get_point_path(_livre_perto(_grade, casa), _livre_perto(_grade, frente))
	var metros := 0.0
	for i in range(1, caminho.size()):
		metros += caminho[i - 1].distance_to(caminho[i]) / 40.0
	var cenario := _rua.get_node("Cenario")
	var pontos: Array = cenario._pontos_de_zumbi
	var da_rua := {}
	var vizinhos := 0
	var ameaca := 0.0
	for i in pontos.size():
		if cenario._pontos_limpos.has(i):
			continue
		var qual: String = Zumbi.tipo_sorteado(i, Travessia.dia)
		if _perto_do_caminho(caminho, pontos[i], float(Zumbi.TIPOS[qual]["vista"])):
			da_rua[qual] = int(da_rua.get(qual, 0)) + 1
			ameaca += Zumbi.ameaca_do_tipo(qual)
		elif _perto_do_caminho(caminho, pontos[i], float(Zumbi.TIPOS[qual]["vista"]) + VIZINHANCA):
			vizinhos += 1
	var de_posto := {}
	for zumbi in _campanha._zumbis_de_posto:
		if not is_instance_valid(zumbi):
			continue
		de_posto[zumbi.tipo] = int(de_posto.get(zumbi.tipo, 0)) + 1
		ameaca += Zumbi.ameaca_do_tipo(zumbi.tipo)
	_ameacas.append({ "missao": missao, "dia": Travessia.dia, "metros": metros,
		"da_rua": da_rua, "vizinhos": vizinhos, "de_posto": de_posto, "ameaca": ameaca })

func _perto_do_caminho(caminho: PackedVector2Array, ponto: Vector2, raio: float) -> bool:
	for p in caminho:
		if p.distance_to(ponto) <= raio:
			return true
	return false

## A tabela, e duas coisas que ela tem que dizer: toda missao foi medida, e a
## entrega - o mesmo caminho do hospital, quatro dias depois e com a porta mais
## forte - aperta mais que o dia do doutor.
func _a_tabela_de_ameaca() -> void:
	var cabecalho := "  %-11s %3s %6s  " % ["missao", "dia", "ida"]
	for qual in Zumbi.ORDEM_DOS_TIPOS:
		cabecalho += "%9s" % qual
	print(cabecalho + "  vizinhos   de posto                 ameaca")
	var por_missao := {}
	for linha in _ameacas:
		por_missao[linha["missao"]] = linha
		var texto := "  %-11s %3d %4.0f m  " % [linha["missao"], linha["dia"], linha["metros"]]
		for qual in Zumbi.ORDEM_DOS_TIPOS:
			texto += "%9d" % int((linha["da_rua"] as Dictionary).get(qual, 0))
		var postos: Array[String] = []
		for qual in Zumbi.ORDEM_DOS_TIPOS:
			if (linha["de_posto"] as Dictionary).has(qual):
				postos.append("%d %s" % [linha["de_posto"][qual], qual])
		print("%s %9d   %-24s %6.1f" % [texto, int(linha["vizinhos"]),
			", ".join(postos) if not postos.is_empty() else "-", linha["ameaca"]])
	print("  (por tipo: os da rua a menos da propria vista do caminho a pe de casa ate o lugar; vizinhos: os que")
	print("   ficam ate %.0f m alem disso, e vagando chegam la; ameaca: os a vista mais os de posto, o comum valendo 1)" % (
		VIZINHANCA / 40.0))
	for missao in Travessia.MISSOES:
		if not por_missao.has(missao):
			_erro("a missao '%s' ficou fora da tabela de ameaca" % missao)
	if por_missao.has("hospital") and por_missao.has("entrega") \
			and float(por_missao["entrega"]["ameaca"]) <= float(por_missao["hospital"]["ameaca"]):
		_erro("a entrega (ameaca %.1f) nao aperta mais que o dia do doutor (%.1f), no mesmo caminho" % [
			por_missao["entrega"]["ameaca"], por_missao["hospital"]["ameaca"]])
