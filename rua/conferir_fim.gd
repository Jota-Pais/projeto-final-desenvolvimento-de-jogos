extends Node
## Ferramenta. **Rode esta cena (F6) depois de mexer no fim de jogo, no prazo,
## na condicao de vitoria, na ordem das missoes ou na escalada dos dias.**
##
## Confere as cinco coisas que fazem o ciclo fechar:
##
##  1. **a partida da para ganhar** - o caminho da campanha (o tutorial e uma
##     missao por dia) cabe no prazo, com folga para dias perdidos, e as
##     missoes andam uma por dia, so quando a de ontem fechou;
##  2. a cura em casa leva a vitoria, e ela vem ANTES do prazo (cura em casa no
##     ultimo dia e vitoria, nao derrota) - e ingrediente nao e cura;
##  3. passar do ultimo dia sem a cura leva a derrota, e a tela dela e a parodia
##     de final feliz - com o game over so na letra miuda;
##  4. **a rua piora com os dias**: mais zumbi a cada dia que passa, de dia e
##     de noite, e o dia 7 claramente mais cheio que o 1;
##  5. recomecar zera tudo, inclusive a campanha, os ingredientes, as armas
##     ganhas e os moveis vazios - senao a segunda partida comeca num bairro ja
##     saqueado e no meio da historia.
##
## E, desde 01/12/2026 (Joao: "quero que o jogo tenha save, pra continuar
## partidas em mais de um dia"), a partida gravada (salvamento.gd):
##
##  6. **o que se grava volta igual**: uma partida adiantada, gravada, zerada e
##     carregada, variavel por variavel do travessia.gd - e nenhuma variavel
##     fica de fora da gravacao (se alguem puser um objeto numa, reprova aqui);
##     grava so com a gravacao ligada, na casa e na rua, e apaga no fim;
##  7. **arquivo ruim nao trava nem continua**: vazio, lixo, cortado, de outra
##     versao, com estado impossivel;
##  8. **o titulo conhece a partida**: sem ela, "Jogar"; com ela, "Continuar"
##     dizendo o dia, "Nova partida", e a pergunta antes de apagar.
##
## **Eram seis ate 16/09/2026.** A que saiu conferia que morrer custava o dia e
## nao a partida - e nao ha mais como morrer: a vida do jogador saiu do jogo.
## Os dois desfechos que o High Concept declara continuam sendo os dois unicos,
## agora sem terceiro jeito de o dia acabar.
##
## **Ate 30/11/2026 a vitoria era juntar documentos** (4 dos 6 que o mapa
## espalhava, num prazo de 30 dias), e o item 1 media se o mapa tinha
## documento bastante e quanto custava busca-los. Os documentos sairam do jogo
## a pedido do Joao; a cura agora e o frasco que o doutor entrega na ultima
## missao da campanha, e o que se mede no item 1 e se a campanha cabe no prazo.
## Quanto custa cada missao (a viagem, o tempo do dia) e do conferir_campanha.
##
## O item 1 e o unico que pode reprovar o DESENHO e nao o codigo: se a
## campanha nao couber no prazo, a partida e inganhavel e nada aqui avisaria.
##
## **Roda com o cerco do tutorial desligado** (21/10/2026): o que se confere
## aqui e o ciclo de fim de jogo e a rua do mapa inteiro.

const Mapa := preload("res://rua/mapa.gd")
const Cenario := preload("res://rua/cenario.gd")

const CENA_DA_RUA := preload("res://rua/rua.tscn")
const CENA_DA_CASA := preload("res://casa/casa.tscn")
const CENA_DO_FIM := preload("res://fim_de_jogo.tscn")
const CENA_DO_TITULO := preload("res://titulo.tscn")
const Salvamento := preload("res://salvamento.gd")

## A partida das ferramentas: nunca o arquivo de quem joga.
const ARQUIVO_DE_TESTE := "user://conferir_partida.save"

## Os dias em que a escalada e medida: o comeco, o dia leve, o meio, o dia da
## entrega (o ultimo do caminho da campanha) e o ultimo do prazo.
const DIAS_DA_ESCALADA := [1, 2, 4, 7]

## Quanto a rua do dia 7 tem que ter a mais que a do dia 1 para a diferenca se
## notar ("a avenida ta um formigueiro", diz o Antonio na manha da entrega).
const A_MAIS_NO_DIA_7 := 1.25

var _falhas := 0

## Problema de DESENHO, nao de codigo. Nao reprova a rodada - o codigo esta
## certo -, mas aparece no fim em corpo proprio, porque e o tipo de coisa que
## ninguem descobre jogando dois minutos.
var _atencoes := 0

var _rodou := false

func _process(_delta: float) -> void:
	if _rodou:
		return
	_rodou = true
	Mapa.cerco_ligado = false
	Mapa.remontar()

	_a_partida_da_para_ganhar()
	_a_cura_e_a_vitoria()
	_o_prazo_e_a_derrota()
	_cair_no_hardcore_tambem_e_parodia()
	_a_rua_piora_com_os_dias()
	_recomecar_zera_tudo()
	Salvamento.arquivo = ARQUIVO_DE_TESTE
	Salvamento.ligado = false
	_a_partida_gravada_volta_igual()
	_arquivo_ruim_nao_trava()
	_o_titulo_conhece_a_partida()
	Salvamento.apagar()
	Salvamento.ligado = false
	Salvamento.arquivo = Salvamento.ARQUIVO

	_limpar()
	# O cerco volta a ser o de sempre, para quem rodar depois na mesma sessao.
	Mapa.cerco_ligado = true
	Mapa.remontar()
	print("\n%s" % ("SEM PROBLEMAS" if _falhas == 0 else "%d PROBLEMA(S)" % _falhas))
	if _atencoes > 0:
		print("%d ponto(s) de ATENCAO - desenho, nao codigo" % _atencoes)
	get_tree().quit(0 if _falhas == 0 else 1)

