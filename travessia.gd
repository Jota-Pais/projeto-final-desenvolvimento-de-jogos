extends Node
## O que atravessa entre os dois modos do jogo. E o unico lugar onde a rua e a
## casa se encontram.
##
## A ideia e as duas frentes se desenvolverem sem se ver: quem trabalha na casa
## le daqui o que voltou da rua, e quem trabalha na rua nao precisa saber o que
## a casa faz com isso. Nenhuma cena da rua conhece uma cena da casa, e vice
## versa - as duas conhecem so este arquivo.
##
## Registrado como autoload em project.godot, entao se chama "Travessia" de
## qualquer lugar.
##
## ## O que a rua produz, desde 30/11/2026
##
## **Balas** (vao para o cinto), **pedras e garrafas** (vao para a mao) e os
## **itens das missoes da campanha** (vao na mochila). Os documentos sairam do
## jogo em 30/11/2026, a pedido do Joao ("mata esse esquema de documentos"): a
## cura agora sai de tres ingredientes que o doutor do hospital manda buscar,
## um por dia - ver "a campanha", mais abaixo.

signal chegou_em_casa
signal saiu_para_a_rua

const CENA_DO_TITULO := "res://titulo.tscn"
const CENA_DA_RUA := "res://rua/rua.tscn"
const CENA_DA_CASA := "res://casa/casa.tscn"
## A tela de queda (queda.gd): entre a rua e a casa, quando o dia acaba a forca.
const CENA_DA_QUEDA := "res://queda.tscn"
const CENA_DO_FIM := "res://fim_de_jogo.tscn"
const CENA_INICIAL := "res://cena_inicial/cena_inicial.tscn"

const Arma := preload("res://rua/arma.gd")
const Construcao := preload("res://rua/construcao.gd")
const Mapa := preload("res://rua/mapa.gd")

## Os dois modos de jogo (Joao, 15/10/2026: "cria dois modos, um hardcore e
## um campanha, o hardcore morreu = perdeu, o campanha morreu = o personagem
## volta pra casa mas perde o dia"). A unica diferenca e o que acontece quando
## a vida zera na rua (rua/jogador.gd, levar_dano): na campanha o dia acaba
## na forca e ele acorda em casa sem o que carregava; no hardcore a partida
## acaba. Escolhido na tela de titulo; recomecar volta para la.
enum Modo { CAMPANHA, HARDCORE }

var modo := Modo.CAMPANHA

## Quantos dias existem para a cura ficar pronta.
##
## **10 desde 30/11/2026** (eram 30, decididos em 09/09/2026, quando a cura
## saia de documentos espalhados por um mapa livre). A campanha guiada tem
## sete dias de caminho - o tutorial, a farmacia, o hospital, os tres
## ingredientes e a entrega -, e os tres de folga sao os dias que podem dar
## errado (cair, amanhecer na rua, perder o que carregava). Cada dia perdido
## come a folga; sem folga, o prazo estoura e o fim e a parodia.
##
## Duas coisas sao calibradas em cima deste numero: a escalada de zumbis por
## dia (rua/cenario.gd) e o estagio dela (casa/ela.gd).
const PRAZO_DA_CURA := 10

## Qual dia esta correndo.
##
## O dia e o prazo atravessam os dois modos: a rua mostra na HUD quanto falta,
## a casa e onde a noite passa. O relogio de DENTRO de um dia - a luz que
## acaba - e coisa so da rua, e mora em rua/relogio.gd.
var dia := 1

# --- a campanha ---------------------------------------------------------------

