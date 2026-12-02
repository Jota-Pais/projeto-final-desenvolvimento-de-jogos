extends CanvasLayer
## A caixa de fala (20/10/2026): toda fala do jogo sai numa caixa embaixo da
## tela, estilo RPG, com o nome de quem fala e o retrato dele. Decisao do Joao,
## que preferiu isto a balao em cima da cabeca. Vale para a fala de perto (a
## porta do bunker do Antonio, uma cena) e para a fala pelo radio.
##
## Dois jeitos de falar:
##
##  - `falar()`: de perto. **O jogo para** enquanto a caixa esta aberta - o
##    relogio, os zumbis, o jogador - e o E avanca: completa a linha que esta
##    sendo escrita, ou passa para a proxima; na ultima, fecha. O jogo so volta
##    quando o E e solto, para o mesmo aperto nao cair no vasculho nem na porta
##    de casa;
##  - `pelo_radio()`: **o jogo nao para** e o E continua sendo do vasculho.
##    Cada linha fica o tempo de ler e a proxima entra sozinha.
##
## Fala que chega com a caixa aberta entra na fila. **O texto das falas nao
## mora aqui**: e da equipe de narrativa (design/narrativa.md); quem chama
## manda as linhas, e o retrato de quem fala.
##
## **A faixa** (01/12/2026, Joao, jogando: "faz as caixas de fala ocuparem a
## faixa inteira de parte de baixo da tela, mas sendo menos altas"). A caixa
## vai de uma borda a outra da tela, colada no pe, com 150 px de altura (eram
## 222, num vao de 744 px entre os cantos da HUD). O retrato tem 128 px, o
## dobro exato do desenho dele (64 px), e o texto tem a largura inteira: as
## falas cabem em duas linhas. A moldura virou um fio em cima, da cor de quem
## fala. Como a faixa passa por onde ficam a vida, a mao e a mochila, **os
## cantos de baixo da HUD sobem para cima dela** enquanto ela esta na tela
## (rua/hud.gd le `altura_na_tela`): pelo radio o jogo segue, e o jogador
## precisa ver a vida enquanto ouve. Antes disto a caixa ficava no meio de
## baixo, entre os dois cantos (21/10/2026 e 30/11/2026).
##
## **A voz** (21/10/2026): enquanto a linha e escrita, a voz de quem fala toca
## (Som.falar, as gravacoes da pasta "personagens" do Drive) e cala quando a
## linha fica inteira. Quem chama diz a voz; sem voz, a caixa fala muda.
##
## **O chiado do radio** (30/11/2026): quando o radio comeca a falar, um chiado
## curtinho vem antes da voz, para o jogador perceber que e o radio - pelo
## radio o jogo nao para, e a caixa abrindo no pe da tela passava batida no
## meio de uma fuga. So no comeco: numa conversa de radio emendada (o Antonio,
## o doutor, o Fabiano se revezando) as falas seguintes entram sem ele. A fala
## de perto nao chia.
##
## **A pausa** (pausa.gd, 30/11/2026): com o menu de pausa aberto a caixa
## espera - a linha nao e escrita, o E nao avanca e a voz cala. Ela roda com o
## jogo parado (e quem o para, na fala de perto), entao sem isto a conversa
## andaria por tras do menu.
##
## **O radio com cara de radio** (01/12/2026, Joao, jogando: "de novo, esse texto
## do radio tem muito pouco destaque"). A fala de radio usava a mesma caixa da
## fala de perto, so com "(radio)" depois do nome, e pelo radio o jogo nao para:
## ela abria no pe da tela e passava batida. A referencia e a chamada de codec
## do Metal Gear Solid, a tela de comunicacao mais reconhecivel que ha: moldura
## de cor propria, o retrato num visor, e um sinal de que alguem esta falando.
## Agora o radio tem **cor so dele** (o verde-agua de Interface.RADIO, que nao
## aparece em mais nada), uma **aba "RADIO"** em cima da caixa com o
## equalizador mexendo enquanto a voz fala, o retrato com linhas de visor, a
## moldura que acende quando a chamada entra, uma barra que mostra quanto falta
## para a linha passar e a conta das linhas. A caixa **entra subindo** (as duas
## falas), e a fala de perto ganhou a tecla desenhada no lugar do "[E]".
## O desenho mora em dois Controls criados aqui, um por baixo e um por cima
## da caixa; os nos da cena (`Caixa/Linha/...`) continuam os mesmos, que as
## ferramentas de conferencia leem.

