extends Node
## Ferramenta. **Rode esta cena (F6) depois de mexer no retorno ao jogador
## (rua/retorno.gd), no chiado do radio (rua/caixa_de_fala.gd), na pausa
## (pausa.gd) ou nos cantos da HUD.** Roda headless e sai com 0 (passou) ou 1.
##
## Confere seis coisas (30/11/2026):
##
##  1. os tres sons do retorno existem (som/retorno/);
##  2. **o item de missao** que entra na mochila tem retorno uma vez - o nome
##     sobe por cima do jogador e some -, e bala e garrafa nao tem; os
##     ingredientes que saem de casa no dia da entrega tambem nao;
##  3. **a missao do dia** que fecha na rua mostra a faixa uma vez so (e a rua
##     que ja abre com a missao feita nao mostra); a cura na mochila mostra a
##     faixa dela; a missao que fecha na porta de casa nao mostra faixa; a arma
##     nova e anunciada uma vez;
##  4. **o radio chia** quando comeca a falar, nao a cada fala emendada, e a
##     fala de perto nao chia;
##  5. **a pausa**: so vale na rua e na casa; o Esc abre e fecha, para a arvore
##     e o tempo e devolve os dois como achou - inclusive no meio de uma fala
##     de perto, que continua parada e nao anda por tras do menu; o Esc que
##     fecha a mochila ou o mapa nao abre a pausa; o volume fica entre 0 e 10;
##  6. **os cantos da HUD** nao passam para baixo da caixa de fala: quebram a
##     linha dentro da coluna deles, e a caixa comeca depois;
##  7. **a seta de saida** (01/12/2026): na rua nao ha; dentro da Farmacia,
##     longe da porta, a HUD aponta para o lado dela, fora dos cantos; com a
##     porta na tela, some. O retorno fica por baixo da mochila aberta, e a
##     mochila com as oito armas e todos os calibres cabe na tela.

const CENA_DA_RUA := preload("res://rua/rua.tscn")
const CENA_DO_TITULO := preload("res://titulo.tscn")
const CaixaDeFala := preload("res://rua/caixa_de_fala.gd")
const TelaDaMochila := preload("res://rua/tela_da_mochila.gd")
const TelaDoMapa := preload("res://rua/tela_do_mapa.gd")
const Construcao := preload("res://rua/construcao.gd")
const Mapa := preload("res://rua/mapa.gd")

const SONS := ["retorno/achou", "retorno/missao", "retorno/radio"]
## A musica (01/12/2026): uma faixa por momento do jogo, todas em loop.
const MUSICAS := ["musica/abertura", "musica/rua", "musica/casa", "musica/vitoria"]

var _falhas := 0
var _rua: Node
var _volume_no_comeco := 0

func _ready() -> void:
	# A ferramenta continua rodando com o jogo parado pela pausa e pela fala.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_conferir()

func _erro(texto: String) -> void:
	_falhas += 1
	print("  FALHA: " + texto)

func _quadros(n: int) -> void:
	for i in n:
		await get_tree().process_frame

## Espera a condicao valer, por no maximo `segundos` de relogio.
func _esperar(condicao: Callable, segundos: float) -> bool:
	var ate := Time.get_ticks_msec() + int(segundos * 1000.0)
	while not condicao.call():
		if Time.get_ticks_msec() > ate:
			return false
		await get_tree().process_frame
	return true

## Uma tecla de acao apertada e solta, pelo caminho dos eventos (e o que o
## `_input` da pausa e o `_unhandled_input` das telas leem).
func _apertar(acao: String) -> void:
	var aperta := InputEventAction.new()
	aperta.action = acao
	aperta.pressed = true
	Input.parse_input_event(aperta)
	await _quadros(2)
	var solta := InputEventAction.new()
	solta.action = acao
	solta.pressed = false
	Input.parse_input_event(solta)
	await _quadros(2)

## O E apertado no comeco de um quadro e solto no seguinte (a caixa de fala le
## o Input no _process).
func _apertar_e() -> void:
	await get_tree().process_frame
	Input.action_press("vasculhar")
	await get_tree().process_frame
	Input.action_release("vasculhar")
	await get_tree().process_frame