## **A campanha (30/11/2026, decisao do Joao).** Depois do dia 1, que e o
## tutorial, o jogo e guiado: o Antonio e o doutor do hospital mandam buscar
## uma coisa por dia, pelo radio. "O jogo vai acabar sendo menos livre, mas e
## o jeito que a gente tem de conseguir finalizar ele a tempo."
##
## As missoes, na ordem. **Uma por dia**: a de amanha so e a proxima se a de
## hoje fechou (`missao_feita`); senao o dia seguinte repete a mesma, e quem
## anda e so o prazo.
##
##  - "farmacia" - buscar o antiacido do Antonio na Farmacia e entregar no
##    portao dele. Fecha na entrega;
##  - "hospital" - achar o doutor no Hospital. Fecha na conversa, em que ele
##    da a receita e entra no radio;
##  - "agua_benta", "cachaca", "melancia" - um ingrediente por dia. Fecha
##    quando o ingrediente **entra em casa pela porta**, que e a regra de
##    sempre: so vale o que passou por ela;
##  - "entrega" - levar os tres ao doutor e voltar com a cura. Fecha quando a
##    cura entra em casa; dai a noite e dela (casa/casa.gd).
##
## Quem roda cada missao na rua e rua/campanha.gd; o texto esta em
## rua/falas_da_campanha.gd. A casa so le o que esta aqui.
const MISSOES: Array[String] = ["farmacia", "hospital", "agua_benta", "cachaca", "melancia", "entrega"]

## Os tres ingredientes da cura, na ordem em que o doutor pede, com o nome que
## aparece na mochila, e a missao que busca cada um.
const INGREDIENTES: Array[String] = ["água benta", "cachaça", "melancia"]
const INGREDIENTE_DA_MISSAO := { "agua_benta": "água benta", "cachaca": "cachaça", "melancia": "melancia" }

## O frasco pronto, que o doutor entrega no ultimo dia.
const CURA := "cura"

## A missao que esta correndo, ou "" sem campanha: no dia 1 (o tutorial) e na
## cena da rua aberta direto (F6) e nas ferramentas de conferencia, em que o
## jogo e livre como antes.
var campanha := ""

## Se a missao corrente ja fechou. Quem liga e a rua (rua/campanha.gd, nas
## que fecham numa conversa) ou `receber`, quando o que a missao pedia entra
## em casa. Quem le e `sair_para_a_rua`, de manha.
var missao_feita := false

## O que ja aconteceu na campanha e nao repete - as falas de radio que ja
## tocaram, a transmissao da primeira noite, o que o doutor ja fez. Atravessa
## os dias, como `tutorial_avisos`.
var campanha_avisos := {}

## Os ingredientes que ja estao em casa, na bancada da cozinha. **Ficam em
## casa**: no dia da entrega a rua poe os tres na mochila e so os tira daqui
## quando o doutor recebe - se o dia der errado antes disso, eles continuam
## na bancada e nada se perde de vez.
var ingredientes: Array[String] = []

## Se a cura ja entrou em casa. E o que fecha a partida: com ela, a noite
## oferece dar a cura a ela.
var tem_a_cura := false

## O que entrou em casa hoje pela porta, e o que ficou na rua no dia que deu
## errado (itens de missao, pelo nome). A casa mostra um ou outro ao abrir a
## noite: sem isso, nao voltar pela porta seria indistinguivel de ter voltado
## de mao vazia. O que fica na rua **volta para onde estava**: no dia
## seguinte a missao repete e o item esta de novo no lugar dele.
var chegou_hoje: Array[String] = []
var ficou_na_rua: Array[String] = []

## Os lugares de missao em que ele entrou hoje, pelo nome do mapa (01/12/2026).
## A casa le para nao falar de "hoje" num lugar em que ele nao pisou: o boletim
## da missa na TV dizia "os que estavam la hoje" pelo numero do dia, e saiu para
## o Joao numa noite em que ele tinha ido ao bar ("a fala [...] sobre a igreja
## tocou num dia que fui no bar e nao na igreja, mas falou de 'hoje' como se
## fosse no mesmo dia"). Quem anota e rua/campanha.gd; nasce limpo toda manha.
var lugares_de_hoje: Array[String] = []

func em_campanha() -> bool:
	return campanha != ""

