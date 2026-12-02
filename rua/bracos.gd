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
##  - a mao desenhada do boneco que ficou sem funcao some, senao sao tres ou
##    quatro maos na tela (o defeito que o Joao achou no morto do zumbi:
##    "ficando com 3 bracos"). Como some esta em "Mirando, as duas maos na
##    arma", abaixo.
##
## As mangas vao por baixo da arma e os punhos por cima (os nos `Mangas` e
## `Punhos`, filhos dela); olhando para longe da camera a arma inteira passa
## para tras do corpo (rua/jogador.gd), e os bracos vao junto.
##
## ## O arremesso
##
## A pedra e a garrafa ficam na mao. Mirando o arremesso, a mao sobe para tras
## do ombro com ela, puxando mais conforme a carga cresce (rua/mao.gd,
## `carga`), e, ao soltar, passa para a frente de braco esticado e volta.
## Desde a rodada 2 (01/12/2026) e o mesmo braco de dois ossos da arma, com
## cotovelo, e nao mais um risco fino. Que braco joga, e o que acontece com o
## do desenho, esta em "O fim dos tres bracos", abaixo.
##
## ## O fim dos tres bracos (01/12/2026)
##
## O Joao, jogando: "a animacao do personagem jogando pedra e garrafa ta
## deixando ele com 3 bracos". O braco erguido era desenhado aqui e o do
## desenho continuava caido do lado do corpo - o remendo so cobria a mao.
## Pintar por cima nao apaga silhueta. Sao duas saidas, conforme a vista:
##
##  - **de frente e de costas** os dois bracos do desenho ficam fora do tronco.
##    O que o codigo ergue **some do desenho**: um shader no boneco apaga os
##    pixels dele, lidos de uma mascara (rua/arte/jogador/bracos.png, feita por
##    design/apagar_bracos.js, que acha o braco em cada quadro). Vale para o
##    arremesso e para a arma (a curta erguida apaga o braco dela; a longa, os
##    dois, que as duas maos estao nela);
##  - **de lado e na diagonal** o braco do desenho fica por cima do tronco, e
##    apagar abriria um buraco. Ai **quem joga e o braco de tras**, o que o
##    corpo esconde: ele e desenhado atras do boneco (o no `BracoDeTras`) e so
##    aparece onde passa da silhueta - atras da cabeca de lado, ao lado do
##    capuz na diagonal. O desenho nao e tocado: o braco de ca fica caido, como
##    o de qualquer um que joga com o outro.
##
## ## Mirando, as duas maos na arma (02/12/2026)
##
## O Joao, jogando: "mirar tambem ta deixando ele com 3 bracos, e ele ta
## segurando a arma com uma mao so". Duas mudancas:
##
##  - **a arma curta erguida e empunhada com as duas maos**: o segundo braco
##    sai do outro ombro e a mao de apoio fecha por baixo da mao da arma. Entao,
##    de frente e de costas, a curta erguida apaga os dois bracos do desenho,
##    como a longa;
##  - **de lado e na diagonal a mao do desenho e coberta de verdade.** Ali o
##    braco caido fica por cima do tronco, da cor do casaco, e o que o denuncia
##    como braco e a mao pendurada; o remendo antigo era um quadrado da cor da
##    manga em cima dela, que se via. Agora o design/apagar_bracos.js decide,
##    para cada mao de cada quadro, o que fica no lugar - a barra do casaco na
##    linha do punho, a perna embaixo, nada onde a mao passa da silhueta - e
##    grava isso no canal azul da mascara e em rua/arte/jogador/remendos.png. O
##    shader pinta as maos que este no manda cobrir (`maos`: o centro de ate
##    duas, em px da folha): as duas com a longa ou com a curta erguida; a que
##    joga, no arremesso de frente em que a mascara nao tem o braco.
##
## Filho do boneco: herda a escala, o agachar e o passo do recuo do tiro, e
## desenha logo depois dele. Coordenadas em px do desenho, como as do boneco.

