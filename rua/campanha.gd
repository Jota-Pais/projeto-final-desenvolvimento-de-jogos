extends Node
## A campanha (30/11/2026, decisao do Joao): do dia 2 em diante o jogo e
## guiado. "Mata esse esquema de documentos": depois do tutorial o Antonio e o
## doutor do hospital mandam buscar uma coisa por dia, pelo radio, e a cura sai
## de tres ingredientes. **As falas nao moram aqui** - estao em
## rua/falas_da_campanha.gd; aqui e so quando cada uma toca e o que cada
## missao poe na rua. A ordem das missoes e o que fecha cada uma estao em
## travessia.gd (`MISSOES`); este no roda a de hoje, `Travessia.campanha`.
##
## Toda missao tem o mesmo molde:
##
##  1. alguem pede pelo radio de manha, e o objetivo aparece com a seta;
##  2. o caminho ou o lugar tem um obstaculo de zumbis de posto que pede uma
##     mecanica ja ensinada no tutorial;
##  3. o lugar tem uma virada, uma so;
##  4. o item esta num movel ou num corpo; **perdido, volta para onde estava**:
##     a missao o repoe a cada dia em que repete, e perder o dia nunca deixa a
##     partida sem saida;
##  5. fechar da alguma coisa na hora: bala, vida cheia ou arma.
##
## As seis:
##
##  - **farmacia** - o antiacido do Antonio num movel da Farmacia, entregue no
##    portao dele (um pente de 9mm). Um zumbi de posto na avenida, logo depois
##    do bloqueio caido, com o carro queimado de cobertura: atirar e o jeito
##    facil, e o radio diz o que o tiro custa;
##  - **hospital** - dois zumbis de posto na porta do Hospital e outros entre os
##    carros; o doutor dentro, na recepcao, com a "esposa" atras do biombo. A
##    conversa da a receita, a vida cheia e poe o doutor no radio;
##  - **agua_benta** - a Igreja cheia deles, em fileiras atras dos bancos,
##    virados para o altar. A pia fica no fundo: so se chega agachado, pelo
##    corredor lateral, com os bancos de cobertura;
##  - **cachaca** - a garrafa esta com o Ze, o zumbi de avental do Bar do Ze: e
##    matar e vasculhar o corpo. A Doze 2 canos chega de manha;
##  - **melancia** - na banca do vendedor. Carregando, ele nao corre nem usa a
##    mao (rua/jogador.gd, `carregando_peso`); largar pela mochila devolve;
##  - **entrega** - os tres ingredientes saem de casa na mochila, o doutor
##    prepara a cura e apresenta a esposa: uma vassoura de peruca. A cura vai
##    para casa.
##
## Os lugares sao achados **pelo nome** no mapa (`Mapa.mundo()["construcoes"]`),
## e o que a missao poe neles sai de regra em cima do que o mapa da - a porta,
## os comodos, os moveis, os carros. Nada de coordenada escrita a mao, a nao
## ser o zumbi da avenida, que mora numa marca do desenho como os do tutorial.

const Mapa := preload("res://rua/mapa.gd")
const Construcao := preload("res://rua/construcao.gd")
const Camadas := preload("res://rua/camadas.gd")
const Falas := preload("res://rua/falas_da_campanha.gd")
const Tutorial := preload("res://rua/tutorial.gd")
const Antonio := preload("res://rua/antonio.gd")
const Doutor := preload("res://rua/doutor.gd")
const Vassilia := preload("res://rua/vassilia.gd")
const Jogador := preload("res://rua/jogador.gd")
const CENA_DO_VASCULHAVEL := preload("res://rua/vasculhavel.tscn")

## Os lugares das missoes, pelo nome que o mapa da (rua/mapa.gd, ROTULOS).
const NOME_DA_FARMACIA := "Farmácia"
const NOME_DO_HOSPITAL := "Hospital"
const NOME_DA_IGREJA := "Igreja"
const NOME_DO_BAR := "Bar do Zé"
const NOME_DA_BANCA := "Vendedor de melancia"

## A fala da manha de cada missao, na primeira vez dela.
const MANHAS := {
	"farmacia": Falas.FARMACIA_MANHA,
	"hospital": Falas.HOSPITAL_MANHA,
	"agua_benta": Falas.AGUA_BENTA_MANHA,
	"cachaca": Falas.CACHACA_MANHA,
	"melancia": Falas.MELANCIA_MANHA,
	"entrega": Falas.ENTREGA_MANHA,
}

## A arma que o Antonio joga por cima do muro na manha da cachaca, e os
## cartuchos que vem com ela. **Proposta** (e a recompensa da agua benta,
## entregue no dia em que a missao pede mais que a 9mm).
const ARMA_DO_ZE := "Doze 2 canos"
const CARTUCHOS_DA_DOZE := 8
## O pente que o Antonio da pelo antiacido.
const BALAS_DO_PENTE := 15
## O socorro do portao (ver `_olhar_as_balas`): quantas balas, pelo calibre da
## arma na mao; o que nao esta aqui leva um pente como o do antiacido.
const BALAS_DE_SOCORRO := { "12": 6, "7,62": 10, "5,56": 10 }

## O zumbi de posto da avenida, logo depois do bloqueio caido, em px do PNG
## (como os do tutorial): olhando para quem sai do bairro, com o carro
## queimado do corte (c) entre ele e a saida.
const ZUMBI_DA_AVENIDA := Vector2(1062.0, 646.5)
const OLHAR_DO_ZUMBI_DA_AVENIDA := Vector2(1.0, 0.45)

## Quanto perto conta como chegou (px de mundo): no portao do Antonio e no
## doutor.
const PERTO := 60.0
const PERTO_DO_DOUTOR := 80.0
## A quantos px da porta de um lugar a fala de chegada dele toca.
const CHEGANDO := 800.0
## Em volta de cada zumbi de posto os pontos de zumbi do mapa nao povoam (ver
## rua/cenario.gd, `ceder_pontos_perto`): o obstaculo e so ele.
const CEDIDO_EM_VOLTA := 480.0
## A hora em que o radio manda olhar o relogio, se a missao do dia nao fechou.
const HORA_DE_AVISAR := 16.0
const AVISO_NA_TELA := 3.5
const ALTURA_DA_TARJA := 0.1
const RAPIDEZ_DO_QUADRO := 4.0
const DESCE_NA_CONVERSA := 10.0

## O hospital: onde ficam a maca da esposa e o doutor, medidos da recepcao (o
## comodo da porta). A maca encosta na primeira parede ao longo da fachada, a
## 45 % do fundo da sala para a porta; o doutor fica um passo para ca dela.
const MACA_DA_PAREDE := 34.0
const MACA_PARA_O_FUNDO := 0.45
const DOUTOR_DA_MACA := Vector2(70.0, 70.0)
## Os zumbis da porta do hospital: quanto a frente da fachada e quanto para
## cada lado do vao. Perto da parede de proposito: passar entre eles e a
## parede andando faz barulho (rua/jogador.gd, RAIO_ANDANDO); agachado, nao.
const GUARDA_DA_FACHADA := 60.0
const GUARDA_DO_VAO := 82.0
## Quantos zumbis de posto entre os carros do estacionamento, e de quao longe
## da porta um carro ainda conta.
const ZUMBIS_DOS_CARROS := 3
const ESTACIONAMENTO := 1400.0

## **O tipo dos zumbis das missoes** (30/11/2026, rua/zumbi.gd, TIPOS). Os da
## rua saem da mistura do dia; os de posto, daqui: a porta do hospital com dois
## comuns no dia de conhecer o doutor e com um parrudo e um vigia no dia da
## entrega, os fieis da igreja podres, o Ze parrudo. Os do estacionamento e o
## da avenida continuam comuns, como os do tutorial.
const GUARDAS_DO_HOSPITAL := ["comum", "comum"]
const GUARDAS_DA_ENTREGA := ["parrudo", "vigia"]
const TIPO_DOS_FIEIS := "podre"
const TIPO_DO_ZE := "parrudo"

