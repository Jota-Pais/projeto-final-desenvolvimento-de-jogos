extends Node2D
## A arma na mao do jogador. **Ela existe para comprar tempo para o vasculho**,
## e nao para virar um jogo de tiro.
##
## Tres regras a mantem dentro da core mechanic em vez de competindo com ela:
##
##  1. **voce comeca armado** (30/09/2026, regra do Joao - ate aqui a arma
##     estava na armaria da delegacia e achar a arma era recompensa de
##     vasculhar). A Beretta nao e loot: e o que voce tem desde o primeiro dia,
##     com um pente;
##  2. **as balas vem do vasculho**, e so delas. Toda gaveta, caixa e geladeira
##     do mapa pode render uma caixinha de balas, e nao ha outra fonte. Atirar
##     gasta o que voce vasculhou;
##  3. **o tiro chama a horda**, e num raio muito maior que o chamado de um
##     zumbi que enxergou voce (900 contra 350 px na Beretta). O tiro resolve
##     um problema e cria um maior - e a regra do PZ, e e o que faz a arma
##     continuar sendo pressao sobre a mesma acao.
##
## Ela **nao** mata de um tiro desde 03/10/2026: o Joao pediu que o zumbi tenha
## vida ("sofrendo dano e morrendo"). Cada projetil tira `dano` da vida dele
## (zumbi.gd, VIDA_CHEIA). **Vida e dano se contam em unidade de vida, nao em
## balas** (regra dele, 05/10/2026): a vida e 100 e a Beretta tira 20, o que
## da cinco tiros "por enquanto" - cada arma tem o seu dano. Ate 03/10 a regra
## era matar de uma vez, com o argumento de que um zumbi que aguenta varios
## tiros so multiplica o estrondo; o argumento continua valendo como custo:
## cinco tiros sao cinco estrondos e cinco balas, e o pente de 15 derruba tres.
##
## O High Concept declara que "o jogador luta ou esquiva dos zumbis" - esta e a
## parte da luta. A esquiva nao e mecanica: e andar evitando, que sempre deu
## para fazer porque o zumbi e mais lento que voce.
##
## ## As oito armas (05/10/2026)
##
## O Joao fechou a lista: curtas **Revolver 38** e **Beretta 9mm**; escopetas
## **Doze 2 canos** e **Benelli semiauto**; submetralhadoras **CTT40** e
## **Fireagle 9mm**; fuzis **Fall** e **M4**. Por isso este no e generico: a
## ficha de cada uma esta em ARMAS, e qual esta na mao e `Travessia.arma`.
## **So a lista e dele - os numeros das fichas sao proposta minha**, para as
## oito existirem e darem para sentir; ele calibra. **A municao e por calibre**
## (05/10: "faz um tipo de municao pra cada"): `municao` na ficha e o calibre,
## os nomes estao em Construcao.MUNICOES, e `Travessia.municao` le e gasta as
## balas do calibre da arma na mao. O que ainda nao foi decidido: como se
## consegue outra arma (hoje `Q` troca, auxilio de prototipo) e a raridade de
## cada calibre no vasculho (hoje peso igual).
##
## ## A arma na mao (05/10/2026)
##
## O Joao pediu "uma versao dele com a arma na mao", sem gerar nada. A arma nao
## esta desenhada no boneco: e o `Sprite2D` filho deste no (`Desenho`), com o
## PNG de `rua/arte/armas/<desenho>.png` da ficha - desenhados em pixel, a mao
## (design/desenhar_armas.js). Este script o poe na mao e aponta para
## onde o jogador olha (`apontar`). Apontada para a esquerda, a arma e
## espelhada no eixo y para o cabo continuar para baixo; apontada para longe da
## camera, o jogador a poe atras do corpo. Trocar de arma e trocar a ficha; o
## boneco nao muda e nao custa geracao.
##
## ## Segurar com logica e peso (01/12/2026)
##
## O Joao, jogando: "o personagem nao tem animacao correta de segurar a arma,
## ela so ta grudada na mao dele sem nenhuma fisica ou logica". Ate aqui a
## arma ia na mao desenhada do boneco, no quadril, virada para onde ele
## andava, e era um risco de 12 px. Agora o desenho e maior
## (design/desenhar_armas.js) e ela tem **duas posturas**, como em Project
## Zomboid, e o caminho entre elas:
##
##  - **baixa** (andando, correndo, parado sem mirar): o cano para o chao,
##    abaixo de para onde ele olha (INCLINACAO_BAIXA) - a curta na mao que o
##    desenho ja tem, balancando com o braco; a longa atravessada na frente do
##    corpo, nas duas maos;
##  - **erguida** (`erguer`, que o jogador liga enquanto mira: o botao direito
##    segurado, ou o tiro e meio segundo depois dele): sobe para a altura do
##    peito e **segue o mouse de forma continua**, com o angulo suavizado
##    (PRESSA_DA_MIRA), e nao mais nos oito setores do corpo.
##
## O tiro tem **mola**: a arma recua pelo cano e o cano sobe (`_recuo`,
## `_subida`) na hora, e volta amortecida, passando um nada do ponto. O quanto
## vem do `coice` da ficha: a Doze chuta o dobro da Beretta, e a rajada
## acumula ate um teto. Trocar de arma (`Q`) e receber a primeira tem gesto:
## a arma baixa, gira e volta com a nova. **O tiro nao mudou de regra** - de
## onde sai, o dano, o alcance e o estrondo sao os de antes; isto e so como se
## ve.
##
## Quem acha a mao e o ombro e desenha os bracos ate a empunhadura e o
## rua/bracos.gd; este no decide a postura e o angulo e poe o sprite. A arma
## fica do lado para onde aponta (`lado`).