func _erro(texto: String) -> void:
	_falhas += 1
	print("  FALHA: " + texto)

func _atencao(texto: String) -> void:
	_atencoes += 1
	print("  ATENCAO: " + texto)

## O estado de comeco de partida, sem campanha - e o cerco como a ferramenta
## o quer (o Travessia abre as saidas dele quando a campanha anda).
func _limpar() -> void:
	Travessia.dia = 1
	Travessia.modo = Travessia.Modo.CAMPANHA
	Travessia.campanha = ""
	Travessia.missao_feita = false
	Travessia.campanha_avisos.clear()
	Travessia.ingredientes.clear()
	Travessia.tem_a_cura = false
	Travessia.chegou_hoje.clear()
	Travessia.ficou_na_rua.clear()
	Travessia.arma = Travessia.ARMA_DE_COMECO
	Travessia.armas.clear()
	Travessia.armas.append(Travessia.ARMA_DE_COMECO)
	Travessia.balas = Travessia.balas_de_comeco()
	Travessia.moveis_vazios.clear()
	Travessia.fim_do_dia = Travessia.FimDoDia.PELA_PORTA
	Travessia.desfecho = Travessia.Desfecho.VITORIA
	if Mapa.cerco_aberto:
		Mapa.cerco_aberto = false
		Mapa.remontar()

## A troca de cena arranca a cena atual da arvore na hora, e levaria esta
## ferramenta embora - o get_tree() seguinte viria nulo e o quit() nunca
## aconteceria. Sair de "cena atual" pelo tempo da chamada resolve.
func _sem_ser_a_cena_atual(chamada: Callable) -> void:
	var cena_atual := get_tree().current_scene
	get_tree().current_scene = null
	chamada.call()
	get_tree().current_scene = cena_atual
	_limpar_a_raiz()

## A troca de cena pode ter posto a cena nova na raiz, do lado da ferramenta.
func _limpar_a_raiz() -> void:
	for filho in get_tree().root.get_children():
		if filho.name in ["Rua", "Casa", "FimDeJogo", "CenaInicial", "Creditos"]:
			filho.free()

# --- 1. a partida da para ganhar --------------------------------------------

## O caminho da campanha: o dia 1 e o tutorial, e depois vem uma missao por
## dia. Com todos os dias dando certo, a cura entra em casa no dia
## `1 + MISSOES.size()`; cada dia que da errado (cair, amanhecer na rua, perder
## o que carregava) empurra o resto um dia para a frente.
func _a_partida_da_para_ganhar() -> void:
	print("\n1. a partida da para ganhar")
	_limpar()

	var caminho := 1 + Travessia.MISSOES.size()
	var folga := Travessia.PRAZO_DA_CURA - caminho
	print("  o caminho da campanha tem %d dias (o tutorial e %d missoes) e o prazo sao %d"
		% [caminho, Travessia.MISSOES.size(), Travessia.PRAZO_DA_CURA])
	if folga < 0:
		_erro("a partida e inganhavel: o caminho tem %d dias a mais que o prazo" % -folga)
	elif folga == 0:
		_erro("sem folga nenhuma: um dia que da errado deixa a partida inganhavel"
			+ " sem avisar o jogador")
	else:
		print("  folga de %d dia(s) - da para errar %d dia(s)" % [folga, folga])
	_o_prazo_cobra_algo(caminho)

	for missao in Travessia.INGREDIENTE_DA_MISSAO:
		if not missao in Travessia.MISSOES:
			_erro("o ingrediente \"%s\" e de uma missao que nao existe: \"%s\""
				% [Travessia.INGREDIENTE_DA_MISSAO[missao], missao])
		elif not Travessia.INGREDIENTE_DA_MISSAO[missao] in Travessia.INGREDIENTES:
			_erro("a missao \"%s\" busca \"%s\", que nao e ingrediente da cura"
				% [missao, Travessia.INGREDIENTE_DA_MISSAO[missao]])
	for ingrediente in Travessia.INGREDIENTES:
		if not ingrediente in Travessia.INGREDIENTE_DA_MISSAO.values():
			_erro("nenhuma missao busca o ingrediente \"%s\"" % ingrediente)

	_a_campanha_anda_uma_missao_por_dia()