## A igreja, no referencial da propria construcao (ao longo da fachada, e do
## fundo para a porta): o corredor lateral livre, as fileiras e os bancos. O
## banco fica BANCO_A_FRENTE px na frente da fileira e passa BANCO_ALEM px do
## zumbi da ponta - e o que faz a vista dele bater no banco, e nao em quem vai
## agachado pelo corredor (o cone dele abre 55 graus: BANCO_ALEM tem que ser
## mais de 1,43 x BANCO_A_FRENTE).
const CORREDOR_DA_IGREJA := 60.0
const FILEIRAS_DA_IGREJA := 3
const COLUNAS_DA_IGREJA := 4
const ENTRE_FILEIRAS := 300.0
const DA_PORTA_A_FILEIRA := 340.0
const BANCO_A_FRENTE := 30.0
const BANCO_ALEM := 70.0
const ESPESSURA_DO_BANCO := 18.0
const COR_DO_BANCO := Color("5a4632")
const COR_DO_ENCOSTO := Color("6e573d")

## O Ze: a que fracao do fundo do bar ele fica, e de quao perto o radio conta
## quem e ele.
const ZE_DO_FUNDO := 0.3
const PERTO_DO_ZE := 230.0
const GARRAFAS_DO_BAR := 3

const COR_DO_OBJETIVO := Color("e8d6a8")
const COR_DA_SETA := Color(0.91, 0.69, 0.38, 0.9)

var _jogador: Node2D
var _cenario: Node
var _caixa: Node
var _mochila: Node
var _relogio: Node
var _porta_de_casa: Node2D
var _antonio: Node2D
var _doutor: Node2D

var _camada: CanvasLayer
var _objetivo: Label
var _aviso: Label
var _seta: Control
var _tarjas: Array[ColorRect] = []
## Para onde a seta aponta (mundo), ou NAN sem alvo.
var _alvo := Vector2(NAN, NAN)
var _avisos_na_fila: Array[String] = []
var _tempo_do_aviso := 0.0

## A missao de hoje (`Travessia.campanha` quando a rua abriu).
var _missao := ""
## A rua esta montada e a missao no lugar.
var _pronta := false
var _no_roteiro := false
var _no_quadro: Array = []
## A fala da manha ainda esta passando: o que e urgente espera por ela em vez
## de corta-la (e nela que a historia anda).
var _na_manha := false
## O que ja aconteceu HOJE e nao repete no mesmo dia (o `campanha_avisos` do
## Travessia e o que nao repete na partida).
var _hoje := {}
## Os itens de missao largados hoje pela tela da mochila: nome -> onde caiu.
var _largados := {}

## O lugar da missao (a construcao do mapa) e o que ela pos nele.
var _lugar := {}
var _movel_do_item: Node2D
var _zumbis_de_posto: Array = []
var _guardas: Array = []
var _ze: Node2D
var _maca: Node2D
var _bancos: Array[Rect2] = []

func _ready() -> void:
	if not Travessia.em_campanha():
		# Sem campanha (o dia 1, a rua aberta direto, as ferramentas): este no
		# nao existe.
		set_process(false)
		queue_free()
		return
	# A caixa de fala de perto para o jogo; a campanha espera por ela.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_montar_a_tela()
	# A rua inteira montada (cenario, jogador no lugar) e a fisica assentada:
	# os zumbis de posto perguntam ao espaco onde cabem.
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().physics_frame
	await get_tree().physics_frame
	if _saiu(): return
	_jogador = get_tree().get_first_node_in_group("jogador") as Node2D
	_cenario = get_parent().get_node_or_null("Cenario")
	_caixa = get_parent().get_node_or_null("CaixaDeFala")
	_mochila = get_tree().get_first_node_in_group("mochila")
	_relogio = get_tree().get_first_node_in_group("relogio")
	_porta_de_casa = get_parent().get_node_or_null("EntradaDeCasa") as Node2D
	if _jogador == null or _cenario == null or _caixa == null or _mochila == null:
		push_warning("campanha: falta jogador, cenario, caixa de fala ou mochila na cena")
		return
	_missao = Travessia.campanha
	_por_o_antonio()
	_mochila.guardou.connect(_ao_guardar)
	_mochila.largou.connect(_ao_largar)
	var arma := _jogador.get_node_or_null("Arma")
	if arma != null and arma.has_signal("atirou"):
		arma.atirou.connect(_ao_atirar)
	match _missao:
		"farmacia": _montar_a_farmacia()
		"hospital": _montar_o_hospital()
		"agua_benta": _montar_a_igreja()
		"cachaca": _montar_o_bar()
		"melancia": _montar_a_banca()
		"entrega": _montar_a_entrega()
	_pronta = true
	_atualizar_o_objetivo()
	_manha()

## A rua fechou (o dia acabou, a partida recomecou) com um roteiro no meio de
## uma espera: ele para ali, em vez de seguir fora da cena (rua/tutorial.gd,
## 25/11/2026).
func _saiu() -> bool:
	return not is_inside_tree()

func _p(ponto_do_png: Vector2) -> Vector2:
	return Mapa.ponto_do_png(ponto_do_png)

func _process(delta: float) -> void:
	if not _pronta or _jogador == null:
		return
	if _no_roteiro:
		_enquadrar(delta)
	_seta.queue_redraw()
	_passar_os_avisos(delta)
	if _no_roteiro or get_tree().paused:
		return
	if _na_manha and not _caixa.ocupada():
		_na_manha = false
	var onde := _jogador.global_position
	_anotar_o_lugar(onde)
	_olhar_a_hora()
	match _missao:
		"farmacia": _seguir_a_farmacia(onde)
		"hospital": _seguir_o_hospital(onde)
		"agua_benta": _seguir_a_igreja(onde)
		"cachaca": _seguir_o_bar(onde)
		"melancia": _seguir_a_banca(onde)
		"entrega": _seguir_a_entrega(onde)
	_olhar_as_balas(onde)
	_atualizar_o_objetivo()

# --- a manha e o que vale para qualquer dia ----------------------------------

## A fala da manha: a da missao, na primeira vez dela; a proxima de `DE_NOVO`
## quando a missao esta repetindo (a manha dela ja tocou num dia anterior); e
## o aviso do prazo, uma vez, quando faltam dois dias ou menos.
func _manha() -> void:
	var chave := "manha:" + _missao
	var avisos: Dictionary = Travessia.campanha_avisos
	_na_manha = true
	if not avisos.has(chave):
		avisos[chave] = Travessia.dia
		_radio(MANHAS.get(_missao, []))
		if _missao == "farmacia":
			_avisar(Falas.AVISOS["saida"])
	elif int(avisos[chave]) != Travessia.dia:
		var vez := mini(int(avisos.get("de_novo", 0)), Falas.DE_NOVO.size() - 1)
		# O doutor so fala com ele depois do hospital (01/12/2026, quando a
		# transmissao saiu da primeira noite): antes disso a manha repetida
		# pula a fala dele e vai para a seguinte do Antonio.
		while not _conhece_o_doutor() and vez < Falas.DE_NOVO.size() - 1 \
				and ((Falas.DE_NOVO[vez] as Array)[0] as Array)[0] == Falas.QUEM_E_O_DOUTOR:
			vez += 1
		_radio(Falas.DE_NOVO[vez])
		avisos["de_novo"] = vez + 1
	# O aviso do prazo e do doutor ("pelo que voce me contou da sua moca"): so
	# faz sentido para quem ja conversou com ele.
	if Travessia.dias_restantes() <= 2 and _conhece_o_doutor():
		_radio_uma_vez("prazo_curto", Falas.PRAZO_CURTO)
	# A Doze chega na manha da cachaca, depois da fala que a anuncia.
	if _missao == "cachaca" and not avisos.has("doze"):
		avisos["doze"] = true
		Travessia.ganhar_arma(ARMA_DO_ZE, CARTUCHOS_DA_DOZE)
		_avisar(Falas.AVISOS["doze"])

## Ele ja conversou com o doutor: a missao de hoje vem depois da do hospital.
func _conhece_o_doutor() -> bool:
	return Travessia.MISSOES.find(_missao) > Travessia.MISSOES.find("hospital")