## So para a guarda do `aberta`: nao se atira com a mochila aberta.
const TelaDaMochila := preload("res://rua/tela_da_mochila.gd")
const TelaDoMapa := preload("res://rua/tela_do_mapa.gd")

## As camadas de colisao (rua/camadas.gd): o tiro para em muro e passa por
## grade, alambrado, tabua e chapa fina.
const Camadas := preload("res://rua/camadas.gd")

## A ficha de cada arma. `dano` e por projetil, em unidade de vida;
## `projeteis` e quantos saem por tiro (a escopeta espalha os dela em
## `abertura` graus; com um projetil so, `abertura` e o quanto o tiro pode
## desviar); `espera` e o intervalo entre tiros; `automatica` e segurar para
## atirar (senao, um tiro por clique); `alcance` e ate onde o tiro vai e
## `estrondo` ate onde se ouve (so os fuzis sao automaticos: a CTT40 e a
## Fire Eagle sao carabinas semiautomaticas na vida real - a metralhadora da
## Taurus e a SMT40 -, e o Joao mandou seguir o real, 05/10/2026); `municao` e
## o calibre (Construcao.MUNICOES);
## `desenho` e o PNG em rua/arte/armas/ e, medidos nele em pixel (01/12/2026,
## com os desenhos novos): `mao` o meio do cabo, que fica na mao e e o pivo;
## `apoio` onde a outra mao segura (so as longas tem: e o que diz que a arma
## vai em duas maos); `boca` a boca do cano, de onde saem o clarao e a
## fumaca; `janela` por onde sai o estojo. `cano` e a distancia da mao a
## boca, e `coice` o quanto ela chuta no tiro (a mola, mais abaixo). `som` e o disparo em res://som/armas/ (20/10/2026, os sons do
## Drive: a CTT40 e a Fireagle, que nao tem som proprio, usam o `rifle_22`, e
## a M4 o da T4, o fuzil da Taurus), e `estojo` se ela cospe o estojo no tiro
## - o revolver e a de dois canos guardam o deles. **O som das duas escopetas
## e o `12_um_tiro`** (01/12/2026, Joao: "a doze 2 canos ta fazendo 3 sons de
## tiro quando deveria ser de 1 tiro so"): o `12.mp3` do Drive e uma gravacao
## de tres tiros seguidos (3,7 s), e cada disparo tocava os tres. O
## `12_um_tiro.wav` e o primeiro deles, recortado por design/ouvir_som.gd.
## **Numeros: proposta de 05/10/2026.** `alcance` e `estrondo` cairam
## pela metade em 20/10/2026, junto com o boneco e o zoom 2 da camera (decisao
## do Joao): na tela o tiro vai e se ouve ate onde ia antes.
const ARMAS := {
	"Revólver 38": {
		"classe": "curta", "dano": 25.0, "projeteis": 1, "abertura": 0.0,
		"espera": 0.6, "automatica": false, "alcance": 400.0, "estrondo": 850.0,
		"municao": ".38", "desenho": "revolver-38", "mao": Vector2(2.0, 6.0), "cano": 14.0, "coice": 3.0,
		"boca": Vector2(16.0, 2.0),
		"som": "Revolver", "estojo": false,
	},
	"Beretta 9mm": {
		"classe": "curta", "dano": 20.0, "projeteis": 1, "abertura": 0.0,
		"espera": 0.45, "automatica": false, "alcance": 450.0, "estrondo": 900.0,
		"municao": "9mm", "desenho": "beretta-9mm", "mao": Vector2(3.0, 6.0), "cano": 14.0, "coice": 3.0,
		"boca": Vector2(17.0, 2.0), "janela": Vector2(6.0, 2.0),
		"som": "Beretta", "estojo": true,
	},
	"Doze 2 canos": {
		"classe": "escopeta", "dano": 12.0, "projeteis": 6, "abertura": 16.0,
		"espera": 1.2, "automatica": false, "alcance": 225.0, "estrondo": 1100.0,
		"municao": "12", "desenho": "doze-2-canos", "mao": Vector2(10.0, 5.0), "cano": 29.0, "coice": 6.0,
		"apoio": Vector2(19.0, 5.0), "boca": Vector2(39.0, 2.0), "dobra": Vector2(13.0, 5.0),
		"som": "12_um_tiro", "estojo": false,
	},
	"Benelli semiauto": {
		"classe": "escopeta", "dano": 10.0, "projeteis": 6, "abertura": 14.0,
		"espera": 0.6, "automatica": false, "alcance": 225.0, "estrondo": 1100.0,
		"municao": "12", "desenho": "benelli-semiauto", "mao": Vector2(10.0, 5.0), "cano": 29.0, "coice": 5.0,
		"apoio": Vector2(19.0, 4.0), "boca": Vector2(39.0, 1.0), "janela": Vector2(16.0, 2.0),
		"som": "12_um_tiro", "estojo": true,
	},
	"CTT40": {
		"classe": "submetralhadora", "dano": 14.0, "projeteis": 1, "abertura": 4.0,
		"espera": 0.09, "automatica": false, "alcance": 375.0, "estrondo": 950.0,
		"municao": ".40", "desenho": "ctt40", "mao": Vector2(9.0, 6.0), "cano": 20.0, "coice": 2.0,
		"apoio": Vector2(20.0, 4.0), "boca": Vector2(29.0, 3.0), "janela": Vector2(13.0, 3.0),
		"som": "rifle_22", "estojo": true,
	},
	"Fireagle 9mm": {
		"classe": "submetralhadora", "dano": 12.0, "projeteis": 1, "abertura": 5.0,
		"espera": 0.07, "automatica": false, "alcance": 375.0, "estrondo": 950.0,
		"municao": "9mm", "desenho": "fireagle-9mm", "mao": Vector2(8.0, 6.0), "cano": 23.0, "coice": 2.0,
		"apoio": Vector2(20.0, 4.0), "boca": Vector2(31.0, 3.0), "janela": Vector2(13.0, 2.0),
		"som": "rifle_22", "estojo": true,
	},
	"Fall": {
		"classe": "fuzil", "dano": 45.0, "projeteis": 1, "abertura": 1.5,
		"espera": 0.3, "automatica": true, "alcance": 700.0, "estrondo": 1300.0,
		"municao": "7,62", "desenho": "fall", "mao": Vector2(12.0, 6.0), "cano": 33.0, "coice": 4.0,
		"apoio": Vector2(30.0, 4.0), "boca": Vector2(45.0, 3.0), "janela": Vector2(16.0, 2.0),
		"som": "Fall", "estojo": true,
	},
	"M4": {
		"classe": "fuzil", "dano": 30.0, "projeteis": 1, "abertura": 2.0,
		"espera": 0.11, "automatica": true, "alcance": 650.0, "estrondo": 1250.0,
		"municao": "5,56", "desenho": "m4", "mao": Vector2(11.0, 6.0), "cano": 30.0, "coice": 3.0,
		"apoio": Vector2(27.0, 4.0), "boca": Vector2(41.0, 3.0), "janela": Vector2(15.0, 2.0),
		"som": "T4", "estojo": true,
	},
}

