extends Node
## Ferramenta. **Rode esta cena (F6) depois de mexer na mochila, no que sai
## dos moveis ou no que atravessa o dia.**
##
## Confere seis coisas:
##
##  1. vasculhar manda **o item de missao para a mochila, as balas para o cinto
##     e a pedra e a garrafa para a mao** - e o mapa, sozinho, nao tem item de
##     missao nenhum: quem o poe no movel e a campanha (`movel.receber`), e o
##     movel que o guarda tem a marca;
##  2. **so entra em casa o que passou pela porta de casa** - o ingrediente que
##     passou vai para a bancada (`Travessia.ingredientes`) e fecha a missao do
##     dia se for o dela, a cura liga `tem_a_cura`; amanhecer na rua deixa tudo
##     na calcada (`Travessia.ficou_na_rua`), a casa mostra o prejuizo, e as
##     balas ficam no cinto;
##  3. **o mundo esvazia e nao repoe**: movel vasculhado ontem nasce vazio hoje,
##     e so ele - mas o item da missao cabe nele de novo;
##  4. quanto o mapa inteiro rende - leitura de escopo;
##  5. a HUD mostra a Beretta, o que a mochila carrega e quanto da cura esta em
##     casa;
##  6. **a tela da mochila**: o que sai dela cai no chao e o chao devolve.
##
## O item 2 e o que precisa de conferencia de verdade: a regra vive numa
## ligacao indireta (a mochila escuta o `chegou_em_casa` do Travessia e le o
## `fim_do_dia` para decidir), e quebra sem dar erro em tela.
##
## Ate 30/09/2026 havia mais duas (a mochila enche em 12 vagas; o que nao coube
## fica no movel e da para voltar): sairam junto com o loot generico e a
## capacidade. Ate 30/11/2026 o que a mochila carregava eram os seis
## documentos da cura, que nasciam em seis moveis do mapa; sairam do jogo
## ("mata esse esquema de documentos"), e os cheques deles viraram os dos itens
## das missoes da campanha.

const Construcao := preload("res://rua/construcao.gd")
const Mochila := preload("res://rua/mochila.gd")
const TelaDaMochila := preload("res://rua/tela_da_mochila.gd")
const CENA_DA_RUA := preload("res://rua/rua.tscn")
const CENA_DA_HUD := preload("res://rua/hud.tscn")
const CENA_DA_CASA := preload("res://casa/casa.tscn")

## Os itens de missao que a ferramenta usa: o ingrediente da missao
## "agua_benta", outro ingrediente, o que nao e ingrediente e a cura.
const AGUA_BENTA := "água benta"
const MELANCIA := "melancia"
const ANTIACIDO := "antiácido"

var _falhas := 0
var _rodou := false

## O estado do autoload no comeco, para devolver no fim: ele sobrevive a troca
## de cena, e teste nao deve deixar sujeira.
var _dia_no_comeco := 0

## No _process, e nao no _ready: a conferencia 2 chama a Travessia de verdade,
## que pede troca de cena, e pedir isso durante o _ready da propria cena e
## ilegal.
func _process(_delta: float) -> void:
	if _rodou:
		return
	_rodou = true
	_dia_no_comeco = Travessia.dia

	_vasculhar_rende_item_balas_e_garrafa()
	_so_entra_o_que_passou_pela_porta()
	_o_mundo_nao_repoe()
	_quanto_o_mapa_rende()
	_a_hud()
	_a_tela_da_mochila()

	_limpar_o_autoload()
	Travessia.dia = _dia_no_comeco
	print("\n%s" % ("SEM PROBLEMAS" if _falhas == 0 else "%d PROBLEMA(S)" % _falhas))
	get_tree().quit(0 if _falhas == 0 else 1)

func _erro(texto: String) -> void:
	_falhas += 1
	print("  FALHA: " + texto)