const MAOS := "res://rua/arte/jogador/maos.json"
## A mascara dos bracos caidos do desenho (vermelho, o da esquerda da tela;
## verde, o da direita) e, por animacao e quadro, quais ela tem
## (design/apagar_bracos.js grava as duas).
const MASCARA := "res://rua/arte/jogador/bracos.png"
const APAGAVEIS := "res://rua/arte/jogador/bracos.json"
## As cores que entram no lugar das maos cobertas (o azul da mascara diz onde).
const REMENDOS := "res://rua/arte/jogador/remendos.png"
## Para onde o desenho olha na tela, pelo fim do nome da animacao.
const SETORES := {
	"sul": Vector2(0, 1), "sudeste": Vector2(1, 1), "leste": Vector2(1, 0), "nordeste": Vector2(1, -1),
	"norte": Vector2(0, -1), "noroeste": Vector2(-1, -1), "oeste": Vector2(-1, 0), "sudoeste": Vector2(-1, 1),
}
## O shader do boneco: some com os pixels do braco pedido em `apagar`, e
## cobre as maos pedidas em `maos` (o centro de ate duas, em px da folha) - o
## azul da mascara diz o que cada pixel delas vira: 255 pinta com a cor de
## `remendos`, 128 some.
const APAGA_O_BRACO := """shader_type canvas_item;
uniform sampler2D mascara : filter_nearest;
uniform sampler2D remendos : filter_nearest;
uniform vec2 apagar = vec2(0.0);
uniform vec4 maos = vec4(-999.0);
uniform float alcance = 12.0;
varying vec4 cor_do_no;
void vertex() {
	cor_do_no = COLOR;
}
void fragment() {
	vec4 m = texture(mascara, UV);
	if (m.r * apagar.x + m.g * apagar.y > 0.5) {
		COLOR.a = 0.0;
	} else if (m.b > 0.25) {
		vec2 p = UV / TEXTURE_PIXEL_SIZE;
		if (distance(p, maos.xy) < alcance || distance(p, maos.zw) < alcance) {
			if (m.b > 0.75) {
				COLOR = vec4(texture(remendos, UV).rgb, 1.0) * cor_do_no;
			} else {
				COLOR.a = 0.0;
			}
		}
	}
}
"""
## Nenhuma mao a cobrir.
const SEM_MAOS := Vector4(-999.0, -999.0, -999.0, -999.0)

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
## A mao de apoio na arma curta (ver "Mirando, as duas maos na arma"): quanto
## ela fica abaixo da mao da arma e quanto para tras, na direcao da mira.
const APOIO_DA_CURTA := Vector2(1.5, 2.5)
## Com a arma por tras do corpo, quanto o ombro do apoio vai para o meio das
## costas (0 a 1).
const APOIO_POR_TRAS := 0.5
## Agachado na diagonal, onde o braco de apoio nasce a partir do ombro da arma.
const APOIO_JUNTO := Vector2(0.0, -2.0)
## Ao soltar, ate onde a mao chega a partir do ombro (x de lado, y de frente).
const ALCANCE_DO_ARREMESSO := Vector2(20.0, 9.0)
## **O braco de tras** (ver o cabecalho), em px do desenho: o ombro do lado de
## la (o x so vale na diagonal; de lado ele fica atras do meio do corpo), onde
## a mao arma - de lado, atras da cabeca; na diagonal, ao lado do capuz -, ate
## onde ela chega ao soltar, e quanto abaixo do ombro ela descansa, escondida.
const OMBRO_DE_TRAS := Vector2(6.0, -27.0)
const ARMA_DE_LADO := Vector2(15.0, -40.0)
const ARMA_NA_DIAGONAL := Vector2(16.0, -38.0)
const ALCANCE_DE_TRAS := Vector2(24.0, 11.0)
const REPOUSO_DE_TRAS := 16.0

