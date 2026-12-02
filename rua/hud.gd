extends CanvasLayer
## A HUD da rua, nos tres cantos que o one-pager do High Concept declara:
## topo = o dia e quanto falta para o prazo da cura; inferior esquerdo = o que
## voce leva no corpo; inferior direito = a mochila. Nao inventei layout - a
## peca de entrega ja disse onde cada coisa fica.
##
## **Desenhada desde 01/12/2026** (Joao, jogando: "quero uma hud de dentro do
## jogo muito mais bonita e visual"). Ate entao era texto puro, de proposito:
## a Alfa cobrava coerencia com o documento, e barra, icone e moldura eram
## polimento. O polimento chegou, e segue o que a pesquisa de HUD de jogo de
## sobrevivencia diz (ver rua/interface.gd): icone e forma no lugar de frase,
## o que decide a vida grande e de cor forte, uma cor por tipo de informacao,
## e o que muda se mexe para ser visto de canto de olho.
##
##  - **topo**: o dia, com um marcador por dia do prazo (os que ja foram, o de
##    hoje, os que faltam); a luz do dia como uma trilha do sol a lua, que vai
##    se gastando e pisca perto de anoitecer - de noite a trilha vira o quanto
##    da noite ja passou, ate a caveira; e os tres ingredientes da cura, cada
##    um num slot que acende quando esta em casa (so depois que o doutor deu a
##    receita). Embaixo, o objetivo do dia numa placa propria, que pula quando
##    muda;
##  - **inferior esquerdo**: a vida como barra (treme e deixa um rastro
##    quando voce apanha, pulsa quando esta no fim, e a borda da tela pisca
##    vermelha), e a mao como tres slots - a arma com o sprite dela e as balas
##    contadas uma a uma, a pedra e a garrafa -, com o que esta na mao aceso;
##  - **inferior direito**: a mochila e o mapa como botoes com a tecla
##    desenhada, e o que voce carrega da missao empilhado em cima, em ambar.
##
## **A saida** (01/12/2026, rodada 2): dentro de um predio grande (a Farmacia,
## o Hospital) a porta por onde se entrou pode ficar fora da tela, e o predio
## por dentro nao diz para que lado ela esta. Com voce dentro de um predio e
## a porta fora da tela, uma seta clara na beira da tela aponta para ela, com
## a plaquinha "saida" - a mesma lingua da seta ambar do objetivo
## (rua/campanha.gd), em outra cor e por dentro dela, para as duas nao se
## cobrirem. Some quando a porta entra na tela ou voce sai.
##
## Os tres Labels antigos (`Topo`, `Esquerda`, `Direita`) **continuam na cena
## e continuam recebendo o texto de antes**, invisiveis: sao a HUD em palavras,
## que as ferramentas de conferencia leem (conferir_arma, conferir_mochila,
## conferir_relogio) e que serve de roteiro para quem for mexer no desenho. O
## `Aviso` (a noite) segue sendo um Label de verdade.
##
## **O objetivo nao e daqui**: quem o escreve e o tutorial ou a campanha, num
## Label deles (`_objetivo`, e o `_aviso` curto embaixo). A HUD le o texto,
## apaga o Label de quem escreveu (pela transparencia, sem mexer no `visible`
## dele) e desenha a placa. Sem HUD na cena, o Label deles aparece como antes.
##
## Ela nao guarda estado de jogo: le o relogio, a mochila e o Travessia todo
## quadro. Se algum deles nao estiver na cena, o campo apaga em vez de
## estourar - assim a HUD pode entrar em qualquer cena de teste sem arrastar o
## resto. O que ela guarda e so o que anima (a vida que desce devagar, o pulo
## do objetivo).

const Relogio := preload("res://rua/relogio.gd")
## So para o nome da municao do calibre da arma na mao.
const Construcao := preload("res://rua/construcao.gd")
const Interface := preload("res://rua/interface.gd")
## So para a seta de saida: em que predio ele esta e onde fica a porta dele.
const Mapa := preload("res://rua/mapa.gd")

## O escurecer da tarde e da noite. **Contido de proposito** (decisao de
## direcao, 09/09/2026): a rua tem que ficar noturna sem virar tela preta - da
## para continuar lendo o bairro e achar o caminho de casa. O que aperta a
## noite e a rua encher, nao voce nao ver.
##
## COMECA_A_ESCURECER e a fracao de luz em que a tarde comeca a cair.
const COMECA_A_ESCURECER := 0.45
const ESCURO_AO_ANOITECER := 0.30
const ESCURO_NA_NOITE_FECHADA := 0.60

## Em que ponto da noite ela para de escurecer. Depois disso o escuro fica
## parado - o resto do aperto vem dos zumbis.
const NOITE_MAIS_ESCURA := 0.7

## O aviso da noite, que foi pedido junto com ela: o jogo tem que **dizer** que
## e hora de voltar, e nao so ficar dificil e esperar voce descobrir.
const AVISO_DE_ANOITECER := "Anoiteceu — melhor voltar pra casa"
const AVISO_DE_RUA_CHEIA := "A rua está enchendo — volte pra casa"
const AVISO_DE_NOITE_FECHADA := "Você não vai aguentar a noite"

const COR_DO_AVISO := Color("d8a13c")
const COR_DO_AVISO_GRAVE := Color("c0463c")

# --- as medidas do desenho ----------------------------------------------------

## A margem da tela e a altura da fila de slots de baixo.
const MARGEM := 16.0
const ALTURA_DO_SLOT := 60.0
## Os cantos de baixo tem 244 px cada.
const LARGURA_DO_CANTO := 244.0
## **A caixa de fala e uma faixa de borda a borda no pe da tela** (01/12/2026,
## rua/caixa_de_fala.gd) e passa por onde os cantos de baixo ficam. Enquanto
## ela esta na tela eles sobem para cima dela, com esta folga, e descem quando
## ela fecha - pelo radio o jogo segue, e a vida tem que continuar a vista.
const FOLGA_DA_FALA := 10.0
## Quantos px por segundo os cantos sobem e descem (a faixa entra em 0,26 s).
const RAPIDEZ_DA_SUBIDA := 700.0
const LARGURA_DA_ARMA := 128.0
const LARGURA_DO_SLOT := 52.0
const ENTRE_SLOTS := 6.0
## O painel do topo.
const TOPO_Y := 10.0
const ALTURA_DO_TOPO := 56.0
const LARGURA_DO_DIA := 156.0
const LARGURA_DA_LUZ := 214.0
const SLOT_DA_CURA := 34.0
## Com quanta luz a trilha do dia comeca a piscar (fracao do dia).
const LUZ_NO_FIM := 0.2
## Quantas balas a arma mostra uma a uma; passou disso, o numero diz o resto.
const BALAS_NA_FILA := 15
## Abaixo de quanto da vida a barra pulsa.
const VIDA_NO_FIM := 0.3
## A seta de saida: a porta conta como "na tela" ate esta distancia da borda,
## e a seta corre numa moldura por dentro do topo (o dia e o objetivo), dos
## cantos de baixo e da seta do objetivo, que fica a 46 px da borda.
const SAIDA_NA_TELA := 36.0
const SAIDA_DOS_LADOS := 92.0
const SAIDA_DO_TOPO := 128.0
## Com a caixa de fala aberta, o pe da moldura sobe junto com os cantos.
const SAIDA_DO_PE := 150.0
const COR_DA_SAIDA := Color("e8e2d6")
## O menor corpo de letra a que o objetivo e o recado encolhem para caber.
const MENOR_LETRA := 11

@onready var _anoitecer := $Anoitecer as ColorRect
@onready var _topo := $Topo as Label
@onready var _aviso := $Aviso as Label
@onready var _esquerda := $Esquerda as Label
@onready var _direita := $Direita as Label
## O Label acima da mochila, que se chama `Documentos` na cena desde quando
## documento era contado a parte (ate 30/09/2026). Vazio desde entao; continua
## na cena para quem quiser por outra coisa nele.
@onready var _acima_da_mochila := $Documentos as Label