## Anota que ele entrou hoje no lugar da missao (Travessia.lugares_de_hoje,
## 01/12/2026): a casa so fala de "hoje" num lugar se ele pisou la hoje.
func _anotar_o_lugar(onde: Vector2) -> void:
	if _lugar.is_empty() or not Construcao.contem(_lugar, onde):
		return
	var nome: String = _lugar.get("nome", "")
	if nome != "" and not nome in Travessia.lugares_de_hoje:
		Travessia.lugares_de_hoje.append(nome)

## A tarde vai longe e a missao do dia nao fechou: o radio manda olhar a hora,
## uma vez por dia. Quem ja esta levando o item para casa nao precisa ouvir.
func _olhar_a_hora() -> void:
	if _hoje.has("a_hora") or Travessia.missao_feita or _relogio == null:
		return
	if _relogio.hora() < HORA_DE_AVISAR or _levando_para_casa():
		return
	_hoje["a_hora"] = true
	_radio_urgente(Falas.A_HORA)

## O que a missao manda levar para casa ja esta na mochila.
func _levando_para_casa() -> bool:
	if _missao == "entrega":
		return _mochila.tem(Travessia.CURA)
	var ingrediente := Travessia.ingrediente_de_hoje()
	return ingrediente != "" and _mochila.tem(ingrediente)

## **Sem bala, o jogo guia** (01/12/2026). Joao, jogando: "e como eu mato o seu
## ze sem balas na arma? o jogo deveria prever isso e se eu tiver sem bala ele
## me guia ate mais balas ou uma arma nova". Tres pecas:
##
##  - o radio avisa, uma vez por dia, na hora em que a ultima bala sai (ou
##    depois da fala da manha, se ele ja acorda sem nenhuma), e diz aonde ir;
##  - **o Antonio da um pente de socorro no portao**, uma vez por dia, so a
##    quem chega la sem bala nenhuma. E a saida que sempre existe, perto de
##    casa: e o que impede a partida de travar diante do Ze;
##  - enquanto a missao pede tiro (`_pede_tiro`) e nao ha bala, o objetivo
##    deixa de ser a missao e passa a ser a municao, com a seta.
##
## Onde ha bala no mundo quem sabe e a frente das armas
## (`Travessia.sem_como_atirar` e `Travessia.onde_ha_balas`, combinados para a
## rodada 3); enquanto elas nao existem, vale a conta daqui e o destino e o
## portao.
func _olhar_as_balas(onde: Vector2) -> void:
	if not _sem_como_atirar():
		return
	if _na_manha:
		return
	var destino := _onde_buscar_balas()
	if not _hoje.has("socorro"):
		if not _hoje.has("sem_bala"):
			_hoje["sem_bala"] = true
			_radio_urgente(Falas.SEM_BALA_PORTAO if destino[1] else Falas.SEM_BALA_MAPA)
		if onde.distance_to(_p(Tutorial.CONVERSA_NO_PORTAO)) < PERTO:
			_dar_o_socorro()
	elif not _hoje.has("sem_bala_de_novo"):
		_hoje["sem_bala_de_novo"] = true
		_radio_urgente(Falas.SEM_BALA_E_SEM_PENTE if destino.is_empty() else Falas.SEM_BALA_DE_NOVO)

## Se ele nao tem bala para nenhuma das armas que carrega. Desarmado (o comeco
## do tutorial) nao conta: nao ha o que municiar.
func _sem_como_atirar() -> bool:
	if not Travessia.armado:
		return false
	if Travessia.has_method("sem_como_atirar"):
		return bool(Travessia.call("sem_como_atirar"))
	for arma in Travessia.armas:
		if int(Travessia.balas.get(Travessia.Arma.ARMAS[arma]["municao"], 0)) > 0:
			return false
	return true

## Onde buscar bala agora: [onde (mundo), se e o portao do Antonio], ou [] se
## hoje nao ha aonde ir. O portao so vale enquanto o pente de hoje nao saiu;
## o lugar que a frente das armas conhece ganha dele se estiver mais perto.
func _onde_buscar_balas() -> Array:
	var melhor := []
	if not _hoje.has("socorro"):
		melhor = [_p(Tutorial.CONVERSA_NO_PORTAO), true]
	if Travessia.has_method("onde_ha_balas") and _jogador != null:
		var de: Vector2 = _jogador.global_position
		var onde: Variant = Travessia.call("onde_ha_balas", de)
		if onde is Vector2 and (onde as Vector2).is_finite():
			if melhor.is_empty() or de.distance_to(onde) < de.distance_to(melhor[0]):
				melhor = [onde, false]
	return melhor

## Se o passo de agora da missao so se fecha atirando: o Ze de pe, com a
## cachaca ainda com ele.
func _pede_tiro() -> bool:
	if _missao == "cachaca":
		return is_instance_valid(_ze) and not _ze.get("morto") \
			and not _mochila.tem(Falas.CACHACA) and not _largados.has(Falas.CACHACA)
	return false

## No portao do Antonio sem bala nenhuma: o pente de socorro, uma vez por dia,
## do calibre da arma que esta na mao.
func _dar_o_socorro() -> void:
	if _no_roteiro or _hoje.has("socorro"):
		return
	_hoje["socorro"] = true
	_no_roteiro = true
	_jogador.no_roteiro = true
	_jogador.direcao_do_roteiro = Vector2.ZERO
	_jogador.olhar_para(Vector2.DOWN)
	_antonio.olhar_para(_jogador.global_position)
	await _conversa(Falas.SOCORRO_DO_ANTONIO)
	if _saiu(): return
	var calibre := Travessia.calibre_da_arma()
	var quantas: int = BALAS_DE_SOCORRO.get(calibre, BALAS_DO_PENTE)
	Travessia.guardar_balas(calibre, quantas)
	Som.tocar("armas/engatilhando_pistola", 1.0, 1)
	_avisar(Falas.AVISOS["socorro"] % [quantas, Construcao.MUNICOES.get(calibre, "balas")])
	_jogador.no_roteiro = false
	_no_roteiro = false

## O primeiro tiro da campanha: o radio diz o que ele custa.
func _ao_atirar(_direcao: Vector2) -> void:
	if not _pronta:
		return
	if not Travessia.campanha_avisos.has("primeiro_tiro"):
		Travessia.campanha_avisos["primeiro_tiro"] = true
		_radio_urgente(Falas.PRIMEIRO_TIRO)

## Uma coisa entrou na mochila. As dos ingredientes so falam na missao deles:
## no dia da entrega os tres entram de manha, pela mao da propria campanha.
func _ao_guardar(achado: String) -> void:
	_largados.erase(achado)
	if not _pronta:
		return
	match achado:
		Falas.ANTIACIDO:
			if _missao == "farmacia":
				_avisar(Falas.AVISOS["antiacido"])
				_radio_hoje("pegou", Falas.FARMACIA_PEGOU)
		Falas.AGUA_BENTA:
			if _missao == "agua_benta":
				_avisar(Falas.AVISOS["agua_benta"])
				_radio_hoje("pegou", Falas.AGUA_BENTA_PEGOU)
		Falas.CACHACA:
			if _missao == "cachaca":
				_avisar(Falas.AVISOS["cachaca"])
				_radio_hoje("pegou", Falas.CACHACA_PEGOU)
		Falas.MELANCIA:
			if _missao == "melancia":
				_avisar(Falas.AVISOS["melancia"])
				_radio_hoje("pegou", Falas.MELANCIA_PEGOU)

## Uma coisa saiu da mochila pela tela dela e ficou no chao, aos pes dele
## (rua/cenario.gd poe a pilha). O objetivo passa a apontar para la.
func _ao_largar(achado: String) -> void:
	if _jogador == null:
		return
	_largados[achado] = _jogador.global_position
	if not _pronta:
		return
	if achado == Falas.MELANCIA and _missao == "melancia":
		_avisar(Falas.AVISOS["melancia_no_chao"])
		_radio_uma_vez("melancia_largou", Falas.MELANCIA_LARGOU)

# --- a tela: o objetivo, a seta e os avisos -----------------------------------