## As oito, na ordem da lista do Joao. Ate 30/11/2026 era a ordem em que o `Q`
## passava por todas (auxilio de prototipo); o `Q` agora troca so entre as que
## ele tem (`proxima_arma`), e esta lista fica para as ferramentas.
const ORDEM := ["Revólver 38", "Beretta 9mm", "Doze 2 canos", "Benelli semiauto",
	"CTT40", "Fireagle 9mm", "Fall", "M4"]

const PASTA_DOS_DESENHOS := "res://rua/arte/armas/"

## Quanto tempo o cano fica aceso na tela depois do tiro, e quanto a fumaca
## leva para subir e sumir.
const CLARAO := 0.09
const FUMACA := 0.45

## Onde fica a mao que segura a arma quando ninguem diz (sem os bracos), em px
## a partir do centro do jogador (o pe esta em +20 e o alto do capuz em -52):
## a cintura. Em px do desenho: este no tem a escala do boneco (jogador.gd),
## entao no mundo tudo aqui e metade. No jogo quem poe a mao e o rua/bracos.gd,
## a cada quadro, em `mao_na_folha`.
const MAO := Vector2(0.0, -18.0)

## A postura baixa: quantos graus abaixo do horizonte o cano aponta. A longa
## inclina menos - atravessada na frente do corpo, a mao de apoio tem que
## alcancar o guarda-mao. Na tela a inclinacao vira "para baixo": olhando para
## a camera o cano desce reto, olhando para longe dela quase some (ver
## `direcao_baixa`), e por isso tambem tem um comprimento minimo.
const INCLINACAO_BAIXA := 40.0
const INCLINACAO_BAIXA_LONGA := 24.0
const MENOR_COMPRIMENTO := 0.4
## Quanto leva para erguer e para baixar (s). Erguer e rapido porque o
## primeiro tiro nao espera; baixar e o gesto de relaxar.
const SEGUNDOS_PARA_ERGUER := 0.09
const SEGUNDOS_PARA_BAIXAR := 0.28
## Com que pressa o angulo da arma alcanca o do mouse (por segundo): alto o
## bastante para a mira nao atrasar, baixo o bastante para a arma ter peso. A
## bala vai para o mouse de qualquer jeito (`_mira`); isto e so o desenho.
const PRESSA_DA_MIRA := 26.0
## Apontada para cima ou para baixo na tela, a arma encurta um pouco: e o
## cano vindo para a camera ou indo embora dela.
const ENCURTA := 0.82

## **A mola do coice.** No tiro a arma pula para tras pelo cano
## (RECUO_POR_COICE px por ponto de `coice` da ficha) e o cano sobe
## (SUBIDA_POR_COICE rad por ponto), na hora, e os dois voltam por uma mola
## amortecida (o amortecimento critico seria 2 x raiz de MOLA, uns 46: com 34
## ela passa um nada do ponto e assenta, em ~0,2 s). Na rajada o chute soma,
## ate TETO_DO_COICE vezes um tiro. **Numeros: proposta de 01/12/2026**; com o
## coice da ficha, a Beretta recua 4 px e sobe 8 graus, a Doze 8 px e 15.
const MOLA := 520.0
const AMORTECIMENTO := 34.0
const RECUO_POR_COICE := 1.3
const SUBIDA_POR_COICE := 0.045
const TETO_DO_COICE := 2.2
const PASSO_DA_MOLA := 1.0 / 120.0

## O gesto de trocar de arma e de receber a primeira: ela baixa
## DESCIDA_DA_TROCA px girando GIRO_DA_TROCA rad de cano para o chao e volta;
## no meio do caminho o desenho passa a ser o da arma nova.
const SEGUNDOS_DA_TROCA := 0.34
const GIRO_DA_TROCA := 1.2
const DESCIDA_DA_TROCA := 6.0