## Onde tudo e desenhado: um Control do tamanho da tela, por baixo dos Labels.
var _tela: Control
## O relogio de quem anima (segundos desde que a HUD abriu).
var _tempo := 0.0
## A vida como a barra a mostra (desce depressa) e o rastro claro que fica
## para tras e desce devagar; -1 antes da primeira leitura.
var _vida_vista := -1.0
var _vida_rastro := -1.0
## 1 no golpe, caindo a 0: o tremor da barra e o vermelho na borda da tela.
var _golpe := 0.0
## O objetivo que esta na placa e ha quanto tempo ele mudou.
var _objetivo_visto := ""
var _desde_o_objetivo := 99.0
## O aviso curto do tutorial/campanha: o ultimo texto e quanto dele aparece.
var _recado := ""
var _recado_alfa := 0.0
## O que estava na mao no quadro anterior e ha quanto tempo trocou.
var _mao_vista := ""
var _desde_a_troca := 99.0
## As balas do quadro anterior e ha quanto tempo saiu um tiro.
var _balas_vistas := -1
var _desde_o_tiro := 99.0
## O sprite de cada arma, carregado uma vez.
var _sprites := {}
## O predio em que ele esta (indice em Mapa.mundo()["construcoes"]; -1 na rua
## ou em predio sem saida para marcar), a porta dele e onde ele estava na
## ultima conferencia. E quanto da seta de saida aparece.
var _predio := -1
var _porta := Vector2.ZERO
var _onde_conferi := Vector2.INF
var _saida_alfa := 0.0
## Quanto os cantos de baixo estao acima do lugar deles agora (ver
## FOLGA_DA_FALA), e o relogio do quadro anterior, para andar com o jogo parado.
var _subida := 0.0
var _relogio_da_subida := 0

func _ready() -> void:
	# Os Labels de texto viram dado: continuam com o texto e nao aparecem. E
	# pelo self_modulate, porque o modulate deles e o que o tutorial e a
	# campanha apagam ao entrar numa cena (ver _alfa_da_cena).
	for dado in [_topo, _esquerda, _direita]:
		(dado as Label).self_modulate.a = 0.0
	_tela = Control.new()
	_tela.name = "Desenho"
	_tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tela.draw.connect(_desenhar)
	add_child(_tela)
	# Logo acima do escurecer da noite e por baixo dos Labels: o aviso da noite
	# e escrito em cima da placa que a tela desenha para ele.
	move_child(_tela, _anoitecer.get_index() + 1)
	_aviso.add_theme_font_size_override("font_size", 19)
	_aviso.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	_aviso.add_theme_constant_override("outline_size", 5)
	_relogio_da_subida = Time.get_ticks_msec()
	get_tree().process_frame.connect(_acompanhar_a_fala)

## Os cantos de baixo sobem para cima da caixa de fala e descem quando ela
## fecha. No sinal de quadro da arvore, e nao no `_process`: a fala de perto
## para o jogo, e a HUD parada ficaria debaixo da faixa.
func _acompanhar_a_fala() -> void:
	var agora := Time.get_ticks_msec()
	var delta := minf(0.1, (agora - _relogio_da_subida) / 1000.0)
	_relogio_da_subida = agora
	var alvo := 0.0
	var altura := _altura_da_fala()
	if altura > 0.0:
		alvo = maxf(0.0, altura + FOLGA_DA_FALA - MARGEM)
	if is_equal_approx(_subida, alvo):
		return
	_subida = move_toward(_subida, alvo, RAPIDEZ_DA_SUBIDA * delta)
	if _tela != null:
		_tela.queue_redraw()

## Quanto do pe da tela a caixa de fala cobre agora (0 fechada).
func _altura_da_fala() -> float:
	var pai := get_parent()
	var caixa := pai.get_node_or_null("CaixaDeFala") if pai != null else null
	if caixa == null or not caixa.has_method("altura_na_tela"):
		return 0.0
	return float(caixa.altura_na_tela())

func _process(delta: float) -> void:
	var relogio := get_tree().get_first_node_in_group("relogio") as Relogio
	var mochila := get_tree().get_first_node_in_group("mochila")
	var jogador := get_tree().get_first_node_in_group("jogador")

	_topo.text = _linha_do_topo(relogio, mochila)
	_esquerda.text = _linha_da_esquerda(jogador)
	_direita.text = _linha_da_direita(mochila)
	_acima_da_mochila.text = ""
	_anoitecer.color.a = _quanto_escuro(relogio)
	_avisar(relogio)
	_animar(delta, jogador)
	if _tela != null:
		_tela.modulate.a = _alfa_da_cena()
		_tela.queue_redraw()

## "Dia 3 de 10  ·  faltam 7 dias  ·  21:30  ·  ingredientes 1/3"
func _linha_do_topo(relogio: Relogio, mochila: Node = null) -> String:
	var pedacos := ["Dia %d de %d" % [Travessia.dia, Travessia.PRAZO_DA_CURA]]

	var faltam := Travessia.dias_restantes()
	if faltam == 0:
		pedacos.append("ultimo dia")
	elif faltam == 1:
		pedacos.append("falta 1 dia")
	else:
		pedacos.append("faltam %d dias" % faltam)

	if relogio != null:
		pedacos.append(relogio.hora_texto())

	var cura := _linha_da_cura(mochila)
	if cura != "":
		pedacos.append(cura)
	return "   ·   ".join(pedacos)

## O objetivo principal, no lugar mais lido da tela: quanto da cura ja esta
## **em casa** - o que esta na mochila ainda nao conta, e essa diferenca e o
## jogo inteiro. Desde 30/11/2026 sao os tres ingredientes do doutor (eram os
## documentos). So aparece depois que ele deu a receita: nos dias do tutorial,
## da farmacia e do hospital o jogador ainda nao sabe que sao tres, e a HUD nao
## conta antes da historia. Sem campanha (a rua aberta direto), nada.
func _linha_da_cura(mochila: Node) -> String:
	if Travessia.tem_a_cura:
		return "a cura está em casa"
	if mochila != null and mochila.tem(Travessia.CURA):
		return "a cura está na mochila"
	if not _a_receita_e_conhecida():
		return ""
	return "ingredientes %d/%d" % [Travessia.ingredientes.size(), Travessia.INGREDIENTES.size()]

## Se a HUD ja pode contar os ingredientes: depois que o doutor deu a receita
## e enquanto eles estao (ou vao estar) na bancada. No dia da entrega os tres
## saem de casa na mochila e ficam com o doutor: a conta so vale enquanto
## estao em casa.
func _a_receita_e_conhecida() -> bool:
	var onde := Travessia.MISSOES.find(Travessia.campanha)
	if onde < 0 or onde < Travessia.MISSOES.find("agua_benta"):
		return false
	if Travessia.campanha == "entrega" and not Travessia.tem_os_ingredientes():
		return false
	return true

## O canto inferior esquerdo: o que voce leva no corpo. **A vida** (saiu em
## 16/09/2026 por decisao de mesa e voltou em 30/09/2026 a pedido do Joao;
## fome e agua continuam fora) e **a arma na mao** (`Travessia.arma`; a Beretta
## no comeco) com a conta de balas, que e o que o vasculho rende. A barra de
## verdade fica em cima da cabeca do jogador, que e onde ela importa na hora
## do aperto; aqui e o numero.
func _linha_da_esquerda(jogador: Node) -> String:
	var linhas := PackedStringArray()
	if jogador != null and "vida" in jogador:
		linhas.append("vida   %d/%d" % [roundi(jogador.get("vida")), roundi(jogador.VIDA_CHEIA)])
	# As balas do calibre da arma na mao, com o nome da municao ("15 balas
	# 9mm", "8 cartuchos calibre 12"); os outros calibres estao na tela da
	# mochila.
	# O que esta na mao (rua/mao.gd, 21/10/2026): a arma com as balas do
	# calibre dela, ou a pedra e a garrafa contadas; e o resto, para lembrar
	# que o scroll troca.
	var municao: String = Construcao.MUNICOES[Travessia.calibre_da_arma()]
	match Travessia.na_mao:
		"arma":
			if Travessia.municao == 0:
				linhas.append("%s   sem %s" % [Travessia.arma, municao])
			else:
				linhas.append("%s   %d %s" % [Travessia.arma, Travessia.municao, municao])
		"pedra", "garrafa":
			linhas.append("%s x%d   segure e solte para jogar" % [Travessia.na_mao, int(Travessia.arremessaveis[Travessia.na_mao])])
		_:
			linhas.append("maos vazias")
	var outras := PackedStringArray()
	for qual in Travessia.opcoes_na_mao():
		if qual != Travessia.na_mao:
			_nome_na_mao(outras, qual)
	if not outras.is_empty():
		linhas.append("[scroll] " + "  ".join(outras))
	# Com mais de uma arma (30/11/2026: arma se ganha em missao), a pista de
	# que o Q troca, com o nome da proxima - a mesma conta de Arma.proxima_arma.
	if Travessia.na_mao == "arma" and Travessia.armas.size() > 1:
		var i := Travessia.armas.find(Travessia.arma)
		linhas.append("[Q] " + Travessia.armas[(i + 1) % Travessia.armas.size()])
	if jogador != null and jogador.get("agachado"):
		linhas.append("agachado   [C]")
	return "\n".join(linhas)

