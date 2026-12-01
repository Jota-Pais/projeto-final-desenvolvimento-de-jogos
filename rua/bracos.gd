extends Node2D
## Os bracos e as maos que seguram o que esta na mao (21/10/2026, Joao: "faz as
## animacoes de segurando e usando cada arma, animacao do tiro e coisas
## assim"; questionario: "Por codigo agora").
##
## O boneco do PixelLab tem os bracos caidos do lado do corpo em toda a folha.
## Onde a mao esta em cada quadro vem de rua/arte/jogador/maos.json
## (design/achar_as_maos.js); no quadro em que ela some atras do corpo, vale a
## da rotacao parada.
##
## ## A arma (refeito em 01/12/2026)
##
## O Joao, jogando: "a arma so ta grudada na mao dele sem nenhuma fisica ou
## logica". Ate aqui a arma ia sempre na mao desenhada, no quadril, e um
## punho por cima era tudo. Agora este no acha, a cada quadro, **onde a mao
## que segura a arma esta** e desenha **os bracos ate a empunhadura**; a
## postura e o angulo sao da arma (rua/arma.gd):
##
##  - **a mao da arma e a de ca**, a do lado para onde ele olha na tela (`_lado`):
##    olhando para a direita, a direita dele; para a esquerda, a esquerda - e
##    o que os jogos de tiro vistos de cima fazem, e a arma espelha junto;
##  - **baixa**, a curta fica na mao que o desenho ja tem (o braco e o do
##    desenho, e balanca com o passo); a longa vai atravessada na frente do
##    corpo, nas duas maos;
##  - **erguida**, a mao sai do ombro na direcao da mira: braco quase
##    esticado na curta (ALCANCE_CURTA), a coronha no ombro na longa
##    (ALCANCE_LONGA) com a outra mao no guarda-mao (`apoio` da ficha);
##  - o braco e desenhado em dois ossos, do ombro ao cotovelo e dele a mao, com
##    o cotovelo para baixo, **ate onde o sprite da arma esta de verdade** -
##    entao ele acompanha o coice e o gesto da troca sem conta a parte;
##  - a mao desenhada do boneco que ficou sem funcao some debaixo de um remendo
##    da cor da manga, senao sao tres ou quatro maos na tela (o defeito que o
##    Joao achou no morto do zumbi: "ficando com 3 bracos").
##
## As mangas vao por baixo da arma e os punhos por cima (os nos `Mangas` e
## `Punhos`, filhos dela); olhando para longe da camera a arma inteira passa
## para tras do corpo (rua/jogador.gd), e os bracos vao junto.
##
## ## O arremesso
##
## A pedra e a garrafa ficam na mao. Mirando o arremesso, a mao sobe para tras
## do ombro com ela (a mao desenhada some debaixo da manga), puxando mais
## conforme a carga cresce (rua/mao.gd, `carga`), e, ao soltar, passa para a
## frente de braco esticado e volta. Desde a rodada 2 (01/12/2026) e o mesmo
## braco de dois ossos da arma, com cotovelo, e nao mais um risco fino.
##
## Filho do boneco: herda a escala, o agachar e o passo do recuo do tiro, e
## desenha logo depois dele. Coordenadas em px do desenho, como as do boneco.

const MAOS := "res://rua/arte/jogador/maos.json"

## As cores, tiradas da folha do jogador: o contorno, a manga do casaco (e a
## luz dela) e a pele da mao.
const CONTORNO := Color("050403")
const MANGA := Color("27323f")
const MANGA_CLARA := Color("384757")
const PELE := Color("d09781")
const PELE_CLARA := Color("e6b9a1")
const PEDRA := Color("8a8478")
const PEDRA_CLARA := Color("b3ada0")
const GARRAFA := Color("3f6b3a")
const GARRAFA_CLARA := Color("6f9a5f")

