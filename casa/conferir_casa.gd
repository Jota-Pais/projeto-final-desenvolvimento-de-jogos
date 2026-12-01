extends Node
## Ferramenta. **Rode esta cena (F6) depois de mexer na casa** - comodos,
## pontos de clique, energia, o exame ou os textos da noite.
##
## Confere:
##
##  1. todo ponto de clique cabe na tela, e todo "vai" leva a um comodo que
##     existe;
##  2. **da para chegar em todo comodo** partindo da entrada, e voltar;
##  3. todo ponto que nao e porta tem resposta - clicar nele abre uma fala -,
##     sem campanha, no meio dela e com a cura em casa;
##  4. a energia: o exame gasta uma, nunca passa de zero, sem energia as
##     opcoes do exame apagam, e a bancada nao gasta nada;
##  5. **a noite da campanha** (30/11/2026): a transmissao do doutor toca
##     sozinha, uma vez, na noite em que o tutorial acabou; o radio muda com o
##     ponto em que a campanha esta; a bancada mostra o que ja chegou (no texto
##     e no desenho); a abertura diz o que entrou pela porta ou o que ficou na
##     rua; a TV tem um boletim por dia;
##  6. **a cura**: sem ela o quarto so examina e o sofa so dorme; com ela o
##     quarto oferece dar (sem custo de energia) e isso leva a vitoria, o sofa
##     tambem; sem ela no ultimo dia, dormir leva a derrota; com ela no ultimo
##     dia, a vitoria vem antes do prazo;
##  7. **nenhum texto da casa tem colchete** - era a marca do que faltava a
##     equipe de narrativa escrever, e nao pode sobrar nenhuma;
##  8. o estagio dela anda do primeiro ao ultimo dia do prazo sem voltar, passa
##     por todos, o ultimo so aparece no fim do prazo, e todo estagio tem laudo
##     para toda parte;
##  9. todo comodo tem a sua foto (casa/arte/<comodo>.png, 1280 x 720) - sem
##     ela a tela fica preta (16/10/2026);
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
const Falas := preload("res://casa/falas_da_casa.gd")
const CENA_DA_CASA := preload("res://casa/casa.tscn")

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
	_a_energia()
	_a_noite_da_campanha()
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
	Travessia.fim_do_dia = Travessia.FimDoDia.PELA_PORTA
	Travessia.desfecho = Travessia.Desfecho.VITORIA

## Poe a campanha num ponto: a missao corrente e o que ja esta em casa.
func _campanha(missao: String, em_casa: Array = [], feita := false) -> void:
	Travessia.campanha = missao
	Travessia.missao_feita = feita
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
		if filho.name in ["Rua", "Casa", "FimDeJogo"]:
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
				casa._clicar(ponto)
				quantos += 1
				if not casa._caixa.visible or casa._fala.text.is_empty():
					_erro("%s: %s/%s nao abriu fala nenhuma" % [estado, comodo, ponto["id"]])
				elif _tem_colchete(casa._fala.text):
					_erro("%s: %s/%s fala com colchete: %s" % [estado, comodo, ponto["id"], casa._fala.text])
		casa.free()
	_limpar()
	print("  %d cliques, todos com fala" % quantos)

func _a_energia() -> void:
	print("\n4. a energia")
	var casa := _uma_casa()
	if casa.energia != casa.ENERGIA_POR_NOITE:
		_erro("a noite comecou com %d de energia" % casa.energia)
	# A bancada nao gasta: olhar o que ja chegou e de graca.
	casa._bancada()
	if casa.energia != casa.ENERGIA_POR_NOITE:
		_erro("olhar a bancada gastou energia")
	for i in casa.ENERGIA_POR_NOITE:
		casa._examinar(Ela.PARTES[i % Ela.PARTES.size()])
	if casa.energia != 0:
		_erro("%d exames deixaram %d de energia" % [casa.ENERGIA_POR_NOITE, casa.energia])
	if casa._desenho.close_up.is_empty():
		_erro("o exame nao mostrou o close")
	casa._ela()
	var acesas := 0
	for botao in casa._escolhas.get_children():
		if not (botao as Button).disabled:
			acesas += 1
	# So "deixar ela em paz" continua clicavel.
	if acesas != 1:
		_erro("sem energia, %d opcoes do exame continuaram clicaveis" % acesas)
	var total: int = casa.ENERGIA_POR_NOITE
	casa.free()
	print("  %d exames gastaram tudo, sem energia o exame apaga, e a bancada e de graca" % total)