## Como cada coisa da mao aparece na lista do scroll.
func _nome_na_mao(lista: PackedStringArray, qual: String) -> void:
	if qual == "arma":
		lista.append(Travessia.arma)
	else:
		lista.append("%s x%d" % [qual, int(Travessia.arremessaveis[qual])])

## A mochila e a do DIA - o que voce esta carregando, e nao o que ja entregou.
## Some tudo se voce nao voltar pela porta de casa. Desde 30/11/2026 ela
## carrega os itens das missoes (o antiacido, a agua benta, a cachaca, a
## melancia, a cura), e a linha diz quais, pelo nome: e uma coisa por dia, e
## saber que ela esta ali e o que faz a volta para casa valer.
##
## O "[Tab]" fica sempre na linha: e a unica pista de que existe uma tela para
## abrir.
func _linha_da_direita(mochila: Node) -> String:
	if mochila == null:
		return "mochila   —"
	var tudo: Array[String] = mochila.tudo()
	# O mapa (21/10/2026) ganha a pista dele embaixo, pelo mesmo motivo.
	if tudo.is_empty():
		return "mochila   vazia   [Tab]\nmapa   [M]"
	return "mochila   %s   [Tab]\nmapa   [M]" % ", ".join(tudo)

## O aviso vai piorando com a noite, e e ele que responde "e agora, o que eu
## faco?". Sem isso a noite so fica dificil e o jogador nao sabe por que.
func _avisar(relogio: Relogio) -> void:
	if relogio == null or not relogio.e_noite():
		_aviso.text = ""
		return

	var quanto := relogio.noite()
	if quanto < 0.35:
		_aviso.text = AVISO_DE_ANOITECER
		_aviso.add_theme_color_override("font_color", COR_DO_AVISO)
	elif quanto < NOITE_MAIS_ESCURA:
		_aviso.text = AVISO_DE_RUA_CHEIA
		_aviso.add_theme_color_override("font_color", COR_DO_AVISO)
	else:
		_aviso.text = AVISO_DE_NOITE_FECHADA
		_aviso.add_theme_color_override("font_color", COR_DO_AVISO_GRAVE)

func _quanto_escuro(relogio: Relogio) -> float:
	if relogio == null:
		return 0.0

	if relogio.e_noite():
		var quanto := minf(1.0, relogio.noite() / NOITE_MAIS_ESCURA)
		return lerpf(ESCURO_AO_ANOITECER, ESCURO_NA_NOITE_FECHADA, quanto)

	var fracao := relogio.fracao_de_luz()
	if fracao >= COMECA_A_ESCURECER:
		return 0.0
	return (1.0 - fracao / COMECA_A_ESCURECER) * ESCURO_AO_ANOITECER

# --- o que anima --------------------------------------------------------------

## Quanto da HUD aparece. O tutorial e a campanha, ao entrar numa cena de
## tarjas, apagam os Labels filhos da HUD pelo `modulate` (rua/tutorial.gd e
## rua/campanha.gd, `_cena`): o `Topo` e um deles, e o desenho inteiro segue a
## transparencia dele - some e volta junto, sem ninguem la precisar saber que
## a HUD deixou de ser Label.
func _alfa_da_cena() -> float:
	return _topo.modulate.a

func _animar(delta: float, jogador: Node) -> void:
	_tempo += delta
	_desde_o_objetivo += delta
	_desde_a_troca += delta
	_desde_o_tiro += delta
	_golpe = maxf(0.0, _golpe - delta / 0.5)

	if jogador != null and "vida" in jogador:
		var vida := float(jogador.get("vida"))
		if _vida_vista < 0.0:
			_vida_vista = vida
			_vida_rastro = vida
		if vida < _vida_vista - 0.5:
			_golpe = 1.0
		# A barra chega depressa; o rastro espera o golpe passar e desce devagar.
		_vida_vista = move_toward(_vida_vista, vida, maxf(60.0, absf(vida - _vida_vista) * 8.0) * delta)
		if _vida_rastro < _vida_vista:
			_vida_rastro = _vida_vista
		elif _golpe <= 0.3:
			_vida_rastro = move_toward(_vida_rastro, _vida_vista, 35.0 * delta)

	if Travessia.na_mao != _mao_vista:
		_mao_vista = Travessia.na_mao
		_desde_a_troca = 0.0
	var balas := Travessia.municao
	if _balas_vistas >= 0 and balas < _balas_vistas:
		_desde_o_tiro = 0.0
	_balas_vistas = balas

	_conferir_o_predio(jogador)
	_saida_alfa = move_toward(_saida_alfa, 1.0 if _a_porta_esta_fora_da_tela() else 0.0, delta / 0.25)

	var objetivo := _texto_do_guia("_objetivo")
	if objetivo != _objetivo_visto:
		_objetivo_visto = objetivo
		_desde_o_objetivo = 0.0
	var recado := _texto_do_guia("_aviso")
	if recado != "":
		_recado = recado
		_recado_alfa = minf(1.0, _recado_alfa + delta / 0.15)
	else:
		_recado_alfa = maxf(0.0, _recado_alfa - delta / 0.35)

## O texto que o tutorial ou a campanha escreveu no Label `qual` deles
## (`_objetivo`, `_aviso`), e o Label apagado: quem mostra e a HUD. Os dois
## estao na cena da rua; fala quem tiver o que dizer.
func _texto_do_guia(qual: String) -> String:
	var achado := ""
	var pai := get_parent()
	if pai == null:
		return achado
	for nome in ["Campanha", "Tutorial"]:
		var guia := pai.get_node_or_null(nome)
		if guia == null:
			continue
		var escrito: Variant = guia.get(qual)
		if not (escrito is Label) or not is_instance_valid(escrito):
			continue
		var linha := escrito as Label
		linha.modulate.a = 0.0
		if achado == "" and linha.visible and linha.text != "":
			achado = linha.text
	return achado

# --- o desenho ----------------------------------------------------------------

## O retangulo do canto de baixo a esquerda (vida e mao) e o da direita
## (mochila e mapa), na tela, onde estao agora: com a caixa de fala aberta
## eles ficam acima dela (rua/conferir_retorno.gd confere).
func canto_esquerdo() -> Rect2:
	var tela := _tamanho()
	return Rect2(MARGEM, _pe_dos_cantos(tela) - ALTURA_DO_SLOT - 62.0, LARGURA_DO_CANTO, ALTURA_DO_SLOT + 62.0)

func canto_direito() -> Rect2:
	var tela := _tamanho()
	return Rect2(tela.x - MARGEM - LARGURA_DO_CANTO, _pe_dos_cantos(tela) - ALTURA_DO_SLOT - 62.0, LARGURA_DO_CANTO, ALTURA_DO_SLOT + 62.0)

## A linha de baixo dos cantos de baixo: a margem da tela, ou acima da caixa
## de fala enquanto ela esta aberta.
func _pe_dos_cantos(tela: Vector2) -> float:
	return roundf(tela.y - MARGEM - _subida)