## Emitido no fim de cada fala - quem chamou espera com `await`.
signal acabou

## A caixa aberta numa fala de perto: o jogo esta parado e o E e dela.
static var aberta := false

const LETRAS_POR_SEGUNDO := 45.0
## Pelo radio, quanto cada linha fica na tela depois de escrita: um minimo,
## mais um tanto por letra.
const LEITURA_MINIMA := 1.4
const LEITURA_POR_LETRA := 0.045

## O chiado que abre uma fala de radio (som/retorno/radio.wav, marcador
## sintetizado por design/sintetizar_retorno.js) e quanto a voz e a escrita
## esperam por ele.
const SOM_DO_RADIO := "retorno/radio"
const ESPERA_DO_CHIADO := 0.2

const Interface := preload("res://rua/interface.gd")

## Onde a caixa mora (os offsets da cena: a altura dela e o pe da tela) e
## quanto ela sobe ao entrar.
const TOPO_DA_CAIXA := -150.0
const PE_DA_CAIXA := 0.0
const SUBIDA_DA_ENTRADA := 44.0
const SEGUNDOS_DA_ENTRADA := 0.26
## Quanto tempo a moldura fica acesa depois que uma chamada entra.
const SEGUNDOS_DO_BRILHO := 0.9
## A aba do radio, em cima da caixa, no meio dela (nos cantos ficam os cantos
## da HUD, que sobem), e o sinal ao lado.
const ABA := Vector2(236.0, 34.0)
const LARGURA_DO_SINAL := 46.0
const BARRAS_DO_EQUALIZADOR := 11

@onready var _caixa: Control = $Caixa
@onready var _retrato: TextureRect = $Caixa/Linha/Retrato
@onready var _nome: Label = $Caixa/Linha/Coluna/Nome
@onready var _texto: Label = $Caixa/Linha/Coluna/Texto
@onready var _dica: Label = $Caixa/Linha/Coluna/Dica

var _fila: Array[Dictionary] = []
var _atual: Dictionary = {}
var _linha := 0
var _letras := 0.0
var _lendo := 0.0
## A ultima linha de uma fala de perto acabou e o E ainda esta apertado: a
## caixa fecha quando ele for solto.
var _esperando_soltar := false
## A fala que acabou de sair tambem era de radio: a de agora emenda nela, sem
## chiado.
var _radio_no_ar := false
## Quanto falta do chiado para a linha comecar a ser escrita e a voz entrar.
var _chiando := 0.0
## Quantas vezes o radio chiou (as ferramentas de conferencia leem).
var chiados := 0
## O menu de pausa estava aberto no quadro anterior.
var _na_pausa := false

## O desenho por baixo e por cima da caixa (ver o cabecalho).
var _moldura: Control
var _frente: Control
var _caixa_de_perto: StyleBoxFlat
var _caixa_do_radio: StyleBoxFlat
## De 0 a 1: quanto a caixa ja entrou. E de 1 a 0: o brilho da chamada.
var _entrada := 1.0
var _brilho := 0.0
var _tempo := 0.0
## Se a caixa esta com a roupa do radio agora.
var _vestida_de_radio := false

func _ready() -> void:
	# Ela e quem continua rodando com o jogo parado.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_caixa.visible = false
	_montar_o_desenho()

func _exit_tree() -> void:
	# A cena trocou com uma fala de perto aberta: o jogo nao pode ficar parado.
	if aberta:
		_parar_o_jogo(false)

## Fala de perto: o jogo para e o E avanca.
func falar(nome: String, linhas: PackedStringArray, retrato: Texture2D = null, voz := "") -> void:
	_entrar({ "nome": nome, "linhas": linhas, "retrato": retrato, "radio": false, "voz": voz })

