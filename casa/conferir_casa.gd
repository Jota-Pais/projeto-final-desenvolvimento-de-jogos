extends Node
## Ferramenta. **Rode esta cena (F6) depois de mexer na casa** - comodos,
## pontos de clique, o quarto, o radio ou os textos da noite.
##
## Confere:
##
##  1. todo ponto de clique cabe na tela, e todo "vai" leva a um comodo que
##     existe;
##  2. **da para chegar em todo comodo** partindo da entrada, e voltar;
##  3. todo ponto que nao e porta tem resposta - clicar nele abre uma fala -,
##     sem campanha, no meio dela e com a cura em casa;
##  4. **o quarto** (01/12/2026, quando o exame e a energia sairam): entrar
##     nele mostra como ela esta hoje, uma vez por noite; clicar nela mostra
##     de novo, com "falar com ela"; nao sobrou exame, close nem energia;
##  5. **a noite da campanha** (30/11/2026): o radio muda com o ponto em que a
##     campanha esta e fala num painel proprio; a bancada mostra o que ja
##     chegou (no texto e no desenho); a abertura diz o que entrou pela porta
##     ou o que ficou na rua; a TV tem um boletim por dia. **A ordem da cura**
##     (01/12/2026): a primeira noite nao tem doutor - a abertura aponta o
##     quarto, a primeira visita tem texto proprio e o sofa nao deixa dormir
##     sem ve-la -, e a transmissao toca sozinha, uma vez, na noite em que a
##     missao da farmacia fechou;
##  6. **a cura**: sem ela o quarto so mostra e o sofa so dorme; com ela o
##     quarto oferece dar e isso leva a vitoria, o sofa tambem; sem ela no
##     ultimo dia, dormir leva a derrota; com ela no ultimo dia, a vitoria vem
##     antes do prazo;
##  7. **nenhum texto da casa tem colchete** - era a marca do que faltava a
##     equipe de narrativa escrever, e nao pode sobrar nenhuma;
##  8. o degrau dela anda do primeiro ao ultimo dia do prazo sem voltar nem
##     pular, passa por todos, o primeiro e so o do dia 1, o ultimo so aparece
##     no fim do prazo, e todo degrau tem o seu texto, a sua conversa e o seu
##     desenho (ela e o quarto);
##  9. todo comodo tem a sua foto (casa/arte/<comodo>.png, 1280 x 720; o quarto
##     tem uma por degrau) - sem ela a tela fica preta (16/10/2026);
## 10. o contorno de cada objeto (21/10/2026): cabe na tela, nao entra na
##     faixa de voltar, o `rect` e a caixa dele, e o miolo dele responde por
##     ele (nenhum ponto de antes na lista o tampa) - o dela tambem, que o
##     desenho calcula.
##
## Ate 30/11/2026 o item 5 era "estudar": o documento estudado atravessava a
## noite e nao contava para a cura. Os documentos sairam do jogo.
##
## As regras de fim de partida (cura, prazo) tambem sao conferidas no
## rua/conferir_fim.tscn, que ja usa esta casa.

const Comodos := preload("res://casa/comodos.gd")
const Ela := preload("res://casa/ela.gd")
const Desenho := preload("res://casa/desenho.gd")
const Falas := preload("res://casa/falas_da_casa.gd")
const CENA_DA_CASA := preload("res://casa/casa.tscn")
const Campanha := preload("res://rua/campanha.gd")
const Queda := preload("res://queda.gd")

const AGUA_BENTA := "água benta"
const CACHACA := "cachaça"
const MELANCIA := "melancia"

var _falhas := 0
var _rodou := false

func _process(_delta: float) -> void:
	if _rodou:
		return
	_rodou = true
	_limpar()
	_os_pontos_cabem()
	_todo_comodo_se_alcanca()
	_todo_ponto_responde()
	_o_quarto()
	_a_noite_da_campanha()
	_a_queda()
	_a_cura()
	_nenhum_colchete()
	_o_estagio_dela()
	_toda_tela_tem_foto()
	_os_contornos()
	_limpar()
	print("\n%s" % ("SEM PROBLEMAS" if _falhas == 0 else "%d PROBLEMA(S)" % _falhas))
	get_tree().quit(0 if _falhas == 0 else 1)

func _erro(texto: String) -> void:
	_falhas += 1
	print("  FALHA: " + texto)

func _limpar() -> void:
	Travessia.dia = 1
	Travessia.campanha = ""
	Travessia.missao_feita = false
	Travessia.campanha_avisos.clear()
	Travessia.ingredientes.clear()
	Travessia.tem_a_cura = false
	Travessia.chegou_hoje.clear()
	Travessia.ficou_na_rua.clear()
	Travessia.lugares_de_hoje.clear()
	Travessia.fim_do_dia = Travessia.FimDoDia.PELA_PORTA
	Travessia.desfecho = Travessia.Desfecho.VITORIA

## Poe a campanha num ponto: a missao corrente e o que ja esta em casa.
func _campanha(missao: String, em_casa: Array = [], feita := false) -> void:
	Travessia.campanha = missao
	Travessia.missao_feita = feita
	# No meio da campanha ele ja a viu: a primeira noite (01/12/2026) tem o seu
	# proprio trecho, que apaga esta marca.
	Travessia.campanha_avisos["viu_ela"] = true
	Travessia.ingredientes.clear()
	for ingrediente in em_casa:
		Travessia.ingredientes.append(ingrediente)

func _uma_casa() -> Control:
	var casa: Control = CENA_DA_CASA.instantiate()
	add_child(casa)
	# Se o casa.gd (ou o desenho.gd) nao compila, a cena vem sem script e todo
	# o resto compara Nil com Nil e "passa" - aconteceu em 16/10/2026.
	if not casa.has_method("_clicar"):
		_erro("a casa nao compilou (casa.gd ou desenho.gd) - ver os erros acima")
	return casa

## Um clique na tela, pelo caminho de verdade (`_gui_input`): com uma fala sem
## escolhas aberta, fecha e chama o que vem depois dela.
func _clique(casa: Control) -> void:
	var evento := InputEventMouseButton.new()
	evento.button_index = MOUSE_BUTTON_LEFT
	evento.pressed = true
	evento.position = Vector2(10, 10)
	casa._gui_input(evento)

## O botao da fala aberta com este texto, ou null.
func _botao(casa: Control, texto: String) -> Button:
	for botao in casa._escolhas.get_children():
		if (botao as Button).text == texto and not (botao as Node).is_queued_for_deletion():
			return botao
	return null

## A troca de cena arranca a cena atual da arvore na hora, e levaria esta
## ferramenta embora - o get_tree() seguinte viria nulo e o quit() nunca
## aconteceria. Sair de "cena atual" pelo tempo da chamada resolve (o mesmo do
## rua/conferir_fim.gd).
func _sem_ser_a_cena_atual(chamada: Callable) -> void:
	var cena_atual := get_tree().current_scene
	get_tree().current_scene = null
	chamada.call()
	get_tree().current_scene = cena_atual
	for filho in get_tree().root.get_children():
		if filho.name in ["Rua", "Casa", "FimDeJogo", "Queda"]:
			filho.free()