func _tamanho() -> Vector2:
	if _tela != null and _tela.size.x > 0.0:
		return _tela.size
	return Vector2(1280.0, 720.0)

func _desenhar() -> void:
	var tela := _tamanho()
	var relogio := get_tree().get_first_node_in_group("relogio") as Relogio
	var mochila := get_tree().get_first_node_in_group("mochila")
	var jogador := get_tree().get_first_node_in_group("jogador")
	_desenhar_o_golpe(tela)
	_desenhar_a_saida(tela)
	var y := _desenhar_o_topo(tela, relogio, mochila)
	y = _desenhar_o_objetivo(tela, y)
	y = _desenhar_o_recado(tela, y)
	_desenhar_o_aviso_da_noite(tela, y)
	_desenhar_o_corpo(tela, jogador)
	_desenhar_a_mochila(tela, mochila)

## O golpe: a borda da tela pisca vermelha. Com a vida no fim ela fica, e
## pulsa devagar.
func _desenhar_o_golpe(tela: Vector2) -> void:
	var forca := _golpe * 0.5
	if _vida_vista >= 0.0 and _vida_cheia() > 0.0 and _vida_vista / _vida_cheia() < VIDA_NO_FIM:
		forca = maxf(forca, 0.16 + 0.1 * sin(_tempo * 4.0))
	if forca <= 0.01:
		return
	var cor := Color(0.75, 0.1, 0.08, forca)
	var nada := Color(0.75, 0.1, 0.08, 0.0)
	var b := 110.0
	_tela.draw_polygon([Vector2.ZERO, Vector2(tela.x, 0.0), Vector2(tela.x, b), Vector2(0.0, b)], [cor, cor, nada, nada])
	_tela.draw_polygon([Vector2(0.0, tela.y - b), Vector2(tela.x, tela.y - b), tela, Vector2(0.0, tela.y)], [nada, nada, cor, cor])
	_tela.draw_polygon([Vector2.ZERO, Vector2(b, 0.0), Vector2(b, tela.y), Vector2(0.0, tela.y)], [cor, nada, nada, cor])
	_tela.draw_polygon([Vector2(tela.x - b, 0.0), Vector2(tela.x, 0.0), tela, Vector2(tela.x - b, tela.y)], [nada, cor, cor, nada])

func _vida_cheia() -> float:
	var jogador := get_tree().get_first_node_in_group("jogador")
	if jogador != null and "VIDA_CHEIA" in jogador:
		return float(jogador.VIDA_CHEIA)
	return 100.0

# --- o topo: o dia, a luz e a cura --------------------------------------------

## Os ingredientes da cura como a HUD os mostra: [item, estado], estado em
## "casa" (ja entrou em casa), "mochila" (esta com voce, ainda nao vale) ou
## "falta". Vazio enquanto a receita nao e conhecida. Com a cura pronta, so
## ela.
func _slots_da_cura(mochila: Node) -> Array:
	if Travessia.tem_a_cura:
		return [[Travessia.CURA, "casa"]]
	if mochila != null and mochila.tem(Travessia.CURA):
		return [[Travessia.CURA, "mochila"]]
	if not _a_receita_e_conhecida():
		return []
	var slots := []
	for ingrediente in Travessia.INGREDIENTES:
		var estado := "falta"
		if ingrediente in Travessia.ingredientes:
			estado = "casa"
		elif mochila != null and mochila.tem(ingrediente):
			estado = "mochila"
		slots.append([ingrediente, estado])
	return slots

## Devolve o y em que o proximo andar do topo comeca.
func _desenhar_o_topo(tela: Vector2, relogio: Relogio, mochila: Node) -> float:
	var t := _tela
	var cura := _slots_da_cura(mochila)
	var largura_da_cura := 0.0
	if not cura.is_empty():
		largura_da_cura = 12.0 + cura.size() * SLOT_DA_CURA + (cura.size() - 1) * 4.0 + 12.0
	var largura_da_luz := LARGURA_DA_LUZ if relogio != null else 0.0
	var largura := LARGURA_DO_DIA + largura_da_luz + largura_da_cura
	var x := roundf((tela.x - largura) / 2.0)
	var y := TOPO_Y
	Interface.painel(t, Rect2(x, y, largura, ALTURA_DO_TOPO), Interface.FUNDO, Interface.BORDA, 1, 8, 6)

	# O dia: o numero grande, quanto falta, e um marcador por dia do prazo.
	var faltam := Travessia.dias_restantes()
	var cor_do_prazo := Interface.APAGADO
	if faltam <= 1:
		cor_do_prazo = Interface.VERMELHO_CLARO
	elif faltam <= 3:
		cor_do_prazo = Interface.AMBAR
	Interface.texto(t, Vector2(x + 14.0, y + 11.0), "DIA", 11, Interface.APAGADO, 0)
	var numero := str(Travessia.dia)
	var fim_do_numero := x + 42.0 + Interface.texto(t, Vector2(x + 42.0, y + 1.0), numero, 24, Interface.CREME, 3)
	var quanto_falta := "último dia"
	if faltam == 1:
		quanto_falta = "falta 1 dia"
	elif faltam > 1:
		quanto_falta = "faltam %d dias" % faltam
	Interface.texto(t, Vector2(fim_do_numero + 8.0, y + 11.0), quanto_falta, 12, cor_do_prazo, 0)
	var prazo := Travessia.PRAZO_DA_CURA
	var passo := (LARGURA_DO_DIA - 28.0 + 3.0) / float(prazo)
	for dia in range(1, prazo + 1):
		var marca := Rect2(x + 14.0 + (dia - 1) * passo, y + 39.0, passo - 3.0, 7.0)
		if dia < Travessia.dia:
			t.draw_rect(marca, Color(Interface.AMBAR, 0.38))
		elif dia == Travessia.dia:
			var pulso := 0.75 + 0.25 * sin(_tempo * 3.0)
			t.draw_rect(marca.grow(1.0), Color(0.0, 0.0, 0.0, 0.5))
			t.draw_rect(marca, Color(Interface.AMBAR_CLARO, pulso))
		else:
			# Os que faltam: vazios, e os dois ultimos do prazo em vermelho.
			var cor := Interface.VERMELHO_CLARO if dia > prazo - 2 else Interface.APAGADO
			t.draw_rect(marca, Color(cor, 0.22))
			t.draw_rect(marca, Color(cor, 0.7), false, 1.0)

	if relogio != null:
		_desenhar_a_luz(Vector2(x + LARGURA_DO_DIA, y), relogio)
	if not cura.is_empty():
		_desenhar_a_cura(Vector2(x + LARGURA_DO_DIA + largura_da_luz, y), cura)
	return y + ALTURA_DO_TOPO + 8.0