func _limpar_o_autoload() -> void:
	Travessia.arma = Travessia.ARMA_DE_COMECO
	Travessia.armas.clear()
	Travessia.armas.append(Travessia.ARMA_DE_COMECO)
	Travessia.balas = Travessia.balas_de_comeco()
	Travessia.arremessaveis = { "pedra": 0, "garrafa": 0 }
	Travessia.na_mao = "arma"
	Travessia.campanha = ""
	Travessia.missao_feita = false
	Travessia.campanha_avisos.clear()
	Travessia.ingredientes.clear()
	Travessia.tem_a_cura = false
	Travessia.chegou_hoje.clear()
	Travessia.ficou_na_rua.clear()
	Travessia.moveis_vazios.clear()

func _conferir() -> void:
	_volume_no_comeco = Pausa.nivel_do_volume()
	_limpar_o_autoload()
	await _quadros(2)

	print("1. os sons")
	for som in SONS:
		if not ResourceLoader.exists("res://som/%s.wav" % som):
			_erro("nao existe som/%s.wav (rodar design/sintetizar_retorno.js e importar)" % som)
	print("  %d sons em som/retorno/" % SONS.size())
	# A musica tem que existir, vir com o loop do arquivo e ter volume proprio
	# (sem a linha em Som.VOLUME ela toca a 0 dB, por cima de tudo).
	for musica in MUSICAS:
		if not ResourceLoader.exists("res://som/%s.wav" % musica):
			_erro("nao existe som/%s.wav (rodar design/sintetizar_musica.js e importar)" % musica)
			continue
		var faixa := load("res://som/%s.wav" % musica) as AudioStreamWAV
		if faixa.loop_mode != AudioStreamWAV.LOOP_FORWARD or faixa.loop_end <= faixa.loop_begin:
			_erro("som/%s.wav veio sem loop (modo %d, de %d a %d)" % [musica, faixa.loop_mode, faixa.loop_begin, faixa.loop_end])
		if not Som.VOLUME.has(musica):
			_erro("som/%s nao tem volume em Som.VOLUME" % musica)
		print("  %s: %.1f s, loop de %d a %d" % [musica, faixa.get_length(), faixa.loop_begin, faixa.loop_end])

	# A rua abre com a missao ja feita: nao e para mostrar faixa nenhuma.
	Travessia.missao_feita = true
	_rua = CENA_DA_RUA.instantiate()
	add_child(_rua)
	var relogio := _rua.get_node("Relogio")
	relogio.encerra_o_dia = false
	relogio.set_process(false)
	await _quadros(4)
	for zumbi in get_tree().get_nodes_in_group("zumbi"):
		zumbi.set_physics_process(false)
	var retorno := _rua.get_node_or_null("Retorno")
	var mochila := _rua.get_node("Mochila")
	var caixa := _rua.get_node("CaixaDeFala")
	if retorno == null:
		_erro("a rua nao tem o no Retorno")
		_fim()
		return

	await _o_item(retorno, mochila)
	await _a_missao(retorno, mochila)
	await _o_radio(caixa)
	await _a_pausa(caixa)
	await _a_hud(caixa, mochila)
	await _a_saida(retorno, mochila)
	_fim()

func _fim() -> void:
	# Nada do teste fica para tras: o autoload sobrevive a cena.
	Pausa.sempre_vale = false
	if Pausa.aberta:
		Pausa.fechar()
	while Pausa.nivel_do_volume() < _volume_no_comeco:
		Pausa.mudar_o_volume(1)
	while Pausa.nivel_do_volume() > _volume_no_comeco:
		Pausa.mudar_o_volume(-1)
	Input.action_release("vasculhar")
	Engine.time_scale = 1.0
	get_tree().paused = false
	_limpar_o_autoload()
	print("\n%s" % ("SEM PROBLEMAS" if _falhas == 0 else "%d PROBLEMA(S)" % _falhas))
	get_tree().quit(0 if _falhas == 0 else 1)

# --- 2. o item de missao --------------------------------------------------------