static var _tabela := {}
static var _apagaveis := {}

var _jogador: Node2D
var _boneco: AnimatedSprite2D
var _arma: Node2D
var _desenho: Sprite2D
var _mao: Node2D
var _mangas: Node2D
var _punhos: Node2D
## O braco de tras, desenhado atras do boneco; o material que apaga o braco
## do desenho; e o que saiu neste quadro: (o da esquerda da tela, o da direita).
var _atras: Node2D
var _material: ShaderMaterial
var _apagado := Vector2.ZERO
var _celula := Vector2(116.0, 116.0)
## As maos do quadro de agora (ver _ler_as_maos) e as da rotacao parada da
## mesma direcao, refeitas a cada quadro.
var _maos: Array[Vector2] = []
var _maos_paradas: Array[Vector2] = []
var _desenhadas := true
## As mesmas maos como a tabela as da, em px da celula (o shader as quer
## assim), e as que estao cobertas neste quadro (ver `_cobrir`).
var _maos_na_celula: Array[Vector2] = []
var _cobertas: Array[Vector2] = []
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
	# O braco de tras: filho do boneco, desenhado atras dele.
	_atras = Node2D.new()
	_atras.name = "BracoDeTras"
	_atras.show_behind_parent = true
	_boneco.add_child(_atras)
	_atras.draw.connect(_desenhar_atras)
	if ResourceLoader.exists(MASCARA):
		var shader := Shader.new()
		shader.code = APAGA_O_BRACO
		_material = ShaderMaterial.new()
		_material.shader = shader
		_material.set_shader_parameter("mascara", load(MASCARA))
		if ResourceLoader.exists(REMENDOS):
			_material.set_shader_parameter("remendos", load(REMENDOS))
		_material.set_shader_parameter("maos", SEM_MAOS)
		_boneco.material = _material
	if _apagaveis.is_empty() and FileAccess.file_exists(APAGAVEIS):
		var lidos = JSON.parse_string(FileAccess.get_file_as_string(APAGAVEIS))
		if lidos is Dictionary:
			_apagaveis = lidos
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
	_apagar()
	_cobrir()
	queue_redraw()
	_atras.queue_redraw()
	_mangas.queue_redraw()
	_punhos.queue_redraw()

func _ao_arremessar(_qual: String, _onde: Vector2) -> void:
	_balanco = BALANCO
	# A mao sai de onde arma com a carga cheia, mesmo num arremesso curto.
	_saiu_de = _mao_armada(_jogador.para_onde_olha(), Vector2.ZERO, 1.0)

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
	_maos_na_celula.clear()
	for m in lista:
		_maos_na_celula.append(Vector2(float(m[0]), float(m[1])))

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
	return maos[_qual_mao(maos, olhando, lado)]

## O indice, em `maos`, da mao do lado `lado`.
func _qual_mao(maos: Array[Vector2], olhando: Vector2, lado: float) -> int:
	var para_la := olhando.rotated(PI / 2.0) * lado
	var melhor := 0
	for i in maos.size():
		if (maos[i] - PEITO).dot(para_la) > (maos[melhor] - PEITO).dot(para_la):
			melhor = i
	return melhor

func _mao_direita(olhando: Vector2) -> Vector2:
	return _mao_do_lado(_maos, olhando, 1.0)

## O ombro do lado `lado` de quem olha para `olhando`: de frente e de costas
## os dois aparecem, um de cada lado; de lado, o de ca fica um pouco abaixo e
## o de la um pouco acima.
func _ombro(olhando: Vector2, lado: float) -> Vector2:
	return OMBRO + Vector2(-lado * olhando.y * MEIO_OMBRO, lado * olhando.x * OMBRO_DE_CA + _agachou) 		+ Vector2(olhando.x * INCLINA_AGACHADO * _agachou / OMBRO_AGACHADO, 0.0)