## Chamado pelo tutorial quando ele acaba (a 9mm entregue): a campanha comeca
## na manha seguinte, pela primeira missao. Nada muda na rua de hoje - quem le
## `campanha` e a cena que abrir amanha.
func comecar_a_campanha() -> void:
	if campanha != "":
		return
	campanha = MISSOES[0]
	missao_feita = false

## O ingrediente que a missao de hoje busca, ou "" se ela nao busca um.
func ingrediente_de_hoje() -> String:
	return INGREDIENTE_DA_MISSAO.get(campanha, "")

## Os ingredientes que ainda faltam chegar em casa, na ordem da receita.
func ingredientes_que_faltam() -> Array[String]:
	var faltam: Array[String] = []
	for ingrediente in INGREDIENTES:
		if not ingrediente in ingredientes:
			faltam.append(ingrediente)
	return faltam

## Se os tres ingredientes ja estao em casa.
func tem_os_ingredientes() -> bool:
	return ingredientes_que_faltam().is_empty()

## A missao que vem depois da corrente (a ultima fica).
func proxima_missao() -> String:
	var i := MISSOES.find(campanha)
	if i < 0:
		return campanha
	return MISSOES[mini(i + 1, MISSOES.size() - 1)]

## **O cerco do bairro abre com a campanha.** No dia 1 a regiao do tutorial e
## fechada pelo caos (rua/mapa.gd, `cerco_ligado`); da primeira missao em
## diante as saidas dela estao abertas (`Mapa.cerco_aberto`) - o Antonio diz
## no radio que a horda da noite passou por cima do bloqueio. Acertado antes
## de a cena da rua abrir, que e quando o mapa monta.
func _acertar_o_cerco() -> void:
	var aberto := em_campanha()
	if Mapa.cerco_aberto != aberto:
		Mapa.cerco_aberto = aberto
		Mapa.remontar()

# --- as balas e as armas ------------------------------------------------------

## As balas. **Voce comeca armado** (30/09/2026, regra do Joao) - menos na
## partida que comeca pelo titulo, em que a 9mm e a recompensa do tutorial. O
## que o vasculho rende sao as balas, e so elas - ver rua/arma.gd para as tres
## regras que mantem a arma servindo o vasculho em vez de virar um jogo de
## tiro.
##
## As balas sao **equipamento, nao loot**: nao ocupam vaga na mochila (estao no
## cinto) e **nao se perdem no dia que deu errado** - o mapa nao repoe, e
## perder a municao inteira seria beco sem saida sem aviso.
##
## **Por calibre** (05/10/2026, Joao: "faz um tipo de municao pra cada"):
## calibre -> quantas. A arma usa a municao do calibre dela (`municao` na
## ficha, rua/arma.gd); os nomes estao em Construcao.MUNICOES.
var balas := balas_de_comeco()

## As balas **da arma na mao**: e o que a HUD mostra e o que o tiro gasta. Ler
## e escrever aqui mexe so no calibre dela; os outros ficam em `balas`.
var municao: int:
	get:
		return balas.get(calibre_da_arma(), 0)
	set(quantas):
		balas[calibre_da_arma()] = quantas

## Com quantas balas a partida comeca: um pente de Beretta 92.
const BALAS_DE_COMECO := 15
const CALIBRE_DE_COMECO := "9mm"

## Com o que o cinto nasce: **a Beretta e um pente**, a regra de design de
## 30/09/2026. De 05/10 a 30/11/2026 nascia com 15 de cada calibre, "por
## questao de pratica pros testes"; a ferramenta que precisa de outro calibre
## (rua/conferir_arma.gd) poe no cinto ela mesma.
static func balas_de_comeco() -> Dictionary:
	return { CALIBRE_DE_COMECO: BALAS_DE_COMECO }

## O calibre da arma na mao.
func calibre_da_arma() -> String:
	return Arma.ARMAS[arma]["municao"]

## Uma caixinha achada vai para o calibre dela.
func guardar_balas(calibre: String, quantas: int) -> void:
	balas[calibre] = balas.get(calibre, 0) + quantas