## Prazo que ninguem alcanca nao e pressao, e enfeite: se o caminho ocupa
## menos da metade do prazo, os ultimos dias nao cobram nada, e o relogio, a
## noite e a escalada estao empurrando o jogador para um lugar onde nao ha
## ninguem esperando.
##
## Nao e FALHA: o codigo esta certo. E ATENCAO, que e o que se usa quando o
## problema e de desenho - e desenho e decisao de mesa. (Com os documentos e o
## prazo de 30 dias, ate 30/11/2026, a cura fechava em 3% do prazo.)
func _o_prazo_cobra_algo(caminho: int) -> void:
	if caminho * 2 < Travessia.PRAZO_DA_CURA:
		_atencao("o prazo sobra - o caminho da campanha ocupa ~%.0f%% dele, e o resto nao cobra nada."
			% (float(caminho) / float(Travessia.PRAZO_DA_CURA) * 100.0)
			+ " Ou a campanha pede mais, ou o prazo e menor")
	else:
		print("  o caminho ocupa %.0f%% do prazo: os ultimos dias estao em jogo"
			% (float(caminho) / float(Travessia.PRAZO_DA_CURA) * 100.0))

## A campanha inteira, so nos numeros do Travessia: o tutorial acaba e chama
## `comecar_a_campanha`; cada manha (`sair_para_a_rua`) passa para a missao
## seguinte se a de ontem fechou - numa conversa (`missao_feita`, que a rua
## liga) ou com o que entrou pela porta (`receber`) - e repete a mesma se nao
## fechou.
func _a_campanha_anda_uma_missao_por_dia() -> void:
	_limpar()
	Travessia.comecar_a_campanha()
	if Travessia.campanha != Travessia.MISSOES[0]:
		_erro("o fim do tutorial nao comecou a campanha pela primeira missao: \"%s\"" % Travessia.campanha)
		return

	for i in Travessia.MISSOES.size():
		var missao: String = Travessia.MISSOES[i]
		_sem_ser_a_cena_atual(Travessia.sair_para_a_rua)
		if Travessia.campanha != missao:
			_erro("no dia %d a missao devia ser \"%s\" e e \"%s\"" % [Travessia.dia, missao, Travessia.campanha])
			return
		if Travessia.missao_feita:
			_erro("o dia %d comecou com a missao \"%s\" ja fechada" % [Travessia.dia, missao])
			return

		# O dia que da errado, uma vez, no primeiro ingrediente: a manha seguinte
		# repete a mesma missao, e so o prazo anda.
		if i == Travessia.MISSOES.find("agua_benta"):
			var itens: Array[String] = [Travessia.ingrediente_de_hoje()]
			Travessia.perder_na_rua(itens)
			var dia_antes := Travessia.dia
			_sem_ser_a_cena_atual(Travessia.sair_para_a_rua)
			if Travessia.campanha != missao or Travessia.dia != dia_antes + 1:
				_erro("o dia que deu errado nao repetiu a missao \"%s\" no dia seguinte (missao \"%s\", dia %d)"
					% [missao, Travessia.campanha, Travessia.dia])
				return
			if not Travessia.ingredientes.is_empty():
				_erro("o ingrediente que ficou na rua entrou em casa: %s" % [Travessia.ingredientes])
				return

		# A missao fecha do jeito dela.
		var ingrediente := Travessia.ingrediente_de_hoje()
		if missao == "entrega":
			if not Travessia.tem_os_ingredientes():
				_erro("o dia da entrega chegou sem os tres ingredientes em casa: %s" % [Travessia.ingredientes])
				return
			var a_cura: Array[String] = [Travessia.CURA]
			Travessia.receber(a_cura)
		elif ingrediente != "":
			var o_ingrediente: Array[String] = [ingrediente]
			Travessia.receber(o_ingrediente)
		else:
			Travessia.missao_feita = true
		if not Travessia.missao_feita:
			_erro("a missao \"%s\" nao fechou" % missao)
			return

	if not Travessia.a_cura_esta_pronta():
		_erro("a campanha inteira nao deixou a cura em casa")
	else:
		print("  uma missao por dia, com um dia perdido no caminho: a cura entra em casa no dia %d de %d"
			% [Travessia.dia, Travessia.PRAZO_DA_CURA])
	if Travessia.proxima_missao() != Travessia.MISSOES[-1]:
		_erro("depois da ultima missao vem \"%s\"" % Travessia.proxima_missao())

# --- 2. a cura e a vitoria --------------------------------------------------

func _a_cura_e_a_vitoria() -> void:
	print("\n2. a cura e a vitoria")
	_limpar()

	# Os tres ingredientes em casa, sem a cura: ainda nao. Quem prepara e o
	# doutor, e a noite passa como outra qualquer.
	Travessia.campanha = "entrega"
	for ingrediente in Travessia.INGREDIENTES:
		Travessia.ingredientes.append(ingrediente)
	if Travessia.a_cura_esta_pronta():
		_erro("a cura ficou pronta so com os ingredientes, sem o doutor")
	Travessia.dia = Travessia.MISSOES.size()
	Travessia.desfecho = Travessia.Desfecho.PRAZO_ESGOTADO
	var dia_antes := Travessia.dia
	var casa := CENA_DA_CASA.instantiate()
	add_child(casa)
	_sem_ser_a_cena_atual(casa.encerrar_a_noite)
	casa.free()
	if Travessia.desfecho == Travessia.Desfecho.VITORIA:
		_erro("dormir com os tres ingredientes em casa, sem a cura, deu vitoria")
	elif Travessia.dia != dia_antes + 1:
		_erro("dormir sem a cura, antes do prazo, nao levou ao dia seguinte (dia %d)" % Travessia.dia)
	else:
		print("  os tres ingredientes em casa nao sao a cura: a noite passa e o dia %d comeca" % Travessia.dia)

	# A cura entra pela porta.
	_limpar()
	Travessia.campanha = "entrega"
	var a_cura: Array[String] = [Travessia.CURA]
	Travessia.receber(a_cura)
	if not Travessia.a_cura_esta_pronta():
		_erro("a cura entrou em casa e a_cura_esta_pronta() diz que nao")

	# E no ULTIMO dia, de proposito: em casa no ultimo dia e a tempo, e a ordem
	# das duas regras na casa e o que decide isso.
	Travessia.dia = Travessia.PRAZO_DA_CURA
	Travessia.desfecho = Travessia.Desfecho.PRAZO_ESGOTADO
	casa = CENA_DA_CASA.instantiate()
	add_child(casa)
	_sem_ser_a_cena_atual(casa.encerrar_a_noite)
	casa.free()

	if Travessia.desfecho != Travessia.Desfecho.VITORIA:
		_erro("cura em casa no ultimo dia deu derrota")
	else:
		print("  a cura em casa no dia %d de %d: vitoria" % [Travessia.dia, Travessia.PRAZO_DA_CURA])

	var fim := _a_tela_do_fim("A CURA", "você ganhou")
	if fim != null:
		fim.free()