# --- o que some do desenho ------------------------------------------------------

## Para onde o desenho de agora olha na tela (ver SETORES).
func _setor() -> Vector2:
	var nome := String(_boneco.animation)
	var setor: Vector2 = SETORES.get(nome.substr(nome.rfind("_") + 1), Vector2.DOWN)
	if _boneco.flip_h:
		setor.x = -setor.x
	return setor

## Se o arremesso esta no ar: armando ou soltando.
func _arremessando() -> bool:
	if _com_a_arma():
		return false
	return _balanco > 0.0 or (Travessia.na_mao in Travessia.ARREMESSAVEIS and _mao.mirando())

## Acha que bracos do desenho somem neste quadro e avisa o shader. So de
## frente e de costas, so o braco que o codigo esta desenhando, e so se a
## mascara o tem neste quadro (ver o cabecalho).
func _apagar() -> void:
	_apagado = Vector2.ZERO
	var setor := _setor()
	if _material != null and setor.x == 0.0:
		var de_costas := setor.y < 0.0
		var quer := Vector2.ZERO
		if _com_a_arma():
			# As duas maos estao na arma: na longa sempre, na curta erguida.
			if _as_duas_na_arma():
				quer = Vector2.ONE
		elif _arremessando():
			quer = Vector2(0.0, 1.0) if de_costas else Vector2(1.0, 0.0)
		var quadros: Array = _apagaveis.get(String(_boneco.animation), [])
		if quer != Vector2.ZERO and _boneco.frame < quadros.size():
			var tem: Array = quadros[_boneco.frame]
			if _boneco.flip_h:
				tem = [tem[1], tem[0]]
			_apagado = Vector2(quer.x if tem[0] else 0.0, quer.y if tem[1] else 0.0)
	if _material != null:
		# A mascara e da folha: com o desenho espelhado, os lados trocam.
		_material.set_shader_parameter("apagar", Vector2(_apagado.y, _apagado.x) if _boneco.flip_h else _apagado)

## Se a mao desenhada em `mao` ja saiu do desenho com o braco dela.
func _saiu(mao: Vector2) -> bool:
	return (_apagado.x if mao.x < PEITO.x else _apagado.y) > 0.0

## Com a arma, se o codigo esta desenhando os dois bracos nela: a longa sempre,
## a curta quando erguida.
func _as_duas_na_arma() -> bool:
	return _com_a_arma() and (_arma.ficha().has("apoio") or _arma.erguida() > MOSTRA_O_BRACO)

## Diz ao shader que maos do desenho cobrir neste quadro (ver "Mirando, as
## duas maos na arma"): as que estao na arma, ou a que joga de frente e de
## costas. So mao que o quadro desenha: a que esta atras do corpo nao tem o
## que cobrir.
func _cobrir() -> void:
	_cobertas.clear()
	if _material == null:
		return
	if _desenhadas and not _maos.is_empty():
		var olhando: Vector2 = _jogador.para_onde_olha()
		if _as_duas_na_arma():
			var uma := _qual_mao(_maos, olhando, 1.0)
			var outra := _qual_mao(_maos, olhando, -1.0)
			_cobertas.append(_maos_na_celula[uma])
			if outra != uma:
				_cobertas.append(_maos_na_celula[outra])
		elif _arremessando() and _setor().x == 0.0:
			_cobertas.append(_maos_na_celula[_qual_mao(_maos, olhando, 1.0)])
	var maos := SEM_MAOS
	if not _cobertas.is_empty():
		# Da celula para a folha: o canto do quadro de agora, e o meio do pixel.
		var quadro := _boneco.sprite_frames.get_frame_texture(_boneco.animation, _boneco.frame) as AtlasTexture
		var canto := (quadro.region.position if quadro != null else Vector2.ZERO) + Vector2(0.5, 0.5)
		var a := _cobertas[0] + canto
		var b := (_cobertas[1] + canto) if _cobertas.size() > 1 else a
		maos = Vector4(a.x, a.y, b.x, b.y)
	_material.set_shader_parameter("maos", maos)