## A luz do dia: do sol a lua, uma trilha que vai se gastando. De noite a
## trilha e a noite, da lua a caveira: cheia, amanheceu com voce na rua.
func _desenhar_a_luz(onde: Vector2, relogio: Relogio) -> void:
	var t := _tela
	t.draw_line(onde + Vector2(0.0, 9.0), onde + Vector2(0.0, ALTURA_DO_TOPO - 9.0), Interface.BORDA, 1.0)
	var noite := relogio.e_noite()
	var x0 := onde.x + 46.0
	var x1 := onde.x + LARGURA_DA_LUZ - 46.0
	var meio := onde.y + 20.0
	var trilha := Rect2(x0, meio - 4.0, x1 - x0, 8.0)
	var no_fim := not noite and relogio.fracao_de_luz() < LUZ_NO_FIM
	var pulso := 0.5 + 0.5 * sin(_tempo * 6.0)

	Interface.painel(t, trilha.grow(2.0), Color(0.0, 0.0, 0.0, 0.55), Color(0, 0, 0, 0), 0, 5)
	var quanto := relogio.noite() if noite else 1.0 - relogio.fracao_de_luz()
	var marca := x0 + (x1 - x0) * quanto
	if noite:
		# A noite que ja passou, do roxo ao vermelho.
		_faixa(Rect2(x0, trilha.position.y, marca - x0, trilha.size.y), Color("5a4a8a"), Color("c0463c"), x0, x1)
	else:
		# A luz que ainda resta, do amarelo da manha ao laranja do fim da tarde.
		var apagar := 1.0 if not no_fim else 0.6 + 0.4 * pulso
		_faixa(Rect2(marca, trilha.position.y, x1 - marca, trilha.size.y),
			Color(Color("f0c64a"), apagar), Color(Color("e2705f"), apagar), x0, x1)
	# O marcador: um losango claro em cima da trilha.
	var cor_da_marca := Interface.CREME
	if noite:
		cor_da_marca = Interface.VERMELHO_CLARO
	elif no_fim:
		cor_da_marca = Interface.AMBAR_CLARO.lerp(Interface.VERMELHO_CLARO, pulso)
	var c := Vector2(marca, meio)
	t.draw_colored_polygon([c + Vector2(0, -9), c + Vector2(7, 0), c + Vector2(0, 9), c + Vector2(-7, 0)], Color(0.0, 0.0, 0.0, 0.8))
	t.draw_colored_polygon([c + Vector2(0, -6), c + Vector2(5, 0), c + Vector2(0, 6), c + Vector2(-5, 0)], cor_da_marca)

	# As pontas: o sol e a lua de dia, a lua e a caveira de noite.
	var cor_da_ponta := Color.WHITE if not no_fim else Color(1.0, 1.0, 1.0, 0.75 + 0.25 * pulso)
	if noite:
		Interface.icone(t, "lua", Vector2(onde.x + 8.0, onde.y + 4.0), 2.0)
		Interface.icone(t, "caveira", Vector2(x1 + 6.0, onde.y + 4.0), 2.0, Color(1.0, 1.0, 1.0, 0.55 + 0.45 * relogio.noite()))
	else:
		Interface.icone(t, "sol", Vector2(onde.x + 8.0, onde.y + 4.0), 2.0, Color(1.0, 1.0, 1.0, 0.45 + 0.55 * relogio.fracao_de_luz()))
		Interface.icone(t, "lua", Vector2(x1 + 6.0, onde.y + 4.0), 2.0, cor_da_ponta)

	# A hora, embaixo, no meio.
	var cor_da_hora := Interface.CREME
	if noite:
		cor_da_hora = Interface.VERMELHO_CLARO
	elif no_fim:
		cor_da_hora = Interface.AMBAR_CLARO
	Interface.texto(t, Vector2(onde.x, onde.y + 32.0), relogio.hora_texto(), 16, cor_da_hora, 3,
		HORIZONTAL_ALIGNMENT_CENTER, LARGURA_DA_LUZ)

## Uma faixa horizontal em degrade, com a cor medida na trilha inteira (de
## `x0` a `x1`): o pedaco que sobra mostra so a parte dele do degrade.
func _faixa(r: Rect2, de: Color, ate: Color, x0: float, x1: float) -> void:
	if r.size.x <= 0.5:
		return
	var a := de.lerp(ate, clampf((r.position.x - x0) / (x1 - x0), 0.0, 1.0))
	var b := de.lerp(ate, clampf((r.end.x - x0) / (x1 - x0), 0.0, 1.0))
	_tela.draw_polygon([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)], [a, b, b, a])

## Os ingredientes da cura: aceso e com o visto verde o que ja esta em casa;
## em ambar e pulsando o que esta na mochila (ainda nao vale); apagado o que
## falta.
func _desenhar_a_cura(onde: Vector2, cura: Array) -> void:
	var t := _tela
	t.draw_line(onde + Vector2(0.0, 9.0), onde + Vector2(0.0, ALTURA_DO_TOPO - 9.0), Interface.BORDA, 1.0)
	var x := onde.x + 12.0
	var y := onde.y + (ALTURA_DO_TOPO - SLOT_DA_CURA) / 2.0
	for slot in cura:
		var item: String = slot[0]
		var estado: String = slot[1]
		var r := Rect2(x, y, SLOT_DA_CURA, SLOT_DA_CURA)
		match estado:
			"casa":
				Interface.painel(t, r, Color(0.12, 0.2, 0.13, 0.95), Interface.VERDE, 2, 6)
				Interface.icone_do_item(t, item, r.position + Vector2.ONE, 2.0)
				# O visto, no canto.
				var v := r.end - Vector2(9.0, 9.0)
				t.draw_circle(v, 7.0, Color(0.05, 0.1, 0.05, 0.95))
				t.draw_polyline([v + Vector2(-3.5, 0.0), v + Vector2(-1.0, 2.5), v + Vector2(3.5, -2.5)], Interface.VERDE, 2.0)
			"mochila":
				var pulso := 0.55 + 0.45 * sin(_tempo * 5.0)
				Interface.painel(t, r, Interface.FUNDO_CLARO, Color(Interface.AMBAR, pulso), 2, 6)
				Interface.icone_do_item(t, item, r.position + Vector2.ONE, 2.0)
			_:
				Interface.painel(t, r, Color(0.0, 0.0, 0.0, 0.4), Color(Interface.APAGADO, 0.35), 1, 6)
				Interface.icone_do_item(t, item, r.position + Vector2.ONE, 2.0, Color(0.5, 0.47, 0.44, 0.8))
		x += SLOT_DA_CURA + 4.0

# --- o objetivo, o recado e o aviso da noite ----------------------------------

## A placa do objetivo: o marcador ambar e o texto de quem guia. Quando o
## texto muda ela pula e pisca, que e o que faz o jogador olhar para cima.
func _desenhar_o_objetivo(tela: Vector2, y: float) -> float:
	if _objetivo_visto == "":
		return y
	var t := _tela
	# Objetivo comprido encolhe a letra ate caber na tela (com a folga do pulo).
	var tamanho := _letra_que_cabe(_objetivo_visto, 16, (tela.x - 2.0 * MARGEM) / 1.14 - 58.0)
	var largura := 42.0 + Interface.largura_do_texto(_objetivo_visto, tamanho) + 16.0
	var altura := 30.0
	var novo := clampf(_desde_o_objetivo / 0.45, 0.0, 1.0)
	var pulo := 1.0 + 0.14 * (1.0 - novo) * (1.0 - novo)
	var centro := Vector2(tela.x / 2.0, y + altura / 2.0)
	t.draw_set_transform(centro, 0.0, Vector2(pulo, pulo))
	var r := Rect2(-largura / 2.0, -altura / 2.0, largura, altura)
	# Os primeiros segundos de um objetivo novo: a moldura acesa.
	var aceso := clampf(1.0 - (_desde_o_objetivo - 0.45) / 3.0, 0.0, 1.0)
	var borda := Color(Interface.AMBAR, 0.45 + 0.55 * aceso)
	Interface.painel(t, r, Interface.FUNDO, borda, 1 if aceso < 0.05 else 2, 15, 5)
	Interface.icone(t, "alvo", r.position + Vector2(6.0, -1.0), 2.0)
	Interface.texto(t, r.position + Vector2(42.0, 4.0 + (16 - tamanho) * 0.7), _objetivo_visto, tamanho, Interface.AMBAR_CLARO, 3)
	if novo < 1.0:
		Interface.painel(t, r, Color(Interface.AMBAR_CLARO, 0.55 * (1.0 - novo)), Color(0, 0, 0, 0), 0, 15)
	t.draw_set_transform(Vector2.ZERO)
	return y + altura + 6.0

## O aviso curto do tutorial e da campanha ("Voce pegou: agua benta").
func _desenhar_o_recado(tela: Vector2, y: float) -> float:
	if _recado == "" or _recado_alfa <= 0.01:
		return y
	var t := _tela
	var tamanho := _letra_que_cabe(_recado, 14, tela.x - 2.0 * MARGEM - 28.0)
	var largura := Interface.largura_do_texto(_recado, tamanho) + 28.0
	var r := Rect2(roundf((tela.x - largura) / 2.0), y - 6.0 * (1.0 - _recado_alfa), largura, 24.0)
	Interface.painel(t, r, Color(Interface.FUNDO, Interface.FUNDO.a * _recado_alfa), Color(Interface.CREME, 0.25 * _recado_alfa), 1, 12)
	Interface.texto(t, r.position + Vector2(14.0, 3.0 + (14 - tamanho) * 0.7), _recado, tamanho, Color(Color("d8e0c8"), _recado_alfa), 0)
	return y + 30.0