func _limpar_o_autoload() -> void:
	Travessia.arma = Travessia.ARMA_DE_COMECO
	Travessia.armas.clear()
	Travessia.armas.append(Travessia.ARMA_DE_COMECO)
	Travessia.balas = Travessia.balas_de_comeco()
	Travessia.arremessaveis = { "pedra": 0, "garrafa": 0 }
	Travessia.campanha = ""
	Travessia.missao_feita = false
	Travessia.campanha_avisos.clear()
	Travessia.ingredientes.clear()
	Travessia.tem_a_cura = false
	Travessia.chegou_hoje.clear()
	Travessia.ficou_na_rua.clear()
	Travessia.moveis_vazios.clear()
	Travessia.fim_do_dia = Travessia.FimDoDia.PELA_PORTA

## A rua de pe, com relogio e zumbis parados: aqui nao se mede tempo.
func _uma_rua() -> Node:
	var rua := CENA_DA_RUA.instantiate()
	add_child(rua)
	var relogio := rua.get_node("Relogio")
	relogio.encerra_o_dia = false
	relogio.set_process(false)
	return rua

func _moveis_de(rua: Node) -> Array[Node]:
	var moveis: Array[Node] = []
	for filho in rua.get_node("Cenario").get_children():
		if filho is Area2D and "achados" in filho:
			moveis.append(filho)
	return moveis

func _caixinhas_em(movel: Node) -> int:
	var n := 0
	for achado in movel.achados:
		if Construcao.e_municao(achado):
			n += 1
	return n

func _quantos_de(movel: Node, o_que: String) -> int:
	var n := 0
	for achado in movel.achados:
		if achado == o_que:
			n += 1
	return n

## O primeiro movel do mapa com caixinha de bala e garrafa ao mesmo tempo - e,
## se nenhum tiver as duas, o primeiro com caixinha.
func _um_movel_com_balas(rua: Node) -> Node:
	var so_balas: Node = null
	for movel in _moveis_de(rua):
		if _caixinhas_em(movel) == 0:
			continue
		if _quantos_de(movel, "garrafa") > 0:
			return movel
		if so_balas == null:
			so_balas = movel
	return so_balas

## Poe o item no movel e vasculha ate o fim, que e o caminho do jogo: a
## campanha poe (`receber`), o vasculho emite `vasculhado`, a mochila guarda.
func _vasculhar_com(movel: Node, item: String) -> void:
	movel.receber(item)
	movel._esvaziar()

## Acaba o dia de verdade, pela Travessia. A ferramenta sai de "cena atual"
## pelo tempo da chamada: a troca de cena arranca a cena atual da arvore na
## hora, e levaria a ferramenta embora.
func _acabar_o_dia(motivo: int) -> void:
	var cena_atual := get_tree().current_scene
	get_tree().current_scene = null
	Travessia.entrar_em_casa(motivo)
	get_tree().current_scene = cena_atual

# --- 1. vasculhar rende item, balas e garrafa --------------------------------