## Todas as balas no cinto, de todos os calibres.
func total_de_balas() -> int:
	var total := 0
	for calibre in balas:
		total += balas[calibre]
	return total

## A arma na mao, pelo nome da ficha em rua/arma.gd (`ARMAS`). Atravessa o dia
## como as balas.
var arma := ARMA_DE_COMECO
const ARMA_DE_COMECO := "Beretta 9mm"

## As armas que ele tem, na ordem em que ganhou. **Arma se ganha em missao**
## (30/11/2026): comeca so com a Beretta, e o `Q` troca entre as que estao
## aqui (rua/arma.gd) - ate entao trocava entre as oito, auxilio de prototipo.
var armas: Array[String] = [ARMA_DE_COMECO]

## Uma arma nova, com as balas que vem com ela. Nao troca a que esta na mao.
func ganhar_arma(qual: String, com_quantas_balas := 0) -> void:
	if not qual in armas:
		armas.append(qual)
	if com_quantas_balas > 0:
		guardar_balas(Arma.ARMAS[qual]["municao"], com_quantas_balas)

## Se ele tem arma na mao. **A partida que comeca pelo titulo comeca
## desarmada** (Joao, 21/10/2026): a 9mm e a recompensa do favor do Antonio no
## dia 1 do tutorial. Fica `true` fora dele - na cena da rua aberta direto (F6)
## e nas ferramentas de conferencia, que testam a arma.
var armado := true

## O que esta na mao (21/10/2026, Joao: "ele poderia usar o scroll pra ver o
## que tem na mao, armas, pedras, equipamentos medicos, e com o botao esquerdo
## ele usa"): "arma", "pedra", "garrafa", ou "" com a mao vazia. O scroll
## passa de um para o outro (rua/mao.gd); o botao esquerdo usa.
var na_mao := "arma"

## O que se arremessa para chamar o zumbi para longe, contado: a pedra que se
## pega do chao e a garrafa que o vasculho rende. Equipamento, como as balas:
## atravessa o dia e nao ocupa a mochila.
const ARREMESSAVEIS := ["pedra", "garrafa"]
var arremessaveis := { "pedra": 0, "garrafa": 0 }

## O que da para ter na mao agora, na ordem do scroll.
func opcoes_na_mao() -> Array[String]:
	var lista: Array[String] = []
	if armado:
		lista.append("arma")
	for qual in ARREMESSAVEIS:
		if int(arremessaveis.get(qual, 0)) > 0:
			lista.append(qual)
	return lista

## O scroll: a proxima (+1) ou a anterior (-1) coisa na mao.
func passar_a_mao(passo: int) -> void:
	var lista := opcoes_na_mao()
	if lista.is_empty():
		na_mao = ""
		return
	var i := lista.find(na_mao)
	na_mao = lista[(i + passo + lista.size()) % lista.size()] if i >= 0 else lista[0]

## Se o que esta na mao acabou (a ultima pedra jogada) ou nem existe ainda
## (desarmado), a mao vai para o que tiver.
func conferir_a_mao() -> void:
	var lista := opcoes_na_mao()
	if not na_mao in lista:
		na_mao = lista[0] if not lista.is_empty() else ""

func guardar_arremessavel(qual: String, quantos := 1) -> void:
	arremessaveis[qual] = int(arremessaveis.get(qual, 0)) + quantos
	if na_mao == "":
		na_mao = qual

# --- o tutorial e o mapa visto ------------------------------------------------

## Onde o tutorial esta (rua/tutorial.gd), ou "" sem tutorial. Atravessa os
## dias como o resto. So a partida que comeca pelo titulo tem tutorial - a
## cena da rua aberta direto, nao. Quando ele acaba ("fim"), chama
## `comecar_a_campanha`.
var tutorial := ""

## As falas de radio do tutorial que ja tocaram, para nao repetir de um dia
## para o outro.
var tutorial_avisos := {}