## **A Doze abre** (rodada 2, 01/12/2026). A de dois canos tem `dobra` na
## ficha: o pixel da dobradica, de onde os canos caem. Depois do segundo tiro
## de cada par ela **quebra** - os canos descem ANGULO_DA_QUEBRA em volta da
## dobradica, os dois cartuchos vazios saltam, e ela fecha de volta, tudo em
## SEGUNDOS_DA_QUEBRA, dentro da `espera` dela (1,2 s) - com o som de carregar
## (`armas/carregando_12`, o mesmo do `Q`), que e so para o jogador e nao
## chama zumbi. **Nao muda regra**: a espera entre tiros e a municao sao as de
## antes; e o gesto que faz a espera longa da Doze ter cara de recarga. As
## outras armas nao tem momento de recarga no jogo (as balas sao um numero
## so), entao nao ganharam gesto.
const SEGUNDOS_DA_QUEBRA := 0.95
const ANGULO_DA_QUEBRA := 0.8
const ESPERA_DA_QUEBRA := 0.16
const TIROS_POR_QUEBRA := 2

## A linha de mira e mais fraca com a arma baixa e firma quando ele ergue.
const COR_DA_MIRA := Color(0.85, 0.35, 0.3, 0.3)
const MIRA_BAIXA := 0.5
const COR_DO_CLARAO := Color(1.0, 0.92, 0.62, 0.85)
const COR_DO_MEIO_DO_CLARAO := Color(1.0, 1.0, 0.92, 0.95)
const COR_DA_FUMACA := Color(0.72, 0.72, 0.68, 0.4)

## Emitido a cada disparo, com a direcao do tiro. O jogador escuta para o
## boneco reagir (pose de tiro ou recuo).
signal atirou(direcao: Vector2)

## Emitido ao trocar de arma, com o nome da nova.
signal trocou(nome: String)

## A linha de mira e auxilio de prototipo; a conferencia de arte desliga so
## ela, para a figura sair limpa e com a arma.
var mostrar_a_mira := true

var _espera := 0.0
var _clarao := 0.0
var _fumaca := 0.0
## A boca do cano no ultimo tiro, onde a fumaca nasce.
var _boca := Vector2.ZERO
var _mira := Vector2.RIGHT
## Para onde ele olha (o jogador diz a cada quadro de fisica: `apontar`).
var _apontada := Vector2.DOWN
## A mao que segura a arma, neste espaco (rua/bracos.gd poe a cada quadro).
var mao_na_folha := MAO
## De que lado a arma esta: 1 apontando para a direita da tela, -1 para a
## esquerda, quando o sprite e espelhado (rua/bracos.gd poe, junto com a mao).
var lado := 1.0
## O jogador liga enquanto mira (rua/jogador.gd): a arma sobe e segue o mouse.
var erguer := false
## Para as ferramentas (fotos, conferidores): com um ponto do mundo aqui, a
## arma e o jogador miram nele em vez de no mouse.
var alvo_fixo := Vector2.INF
## Os bracos (rua/bracos.gd se apresenta ao montar): no tiro a arma pede a
## eles a mao de novo, para o clarao sair do cano ja erguido.
var bracos: Node

## Quanto ela esta erguida, de 0 (baixa) a 1.
var _erguida := 0.0
## O angulo da arma erguida: o do mouse, suavizado.
var _angulo_da_mira := 0.0
## A mola do coice: o quanto recuou (px) e subiu (rad), e as velocidades.
var _recuo := 0.0
var _vel_do_recuo := 0.0
var _subida := 0.0
var _vel_da_subida := 0.0
## O gesto de troca: quanto falta dele, e o desenho de antes, que ainda
## aparece na primeira metade.
var _troca := 0.0
var _textura: Texture2D
var _textura_de_antes: Texture2D
var _mao_de_antes := Vector2.ZERO
var _estava_na_mao := false
## A quebra da Doze: quanto falta do gesto, quantos tiros desde a ultima, se
## os cartuchos ja saltaram, e o pedaco dos canos (um segundo sprite, filho do
## desenho, que so aparece durante o gesto).
var _quebra := 0.0
var _tiros_no_cano := 0
var _cartuchos_fora := true
var _canos: Sprite2D

@onready var _desenho: Sprite2D = $Desenho

func _ready() -> void:
	_canos = Sprite2D.new()
	_canos.name = "Canos"
	_canos.centered = false
	_canos.region_enabled = true
	_canos.visible = false
	_desenho.add_child(_canos)
	trocar(Travessia.arma)
	_estava_na_mao = Travessia.armado and Travessia.na_mao == "arma"

func _process(delta: float) -> void:
	_espera = maxf(0.0, _espera - delta)
	_clarao = maxf(0.0, _clarao - delta)
	_fumaca = maxf(0.0, _fumaca - delta)

	var para_o_mouse := onde_mira() - global_position
	if para_o_mouse.length() > 1.0:
		_mira = para_o_mouse.normalized()

	# Desarmado (o dia 1 do tutorial, ate o Antonio dar a 9mm): nao ha arma na
	# mao para desenhar nem gatilho para apertar.
	# E so com a arma na mao (o scroll pode estar na pedra: rua/mao.gd).
	visible = Travessia.armado and Travessia.na_mao == "arma"
	# Chegou a mao agora (a 9mm do Antonio, a volta da pedra para a arma): vem
	# de baixo, na segunda metade do gesto da troca.
	if visible and not _estava_na_mao:
		_textura_de_antes = null
		_troca = SEGUNDOS_DA_TROCA / 2.0
	_estava_na_mao = visible
	_mexer(delta)
	queue_redraw()
	if not visible:
		return
	# Com a mochila aberta ele esta com as duas maos no saco, nao no gatilho;
	# com o mapa aberto, o clique e do mapa (01/12/2026: atirava por baixo dele).
	if TelaDaMochila.aberta or TelaDoMapa.aberto:
		return

	# Automatica atira enquanto o botao esta apertado; as outras, um tiro por
	# clique - a espera entre tiros vale para as duas.
	var quer_atirar: bool = Input.is_action_pressed("atirar") if ficha()["automatica"] \
		else Input.is_action_just_pressed("atirar")
	if quer_atirar and _espera <= 0.0 and Travessia.municao > 0:
		_atirar()
	elif Input.is_action_just_pressed("atirar") and Travessia.municao <= 0:
		# Sem bala o gatilho ainda faz barulho - so para voce, nao para a horda.
		Som.tocar("armas/click_arma_sem_municao", 1.0, 1)