## Fala pelo radio: o jogo segue e as linhas passam sozinhas.
func pelo_radio(nome: String, linhas: PackedStringArray, retrato: Texture2D = null, voz := "") -> void:
	_entrar({ "nome": nome, "linhas": linhas, "retrato": retrato, "radio": true, "voz": voz })

## Se ainda ha fala na tela, na fila, ou o E de uma fala de perto ainda nao foi
## solto. Quem encadeia falas (o tutorial) espera isto, e nao o `acabou`: o
## `acabou` de uma fala de radio que estava na frente chegaria primeiro.
func ocupada() -> bool:
	return not _atual.is_empty() or not _fila.is_empty() or _esperando_soltar

## Tira da fila as falas de radio e corta a que esta tocando: quem vai falar de
## perto (o Antonio, no portao) nao deixa o jogador parado esperando o radio.
func calar_o_radio() -> void:
	var sem_radio: Array[Dictionary] = []
	for fala in _fila:
		if not fala["radio"]:
			sem_radio.append(fala)
	_fila = sem_radio
	if not _atual.is_empty() and _atual["radio"]:
		_atual = {}
		_caixa.visible = false
		_radio_no_ar = false
		_chiando = 0.0
		Som.calar_a_voz()
		acabou.emit()

func _entrar(fala: Dictionary) -> void:
	if (fala["linhas"] as PackedStringArray).is_empty():
		return
	_fila.append(fala)
	if _atual.is_empty() and not _esperando_soltar:
		_proxima_fala()

func _process(delta: float) -> void:
	_animar(delta)
	# O menu de pausa por cima: a caixa espera (ver o cabecalho).
	if Pausa.aberta:
		if not _na_pausa:
			_na_pausa = true
			Som.calar_a_voz()
		return
	if _na_pausa:
		_na_pausa = false
		_voltar_da_pausa()

	if _esperando_soltar:
		if not Input.is_action_pressed("vasculhar"):
			_esperando_soltar = false
			_proxima_fala()
		return
	if _atual.is_empty():
		return

	# O chiado do radio vem antes: a linha e a voz esperam por ele.
	if _chiando > 0.0:
		_chiando -= delta
		if _chiando <= 0.0:
			Som.falar(_atual.get("voz", ""))
		return

	var linha: String = (_atual["linhas"] as PackedStringArray)[_linha]
	var de_perto: bool = not _atual["radio"]
	if _letras < linha.length():
		_letras = minf(linha.length(), _letras + LETRAS_POR_SEGUNDO * delta)
		if de_perto and Input.is_action_just_pressed("vasculhar"):
			_letras = linha.length()
		_texto.visible_characters = int(_letras)
		if _letras >= linha.length():
			Som.calar_a_voz()
		return

	if de_perto:
		if Input.is_action_just_pressed("vasculhar"):
			_avancar()
	else:
		_lendo += delta
		if _lendo >= LEITURA_MINIMA + LEITURA_POR_LETRA * linha.length():
			_avancar()

func _avancar() -> void:
	_linha += 1
	if _linha < (_atual["linhas"] as PackedStringArray).size():
		_mostrar_linha()
		return
	var de_perto: bool = not _atual["radio"]
	_atual = {}
	acabou.emit()
	if de_perto:
		# A caixa some ja; o jogo volta quando o E for solto (ver _process).
		_caixa.visible = false
		_esperando_soltar = true
	else:
		_proxima_fala()

## O menu de pausa fechou. Ele devolve a arvore ao estado em que a achou; se
## uma fala de perto esta aberta, o jogo continua parado por ela de qualquer
## jeito. E a voz, que calou quando a pausa abriu, volta se a linha ainda
## esta sendo escrita.
func _voltar_da_pausa() -> void:
	if aberta and is_inside_tree():
		get_tree().paused = true
	if _atual.is_empty() or _chiando > 0.0:
		return
	var linha: String = (_atual["linhas"] as PackedStringArray)[_linha]
	if _letras < linha.length():
		Som.falar(_atual.get("voz", ""))