## O meio do peito e a altura do ombro, em px do desenho a partir da origem do
## boneco (o pe esta em +20, o alto do capuz em -52).
const PEITO := Vector2(0.0, -14.0)
const OMBRO := Vector2(0.0, -26.0)
## Meia largura dos ombros de frente, e quanto o ombro de ca desce (e o de la
## sobe) quando ele esta de lado.
const MEIO_OMBRO := 11.0
const OMBRO_DE_CA := 3.0
## O braco: do ombro ao cotovelo e do cotovelo a mao.
const BRACO := 12.0
const ANTEBRACO := 12.0
## Erguida, ate onde a mao vai a partir do ombro, na direcao da mira: a curta
## de braco quase esticado; a longa de coronha no ombro. A profundidade (o y)
## se achata, que a vista e de cima, e a mao fica um pouco abaixo do ombro
## para a arma nao tapar o rosto.
const ALCANCE_CURTA := 15.0
const ALCANCE_LONGA := 7.0
const ACHATAMENTO := 0.6
const ABAIXO_DO_OMBRO := 5.0
## Mirando para a camera a mao avanca menos ainda na tela (o braco vem na
## direcao de quem olha) e vai para o meio do peito, que e onde se segura uma
## arma apontada para a frente; mirando para longe ela fica no ombro, senao a
## arma some atras da cabeca.
const ACHATAMENTO_DE_FRENTE := 0.35
const PARA_O_MEIO := 0.6
const LONGA_DE_FRENTE := 7.0
## **Mirando para longe da camera** (rodada 2, 01/12/2026). Reto para o norte
## a mao ficava em cima do ombro, atras do capuz (o capuz tem 12 px de meia
## largura, o ombro fica a 11), e a arma, que nessa hora e desenhada atras do
## corpo, sumia inteira - justo na direcao em que mais se atira num mapa visto
## de cima. Agora, quanto mais para o norte a mira, mais a mao sai **para o
## lado do capuz** (AO_LADO_DO_CAPUZ, a x do meio) e sobe para a altura da
## orelha (ALTURA_DE_COSTAS, a partir do ombro): o cano passa ao lado da
## cabeca, a mao aparece, e o corpo so tapa o braco e a coronha.
const AO_LADO_DO_CAPUZ := 19.0
const AO_LADO_DO_CAPUZ_LONGA := 17.0
const ALTURA_DE_COSTAS := -6.0
const ALTURA_DE_COSTAS_LONGA := -5.0
## **A troca de mao** (rodada 2). A arma fica na mao do lado para onde aponta;
## mirando perto da vertical, qualquer tremida do mouse trocava a arma de mao,
## de um quadro para o outro. Agora a mira tem que passar TROCA_DE_LADO para o
## outro lado (uns 15 graus) para a arma trocar, e a troca leva
## SEGUNDOS_DA_TROCA_DE_MAO: a mao atravessa por tras da cabeca (ou pela
## frente do peito) e o desenho espelha no meio do caminho.
const TROCA_DE_LADO := 0.26
const SEGUNDOS_DA_TROCA_DE_MAO := 0.14
## Baixa, a arma longa: a mao do cabo na altura da barriga, puxada para o lado
## da arma.
const BAIXA_LONGA := Vector2(0.0, -9.0)
## Quanto do balanco da mao desenhada (o passo) passa para a arma erguida e
## para a longa baixa.
const BALANCO_ERGUIDA := 0.15
const BALANCO_LONGA := 0.4
## Agachado, os ombros descem isto e vao isto para a frente (ele se dobra).
## Eram 9 px ate a rodada 2: medido na folha, o capuz agachado vai de -35 a
## -11 (de pe, de -52 a -28), 17 px mais baixo - com 9 a pistola erguida de
## lado ficava em cima da boca dele.
const OMBRO_AGACHADO := 17.0
const INCLINA_AGACHADO := 4.0
## A partir de quanto erguida o braco da curta passa a ser desenhado (antes,
## vale o braco do desenho).
const MOSTRA_O_BRACO := 0.12
## Quanto a mao leva para passar para a frente ao soltar o arremesso.
const BALANCO := 0.24
## O arremesso armado (rodada 2, 01/12/2026): a mao sobe para tras do ombro no
## primeiro terco da carga (SOBE_ATE) e dali em diante so puxa mais um pouco
## para tras (PUXA_MAIS px no fim da carga), tremendo de leve com a carga
## cheia - e o botao segurado que se ve no braco.
const SOBE_ATE := 0.3
const PUXA_MAIS := 4.0