## O maior corpo de letra, de `maior` para baixo, em que `texto` cabe em
## `largura`. Os textos do jogo cabem todos no maior; isto e para o que vier.
func _letra_que_cabe(texto: String, maior: int, largura: float) -> int:
	var tamanho := maior
	while tamanho > MENOR_LETRA and Interface.largura_do_texto(texto, tamanho) > largura:
		tamanho -= 1
	return tamanho

## A placa por tras do aviso da noite, que e um Label (as ferramentas leem o
## texto dele): a HUD so o poe no lugar e pinta o fundo, pulsando.
func _desenhar_o_aviso_da_noite(tela: Vector2, y: float) -> void:
	_aviso.offset_top = y
	_aviso.offset_bottom = y + 34.0
	if _aviso.text == "":
		return
	var grave := _aviso.text == AVISO_DE_NOITE_FECHADA
	var cor := COR_DO_AVISO_GRAVE if grave else COR_DO_AVISO
	var pulso := 0.5 + 0.5 * sin(_tempo * (6.0 if grave else 3.0))
	var largura := Interface.largura_do_texto(_aviso.text, 19) + 76.0
	var r := Rect2(roundf((tela.x - largura) / 2.0), y, largura, 34.0)
	Interface.painel(_tela, r, Color(0.09, 0.05, 0.04, 0.88), Color(cor, 0.45 + 0.55 * pulso), 2, 6, 6)
	Interface.icone(_tela, "caveira" if grave else "lua", r.position + Vector2(6.0, 1.0), 2.0)
	Interface.icone(_tela, "casa", Vector2(r.end.x - 38.0, r.position.y + 1.0), 2.0)

# --- o canto de baixo a esquerda: a vida e a mao ------------------------------

func _desenhar_o_corpo(tela: Vector2, jogador: Node) -> void:
	var x := MARGEM
	var y := _pe_dos_cantos(tela) - ALTURA_DO_SLOT
	_desenhar_a_mao(Vector2(x, y))
	if _maos_ocupadas(jogador):
		_desenhar_as_maos_ocupadas(Rect2(x, y, LARGURA_DO_CANTO, ALTURA_DO_SLOT))
	if jogador != null and "vida" in jogador and _vida_vista >= 0.0:
		_desenhar_a_vida(Vector2(x, y - 30.0))
	_desenhar_as_dicas(Vector2(x, y - 56.0), jogador)

## A vida: o coracao e a barra. O rastro claro e o que o golpe tirou; a barra
## treme no golpe e pulsa quando esta no fim.
func _desenhar_a_vida(onde: Vector2) -> void:
	var t := _tela
	var cheia := _vida_cheia()
	var fracao := clampf(_vida_vista / cheia, 0.0, 1.0)
	var no_fim := fracao < VIDA_NO_FIM
	var pulso := 0.5 + 0.5 * sin(_tempo * 7.0)
	var tremor := Vector2.ZERO
	if _golpe > 0.0:
		tremor = Vector2(sin(_tempo * 70.0), cos(_tempo * 57.0)) * 4.0 * _golpe
	onde += tremor
	var barra := Rect2(onde.x + 38.0, onde.y + 3.0, LARGURA_DO_CANTO - 38.0, 18.0)
	Interface.painel(t, barra, Color(0.0, 0.0, 0.0, 0.7), Color(Interface.CREME, 0.3), 1, 5, 4)
	var dentro := barra.grow(-3.0)
	# O rastro do golpe.
	var rastro := clampf(_vida_rastro / cheia, 0.0, 1.0)
	if rastro > fracao:
		t.draw_rect(Rect2(dentro.position, Vector2(dentro.size.x * rastro, dentro.size.y)), Color(Interface.CREME, 0.75))
	var cor := Interface.VERMELHO
	if no_fim:
		cor = Interface.VERMELHO.lerp(Interface.VERMELHO_CLARO, pulso)
	if _golpe > 0.0:
		cor = cor.lerp(Color.WHITE, _golpe * 0.6)
	var cheio := Rect2(dentro.position, Vector2(dentro.size.x * fracao, dentro.size.y))
	t.draw_rect(cheio, cor)
	# O brilho de cima, e os tracos de 10 em 10.
	t.draw_rect(Rect2(cheio.position, Vector2(cheio.size.x, 3.0)), Color(1.0, 1.0, 1.0, 0.22))
	for i in range(1, 10):
		var tx := dentro.position.x + dentro.size.x * i / 10.0
		t.draw_line(Vector2(tx, dentro.position.y), Vector2(tx, dentro.end.y), Color(0.0, 0.0, 0.0, 0.45), 1.0)
	Interface.texto(t, Vector2(barra.position.x, barra.position.y + 1.0), str(roundi(_vida_vista)), 12, Interface.CREME, 3,
		HORIZONTAL_ALIGNMENT_RIGHT, barra.size.x - 7.0)
	var cor_do_coracao := Color.WHITE
	if no_fim:
		cor_do_coracao = Color(1.0, 1.0, 1.0, 0.6 + 0.4 * pulso)
	Interface.icone(t, "coracao", onde + Vector2(0.0, -4.0), 2.0, cor_do_coracao)

## A mao: a arma, a pedra e a garrafa, cada uma no seu slot; a que esta na mao
## fica acesa e sobe um nada quando o scroll chega nela.
func _desenhar_a_mao(onde: Vector2) -> void:
	var subida := -3.0 * (1.0 - clampf(_desde_a_troca / 0.12, 0.0, 1.0)) - 2.0
	var arma := Rect2(onde, Vector2(LARGURA_DA_ARMA, ALTURA_DO_SLOT))
	var com_a_arma := Travessia.na_mao == "arma" and Travessia.armado
	if com_a_arma:
		arma.position.y += subida
	_desenhar_a_arma(arma, com_a_arma)
	var x := onde.x + LARGURA_DA_ARMA + ENTRE_SLOTS
	for qual in Travessia.ARREMESSAVEIS:
		var r := Rect2(x, onde.y, LARGURA_DO_SLOT, ALTURA_DO_SLOT)
		var aceso: bool = Travessia.na_mao == qual
		if aceso:
			r.position.y += subida
		_desenhar_o_arremessavel(r, qual, aceso)
		x += LARGURA_DO_SLOT + ENTRE_SLOTS

func _sprite_da_arma(nome: String) -> Texture2D:
	if not _sprites.has(nome):
		var ficha: Dictionary = Travessia.Arma.ARMAS.get(nome, {})
		var caminho := "%s%s.png" % [Travessia.Arma.PASTA_DOS_DESENHOS, ficha.get("desenho", "")]
		_sprites[nome] = load(caminho) if ResourceLoader.exists(caminho) else null
	return _sprites[nome]

func _desenhar_a_arma(r: Rect2, acesa: bool) -> void:
	var t := _tela
	Interface.slot(t, r, acesa)
	if not Travessia.armado:
		# O dia 1 comeca desarmado: a mao vazia.
		Interface.icone(t, "mao", r.position + Vector2(10.0, 14.0), 2.0, Color(1.0, 1.0, 1.0, 0.5))
		Interface.texto(t, r.position + Vector2(50.0, 22.0), "desarmado", 12, Interface.APAGADO, 0)
		return
	var apagar := 1.0 if acesa else 0.55
	Interface.texto(t, r.position + Vector2(8.0, 4.0), Travessia.arma, 11, Color(Interface.CREME if acesa else Interface.APAGADO, apagar + 0.2), 0)
	# O coice: o sprite recua um nada no tiro.
	var coice := 4.0 * (1.0 - clampf(_desde_o_tiro / 0.1, 0.0, 1.0))
	Interface.pixel_em(t, _sprite_da_arma(Travessia.arma), Rect2(r.position + Vector2(8.0 - coice, 18.0), Vector2(r.size.x - 16.0, 26.0)),
		Color(1.0, 1.0, 1.0, apagar), 4.0)
	# Com mais de uma arma, a tecla que troca.
	if Travessia.armas.size() > 1:
		Interface.tecla(t, r.position + Vector2(r.size.x - 26.0, 3.0), "Q", 10, Color(Interface.CREME, apagar))
	_desenhar_as_balas(Rect2(r.position.x + 8.0, r.end.y - 13.0, r.size.x - 16.0, 9.0), apagar)