## `Q` passa para a proxima arma **que ele tem** (`Travessia.armas`), na ordem
## em que ganhou. **Arma se ganha em missao** (30/11/2026): comeca so com a
## Beretta, e com uma arma so o `Q` nao faz nada. Ate entao passava pelas oito
## da ORDEM, auxilio de prototipo de quando nao se sabia como se conseguia
## arma no jogo.
func _unhandled_key_input(evento: InputEvent) -> void:
	var tecla := evento as InputEventKey
	if tecla == null or not tecla.pressed or tecla.echo or tecla.keycode != KEY_Q:
		return
	# Com as duas maos na melancia, o `Q` a larga e saca a arma (01/12/2026;
	# rua/jogador.gd, `largar_o_peso`).
	var dono := get_parent()
	if not TelaDaMochila.aberta and not TelaDoMapa.aberto and dono != null and dono.has_method("largar_o_peso") \
			and dono.largar_o_peso():
		return
	# Desarmado nao troca; e no tutorial a arma e a 9mm do Antonio, so ela.
	if TelaDaMochila.aberta or not Travessia.armado or Travessia.na_mao != "arma" or Travessia.no_tutorial():
		return
	var proxima := proxima_arma()
	if proxima == "":
		return
	# O gesto (01/12/2026): a que estava na mao baixa girando, e quem volta e
	# a nova - `_posar` troca o desenho no meio.
	_textura_de_antes = _textura
	_mao_de_antes = ficha()["mao"]
	trocar(proxima)
	_troca = SEGUNDOS_DA_TROCA
	# Aqui e nao no `trocar`: o _ready tambem troca, e a rua nao nasce
	# engatilhando.
	Som.tocar("armas/carregando_12" if ficha()["classe"] == "escopeta" \
		else "armas/engatilhando_pistola", 1.0, 1)

## A arma para a qual o `Q` troca: a seguinte a que esta na mao entre as que
## ele tem, ou "" se so tem uma (ou nenhuma que exista na ficha).
func proxima_arma() -> String:
	var tem: Array[String] = []
	for nome in Travessia.armas:
		if nome in ARMAS and not nome in tem:
			tem.append(nome)
	if tem.size() < 2:
		return ""
	return tem[(tem.find(Travessia.arma) + 1) % tem.size()]

## A ficha da arma na mao.
func ficha() -> Dictionary:
	return ARMAS[Travessia.arma]

## Poe `nome` na mao: muda o `Travessia.arma` e carrega o desenho. O pixel do
## cabo (`mao`) vai no pivo, que e em volta do que o sprite gira (`_posar`).
func trocar(nome: String) -> void:
	if not nome in ARMAS:
		push_error("arma: nao existe \"%s\"; fica a %s" % [nome, Travessia.ARMA_DE_COMECO])
		nome = Travessia.ARMA_DE_COMECO
	Travessia.arma = nome
	var f: Dictionary = ARMAS[nome]
	_textura = load(PASTA_DOS_DESENHOS + f["desenho"] + ".png") as Texture2D
	if _textura == null:
		push_error("arma: nao achei o desenho de %s em %s" % [nome, PASTA_DOS_DESENHOS])
	_desenho.centered = false
	_posar()
	queue_redraw()
	trocou.emit(nome)

## Para onde a arma mira: o mouse, ou o ponto das ferramentas (`alvo_fixo`).
func onde_mira() -> Vector2:
	return alvo_fixo if alvo_fixo != Vector2.INF else get_global_mouse_position()

## Quanto ela esta erguida, de 0 a 1, ja com a entrada e a saida macias.
func erguida() -> float:
	return smoothstep(0.0, 1.0, _erguida)

## O angulo em que a arma erguida aponta: o do mouse, suavizado.
func angulo_da_mira() -> float:
	return _angulo_da_mira

## A direcao do cano na tela com a arma baixa, olhando para `olhando`. E a
## conta de um vetor inclinado para o chao numa vista de cima em que a altura
## vira "para cima na tela": de lado o cano desce a inclinacao; de frente
## para a camera desce reto; de costas quase some atras da mao. O
## comprimento do vetor e o quanto do cano se ve.
static func direcao_baixa(olhando: Vector2, longa: bool) -> Vector2:
	var inclinacao := deg_to_rad(INCLINACAO_BAIXA_LONGA if longa else INCLINACAO_BAIXA)
	return Vector2(olhando.x * cos(inclinacao), olhando.y * cos(inclinacao) + sin(inclinacao))