static var _tabela := {}

var _jogador: Node2D
var _boneco: AnimatedSprite2D
var _arma: Node2D
var _desenho: Sprite2D
var _mao: Node2D
var _mangas: Node2D
var _punhos: Node2D
var _celula := Vector2(116.0, 116.0)
## As maos do quadro de agora (ver _ler_as_maos) e as da rotacao parada da
## mesma direcao, refeitas a cada quadro.
var _maos: Array[Vector2] = []
var _maos_paradas: Array[Vector2] = []
var _desenhadas := true
## O lado da arma (ver o cabecalho), os dois ombros e a mao dela, neste
## espaco: o `posar` acha, o desenho usa. `_lado` e para onde a arma vai
## (1 ou -1) e `_lado_suave` onde ela esta no caminho da troca de mao.
var _lado := 1.0
var _lado_suave := 1.0
var _ombro_da_arma := OMBRO
var _ombro_do_apoio := OMBRO
var _agachou := 0.0
var _tempo := 0.0
## Contagem regressiva do balanco do arremesso, e de onde a mao saiu.
var _balanco := 0.0
var _saiu_de := Vector2.ZERO

## Chamado pelo jogador (rua/jogador.gd), que cria este no dentro do boneco.
func montar(jogador: Node2D, boneco: AnimatedSprite2D, arma: Node2D, mao: Node2D) -> void:
	_jogador = jogador
	_boneco = boneco
	_arma = arma
	_desenho = arma.get_node("Desenho") as Sprite2D
	_mao = mao
	_mao.arremessou.connect(_ao_arremessar)
	# As mangas por baixo do sprite da arma, os punhos por cima.
	_mangas = Node2D.new()
	_mangas.name = "Mangas"
	_arma.add_child(_mangas)
	_arma.move_child(_mangas, 0)
	_mangas.draw.connect(_desenhar_as_mangas)
	_punhos = Node2D.new()
	_punhos.name = "Punhos"
	_arma.add_child(_punhos)
	_punhos.draw.connect(_desenhar_os_punhos)
	_arma.bracos = self
	if _tabela.is_empty() and FileAccess.file_exists(MAOS):
		var lido = JSON.parse_string(FileAccess.get_file_as_string(MAOS))
		if lido is Dictionary:
			_tabela = lido
	if _tabela.has("celula"):
		_celula = Vector2(float(_tabela["celula"][0]), float(_tabela["celula"][1]))

func _process(delta: float) -> void:
	_balanco = maxf(0.0, _balanco - delta)
	_tempo += delta
	if _boneco == null:
		return
	_agachou = move_toward(_agachou, OMBRO_AGACHADO if _jogador.get("agachado") else 0.0, 60.0 * delta)
	_lado_suave = move_toward(_lado_suave, _lado, 2.0 * delta / SEGUNDOS_DA_TROCA_DE_MAO)
	posar()
	queue_redraw()
	_mangas.queue_redraw()
	_punhos.queue_redraw()

func _ao_arremessar(_qual: String, _onde: Vector2) -> void:
	_balanco = BALANCO
	var olhando: Vector2 = _jogador.para_onde_olha()
	_saiu_de = _atras_do_ombro(olhando) - Vector2(olhando.x, olhando.y * 0.5) * PUXA_MAIS