## As balas do calibre da arma na mao, uma a uma (o cartucho da escopeta e
## mais gordo e vermelho), e o numero. Sem bala, o aviso pisca.
func _desenhar_as_balas(r: Rect2, apagar: float) -> void:
	var t := _tela
	var balas := Travessia.municao
	if balas <= 0:
		var pisca := 0.55 + 0.45 * sin(_tempo * 8.0)
		Interface.texto(t, Vector2(r.position.x, r.position.y - 4.0), "SEM BALAS", 11, Color(Interface.VERMELHO_CLARO, pisca), 2)
		return
	var cartucho: bool = Travessia.Arma.ARMAS.get(Travessia.arma, {}).get("classe", "") == "escopeta"
	var largura := 5.0 if cartucho else 3.0
	var passo := largura + 2.0
	var cabem := mini(BALAS_NA_FILA, int((r.size.x - 26.0) / passo))
	var mostradas := mini(balas, cabem)
	var corpo := Color(Interface.VERMELHO if cartucho else Color("f0c64a"), apagar)
	var ponta := Color(Color("f0c64a") if cartucho else Color("b9783a"), apagar)
	for i in mostradas:
		var x := r.position.x + i * passo
		# A ultima bala salta quando sai um tiro.
		t.draw_rect(Rect2(x - 1.0, r.position.y - 1.0, largura + 2.0, r.size.y + 2.0), Color(0.0, 0.0, 0.0, 0.6 * apagar))
		if cartucho:
			t.draw_rect(Rect2(x, r.position.y, largura, r.size.y - 3.0), corpo)
			t.draw_rect(Rect2(x, r.end.y - 3.0, largura, 3.0), ponta)
		else:
			t.draw_rect(Rect2(x, r.position.y + 3.0, largura, r.size.y - 3.0), corpo)
			t.draw_rect(Rect2(x, r.position.y, largura, 3.0), ponta)
	var cor_do_numero := Interface.CREME
	if balas <= 3:
		cor_do_numero = Interface.VERMELHO_CLARO
	elif balas <= 6:
		cor_do_numero = Interface.AMBAR
	var tiro := 1.0 - clampf(_desde_o_tiro / 0.15, 0.0, 1.0)
	Interface.texto(t, Vector2(r.position.x, r.position.y - 6.0 - 2.0 * tiro), str(balas), 14,
		Color(cor_do_numero.lerp(Color.WHITE, tiro), apagar), 3, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x)

func _desenhar_o_arremessavel(r: Rect2, qual: String, aceso: bool) -> void:
	var t := _tela
	var quantos := int(Travessia.arremessaveis.get(qual, 0))
	Interface.slot(t, r, aceso and quantos > 0)
	var onde := r.position + Vector2((r.size.x - 32.0) / 2.0, 8.0)
	if quantos <= 0:
		Interface.icone(t, qual, onde, 2.0, Color(0.3, 0.28, 0.26, 0.6))
		return
	Interface.icone(t, qual, onde, 2.0, Color(1.0, 1.0, 1.0, 1.0 if aceso else 0.7))
	Interface.texto(t, Vector2(r.position.x, r.end.y - 21.0), "×%d" % quantos, 14,
		Interface.CREME if aceso else Interface.APAGADO, 3, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 6.0)

## Com a melancia nos bracos (rua/jogador.gd, `carregando_peso`) nao ha arma,
## pedra nem garrafa na mao. Ate 01/12/2026 a HUD so apagava os tres slots, e
## parecia defeito; agora um veu cobre os tres e diz o que houve e como sair.
func _maos_ocupadas(jogador: Node) -> bool:
	return jogador != null and jogador.has_method("carregando_peso") and bool(jogador.carregando_peso())

func _desenhar_as_maos_ocupadas(r: Rect2) -> void:
	var t := _tela
	Interface.painel(t, r, Color(0.05, 0.04, 0.035, 0.82), Color(Interface.AMBAR, 0.75), 2, 6, 4)
	var mochila := get_tree().get_first_node_in_group("mochila")
	var peso := "melancia" if mochila != null and mochila.tem("melancia") else "caixa"
	Interface.icone_do_item(t, peso, r.position + Vector2(10.0, 14.0), 2.0)
	Interface.texto(t, r.position + Vector2(52.0, 9.0), "mãos ocupadas", 15, Interface.AMBAR_CLARO, 0)
	# Largar e num toque (01/12/2026): o clique de atirar ou o Q, sem abrir a
	# mochila, que fecha a cada golpe de zumbi.
	var fim := r.position.x + 52.0 + Interface.tecla(t, r.position + Vector2(52.0, 32.0), "clique", 10)
	Interface.texto(t, Vector2(fim + 6.0, r.position.y + 34.0), "larga e saca a arma", 11, Interface.APAGADO, 0)

## A linha de cima do canto: o que as maos fazem agora. Agachado, a dica do
## arremesso, e a roda do mouse que troca o que esta na mao.
func _desenhar_as_dicas(onde: Vector2, jogador: Node) -> void:
	var t := _tela
	var x := onde.x
	var agachado := jogador != null and bool(jogador.get("agachado"))
	var jogando: bool = Travessia.na_mao in Travessia.ARREMESSAVEIS
	if agachado:
		var largura := 20.0 + Interface.largura_do_texto("agachado", 12) + 34.0
		Interface.painel(t, Rect2(x, onde.y, largura, 22.0), Interface.FUNDO, Color(Interface.AZUL, 0.6), 1, 11, 3)
		Interface.icone(t, "agachado", Vector2(x + 4.0, onde.y + 3.0), 1.0, Interface.AZUL)
		Interface.texto(t, Vector2(x + 23.0, onde.y + 3.0), "agachado", 12, Interface.AZUL, 0)
		Interface.tecla(t, Vector2(x + largura - 25.0, onde.y + 1.0), "C", 10)
		x += largura + 6.0
	if jogando:
		# A dica do arremesso: na linha, ou na de cima quando ele tambem esta
		# agachado (01/12/2026: agachado com a pedra na mao, que e como o
		# tutorial ensina a jogar, a dica sumia).
		var sobe := 22.0 if agachado else 0.0
		Interface.texto(t, Vector2(onde.x, onde.y + 4.0 - sobe), "segure e solte para jogar", 12, Interface.AMBAR_CLARO, 3)
		if not agachado:
			return
	# A roda do mouse, a direita, se ha o que trocar (e maos para trocar).
	if Travessia.opcoes_na_mao().size() > 1 and not _maos_ocupadas(jogador):
		var fim := onde.x + LARGURA_DO_CANTO
		var texto := "troca"
		var largura_do_texto := Interface.largura_do_texto(texto, 11)
		Interface.texto(t, Vector2(fim - largura_do_texto, onde.y + 5.0), texto, 11, Interface.APAGADO, 3)
		var rato := Rect2(fim - largura_do_texto - 18.0, onde.y + 2.0, 12.0, 18.0)
		Interface.painel(t, rato, Color(0.0, 0.0, 0.0, 0.6), Color(Interface.CREME, 0.7), 1, 6)
		var roda := 2.0 * sin(_tempo * 4.0)
		t.draw_line(rato.position + Vector2(6.0, 4.0 + roda), rato.position + Vector2(6.0, 8.0 + roda), Interface.AMBAR, 2.0)

# --- a saida ------------------------------------------------------------------