func _montar_a_tela() -> void:
	_camada = CanvasLayer.new()
	_camada.layer = 2
	add_child(_camada)
	_objetivo = Label.new()
	_objetivo.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_objetivo.offset_top = 40.0
	_objetivo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_objetivo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_objetivo.add_theme_font_size_override("font_size", 17)
	_objetivo.add_theme_color_override("font_color", COR_DO_OBJETIVO)
	_objetivo.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	_objetivo.add_theme_constant_override("outline_size", 5)
	_camada.add_child(_objetivo)
	_aviso = _objetivo.duplicate() as Label
	_aviso.offset_top = 66.0
	_aviso.add_theme_font_size_override("font_size", 14)
	_aviso.add_theme_color_override("font_color", Color("d8e0c8"))
	_camada.add_child(_aviso)
	_seta = Control.new()
	_seta.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_seta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_seta.draw.connect(_desenhar_a_seta)
	_camada.add_child(_seta)
	for de_cima in [true, false]:
		var tarja := ColorRect.new()
		tarja.color = Color.BLACK
		tarja.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tarja.anchor_right = 1.0
		tarja.anchor_top = 0.0 if de_cima else 1.0
		tarja.anchor_bottom = 0.0 if de_cima else 1.0
		tarja.set_meta("de_cima", de_cima)
		_camada.add_child(tarja)
		_tarjas.append(tarja)

## As tarjas de cinema entram (ou saem) na cena da entrega, e o texto da HUD
## sai junto - como na abertura do tutorial.
func _cena(entrando: bool, segundos := 0.6) -> void:
	var hud := get_parent().get_node_or_null("Hud")
	if hud != null:
		for filho in hud.get_children():
			if filho is Label:
				create_tween().tween_property(filho, "modulate:a", 0.0 if entrando else 1.0, segundos)
	_objetivo.visible = not entrando
	_aviso.visible = not entrando
	for tarja in _tarjas:
		var de_cima: bool = tarja.get_meta("de_cima")
		var ate := ALTURA_DA_TARJA if entrando else 0.0
		create_tween().tween_property(tarja, "anchor_bottom" if de_cima else "anchor_top",
			ate if de_cima else 1.0 - ate, segundos).set_trans(Tween.TRANS_SINE)

## Um aviso curto embaixo do objetivo ("Voce pegou: agua benta"), que some
## sozinho. Dois seguidos entram em fila: um de cada vez.
func _avisar(texto: String) -> void:
	_avisos_na_fila.append(texto)

func _passar_os_avisos(delta: float) -> void:
	if _tempo_do_aviso > 0.0:
		_tempo_do_aviso -= delta
		if _tempo_do_aviso > 0.0:
			return
		_aviso.text = ""
	if _avisos_na_fila.is_empty():
		return
	_aviso.text = _avisos_na_fila.pop_front()
	_tempo_do_aviso = AVISO_NA_TELA

## Para onde o objetivo aponta agora (mundo), ou NAN sem alvo: o mapa do M
## marca (rua/tela_do_mapa.gd).
func alvo_do_objetivo() -> Vector2:
	return _alvo

func _mostrar_objetivo(chave: String, alvo := Vector2(NAN, NAN)) -> void:
	_objetivo.text = Falas.OBJETIVOS.get(chave, "")
	_alvo = alvo

func _casa() -> Vector2:
	if _porta_de_casa != null:
		return _porta_de_casa.global_position
	return Mapa.onde_fica_a_porta_de_casa()

## O objetivo e a seta saem do estado, a cada quadro - e nao de quem lembrou
## de troca-los: o que esta na mochila, o que ja fechou, o que ficou no chao.
func _atualizar_o_objetivo() -> void:
	if Travessia.missao_feita:
		_mostrar_objetivo("voltar", _casa())
		return
	# Sem bala num passo que so se fecha atirando: primeiro a municao (01/12/2026).
	if _pede_tiro() and _sem_como_atirar():
		var destino := _onde_buscar_balas()
		if not destino.is_empty():
			_mostrar_objetivo("sem_balas_portao" if destino[1] else "sem_balas", destino[0])
			return
	match _missao:
		"farmacia":
			if _mochila.tem(Falas.ANTIACIDO):
				_mostrar_objetivo("farmacia_voltar", _p(Tutorial.CONVERSA_NO_PORTAO))
			elif _largados.has(Falas.ANTIACIDO):
				_mostrar_objetivo("farmacia_voltar", _largados[Falas.ANTIACIDO])
			else:
				_mostrar_objetivo("farmacia_ir", _onde_esta_o_item())
		"hospital":
			_mostrar_objetivo("hospital_ir", _onde_esta_o_doutor())
		"agua_benta", "melancia":
			_objetivo_do_ingrediente(_missao)
		"cachaca":
			if not _mochila.tem(Falas.CACHACA) and not _largados.has(Falas.CACHACA) \
					and Travessia.campanha_avisos.has("ze"):
				_mostrar_objetivo("cachaca_ze", _onde_esta_o_ze())
			else:
				_objetivo_do_ingrediente(_missao)
		"entrega":
			if _mochila.tem(Travessia.CURA):
				_mostrar_objetivo("entrega_voltar", _casa())
			elif _largados.has(Travessia.CURA):
				_mostrar_objetivo("entrega_voltar", _largados[Travessia.CURA])
			elif Travessia.campanha_avisos.has("cura_feita"):
				_mostrar_objetivo("entrega_de_novo", _onde_esta_o_doutor())
			else:
				var no_chao := _ingrediente_no_chao()
				_mostrar_objetivo("entrega_ir", no_chao if not is_nan(no_chao.x) else _onde_esta_o_doutor())

## Ir buscar, ou levar para casa - e, se ficou no chao, voltar para pegar.
func _objetivo_do_ingrediente(missao: String) -> void:
	var item: String = Travessia.INGREDIENTE_DA_MISSAO[missao]
	if _mochila.tem(item):
		_mostrar_objetivo(missao + "_voltar", _casa())
	elif _largados.has(item):
		_mostrar_objetivo(missao + "_voltar", _largados[item])
	else:
		_mostrar_objetivo(missao + "_ir", _onde_esta_o_item())

func _onde_esta_o_item() -> Vector2:
	if is_instance_valid(_movel_do_item):
		return _movel_do_item.global_position
	if not _lugar.is_empty():
		return Construcao.porta_de(_lugar)
	return Vector2(NAN, NAN)

func _onde_esta_o_doutor() -> Vector2:
	if is_instance_valid(_doutor):
		return _doutor.global_position
	if not _lugar.is_empty():
		return Construcao.porta_de(_lugar)
	return Vector2(NAN, NAN)

func _onde_esta_o_ze() -> Vector2:
	if is_instance_valid(_ze):
		return _ze.global_position
	return _onde_esta_o_item()

## Um ingrediente da entrega que ficou no chao hoje, ou NAN.
func _ingrediente_no_chao() -> Vector2:
	for ingrediente in Travessia.INGREDIENTES:
		if _largados.has(ingrediente):
			return _largados[ingrediente]
	return Vector2(NAN, NAN)

## A faixa do topo da tela que o painel do dia, a placa do objetivo e a do
## aviso ocupam (rua/hud.gd), em pixel da janela de 1280 x 720.
const TOPO_DA_HUD := Rect2(370.0, 0.0, 540.0, 150.0)