## A postura anda: erguer e baixar, o angulo atras do mouse, a mola do coice
## e o gesto da troca - e o sprite vai para o lugar.
func _mexer(delta: float) -> void:
	var quer := 1.0 if erguer else 0.0
	_erguida = move_toward(_erguida, quer,
		delta / (SEGUNDOS_PARA_ERGUER if quer > _erguida else SEGUNDOS_PARA_BAIXAR))
	_angulo_da_mira = lerp_angle(_angulo_da_mira, _mira.angle(), 1.0 - exp(-PRESSA_DA_MIRA * delta))
	# A mola anda em passos curtos: num quadro comprido (um engasgo, a rua
	# abrindo) a conta de um passo so explode em vez de assentar - foi o que o
	# conferir_arma pegou, com o recuo em -60 px.
	var resta := minf(delta, 0.25)
	while resta > 0.0:
		var passo := minf(resta, PASSO_DA_MOLA)
		resta -= passo
		_vel_do_recuo += (-MOLA * _recuo - AMORTECIMENTO * _vel_do_recuo) * passo
		_recuo += _vel_do_recuo * passo
		_vel_da_subida += (-MOLA * _subida - AMORTECIMENTO * _vel_da_subida) * passo
		_subida += _vel_da_subida * passo
	_troca = maxf(0.0, _troca - delta)
	if _quebra > 0.0:
		_quebra = maxf(0.0, _quebra - delta)
		# Aberta: os dois cartuchos vazios saltam da culatra, uma vez.
		if not _cartuchos_fora and abertura_da_quebra() > 0.7:
			_cartuchos_fora = true
			_cuspir_os_cartuchos()
	_posar()

## Poe o sprite na mao, no angulo da postura. O pivo e o cabo; virada para a
## esquerda (`lado` -1) ela e espelhada no eixo y, para o cabo continuar para
## baixo. O coice a puxa de volta pelo cano e levanta a boca; o gesto da troca
## a baixa e gira.
func _posar() -> void:
	var f := ficha()
	var e := erguida()
	var baixa := direcao_baixa(_apontada, f.has("apoio"))
	var angulo := lerp_angle(baixa.angle(), _angulo_da_mira, e)
	var gesto := 0.0
	if _troca > 0.0:
		gesto = sin(PI * (1.0 - _troca / SEGUNDOS_DA_TROCA))
	angulo += lado * GIRO_DA_TROCA * gesto
	var cano := Vector2.from_angle(angulo)
	var comprimento := lerpf(clampf(baixa.length(), MENOR_COMPRIMENTO, 1.0), 1.0, e) \
		* lerpf(1.0, ENCURTA, absf(cano.y))
	# Na primeira metade do gesto ainda e a arma de antes.
	var de_antes := _troca > SEGUNDOS_DA_TROCA / 2.0 and _textura_de_antes != null
	_desenho.texture = _textura_de_antes if de_antes else _textura
	_desenho.offset = -(_mao_de_antes if de_antes else (f["mao"] as Vector2))
	_desenho.position = (mao_na_folha - cano * _recuo + Vector2(0.0, DESCIDA_DA_TROCA * gesto)).round()
	_desenho.rotation = angulo - lado * _subida
	_desenho.scale = Vector2(comprimento, lado)
	# A Doze aberta: o desenho fica so com a coronha (ate a dobradica) e os
	# canos sao o segundo sprite, girado em volta dela.
	var aberta := abertura_da_quebra()
	if aberta > 0.0 and f.has("dobra") and not de_antes and _textura != null:
		var dobra: Vector2 = f["dobra"]
		var tamanho := _textura.get_size()
		_desenho.region_enabled = true
		_desenho.region_rect = Rect2(0.0, 0.0, dobra.x, tamanho.y)
		_canos.texture = _textura
		_canos.region_rect = Rect2(dobra.x, 0.0, tamanho.x - dobra.x, tamanho.y)
		_canos.offset = Vector2(0.0, -dobra.y)
		_canos.position = dobra + _desenho.offset
		_canos.rotation = ANGULO_DA_QUEBRA * aberta
		_canos.visible = true
	else:
		_desenho.region_enabled = false
		_canos.visible = false

## Quanto a Doze esta aberta, de 0 a 1: espera o coice, abre depressa, fica
## aberta e fecha num tranco.
func abertura_da_quebra() -> float:
	if _quebra <= 0.0:
		return 0.0
	var t := SEGUNDOS_DA_QUEBRA - _quebra
	var dura := SEGUNDOS_DA_QUEBRA
	return smoothstep(ESPERA_DA_QUEBRA, ESPERA_DA_QUEBRA + 0.14, t) * (1.0 - smoothstep(dura - 0.2, dura - 0.04, t))

## Um pixel do desenho da arma (a boca, a janela, o apoio da ficha), neste
## espaco, com o sprite onde esta agora. Na Doze aberta, o que fica para la
## da dobradica gira com os canos - a mao de apoio vai junto.
func ponto_do_desenho(pixel: Vector2) -> Vector2:
	var f := ficha()
	var p := pixel
	var aberta := abertura_da_quebra()
	if aberta > 0.0 and f.has("dobra") and pixel.x > (f["dobra"] as Vector2).x:
		var dobra: Vector2 = f["dobra"]
		p = dobra + (pixel - dobra).rotated(ANGULO_DA_QUEBRA * aberta)
	return _desenho.transform * (p - (f["mao"] as Vector2) + Vector2(0.5, 0.5))

## A boca do cano, neste espaco.
func boca_do_cano() -> Vector2:
	return ponto_do_desenho(ficha()["boca"])