func _vasculhar_rende_item_balas_e_garrafa() -> void:
	print("\n1. vasculhar rende o item de missao, balas e garrafa")
	_limpar_o_autoload()
	var rua := _uma_rua()
	var mochila := rua.get_node("Mochila") as Mochila

	# O mapa, sozinho, nao tem item de missao: sem campanha (esta ferramenta nao
	# a roda) tudo o que sai dos moveis e bala, garrafa ou pedra.
	var de_nascenca := {}
	for outro in _moveis_de(rua):
		for achado in outro.achados:
			if Construcao.e_item_de_missao(achado):
				de_nascenca[achado] = true
		if outro.guarda_item_de_missao():
			_erro("%s nasceu com a marca de item de missao" % outro.rotulo)
			break
	if not de_nascenca.is_empty():
		_erro("o mapa nasceu com item que nao e bala, garrafa nem pedra: %s" % ", ".join(de_nascenca.keys()))

	var movel := _um_movel_com_balas(rua)
	if movel == null:
		_erro("nenhum movel do mapa tem balas")
		rua.free()
		return
	if movel.get_signal_connection_list("vasculhado").is_empty():
		_erro("o sinal `vasculhado` do movel nao esta ligado em nada - o cenario nao achou a mochila")
		rua.free()
		return

	# A campanha poe o item no movel: a marca acende, e o vasculho separa as
	# tres coisas.
	var caixinhas := _caixinhas_em(movel)
	var garrafas := _quantos_de(movel, "garrafa")
	var balas_antes := Travessia.total_de_balas()
	movel.receber(AGUA_BENTA)
	if not movel.guarda_item_de_missao():
		_erro("o movel recebeu o item da missao e nao acendeu a marca")
	movel._esvaziar()

	if mochila.tudo() != [AGUA_BENTA]:
		_erro("o movel tinha a %s e a mochila ficou com %s" % [AGUA_BENTA, mochila.tudo()])
	elif Travessia.total_de_balas() != balas_antes + caixinhas * Construcao.MUNICAO_POR_ACHADO:
		_erro("o movel tinha %d caixinha(s) e o cinto foi de %d para %d balas"
			% [caixinhas, balas_antes, Travessia.total_de_balas()])
	elif int(Travessia.arremessaveis["garrafa"]) != garrafas:
		_erro("o movel tinha %d garrafa(s) e a mao ficou com %d"
			% [garrafas, int(Travessia.arremessaveis["garrafa"])])
	elif movel.guarda_item_de_missao():
		_erro("o movel vasculhado continuou com a marca de item de missao")
	else:
		print("  %s: a %s para a mochila, %d caixinha(s) para o cinto, %d garrafa(s) para a mao"
			% [movel.rotulo, AGUA_BENTA, caixinhas, garrafas])

	# O mapa inteiro: so o item de missao entra na mochila, e todo movel
	# esvazia.
	for outro in _moveis_de(rua):
		if not outro._vazio:
			outro._esvaziar()
	var cheios := 0
	for outro in _moveis_de(rua):
		if not outro._vazio or not outro.achados.is_empty():
			cheios += 1
	if cheios > 0:
		_erro("%d moveis ficaram com coisa dentro depois de vasculhados" % cheios)
	if mochila.tudo() != [AGUA_BENTA]:
		_erro("vasculhando o mapa inteiro a mochila ficou com %s, e so a %s e item de missao"
			% [mochila.tudo(), AGUA_BENTA])
	else:
		print("  o mapa inteiro deixou so a %s na mochila, %d balas no cinto (%s) e %d garrafa(s) e %d pedra(s) na mao"
			% [AGUA_BENTA, Travessia.total_de_balas(), Travessia.balas,
				int(Travessia.arremessaveis["garrafa"]), int(Travessia.arremessaveis["pedra"])])

	# O que alguem entrega na mao e o que se entrega a alguem, sem vasculho.
	mochila.guardar(ANTIACIDO)
	if not mochila.tem(ANTIACIDO) or mochila.quantos() != 2:
		_erro("guardar() nao pos o %s na mochila: %s" % [ANTIACIDO, mochila.tudo()])
	elif not mochila.tirar(ANTIACIDO) or mochila.tem(ANTIACIDO):
		_erro("tirar() nao tirou o %s da mochila: %s" % [ANTIACIDO, mochila.tudo()])
	elif mochila.tirar(ANTIACIDO):
		_erro("tirar() disse que tirou o que ja nao estava la")
	elif not get_tree().get_nodes_in_group("largado").is_empty():
		_erro("tirar() deixou o item no chao - isso e o largar()")
	else:
		print("  guardar() poe e tirar() entrega, sem pilha no chao")
	rua.free()

# --- 2. so entra o que passou pela porta ------------------------------------

func _so_entra_o_que_passou_pela_porta() -> void:
	print("\n2. so entra o que passou pela porta")
	for caso in [
		Travessia.FimDoDia.PELA_PORTA,
		Travessia.FimDoDia.AMANHECEU_NA_RUA,
		Travessia.FimDoDia.SEM_VIDA,
	]:
		_um_fim_de_dia(caso)
	_o_ingrediente_de_outro_dia()
	_a_cura_pela_porta()
	_no_dia_da_entrega_os_ingredientes_ficam_em_casa()