## Uma marca em cima do alvo, quando ele esta na tela; senao, uma seta na beira
## da tela apontando para ele (a mesma do tutorial).
func _desenhar_a_seta() -> void:
	if is_nan(_alvo.x) or _jogador == null or _no_roteiro:
		return
	var tela := _seta.get_viewport_rect().size
	var margem := 46.0
	# Sem janela (as ferramentas em headless) a tela nao tem tamanho.
	if tela.x < margem * 3.0 or tela.y < margem * 3.0:
		return
	var no_ecra: Vector2 = _seta.get_viewport().get_canvas_transform() * _alvo
	var dentro := Rect2(Vector2.ONE * margem, tela - Vector2.ONE * margem * 2.0)
	if dentro.has_point(no_ecra):
		var p := no_ecra + Vector2(0.0, -30.0)
		# Debaixo do painel do dia e da placa do objetivo (rua/hud.gd, 01/12/2026)
		# a marca sumia: ali ela passa para baixo do alvo, de ponta para cima.
		if TOPO_DA_HUD.has_point(p):
			p = no_ecra + Vector2(0.0, 30.0)
			_seta.draw_colored_polygon(PackedVector2Array([p + Vector2(-8, 10), p + Vector2(8, 10), p]), COR_DA_SETA)
			return
		_seta.draw_colored_polygon(PackedVector2Array([p + Vector2(-8, -10), p + Vector2(8, -10), p]), COR_DA_SETA)
		return
	var centro := tela / 2.0
	var para := (no_ecra - centro).normalized()
	var t := INF
	if absf(para.x) > 0.001:
		t = minf(t, (dentro.size.x / 2.0) / absf(para.x))
	if absf(para.y) > 0.001:
		t = minf(t, (dentro.size.y / 2.0) / absf(para.y))
	var ponta := centro + para * t
	var lado := Vector2(-para.y, para.x)
	_seta.draw_colored_polygon(PackedVector2Array([
		ponta, ponta - para * 18.0 + lado * 10.0, ponta - para * 18.0 - lado * 10.0]), COR_DA_SETA)

# --- as falas -----------------------------------------------------------------

func _retrato_de(quem: String) -> Texture2D:
	if quem == Falas.QUEM_E_O_ANTONIO:
		return Tutorial.RETRATO_DO_ANTONIO
	if quem == Falas.QUEM_E_O_DOUTOR:
		return Doutor.retrato()
	return Tutorial.RETRATO_DO_JOGADOR

## Uma conversa de perto: cada bloco de linhas seguidas do mesmo personagem
## numa caixa, com o retrato de quem fala. O jogo para; espera ele voltar.
func _conversa(falas: Array) -> void:
	var i := 0
	while i < falas.size():
		var quem: String = falas[i][0]
		var linhas := PackedStringArray()
		while i < falas.size() and falas[i][0] == quem:
			linhas.append(falas[i][1])
			i += 1
		_caixa.calar_o_radio()
		while _caixa.ocupada():
			await get_tree().process_frame
			if _saiu(): return
		_caixa.falar(quem, linhas, _retrato_de(quem), Falas.VOZES.get(quem, ""))
		while _caixa.ocupada() or get_tree().paused:
			await get_tree().process_frame
			if _saiu(): return

## Uma fala pelo radio: entra na fila da caixa e o jogo segue.
func _radio(falas: Array) -> void:
	var i := 0
	while i < falas.size():
		var quem: String = falas[i][0]
		var linhas := PackedStringArray()
		while i < falas.size() and falas[i][0] == quem:
			linhas.append(falas[i][1])
			i += 1
		_caixa.pelo_radio(quem, linhas, _retrato_de(quem), Falas.VOZES.get(quem, ""))

## A fala que nao pode esperar a fila (o aviso de um perigo, a resposta a um
## tiro): corta o que o radio estava dizendo - menos a fala da manha, que e
## onde a historia anda; atras dela, entra na fila.
func _radio_urgente(falas: Array) -> void:
	if not _na_manha:
		_caixa.calar_o_radio()
	_radio(falas)

## A fala de radio que so toca uma vez na partida.
func _radio_uma_vez(chave: String, falas: Array, urgente := false) -> void:
	if Travessia.campanha_avisos.has(chave):
		return
	Travessia.campanha_avisos[chave] = true
	if urgente:
		_radio_urgente(falas)
	else:
		_radio(falas)

## A fala de radio que toca uma vez por dia (o "peguei" de uma missao que
## repetiu fala de novo).
func _radio_hoje(chave: String, falas: Array) -> void:
	if _hoje.has(chave):
		return
	_hoje[chave] = true
	_radio_urgente(falas)

# --- os lugares e o que a missao poe neles -----------------------------------

func _construcao(nome: String) -> Dictionary:
	for c in Mapa.mundo()["construcoes"]:
		if c.get("nome", "") == nome:
			return c
	push_warning("campanha: o mapa nao tem a construcao '%s'" % nome)
	return {}

## Os moveis de vasculho dentro de uma construcao (as pilhas do chao nao).
func _moveis_de(construcao: Dictionary) -> Array[Node2D]:
	var lista: Array[Node2D] = []
	if construcao.is_empty():
		return lista
	var area: Rect2 = (construcao["rect"] as Rect2).grow(4.0)
	for filho in _cenario.get_children():
		if filho is Area2D and "achados" in filho and not filho.is_in_group("largado") \
				and area.has_point((filho as Node2D).position):
			lista.append(filho)
	return lista

## Poe o item da missao num movel do lugar - o primeiro cujo rotulo tem um dos
## `preferidos`, senao o mais fundo (o mais longe da porta). E um vasculho
## como qualquer outro. `receber` desfaz o vazio: e assim que o item volta ao
## lugar no dia em que a missao repete.
func _por_o_item(construcao: Dictionary, item: String, preferidos: Array, rotulo_novo := "") -> Node2D:
	var moveis := _moveis_de(construcao)
	if moveis.is_empty():
		push_warning("campanha: nenhum movel em '%s' para o item '%s'" % [construcao.get("nome", "?"), item])
		return null
	var porta := Construcao.porta_de(construcao)
	var melhor: Node2D = null
	var melhor_nota := -INF
	for movel in moveis:
		var nota := movel.position.distance_to(porta) / 10000.0
		var rotulo: String = str(movel.rotulo).to_lower()
		for i in preferidos.size():
			if str(preferidos[i]) in rotulo:
				nota += float(preferidos.size() - i)
				break
		if nota > melhor_nota:
			melhor_nota = nota
			melhor = movel
	if rotulo_novo != "":
		melhor.rotulo = rotulo_novo
	melhor.receber(item)
	return melhor

## Um vasculhavel que a missao cria (a pia da igreja), ligado ao relogio e a
## mochila como os moveis do cenario.
func _criar_vasculhavel(onde: Vector2, rotulo: String, tamanho: Vector2, item: String) -> Node2D:
	var movel := CENA_DO_VASCULHAVEL.instantiate()
	movel.position = onde
	movel.rotulo = rotulo
	movel.duracao = 2.5
	movel.tamanho = tamanho
	movel.cor = Color("8f8c86")
	movel.solido = true
	movel.desenhar_caixa = false
	movel.achados = [item] as Array[String]
	_cenario.add_child(movel)
	if _relogio != null:
		movel.vasculhando.connect(_relogio.ao_vasculhar)
	movel.vasculhado.connect(_mochila.ao_vasculhar)
	return movel

## Se um corpo do tamanho de um zumbi cabe de pe em `onde`.
func _cabe(onde: Vector2) -> bool:
	var forma := RectangleShape2D.new()
	forma.size = Vector2(22.0, 30.0)
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = forma
	consulta.transform = Transform2D(0.0, onde)
	consulta.collide_with_areas = false
	consulta.collision_mask = Camadas.ANDAR
	return _jogador.get_world_2d().direct_space_state.intersect_shape(consulta, 1).is_empty()

## Um zumbi de posto: parado em `onde`, olhando para `olhando`, ate ver ou
## ouvir alguma coisa (rua/zumbi.gd, `guardar`). Os pontos de zumbi do mapa em
## volta nao povoam hoje. O `tipo` e uma chave de Zumbi.TIPOS (rua/zumbi.gd):
## os zumbis das missoes nao saem da mistura do dia, a missao escolhe cada um.
func _zumbi_de_posto(onde: Vector2, olhando: Vector2, tipo := "comum") -> Node2D:
	_cenario.ceder_pontos_perto(onde, CEDIDO_EM_VOLTA)
	var zumbi: Node2D = _cenario._criar_zumbi(onde, -1, tipo)
	zumbi.guardar(onde, olhando)
	_zumbis_de_posto.append(zumbi)
	return zumbi

func _de_posto(zumbi: Node2D) -> bool:
	return is_instance_valid(zumbi) and not zumbi.get("morto") and zumbi.de_posto()