func _proxima_fala() -> void:
	if _fila.is_empty():
		Som.calar_a_voz()
		_caixa.visible = false
		_radio_no_ar = false
		_parar_o_jogo(false)
		return
	_atual = _fila.pop_front()
	_linha = 0
	var radio: bool = _atual["radio"]
	# O radio que comeca a falar chia antes; o que emenda noutra fala de
	# radio, nao.
	_chiando = 0.0
	if radio and not _radio_no_ar:
		_chiando = ESPERA_DO_CHIADO
		chiados += 1
		Som.tocar(SOM_DO_RADIO, 1.0, 1)
	_radio_no_ar = radio
	_parar_o_jogo(not radio)
	_nome.text = ("%s   ·   pelo rádio" % _atual["nome"]) if radio else String(_atual["nome"])
	_retrato.texture = _atual["retrato"]
	_retrato.visible = _atual["retrato"] != null
	_vestir(radio)
	# A caixa que abre (ou troca de radio para perto) entra subindo; a que so
	# troca de quem fala, nao.
	if not _caixa.visible or radio != _vestida_de_radio:
		_entrada = 0.0
		_brilho = 1.0
	_vestida_de_radio = radio
	_caixa.visible = true
	# Ja na pose de entrada: sem isto o primeiro quadro saia com a caixa cheia e
	# no lugar, e so no seguinte ela descia e ficava transparente - um pisco
	# (visto na sequencia de quadros, 01/12/2026).
	_animar(0.0)
	_mostrar_linha()

func _mostrar_linha() -> void:
	_texto.text = (_atual["linhas"] as PackedStringArray)[_linha]
	_texto.visible_characters = 0
	_letras = 0.0
	_lendo = 0.0
	# Com o chiado do radio no ar, a voz entra quando ele acabar (_process).
	if _chiando <= 0.0:
		Som.falar(_atual.get("voz", ""))

func _parar_o_jogo(sim: bool) -> void:
	aberta = sim
	if is_inside_tree():
		get_tree().paused = sim

# --- o desenho ----------------------------------------------------------------

## Se ha uma fala de radio na tela agora (a mochila aberta sobe para nao ficar
## embaixo dela: rua/tela_da_mochila.gd).
func na_tela() -> bool:
	return _caixa.visible and not _atual.is_empty() and bool(_atual["radio"])

## Se a caixa esta na tela, com qualquer fala (a seta de saida da HUD sobe
## para cima dela: rua/hud.gd).
func aberta_na_tela() -> bool:
	return _caixa.visible

## Quanto do pe da tela a caixa cobre quando esta aberta, em px: a HUD sobe os
## cantos de baixo isto (rua/hud.gd).
func altura_na_tela() -> float:
	return PE_DA_CAIXA - TOPO_DA_CAIXA if _caixa.visible else 0.0