## A missao do dia e a agua benta, e ela esta na mochila com o antiacido (que
## nao e ingrediente): o dia acaba de cada um dos tres jeitos.
func _um_fim_de_dia(motivo: int) -> void:
	_limpar_o_autoload()
	Travessia.campanha = "agua_benta"
	var rua := _uma_rua()
	var mochila := rua.get_node("Mochila") as Mochila
	var moveis := _moveis_de(rua)
	if moveis.size() < 2:
		_erro("achei so %d moveis na rua" % moveis.size())
		rua.free()
		return
	_vasculhar_com(moveis[0], AGUA_BENTA)
	_vasculhar_com(moveis[1], ANTIACIDO)

	var balas := Travessia.total_de_balas()
	if mochila.tudo() != [AGUA_BENTA, ANTIACIDO]:
		_erro("o teste comecou com %s na mochila, esperado a %s e o %s" % [mochila.tudo(), AGUA_BENTA, ANTIACIDO])
		rua.free()
		return

	_acabar_o_dia(motivo)

	var nome: String = ["pela porta", "amanheceu na rua", "sem vida"][motivo]
	if motivo == Travessia.FimDoDia.PELA_PORTA:
		if Travessia.ingredientes != [AGUA_BENTA]:
			_erro("voltando %s, a bancada ficou com %s, esperado so a %s"
				% [nome, Travessia.ingredientes, AGUA_BENTA])
		elif not Travessia.missao_feita:
			_erro("voltando %s com o ingrediente do dia, a missao nao fechou" % nome)
		elif Travessia.chegou_hoje != [AGUA_BENTA]:
			_erro("voltando %s, o que chegou hoje e %s, esperado so a %s (o %s nao serve de nada em casa)"
				% [nome, Travessia.chegou_hoje, AGUA_BENTA, ANTIACIDO])
		elif not Travessia.ficou_na_rua.is_empty():
			_erro("voltando %s, ficou na rua: %s" % [nome, Travessia.ficou_na_rua])
		elif Travessia.tem_a_cura:
			_erro("voltando %s com um ingrediente, a cura ficou pronta" % nome)
		else:
			print("  %-18s a %s foi para a bancada e fechou a missao do dia" % [nome, AGUA_BENTA])
	else:
		if not Travessia.ingredientes.is_empty():
			_erro("acabando %s, %s entrou em casa mesmo assim" % [nome, Travessia.ingredientes])
		elif Travessia.missao_feita:
			_erro("acabando %s, a missao do dia fechou mesmo assim" % nome)
		elif Travessia.ficou_na_rua != [AGUA_BENTA, ANTIACIDO]:
			_erro("acabando %s, o que ficou na rua e %s, esperado a %s e o %s"
				% [nome, Travessia.ficou_na_rua, AGUA_BENTA, ANTIACIDO])
		elif not Travessia.chegou_hoje.is_empty():
			_erro("acabando %s, chegou em casa: %s" % [nome, Travessia.chegou_hoje])
		elif Travessia.total_de_balas() != balas:
			_erro("acabando %s, as balas foram de %d para %d - balas nao se perdem"
				% [nome, balas, Travessia.total_de_balas()])
		else:
			print("  %-18s deixou a %s e o %s na rua, a missao nao fechou, e ficou com as %d balas"
				% [nome, AGUA_BENTA, ANTIACIDO, balas])
		_a_casa_mostra_o_prejuizo()

	rua.free()

## A casa e de outra frente: aqui so se confere que ela diz que algo ficou na
## rua e o que foi.
func _a_casa_mostra_o_prejuizo() -> void:
	var casa := CENA_DA_CASA.instantiate()
	add_child(casa)
	var texto: String = casa.o_que_voltou()
	if not texto.contains("Ficou na rua"):
		_erro("a casa nao mostrou o prejuizo: \"%s\"" % texto)
	elif not texto.contains(AGUA_BENTA):
		_erro("a casa nao disse que a %s ficou na rua: \"%s\"" % [AGUA_BENTA, texto])
	casa.free()

## O ingrediente que nao e o da missao de hoje vai para a bancada, mas nao
## fecha a missao.
func _o_ingrediente_de_outro_dia() -> void:
	_limpar_o_autoload()
	Travessia.campanha = "cachaca"
	var rua := _uma_rua()
	_vasculhar_com(_moveis_de(rua)[0], AGUA_BENTA)
	_acabar_o_dia(Travessia.FimDoDia.PELA_PORTA)
	if Travessia.ingredientes != [AGUA_BENTA]:
		_erro("a %s trazida no dia da cachaca nao foi para a bancada: %s" % [AGUA_BENTA, Travessia.ingredientes])
	elif Travessia.missao_feita:
		_erro("a %s fechou a missao da cachaca" % AGUA_BENTA)
	else:
		print("  o ingrediente de outro dia vai para a bancada e nao fecha a missao de hoje")
	rua.free()