# --- 3. o prazo e a derrota -------------------------------------------------

func _o_prazo_e_a_derrota() -> void:
	print("\n3. o prazo e a derrota")
	_limpar()
	Travessia.dia = Travessia.PRAZO_DA_CURA

	var casa := CENA_DA_CASA.instantiate()
	add_child(casa)
	var dia_antes := Travessia.dia
	_sem_ser_a_cena_atual(casa.encerrar_a_noite)
	casa.free()

	if Travessia.dia != dia_antes:
		_erro("a casa deixou sair no ultimo dia - o dia virou %d" % Travessia.dia)
	elif Travessia.desfecho != Travessia.Desfecho.PRAZO_ESGOTADO:
		_erro("passar do ultimo dia sem a cura nao deu derrota")
	else:
		print("  dia %d de %d sem a cura: derrota" % [dia_antes, Travessia.PRAZO_DA_CURA])

	# A parodia: o titulo e de final feliz, e "game over" so aparece na letra
	# miuda. Se alguem trocar o titulo por "VOCE PERDEU", o diferencial do
	# projeto morre - e essa e a unica coisa que esta tela nao pode perder.
	var fim := _a_tela_do_fim("FELIZES", "game over")
	if fim == null:
		return
	var titulo: String = (fim.get_node("Conteudo/Titulo") as Label).text
	if titulo.to_lower().contains("derrota") or titulo.to_lower().contains("perdeu"):
		_erro("o titulo da derrota entregou o jogo: \"%s\"" % titulo)
	if (fim.get_node("Conteudo/Titulo") as Label).get_theme_font_size("font_size") \
			<= (fim.get_node("Conteudo/Rodape") as Label).get_theme_font_size("font_size"):
		_erro("o \"game over\" nao esta menor que o final feliz")
	fim.free()

## O terceiro desfecho (15/10/2026, modo hardcore): cair na rua. A tela segue
## a mesma regra da derrota - final feliz em cima, game over na letra miuda.
## Quem decide que cair acaba a partida e o jogador (rua/jogador.gd), e isso
## o conferir_zumbi confere; aqui e so a tela.
func _cair_no_hardcore_tambem_e_parodia() -> void:
	print("\n3b. cair na rua no hardcore e derrota, e tambem parodia")
	_limpar()
	Travessia.modo = Travessia.Modo.HARDCORE
	Travessia.desfecho = Travessia.Desfecho.CAIU_NA_RUA
	var fim := _a_tela_do_fim("SEPARE", "game over")
	if fim != null:
		var titulo: String = (fim.get_node("Conteudo/Titulo") as Label).text
		if titulo.to_lower().contains("derrota") or titulo.to_lower().contains("perdeu") \
				or titulo.to_lower().contains("game over"):
			_erro("o titulo da queda entregou o jogo: \"%s\"" % titulo)
		fim.free()
	Travessia.modo = Travessia.Modo.CAMPANHA
	Travessia.desfecho = Travessia.Desfecho.VITORIA

## Monta a tela do fim e confere que ela diz o que devia. Devolve a tela ainda
## na arvore, para quem chamou olhar mais - e liberar.
func _a_tela_do_fim(no_titulo: String, no_rodape: String) -> Node:
	var fim := CENA_DO_FIM.instantiate()
	add_child(fim)
	var titulo: String = (fim.get_node("Conteudo/Titulo") as Label).text
	var rodape: String = (fim.get_node("Conteudo/Rodape") as Label).text
	var numeros: String = (fim.get_node("Conteudo/Numeros") as Label).text

	var bom := true
	if not titulo.contains(no_titulo):
		_erro("o titulo do fim nao fala de \"%s\": \"%s\"" % [no_titulo, titulo])
		bom = false
	if not rodape.contains(no_rodape):
		_erro("o rodape do fim nao fala de \"%s\": \"%s\"" % [no_rodape, rodape])
		bom = false
	# "10 dias" ou "1 dia": a tela conta no singular quando a partida acaba no
	# primeiro dia (a queda do hardcore).
	if not numeros.contains("%d dia" % Travessia.dia):
		_erro("os numeros do fim nao dizem os dias: \"%s\"" % numeros)
		bom = false
	if numeros.contains("documento"):
		_erro("os numeros do fim ainda falam de documento: \"%s\"" % numeros)
		bom = false
	if bom:
		print("  \"%s\" / %s / \"%s\"" % [titulo, numeros, rodape])
	return fim