func _os_pontos_cabem() -> void:
	print("\n1. os pontos cabem na tela")
	var tela := Rect2(Vector2.ZERO, Comodos.TELA)
	var quantos := 0
	for comodo in Comodos.COMODOS:
		for ponto in Comodos.COMODOS[comodo]["pontos"]:
			quantos += 1
			if not tela.encloses(ponto["rect"]):
				_erro("%s/%s sai da tela: %s" % [comodo, ponto["id"], ponto["rect"]])
			if ponto.has("vai") and not Comodos.COMODOS.has(ponto["vai"]):
				_erro("%s/%s leva a um comodo que nao existe: %s" % [comodo, ponto["id"], ponto["vai"]])
	print("  %d pontos em %d comodos" % [quantos, Comodos.COMODOS.size()])

func _os_contornos() -> void:
	print("\n10. os contornos")
	# O dela sai do desenho: um quadro do quarto o calcula.
	var casa := _uma_casa()
	casa._desenho.preparar_o_contorno_dela()
	var tela := Rect2(Vector2.ZERO, Comodos.TELA)
	var com_contorno := 0
	for comodo in Comodos.COMODOS:
		for ponto in Comodos.COMODOS[comodo]["pontos"]:
			if ponto["rect"] == Comodos.VOLTAR:
				continue
			var partes := Comodos.contorno_de(ponto)
			if partes.is_empty():
				_erro("%s/%s nao tem contorno" % [comodo, ponto["id"]])
				continue
			com_contorno += 1
			var caixa := Rect2((partes[0] as PackedVector2Array)[0], Vector2.ZERO)
			for parte in partes:
				if (parte as PackedVector2Array).size() < 3:
					_erro("%s/%s tem contorno com menos de 3 vertices" % [comodo, ponto["id"]])
				for p in parte:
					caixa = caixa.expand(p)
					if not tela.grow(0.01).has_point(p):
						_erro("%s/%s: vertice %s fora da tela" % [comodo, ponto["id"], p])
					if Comodos.VOLTAR.has_point(p):
						_erro("%s/%s: vertice %s na faixa de voltar" % [comodo, ponto["id"], p])
			# O rect e a caixa do contorno (o dela muda com o estagio: so ela fica
			# de fora desta conta).
			if ponto.has("contorno") and not (ponto["rect"] as Rect2).grow(0.6).encloses(caixa):
				_erro("%s/%s: o rect %s nao e a caixa do contorno %s" % [comodo, ponto["id"], ponto["rect"], caixa])
			# O miolo responde pelo ponto: o centro de um triangulo do contorno.
			var maior: PackedVector2Array = partes[0]
			for parte in partes:
				if (parte as PackedVector2Array).size() > maior.size():
					maior = parte
			var tri := Geometry2D.triangulate_polygon(maior)
			if tri.is_empty():
				_erro("%s/%s: o contorno nao se triangula (cruza a si mesmo?)" % [comodo, ponto["id"]])
				continue
			var miolo := (maior[tri[0]] + maior[tri[1]] + maior[tri[2]]) / 3.0
			var achado := Comodos.ponto_em(comodo, miolo)
			if achado.get("id", "") != ponto["id"]:
				_erro("%s/%s: o miolo %s responde por '%s'" % [comodo, ponto["id"], miolo, achado.get("id", "")])
	casa.queue_free()
	print("  %d objetos com contorno" % com_contorno)

func _todo_comodo_se_alcanca() -> void:
	print("\n2. todo comodo se alcanca")
	var visto := { "entrada": true }
	var fila := ["entrada"]
	while not fila.is_empty():
		var aqui: String = fila.pop_front()
		for ponto in Comodos.COMODOS[aqui]["pontos"]:
			if ponto.has("vai") and not visto.has(ponto["vai"]):
				visto[ponto["vai"]] = true
				fila.append(ponto["vai"])
	for comodo in Comodos.COMODOS:
		if not visto.has(comodo):
			_erro("nao se chega em %s partindo da entrada" % comodo)
		var volta := false
		for ponto in Comodos.COMODOS[comodo]["pontos"]:
			volta = volta or ponto.has("vai")
		if not volta:
			_erro("%s nao tem saida" % comodo)
	print("  %d de %d alcancaveis" % [visto.size(), Comodos.COMODOS.size()])

## Em tres pontos da partida: sem campanha (o dia 1 e a rua aberta direto), no
## meio dela, e com a cura em casa - em cada um os textos sao outros.
func _todo_ponto_responde() -> void:
	print("\n3. todo ponto responde")
	var quantos := 0
	for estado in ["sem campanha", "no meio da campanha", "com a cura"]:
		_limpar()
		match estado:
			"no meio da campanha":
				Travessia.dia = 5
				_campanha("cachaca", [AGUA_BENTA])
			"com a cura":
				Travessia.dia = 7
				_campanha("entrega", [], true)
				Travessia.tem_a_cura = true
		var casa := _uma_casa()
		for comodo in Comodos.COMODOS:
			casa.comodo = comodo
			for ponto in Comodos.COMODOS[comodo]["pontos"]:
				if ponto.has("vai"):
					continue
				casa._fechar_fala()
				casa._radio.fechar()
				casa._clicar(ponto)
				quantos += 1
				if ponto["id"] == "radio":
					if not casa._radio.aberto or casa._radio.falas.is_empty():
						_erro("%s: o radio nao abriu o painel" % estado)
					for linha in casa._radio.falas:
						if _tem_colchete(linha[1]):
							_erro("%s: o radio fala com colchete: %s" % [estado, linha[1]])
					continue
				if not casa._caixa.visible or casa._fala.text.is_empty():
					_erro("%s: %s/%s nao abriu fala nenhuma" % [estado, comodo, ponto["id"]])
				elif _tem_colchete(casa._fala.text):
					_erro("%s: %s/%s fala com colchete: %s" % [estado, comodo, ponto["id"], casa._fala.text])
		casa.free()
	_limpar()
	print("  %d cliques, todos com fala" % quantos)

## Fecha o radio aberto, clique a clique (cada linha leva um para completar e
## outro para passar). Devolve quantos cliques levou, ou -1 se nao fechou.
func _passar_o_radio(casa: Control) -> int:
	for i in 60:
		if not casa._radio.aberto:
			return i
		_clique(casa)
	return -1