func _com_a_arma() -> bool:
	return Travessia.armado and Travessia.na_mao == "arma" and _arma.visible

## As maos do quadro que o boneco mostra agora, em px do desenho, e se elas
## estao desenhadas na folha ou e a da rotacao parada (atras do corpo). E as
## da rotacao parada da mesma direcao, para medir o balanco do passo.
func _ler_as_maos() -> void:
	var tabela: Dictionary = _tabela.get("maos", {})
	var nome := String(_boneco.animation)
	var quadros: Array = tabela.get(nome, [])
	var lista: Array = quadros[_boneco.frame] if _boneco.frame < quadros.size() else []
	var parado: Array = tabela.get("parado_" + nome.substr(nome.rfind("_") + 1), [[]])
	_desenhadas = not lista.is_empty()
	if lista.is_empty():
		lista = parado[0]
	_maos = _na_folha(lista)
	_maos_paradas = _na_folha(parado[0])

func _na_folha(lista: Array) -> Array[Vector2]:
	var maos: Array[Vector2] = []
	for m in lista:
		var p := Vector2(float(m[0]), float(m[1])) - _celula / 2.0 + _boneco.offset
		if _boneco.flip_h:
			p.x = -p.x
		maos.append(p)
	return maos

## Entre `maos`, a do lado `lado` (1 a direita, -1 a esquerda) de quem olha
## para `olhando` (y para baixo: a direita de quem olha para o sul fica a
## esquerda da tela). De lado so uma mao aparece, e e ela.
func _mao_do_lado(maos: Array[Vector2], olhando: Vector2, lado: float) -> Vector2:
	var para_la := olhando.rotated(PI / 2.0) * lado
	var melhor := maos[0]
	for m in maos:
		if (m - PEITO).dot(para_la) > (melhor - PEITO).dot(para_la):
			melhor = m
	return melhor

func _mao_direita(olhando: Vector2) -> Vector2:
	return _mao_do_lado(_maos, olhando, 1.0)

## O ombro do lado `lado` de quem olha para `olhando`: de frente e de costas
## os dois aparecem, um de cada lado; de lado, o de ca fica um pouco abaixo e
## o de la um pouco acima.
func _ombro(olhando: Vector2, lado: float) -> Vector2:
	return OMBRO + Vector2(-lado * olhando.y * MEIO_OMBRO, lado * olhando.x * OMBRO_DE_CA + _agachou) 		+ Vector2(olhando.x * INCLINA_AGACHADO * _agachou / OMBRO_AGACHADO, 0.0)

# --- a arma ---------------------------------------------------------------------