# --- 4. a rua piora com os dias ---------------------------------------------

## A escalada, calibrada no prazo (rua/cenario.gd, 30/11/2026): os zumbis que
## estao de pe em volta de casa quando o dia abre, e os que a noite traz. Cada
## dia medido tem que ter pelo menos tanto quanto o anterior, o ultimo do
## prazo mais que o primeiro, e o dia 7 - o da entrega - claramente mais.
func _a_rua_piora_com_os_dias() -> void:
	print("\n4. a rua piora com os dias")
	_limpar()
	var prazo := Travessia.PRAZO_DA_CURA
	var dias: Array = DIAS_DA_ESCALADA.duplicate()
	if not prazo in dias:
		dias.append(prazo)

	var de_dia := {}
	var antes := 0
	var noite_antes := 0
	for dia in dias:
		Travessia.dia = dia
		var rua := CENA_DA_RUA.instantiate()
		add_child(rua)
		var quantos := get_tree().get_nodes_in_group("zumbi").size()
		var no_mapa: int = (rua.get_node("Cenario")._pontos_de_zumbi as Array).size()
		rua.free()
		var de_noite := Cenario.zumbis_da_noite_no_dia(dia, prazo)
		de_dia[dia] = quantos

		if quantos < antes:
			_erro("no dia %d a rua tem %d zumbis, e no dia medido antes tinha %d" % [dia, quantos, antes])
		elif de_noite < noite_antes:
			_erro("a noite do dia %d traz %d zumbis, e a do dia medido antes trazia %d" % [dia, de_noite, noite_antes])
		else:
			print("  dia %-2d: %d zumbis em volta de casa de dia (%d pontos no mapa inteiro), +%d que a noite traz = %d na noite fechada"
				% [dia, quantos, no_mapa, de_noite, quantos + de_noite])
		antes = quantos
		noite_antes = de_noite

	if de_dia[prazo] <= de_dia[1]:
		_erro("no ultimo dia a rua tem %d zumbis, e no primeiro tinha %d" % [de_dia[prazo], de_dia[1]])
	if de_dia.has(7) and float(de_dia[7]) < float(de_dia[1]) * A_MAIS_NO_DIA_7:
		_erro("o dia 7 tem %d zumbis e o dia 1 tem %d: nao da para dizer que a rua encheu (esperado %.0f%% a mais)"
			% [de_dia[7], de_dia[1], (A_MAIS_NO_DIA_7 - 1.0) * 100.0])
	if Cenario.zumbis_da_noite_no_dia(prazo, prazo) <= Cenario.zumbis_da_noite_no_dia(1, prazo):
		_erro("a noite do ultimo dia nao traz mais zumbi que a do primeiro")
	if Cenario.zumbis_da_noite_no_dia(1, prazo) != Cenario.ZUMBIS_DA_NOITE:
		_erro("a noite do dia 1 traz %d zumbis, e a do tutorial sao %d"
			% [Cenario.zumbis_da_noite_no_dia(1, prazo), Cenario.ZUMBIS_DA_NOITE])

# --- 5. recomecar zera tudo -------------------------------------------------

func _recomecar_zera_tudo() -> void:
	print("\n5. recomecar zera tudo")
	_limpar()
	Travessia.dia = 7
	Travessia.campanha = "cachaca"
	Travessia.missao_feita = true
	Travessia.campanha_avisos["sujeira"] = true
	Travessia.ingredientes.append(Travessia.INGREDIENTES[0])
	Travessia.tem_a_cura = true
	Travessia.chegou_hoje.append(Travessia.INGREDIENTES[0])
	Travessia.ficou_na_rua.append(Travessia.INGREDIENTES[1])
	Travessia.ganhar_arma("Doze 2 canos", 8)
	Travessia.arma = "Doze 2 canos"
	Travessia.municao = 3
	# Chave de texto, e nao indice cru (17/09/2026, P6): `moveis_vazios` e
	# indexado por chave estavel agora. O valor exato nao importa aqui - o
	# teste so confere que ALGO sujo em uma partida some no recomeco - por
	# isso uma chave generica serve, sem precisar instanciar uma rua so para
	# perguntar a ela a chave de um movel de verdade.
	Travessia.moveis_vazios["teste/valor-generico-de-sujeira"] = true
	Travessia.fim_do_dia = Travessia.FimDoDia.AMANHECEU_NA_RUA
	Mapa.cerco_aberto = true

	var cena_atual := get_tree().current_scene
	get_tree().current_scene = null
	Travessia.recomecar()
	get_tree().current_scene = cena_atual
	_limpar_a_raiz()

	var sujo := []
	if Travessia.dia != 1:
		sujo.append("dia %d" % Travessia.dia)
	if Travessia.campanha != "":
		sujo.append("a missao \"%s\"" % Travessia.campanha)
	if Travessia.missao_feita:
		sujo.append("a missao fechada")
	if not Travessia.campanha_avisos.is_empty():
		sujo.append("%d avisos da campanha" % Travessia.campanha_avisos.size())
	if not Travessia.ingredientes.is_empty():
		sujo.append("%d ingredientes" % Travessia.ingredientes.size())
	if Travessia.tem_a_cura:
		sujo.append("a cura")
	if not Travessia.chegou_hoje.is_empty() or not Travessia.ficou_na_rua.is_empty():
		sujo.append("o que chegou e o que ficou na rua")
	if Travessia.arma != Travessia.ARMA_DE_COMECO:
		sujo.append("a %s na mao" % Travessia.arma)
	if Travessia.armas.size() != 1 or Travessia.armas[0] != Travessia.ARMA_DE_COMECO:
		sujo.append("as armas %s" % [Travessia.armas])
	if Travessia.balas != Travessia.balas_de_comeco():
		sujo.append("o cinto %s (esperado %s)" % [Travessia.balas, Travessia.balas_de_comeco()])
	if not Travessia.moveis_vazios.is_empty():
		sujo.append("%d moveis vazios" % Travessia.moveis_vazios.size())
	if Travessia.fim_do_dia != Travessia.FimDoDia.PELA_PORTA:
		sujo.append("fim do dia %d" % Travessia.fim_do_dia)
	if Mapa.cerco_aberto:
		sujo.append("as saidas do cerco abertas")

	if sujo.is_empty():
		print("  a partida nova comeca no dia 1, sem campanha, so com a Beretta, de mochila vazia e bairro cheio")
	else:
		_erro("sobrou da partida anterior: " + ", ".join(sujo))