## Quantas maos do desenho estao cobertas, que bracos dele sairam e quantas
## maos estao na arma neste quadro (as ferramentas de conferencia leem).
func maos_cobertas() -> int:
	return _cobertas.size()

func bracos_apagados() -> Vector2:
	return _apagado

func maos_na_arma() -> int:
	if not _com_a_arma():
		return 0
	return 2 if _as_duas_na_arma() else 1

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
	# Agachado ele abaixa a cabeca para a frente, e na diagonal o ombro de la
	# cai em cima do rosto: o braco de apoio da curta cobria a cara. Ali ele sai
	# junto do braco da arma, como de lado, onde um fica atras do outro.
	var junto := (_agachou / OMBRO_AGACHADO) * clampf(absf(olhando.x) * 2.0, 0.0, 1.0)
	_ombro_do_apoio = _ombro_do_apoio.lerp(_ombro_da_arma + APOIO_JUNTO, junto)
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

## Onde a mao de apoio fecha na arma, no espaco dela: no guarda-mao da longa
## (`apoio` da ficha); na curta, por baixo da mao da arma e um nada para tras.
func _mao_de_apoio() -> Vector2:
	var ficha: Dictionary = _arma.ficha()
	if ficha.has("apoio"):
		return _arma.ponto_do_desenho(ficha["apoio"])
	var mira := Vector2.from_angle(_arma.angulo_da_mira())
	return _arma.ponto_do_desenho(ficha["mao"]) - mira * APOIO_DA_CURTA.x + Vector2(0.0, APOIO_DA_CURTA.y)

## As mangas, por baixo da arma: o braco da arma e o do apoio (a longa sempre
## nas duas maos; a curta, quando erguida).
func _desenhar_as_mangas() -> void:
	if _boneco == null or _maos.is_empty() or not _as_duas_na_arma():
		return
	var para_ca := _para_a_arma()
	var apoio := _ombro_do_apoio
	# Mirando para longe da camera a arma e os bracos vao por tras do corpo
	# (rua/jogador.gd): o braco de apoio sai de tras das costas, e nao da beira
	# do ombro, onde sobrava um toco para fora da silhueta.
	if _arma.get_index() < _boneco.get_index():
		apoio.x = lerpf(apoio.x, OMBRO.x, APOIO_POR_TRAS)
	_braco(_mangas, para_ca * apoio, _mao_de_apoio())
	_braco(_mangas, para_ca * _ombro_da_arma, _arma.ponto_do_desenho(_arma.ficha()["mao"]))

## Os punhos, por cima da arma: no cabo e, na longa, no guarda-mao.
func _desenhar_os_punhos() -> void:
	if _boneco == null or _maos.is_empty() or not _com_a_arma():
		return
	if _as_duas_na_arma():
		_punho(_punhos, _mao_de_apoio())
	_punho(_punhos, _arma.ponto_do_desenho(_arma.ficha()["mao"]))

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
	return Vector2(0.0, -24.0 + _agachou) + Vector2(direita.x * 8.0, direita.y * 4.0)

## A mao erguida para jogar: para fora do ombro, acima e para tras - de
## frente, ao lado do capuz (em cima dele, escuro no escuro, nao se ve). Mais
## alta e mais para tras desde a rodada 2 (eram 6 px para cima e 7 para
## tras): de lado ela ficava colada na nuca, sem se ler. Desce com o agachar.
func _atras_do_ombro(olhando: Vector2) -> Vector2:
	var direita := olhando.rotated(PI / 2.0)
	return Vector2(0.0, -24.0 + _agachou) + Vector2(direita.x * 15.0, direita.y * 6.0) - Vector2(olhando.x * 10.0, olhando.y * 5.0) + Vector2(0.0, -10.0)