## O que o jogador ja viu da cidade, para o mapa do M (rua/mapa_visto.gd faz a
## conta; 21/10/2026). Atravessa os dias; a partida nova zera.
var mapa_visto := PackedByteArray()

## Se o tutorial esta em andamento.
func no_tutorial() -> bool:
	return tutorial != "" and tutorial != "fim"

## Chamado pelo titulo: a partida nova, no modo escolhido, comeca no tutorial e
## desarmada. Antes da rua vem a cena inicial (cena_inicial/), que acaba nela.
func comecar_partida(qual: int) -> void:
	_zerar()
	modo = qual as Modo
	tutorial = "abertura"
	armado = false
	na_mao = ""
	_acertar_o_cerco()
	get_tree().change_scene_to_file(CENA_INICIAL)

# --- o dia que acaba e o dia que comeca ---------------------------------------

## Quais moveis do mapa ja foram vasculhados, pela chave de cada um.
##
## **O mundo esvazia e nao repoe** - e o que o PZ faz e o que o High Concept
## declara: "a geografia e fixa e o que muda e o estado do mundo". O mapa e
## gerado sempre igual, de semente fixa, entao a chave de um movel e a mesma
## todo dia e serve de nome.
##
## Vale mesmo no dia que deu errado: se voce tirou o que tinha do movel, ele
## saiu do mundo, tenha voce chegado em casa ou nao. **Menos o item da
## missao**: esse a missao poe de novo no lugar a cada dia em que ela repete
## (rua/campanha.gd) - perder o dia nao pode deixar a partida sem saida.
var moveis_vazios := {}

## Chamado pela mochila da rua quando o dia acaba pela porta de casa, com o
## que ela carregava (os itens de missao, pelo nome). Ingrediente vai para a
## bancada; a cura fecha a partida. O que nao e nem uma coisa nem outra (o
## antiacido que nao chegou ao portao do Antonio) nao serve de nada em casa.
func receber(itens: Array[String]) -> void:
	chegou_hoje.clear()
	ficou_na_rua.clear()
	for item in itens:
		if item == CURA:
			tem_a_cura = true
			chegou_hoje.append(item)
			if campanha == "entrega":
				missao_feita = true
		elif item in INGREDIENTES:
			chegou_hoje.append(item)
			if not item in ingredientes:
				ingredientes.append(item)
			if item == ingrediente_de_hoje():
				missao_feita = true

## Chamado pela mochila da rua quando o dia acaba de qualquer outro jeito, com
## o que ficou na calcada.
func perder_na_rua(itens: Array[String]) -> void:
	chegou_hoje.clear()
	ficou_na_rua = itens.duplicate()

## O que ficou na rua e se perdeu de verdade. Ingrediente que ja estava na
## bancada nao se perde: no dia da entrega ele sai de casa na mochila e, se o
## dia der errado, a campanha poe de novo na mochila no dia seguinte
## (rua/campanha.gd, `_montar_a_entrega`). Sem esta conta a queda e a casa
## diziam "amanha vai ser preciso buscar de novo" dos tres, com o prazo no
## fim (02/12/2026).
func perdido_na_rua() -> Array[String]:
	var perdido: Array[String] = []
	for item in ficou_na_rua:
		if not item in ingredientes:
			perdido.append(item)
	return perdido

## Se o dia que deu errado levava ingrediente que ja estava na bancada (ver
## `perdido_na_rua`).
func ingredientes_a_salvo() -> bool:
	for item in ficou_na_rua:
		if item in ingredientes:
			return true
	return false

## Como o dia na rua acabou. Sao tres jeitos, e eles NAO valem o mesmo:
##
##  - PELA_PORTA - voce trancou a porta por vontade propria. E o unico bom;
##  - AMANHECEU_NA_RUA - a noite passou por cima de voce e o dia virou a forca;
##  - SEM_VIDA - voce nao aguentou. Saiu em 16/09/2026 com a vida, e voltou
##    com ela em 30/09/2026.
##
## A diferenca vira consequencia na mochila: quem entra pela porta entrega o
## que carrega, quem nao entra volta de mao vazia. Por isso o motivo mora
## aqui, e nao dentro da rua.
enum FimDoDia { PELA_PORTA, AMANHECEU_NA_RUA, SEM_VIDA }