func _a_noite_da_campanha() -> void:
	print("\n5. a noite da campanha")

	# --- a transmissao: sozinha, uma vez, na noite em que o tutorial acabou.
	_limpar()
	var casa := _uma_casa()
	_clique(casa)
	if casa._caixa.visible:
		_erro("sem campanha, fechar a abertura abriu outra fala: %s" % casa._fala.text)
	if Travessia.campanha_avisos.has("transmissao"):
		_erro("a transmissao foi marcada sem campanha")
	casa.free()

	_campanha("farmacia")
	casa = _uma_casa()
	if not casa._fala.text.begins_with("Dia 1."):
		_erro("a noite nao abriu com a linha do dia: %s" % casa._fala.text)
	_clique(casa)
	if not casa._caixa.visible or casa._fala.text != Falas.TRANSMISSAO:
		_erro("na noite em que o tutorial acabou, a transmissao nao tocou depois da abertura")
	if not Travessia.campanha_avisos.has("transmissao"):
		_erro("a transmissao tocou e nao ficou marcada")
	_clique(casa)
	if casa._caixa.visible:
		_erro("a transmissao nao fechou com um clique")
	casa.free()

	Travessia.dia = 2
	casa = _uma_casa()
	_clique(casa)
	if casa._caixa.visible:
		_erro("a transmissao tocou de novo na noite seguinte")
	casa.free()

	# --- o radio, conforme o ponto da campanha.
	var radios := {}
	_limpar()
	casa = _uma_casa()
	radios["sem campanha"] = casa.o_radio_diz()
	if radios["sem campanha"] != Falas.RADIO_ESTATICA:
		_erro("sem campanha o radio nao e so estatica")
	_campanha("farmacia")
	radios["antes do doutor"] = casa.o_radio_diz()
	if not radios["antes do doutor"] in Falas.RADIO_ANTES_DO_DOUTOR:
		_erro("na missao da farmacia o radio nao toca a gravacao do doutor")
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
	# Clicado, e isso que a fala mostra.
	casa.comodo = "sala_tv"
	casa._fechar_fala()
	casa._clicar({ "id": "radio" })
	if casa._fala.text != Falas.RADIO_COM_A_CURA:
		_erro("clicar no radio nao mostrou o que o radio diz")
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
	print("  a transmissao toca uma vez, o radio tem %d falas diferentes, a bancada e a abertura acompanham" % radios.size())

func _a_cura() -> void:
	print("\n6. a cura")
	# Sem ela: o quarto so examina, o sofa so dorme.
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

	# Com ela, e sem energia nenhuma: o quarto oferece, e dar leva a vitoria.
	_campanha("entrega", [], true)
	Travessia.tem_a_cura = true
	casa = _uma_casa()
	casa.energia = 0
	casa.comodo = "quarto"
	casa._ela()
	var dar := _botao(casa, Falas.DAR_A_CURA)
	if dar == null or dar.disabled:
		_erro("com a cura em casa (e sem energia) o quarto nao oferece dar a cura")
	else:
		dar.pressed.emit()
		if casa._fala.text != Falas.CURA_DADA:
			_erro("dar a cura nao mostrou o texto dela: %s" % casa._fala.text)
		if casa.energia != 0:
			_erro("dar a cura mexeu na energia")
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
## e os laudos dela), e o proprio codigo da casa, que e onde eles moravam.
func _nenhum_colchete() -> void:
	print("\n7. nenhum texto com colchete")
	var textos := 0
	var constantes: Dictionary = (Falas as Script).get_script_constant_map()
	for nome in constantes:
		for texto in _os_textos_de(constantes[nome]):
			textos += 1
			if _tem_colchete(texto):
				_erro("falas_da_casa.gd, %s: %s" % [nome, texto])
	for parte in Ela.LAUDO:
		for texto in Ela.LAUDO[parte]:
			textos += 1
			if _tem_colchete(texto):
				_erro("o laudo de %s: %s" % [parte, texto])
	var literais := 0
	for arquivo in ["res://casa/casa.gd", "res://casa/ela.gd", "res://casa/comodos.gd"]:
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
	# O ultimo estagio e o fim do prazo chegando: no maximo a fatia dele (um
	# quarto do prazo, arredondado para baixo). A conta de antes de 30/11/2026
	# dava tres dias de dez.
	var fatia := maxi(1, floori(prazo / float(Ela.ESTAGIOS)))
	if dias_por_estagio.get(Ela.ESTAGIOS - 1, 0) > fatia:
		_erro("o ultimo estagio comeca no dia %d de %d e dura %d dias: cedo demais (no maximo %d)" % [
			comeco_do_ultimo, prazo, dias_por_estagio[Ela.ESTAGIOS - 1], fatia])
	for parte in Ela.PARTES:
		if (Ela.LAUDO[parte] as Array).size() != Ela.ESTAGIOS:
			_erro("%s tem %d laudos para %d estagios" % [parte, Ela.LAUDO[parte].size(), Ela.ESTAGIOS])
	var quantos := PackedStringArray()
	for e in Ela.ESTAGIOS:
		quantos.append(str(dias_por_estagio.get(e, 0)))
	print("  estagio 0 no dia 1, %d no dia %d; o ultimo comeca no dia %d; dias em cada estagio: %s" % [
		ultimo, prazo, comeco_do_ultimo, ", ".join(quantos)])

func _toda_tela_tem_foto() -> void:
	print("\n9. toda tela tem foto")
	var tamanho := Vector2i(Comodos.TELA * 4.0)
	for comodo in Comodos.COMODOS:
		var arte := "res://casa/arte/%s.png" % comodo
		if not ResourceLoader.exists(arte):
			_erro("%s nao tem foto (%s)" % [comodo, arte])
			continue
		var foto: Texture2D = load(arte)
		if Vector2i(foto.get_size()) != tamanho:
			_erro("%s tem %s, e a tela e %s" % [arte, foto.get_size(), tamanho])
	print("  %d comodos" % Comodos.COMODOS.size())