func _o_quarto() -> void:
	print("\n4. o quarto")
	_limpar()
	Travessia.dia = 5
	var casa := _uma_casa()
	casa._fechar_fala()
	var hoje: int = Ela.estagio(5, Travessia.PRAZO_DA_CURA)
	if casa._desenho.estagio != hoje:
		_erro("no dia 5 o desenho esta no degrau %d, e nao no %d" % [casa._desenho.estagio, hoje])
	# Entrar mostra como ela esta, uma vez por noite.
	casa._ir("quarto")
	if not casa._caixa.visible or casa._fala.text != Ela.ESTADO[hoje]:
		_erro("entrar no quarto nao mostrou como ela esta hoje: %s" % casa._fala.text)
	if casa._escolhas.get_child_count() != 0:
		_erro("o texto de entrar no quarto veio com escolhas")
	_clique(casa)
	casa._ir("corredor")
	casa._fechar_fala()
	casa._ir("quarto")
	if casa._caixa.visible:
		_erro("voltar ao quarto na mesma noite repetiu o texto sozinho: %s" % casa._fala.text)
	# Clicar nela: o estado de novo, falar com ela e sair - e nada de exame.
	casa._ela()
	if casa._fala.text != Ela.ESTADO[hoje]:
		_erro("clicar nela nao mostrou como ela esta: %s" % casa._fala.text)
	for botao in casa._escolhas.get_children():
		if (botao as Button).text.to_lower().contains("examinar") or (botao as Button).text.contains("energia"):
			_erro("sobrou escolha de exame: %s" % (botao as Button).text)
		if (botao as Button).disabled:
			_erro("escolha apagada no quarto: %s" % (botao as Button).text)
	var falar := _botao(casa, Falas.FALAR_COM_ELA)
	if falar == null or _botao(casa, Falas.SAIR_DE_PERTO) == null:
		_erro("clicar nela nao oferece falar com ela e sair de perto")
	else:
		falar.pressed.emit()
		if casa._fala.text != Ela.CONVERSA[hoje]:
			_erro("falar com ela nao mostrou a conversa de hoje: %s" % casa._fala.text)
	for sobra in ["energia", "_pips"]:
		if sobra in casa:
			_erro("a casa ainda tem '%s', que era do exame" % sobra)
	if casa.has_method("_examinar"):
		_erro("a casa ainda tem o exame")
	if "close_up" in casa._desenho:
		_erro("o desenho ainda tem o close do exame")
	casa.free()
	_limpar()
	print("  entrar mostra o estado de hoje uma vez; clicar nela mostra de novo e oferece a conversa; sem exame nem energia")