## Acha a mao da arma deste quadro e a entrega a arma (`mao_na_folha`), com o
## lado. A arma chama de novo no instante do tiro, ja erguida.
func posar() -> void:
	if _boneco == null:
		return
	_ler_as_maos()
	if _maos.is_empty() or not _com_a_arma():
		return
	var olhando: Vector2 = _jogador.para_onde_olha()
	# Perto da vertical nao ha lado: fica o de antes, ate a mira passar com
	# folga para o outro (TROCA_DE_LADO).
	if olhando.x * _lado < -TROCA_DE_LADO:
		_lado = -_lado
	var lado := _lado_suave
	# O desenho espelha no meio do caminho da troca de mao.
	_arma.lado = signf(lado) if absf(lado) > 0.001 else _lado
	var longa: bool = _arma.ficha().has("apoio")
	var e: float = _arma.erguida()
	var mira := Vector2.from_angle(_arma.angulo_da_mira())
	_ombro_da_arma = _ombro(olhando, lado)
	_ombro_do_apoio = _ombro(olhando, -lado)
	var peso_do_lado := (lado + 1.0) / 2.0
	var da_folha := _mao_do_lado(_maos, olhando, -1.0).lerp(_mao_do_lado(_maos, olhando, 1.0), peso_do_lado)
	var passo := Vector2.ZERO
	if not _maos_paradas.is_empty():
		passo = da_folha - _mao_do_lado(_maos_paradas, olhando, -1.0).lerp(_mao_do_lado(_maos_paradas, olhando, 1.0), peso_do_lado)
	var baixa := da_folha
	if longa:
		baixa = BAIXA_LONGA + Vector2((_ombro_da_arma.x - OMBRO.x) * 0.5, _agachou * 0.6) \
			+ Vector2(olhando.x * 3.0, olhando.y * 1.5) + passo * BALANCO_LONGA
	var fundo := ACHATAMENTO if mira.y < 0.0 else ACHATAMENTO_DE_FRENTE
	var alta := _ombro_da_arma + Vector2(mira.x, mira.y * fundo) * (ALCANCE_LONGA if longa else ALCANCE_CURTA) \
		+ Vector2(0.0, ABAIXO_DO_OMBRO)
	if mira.y > 0.0:
		alta.x = lerpf(alta.x, OMBRO.x, PARA_O_MEIO * mira.y * mira.y)
		# A coronha da longa fica para cima da mao: sem descer, ela tapa o rosto.
		if longa:
			alta.y += LONGA_DE_FRENTE * mira.y
	else:
		# De costas para a camera: a mao sai para o lado do capuz (ver
		# AO_LADO_DO_CAPUZ), senao a arma some atras da cabeca.
		var longe := mira.y * mira.y
		alta.x = lerpf(alta.x, lado * (AO_LADO_DO_CAPUZ_LONGA if longa else AO_LADO_DO_CAPUZ), longe)
		alta.y = lerpf(alta.y, OMBRO.y + _agachou + (ALTURA_DE_COSTAS_LONGA if longa else ALTURA_DE_COSTAS), longe)
	# Erguida ela ainda vive: respira parada e acompanha um pouco o passo.
	alta += Vector2(0.0, sin(_tempo * 2.4) * 0.6) + passo * BALANCO_ERGUIDA
	_arma.mao_na_folha = _para_a_arma() * baixa.lerp(alta, e)

## Deste espaco para o da arma (os dois tem a escala do boneco; este anda com
## o passo do recuo e com o agachar de codigo).
func _para_a_arma() -> Transform2D:
	return _arma.get_global_transform().affine_inverse() * get_global_transform()

## As mangas, por baixo da arma: o braco da arma e, na longa, o do apoio.
func _desenhar_as_mangas() -> void:
	if _boneco == null or _maos.is_empty() or not _com_a_arma():
		return
	var ficha: Dictionary = _arma.ficha()
	var para_ca := _para_a_arma()
	if ficha.has("apoio"):
		_braco(_mangas, para_ca * _ombro_do_apoio, _arma.ponto_do_desenho(ficha["apoio"]))
		_braco(_mangas, para_ca * _ombro_da_arma, _arma.ponto_do_desenho(ficha["mao"]))
	elif _arma.erguida() > MOSTRA_O_BRACO:
		_braco(_mangas, para_ca * _ombro_da_arma, _arma.ponto_do_desenho(ficha["mao"]))

## Os punhos, por cima da arma: no cabo e, na longa, no guarda-mao.
func _desenhar_os_punhos() -> void:
	if _boneco == null or _maos.is_empty() or not _com_a_arma():
		return
	var ficha: Dictionary = _arma.ficha()
	if ficha.has("apoio"):
		_punho(_punhos, _arma.ponto_do_desenho(ficha["apoio"]))
	_punho(_punhos, _arma.ponto_do_desenho(ficha["mao"]))