func _por_o_antonio() -> void:
	_antonio = Antonio.new()
	_antonio.name = "Antonio"
	_antonio.position = _p(Tutorial.ONDE_ESTA_O_ANTONIO)
	# No cenario, que e onde o Y-sort junta ele com os muros e os sacos.
	_cenario.add_child(_antonio)
	_antonio.olhar_para(_p(Tutorial.CONVERSA_NO_PORTAO))

# --- a farmacia ---------------------------------------------------------------

func _montar_a_farmacia() -> void:
	_lugar = _construcao(NOME_DA_FARMACIA)
	_movel_do_item = _por_o_item(_lugar, Falas.ANTIACIDO, ["prateleira", "rem"])
	# O zumbi da avenida: sozinho no caminho, logo depois do bloqueio caido.
	var onde := _p(ZUMBI_DA_AVENIDA)
	if _cabe(onde):
		_zumbi_de_posto(onde, OLHAR_DO_ZUMBI_DA_AVENIDA)

func _seguir_a_farmacia(onde: Vector2) -> void:
	if Travessia.missao_feita:
		return
	if not Mapa.dentro_do_cerco(onde) and not _caixa.ocupada():
		_radio_uma_vez("saida", Falas.FARMACIA_SAIDA)
	if not _lugar.is_empty() and Construcao.contem(_lugar, onde):
		_radio_uma_vez("farmacia_chegada", Falas.FARMACIA_CHEGADA)
	if _mochila.tem(Falas.ANTIACIDO) and onde.distance_to(_p(Tutorial.CONVERSA_NO_PORTAO)) < PERTO:
		_entregar_o_antiacido()

## No portao do Antonio com o antiacido: a entrega, o pente e o dia ganho.
func _entregar_o_antiacido() -> void:
	if _no_roteiro:
		return
	_no_roteiro = true
	_jogador.no_roteiro = true
	_jogador.direcao_do_roteiro = Vector2.ZERO
	_jogador.olhar_para(Vector2.DOWN)
	_antonio.olhar_para(_jogador.global_position)
	await _conversa(Falas.FARMACIA_ENTREGA)
	if _saiu(): return
	_mochila.tirar(Falas.ANTIACIDO)
	Travessia.guardar_balas(Travessia.CALIBRE_DE_COMECO, BALAS_DO_PENTE)
	Som.tocar("armas/engatilhando_pistola", 1.0, 1)
	_avisar(Falas.AVISOS["pente"])
	Travessia.missao_feita = true
	_jogador.no_roteiro = false
	_no_roteiro = false

# --- o hospital ---------------------------------------------------------------

func _montar_o_hospital() -> void:
	_lugar = _construcao(NOME_DO_HOSPITAL)
	if _lugar.is_empty():
		return
	_por_o_doutor_e_a_maca(Travessia.campanha_avisos.has("cura_feita"))
	_por_os_zumbis_do_hospital()

## O doutor e a maca da esposa, na recepcao (o comodo da porta): a maca
## encostada na primeira parede ao longo da fachada, com o biombo na frente; o
## doutor um passo para ca. Nenhum ponto de zumbi do mapa povoa ali dentro.
func _por_o_doutor_e_a_maca(esposa_a_mostra: bool) -> void:
	var quartos := Construcao.quartos_de(_lugar)
	var sala: Rect2 = quartos[0] if not quartos.is_empty() else (_lugar["rect"] as Rect2)
	var fora := Construcao.normal_de(_lugar)
	var ao_longo := Construcao.eixo_da_fachada(_lugar)
	var meia_ao_longo := absf(sala.size.dot(ao_longo)) / 2.0
	var meio_fundo := absf(sala.size.dot(fora.abs())) / 2.0
	var maca := sala.get_center() - ao_longo * (meia_ao_longo - MACA_DA_PAREDE) \
		- fora * (meio_fundo * MACA_PARA_O_FUNDO)
	var doutor := maca + ao_longo * DOUTOR_DA_MACA.y + fora * DOUTOR_DA_MACA.x
	_cenario.ceder_pontos_perto(doutor, 900.0)

	_maca = Vassilia.new()
	_maca.name = "MacaDaVassilia"
	_maca.position = maca
	_cenario.add_child(_maca)
	_maca.com_biombo(not esposa_a_mostra)

	_doutor = Doutor.new()
	_doutor.name = "Doutor"
	_doutor.position = doutor
	_cenario.add_child(_doutor)
	_doutor.olhar_para(Construcao.porta_de(_lugar))

## Os zumbis de posto do hospital: dois na porta, colados na fachada e olhando
## para fora (passar entre eles e a parede so agachado, sem barulho), e outros
## atras dos carros mais perto, olhando para quem vem de casa - agachado atras
## do carro, eles nao veem.
func _por_os_zumbis_do_hospital() -> void:
	var porta := Construcao.porta_de(_lugar)
	var fora := Construcao.normal_de(_lugar)
	var ao_longo := Construcao.eixo_da_fachada(_lugar)
	# No dia do hospital a porta tem dois comuns; no da entrega ela sobe de
	# nivel (30/11/2026): um parrudo e um vigia. Continuam olhando para fora,
	# entao o caminho rente a parede continua valendo - o que muda e chegar ate
	# a parede, com o cone do vigia mais comprido e mais aberto.
	var tipos: Array = GUARDAS_DA_ENTREGA if _missao == "entrega" else GUARDAS_DO_HOSPITAL
	var qual := 0
	for lado in [-1.0, 1.0]:
		var onde: Vector2 = porta + fora * GUARDA_DA_FACHADA + ao_longo * (GUARDA_DO_VAO * lado)
		if _cabe(onde):
			_guardas.append(_zumbi_de_posto(onde, fora, tipos[qual % tipos.size()]))
		qual += 1
	var casa := Mapa.onde_o_jogador_nasce()
	var carros: Array = []
	for movel in Mapa.mundo()["moveis_de_rua"]:
		var pos: Vector2 = movel["pos"]
		if pos.distance_to(porta) < ESTACIONAMENTO and pos.distance_to(porta) > 300.0:
			carros.append(movel)
	carros.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return (a["pos"] as Vector2).distance_to(porta) < (b["pos"] as Vector2).distance_to(porta))
	var postos := 0
	for carro in carros:
		if postos >= ZUMBIS_DOS_CARROS:
			break
		var pos: Vector2 = carro["pos"]
		var tamanho: Vector2 = carro["tamanho"]
		# Do lado do carro que fica longe de casa: o carro entre ele e quem vem.
		var para_longe := (pos - casa).normalized()
		var candidatos: Array[Vector2] = [
			pos + Vector2(signf(para_longe.x) * (tamanho.x / 2.0 + 34.0), 0.0),
			pos + Vector2(0.0, signf(para_longe.y) * (tamanho.y / 2.0 + 38.0)),
		]
		if absf(para_longe.y) > absf(para_longe.x):
			candidatos.reverse()
		for onde in candidatos:
			if _cabe(onde):
				_zumbi_de_posto(onde, (casa - onde).normalized())
				postos += 1
				break

func _seguir_o_hospital(onde: Vector2) -> void:
	if _lugar.is_empty():
		return
	var porta := Construcao.porta_de(_lugar)
	if not Travessia.missao_feita:
		if onde.distance_to(porta) < CHEGANDO:
			_radio_uma_vez("hospital_estacionamento", Falas.HOSPITAL_ESTACIONAMENTO, true)
		if is_instance_valid(_doutor) and onde.distance_to(_doutor.global_position) < PERTO_DO_DOUTOR:
			_conhecer_o_doutor()
	elif not Construcao.contem(_lugar, onde):
		_radio_uma_vez("hospital_saindo", Falas.HOSPITAL_SAINDO)