## O ombro do braco de tras e onde a mao dele arma (ver OMBRO_DE_TRAS): na
## diagonal, o lado de la e o de `setor.x` de frente para a camera e o
## contrario de costas para ela.
func _ombro_de_tras(setor: Vector2) -> Vector2:
	var x := 0.0 if setor.y == 0.0 else setor.x * signf(setor.y) * OMBRO_DE_TRAS.x
	return Vector2(x, OMBRO_DE_TRAS.y + _agachou)

func _atras_do_ombro_de_tras(setor: Vector2) -> Vector2:
	if setor.y == 0.0:
		return Vector2(-setor.x * ARMA_DE_LADO.x, ARMA_DE_LADO.y + _agachou)
	return Vector2(setor.x * signf(setor.y) * ARMA_NA_DIAGONAL.x, ARMA_NA_DIAGONAL.y + _agachou)

## A mao no arremesso armado, com `carga` de 0 a 1 (ver SOBE_ATE): sai de
## `repouso`, sobe ate onde arma e dali puxa mais um pouco.
func _mao_armada(olhando: Vector2, repouso: Vector2, carga: float) -> Vector2:
	var setor := _setor()
	var onde: Vector2
	if setor.x == 0.0:
		onde = repouso.lerp(_atras_do_ombro(olhando), smoothstep(0.0, SOBE_ATE, carga))
		onde -= Vector2(olhando.x, olhando.y * 0.5) * PUXA_MAIS * carga
	else:
		# O braco de tras puxa para longe do ombro: para tras de lado, para fora
		# na diagonal - para dentro ele sumiria atras da cabeca.
		var atras := _atras_do_ombro_de_tras(setor)
		onde = repouso.lerp(atras, smoothstep(0.0, SOBE_ATE, carga))
		onde += (atras - _ombro_de_tras(setor)).normalized() * PUXA_MAIS * carga
	if carga >= 1.0:
		onde += Vector2(0.0, sin(_tempo * 38.0) * 0.6)
	return onde

func _draw() -> void:
	if _boneco == null or _maos.is_empty():
		return
	var olhando: Vector2 = _jogador.para_onde_olha()
	if _com_a_arma():
		# Sem a mascara (o shader cobre as maos), fica o remendo de antes.
		if _material == null:
			_esconder_as_maos_da_folha(olhando)
		return
	var qual := Travessia.na_mao if Travessia.na_mao in Travessia.ARREMESSAVEIS else ""
	var mao := _mao_direita(olhando)
	if _arremessando():
		# De lado e na diagonal quem joga e o braco de tras (`_desenhar_atras`),
		# e o desenho fica como esta.
		if _setor().x == 0.0:
			# O braco do desenho saiu com a mascara, ou a mao foi coberta pelo
			# shader (`_cobrir`); sem nenhum dos dois, fica o remendo de antes.
			if _material == null and _desenhadas:
				var c := mao.round()
				draw_rect(Rect2(c - Vector2(2.0, 2.0), Vector2(5.0, 4.0)), MANGA)
			_arremesso(self, qual, olhando, mao, _ombro_direito(olhando), ALCANCE_DO_ARREMESSO)
		return
	if qual != "":
		# Parado com ela na mao.
		_coisa(self, qual, mao + Vector2(0.0, 1.0))

## O braco de tras, atras do boneco: de lado e na diagonal e ele que joga.
func _desenhar_atras() -> void:
	if _boneco == null or _maos.is_empty() or not _arremessando():
		return
	var setor := _setor()
	if setor.x == 0.0:
		return
	var qual := Travessia.na_mao if Travessia.na_mao in Travessia.ARREMESSAVEIS else ""
	var ombro := _ombro_de_tras(setor)
	_arremesso(_atras, qual, _jogador.para_onde_olha(), ombro + Vector2(0.0, REPOUSO_DE_TRAS), ombro, ALCANCE_DE_TRAS)