func _a_noite_da_campanha() -> void:
	print("\n5. a noite da campanha")

	# --- sem campanha: a abertura fecha e nada mais.
	_limpar()
	var casa := _uma_casa()
	_clique(casa)
	if casa._caixa.visible or casa._radio.aberto:
		_erro("sem campanha, fechar a abertura abriu outra coisa: %s" % casa._fala.text)
	if Travessia.campanha_avisos.has("transmissao"):
		_erro("a transmissao foi marcada sem campanha")
	if casa.falta_ve_la():
		_erro("sem campanha a casa cobra ver ela")
	casa.free()

	# --- a primeira noite (o tutorial acabou hoje): e dela, sem doutor.
	_campanha("farmacia")
	Travessia.campanha_avisos.erase("viu_ela")
	casa = _uma_casa()
	if not casa._fala.text.begins_with("Dia 1."):
		_erro("a noite nao abriu com a linha do dia: %s" % casa._fala.text)
	if not casa._fala.text.ends_with(Falas.AINDA_NAO_A_VIU):
		_erro("a primeira noite nao abre apontando o quarto: %s" % casa._fala.text)
	_clique(casa)
	if casa._radio.aberto or casa._caixa.visible:
		_erro("na primeira noite alguma coisa tocou depois da abertura (a transmissao so vem depois da farmacia)")
	if Travessia.campanha_avisos.has("transmissao"):
		_erro("a transmissao ficou marcada na primeira noite")
	casa._sofa()
	if casa._fala.text != Falas.SOFA_ANTES_DE_VE_LA or _botao(casa, "Dormir") != null:
		_erro("na primeira noite o sofa deixa dormir sem ver ela: %s" % casa._fala.text)
	_clique(casa)
	casa._ir("quarto")
	if casa._fala.text != Falas.PRIMEIRA_VISITA:
		_erro("a primeira visita ao quarto nao tem o texto dela: %s" % casa._fala.text)
	if not Travessia.campanha_avisos.has("viu_ela") or casa.falta_ve_la():
		_erro("a primeira visita nao ficou marcada")
	_clique(casa)
	casa._ir("corredor")
	casa._fechar_fala()
	casa._sofa()
	if _botao(casa, "Dormir") == null:
		_erro("depois de ver ela o sofa ainda nao deixa dormir: %s" % casa._fala.text)
	casa.free()
	# A palavra inteira: "curativo" nao e "cura".
	var palavra := RegEx.new()
	for fala in [Falas.AINDA_NAO_A_VIU, Falas.SOFA_ANTES_DE_VE_LA, Falas.PRIMEIRA_VISITA]:
		for proibida in ["doutor", "cura", "farias", "hospital"]:
			palavra.compile("\\b%s\\b" % proibida)
			if palavra.search((fala as String).to_lower()) != null:
				_erro("um texto da primeira noite ja fala de '%s': %s" % [proibida, fala])
	# O texto diz o prazo por extenso: se o prazo mudar, ele muda junto.
	if Falas.DIAS_DO_PRAZO_NO_TEXTO != Travessia.PRAZO_DA_CURA:
		_erro("os textos dizem %d dias de prazo e o Travessia tem %d: acertar Falas.PRIMEIRA_VISITA e a manha da farmacia" % [
			Falas.DIAS_DO_PRAZO_NO_TEXTO, Travessia.PRAZO_DA_CURA])

	# --- a farmacia nao fechou no dia 2: a transmissao espera.
	Travessia.dia = 2
	casa = _uma_casa()
	if casa._fala.text.contains(Falas.AINDA_NAO_A_VIU):
		_erro("ja tendo visto ela, a noite ainda abre apontando o quarto")
	_clique(casa)
	if casa._radio.aberto:
		_erro("a transmissao tocou com a farmacia por fazer")
	casa.free()

	# --- a farmacia fechou: a transmissao toca sozinha, no painel do radio.
	_campanha("farmacia", [], true)
	casa = _uma_casa()
	_clique(casa)
	if not casa._radio.aberto or casa._radio.falas != Falas.TRANSMISSAO:
		_erro("na noite em que a farmacia fechou, a transmissao nao tocou depois da abertura")
	if casa._caixa.visible:
		_erro("a transmissao abriu a caixa comum, e nao o painel do radio")
	if not Travessia.campanha_avisos.has("transmissao"):
		_erro("a transmissao tocou e nao ficou marcada")
	if casa._radio.quem_fala() != "":
		_erro("a transmissao nao abre pela narracao")
	var cliques := _passar_o_radio(casa)
	if cliques != Falas.TRANSMISSAO.size() * 2:
		_erro("a transmissao de %d linhas fechou em %d cliques (um completa, outro passa)" % [Falas.TRANSMISSAO.size(), cliques])
	if casa._caixa.visible:
		_erro("fechar a transmissao abriu outra fala")
	casa.free()
	var doutor_fala := false
	for linha in Falas.TRANSMISSAO:
		doutor_fala = doutor_fala or linha[0] == Falas.QUEM_E_O_DOUTOR
	if not doutor_fala:
		_erro("na transmissao o doutor nao fala")

	# --- na manha seguinte a missao e o hospital: ela nao toca de novo.
	Travessia.dia = 3
	_campanha("hospital")
	casa = _uma_casa()
	_clique(casa)
	if casa._radio.aberto:
		_erro("a transmissao tocou de novo na noite seguinte")
	casa.free()
	# A rede: o hospital virou a missao sem ela ter tocado.
	Travessia.campanha_avisos.erase("transmissao")
	casa = _uma_casa()
	_clique(casa)
	if not casa._radio.aberto:
		_erro("com o hospital por fazer e a transmissao sem tocar, ela nao tocou")
	casa.free()

	# --- o painel: retrato e voz para quem fala, e todo texto e [quem, linha].
	var constantes: Dictionary = (Falas as Script).get_script_constant_map()
	var painel := preload("res://casa/painel_do_radio.gd")
	for nome in constantes:
		if not (nome as String).begins_with("RADIO_") and nome != "TRANSMISSAO":
			continue
		for fala in _as_falas_de_radio(constantes[nome]):
			if (fala as Array).is_empty():
				_erro("%s tem uma fala vazia" % nome)
			for linha in fala:
				if not linha is Array or (linha as Array).size() != 2 or (linha[1] as String).is_empty():
					_erro("%s: linha fora do molde de quem e texto: %s" % [nome, linha])
					continue
				var quem: String = linha[0]
				if quem == "":
					continue
				if not painel.RETRATOS.has(quem) or not ResourceLoader.exists(painel.RETRATOS[quem]):
					_erro("%s: '%s' fala no radio e nao tem retrato" % [nome, quem])
				if not painel.VOZES.has(quem):
					_erro("%s: '%s' fala no radio e nao tem voz" % [nome, quem])

	# --- o radio, conforme o ponto da campanha.
	var radios := {}
	_limpar()
	casa = _uma_casa()
	radios["sem campanha"] = casa.o_radio_diz()
	if radios["sem campanha"] != Falas.RADIO_ESTATICA:
		_erro("sem campanha o radio nao e so estatica")
	_campanha("farmacia")
	radios["so o antonio"] = casa.o_radio_diz()
	if not radios["so o antonio"] in Falas.RADIO_SO_O_ANTONIO:
		_erro("antes da transmissao o radio nao e so o Antonio")
	for fala in Falas.RADIO_SO_O_ANTONIO:
		for linha in fala:
			if linha[0] == Falas.QUEM_E_O_DOUTOR or (linha[1] as String).to_lower().contains("cura"):
				_erro("o radio de antes da transmissao ja tem o doutor ou a cura: %s" % [linha])
	Travessia.campanha_avisos["transmissao"] = true
	_campanha("farmacia", [], true)
	radios["antes do doutor"] = casa.o_radio_diz()
	if not radios["antes do doutor"] in Falas.RADIO_ANTES_DO_DOUTOR:
		_erro("na noite da transmissao o radio clicado nao toca a gravacao do doutor")
	_campanha("hospital")
	if not casa.o_radio_diz() in Falas.RADIO_ANTES_DO_DOUTOR:
		_erro("com o hospital por fazer o radio nao toca a gravacao do doutor")
	_campanha("hospital", [], true)
	radios["os dois, noite 1"] = casa.o_radio_diz()
	if radios["os dois, noite 1"] != Falas.RADIO_DOS_DOIS[0]:
		_erro("na noite em que conheceu o doutor o radio nao e o primeiro dos dois")
	_campanha("cachaca", [AGUA_BENTA])
	radios["os dois, noite 2"] = casa.o_radio_diz()
	_campanha("melancia", [AGUA_BENTA, CACHACA])
	radios["os dois, noite 3"] = casa.o_radio_diz()
	if radios["os dois, noite 3"] != Falas.RADIO_DOS_DOIS[Falas.RADIO_DOS_DOIS.size() - 1]:
		_erro("com dois ingredientes em casa o radio nao e o ultimo dos dois")
	_campanha("melancia", [AGUA_BENTA, CACHACA, MELANCIA], true)
	radios["vespera"] = casa.o_radio_diz()
	if radios["vespera"] != Falas.RADIO_VESPERA:
		_erro("com os tres ingredientes em casa o radio nao e o da vespera")
	_campanha("entrega", [], true)
	Travessia.tem_a_cura = true
	radios["com a cura"] = casa.o_radio_diz()
	if radios["com a cura"] != Falas.RADIO_COM_A_CURA:
		_erro("com a cura em casa o radio nao e o da cura")
	var vistos := {}
	for estado in radios:
		if vistos.has(radios[estado]):
			_erro("o radio diz o mesmo em '%s' e em '%s'" % [vistos[radios[estado]], estado])
		vistos[radios[estado]] = estado
	# Clicado, e isso que o painel toca - e fecha clicando.
	casa.comodo = "sala_tv"
	casa._fechar_fala()
	casa._clicar({ "id": "radio" })
	if not casa._radio.aberto or casa._radio.falas != Falas.RADIO_COM_A_CURA:
		_erro("clicar no radio nao abriu o painel com o que o radio diz")
	if casa._caixa.visible:
		_erro("clicar no radio abriu a caixa comum")
	if _passar_o_radio(casa) < 0:
		_erro("o painel do radio nao fechou clicando")
	casa.free()

	# --- a bancada: o texto e o desenho mostram o que ja chegou.
	_limpar()
	casa = _uma_casa()
	if casa.a_bancada_diz() != Falas.BANCADA_VAZIA:
		_erro("sem campanha a bancada nao e a vazia")
	_campanha("farmacia")
	if casa.a_bancada_diz() != Falas.BANCADA_SEM_RECEITA:
		_erro("antes do doutor a bancada ja fala de receita")
	_campanha("agua_benta")
	var sem_nada: String = casa.a_bancada_diz()
	for nome in ["a água benta", "a cachaça do Zé", "a melancia"]:
		if not sem_nada.contains(nome):
			_erro("com a receita e nada em casa, a bancada nao diz que falta %s: %s" % [nome, sem_nada])
	_campanha("melancia", [CACHACA, AGUA_BENTA])
	var com_dois: String = casa.a_bancada_diz()
	if not com_dois.contains("Na bancada: a água benta e a cachaça do Zé.") or not com_dois.contains("Falta: a melancia."):
		_erro("com dois ingredientes a bancada diz: %s" % com_dois)
	casa._atualizar()
	if casa._desenho.ingredientes.size() != 2 or not CACHACA in casa._desenho.ingredientes:
		_erro("o desenho da bancada nao recebeu os dois ingredientes: %s" % [casa._desenho.ingredientes])
	_campanha("entrega", [AGUA_BENTA, CACHACA, MELANCIA])
	if casa.a_bancada_diz() != Falas.BANCADA_COMPLETA:
		_erro("com os tres a bancada nao e a completa")
	_campanha("entrega", [])
	if casa.a_bancada_diz() != Falas.BANCADA_DEPOIS_DA_ENTREGA:
		_erro("com os ingredientes ja no doutor e a cura perdida, a bancada diz: %s" % casa.a_bancada_diz())
	Travessia.tem_a_cura = true
	if casa.a_bancada_diz() != Falas.BANCADA_COM_A_CURA:
		_erro("com a cura a bancada nao e a da cura")
	for nome in Comodos.INGREDIENTES_NA_BANCADA:
		if not nome in Travessia.INGREDIENTES:
			_erro("a bancada tem lugar para '%s', que nao e ingrediente" % nome)
		if not Rect2(Vector2.ZERO, Comodos.TELA).has_point(Comodos.INGREDIENTES_NA_BANCADA[nome]):
			_erro("o lugar de '%s' na bancada sai da tela" % nome)
	for nome in Travessia.INGREDIENTES:
		if not Comodos.INGREDIENTES_NA_BANCADA.has(nome):
			_erro("'%s' nao tem lugar na bancada" % nome)
		if not Falas.NOME_NA_FRASE.has(nome):
			_erro("'%s' nao tem nome de frase" % nome)

	# --- a geladeira, a TV e a foto.
	_limpar()
	if casa.a_geladeira_diz() != Falas.GELADEIRA_VAZIA:
		_erro("sem a melancia a geladeira nao esta vazia")
	_campanha("entrega", [AGUA_BENTA, CACHACA, MELANCIA])
	if casa.a_geladeira_diz() != Falas.GELADEIRA_COM_A_MELANCIA:
		_erro("com a melancia em casa a geladeira nao fala dela")
	_limpar()
	if casa.a_tv_diz() != Falas.TV[0]:
		_erro("no dia 1 a TV nao da o primeiro boletim")
	Travessia.dia = 4
	if casa.a_tv_diz() != Falas.TV[3]:
		_erro("no dia 4 a TV nao da o quarto boletim")
	Travessia.dia = 99
	if casa.a_tv_diz() != Falas.TV[Falas.TV.size() - 1]:
		_erro("depois do ultimo boletim a TV nao fica no ultimo")
	if Falas.TV.size() < Travessia.PRAZO_DA_CURA:
		_erro("a TV tem %d boletins para %d dias de prazo" % [Falas.TV.size(), Travessia.PRAZO_DA_CURA])
	# Nenhum boletim fala de "hoje" pelo numero do dia (01/12/2026: o da missa
	# dizia "os que estavam la hoje" na noite do dia 7, e o Joao tinha ido ao
	# bar). O que fala de hoje so sai se ele entrou na igreja hoje.
	Travessia.lugares_de_hoje.clear()
	for dia in range(1, Travessia.PRAZO_DA_CURA + 3):
		Travessia.dia = dia
		if "hoje" in casa.a_tv_diz().to_lower():
			_erro("no dia %d, sem ele ter ido a lugar nenhum, a TV fala de hoje: %s" % [dia, casa.a_tv_diz()])
	Travessia.lugares_de_hoje.append("Bar do Zé")
	Travessia.dia = 7
	if "hoje" in casa.a_tv_diz().to_lower():
		_erro("na noite em que ele foi ao bar a TV fala de hoje: %s" % casa.a_tv_diz())
	Travessia.lugares_de_hoje.append(Campanha.NOME_DA_IGREJA)
	if casa.a_tv_diz() != Falas.TV_DA_MISSA:
		_erro("na noite em que ele entrou na igreja a TV nao da o boletim da missa: %s" % casa.a_tv_diz())
	if Falas.LUGAR_DA_MISSA != Campanha.NOME_DA_IGREJA:
		_erro("o lugar da missa na casa ('%s') nao e o nome da igreja no mapa ('%s')" % [Falas.LUGAR_DA_MISSA, Campanha.NOME_DA_IGREJA])
	Travessia.lugares_de_hoje.clear()
	casa.free()

	# --- a abertura: o que entrou pela porta, ou o que ficou na rua.
	_limpar()
	casa = _uma_casa()
	if casa.o_que_voltou() != Falas.VOLTOU_SEM_NADA:
		_erro("de mao vazia a noite nao diz que nao veio nada")
	_campanha("agua_benta", [AGUA_BENTA], true)
	Travessia.chegou_hoje.append(AGUA_BENTA)
	if casa.o_que_voltou() != Falas.VOLTOU_COM % "a água benta":
		_erro("com a agua benta a noite diz: %s" % casa.o_que_voltou())
	_limpar()
	_campanha("entrega", [AGUA_BENTA, CACHACA, MELANCIA])
	for ingrediente in Travessia.INGREDIENTES:
		Travessia.chegou_hoje.append(ingrediente)
	if casa.o_que_voltou() != Falas.VOLTOU_COM_OS_INGREDIENTES:
		_erro("voltando com os tres a noite diz: %s" % casa.o_que_voltou())
	Travessia.chegou_hoje.clear()
	Travessia.chegou_hoje.append(Travessia.CURA)
	if casa.o_que_voltou() != Falas.VOLTOU_COM_A_CURA:
		_erro("com a cura a noite diz: %s" % casa.o_que_voltou())
	_limpar()
	_campanha("farmacia", [], true)
	if casa.o_que_voltou() != Falas.VOLTOU_DA_FARMACIA:
		_erro("com a farmacia feita a noite diz: %s" % casa.o_que_voltou())
	_campanha("hospital", [], true)
	if casa.o_que_voltou() != Falas.VOLTOU_DO_HOSPITAL:
		_erro("com o hospital feito a noite diz: %s" % casa.o_que_voltou())
	_limpar()
	_campanha("melancia", [AGUA_BENTA, CACHACA])
	Travessia.fim_do_dia = Travessia.FimDoDia.SEM_VIDA
	if casa.o_que_voltou() != Falas.FICOU_NA_RUA_NADA:
		_erro("caindo de mao vazia a noite diz: %s" % casa.o_que_voltou())
	Travessia.ficou_na_rua.append(MELANCIA)
	if casa.o_que_voltou() != Falas.FICOU_NA_RUA % "a melancia":
		_erro("caindo com a melancia a noite diz: %s" % casa.o_que_voltou())
	casa.free()
	_limpar()
	print("  a primeira noite e dela, a transmissao toca uma vez depois da farmacia, o radio tem %d falas diferentes, a bancada e a abertura acompanham" % radios.size())