## A cura: so a que passou pela porta liga `tem_a_cura` e fecha a "entrega".
func _a_cura_pela_porta() -> void:
	for motivo in [Travessia.FimDoDia.AMANHECEU_NA_RUA, Travessia.FimDoDia.PELA_PORTA]:
		_limpar_o_autoload()
		Travessia.campanha = "entrega"
		var rua := _uma_rua()
		var mochila := rua.get_node("Mochila") as Mochila
		mochila.guardar(Travessia.CURA)
		_acabar_o_dia(motivo)
		if motivo == Travessia.FimDoDia.PELA_PORTA:
			if not Travessia.tem_a_cura or not Travessia.a_cura_esta_pronta():
				_erro("a cura passou pela porta e a casa nao tem a cura")
			elif not Travessia.missao_feita:
				_erro("a cura passou pela porta e a entrega nao fechou")
			else:
				print("  a cura pela porta: a casa tem a cura, e a entrega fechou")
		else:
			if Travessia.tem_a_cura:
				_erro("a cura ficou na rua e a casa tem a cura mesmo assim")
			elif Travessia.ficou_na_rua != [Travessia.CURA]:
				_erro("a cura ficou na rua e o Travessia anotou %s" % [Travessia.ficou_na_rua])
			else:
				print("  a cura que ficou na rua nao e cura em casa")
		rua.free()

## No dia da entrega os tres saem de casa na mochila - e continuam na bancada
## ate o doutor receber: cair no caminho nao perde ingrediente nenhum de vez.
func _no_dia_da_entrega_os_ingredientes_ficam_em_casa() -> void:
	_limpar_o_autoload()
	Travessia.campanha = "entrega"
	for ingrediente in Travessia.INGREDIENTES:
		Travessia.ingredientes.append(ingrediente)
	var rua := _uma_rua()
	var mochila := rua.get_node("Mochila") as Mochila
	for ingrediente in Travessia.INGREDIENTES:
		mochila.guardar(ingrediente)
	_acabar_o_dia(Travessia.FimDoDia.SEM_VIDA)
	if not Travessia.tem_os_ingredientes():
		_erro("cair no dia da entrega tirou ingrediente da bancada: sobrou %s" % [Travessia.ingredientes])
	elif Travessia.ficou_na_rua.size() != Travessia.INGREDIENTES.size():
		_erro("cair no dia da entrega anotou %s na rua, esperado os tres" % [Travessia.ficou_na_rua])
	else:
		print("  cair no dia da entrega: os tres continuam na bancada")
	rua.free()

	# E voltar com eles pela porta nao duplica nada.
	_limpar_o_autoload()
	Travessia.campanha = "entrega"
	for ingrediente in Travessia.INGREDIENTES:
		Travessia.ingredientes.append(ingrediente)
	rua = _uma_rua()
	mochila = rua.get_node("Mochila") as Mochila
	for ingrediente in Travessia.INGREDIENTES:
		mochila.guardar(ingrediente)
	_acabar_o_dia(Travessia.FimDoDia.PELA_PORTA)
	if Travessia.ingredientes.size() != Travessia.INGREDIENTES.size():
		_erro("voltar com os tres pela porta deixou %d ingredientes na bancada" % Travessia.ingredientes.size())
	elif Travessia.missao_feita:
		_erro("voltar com os tres ingredientes, sem a cura, fechou a entrega")
	rua.free()

# --- 3. o mundo esvazia e nao repoe -----------------------------------------