func _o_item(retorno: Node, mochila: Node) -> void:
	print("2. o item de missao")
	var bala: Array[String] = [Construcao.MUNICOES["9mm"], "garrafa"]
	mochila.ao_vasculhar("teste", bala)
	await _quadros(2)
	if retorno.itens_anunciados != 0 or retorno.textos_no_ar() != 0:
		_erro("bala e garrafa tiveram retorno de item de missao")

	mochila.guardar("água benta")
	await _quadros(2)
	if retorno.itens_anunciados != 1:
		_erro("o item de missao na mochila disparou o retorno %d vezes, e nao 1" % retorno.itens_anunciados)
	if retorno.textos_no_ar() != 1:
		_erro("o nome do item nao apareceu (%d no ar)" % retorno.textos_no_ar())
	else:
		var texto := ""
		for filho in retorno.get_children():
			if filho is Label:
				texto = (filho as Label).text
		if texto != "+ água benta":
			_erro("o texto que sobe e \"%s\", e nao \"+ água benta\"" % texto)
	if not await _esperar(func() -> bool: return retorno.textos_no_ar() == 0, 4.0):
		_erro("o nome do item nao sumiu")
	else:
		print("  o nome sobe e some; bala e garrafa nao tem retorno")

	# No dia da entrega os ingredientes saem de casa na mochila: nao e achado.
	Travessia.campanha = "entrega"
	mochila.guardar("cachaça")
	await _quadros(2)
	if retorno.itens_anunciados != 1:
		_erro("o ingrediente posto na mochila no dia da entrega teve retorno de achado")
	Travessia.campanha = ""
	mochila.tirar("cachaça")
	mochila.tirar("água benta")

# --- 3. a missao, a cura e a arma -----------------------------------------------

func _a_missao(retorno: Node, mochila: Node) -> void:
	print("3. a missao do dia, a cura e a arma nova")
	if retorno.faixas != 0:
		_erro("a rua abriu com a missao ja feita e mostrou a faixa")
	Travessia.missao_feita = false
	await _quadros(3)
	Travessia.campanha = "farmacia"
	Travessia.missao_feita = true
	await _quadros(3)
	if retorno.faixas != 1 or not retorno.faixa_na_tela():
		_erro("a missao feita na rua nao mostrou a faixa (%d)" % retorno.faixas)
	elif (retorno._titulo as Label).text != retorno.TEXTO_DA_MISSAO:
		_erro("a faixa diz \"%s\"" % (retorno._titulo as Label).text)
	await _quadros(20)
	if retorno.faixas != 1:
		_erro("a faixa da missao disparou %d vezes, e nao 1" % retorno.faixas)
	if not await _esperar(func() -> bool: return not retorno.faixa_na_tela(), 5.0):
		_erro("a faixa nao saiu da tela")
	else:
		print("  a faixa entra uma vez e sai")

	mochila.guardar(Travessia.CURA)
	await _quadros(2)
	if retorno.faixas != 2 or (retorno._titulo as Label).text != retorno.TEXTO_DA_CURA:
		_erro("a cura na mochila nao mostrou a faixa dela")
	if retorno.itens_anunciados != 1:
		_erro("a cura subiu como item comum, alem da faixa")
	mochila.tirar(Travessia.CURA)

	# A missao que fecha na porta de casa: so o som, sem faixa (a rua fecha).
	Travessia.missao_feita = false
	await _quadros(3)
	Travessia.missao_feita = true
	retorno._ao_chegar_em_casa()
	await _quadros(3)
	if retorno.faixas != 2:
		_erro("a missao que fechou na porta de casa mostrou a faixa")

	var antes: int = retorno.armas_anunciadas
	Travessia.ganhar_arma("Doze 2 canos", 8)
	await _quadros(3)
	if retorno.armas_anunciadas != antes + 1:
		_erro("a arma nova foi anunciada %d vezes, e nao 1" % (retorno.armas_anunciadas - antes))
	await _quadros(10)
	if retorno.armas_anunciadas != antes + 1:
		_erro("a arma nova foi anunciada de novo")
	print("  a cura tem a faixa dela; a porta de casa nao tem faixa; a arma nova e anunciada uma vez")
	Travessia.campanha = ""
	Travessia.missao_feita = false

# --- 4. o radio -----------------------------------------------------------------