## A primeira conversa com o doutor: a receita, a esposa atras do biombo, a
## vida cheia e o doutor no radio. Fecha a missao.
func _conhecer_o_doutor() -> void:
	if _no_roteiro:
		return
	_no_roteiro = true
	_jogador.no_roteiro = true
	_jogador.direcao_do_roteiro = Vector2.ZERO
	_jogador.olhar_para(_doutor.global_position - _jogador.global_position)
	_doutor.olhar_para(_jogador.global_position)
	await _conversa(Falas.HOSPITAL_DOUTOR)
	if _saiu(): return
	_jogador.vida = Jogador.VIDA_CHEIA
	_jogador.queue_redraw()
	_avisar(Falas.AVISOS["curado"])
	_avisar(Falas.AVISOS["canal"])
	Travessia.missao_feita = true
	_jogador.no_roteiro = false
	_no_roteiro = false

# --- a igreja -----------------------------------------------------------------

## A igreja cheia: as fileiras de zumbis de posto virados para o altar (o
## fundo, a parede oposta a porta), um banco na frente de cada fileira, e a
## pia batismal no canto do fundo, no fim do corredor lateral.
func _montar_a_igreja() -> void:
	_lugar = _construcao(NOME_DA_IGREJA)
	if _lugar.is_empty():
		return
	var rect: Rect2 = _lugar["rect"]
	var porta: String = _lugar["porta"]
	var frente := Construcao.frente_de(_lugar)
	var fundo := Construcao.profundidade_de(_lugar)
	var parede := Construcao.PAREDE
	var para_o_altar := -Construcao.normal_de(_lugar)
	# Os zumbis soltos do mapa, o da porta e os de dentro, cedem a vez: la
	# dentro so ficam as fileiras.
	_cenario.ceder_pontos_perto(Construcao.porta_de(_lugar), CEDIDO_EM_VOLTA)
	_cenario.ceder_pontos_perto(rect.get_center(), maxf(rect.size.x, rect.size.y) * 0.6)

	# A pia, no canto do fundo do lado do corredor - se couber; senao a agua
	# benta vai para o movel mais fundo da igreja.
	var pia := Construcao._ao_mundo(rect, porta, Vector2(parede + 34.0, parede + 46.0))
	if _cabe(pia):
		_movel_do_item = _criar_vasculhavel(pia, "Pia batismal", Vector2(36.0, 36.0), Falas.AGUA_BENTA)
		# O desenho por baixo do que o vasculhavel escreve (a barra, o aviso).
		var desenho := Node2D.new()
		desenho.show_behind_parent = true
		desenho.draw.connect(_desenhar_a_pia.bind(desenho))
		_movel_do_item.add_child(desenho)
	else:
		_movel_do_item = _por_o_item(_lugar, Falas.AGUA_BENTA, ["caixa"], "Pia batismal")

	# As fileiras, do fundo para a porta, e as colunas, de corredor a corredor.
	var banco_de := parede + CORREDOR_DA_IGREJA
	var banco_ate := frente - parede - CORREDOR_DA_IGREJA
	var coluna_de := banco_de + BANCO_ALEM
	var coluna_ate := banco_ate - BANCO_ALEM
	var navegacao := get_tree().get_first_node_in_group("navegacao")
	for f in FILEIRAS_DA_IGREJA:
		var y := fundo - parede - DA_PORTA_A_FILEIRA - ENTRE_FILEIRAS * float(f)
		if y < parede + 420.0:
			break
		var banco := Construcao._rect_mundo(rect, porta,
			Vector2(banco_de, y - BANCO_A_FRENTE - ESPESSURA_DO_BANCO / 2.0),
			Vector2(banco_ate - banco_de, ESPESSURA_DO_BANCO))
		_por_um_banco(banco)
		if navegacao != null and navegacao.has_method("acrescentar_obstaculo"):
			navegacao.acrescentar_obstaculo(banco)
		for c in COLUNAS_DA_IGREJA:
			var x := lerpf(coluna_de, coluna_ate, float(c) / float(maxi(1, COLUNAS_DA_IGREJA - 1)))
			var onde := Construcao._ao_mundo(rect, porta, Vector2(x, y))
			if _cabe(onde):
				# Os fieis sao podres (30/11/2026): velhos, lentos e de vista
				# curta - doze deles, e o que aperta e a quantidade.
				var zumbi: Node2D = _cenario._criar_zumbi(onde, -1, TIPO_DOS_FIEIS)
				zumbi.guardar(onde, para_o_altar)
				_zumbis_de_posto.append(zumbi)

## Um banco da igreja: cobertura baixa (rua/camadas.gd) - agachado atras dele
## o zumbi nao ve; de pe, ve por cima -, solido para quem anda, e o desenho.
func _por_um_banco(area: Rect2) -> void:
	_bancos.append(area)
	var corpo := StaticBody2D.new()
	corpo.collision_layer = Camadas.COBERTURA_BAIXA
	corpo.collision_mask = 0
	corpo.position = area.get_center()
	var forma := CollisionShape2D.new()
	var retangulo := RectangleShape2D.new()
	retangulo.size = area.size
	forma.shape = retangulo
	corpo.add_child(forma)
	var meio := area.size / 2.0
	corpo.draw.connect(func() -> void:
		# O assento e, na vista inclinada, o encosto subindo atras dele.
		var alto := area.size.x >= area.size.y
		corpo.draw_rect(Rect2(-meio, area.size), COR_DO_BANCO)
		if alto:
			corpo.draw_rect(Rect2(-meio.x, -meio.y - 10.0, area.size.x, 10.0), COR_DO_ENCOSTO)
		else:
			corpo.draw_rect(Rect2(-meio.x, -meio.y, 6.0, area.size.y), COR_DO_ENCOSTO)
		corpo.draw_rect(Rect2(-meio, area.size), Color(0.07, 0.06, 0.05, 0.7), false, 1.0))
	_cenario.add_child(corpo)

## A pia batismal: o pe de pedra e a agua, por cima da pegada do vasculhavel.
func _desenhar_a_pia(no: Node2D) -> void:
	no.draw_rect(Rect2(-7.0, -2.0, 14.0, 18.0), Color("6f6c66"))
	no.draw_circle(Vector2(0.0, -6.0), 17.0, Color("9a968e"))
	no.draw_circle(Vector2(0.0, -6.0), 13.0, Color("5f8fa8"))
	no.draw_arc(Vector2(0.0, -6.0), 17.0, 0.0, TAU, 24, Color(0.07, 0.06, 0.05, 0.8), 1.0)

func _seguir_a_igreja(onde: Vector2) -> void:
	if _lugar.is_empty() or _mochila.tem(Falas.AGUA_BENTA):
		return
	if onde.distance_to(Construcao.porta_de(_lugar)) < CHEGANDO * 0.5:
		_radio_uma_vez("agua_benta_porta", Falas.AGUA_BENTA_PORTA, true)

# --- o bar do Ze --------------------------------------------------------------

## O bar: garrafa em tres moveis, e o Ze de posto no fundo, olhando para a
## porta, com a cachaca no inventario. O item nao esta em movel nenhum: sai do
## corpo dele (rua/zumbi.gd: o corpo e um vasculhavel com o `inventario`).
func _montar_o_bar() -> void:
	_lugar = _construcao(NOME_DO_BAR)
	if _lugar.is_empty():
		return
	var garrafas := 0
	for movel in _moveis_de(_lugar):
		movel.vasculhado.connect(_ao_vasculhar_o_bar)
		if garrafas < GARRAFAS_DO_BAR:
			if not "garrafa" in movel.achados:
				movel.receber("garrafa")
			garrafas += 1
	var rect: Rect2 = _lugar["rect"]
	var onde := Construcao._ao_mundo(rect, _lugar["porta"], Vector2(
		Construcao.frente_de(_lugar) * 0.5, Construcao.profundidade_de(_lugar) * ZE_DO_FUNDO))
	_cenario.ceder_pontos_perto(Construcao.porta_de(_lugar), CEDIDO_EM_VOLTA)
	if not _cabe(onde):
		onde = rect.get_center()
	# O Ze e um parrudo (30/11/2026): treze tiros de 9mm, ou quatro da Doze de
	# perto - e por isso que o Antonio da a Doze nesta manha ("hoje voce vai
	# precisar de mais que a 9mm").
	_ze = _zumbi_de_posto(onde, Construcao.normal_de(_lugar), TIPO_DO_ZE)
	_ze.inventario.append(Falas.CACHACA)
	_ze.vestir(Falas.NOME_DO_ZE)
	_ze.morreu.connect(_ao_morrer_o_ze)