# --- 6. a partida gravada volta igual -----------------------------------------

## Uma partida no meio do caminho, com tudo o que atravessa o dia fora do
## valor de partida nova.
func _uma_partida_adiantada() -> void:
	_limpar()
	Travessia.modo = Travessia.Modo.HARDCORE
	Travessia.dia = 5
	Travessia.campanha = "cachaca"
	Travessia.missao_feita = true
	Travessia.campanha_avisos["manha:cachaca"] = 5
	Travessia.campanha_avisos["doze"] = true
	Travessia.ingredientes.append(Travessia.INGREDIENTES[0])
	Travessia.chegou_hoje.append(Travessia.INGREDIENTES[1])
	Travessia.ficou_na_rua.append("antiácido")
	Travessia.ganhar_arma("Doze 2 canos", 8)
	Travessia.arma = "Doze 2 canos"
	Travessia.municao = 3
	Travessia.balas["9mm"] = 23
	Travessia.armado = true
	Travessia.na_mao = "pedra"
	Travessia.arremessaveis = { "pedra": 2, "garrafa": 1 }
	Travessia.tutorial = "fim"
	Travessia.tutorial_avisos["pedras"] = true
	Travessia.mapa_visto = PackedByteArray([1, 0, 1, 1, 0, 255])
	Travessia.moveis_vazios["teste/geladeira"] = true
	Travessia.fim_do_dia = Travessia.FimDoDia.AMANHECEU_NA_RUA

func _a_partida_gravada_volta_igual() -> void:
	print("\n6. a partida gravada volta igual")
	Salvamento.apagar()
	_uma_partida_adiantada()

	# Nenhuma variavel do travessia.gd fica de fora: a que tiver objeto dentro
	# nao vai para o arquivo, e a partida voltaria sem ela.
	var variaveis := Salvamento.variaveis_de(Travessia)
	var antes := Salvamento.estado_de(Travessia).duplicate(true)
	for nome in variaveis:
		if not antes.has(nome):
			_erro("a variavel '%s' do travessia.gd nao entra na gravacao (tem objeto dentro?)" % nome)
	if variaveis.size() < 15:
		_erro("so %d variaveis do travessia.gd foram achadas para gravar" % variaveis.size())

	if not Salvamento.gravar(Travessia, Salvamento.NA_CASA):
		_erro("a gravacao falhou")
		return
	if not Travessia.ha_partida_para_continuar():
		_erro("gravada a partida, o travessia.gd diz que nao ha o que continuar")

	# Zera (o modo nao e zerado pelo recomeco: volta na mao) e carrega.
	Travessia._zerar()
	Travessia.modo = Travessia.Modo.CAMPANHA
	if Travessia.dia != 1 or not Travessia.ingredientes.is_empty():
		_erro("o zerar nao zerou")
	var onde := Salvamento.carregar(Travessia)
	if onde != Salvamento.NA_CASA:
		_erro("a partida gravada na casa voltou em \"%s\"" % onde)
	var depois := Salvamento.estado_de(Travessia)
	var diferentes := []
	for nome in variaveis:
		if antes.has(nome) and (not depois.has(nome) or depois[nome] != antes[nome]):
			diferentes.append("%s (era %s, voltou %s)" % [nome, antes[nome], depois.get(nome)])
	if not diferentes.is_empty():
		_erro("voltaram diferentes: " + "; ".join(diferentes))
	if not Travessia.ingredientes.is_typed() or not Travessia.armas.is_typed():
		_erro("as listas com tipo do travessia.gd voltaram sem tipo")
	if Travessia.municao != 3 or int(Travessia.balas.get("9mm", 0)) != 23:
		_erro("as balas voltaram trocadas: %s com a %s na mao" % [Travessia.balas, Travessia.arma])
	if diferentes.is_empty():
		print("  %d variaveis gravadas e de volta iguais (dia %d, missao \"%s\", %s, cinto %s)"
			% [variaveis.size(), Travessia.dia, Travessia.campanha, Travessia.arma, Travessia.balas])

	# Quando grava: so com a gravacao ligada; a casa e a noite, a rua e a manha,
	# e o fim de jogo apaga. A cena "atual" e uma de mentira, com o caminho da
	# de verdade - abrir as tres aqui so para isto custaria a rua inteira.
	Salvamento.apagar()
	var falsa := Node.new()
	falsa.name = "CenaDeMentira"
	get_tree().root.add_child(falsa)
	var cena_atual := get_tree().current_scene
	get_tree().current_scene = falsa
	falsa.scene_file_path = Travessia.CENA_DA_RUA
	Salvamento.ligado = false
	Travessia._ao_trocar_de_cena()
	if Salvamento.ha_partida():
		_erro("gravou com a gravacao desligada: ferramenta escreveria em cima da partida de quem joga")
	Salvamento.ligado = true
	Travessia._ao_trocar_de_cena()
	if Salvamento.resumo().get("onde", "") != Salvamento.NA_RUA:
		_erro("a rua abriu e a partida nao foi gravada como manha na rua")
	falsa.scene_file_path = Travessia.CENA_DA_CASA
	Travessia._ao_trocar_de_cena()
	if Salvamento.resumo().get("onde", "") != Salvamento.NA_CASA:
		_erro("a casa abriu e a partida nao foi gravada como noite em casa")
	falsa.scene_file_path = Travessia.CENA_DO_TITULO
	Travessia._ao_trocar_de_cena()
	if not Salvamento.ha_partida():
		_erro("voltar ao titulo apagou a partida gravada")
	falsa.scene_file_path = Travessia.CENA_DO_FIM
	Travessia._ao_trocar_de_cena()
	if Salvamento.ha_partida():
		_erro("o fim de jogo nao apagou a partida gravada")
	Salvamento.ligado = false
	get_tree().current_scene = cena_atual
	falsa.free()
	if not get_tree().scene_changed.is_connected(Travessia._ao_trocar_de_cena):
		_erro("o travessia.gd nao esta escutando a troca de cena: nada grava sozinho")
	else:
		print("  grava so ligada: a rua e a manha, a casa e a noite, o titulo nao mexe, o fim de jogo apaga")