func _o_mundo_nao_repoe() -> void:
	print("\n3. o mundo esvazia e nao repoe")
	_limpar_o_autoload()

	var rua := _uma_rua()
	var moveis := _moveis_de(rua)
	if moveis.size() < 3:
		_erro("achei so %d moveis na rua" % moveis.size())
		rua.free()
		return

	# Tres moveis pelo meio da lista, guardados pela posicao - o mapa nasce
	# igual todo dia, entao a posicao serve de nome. O primeiro leva o item da
	# missao, que nao chega em casa: amanha o movel nasce vazio do mesmo jeito.
	var escolhidos := [moveis[0], moveis[moveis.size() / 2], moveis[-1]]
	var onde := []
	escolhidos[0].receber(AGUA_BENTA)
	for movel in escolhidos:
		onde.append(movel.position)
		movel._esvaziar()
	var quantos_no_mundo := moveis.size()
	rua.free()

	if Travessia.moveis_vazios.size() != escolhidos.size():
		_erro("vasculhei %d moveis e o Travessia anotou %d"
			% [escolhidos.size(), Travessia.moveis_vazios.size()])

	# O dia seguinte: a mesma rua, carregada de novo.
	var amanha := _uma_rua()
	var vazios := 0
	var cheios := 0
	var o_da_missao: Node = null
	for movel in _moveis_de(amanha):
		if movel.position in onde:
			if movel.position == onde[0]:
				o_da_missao = movel
			if not movel.nasce_vazio:
				_erro("o movel em %s foi vasculhado e voltou cheio" % movel.position)
			elif not movel.achados.is_empty():
				_erro("o movel em %s nasceu vazio mas com conteudo" % movel.position)
			else:
				vazios += 1
		elif movel.nasce_vazio:
			_erro("o movel em %s nasceu vazio sem ter sido vasculhado" % movel.position)
		else:
			cheios += 1

	if vazios == escolhidos.size():
		print("  %d de %d moveis vasculhados nasceram vazios; os outros %d, cheios"
			% [vazios, quantos_no_mundo, cheios])

	# O item que se perdeu ontem a missao poe de novo, no movel ja vazio: ele
	# volta a ter o que render, e so o item - as balas de ontem nao voltam.
	if o_da_missao != null:
		var mochila := amanha.get_node("Mochila") as Mochila
		o_da_missao.receber(AGUA_BENTA)
		if not o_da_missao.guarda_item_de_missao():
			_erro("o movel vazio recebeu o item da missao e nao voltou a ter o que render")
		else:
			var balas_antes := Travessia.total_de_balas()
			o_da_missao._esvaziar()
			if mochila.tudo() != [AGUA_BENTA]:
				_erro("o movel vazio com o item da missao rendeu %s" % [mochila.tudo()])
			elif Travessia.total_de_balas() != balas_antes:
				_erro("o movel vazio rendeu balas de novo junto com o item da missao")
			else:
				print("  o movel de ontem recebe o item da missao de novo, e rende so ele")
	amanha.free()

# --- 4. quanto o mapa rende ---------------------------------------------------

## Leitura de escopo, nao falha - com uma excecao: o mapa nao pode nascer com
## item de missao (quem o poe e a campanha).
func _quanto_o_mapa_rende() -> void:
	print("\n4. quanto o mapa inteiro rende")
	_limpar_o_autoload()
	var rua := _uma_rua()

	var caixinhas := 0
	var por_calibre := {}
	var garrafas := 0
	var pedras := 0
	var vazios := 0
	var itens := 0
	for movel in _moveis_de(rua):
		caixinhas += _caixinhas_em(movel)
		garrafas += _quantos_de(movel, "garrafa")
		pedras += _quantos_de(movel, "pedra")
		if movel.achados.is_empty():
			vazios += 1
		for achado in movel.achados:
			if Construcao.e_municao(achado):
				var calibre := Construcao.calibre_de(achado)
				por_calibre[calibre] = por_calibre.get(calibre, 0) + Construcao.MUNICAO_POR_ACHADO
			elif Construcao.e_item_de_missao(achado):
				itens += 1

	print("  %d moveis: %d caixinhas (%d balas: %s), %d garrafas, %d pedras, %d moveis vazios"
		% [_moveis_de(rua).size(), caixinhas, caixinhas * Construcao.MUNICAO_POR_ACHADO,
			por_calibre, garrafas, pedras, vazios])
	print("  a partida comeca com %d balas, e o prazo sao %d dias"
		% [Travessia.BALAS_DE_COMECO, Travessia.PRAZO_DA_CURA])

	if itens > 0:
		_erro("o mapa nasceu com %d item(ns) de missao - quem os poe e a campanha" % itens)
	rua.free()