## Em que predio ele esta e onde fica a porta dele. Conferido quando ele anda
## um pouco, nao a cada quadro. A sua casa (entra-se pela porta, com o E) e a
## casa selada nao tem saida para marcar.
func _conferir_o_predio(jogador: Node) -> void:
	var corpo := jogador as Node2D
	if corpo == null:
		_predio = -1
		return
	if corpo.global_position.distance_squared_to(_onde_conferi) < 16.0 * 16.0:
		return
	_onde_conferi = corpo.global_position
	_predio = Mapa.construcao_em(corpo.global_position)
	if _predio < 0:
		return
	var construcao: Dictionary = Mapa.mundo()["construcoes"][_predio]
	if construcao.get("sua", false) or construcao.get("selada", false):
		_predio = -1
		return
	_porta = Construcao.porta_de(construcao)

## A porta do predio em que ele esta, na tela.
func _porta_na_tela() -> Vector2:
	return get_viewport().get_canvas_transform() * _porta

func _a_porta_esta_fora_da_tela() -> bool:
	if _predio < 0:
		return false
	var tela := _tamanho()
	return not Rect2(Vector2.ONE * SAIDA_NA_TELA, tela - Vector2.ONE * SAIDA_NA_TELA * 2.0).has_point(_porta_na_tela())

## Onde a seta de saida esta na tela agora (a ponta dela), ou INF se ela nao
## esta aparecendo. As ferramentas de conferencia leem.
func ponta_da_saida() -> Vector2:
	if _saida_alfa <= 0.01 or _predio < 0:
		return Vector2.INF
	return _ponta_e_rumo(_tamanho())[0]

## [a ponta da seta, para onde ela aponta]: no cruzamento da moldura com a
## linha que vai do meio dela ate a porta.
func _ponta_e_rumo(tela: Vector2) -> Array:
	var pe := SAIDA_DO_PE + _subida
	var moldura := Rect2(SAIDA_DOS_LADOS, SAIDA_DO_TOPO, tela.x - SAIDA_DOS_LADOS * 2.0, tela.y - SAIDA_DO_TOPO - pe)
	var centro := moldura.get_center()
	var rumo := _porta_na_tela() - centro
	if rumo.length() < 1.0:
		return [centro, Vector2.UP]
	rumo = rumo.normalized()
	var alcance := INF
	if absf(rumo.x) > 0.001:
		alcance = minf(alcance, (moldura.size.x / 2.0) / absf(rumo.x))
	if absf(rumo.y) > 0.001:
		alcance = minf(alcance, (moldura.size.y / 2.0) / absf(rumo.y))
	return [centro + rumo * alcance, rumo]

## A seta clara e a plaquinha "saida" atras dela.
func _desenhar_a_saida(tela: Vector2) -> void:
	if _saida_alfa <= 0.01 or _predio < 0:
		return
	var t := _tela
	var par := _ponta_e_rumo(tela)
	var ponta: Vector2 = par[0]
	var rumo: Vector2 = par[1]
	var lado := Vector2(-rumo.y, rumo.x)
	var alfa := _saida_alfa
	# A seta vai e volta um nada no rumo da porta. Cheia e de contorno grosso:
	# o piso da farmacia e o do hospital sao claros, e seta clara meio
	# transparente sumia neles.
	ponta += rumo * 3.0 * sin(_tempo * 4.0)
	var fundo := ponta - rumo * 20.0
	t.draw_colored_polygon(PackedVector2Array([ponta + rumo * 6.0, fundo - rumo * 4.0 + lado * 16.0, fundo - rumo * 4.0 - lado * 16.0]),
		Color(0.05, 0.04, 0.035, 0.9 * alfa))
	t.draw_colored_polygon(PackedVector2Array([ponta, fundo + lado * 10.0, fundo - lado * 10.0]), Color(COR_DA_SAIDA, alfa))
	# A plaquinha: a porta e a palavra, atras da seta.
	var palavra := "saída"
	var tamanho := Vector2(28.0 + Interface.largura_do_texto(palavra, 13) + 12.0, 26.0)
	var recuo := 30.0 + absf(rumo.x) * tamanho.x / 2.0 + absf(rumo.y) * tamanho.y / 2.0
	var r := Rect2((ponta - rumo * recuo - tamanho / 2.0).round(), tamanho)
	Interface.painel(t, r, Color(Interface.FUNDO_FORTE, Interface.FUNDO_FORTE.a * alfa), Color(COR_DA_SAIDA, 0.8 * alfa), 1, 13, 5)
	Interface.icone(t, "porta", r.position + Vector2(7.0, 5.0), 1.0, Color(1.0, 1.0, 1.0, alfa))
	Interface.texto(t, r.position + Vector2(28.0, 4.0), palavra, 13, Color(COR_DA_SAIDA, alfa), 0)

# --- o canto de baixo a direita: a mochila e o mapa ----------------------------

func _desenhar_a_mochila(tela: Vector2, mochila: Node) -> void:
	var t := _tela
	var largura := 56.0
	var y := _pe_dos_cantos(tela) - ALTURA_DO_SLOT
	var do_mapa := Rect2(tela.x - MARGEM - largura, y, largura, ALTURA_DO_SLOT)
	var da_mochila := Rect2(do_mapa.position.x - ENTRE_SLOTS - largura, y, largura, ALTURA_DO_SLOT)
	_desenhar_o_botao(do_mapa, "mapa", "M")
	var itens: Array[String] = []
	if mochila != null:
		itens = mochila.tudo()
	var carregando := not itens.is_empty()
	Interface.slot(t, da_mochila, carregando)
	Interface.icone(t, "mochila", da_mochila.position + Vector2(12.0, 5.0), 2.0, Color(1.0, 1.0, 1.0, 1.0 if carregando else 0.75))
	var tecla := Interface.largura_da_tecla("Tab", 11)
	Interface.tecla(t, Vector2(da_mochila.position.x + (largura - tecla) / 2.0, da_mochila.end.y - 22.0), "Tab", 11)
	if not carregando:
		return
	# Quantos itens, na bolinha do canto.
	var c := da_mochila.position + Vector2(largura - 6.0, 6.0)
	t.draw_circle(c, 10.0, Color(0.0, 0.0, 0.0, 0.85))
	t.draw_circle(c, 8.5, Interface.AMBAR)
	Interface.texto(t, c + Vector2(-10.0, -9.0), str(itens.size()), 13, Color("1a1512"), 0, HORIZONTAL_ALIGNMENT_CENTER, 20.0)
	# O que esta dentro, empilhado para cima: e o que faz a volta valer.
	var pulso := 0.6 + 0.4 * sin(_tempo * 3.0)
	var linha := y - 44.0
	var mostrados := mini(itens.size(), 3)
	for i in mostrados:
		var item := itens[itens.size() - 1 - i]
		var r := Rect2(tela.x - MARGEM - 38.0, linha, 38.0, 38.0)
		Interface.painel(t, r, Interface.FUNDO_CLARO, Color(Interface.AMBAR, pulso), 2, 6, 4)
		Interface.icone_do_item(t, item, r.position + Vector2(3.0, 3.0), 2.0)
		Interface.texto(t, Vector2(tela.x - MARGEM - LARGURA_DO_CANTO, linha + 10.0), item, 14, Interface.AMBAR_CLARO, 4,
			HORIZONTAL_ALIGNMENT_RIGHT, LARGURA_DO_CANTO - 46.0)
		linha -= 42.0
	if itens.size() > mostrados:
		Interface.texto(t, Vector2(tela.x - MARGEM - LARGURA_DO_CANTO, linha + 20.0), "+%d" % (itens.size() - mostrados), 13,
			Interface.AMBAR, 3, HORIZONTAL_ALIGNMENT_RIGHT, LARGURA_DO_CANTO)

func _desenhar_o_botao(r: Rect2, icone: String, letra: String) -> void:
	Interface.slot(_tela, r, false)
	Interface.icone(_tela, icone, r.position + Vector2(12.0, 5.0), 2.0, Color(1.0, 1.0, 1.0, 0.85))
	var tecla := Interface.largura_da_tecla(letra, 11)
	Interface.tecla(_tela, Vector2(r.position.x + (r.size.x - tecla) / 2.0, r.end.y - 22.0), letra, 11)