func _o_radio(caixa: Node) -> void:
	print("4. o chiado do radio")
	var painel := caixa.get_node("Caixa") as Control
	var antes: int = caixa.chiados
	caixa.pelo_radio("Antônio", PackedStringArray(["um"]))
	caixa.pelo_radio("Dr. Farias", PackedStringArray(["dois"]))
	await _quadros(2)
	if caixa.chiados != antes + 1:
		_erro("o radio que comecou a falar chiou %d vezes, e nao 1" % (caixa.chiados - antes))
	if not await _esperar(func() -> bool: return not painel.visible, 8.0):
		_erro("as falas do radio nao passaram")
	if caixa.chiados != antes + 1:
		_erro("a fala de radio emendada chiou de novo (%d)" % (caixa.chiados - antes))

	caixa.falar("Teste", PackedStringArray(["de perto"]))
	await _quadros(2)
	if caixa.chiados != antes + 1:
		_erro("a fala de perto chiou")
	await _apertar_e()
	await _apertar_e()
	await _quadros(3)
	if get_tree().paused:
		_erro("a fala de perto do teste nao fechou")

	caixa.pelo_radio("Antônio", PackedStringArray(["tres"]))
	await _quadros(2)
	if caixa.chiados != antes + 2:
		_erro("o radio que voltou a falar depois de calado nao chiou")
	caixa.calar_o_radio()
	await _quadros(2)
	print("  chia quando comeca, nao a cada fala emendada; de perto nao chia")

# --- 5. a pausa -----------------------------------------------------------------

func _a_pausa(caixa: Node) -> void:
	print("5. a pausa")
	for cena in ["res://rua/rua.tscn", "res://casa/casa.tscn"]:
		if not Pausa.vale_em(cena):
			_erro("a pausa nao vale em %s" % cena)
	for cena in ["res://titulo.tscn", "res://cena_inicial/cena_inicial.tscn", "res://fim_de_jogo.tscn"]:
		if Pausa.vale_em(cena):
			_erro("a pausa vale em %s" % cena)
	# Esta ferramenta nao e a rua nem a casa: aqui o Esc nao abre nada.
	Pausa.sempre_vale = false
	await _apertar("ui_cancel")
	if Pausa.aberta:
		_erro("a pausa abriu numa cena que nao e a rua nem a casa")
		Pausa.fechar()

	Pausa.sempre_vale = true
	await _apertar("ui_cancel")
	if not Pausa.aberta or not get_tree().paused or Engine.time_scale != 0.0:
		_erro("o Esc nao abriu a pausa com tudo parado (aberta %s, arvore %s, tempo %s)"
			% [Pausa.aberta, get_tree().paused, Engine.time_scale])
	elif not (Pausa._tela as Control).visible or not (Pausa._principal as Control).visible:
		_erro("a pausa abriu sem mostrar o menu")
	# O texto de como se joga e o do titulo.
	if Pausa._tela != null:
		var titulo := CENA_DO_TITULO.instantiate()
		var do_titulo: String = (titulo.get_node("Conteudo/ComoSeJoga/Texto") as Label).text
		titulo.free()
		var achou := false
		for filho in (Pausa._como_se_joga as Node).get_children():
			if filho is Label and (filho as Label).text == do_titulo and do_titulo != "":
				achou = true
		if not achou:
			_erro("o \"como se joga\" da pausa nao e o texto do titulo")
		# De um painel de dentro, o Esc volta ao principal em vez de fechar.
		Pausa._mostrar(Pausa._como_se_joga)
		await _apertar("ui_cancel")
		if not Pausa.aberta or not (Pausa._principal as Control).visible:
			_erro("o Esc dentro do \"como se joga\" nao voltou ao menu principal")
	await _apertar("ui_cancel")
	if Pausa.aberta or get_tree().paused or Engine.time_scale != 1.0:
		_erro("o Esc nao fechou a pausa devolvendo o jogo (aberta %s, arvore %s, tempo %s)"
			% [Pausa.aberta, get_tree().paused, Engine.time_scale])
	else:
		print("  abre e fecha com o Esc; arvore e tempo param e voltam")

	# O Esc da mochila e do mapa e deles.
	await _apertar("mochila")
	if not TelaDaMochila.aberta:
		_erro("a tela da mochila nao abriu (teste)")
	await _apertar("ui_cancel")
	if TelaDaMochila.aberta:
		_erro("o Esc nao fechou a mochila")
	if Pausa.aberta:
		_erro("o Esc que fechou a mochila abriu a pausa")
		Pausa.fechar()
	await _apertar("mapa")
	if not TelaDoMapa.aberto:
		_erro("o mapa nao abriu (teste)")
	await _apertar("ui_cancel")
	if TelaDoMapa.aberto:
		_erro("o Esc nao fechou o mapa")
	if Pausa.aberta:
		_erro("o Esc que fechou o mapa abriu a pausa")
		Pausa.fechar()
	print("  o Esc da mochila e do mapa nao abre a pausa")

	# No meio de uma fala de perto: a conversa espera e continua parada.
	var texto := caixa.get_node("Caixa/Linha/Coluna/Texto") as Label
	caixa.falar("Teste", PackedStringArray(["uma linha bem comprida para ainda estar sendo escrita quando a pausa abrir", "duas"]))
	await _quadros(3)
	if not get_tree().paused or not CaixaDeFala.aberta:
		_erro("a fala de perto nao parou o jogo (teste)")
	await _apertar("ui_cancel")
	if not Pausa.aberta:
		_erro("a pausa nao abriu no meio da fala de perto")
	var letras := texto.visible_characters
	var linha := texto.text
	await _apertar_e()
	await _quadros(5)
	if texto.text != linha or texto.visible_characters != letras:
		_erro("a conversa andou por tras do menu de pausa")
	await _apertar("ui_cancel")
	await _quadros(2)
	if Pausa.aberta:
		_erro("a pausa nao fechou no meio da fala de perto")
	if not get_tree().paused or not CaixaDeFala.aberta:
		_erro("fechar a pausa soltou o jogo no meio da fala de perto")
	if Engine.time_scale != 1.0:
		_erro("o tempo nao voltou depois da pausa (%s)" % Engine.time_scale)
	# A conversa segue de onde estava e fecha normalmente.
	if not await _esperar(func() -> bool: return texto.visible_characters >= texto.text.length(), 4.0):
		_erro("a linha nao voltou a ser escrita depois da pausa")
	await _apertar_e()
	if texto.text != "duas":
		_erro("depois da pausa o E nao passou para a linha seguinte (\"%s\")" % texto.text)
	await _esperar(func() -> bool: return texto.visible_characters >= texto.text.length(), 2.0)
	await _apertar_e()
	await _quadros(3)
	if get_tree().paused or CaixaDeFala.aberta:
		_erro("o jogo ficou parado depois da fala de perto")
	else:
		print("  no meio da fala de perto: a conversa espera, e o jogo continua parado por ela")

	# O volume.
	for i in 15:
		Pausa.mudar_o_volume(1)
	if Pausa.nivel_do_volume() != Pausa.VOLUME_CHEIO:
		_erro("o volume passou do teto (%d)" % Pausa.nivel_do_volume())
	var mestre := AudioServer.get_bus_index("Master")
	if absf(AudioServer.get_bus_volume_db(mestre)) > 0.01 or AudioServer.is_bus_mute(mestre):
		_erro("volume cheio nao e 0 dB no barramento mestre")
	for i in 5:
		Pausa.mudar_o_volume(-1)
	if absf(AudioServer.get_bus_volume_db(mestre) - linear_to_db(0.5)) > 0.01:
		_erro("volume 5 de 10 nao e metade (%.2f dB)" % AudioServer.get_bus_volume_db(mestre))
	for i in 15:
		Pausa.mudar_o_volume(-1)
	if Pausa.nivel_do_volume() != 0 or not AudioServer.is_bus_mute(mestre):
		_erro("o volume nao chegou a zero mudo (%d)" % Pausa.nivel_do_volume())
	while Pausa.nivel_do_volume() < _volume_no_comeco:
		Pausa.mudar_o_volume(1)
	print("  o volume vai de 0 a %d e volta" % Pausa.VOLUME_CHEIO)
	Pausa.sempre_vale = false