## **A tela de queda** (01/12/2026, Joao: "hoje eu morro e surjo na casa do
## nada, o que aconteceu? ou o jogo so volta pra antes de eu morrer?"). O dia
## que acaba a forca passa por ela antes de a casa abrir, e ela diz o que
## aconteceu e o que custou: o dia, o que ficou na rua, o que continua com
## ele, a missao e o prazo. Aqui se confere o texto em cada caso; o caminho
## inteiro (cair, a tela, o E, a casa) e do robo da partida.
func _a_queda() -> void:
	print("\n5b. a tela de queda")
	_limpar()
	if Travessia.cena_do_fim_do_dia(Travessia.FimDoDia.PELA_PORTA) != Travessia.CENA_DA_CASA:
		_erro("quem entra pela porta nao vai direto para a casa")
	for motivo in [Travessia.FimDoDia.SEM_VIDA, Travessia.FimDoDia.AMANHECEU_NA_RUA]:
		if Travessia.cena_do_fim_do_dia(motivo) != Travessia.CENA_DA_QUEDA:
			_erro("o dia que acaba a forca (motivo %d) nao passa pela tela de queda" % motivo)
	if not ResourceLoader.exists(Travessia.CENA_DA_QUEDA):
		_erro("a cena da queda nao existe: %s" % Travessia.CENA_DA_QUEDA)
		return
	var queda: Control = (load(Travessia.CENA_DA_QUEDA) as PackedScene).instantiate()
	add_child(queda)
	if not queda.has_method("custos"):
		_erro("a tela de queda nao compilou (queda.gd) - ver os erros acima")
		queda.free()
		return
	if queda.pronta():
		_erro("a tela de queda aceita seguir no mesmo quadro em que abre (quem cai esta apertando tudo)")

	# Caiu no dia 5 com a cachaca na mochila e a missao por fechar.
	_campanha("cachaca", [AGUA_BENTA])
	Travessia.dia = 5
	Travessia.fim_do_dia = Travessia.FimDoDia.SEM_VIDA
	Travessia.ficou_na_rua.append(CACHACA)
	var texto := _o_texto_da_queda(queda)
	if queda.titulo() != Queda.TITULO_SEM_VIDA or queda.relato() != Queda.RELATO_SEM_VIDA:
		_erro("caindo, a tela de queda abre com: %s" % queda.titulo())
	for trecho in [Queda.O_DIA_FOI_GASTO % 5, "a cachaça do Zé", Queda.O_QUE_CONTINUA, Queda.A_MISSAO_REPETE, Queda.FALTAM_DIAS % 5]:
		if not trecho in texto:
			_erro("caindo no dia 5 com a cachaca, a tela de queda nao diz '%s': %s" % [trecho, texto])

	# Caiu no dia da entrega com os tres na mochila: eles ja eram da bancada, e
	# amanha a campanha poe de novo na mochila. Nem a queda nem a casa podem
	# mandar buscar de novo (02/12/2026).
	_campanha("entrega", [AGUA_BENTA, CACHACA, MELANCIA])
	Travessia.dia = 8
	Travessia.fim_do_dia = Travessia.FimDoDia.SEM_VIDA
	Travessia.ficou_na_rua.clear()
	Travessia.ficou_na_rua.append_array([AGUA_BENTA, CACHACA, MELANCIA])
	texto = _o_texto_da_queda(queda)
	if not Falas.INGREDIENTES_A_SALVO in texto or "buscar de novo" in texto:
		_erro("caindo no dia da entrega, a tela de queda manda buscar os ingredientes de novo: %s" % texto)
	var casa: Control = CENA_DA_CASA.instantiate()
	if casa.o_que_voltou() != Falas.INGREDIENTES_A_SALVO:
		_erro("caindo no dia da entrega, a casa diz: %s" % casa.o_que_voltou())
	casa.free()
	Travessia.ficou_na_rua.clear()

	# Amanheceu na rua de mao vazia, com a missao ja fechada, na vespera do prazo.
	Travessia.fim_do_dia = Travessia.FimDoDia.AMANHECEU_NA_RUA
	Travessia.ficou_na_rua.clear()
	Travessia.missao_feita = true
	Travessia.dia = Travessia.PRAZO_DA_CURA - 1
	texto = _o_texto_da_queda(queda)
	if queda.titulo() != Queda.TITULO_NA_RUA or queda.relato() != Queda.RELATO_NA_RUA:
		_erro("amanhecendo na rua, a tela de queda abre com: %s" % queda.titulo())
	for trecho in [Queda.NADA_NA_MOCHILA, Queda.A_MISSAO_VALE, Queda.FALTA_UM_DIA]:
		if not trecho in texto:
			_erro("amanhecendo na rua na vespera do prazo, a tela de queda nao diz '%s': %s" % [trecho, texto])
	Travessia.dia = Travessia.PRAZO_DA_CURA
	if not Queda.ERA_O_ULTIMO_DIA in _o_texto_da_queda(queda):
		_erro("no ultimo dia a tela de queda nao diz que era o ultimo")

	# Sem campanha (o dia 1, o tutorial) nao ha missao para repetir.
	_limpar()
	Travessia.fim_do_dia = Travessia.FimDoDia.SEM_VIDA
	texto = _o_texto_da_queda(queda)
	if Queda.A_MISSAO_REPETE in texto or Queda.A_MISSAO_VALE in texto:
		_erro("sem campanha a tela de queda fala de missao: %s" % texto)
	if _tem_colchete(texto) or _tem_colchete(queda.relato()):
		_erro("a tela de queda tem texto entre colchetes")
	queda.free()
	_limpar()
	print("  caindo ou amanhecendo na rua, a tela diz o dia gasto, o que ficou, o que continua, a missao e o prazo")