# --- 7. arquivo ruim nao trava ------------------------------------------------

func _escrever(bytes: PackedByteArray) -> void:
	var f := FileAccess.open(ARQUIVO_DE_TESTE, FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()

## Um arquivo com a assinatura certa e `dados` dentro.
func _escrever_dados(dados: Dictionary) -> void:
	var f := FileAccess.open(ARQUIVO_DE_TESTE, FileAccess.WRITE)
	f.store_buffer((Salvamento.ASSINATURA + "\n").to_utf8_buffer())
	f.store_var(dados)
	f.close()

func _arquivo_ruim_nao_trava() -> void:
	print("\n7. arquivo ruim nao trava nem continua")
	_limpar()
	var lixo := PackedByteArray()
	for i in 300:
		lixo.append((i * 37 + 11) % 256)
	var cortado := (Salvamento.ASSINATURA + "\n").to_utf8_buffer()
	cortado.append_array(PackedByteArray([232, 3, 0, 0, 1, 2, 3, 4, 5, 6]))
	var ruins := {
		"vazio": PackedByteArray(),
		"cinco bytes": "lixo!".to_utf8_buffer(),
		"lixo comprido": lixo,
		"cortado depois da assinatura": cortado,
	}
	var passou := true
	for nome in ruins:
		_escrever(ruins[nome])
		if Salvamento.ha_partida() or Travessia.ha_partida_para_continuar():
			_erro("o arquivo %s foi aceito como partida" % nome)
			passou = false

	var bom := { "dia": 3, "modo": 0, "campanha": "hospital", "arma": Travessia.ARMA_DE_COMECO, "armas": [Travessia.ARMA_DE_COMECO] }
	_escrever_dados({ "versao": Salvamento.VERSAO + 998, "onde": Salvamento.NA_CASA, "quando": "", "estado": bom })
	if Salvamento.ha_partida():
		_erro("a gravacao de outra versao foi aceita")
		passou = false
	var impossiveis := {
		"missao que nao existe": { "campanha": "missao_que_saiu" },
		"dia fora do prazo": { "dia": Travessia.PRAZO_DA_CURA + 5 },
		"arma que nao existe": { "arma": "Bazuca" },
		"arma que nao existe na lista": { "armas": [Travessia.ARMA_DE_COMECO, "Bazuca"] },
	}
	for nome in impossiveis:
		var estado := bom.duplicate(true)
		estado.merge(impossiveis[nome], true)
		_escrever_dados({ "versao": Salvamento.VERSAO, "onde": Salvamento.NA_CASA, "quando": "", "estado": estado })
		Travessia.dia = 4
		if Travessia.ha_partida_para_continuar():
			_erro("a gravacao com %s foi aceita" % nome)
			passou = false
		# "Continuar" num arquivo assim: nao troca de cena, e a partida fica zerada.
		if Travessia.continuar_partida() or Travessia.dia != 1:
			_erro("continuar a gravacao com %s nao deixou a partida zerada (dia %d)" % [nome, Travessia.dia])
			passou = false

	# Variavel que saiu do jogo e variavel que a gravacao nao tem: a primeira e
	# ignorada, a segunda fica como na partida nova.
	var antiga := bom.duplicate(true)
	antiga["variavel_que_saiu"] = 7
	_escrever_dados({ "versao": Salvamento.VERSAO, "onde": Salvamento.NA_RUA, "quando": "", "estado": antiga })
	Travessia._zerar()
	Travessia.tutorial = "favor"
	Travessia._zerar()
	var onde := Salvamento.carregar(Travessia)
	if onde != Salvamento.NA_RUA or Travessia.dia != 3 or Travessia.campanha != "hospital" or Travessia.tutorial != "":
		_erro("a gravacao antiga voltou errada: \"%s\", dia %d, missao \"%s\", tutorial \"%s\""
			% [onde, Travessia.dia, Travessia.campanha, Travessia.tutorial])
		passou = false
	if passou:
		print("  vazio, lixo, cortado, de outra versao e com estado impossivel: nenhum vira \"Continuar\"; variavel a mais e a menos nao atrapalham")
	Salvamento.apagar()
	_limpar()

# --- 8. o titulo conhece a partida --------------------------------------------

func _apertar(titulo: Node, caminho: String) -> void:
	(titulo.get_node(caminho) as Button).pressed.emit()

func _o_titulo_conhece_a_partida() -> void:
	print("\n8. o titulo conhece a partida")
	Salvamento.apagar()
	_limpar()
	var titulo := CENA_DO_TITULO.instantiate()
	add_child(titulo)
	var continuar := titulo.get_node("Conteudo/Principal/Continuar") as Button
	var jogar := titulo.get_node("Conteudo/Principal/Jogar") as Button
	if continuar.visible or jogar.text != "Jogar":
		_erro("sem partida gravada o titulo mostra \"Continuar\" (%s) ou chama o jogar de \"%s\"" % [continuar.visible, jogar.text])
	if titulo.get_node_or_null("Conteudo/Principal/Creditos") == null:
		_erro("o titulo nao tem o botao dos creditos")
	titulo.free()

	_uma_partida_adiantada()
	Salvamento.gravar(Travessia, Salvamento.NA_CASA)
	_limpar()
	titulo = CENA_DO_TITULO.instantiate()
	add_child(titulo)
	continuar = titulo.get_node("Conteudo/Principal/Continuar") as Button
	jogar = titulo.get_node("Conteudo/Principal/Jogar") as Button
	if not continuar.visible:
		_erro("com partida gravada o titulo nao mostra \"Continuar\"")
	for trecho in ["dia 5", "em casa", "hardcore"]:
		if not continuar.text.contains(trecho):
			_erro("o \"Continuar\" nao diz \"%s\": \"%s\"" % [trecho, continuar.text.replace("\n", " / ")])
	if jogar.text != "Nova partida":
		_erro("com partida gravada o jogar devia se chamar \"Nova partida\" e se chama \"%s\"" % jogar.text)

	# Nova partida: escolhido o modo, a pergunta - e nada apagado ainda.
	_apertar(titulo, "Conteudo/Modos/Botoes/Campanha")
	var confirma := titulo.get_node("Conteudo/Confirma") as Control
	if not confirma.visible:
		_erro("escolher o modo com partida gravada nao abriu a pergunta")
	if not (titulo.get_node("Conteudo/Confirma/Pergunta") as Label).text.contains("dia 5"):
		_erro("a pergunta de apagar nao diz qual partida vai embora")
	if not Salvamento.ha_partida():
		_erro("a partida gravada foi apagada antes da resposta")
	_apertar(titulo, "Conteudo/Confirma/Botoes/Voltar")
	if confirma.visible or not Salvamento.ha_partida():
		_erro("\"Voltar\" na pergunta nao voltou, ou apagou a partida")

	# Continuar: a partida volta e a gravacao fica ligada.
	_sem_ser_a_cena_atual(_apertar.bind(titulo, "Conteudo/Principal/Continuar"))
	if Travessia.dia != 5 or Travessia.modo != Travessia.Modo.HARDCORE or Travessia.campanha != "cachaca":
		_erro("\"Continuar\" nao trouxe a partida (dia %d, missao \"%s\")" % [Travessia.dia, Travessia.campanha])
	if not Salvamento.ligado:
		_erro("\"Continuar\" nao ligou a gravacao: a partida continuada nao gravaria mais")
	Salvamento.ligado = false

	# Apagar e comecar outra: a gravada some e a nova nasce no tutorial.
	_apertar(titulo, "Conteudo/Modos/Botoes/Campanha")
	_sem_ser_a_cena_atual(_apertar.bind(titulo, "Conteudo/Confirma/Botoes/Apagar"))
	if Salvamento.ha_partida():
		_erro("\"Apagar e comecar outra\" nao apagou a partida gravada")
	if Travessia.dia != 1 or Travessia.tutorial != "abertura" or not Salvamento.ligado:
		_erro("a partida nova nao comecou do zero com a gravacao ligada (dia %d, tutorial \"%s\", ligada %s)"
			% [Travessia.dia, Travessia.tutorial, Salvamento.ligado])
	else:
		print("  sem partida: \"Jogar\"; com partida: \"%s\", \"Nova partida\" e a pergunta antes de apagar" % continuar.text.replace("\n", " / "))
	Salvamento.ligado = false
	titulo.free()
	_limpar()