# --- 6. os cantos da HUD --------------------------------------------------------

func _a_hud(caixa: Node, mochila: Node) -> void:
	print("6. os cantos da HUD e a caixa de fala")
	var hud := _rua.get_node("Hud")
	var painel := caixa.get_node("Caixa") as Control
	# O estado mais cheio que a HUD desenha: a pedra na mao, com a arma e a
	# garrafa nos outros slots, e a mochila com os tres ingredientes.
	Travessia.arremessaveis = { "pedra": 3, "garrafa": 1 }
	Travessia.na_mao = "pedra"
	for ingrediente in Travessia.INGREDIENTES:
		mochila.guardar(ingrediente)
	Travessia.campanha = "entrega"
	await _quadros(4)
	# Desde 01/12/2026 a caixa de fala e uma faixa de borda a borda no pe da
	# tela (Joao: "faz as caixas de fala ocuparem a faixa inteira de parte de
	# baixo da tela, mas sendo menos altas"), e os cantos de baixo da HUD - a
	# vida e os slots a esquerda, a mochila e o mapa a direita - sobem para cima
	# dela enquanto ela esta aberta, e descem quando fecha.
	var altura_da_tela: float = hud._tamanho().y
	# A fala do passo anterior acabou de fechar e os cantos ainda estao
	# descendo: a medida de "fechada" e com eles assentados.
	if not await _esperar(func() -> bool: return is_zero_approx(hud._subida), 2.0):
		_erro("sem fala na tela, os cantos da HUD nao voltam para o pe (%d px acima)" % roundi(hud._subida))
	var esquerdo: Rect2 = hud.canto_esquerdo()
	var direito: Rect2 = hud.canto_direito()
	if painel.offset_left != 0.0 or painel.offset_right != 0.0:
		_erro("a caixa de fala nao vai de borda a borda (%d e %d da beira)" % [roundi(painel.offset_left), roundi(-painel.offset_right)])
	if esquerdo.end.y > altura_da_tela or direito.end.y > altura_da_tela:
		_erro("com a caixa fechada, um canto da HUD passa do pe da tela")
	caixa.pelo_radio("Teste", PackedStringArray(["uma linha de radio comprida o bastante para a HUD ter tempo de subir para cima da faixa"]))
	var topo_da_faixa := func() -> float: return altura_da_tela - float(caixa.altura_na_tela())
	var acima := func() -> bool:
		return caixa.aberta_na_tela() and (hud.canto_esquerdo() as Rect2).end.y <= topo_da_faixa.call() \
			and (hud.canto_direito() as Rect2).end.y <= topo_da_faixa.call()
	if not await _esperar(acima, 2.0):
		_erro("com a caixa de fala aberta (ate %d), os cantos da HUD nao subiram para cima dela (pe em %d e %d)"
			% [roundi(topo_da_faixa.call()), roundi((hud.canto_esquerdo() as Rect2).end.y), roundi((hud.canto_direito() as Rect2).end.y)])
	var no_alto: Rect2 = hud.canto_esquerdo()
	if float(caixa.altura_na_tela()) >= altura_da_tela / 3.0:
		_erro("a caixa de fala cobre %d px do pe da tela: era para ser baixa" % roundi(caixa.altura_na_tela()))
	caixa.calar_o_radio()
	var de_volta := func() -> bool: return is_equal_approx((hud.canto_esquerdo() as Rect2).position.y, esquerdo.position.y)
	if not await _esperar(de_volta, 2.0):
		_erro("fechada a caixa de fala, os cantos da HUD nao desceram (topo em %d, era %d)"
			% [roundi((hud.canto_esquerdo() as Rect2).position.y), roundi(esquerdo.position.y)])
	# Os Labels de antes continuam com o texto (as ferramentas leem) e nao
	# aparecem por cima do desenho.
	for nome in ["Topo", "Esquerda", "Direita"]:
		var dado := hud.get_node(nome) as Label
		if dado.text.is_empty():
			_erro("o Label %s da HUD ficou sem texto" % nome)
		if dado.self_modulate.a > 0.0:
			_erro("o Label %s da HUD aparece por cima do desenho" % nome)
	if hud.get_node_or_null("Desenho") == null:
		_erro("a HUD nao tem o Control do desenho")
	# A receita na HUD: com os tres na mochila no dia da entrega, o topo mostra
	# os tres slots, e nenhum deles como "em casa".
	var slots: Array = hud._slots_da_cura(mochila)
	if not slots.is_empty():
		_erro("no dia da entrega, sem os ingredientes em casa, a HUD ainda mostra a receita (%s)" % [slots])
	Travessia.campanha = "melancia"
	Travessia.ingredientes = [Travessia.INGREDIENTES[0]]
	slots = hud._slots_da_cura(mochila)
	if slots.size() != Travessia.INGREDIENTES.size() or slots[0][1] != "casa" or slots[1][1] != "mochila":
		_erro("a receita da HUD devia dizer casa, mochila, mochila e diz %s" % [slots])
	Travessia.ingredientes = []
	Travessia.campanha = "entrega"
	print("  cantos da HUD: pe em %d; com a caixa de fala aberta, em %d"
		% [roundi(esquerdo.end.y), roundi(no_alto.end.y)])