# --- 5. a HUD -----------------------------------------------------------------

func _a_hud() -> void:
	print("\n5. a HUD")
	_limpar_o_autoload()
	var rua := _uma_rua()
	var hud := CENA_DA_HUD.instantiate()
	add_child(hud)

	hud._process(0.0)
	var direita: String = (hud.get_node("Direita") as Label).text
	var esquerda: String = (hud.get_node("Esquerda") as Label).text
	var topo: String = (hud.get_node("Topo") as Label).text
	if not direita.contains("vazia"):
		_erro("com a mochila vazia a HUD diz \"%s\"" % direita)
	if not esquerda.contains("Beretta") or not esquerda.contains(str(Travessia.BALAS_DE_COMECO)):
		_erro("no comeco a HUD devia mostrar a Beretta com %d balas, e diz \"%s\""
			% [Travessia.BALAS_DE_COMECO, esquerda])
	if topo.contains("ingredientes") or topo.contains("cura"):
		_erro("sem campanha a HUD ja fala da cura: \"%s\"" % topo)

	_vasculhar_com(_moveis_de(rua)[0], AGUA_BENTA)
	hud._process(0.0)

	direita = (hud.get_node("Direita") as Label).text
	if not direita.contains(AGUA_BENTA):
		_erro("com a %s na mochila a HUD diz \"%s\"" % [AGUA_BENTA, direita])
	else:
		print("  \"%s\"   e   \"%s\"" % [(hud.get_node("Esquerda") as Label).text, direita])

	# O topo: quanto da cura ja esta EM CASA. Antes de o doutor dar a receita
	# (a farmacia, o hospital), nada; depois, os ingredientes da bancada - o da
	# mochila ainda nao conta; com a cura, ela.
	Travessia.campanha = "farmacia"
	hud._process(0.0)
	topo = (hud.get_node("Topo") as Label).text
	if topo.contains("ingredientes"):
		_erro("antes da receita do doutor a HUD ja conta ingredientes: \"%s\"" % topo)
	Travessia.campanha = "cachaca"
	Travessia.ingredientes.append(AGUA_BENTA)
	hud._process(0.0)
	topo = (hud.get_node("Topo") as Label).text
	if not topo.contains("ingredientes 1/%d" % Travessia.INGREDIENTES.size()):
		_erro("com um ingrediente na bancada a HUD diz \"%s\"" % topo)
	else:
		print("  \"%s\"" % topo)
	Travessia.campanha = "entrega"
	Travessia.tem_a_cura = true
	hud._process(0.0)
	topo = (hud.get_node("Topo") as Label).text
	if not topo.contains("cura"):
		_erro("com a cura em casa a HUD diz \"%s\"" % topo)

	# Com duas armas, a pista do Q.
	_limpar_o_autoload()
	hud._process(0.0)
	if (hud.get_node("Esquerda") as Label).text.contains("[Q]"):
		_erro("so com a Beretta a HUD ja fala do Q")
	Travessia.ganhar_arma("Doze 2 canos", 8)
	hud._process(0.0)
	esquerda = (hud.get_node("Esquerda") as Label).text
	if not esquerda.contains("[Q] Doze 2 canos"):
		_erro("com a Doze ganha a HUD nao diz que o Q troca: \"%s\"" % esquerda)
	Travessia.armas.clear()
	Travessia.armas.append(Travessia.ARMA_DE_COMECO)

	hud.free()
	rua.free()

# --- 6. a tela da mochila ---------------------------------------------------