## Um braco em dois ossos, do ombro ate a mao, com o cotovelo para baixo. Se a
## mao esta alem do alcance, o antebraco estica ate ela: mao solta da arma e
## pior que braco comprido.
func _braco(no: CanvasItem, ombro: Vector2, mao: Vector2) -> void:
	var ate := mao - ombro
	var distancia := minf(ate.length(), BRACO + ANTEBRACO - 0.5)
	var direcao := ate.normalized() if ate.length() > 0.01 else Vector2.DOWN
	var dobra := sqrt(maxf(0.0, BRACO * BRACO - distancia * distancia * 0.25))
	var normal := Vector2(-direcao.y, direcao.x)
	if normal.y < 0.0:
		normal = -normal
	# Com o braco apontado para a camera ou para longe dela, o cotovelo desce
	# em vez de sair de lado (de lado ele vira uma asa na altura do ombro).
	normal = normal.lerp(Vector2.DOWN, absf(direcao.y)).normalized()
	var cotovelo := ombro + direcao * (distancia * 0.5) + normal * dobra
	var pontos: Array[Vector2] = []
	for osso in [[ombro, cotovelo], [cotovelo, mao]]:
		var a: Vector2 = osso[0]
		var b: Vector2 = osso[1]
		var passos := maxi(1, int(ceil(a.distance_to(b))))
		for k in passos + 1:
			pontos.append(a.lerp(b, float(k) / passos).round())
	for p in pontos:
		no.draw_rect(Rect2(p - Vector2(2.0, 2.0), Vector2(5.0, 5.0)), CONTORNO)
	for p in pontos:
		no.draw_rect(Rect2(p - Vector2(1.0, 1.0), Vector2(3.0, 3.0)), MANGA)
	for p in pontos:
		no.draw_rect(Rect2(p - Vector2(1.0, 1.0), Vector2(2.0, 1.0)), MANGA_CLARA)

# --- o arremesso ---------------------------------------------------------------

func _ombro_direito(olhando: Vector2) -> Vector2:
	var direita := olhando.rotated(PI / 2.0)
	return Vector2(0.0, -24.0) + Vector2(direita.x * 8.0, direita.y * 4.0)

## A mao erguida para jogar: para fora do ombro, acima e para tras - de
## frente, ao lado do capuz (em cima dele, escuro no escuro, nao se ve). Mais
## alta e mais para tras desde a rodada 2 (eram 6 px para cima e 7 para
## tras): de lado ela ficava colada na nuca, sem se ler.
func _atras_do_ombro(olhando: Vector2) -> Vector2:
	var direita := olhando.rotated(PI / 2.0)
	return Vector2(0.0, -24.0) + Vector2(direita.x * 15.0, direita.y * 6.0) - Vector2(olhando.x * 10.0, olhando.y * 5.0) + Vector2(0.0, -10.0)

## A mao no arremesso armado, com `carga` de 0 a 1 (ver SOBE_ATE).
func _armado(mao_da_folha: Vector2, olhando: Vector2, carga: float) -> Vector2:
	var atras := _atras_do_ombro(olhando)
	var onde := mao_da_folha.lerp(atras, smoothstep(0.0, SOBE_ATE, carga))
	onde -= Vector2(olhando.x, olhando.y * 0.5) * PUXA_MAIS * carga
	if carga >= 1.0:
		onde += Vector2(0.0, sin(_tempo * 38.0) * 0.6)
	return onde

func _draw() -> void:
	if _boneco == null or _maos.is_empty():
		return
	var olhando: Vector2 = _jogador.para_onde_olha()
	if _com_a_arma():
		_esconder_as_maos_da_folha(olhando)
		return
	var qual := Travessia.na_mao if Travessia.na_mao in Travessia.ARREMESSAVEIS else ""
	var mao := _mao_direita(olhando)
	var ombro := _ombro_direito(olhando)
	if _balanco > 0.0:
		# Soltou: a mao chicoteia de tras do ombro para a frente, de braco
		# esticado, no primeiro terco, e volta para baixo devagar.
		var frente := ombro + Vector2(olhando.x * 20.0, olhando.y * 9.0 + 3.0)
		var s := 1.0 - _balanco / BALANCO
		var onde := _saiu_de.lerp(frente, ease(s / 0.35, 0.5)) if s < 0.35 \
			else frente.lerp(mao, smoothstep(0.0, 1.0, (s - 0.35) / 0.65))
		_braco_erguido(mao, ombro, onde)
		return
	if qual == "":
		return
	if _mao.mirando():
		var carga: float = _mao.carga()
		var atras := _armado(mao, olhando, carga)
		_braco_erguido(mao, ombro, atras)
		# A coisa por cima do punho, e nao debaixo dele: e ela que diz o que
		# vai ser jogado.
		_coisa(qual, atras + Vector2(0.0, -4.0))
		return
	# Parado com ela na mao.
	_coisa(qual, mao + Vector2(0.0, 1.0))