func _ao_vasculhar_o_bar(_rotulo: String, _achados: Array[String]) -> void:
	_revelar_o_ze()

func _ao_morrer_o_ze() -> void:
	# Morto antes de o radio contar quem ele era: o objetivo vai direto ao corpo.
	Travessia.campanha_avisos["ze"] = true

## A virada: a cachaca nao esta no bar, esta com o Ze.
func _revelar_o_ze() -> void:
	if Travessia.campanha_avisos.has("ze") or _mochila.tem(Falas.CACHACA):
		return
	Travessia.campanha_avisos["ze"] = true
	_radio_urgente(Falas.CACHACA_E_O_ZE)

func _seguir_o_bar(onde: Vector2) -> void:
	if _lugar.is_empty() or _mochila.tem(Falas.CACHACA):
		return
	if Construcao.contem(_lugar, onde):
		_radio_uma_vez("cachaca_chegada", Falas.CACHACA_CHEGADA)
	if is_instance_valid(_ze) and not _ze.get("morto"):
		if onde.distance_to(_ze.global_position) < PERTO_DO_ZE or not _ze.de_posto():
			_revelar_o_ze()

# --- a banca de melancia ------------------------------------------------------

func _montar_a_banca() -> void:
	_lugar = _construcao(NOME_DA_BANCA)
	_movel_do_item = _por_o_item(_lugar, Falas.MELANCIA, ["caixa"], "Caixa fechada de melancias")

## Chegando a banca, o radio diz por que nao serve nenhuma das melancias que
## estao a vista (01/12/2026): a inteira esta na caixa fechada, la dentro.
func _seguir_a_banca(onde: Vector2) -> void:
	if _lugar.is_empty() or _mochila.tem(Falas.MELANCIA) or _largados.has(Falas.MELANCIA):
		return
	if Construcao.contem(_lugar, onde) or onde.distance_to(Construcao.porta_de(_lugar)) < CHEGANDO * 0.5:
		_radio_uma_vez("melancia_chegada", Falas.MELANCIA_CHEGADA)

# --- a entrega ----------------------------------------------------------------

## O ultimo dia: os tres ingredientes saem de casa na mochila (a melancia
## amarrada nas costas: hoje ela nao pesa), o hospital esta como no dia do
## doutor, e a esposa continua atras do biombo ate a cena.
func _montar_a_entrega() -> void:
	_montar_o_hospital()
	if Travessia.campanha_avisos.has("cura_feita"):
		return
	var pos := false
	for ingrediente in Travessia.ingredientes:
		if not _mochila.tem(ingrediente):
			_mochila.guardar(ingrediente)
			pos = true
	if pos:
		_avisar(Falas.AVISOS["ingredientes"])

func _tem_os_tres() -> bool:
	for ingrediente in Travessia.INGREDIENTES:
		if not _mochila.tem(ingrediente):
			return false
	return true

func _seguir_a_entrega(onde: Vector2) -> void:
	if _lugar.is_empty() or not is_instance_valid(_doutor):
		return
	var feita: bool = Travessia.campanha_avisos.has("cura_feita")
	if not _mochila.tem(Travessia.CURA) and not feita \
			and onde.distance_to(Construcao.porta_de(_lugar)) < CHEGANDO:
		_radio_uma_vez("hospital_estacionamento", Falas.HOSPITAL_ESTACIONAMENTO, true)
	if onde.distance_to(_doutor.global_position) < PERTO_DO_DOUTOR:
		if not feita and _tem_os_tres():
			_a_entrega()
		elif feita and not _mochila.tem(Travessia.CURA) and not _largados.has(Travessia.CURA):
			_outra_dose()
	elif _mochila.tem(Travessia.CURA) and not Construcao.contem(_lugar, onde):
		_radio_hoje("entrega_saindo", Falas.ENTREGA_SAINDO)

## A cena da entrega: o doutor prepara a cura, leva o Fabiano ate a maca, o
## biombo sai e a esposa e uma vassoura de peruca. Dai a cura vai para a
## mochila e os ingredientes ficam com ele.
func _a_entrega() -> void:
	if _no_roteiro:
		return
	_no_roteiro = true
	_jogador.no_roteiro = true
	_jogador.direcao_do_roteiro = Vector2.ZERO
	_jogador.olhar_para(_doutor.global_position - _jogador.global_position)
	_doutor.olhar_para(_jogador.global_position)
	await _conversa(Falas.ENTREGA_PREPARO)
	if _saiu(): return

	# Os dois vao ate a maca, com as tarjas e a camera nos tres.
	var camera := _jogador.get_node("Camera") as Camera2D
	_cena(true)
	_no_quadro = [_jogador, _doutor, _maca.global_position]
	var ao_lado: Vector2 = _maca.global_position + _maca.AO_LADO
	_doutor.ir_ate(_maca.global_position + _maca.DO_DOUTOR, 1.0)
	await _andar_ate(ao_lado, Jogador.VELOCIDADE, 4.0)
	if _saiu(): return
	_jogador.olhar_para(_maca.global_position - _jogador.global_position)
	_doutor.olhar_para(_maca.global_position)
	await get_tree().create_timer(0.5).timeout
	if _saiu(): return
	await _maca.tirar_o_biombo()
	if _saiu(): return
	await get_tree().create_timer(0.9).timeout
	if _saiu(): return
	await _conversa(Falas.ENTREGA_REVELACAO)
	if _saiu(): return

	for ingrediente in Travessia.INGREDIENTES:
		_mochila.tirar(ingrediente)
	Travessia.ingredientes.clear()
	Travessia.campanha_avisos["cura_feita"] = true
	_mochila.guardar(Travessia.CURA)
	_avisar(Falas.AVISOS["cura"])

	_cena(false)
	_no_quadro.clear()
	create_tween().tween_property(camera, "offset", Vector2.ZERO, 0.5)
	_jogador.no_roteiro = false
	_no_roteiro = false

## A cura se perdeu num dia que deu errado: o doutor tinha feito de sobra.
func _outra_dose() -> void:
	if _no_roteiro:
		return
	_no_roteiro = true
	_jogador.no_roteiro = true
	_jogador.direcao_do_roteiro = Vector2.ZERO
	_jogador.olhar_para(_doutor.global_position - _jogador.global_position)
	_doutor.olhar_para(_jogador.global_position)
	await _conversa(Falas.ENTREGA_DE_NOVO)
	if _saiu(): return
	_mochila.guardar(Travessia.CURA)
	_avisar(Falas.AVISOS["cura"])
	_jogador.no_roteiro = false
	_no_roteiro = false

# --- o roteiro: andar e enquadrar ---------------------------------------------

## Anda sob roteiro ate um ponto (mundo), ou ate desistir.
func _andar_ate(alvo: Vector2, velocidade: float, limite := 10.0) -> void:
	_jogador.velocidade_do_roteiro = velocidade
	var tempo := 0.0
	while _jogador.global_position.distance_to(alvo) > 4.0 and tempo < limite:
		_jogador.direcao_do_roteiro = (alvo - _jogador.global_position).normalized()
		await get_tree().physics_frame
		if _saiu(): return
		tempo += get_physics_process_delta_time()
	_jogador.direcao_do_roteiro = Vector2.ZERO

## A camera da cena vai, devagar, para o meio do que esta em `_no_quadro`.
func _enquadrar(delta: float) -> void:
	if _no_quadro.is_empty():
		return
	var soma := Vector2.ZERO
	var quantos := 0
	for coisa in _no_quadro:
		if coisa is Vector2:
			soma += coisa
			quantos += 1
		elif is_instance_valid(coisa):
			soma += (coisa as Node2D).global_position
			quantos += 1
	if quantos == 0:
		return
	var camera := _jogador.get_node("Camera") as Camera2D
	var alvo := soma / quantos - _jogador.global_position + Vector2(0.0, DESCE_NA_CONVERSA)
	camera.offset = camera.offset.lerp(alvo, minf(1.0, delta * RAPIDEZ_DO_QUADRO))