func _o_texto_da_queda(queda: Control) -> String:
	var linhas := PackedStringArray()
	for linha in queda.custos():
		if String(linha[1]).strip_edges().is_empty():
			_erro("a tela de queda tem uma linha vazia")
		linhas.append(String(linha[1]))
	return " | ".join(linhas)

## As falas de radio dentro de uma constante: ela mesma, se ja e uma lista de
## [quem, linha], ou cada uma das de dentro (as que tem uma por noite).
func _as_falas_de_radio(valor: Variant) -> Array:
	var lista := valor as Array
	if lista.is_empty():
		return [lista]
	var primeira: Variant = lista[0]
	if primeira is Array and not (primeira as Array).is_empty() and (primeira as Array)[0] is String:
		return [lista]
	return lista

func _a_cura() -> void:
	print("\n6. a cura")
	# Sem ela: o quarto so mostra, o sofa so dorme.
	_limpar()
	_campanha("melancia", [AGUA_BENTA, CACHACA])
	var casa := _uma_casa()
	casa._ela()
	if _botao(casa, Falas.DAR_A_CURA) != null:
		_erro("sem a cura o quarto oferece dar a cura")
	casa._sofa()
	if _botao(casa, Falas.DAR_A_CURA) != null or _botao(casa, "Dormir") == null:
		_erro("sem a cura o sofa nao oferece so dormir")
	if casa.oferece_terminar_a_cura():
		_erro("a casa oferece a cura sem ela ter chegado")
	casa.free()

	# Com ela: o quarto oferece, e dar leva a vitoria.
	_campanha("entrega", [], true)
	Travessia.tem_a_cura = true
	casa = _uma_casa()
	casa.comodo = "quarto"
	casa._ela()
	var dar := _botao(casa, Falas.DAR_A_CURA)
	if dar == null or dar.disabled:
		_erro("com a cura em casa o quarto nao oferece dar a cura")
	else:
		dar.pressed.emit()
		if casa._fala.text != Falas.CURA_DADA:
			_erro("dar a cura nao mostrou o texto dela: %s" % casa._fala.text)
		Travessia.desfecho = Travessia.Desfecho.PRAZO_ESGOTADO
		_sem_ser_a_cena_atual(_clique.bind(casa))
		if Travessia.desfecho != Travessia.Desfecho.VITORIA:
			_erro("fechar o texto da cura nao levou a vitoria")
	casa.free()

	# Do sofa: nao se dorme com a cura no bolso, e dar a cura leva ao quarto.
	casa = _uma_casa()
	casa.comodo = "sala_sofa"
	casa._fechar_fala()
	casa._sofa()
	if casa._fala.text != Falas.SOFA_COM_A_CURA:
		_erro("com a cura o sofa diz: %s" % casa._fala.text)
	if _botao(casa, "Dormir") != null:
		_erro("com a cura em casa o sofa ainda oferece dormir")
	dar = _botao(casa, Falas.DAR_A_CURA)
	if dar == null or _botao(casa, "Ainda não") == null:
		_erro("com a cura o sofa nao oferece 'dar a cura' e 'ainda nao'")
	else:
		dar.pressed.emit()
		if casa.comodo != "quarto" or casa._fala.text != Falas.CURA_DADA:
			_erro("dar a cura pelo sofa nao levou ao quarto e ao texto dela")
	casa.free()

	# O prazo: sem a cura no ultimo dia, dormir e a derrota; com ela, a vitoria
	# vem antes do prazo.
	_limpar()
	_campanha("melancia", [AGUA_BENTA, CACHACA])
	Travessia.dia = Travessia.PRAZO_DA_CURA
	casa = _uma_casa()
	casa._sofa()
	if not casa._fala.text.contains("último dia"):
		_erro("no ultimo dia o sofa nao avisa que dormir acaba a partida")
	Travessia.desfecho = Travessia.Desfecho.VITORIA
	_sem_ser_a_cena_atual(casa.encerrar_a_noite)
	if Travessia.desfecho != Travessia.Desfecho.PRAZO_ESGOTADO:
		_erro("sem a cura no ultimo dia, dormir nao levou a derrota")
	Travessia.tem_a_cura = true
	Travessia.desfecho = Travessia.Desfecho.PRAZO_ESGOTADO
	_sem_ser_a_cena_atual(casa.encerrar_a_noite)
	if Travessia.desfecho != Travessia.Desfecho.VITORIA:
		_erro("com a cura no ultimo dia, a vitoria nao veio antes do prazo")
	casa.free()
	_limpar()
	print("  o quarto e o sofa dao a cura quando ela chegou, e o prazo so vale sem ela")