func _atirar() -> void:
	# A guarda mora aqui, e nao so no _process: a ferramenta de conferencia
	# chama isto direto, e sem a guarda a municao ia para negativo. Regra que
	# vive so em quem chama e regra que um chamador novo esquece.
	if Travessia.municao <= 0:
		return

	var f := ficha()
	_espera = f["espera"]
	_clarao = CLARAO
	Travessia.municao -= 1
	_fumaca = FUMACA

	var de := global_position
	# So o jogador sai da conta. Parede, movel e zumbi entram - e o primeiro
	# que aparecer e o que leva.
	var excluir: Array[RID] = []
	var jogador := get_parent() as CollisionObject2D
	if jogador != null:
		excluir.append(jogador.get_rid())
	# De pe, a bala passa por cima da cobertura baixa; agachado, ela para nela.
	var mascara := Camadas.TIRO
	if jogador != null and jogador.get("agachado"):
		mascara |= Camadas.COBERTURA_BAIXA

	# Cada projetil e um raio. A escopeta espalha os dela por igual dentro da
	# abertura; uma arma de um projetil com abertura desvia ao acaso.
	var quantos: int = f["projeteis"]
	var abertura := deg_to_rad(float(f["abertura"]))
	var soou_o_impacto := false
	for i in quantos:
		var desvio := 0.0
		if quantos > 1:
			desvio = -abertura / 2.0 + abertura * (float(i) + 0.5) / float(quantos)
		elif abertura > 0.0:
			desvio = randf_range(-abertura / 2.0, abertura / 2.0)
		var direcao := _mira.rotated(desvio)
		var consulta := PhysicsRayQueryParameters2D.create(de, de + direcao * float(f["alcance"]), mascara)
		consulta.exclude = excluir
		var batida := get_world_2d().direct_space_state.intersect_ray(consulta)
		if batida.is_empty():
			continue
		# Um impacto por tiro, e nao por projetil (21/10/2026): os seis chumbos
		# da escopeta caem quase no mesmo ponto, e seis impactos somados soavam
		# mais alto que o proprio tiro.
		if not soou_o_impacto:
			soou_o_impacto = true
			Som.tocar_em("armas/impacto_bala", batida["position"], 500.0, randf_range(0.9, 1.1))
		if (batida["collider"] as Node).is_in_group("zumbi"):
			(batida["collider"] as Node).levar_tiro(float(f["dano"]), direcao)

	# O estrondo sai de qualquer jeito, acertando ou nao. Errar o tiro e o pior
	# resultado possivel: gastou municao e chamou todo mundo. O tom varia um
	# pouco a cada tiro, para a rajada da M4 nao soar como o mesmo tiro colado.
	Som.tocar("armas/" + f["som"], randf_range(0.95, 1.05), 6)
	if f["estojo"]:
		get_tree().create_timer(0.25).timeout.connect(
			Som.tocar.bind("armas/estojo_caindo", randf_range(0.9, 1.1), 3))
	_o_estrondo_chama()
	atirou.emit(_mira)

	# O que se ve do tiro, depois de o jogador ter virado para ele (o `atirou`):
	# a arma ja erguida e apontada para onde a bala foi - atirar da cintura
	# sobe a arma na hora -, o chute da mola, e so entao a boca do cano, de onde
	# saem o clarao e a fumaca, e a janela, de onde sai o estojo.
	erguer = true
	_erguida = 1.0
	_angulo_da_mira = _mira.angle()
	_apontada = _mira
	var chute := float(f["coice"])
	_recuo = minf(maxf(_recuo, 0.0) + chute * RECUO_POR_COICE, chute * RECUO_POR_COICE * TETO_DO_COICE)
	_subida = minf(maxf(_subida, 0.0) + chute * SUBIDA_POR_COICE, chute * SUBIDA_POR_COICE * TETO_DO_COICE)
	_vel_do_recuo = 0.0
	_vel_da_subida = 0.0
	if bracos != null:
		bracos.posar()
	_posar()
	_boca = boca_do_cano()
	if f["estojo"]:
		_cuspir_o_estojo()
	# A de dois canos abre depois do segundo tiro de cada par.
	if f.has("dobra"):
		_tiros_no_cano += 1
		if _tiros_no_cano >= TIROS_POR_QUEBRA:
			_tiros_no_cano = 0
			_quebra = SEGUNDOS_DA_QUEBRA
			_cartuchos_fora = false
			get_tree().create_timer(ESPERA_DA_QUEBRA + 0.1).timeout.connect(
				Som.tocar.bind("armas/carregando_12", 1.0, 1))

## O estojo voa da janela da arma para o lado de fora dela e fica no chao um
## pouco. Vai para o mundo (o pai do jogador), nao fica na mao.
func _cuspir_o_estojo() -> void:
	var jogador := get_parent() as Node2D
	if jogador == null or jogador.get_parent() == null:
		return
	var lado_de_fora := Vector2(-_mira.y, _mira.x) if _mira.x >= 0.0 else Vector2(_mira.y, -_mira.x)
	var estojo := Estojo.new()
	jogador.get_parent().add_child(estojo)
	var janela := to_global(ponto_do_desenho(ficha().get("janela", ficha()["mao"])))
	estojo.montar(Vector2(janela.x, jogador.global_position.y + 4.0), jogador.global_position.y + 4.0 - janela.y,
		(lado_de_fora - _mira * 0.4).normalized())

## Os dois cartuchos vazios da Doze, quando ela abre: saltam da culatra para
## tras e para o lado, vermelhos, e ficam no chao um pouco como os estojos.
func _cuspir_os_cartuchos() -> void:
	var jogador := get_parent() as Node2D
	if jogador == null or jogador.get_parent() == null:
		return
	var culatra := to_global(_desenho.transform * ((ficha()["dobra"] as Vector2) - (ficha()["mao"] as Vector2)))
	var para_tras := -Vector2.from_angle(_desenho.rotation)
	for desvio in [-0.5, 0.5]:
		var cartucho := Estojo.new()
		cartucho.cor = Estojo.CARTUCHO
		cartucho.cor_escura = Estojo.CARTUCHO_ESCURO
		jogador.get_parent().add_child(cartucho)
		cartucho.montar(Vector2(culatra.x, jogador.global_position.y + 4.0),
			jogador.global_position.y + 4.0 - culatra.y, para_tras.rotated(desvio))