## O arremesso, desenhado em `no`. Armando, a mao sobe de `repouso` para onde
## arma, com a coisa por cima do punho - e ela que diz o que vai ser jogado.
## Ao soltar, a mao chicoteia de la para a frente, de braco esticado, no
## primeiro terco, e volta devagar para `repouso`.
func _arremesso(no: CanvasItem, qual: String, olhando: Vector2, repouso: Vector2, ombro: Vector2, alcance: Vector2) -> void:
	if _balanco > 0.0:
		var frente := ombro + Vector2(olhando.x * alcance.x, olhando.y * alcance.y + 3.0)
		var s := 1.0 - _balanco / BALANCO
		var onde := _saiu_de.lerp(frente, ease(s / 0.35, 0.5)) if s < 0.35 \
			else frente.lerp(repouso, smoothstep(0.0, 1.0, (s - 0.35) / 0.65))
		_braco(no, ombro, onde)
		_punho(no, onde)
		return
	var armada := _mao_armada(olhando, repouso, _mao.carga())
	_braco(no, ombro, armada)
	_punho(no, armada)
	if qual != "":
		_coisa(no, qual, armada + Vector2(0.0, -4.0))

## O remendo de antes da mascara, para quando ela nao existe: as maos
## desenhadas do boneco que estao na arma somem debaixo de um quadrado da cor
## da manga.
func _esconder_as_maos_da_folha(olhando: Vector2) -> void:
	if not _desenhadas or not _as_duas_na_arma():
		return
	_remendo(_mao_do_lado(_maos, olhando, 1.0))
	if _maos.size() > 1:
		_remendo(_mao_do_lado(_maos, olhando, -1.0))

func _remendo(mao_da_folha: Vector2) -> void:
	# De frente e de costas o braco inteiro ja saiu do desenho (`_apagar`).
	if _saiu(mao_da_folha):
		return
	var c := mao_da_folha.round()
	draw_rect(Rect2(c - Vector2(2.0, 2.0), Vector2(5.0, 5.0)), MANGA)

# --- o desenho -------------------------------------------------------------------

func _punho(no: CanvasItem, p: Vector2) -> void:
	var c := p.round()
	no.draw_rect(Rect2(c - Vector2(2.0, 2.0), Vector2(5.0, 5.0)), CONTORNO)
	no.draw_rect(Rect2(c - Vector2(1.0, 1.0), Vector2(3.0, 3.0)), PELE)
	no.draw_rect(Rect2(c - Vector2(1.0, 1.0), Vector2(2.0, 1.0)), PELE_CLARA)

## A pedra ou a garrafa na mao, em `p`, desenhada em `no`.
func _coisa(no: CanvasItem, qual: String, p: Vector2) -> void:
	var c := p.round()
	if qual == "pedra":
		no.draw_rect(Rect2(c + Vector2(-2.0, -1.0), Vector2(5.0, 4.0)), CONTORNO)
		no.draw_rect(Rect2(c + Vector2(-1.0, 0.0), Vector2(3.0, 2.0)), PEDRA)
		no.draw_rect(Rect2(c + Vector2(-1.0, 0.0), Vector2(1.0, 1.0)), PEDRA_CLARA)
	elif qual == "garrafa":
		no.draw_rect(Rect2(c + Vector2(-2.0, -5.0), Vector2(4.0, 9.0)), CONTORNO)
		no.draw_rect(Rect2(c + Vector2(-1.0, -1.0), Vector2(2.0, 4.0)), GARRAFA)
		no.draw_rect(Rect2(c + Vector2(-1.0, -1.0), Vector2(1.0, 3.0)), GARRAFA_CLARA)
		no.draw_rect(Rect2(c + Vector2(-1.0, -4.0), Vector2(1.0, 3.0)), GARRAFA)