## O colchete era a marca do texto que faltava ("[O que o noticiario diz e da
## equipe de narrativa.]"). Tres lugares: os textos escritos (falas_da_casa.gd
## e os textos dela), e o proprio codigo da casa, que e onde eles moravam.
func _nenhum_colchete() -> void:
	print("\n7. nenhum texto com colchete")
	var textos := 0
	var constantes: Dictionary = (Falas as Script).get_script_constant_map()
	for nome in constantes:
		for texto in _os_textos_de(constantes[nome]):
			textos += 1
			if _tem_colchete(texto):
				_erro("falas_da_casa.gd, %s: %s" % [nome, texto])
	for texto in Ela.ESTADO + Ela.CONVERSA:
		textos += 1
		if _tem_colchete(texto):
			_erro("um texto dela: %s" % texto)
	var literais := 0
	for arquivo in ["res://casa/casa.gd", "res://casa/comodos.gd", "res://casa/painel_do_radio.gd"]:
		for literal in _literais_de(arquivo):
			literais += 1
			if _tem_colchete(literal):
				_erro("%s tem texto com colchete: %s" % [arquivo, literal])
	if textos == 0 or literais == 0:
		_erro("nao achei texto para conferir (%d escritos, %d no codigo)" % [textos, literais])
	print("  %d textos escritos e %d textos no codigo da casa, nenhum com colchete" % [textos, literais])

func _tem_colchete(texto: String) -> bool:
	return texto.contains("[") or texto.contains("]")

## Todo texto dentro de um valor: ele mesmo, ou os de dentro da lista ou do
## dicionario.
func _os_textos_de(valor: Variant) -> Array:
	var textos: Array = []
	if valor is String:
		textos.append(valor)
	elif valor is Array:
		for dentro in valor:
			textos.append_array(_os_textos_de(dentro))
	elif valor is Dictionary:
		for chave in valor:
			textos.append_array(_os_textos_de(valor[chave]))
	return textos

## Os textos entre aspas das linhas de codigo de um arquivo (comentario nao
## conta: e nele que a historia dos colchetes esta contada).
func _literais_de(arquivo: String) -> Array:
	var literais: Array = []
	var fonte := FileAccess.get_file_as_string(arquivo)
	var aspas := RegEx.new()
	aspas.compile("\"((?:[^\"\\\\]|\\\\.)*)\"")
	for linha in fonte.split("\n"):
		var codigo := linha.strip_edges()
		if codigo.begins_with("#"):
			continue
		for achado in aspas.search_all(codigo):
			literais.append(achado.get_string(1))
	return literais