func _o_estrondo_chama() -> void:
	# A arma conhece o grupo "zumbi" de proposito: o trabalho dela e sobre
	# eles. O que ela NAO faz e saber onde eles estao - ela grita, e quem estiver
	# perto vem, pelo mesmo `foi_chamado` que um zumbi usa para chamar outro.
	var estrondo := float(ficha()["estrondo"])
	for zumbi in get_tree().get_nodes_in_group("zumbi"):
		if global_position.distance_to((zumbi as Node2D).global_position) > estrondo:
			continue
		zumbi.foi_chamado(global_position)

## O jogador diz para onde olha, a cada quadro de fisica. A arma baixa aponta
## para la (inclinada para o chao); a erguida, para o mouse. Quem poe o sprite
## no lugar e o `_posar`, a cada quadro.
func apontar(direcao: Vector2) -> void:
	if direcao.length_squared() < 0.0001:
		return
	_apontada = direcao.normalized()

## A linha de mira e o clarao do cano. A linha e **auxilio de prototipo**, como
## o cone de visao do zumbi: sem ver para onde a arma aponta nao da para
## entender por que o tiro pegou na parede. O clarao sai da boca do cano do
## sprite. O comprimento divide pela escala do no: o raio do tiro e em px de
## mundo, e a linha tem que parar onde ele para.
##
## O tiro (21/10/2026, Joao: "animacao do tiro e coisas assim"): o clarao e
## uma estrela na direcao do tiro, que encolhe; a fumaca sobe da boca do cano
## e some; o estojo voa (_cuspir_o_estojo); a arma recua na mao (a mola) e o
## corpo da o passo (rua/jogador.gd) - os bracos vao junto (rua/bracos.gd). O
## clarao cresce com o `coice` da ficha: o da Doze e uma vez e meia o da
## Beretta.
func _draw() -> void:
	if mostrar_a_mira and Travessia.municao > 0:
		var cor := COR_DA_MIRA
		cor.a *= lerpf(MIRA_BAIXA, 1.0, erguida())
		draw_line(Vector2.ZERO, _mira * float(ficha()["alcance"]) / scale.x, cor, 2.0)
	if _fumaca > 0.0:
		var subiu := 1.0 - _fumaca / FUMACA
		var fumaca := COR_DA_FUMACA
		fumaca.a *= 1.0 - subiu
		draw_circle(_boca + Vector2(0.0, -10.0 * subiu), 3.0 + 7.0 * subiu, fumaca)
	if _clarao > 0.0:
		var cano := Vector2.from_angle(_desenho.rotation)
		var boca := boca_do_cano() + cano * 2.0
		var forca := _clarao / CLARAO
		var tamanho := 0.8 + float(ficha()["coice"]) * 0.12
		for desvio in [-0.6, 0.0, 0.6]:
			var comprimento := (3.0 + 6.0 * forca) * (1.5 if desvio == 0.0 else 1.0) * tamanho
			draw_line(boca, boca + cano.rotated(desvio) * comprimento, COR_DO_CLARAO, 2.0)
		draw_circle(boca, (2.0 + 2.0 * forca) * tamanho, COR_DO_CLARAO)
		draw_circle(boca, 1.5 * tamanho, COR_DO_MEIO_DO_CLARAO)

## O estojo vazio no ar e no chao: um pixel de latao que gira, quica uma vez e
## some. A altura e de mentira (o desenho sobe, o no fica no chao), para ele
## entrar no Y-sort pelo lugar onde vai cair.
class Estojo extends Node2D:
	const GRAVIDADE := 420.0
	const NO_CHAO := 1.6
	const SUMINDO := 0.5
	const LATAO := Color("c9a03a")
	const LATAO_ESCURO := Color("7a5a1e")
	const CARTUCHO := Color("c0463c")
	const CARTUCHO_ESCURO := Color("7a2a22")
	var cor := LATAO
	var cor_escura := LATAO_ESCURO
	var _velocidade := Vector2.ZERO
	var _altura := 0.0
	var _subida := 60.0
	var _giro := 0.0
	var _angulo := 0.0
	var _tempo := 0.0

	func montar(no_chao: Vector2, altura: float, para: Vector2) -> void:
		global_position = no_chao
		_altura = altura
		_velocidade = para * randf_range(28.0, 42.0)
		_giro = randf_range(-22.0, 22.0)

	func _process(delta: float) -> void:
		_tempo += delta
		if _altura > 0.0 or _subida > 0.0:
			_subida -= GRAVIDADE * delta
			_altura += _subida * delta
			position += _velocidade * delta
			_angulo += _giro * delta
			if _altura <= 0.0:
				_altura = 0.0
				# Quica uma vez, e baixo; no segundo toque fica.
				_subida = -_subida * 0.3 if _subida < -50.0 else 0.0
				_velocidade *= 0.4
				_giro *= 0.4
		if _tempo > NO_CHAO:
			modulate.a = maxf(0.0, 1.0 - (_tempo - NO_CHAO) / SUMINDO)
		if _tempo > NO_CHAO + SUMINDO:
			queue_free()
		queue_redraw()

	func _draw() -> void:
		draw_set_transform(Vector2(0.0, -_altura), _angulo)
		draw_rect(Rect2(-1.5, -0.5, 3.0, 1.0), cor_escura)
		draw_rect(Rect2(-1.0, -0.5, 1.5, 1.0), cor)