var fim_do_dia := FimDoDia.PELA_PORTA

## Chamado pela porta da sua casa, na rua - e tambem pelo relogio, quando o dia
## acaba na forca ao amanhecer, e pelo jogador, quando a vida acaba.
func entrar_em_casa(motivo := FimDoDia.PELA_PORTA) -> void:
	fim_do_dia = motivo
	chegou_em_casa.emit()
	get_tree().change_scene_to_file(cena_do_fim_do_dia(motivo))

## A cena que abre quando o dia acaba: a casa, para quem entrou pela porta; a
## tela de queda (01/12/2026, queda.gd), para quem caiu ou amanheceu na rua -
## ela conta o que aconteceu e o que se perdeu, e dai segue para a casa.
func cena_do_fim_do_dia(motivo: FimDoDia) -> String:
	return CENA_DA_CASA if motivo == FimDoDia.PELA_PORTA else CENA_DA_QUEDA

## Quantos dias sobram depois de hoje.
func dias_restantes() -> int:
	return maxi(0, PRAZO_DA_CURA - dia)

## Se hoje e o ultimo dia. Quem chama e a casa, antes de deixar sair: sair de
## novo seria depois do prazo, e o prazo se esgotar e a derrota. A regra fica
## aqui porque o prazo mora aqui; quem mostra a tela e a casa.
func e_o_ultimo_dia() -> bool:
	return dia >= PRAZO_DA_CURA

## Chamado pela casa quando o jogador sai para o dia seguinte. Nao confere o
## prazo - quem confere e quem chama, por e_o_ultimo_dia(). **E aqui que a
## campanha anda**: se a missao de ontem fechou, a de hoje e a proxima.
func sair_para_a_rua() -> void:
	dia += 1
	if em_campanha() and missao_feita:
		campanha = proxima_missao()
		missao_feita = false
	# O que chegou e o que ficou ja foram mostrados; o dia novo nasce limpo.
	chegou_hoje.clear()
	ficou_na_rua.clear()
	lugares_de_hoje.clear()
	_acertar_o_cerco()
	saiu_para_a_rua.emit()
	get_tree().change_scene_to_file(CENA_DA_RUA)

# --- o fim da partida ---------------------------------------------------------

## Como a PARTIDA acabou - nao confundir com FimDoDia, que e como o dia acabou.
##
## Os dois desfechos que o High Concept declara - ou a cura fica pronta a
## tempo, ou o prazo se esgota - e, desde 15/10/2026, o terceiro, so no modo
## hardcore: cair na rua. Na campanha cair custa o dia, nao a partida (ver
## rua/jogador.gd e `Modo`).
enum Desfecho { VITORIA, PRAZO_ESGOTADO, CAIU_NA_RUA }

var desfecho := Desfecho.VITORIA

## Se a cura esta em casa. Quem pergunta e a casa, que e onde ela e dada.
func a_cura_esta_pronta() -> bool:
	return tem_a_cura

## Fim de partida. Chamado pela casa nos dois casos: ela e quem sabe se a cura
## chegou e ela e quem segura o prazo.
func acabar_o_jogo(qual: Desfecho) -> void:
	desfecho = qual
	get_tree().change_scene_to_file(CENA_DO_FIM)