## O caminho inteiro - tirar da mochila, cair no chao, e o chao devolver -
## passa por tres arquivos que nao se conhecem (tela -> mochila -> cenario) e
## quebra sem dar erro em tela. E o caminho da melancia: carregando ela nao se
## corre nem se atira, e largar e pegar de volta e a saida.
func _a_tela_da_mochila() -> void:
	print("\n6. a tela da mochila")
	_limpar_o_autoload()
	var rua := _uma_rua()
	var mochila := rua.get_node("Mochila") as Mochila
	var tela := rua.get_node("TelaDaMochila")

	var moveis := _moveis_de(rua)
	_vasculhar_com(moveis[0], MELANCIA)
	_vasculhar_com(moveis[1], AGUA_BENTA)

	# tudo() e a ordem que a tela desenha e a ordem que largar() indexa. Se as
	# duas se separarem, largar tira a linha errada - e nada avisa.
	var tudo := mochila.tudo()
	if tudo != [MELANCIA, AGUA_BENTA]:
		_erro("tudo() e %s e a mochila carrega a %s e a %s, nessa ordem" % [tudo, MELANCIA, AGUA_BENTA])
	else:
		print("  %d linhas, na ordem em que entraram" % tudo.size())

	tela._abrir()
	if not TelaDaMochila.aberta:
		_erro("a tela nao abriu")
	var titulo: String = tela._linha_do_titulo()
	var lista: String = tela._texto_da_lista()
	if not titulo.contains("2 itens"):
		_erro("com dois itens o titulo da tela diz \"%s\"" % titulo)
	elif not lista.contains(MELANCIA) or not lista.contains(AGUA_BENTA):
		_erro("a lista da tela nao mostra os dois itens: \"%s\"" % lista)
	elif titulo.contains("documento") or lista.contains("documento"):
		_erro("a tela da mochila ainda fala de documento")

	# Largar a linha 0. A tela nao protege ninguem disso de proposito - o que
	# protege e o chao devolver.
	tela._escolhida = 0
	tela._largar()

	if mochila.quantos() != 1:
		_erro("largar deixou a mochila com %d item(ns), esperado 1" % mochila.quantos())
	elif mochila.tem(MELANCIA):
		_erro("largou a %s e ela continua na mochila" % MELANCIA)

	var pilhas := get_tree().get_nodes_in_group("largado")
	if pilhas.size() != 1:
		_erro("largar uma coisa deixou %d pilha(s) no chao" % pilhas.size())
		rua.free()
		TelaDaMochila.aberta = false
		return

	var pilha: Node2D = pilhas[0]
	var jogador := rua.get_node("Jogador") as Node2D
	if not pilha.achados.has(MELANCIA):
		_erro("a pilha do chao nao tem o que foi largado")
	elif pilha.global_position.distance_to(jogador.global_position) > 1.0:
		_erro("a pilha caiu a %.0f px do jogador"
			% pilha.global_position.distance_to(jogador.global_position))
	elif not pilha.guarda_item_de_missao():
		_erro("a pilha com a %s nao tem a marca de item de missao" % MELANCIA)
	elif pilha.get_signal_connection_list("vasculhado").is_empty():
		_erro("a pilha do chao nao esta ligada na mochila - nao da para pegar de volta")
	else:
		print("  a %s caiu aos pes do jogador, com a marca" % MELANCIA)

	# Largar outra coisa no mesmo lugar nao pode criar uma segunda pilha.
	tela._escolhida = 0
	tela._largar()
	if get_tree().get_nodes_in_group("largado").size() != 1:
		_erro("a segunda coisa largada no mesmo lugar criou outra pilha")
	elif pilha.achados.size() != 2:
		_erro("a pilha ficou com %d coisa(s), esperado 2" % pilha.achados.size())
	elif mochila.quantos() != 0:
		_erro("largar os dois deixou %d item(ns) na mochila" % mochila.quantos())
	else:
		print("  a %s caiu na mesma pilha" % AGUA_BENTA)

	# E o chao devolve: a pilha e um vasculhavel como outro qualquer.
	pilha._esvaziar()
	if not mochila.tem(MELANCIA):
		_erro("pegar a pilha de volta nao devolveu a %s" % MELANCIA)
	elif mochila.quantos() != 2:
		_erro("pegar a pilha devolveu %d item(ns), esperado 2" % mochila.quantos())
	elif pilha.guarda_item_de_missao():
		_erro("a pilha vazia continuou com a marca")
	else:
		print("  pegar a pilha devolveu os dois")

	tela._fechar()
	if TelaDaMochila.aberta:
		_erro("a tela continuou aberta depois de fechar")
	rua.free()