func _montar_o_desenho() -> void:
	_moldura = Control.new()
	_moldura.name = "Moldura"
	_frente = Control.new()
	_frente.name = "Frente"
	for desenho in [_moldura, _frente]:
		(desenho as Control).set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		(desenho as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		(desenho as Control).visible = false
		add_child(desenho)
	move_child(_moldura, _caixa.get_index())
	_moldura.draw.connect(_desenhar_a_moldura)
	_frente.draw.connect(_desenhar_a_frente)
	_caixa_de_perto = _caixa.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	# Uma faixa de borda a borda: sem cantos, e de moldura so o fio de cima.
	_caixa_de_perto.bg_color = Color(0.07, 0.06, 0.05, 0.97)
	_caixa_de_perto.border_color = Color(Interface.AMBAR, 0.75)
	_caixa_de_perto.set_corner_radius_all(0)
	_caixa_de_perto.set_border_width_all(0)
	_caixa_de_perto.border_width_top = 2
	_caixa_do_radio = _caixa_de_perto.duplicate() as StyleBoxFlat
	_caixa_do_radio.bg_color = Color(0.03, 0.06, 0.057, 0.97)
	_caixa_do_radio.border_color = Interface.RADIO
	_caixa_do_radio.border_width_top = 3
	# A dica do E e desenhada (a tecla), no canto de baixo: o Label sai da
	# coluna, que a altura e do texto.
	_dica.visible = false
	_nome.add_theme_font_size_override("font_size", 22)

## A roupa da caixa: a do radio ou a de perto.
func _vestir(radio: bool) -> void:
	_caixa.add_theme_stylebox_override("panel", _caixa_do_radio if radio else _caixa_de_perto)
	_nome.add_theme_color_override("font_color", Interface.RADIO if radio else Interface.AMBAR)

func _animar(delta: float) -> void:
	if not _caixa.visible:
		_moldura.visible = false
		_frente.visible = false
		return
	_moldura.visible = true
	_frente.visible = true
	_tempo += delta
	_entrada = minf(1.0, _entrada + delta / SEGUNDOS_DA_ENTRADA)
	_brilho = maxf(0.0, _brilho - delta / SEGUNDOS_DO_BRILHO)
	# Sobe e assenta. Sem passar do lugar: a faixa e colada no pe da tela, e
	# acima dele abriria uma fresta.
	var falta := 1.0 - _entrada
	var desce := SUBIDA_DA_ENTRADA * falta * falta
	_caixa.offset_top = TOPO_DA_CAIXA + desce
	_caixa.offset_bottom = PE_DA_CAIXA + desce
	_caixa.modulate.a = 0.25 + 0.75 * _entrada
	_moldura.modulate.a = _caixa.modulate.a
	_frente.modulate.a = _caixa.modulate.a
	if _vestida_de_radio:
		_caixa_do_radio.border_color = Interface.RADIO.lerp(Color.WHITE, 0.75 * _brilho)
	else:
		_caixa_de_perto.border_color = Color(Interface.AMBAR, 0.75).lerp(Color.WHITE, 0.6 * _brilho)
	_moldura.queue_redraw()
	_frente.queue_redraw()

## Se a voz esta falando agora: a linha ainda esta sendo escrita.
func _falando() -> bool:
	if _atual.is_empty() or _chiando > 0.0:
		return false
	return _letras < float((_atual["linhas"] as PackedStringArray)[_linha].length())

## Por baixo da caixa: a sombra que a separa do chao, o halo da chamada e a
## aba do radio.
func _desenhar_a_moldura() -> void:
	var t := _moldura
	var r := _caixa.get_rect()
	var tela := t.size
	# A sombra: o pe da tela escurece atras da caixa.
	var topo := r.position.y - 70.0
	var escuro := Color(0.0, 0.0, 0.0, 0.5)
	var nada := Color(0.0, 0.0, 0.0, 0.0)
	t.draw_polygon([Vector2(0.0, topo), Vector2(tela.x, topo), tela, Vector2(0.0, tela.y)], [nada, nada, escuro, escuro])
	if not _vestida_de_radio:
		return
	# O halo: o fio de cima aceso por fora quando a chamada entra, e respirando
	# depois.
	var halo := 0.28 + 0.14 * sin(_tempo * 3.0) + 0.5 * _brilho
	for i in 3:
		t.draw_rect(Rect2(r.position.x, r.position.y - 3.0 - i * 3.0, r.size.x, 3.0), Color(Interface.RADIO, halo / float(i + 1)))
	# A aba: "RADIO", o icone e o equalizador, de cor cheia, em cima da caixa e
	# no meio dela, com o sinal do lado.
	var aba := Rect2(roundf(r.get_center().x - (ABA.x + LARGURA_DO_SINAL) / 2.0), r.position.y - ABA.y + 4.0, ABA.x, ABA.y)
	Interface.painel(t, aba, Interface.RADIO.lerp(Color.WHITE, 0.6 * _brilho), Color(0.02, 0.05, 0.05, 0.9), 2, 7, 6)
	var tinta := Color("06231f")
	Interface.icone(t, "radio", aba.position + Vector2(6.0, 0.0), 2.0)
	Interface.texto(t, aba.position + Vector2(42.0, 5.0), "RÁDIO", 18, tinta, 0)
	# O equalizador: alto enquanto a voz fala, um fio quando ela cala.
	var falando := _falando()
	var x := aba.position.x + 112.0
	var base := aba.position.y + ABA.y - 9.0
	for i in BARRAS_DO_EQUALIZADOR:
		var altura := 3.0
		if falando:
			altura = 4.0 + 14.0 * absf(sin(_tempo * (7.0 + i * 1.3) + i * 1.7)) * (0.55 + 0.45 * sin(_tempo * 2.3 + i))
		t.draw_rect(Rect2(x + i * 10.0, base - altura, 6.0, altura), tinta)
	# Ao lado da aba: o sinal.
	var sinal := Vector2(aba.end.x + LARGURA_DO_SINAL, r.position.y - 8.0)
	for i in 4:
		var altura := 6.0 + i * 5.0
		var acesa := float(i) < 2.0 + 2.0 * absf(sin(_tempo * 1.3))
		t.draw_rect(Rect2(sinal.x - (4 - i) * 9.0, sinal.y - altura, 6.0, altura), Color(Interface.RADIO, 0.95 if acesa else 0.3))

## Por cima da caixa: o visor do retrato, a barra do tempo da linha e a conta
## das linhas (radio), ou a tecla do E (de perto).
func _desenhar_a_frente() -> void:
	if _atual.is_empty():
		return
	var t := _frente
	var r := _caixa.get_rect()
	var linhas := _atual["linhas"] as PackedStringArray
	var cor := Interface.RADIO if _vestida_de_radio else Interface.AMBAR
	if _retrato.visible:
		var foto := Rect2(_retrato.global_position, _retrato.size)
		if _vestida_de_radio:
			# O visor: linhas de varredura, um veu da cor do radio e uma faixa
			# clara que desce.
			t.draw_rect(foto, Color(Interface.RADIO, 0.07))
			var y := foto.position.y
			while y < foto.end.y:
				t.draw_rect(Rect2(foto.position.x, y, foto.size.x, 1.0), Color(0.0, 0.0, 0.0, 0.22))
				y += 4.0
			var faixa := foto.position.y + fmod(_tempo * 60.0, foto.size.y)
			t.draw_rect(Rect2(foto.position.x, faixa, foto.size.x, 3.0), Color(1.0, 1.0, 1.0, 0.08))
		t.draw_rect(foto, Color(cor, 0.85), false, 2.0)
	if linhas.size() > 1:
		var conta := "%d/%d" % [_linha + 1, linhas.size()]
		Interface.texto(t, Vector2(r.position.x, r.position.y + 12.0), conta, 13, Color(cor, 0.75), 0,
			HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 22.0)
	if _vestida_de_radio:
		# Quanto falta para a linha passar sozinha.
		var linha: String = linhas[_linha]
		var total := LEITURA_MINIMA + LEITURA_POR_LETRA * linha.length()
		var escrita := clampf(_letras / maxf(1.0, float(linha.length())), 0.0, 1.0)
		var lida := clampf(_lendo / total, 0.0, 1.0)
		# Debaixo do texto, na largura dele (o retrato vai ate o pe da caixa).
		var coluna := _texto.get_global_rect()
		var trilho := Rect2(coluna.position.x, r.end.y - 8.0, coluna.size.x, 3.0)
		t.draw_rect(trilho, Color(Interface.RADIO, 0.16))
		# Enquanto escreve, a barra enche; depois, esvazia ate a linha passar.
		var cheia := escrita if escrita < 1.0 else 1.0 - lida
		t.draw_rect(Rect2(trilho.position, Vector2(trilho.size.x * cheia, trilho.size.y)), Color(Interface.RADIO, 0.85))
	else:
		# A tecla que avanca, piscando quando a linha esta inteira.
		var inteira := not _falando()
		var pisca := 1.0 if not inteira else 0.65 + 0.35 * sin(_tempo * 6.0)
		var rotulo := "continuar" if _linha + 1 < linhas.size() else "fechar"
		var largura := Interface.largura_do_texto(rotulo, 14)
		var x := r.end.x - 22.0 - largura
		Interface.texto(t, Vector2(x, r.end.y - 31.0), rotulo, 14, Color(Interface.CREME, 0.6 + 0.4 * pisca), 0)
		Interface.tecla(t, Vector2(x - 30.0, r.end.y - 33.0), "E", 13, Color(Interface.AMBAR_CLARO, pisca))