# --- 7. a seta de saida e a mochila cheia --------------------------------------

func _a_saida(retorno: Node, mochila: Node) -> void:
	print("7. a seta de saida e a mochila cheia")
	var hud := _rua.get_node("Hud")
	var jogador := _rua.get_node("Jogador") as Node2D
	var de_volta := jogador.global_position
	await _quadros(4)
	if hud.ponta_da_saida() != Vector2.INF:
		_erro("na rua, a HUD aponta uma saida")
	var farmacia := {}
	for construcao in Mapa.mundo()["construcoes"]:
		if Mapa.lugar_em((construcao["rect"] as Rect2).get_center()) == "Farmácia":
			farmacia = construcao
	if farmacia.is_empty():
		_erro("nao achei a Farmacia no mapa")
		return
	var r: Rect2 = farmacia["rect"]
	var porta := Construcao.porta_de(farmacia)
	# O canto de dentro mais longe da porta, um passo para o meio.
	var longe := r.get_center()
	for canto in [r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)]:
		if (canto as Vector2).distance_to(porta) > longe.distance_to(porta):
			longe = canto
	jogador.global_position = longe.lerp(r.get_center(), 0.2)
	await _quadros(40)
	var tela: Vector2 = hud._tamanho()
	var ponta: Vector2 = hud.ponta_da_saida()
	if ponta == Vector2.INF:
		_erro("dentro da Farmacia, a %d px da porta, a HUD nao aponta a saida" % roundi(jogador.global_position.distance_to(porta)))
	else:
		if (ponta - tela / 2.0).dot(porta - jogador.global_position) <= 0.0:
			_erro("a seta de saida (%s) aponta para o lado contrario da porta" % ponta)
		if not Rect2(Vector2.ZERO, tela).has_point(ponta):
			_erro("a seta de saida (%s) esta fora da tela" % ponta)
		if (hud.canto_esquerdo() as Rect2).has_point(ponta) or (hud.canto_direito() as Rect2).has_point(ponta):
			_erro("a seta de saida (%s) cai em cima de um canto da HUD" % ponta)
		print("  dentro da Farmacia, a %d px da porta: seta em %s" % [roundi(jogador.global_position.distance_to(porta)), ponta.round()])
	# Na frente da porta, por dentro: ela esta na tela e a seta some.
	jogador.global_position = porta + (r.get_center() - porta).normalized() * 70.0
	await _quadros(40)
	if hud.ponta_da_saida() != Vector2.INF:
		_erro("com a porta na tela, a seta de saida continua (%s)" % [hud.ponta_da_saida()])
	else:
		print("  na frente da porta ela some")
	jogador.global_position = de_volta
	await _quadros(6)
	if hud.ponta_da_saida() != Vector2.INF:
		_erro("de volta a rua, a HUD ainda aponta uma saida")

	# O "+ item" e a faixa do retorno ficam por baixo da mochila aberta.
	var tela_da_mochila := _rua.get_node("TelaDaMochila") as CanvasLayer
	if (retorno as CanvasLayer).layer >= tela_da_mochila.layer:
		_erro("o retorno (camada %d) desenha por cima da mochila aberta (camada %d)" % [(retorno as CanvasLayer).layer, tela_da_mochila.layer])

	# A mochila da campanha tem o tamanho de sempre; com tudo o que o jogo tem
	# (as oito armas, todos os calibres), o cinto quebra em linhas e ela cresce
	# sem passar da tela.
	var de_sempre: Vector2 = tela_da_mochila.tamanho_do_painel(tela_da_mochila._entradas())
	if not de_sempre.is_equal_approx(TelaDaMochila.TAMANHO):
		_erro("a mochila da campanha mudou de tamanho: %s" % de_sempre)
	var armas_de_antes := Travessia.armas.duplicate()
	var balas_de_antes := Travessia.balas.duplicate()
	Travessia.armas.clear()
	for nome in Travessia.Arma.ARMAS:
		Travessia.armas.append(nome)
	for calibre in Construcao.MUNICOES:
		Travessia.balas[calibre] = 12
	var cheia: Vector2 = tela_da_mochila.tamanho_do_painel(tela_da_mochila._entradas())
	if cheia.y <= TelaDaMochila.TAMANHO.y:
		_erro("com as oito armas a mochila nao cresceu (%s)" % cheia)
	if cheia.y > tela.y or cheia.x > tela.x:
		_erro("a mochila cheia (%s) nao cabe na tela (%s)" % [cheia, tela])
	print("  mochila da campanha %s; com tudo, %s" % [de_sempre, cheia])
	Travessia.armas.clear()
	for nome in armas_de_antes:
		Travessia.armas.append(nome)
	Travessia.balas = balas_de_antes