## Com a arma na mao, as maos desenhadas do boneco que estao segurando a arma
## em outro lugar somem debaixo de um remendo da cor da manga: a da arma,
## quando o braco dela ja e o desenhado aqui; e, na longa, as duas.
func _esconder_as_maos_da_folha(olhando: Vector2) -> void:
	if not _desenhadas:
		return
	var longa: bool = _arma.ficha().has("apoio")
	if not longa and _arma.erguida() <= MOSTRA_O_BRACO:
		return
	var lado := signf(_lado_suave) if absf(_lado_suave) > 0.001 else _lado
	_remendo(_mao_do_lado(_maos, olhando, lado))
	if longa and _maos.size() > 1:
		_remendo(_mao_do_lado(_maos, olhando, -lado))

func _remendo(mao_da_folha: Vector2) -> void:
	var c := mao_da_folha.round()
	draw_rect(Rect2(c - Vector2(2.0, 2.0), Vector2(5.0, 5.0)), MANGA)

# --- o desenho -------------------------------------------------------------------

## A mao fora do lugar: a mao desenhada some debaixo da manga, e um braco curto
## vai do ombro ate `onde`, com o punho na ponta.
func _braco_erguido(mao_da_folha: Vector2, ombro: Vector2, onde: Vector2) -> void:
	if _desenhadas:
		var c := mao_da_folha.round()
		draw_rect(Rect2(c - Vector2(2.0, 2.0), Vector2(5.0, 4.0)), MANGA)
	_braco(self, ombro, onde)
	_punho(self, onde)

func _punho(no: CanvasItem, p: Vector2) -> void:
	var c := p.round()
	no.draw_rect(Rect2(c - Vector2(2.0, 2.0), Vector2(5.0, 5.0)), CONTORNO)
	no.draw_rect(Rect2(c - Vector2(1.0, 1.0), Vector2(3.0, 3.0)), PELE)
	no.draw_rect(Rect2(c - Vector2(1.0, 1.0), Vector2(2.0, 1.0)), PELE_CLARA)

## A pedra ou a garrafa na mao, em `p`.
func _coisa(qual: String, p: Vector2) -> void:
	var c := p.round()
	if qual == "pedra":
		draw_rect(Rect2(c + Vector2(-2.0, -1.0), Vector2(5.0, 4.0)), CONTORNO)
		draw_rect(Rect2(c + Vector2(-1.0, 0.0), Vector2(3.0, 2.0)), PEDRA)
		draw_rect(Rect2(c + Vector2(-1.0, 0.0), Vector2(1.0, 1.0)), PEDRA_CLARA)
	elif qual == "garrafa":
		draw_rect(Rect2(c + Vector2(-2.0, -5.0), Vector2(4.0, 9.0)), CONTORNO)
		draw_rect(Rect2(c + Vector2(-1.0, -1.0), Vector2(2.0, 4.0)), GARRAFA)
		draw_rect(Rect2(c + Vector2(-1.0, -1.0), Vector2(1.0, 3.0)), GARRAFA_CLARA)
		draw_rect(Rect2(c + Vector2(-1.0, -4.0), Vector2(1.0, 3.0)), GARRAFA)