## Tudo o que atravessa o dia, de volta ao comeco - inclusive os moveis vazios,
## senao a segunda partida comecaria num mapa ja saqueado.
func _zerar() -> void:
	dia = 1
	campanha = ""
	missao_feita = false
	campanha_avisos.clear()
	ingredientes.clear()
	tem_a_cura = false
	chegou_hoje.clear()
	ficou_na_rua.clear()
	lugares_de_hoje.clear()
	arma = ARMA_DE_COMECO
	armas = [ARMA_DE_COMECO]
	armado = true
	na_mao = "arma"
	arremessaveis = { "pedra": 0, "garrafa": 0 }
	tutorial = ""
	tutorial_avisos.clear()
	mapa_visto = PackedByteArray()
	balas = balas_de_comeco()
	moveis_vazios.clear()
	fim_do_dia = FimDoDia.PELA_PORTA
	desfecho = Desfecho.VITORIA

## Comeca outra partida do zero, de volta ao titulo e nao direto a rua: a
## partida nova escolhe o modo.
func recomecar() -> void:
	_zerar()
	_acertar_o_cerco()
	get_tree().change_scene_to_file(CENA_DO_TITULO)

# --- gravar e continuar a partida ---------------------------------------------

## **A partida se grava sozinha** (01/12/2026, Joao: "quero que o jogo tenha
## save, pra continuar partidas em mais de um dia"). Quem grava e le o arquivo
## e o salvamento.gd, que percorre as variaveis deste script: **o que tem que
## durar de um dia para o outro mora aqui, em tipo simples**, e variavel nova
## entra na gravacao sozinha.
##
## Aqui fica so o quando: a cena da casa que abre e a noite daquele dia, com o
## que entrou pela porta ja entregue; a cena da rua que abre e a manha. O fim
## de jogo apaga a gravacao. E so em partida de verdade (`Salvamento.ligado`,
## que a tela de titulo liga): ferramenta de conferencia nao escreve em cima
## da partida de ninguem.
const Salvamento := preload("res://salvamento.gd")

func _ready() -> void:
	get_tree().scene_changed.connect(_ao_trocar_de_cena)

func _ao_trocar_de_cena() -> void:
	if not Salvamento.ligado:
		return
	var cena := get_tree().current_scene
	match cena.scene_file_path if cena != null else "":
		CENA_DA_CASA:
			Salvamento.gravar(self, Salvamento.NA_CASA)
		CENA_DA_RUA:
			Salvamento.gravar(self, Salvamento.NA_RUA)
		CENA_DO_FIM:
			Salvamento.apagar()

## Se ha partida gravada que da para continuar: o arquivo existe, e deste
## jogo, e o que esta nele ainda faz sentido. Quem pergunta e o titulo.
func ha_partida_para_continuar() -> bool:
	var dados := Salvamento.ler()
	return not dados.is_empty() and _o_estado_faz_sentido(dados["estado"])

## Chamado pelo titulo, em "Continuar": carrega a partida gravada e abre a
## cena em que ela parou - a casa, na noite; a rua, na manha. Devolve false, e
## deixa tudo zerado, se nao havia o que continuar.
func continuar_partida() -> bool:
	_zerar()
	if not ha_partida_para_continuar():
		_acertar_o_cerco()
		return false
	var onde := Salvamento.carregar(self)
	_acertar_o_cerco()
	get_tree().change_scene_to_file(CENA_DA_CASA if onde == Salvamento.NA_CASA else CENA_DA_RUA)
	return true

## O minimo que uma gravacao tem que ter para nao abrir uma partida
## impossivel: dia dentro do prazo, missao que existe, armas que existem.
## Gravacao de uma versao em que isto mudou e ignorada, e nao consertada.
func _o_estado_faz_sentido(estado: Dictionary) -> bool:
	var dia_gravado := int(estado.get("dia", 0))
	if dia_gravado < 1 or dia_gravado > PRAZO_DA_CURA:
		return false
	if not int(estado.get("modo", -1)) in Modo.values():
		return false
	var missao := String(estado.get("campanha", ""))
	if missao != "" and not missao in MISSOES:
		return false
	var as_armas: Variant = estado.get("armas", [])
	if not (as_armas is Array) or not Arma.ARMAS.has(estado.get("arma", "")):
		return false
	for nome in (as_armas as Array):
		if not Arma.ARMAS.has(nome):
			return false
	return true