func _o_estagio_dela() -> void:
	print("\n8. o estagio dela")
	var prazo := Travessia.PRAZO_DA_CURA
	var primeiro := Ela.estagio(1, prazo)
	var ultimo := Ela.estagio(prazo, prazo)
	if primeiro != 0:
		_erro("no dia 1 ela ja esta no estagio %d" % primeiro)
	if ultimo != Ela.ESTAGIOS - 1:
		_erro("no ultimo dia ela esta no estagio %d, e nao no ultimo" % ultimo)
	var anterior := 0
	var dias_por_estagio := {}
	var comeco_do_ultimo := 0
	for dia in range(1, prazo + 1):
		var e := Ela.estagio(dia, prazo)
		if e < anterior:
			_erro("o estagio voltou no dia %d" % dia)
		if e > anterior + 1:
			_erro("o estagio pulou de %d para %d no dia %d" % [anterior, e, dia])
		anterior = e
		dias_por_estagio[e] = dias_por_estagio.get(e, 0) + 1
		if e == Ela.ESTAGIOS - 1 and comeco_do_ultimo == 0:
			comeco_do_ultimo = dia
	for e in Ela.ESTAGIOS:
		if not dias_por_estagio.has(e):
			_erro("em %d dias de prazo ela nunca passa pelo estagio %d" % [prazo, e])
	# O primeiro degrau e ela "ainda bem": so a noite do choque (01/12/2026).
	if dias_por_estagio.get(0, 0) != 1:
		_erro("o primeiro degrau dura %d dias: era para ser so o dia 1" % dias_por_estagio.get(0, 0))
	# O ultimo degrau e o fim do prazo chegando: no maximo a fatia dele (o
	# prazo pelos degraus, arredondado para baixo). A conta de antes de
	# 30/11/2026 dava tres dias de dez.
	var fatia := maxi(1, floori(prazo / float(Ela.ESTAGIOS)))
	if dias_por_estagio.get(Ela.ESTAGIOS - 1, 0) > fatia:
		_erro("o ultimo estagio comeca no dia %d de %d e dura %d dias: cedo demais (no maximo %d)" % [
			comeco_do_ultimo, prazo, dias_por_estagio[Ela.ESTAGIOS - 1], fatia])
	if Ela.ESTADO.size() != Ela.ESTAGIOS or Ela.CONVERSA.size() != Ela.ESTAGIOS:
		_erro("ela tem %d textos de estado e %d conversas para %d degraus" % [Ela.ESTADO.size(), Ela.CONVERSA.size(), Ela.ESTAGIOS])
	var vistos := {}
	for texto in Ela.ESTADO + Ela.CONVERSA:
		if vistos.has(texto):
			_erro("dois degraus dela com o mesmo texto: %s" % texto)
		vistos[texto] = true
	_o_desenho_dela()
	var quantos := PackedStringArray()
	for e in Ela.ESTAGIOS:
		quantos.append(str(dias_por_estagio.get(e, 0)))
	print("  estagio 0 no dia 1, %d no dia %d; o ultimo comeca no dia %d; dias em cada estagio: %s" % [
		ultimo, prazo, comeco_do_ultimo, ", ".join(quantos)])

## A folha dela (design/desenhar_ela.js): uma linha por degrau, todos os
## quadros que a animacao pede, e os pulsos de cada um, que e de onde saem
## as correntes. E a animacao: em qualquer instante o quadro existe, ela
## comeca olhando para fora e acaba olhando para quem entrou, e em todo
## degrau respira, pisca e puxa.
func _o_desenho_dela() -> void:
	if not ResourceLoader.exists(Desenho.FOLHA_DELA) or not FileAccess.file_exists(Desenho.DADOS_DELA):
		_erro("falta a folha dela (%s e %s): rodar design/desenhar_ela.js e importar" % [Desenho.FOLHA_DELA, Desenho.DADOS_DELA])
		return
	var dados = JSON.parse_string(FileAccess.get_file_as_string(Desenho.DADOS_DELA))
	if not dados is Dictionary:
		_erro("%s nao se le" % Desenho.DADOS_DELA)
		return
	var quadros := int(dados["quadros"])
	if int(dados["degraus"]) != Ela.ESTAGIOS or (dados["pulsos"] as Array).size() != Ela.ESTAGIOS:
		_erro("a folha dela tem %d degraus e ela tem %d" % [int(dados["degraus"]), Ela.ESTAGIOS])
		return
	var folha: Texture2D = load(Desenho.FOLHA_DELA)
	var esperado := Vector2i(int(dados["largura"]) * quadros, int(dados["altura"]) * Ela.ESTAGIOS)
	if Vector2i(folha.get_size()) != esperado:
		_erro("a folha dela tem %s e os dados dizem %s" % [folha.get_size(), esperado])
	for tabela in [Desenho.FOLEGO, Desenho.DEMORA_A_OLHAR, Desenho.PUXA_A_CADA, Desenho.PUXA_POR, Desenho.PISCA_A_CADA, Desenho.TREMOR]:
		if (tabela as Array).size() != Ela.ESTAGIOS:
			_erro("uma tabela da animacao dela tem %d entradas para %d degraus" % [(tabela as Array).size(), Ela.ESTAGIOS])
			return
	var imagem := folha.get_image()
	for e in Ela.ESTAGIOS:
		if (dados["pulsos"][e] as Array).size() != quadros:
			_erro("o degrau %d tem pulsos para %d quadros de %d" % [e, (dados["pulsos"][e] as Array).size(), quadros])
			continue
		if Desenho.quadro_dela(e, 0.0) > 1:
			_erro("no degrau %d ela nao comeca olhando para fora" % e)
		var vistos := {}
		for passo in 4000:
			var quadro := Desenho.quadro_dela(e, passo * 0.05)
			if quadro < 0 or quadro >= quadros:
				_erro("no degrau %d, aos %.2f s, a animacao pede o quadro %d de %d" % [e, passo * 0.05, quadro, quadros])
				break
			vistos[quadro] = true
		for quadro in quadros:
			if not vistos.has(quadro):
				_erro("no degrau %d a animacao nunca mostra o quadro %d" % [e, quadro])
			# Nenhum quadro vazio na folha.
			var regiao := imagem.get_region(Rect2i(quadro * int(dados["largura"]), e * int(dados["altura"]), int(dados["largura"]), int(dados["altura"])))
			if regiao.is_invisible():
				_erro("o quadro %d do degrau %d esta vazio na folha" % [quadro, e])
	# Os degraus sao diferentes na folha: o quadro parado de um nao e o do outro.
	var parados := {}
	for e in Ela.ESTAGIOS:
		var parado := imagem.get_region(Rect2i(3 * int(dados["largura"]), e * int(dados["altura"]), int(dados["largura"]), int(dados["altura"])))
		var marca := parado.get_data().hex_encode().md5_text()
		if parados.has(marca):
			_erro("os degraus %d e %d dela tem o mesmo desenho" % [parados[marca], e])
		parados[marca] = e
	print("  a folha dela: %d degraus x %d quadros de %d x %d; em todo degrau ela vira, respira, pisca e puxa" % [
		Ela.ESTAGIOS, quadros, int(dados["largura"]), int(dados["altura"])])

func _toda_tela_tem_foto() -> void:
	print("\n9. toda tela tem foto")
	var tamanho := Vector2i(Comodos.TELA * 4.0)
	var fotos := 0
	var do_quarto := {}
	for comodo in Comodos.COMODOS:
		# O quarto tem uma foto por degrau dela (01/12/2026), e todas diferentes.
		for degrau in (Ela.ESTAGIOS if comodo == "quarto" else 1):
			var arte: String = Desenho.foto_de(comodo, degrau)
			if not ResourceLoader.exists(arte):
				_erro("%s nao tem foto (%s)" % [comodo, arte])
				continue
			var foto: Texture2D = load(arte)
			fotos += 1
			if Vector2i(foto.get_size()) != tamanho:
				_erro("%s tem %s, e a tela e %s" % [arte, foto.get_size(), tamanho])
			if comodo == "quarto":
				var marca := foto.get_image().get_data().hex_encode().md5_text()
				if do_quarto.has(marca):
					_erro("o quarto dos degraus %d e %d e a mesma foto" % [do_quarto[marca], degrau])
				do_quarto[marca] = degrau
	print("  %d fotos para %d comodos (o quarto tem %d)" % [fotos, Comodos.COMODOS.size(), Ela.ESTAGIOS])
