extends CanvasLayer
## A mochila aberta: a tela onde o jogador ve o que carrega - os itens de
## missao na mochila, e as armas, as balas, a pedra e a garrafa no cinto - e
## decide se larga algum item.
##
## **Tab abre e fecha. W/S ou A/D escolhem, E larga no chao.**
##
## Nasceu em 15/09/2026 como a tela da escolha de carga, com 12 vagas e loot
## de todo tipo. De 30/09 a 30/11/2026 a mochila so carregava documento; desde
## entao, os itens das missoes da campanha (ver rua/mochila.gd). A tela
## continua existindo pelo que ela faz de unico - largar uma coisa no chao e
## pegar de volta depois, que com a melancia e a saida de quem precisa das
## maos - e pelo cinto, que e onde as armas e as balas aparecem.
##
## **Desenhada desde 01/12/2026** (Joao, jogando: "quero uma hud [...] muito
## mais bonita e visual, e mesma coisa com o inventario"). Era uma lista de
## texto. Agora e o desenho que os inventarios de jogo de sobrevivencia usam
## (a maleta do Resident Evil 4 e a referencia: a coisa e a figura dela, numa
## grade, com a ficha do que esta escolhido ao lado): slots com o icone de cada
## item, o cinto embaixo com o sprite de cada arma e as balas por calibre, e a
## direita a ficha do que esta escolhido - o que e, para que serve, e as
## barras de dano, alcance e barulho da arma. Com a receita do doutor
## conhecida, a faixa de baixo mostra os tres ingredientes e onde esta cada um.
##
## ## O mundo nao para
##
## **Nao existe pausa aqui, e e a decisao de desenho desta tela.** O relogio do
## dia corre, o zumbi anda, a noite chega. O jogador fica parado enquanto
## escolhe - nao anda, nao vascula, nao atira - e o toque do zumbi fecha a tela
## na hora, igual ao vasculho que se interrompe.
##
## ## Quem sabe que ela esta aberta
##
## O `aberta` e estatico, e os tres que precisam dele leem direto da classe: o
## jogador (para nao andar), o vasculhavel (para o mesmo E nao vasculhar junto)
## e a pistola (para nao atirar). Nenhum dos tres precisa conhecer esta cena, e
## ninguem procura node em grupo a cada quadro.

const Mochila := preload("res://rua/mochila.gd")
## So para os nomes das municoes no cinto.
const Construcao := preload("res://rua/construcao.gd")
const Interface := preload("res://rua/interface.gd")

## O painel, no meio da tela.
const TAMANHO := Vector2(872.0, 440.0)
## A grade da mochila: quantos slots por linha e o lado de cada um.
const SLOTS_POR_LINHA := 6
const LADO_DO_SLOT := 72.0
const ENTRE_SLOTS := 8.0
## A coluna da ficha, a direita.
const LARGURA_DA_FICHA := 296.0
## O cinto: quantas armas e quantos slots contados (balas, pedra, garrafa)
## por linha. Passou disso, o cinto ganha outra linha e o painel cresce
## (01/12/2026: com as oito armas e os seis calibres a fila unica passava por
## baixo da ficha e saia do painel).
const ARMAS_POR_LINHA := 3
const CONTADOS_POR_LINHA := 6
const LARGURA_DA_ARMA := 162.0
const ALTURA_DO_CINTO := 54.0
const ENTRE_LINHAS_DO_CINTO := 6.0

## O que a ficha diz de cada item de missao: [o que e, para que serve]. Texto
## de jogo, escrito como versao final (01/12/2026); o que nao esta aqui sai
## com o texto de SOBRE_QUALQUER.
const SOBRE := {
	"pepperoni": [
		"Um pepperoni inteiro, ainda na embalagem. O Antônio fala dele como quem fala de remédio.",
		"Entregue ao Antônio, no portão dele."],
	"antiácido": [
		"Um vidro de antiácido, do pouco que sobrou nas prateleiras da Farmácia.",
		"Leve ao portão do Antônio. O pepperoni não caiu bem."],
	"água benta": [
		"Um frasco de água benta da igreja. Os fiéis continuam lá dentro.",
		"Ingrediente da cura. Só vale depois de entrar em casa com você."],
	"cachaça": [
		"A garrafa que o Zé guardava atrás do balcão. Ele não entregou de bom grado.",
		"Ingrediente da cura. Só vale depois de entrar em casa com você."],
	"melancia": [
		"Inteira, e pesa. Com ela nos braços você não corre nem usa as mãos.",
		"Ingrediente da cura. Precisou das mãos? Largue no chão e pegue de volta depois."],
	"cura": [
		"O frasco que o doutor preparou. Cheira a cachaça e a melancia.",
		"Leve para casa e dê a ela."],
}
const SOBRE_QUALQUER := ["Uma coisa que alguém pediu.", "Leve a quem pediu."]

const SOBRE_O_ARREMESSO := {
	"pedra": [
		"Uma pedra do tamanho da mão.",
		"Jogue longe de você: o zumbi vai ver o barulho. É discreta, chama só quem está perto de onde ela cai."],
	"garrafa": [
		"Uma garrafa vazia.",
		"Quebra onde cai e chama os zumbis de bem mais longe que a pedra."],
}

const NOME_DA_CLASSE := {
	"curta": "Arma curta", "escopeta": "Escopeta", "submetralhadora": "Carabina", "fuzil": "Fuzil",
}

@onready var _painel := $Painel as Control

## Se a tela esta aberta agora. Ver o cabecalho: e estatica de proposito.
static var aberta := false

## Qual entrada esta escolhida, no indice de `_entradas()`. **As primeiras sao
## os itens da mochila, na ordem de `Mochila.tudo()`** - entao, com a escolha
## num item, este numero e o indice que `largar()` espera.
var _escolhida := 0

## O que saiu na ultima vez, so para o rodape poder dizer o que caiu no chao.
## Sem isso, largar e a tela mudando sozinha sem ninguem explicar o que houve.
var _ultimo_largado := ""

var _mochila: Mochila
var _tela: Control
var _tempo := 0.0
var _desde_que_abriu := 0.0
var _sprites := {}

func _ready() -> void:
	# Estatica sobrevive a troca de cena, e a cena anterior pode ter morrido com
	# a tela aberta - ao amanhecer na rua, por exemplo.
	aberta = false
	_painel.visible = false
	_mochila = get_tree().get_first_node_in_group("mochila") as Mochila
	_tela = Control.new()
	_tela.name = "Desenho"
	_tela.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tela.draw.connect(_desenhar)
	_painel.add_child(_tela)

	# Quem apanha para de arrumar a mochila. Mesma regra do vasculho, e pelo
	# mesmo sinal: o jogador e a coisa que os dois lados conhecem.
	var jogador := get_tree().get_first_node_in_group("jogador")
	if jogador != null and jogador.has_signal("atingido"):
		jogador.atingido.connect(_ao_ser_atingido)

func _exit_tree() -> void:
	aberta = false

func _process(delta: float) -> void:
	if not aberta:
		return
	_tempo += delta
	_desde_que_abriu += delta
	_tela.modulate.a = 0.4 + 0.6 * clampf(_desde_que_abriu / 0.12, 0.0, 1.0)
	_tela.queue_redraw()

func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("mochila"):
		_virar()
		return
	if not aberta:
		return

	if evento.is_action_pressed("ui_cancel"):
		_fechar()
	elif evento.is_action_pressed("andar_cima") or evento.is_action_pressed("andar_esquerda"):
		_mover(-1)
	elif evento.is_action_pressed("andar_baixo") or evento.is_action_pressed("andar_direita"):
		_mover(1)
	elif evento.is_action_pressed("vasculhar") or evento.is_action_pressed("ui_accept"):
		_largar()

func _virar() -> void:
	if aberta:
		_fechar()
	else:
		_abrir()

func _abrir() -> void:
	if _mochila == null:
		return
	aberta = true
	_escolhida = 0
	_ultimo_largado = ""
	_desde_que_abriu = 0.0
	_tela.modulate.a = 0.4
	_painel.visible = true
	_tela.queue_redraw()

func _fechar() -> void:
	aberta = false
	_painel.visible = false

func _ao_ser_atingido() -> void:
	if aberta:
		_fechar()

func _mover(passo: int) -> void:
	var quantas := _entradas().size()
	if quantas == 0:
		return
	_escolhida = wrapi(_escolhida + passo, 0, quantas)
	_tela.queue_redraw()

## Tira da mochila o item escolhido. **Quem poe no chao e o cenario**, que
## escuta o sinal `largou` - esta tela nao conhece o mundo. O que esta no
## cinto nao se larga: com a escolha numa arma ou numa bala, o E nao faz nada.
func _largar() -> void:
	if _mochila == null or _escolhida >= _mochila.quantos():
		return
	var achado := _mochila.largar(_escolhida)
	if achado.is_empty():
		return

	_ultimo_largado = achado
	_escolhida = clampi(_escolhida, 0, maxi(0, _entradas().size() - 1))
	_tela.queue_redraw()

# ---------------------------------------------------------------- o que ha

## Tudo o que a tela mostra, na ordem em que a escolha anda: primeiro os itens
## da mochila (na ordem de `Mochila.tudo()`, que e a que `largar()` indexa),
## depois o cinto - as armas, as balas de cada calibre, a pedra e a garrafa.
## Cada entrada e { "tipo", "nome" } e, quando conta, "quantas" e "calibre".
func _entradas() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	if _mochila != null:
		for item in _mochila.tudo():
			lista.append({ "tipo": "item", "nome": item })
	for arma in _armas():
		lista.append({ "tipo": "arma", "nome": arma })
	for calibre in Travessia.balas:
		var quantas: int = Travessia.balas[calibre]
		if quantas > 0:
			lista.append({ "tipo": "municao", "nome": Construcao.MUNICOES[calibre], "calibre": calibre, "quantas": quantas })
	for qual in Travessia.ARREMESSAVEIS:
		var quantos := int(Travessia.arremessaveis.get(qual, 0))
		if quantos > 0:
			lista.append({ "tipo": "arremessavel", "nome": qual, "quantas": quantos })
	return lista

## As armas que ele tem (30/11/2026: arma se ganha em missao, e o Q troca
## entre elas). Desarmado (o dia 1 do tutorial), nenhuma.
func _armas() -> Array[String]:
	var armas: Array[String] = []
	if not Travessia.armado:
		return armas
	for arma in Travessia.armas:
		armas.append(arma)
	if not Travessia.arma in armas:
		armas.append(Travessia.arma)
	return armas

func _linha_do_titulo() -> String:
	var quantos := _mochila.quantos()
	if quantos == 0:
		return "MOCHILA   vazia"
	return "MOCHILA   %d ite%s" % [quantos, "m" if quantos == 1 else "ns"]

## Os itens da mochila em palavras, um por linha - a tela em texto, que a
## ferramenta de conferencia le (rua/conferir_mochila.gd).
func _texto_da_lista() -> String:
	var tudo := _mochila.tudo()
	if tudo.is_empty():
		return "vazia — você não está carregando nada"
	return "\n".join(tudo)

# ------------------------------------------------------------------- a tela

func _sprite_da_arma(nome: String) -> Texture2D:
	if not _sprites.has(nome):
		var ficha: Dictionary = Travessia.Arma.ARMAS.get(nome, {})
		var caminho := "%s%s.png" % [Travessia.Arma.PASTA_DOS_DESENHOS, ficha.get("desenho", "")]
		_sprites[nome] = load(caminho) if ResourceLoader.exists(caminho) else null
	return _sprites[nome]

func _desenhar() -> void:
	if _mochila == null:
		return
	var t := _tela
	var tela := t.size
	# Entra crescendo um nada, em um decimo de segundo.
	var entrada := clampf(_desde_que_abriu / 0.12, 0.0, 1.0)
	var escala := 0.96 + 0.04 * entrada
	# Com o radio falando (a caixa dele ocupa o pe da tela e o jogo nao para), o
	# painel sobe para caber inteiro em cima dela.
	var entradas := _entradas()
	_escolhida = clampi(_escolhida, 0, maxi(0, entradas.size() - 1))
	var tamanho := tamanho_do_painel(entradas)
	var centro := tela / 2.0
	if _o_radio_esta_falando():
		centro.y = 6.0 + tamanho.y / 2.0
	t.draw_set_transform(centro, 0.0, Vector2(escala, escala))
	var p := Rect2(-tamanho / 2.0, tamanho)
	Interface.painel(t, p, Interface.FUNDO_FORTE, Color(Interface.CREME, 0.28), 1, 10, 14)
	# A faixa ambar de cima.
	Interface.painel(t, Rect2(p.position, Vector2(p.size.x, 5.0)), Color(Interface.AMBAR, 0.85), Color(0, 0, 0, 0), 0, 3)

	# O cabecalho.
	Interface.icone(t, "mochila", p.position + Vector2(22.0, 13.0), 3.0)
	Interface.texto(t, p.position + Vector2(80.0, 12.0), "MOCHILA", 24, Interface.AMBAR, 0)
	var quantos := _mochila.quantos()
	var conta := "vazia" if quantos == 0 else "%d ite%s de missão" % [quantos, "m" if quantos == 1 else "ns"]
	Interface.texto(t, p.position + Vector2(82.0, 43.0), conta, 13, Interface.APAGADO, 0)
	var nota := "o dia continua correndo enquanto você escolhe"
	var largura_da_nota := Interface.largura_do_texto(nota, 12)
	Interface.texto(t, Vector2(p.end.x - 24.0 - largura_da_nota, p.position.y + 26.0), nota, 12, Interface.APAGADO, 0)
	Interface.icone(t, "sol", Vector2(p.end.x - 24.0 - largura_da_nota - 22.0, p.position.y + 24.0), 1.0)

	var x := p.position.x + 24.0
	var largura := p.size.x - 48.0 - LARGURA_DA_FICHA - 20.0
	var y := p.position.y + 74.0

	# A mochila: os itens de missao.
	_rotulo(Vector2(x, y), "NA MOCHILA", "fica na rua se você não voltar pela porta de casa", largura)
	y += 20.0
	var slots := maxi(SLOTS_POR_LINHA, int(ceil(quantos / float(SLOTS_POR_LINHA))) * SLOTS_POR_LINHA)
	for i in slots:
		var r := Rect2(x + (i % SLOTS_POR_LINHA) * (LADO_DO_SLOT + ENTRE_SLOTS),
			y + (i / SLOTS_POR_LINHA) * (LADO_DO_SLOT + ENTRE_SLOTS), LADO_DO_SLOT, LADO_DO_SLOT)
		if i < quantos:
			_slot_do_item(r, entradas[i]["nome"], i == _escolhida)
		else:
			Interface.painel(t, r, Color(0.0, 0.0, 0.0, 0.28), Color(Interface.CREME, 0.1), 1, 6)
	y += (slots / SLOTS_POR_LINHA) * (LADO_DO_SLOT + ENTRE_SLOTS) + 4.0

	# O cinto: as armas numa linha, as balas e o que se joga na outra.
	_rotulo(Vector2(x, y), "NO CINTO", "não ocupa vaga e não se perde", largura)
	y += 20.0
	var passo_y := ALTURA_DO_CINTO + ENTRE_LINHAS_DO_CINTO
	var n := 0
	for i in range(quantos, entradas.size()):
		var entrada_i: Dictionary = entradas[i]
		if entrada_i["tipo"] != "arma":
			continue
		var r := Rect2(x + (n % ARMAS_POR_LINHA) * (LARGURA_DA_ARMA + ENTRE_SLOTS),
			y + (n / ARMAS_POR_LINHA) * passo_y, LARGURA_DA_ARMA, ALTURA_DO_CINTO)
		_slot_da_arma(r, entrada_i["nome"], i == _escolhida)
		n += 1
	if n == 0:
		Interface.texto(t, Vector2(x, y + 20.0), "sem arma", 13, Interface.ESCURO, 0)
	y += _linhas(n, ARMAS_POR_LINHA) * passo_y
	n = 0
	for i in range(quantos, entradas.size()):
		var entrada_i: Dictionary = entradas[i]
		if entrada_i["tipo"] == "arma":
			continue
		var r := Rect2(x + (n % CONTADOS_POR_LINHA) * (LADO_DO_SLOT + ENTRE_SLOTS),
			y + (n / CONTADOS_POR_LINHA) * passo_y, LADO_DO_SLOT, ALTURA_DO_CINTO)
		_slot_contado(r, entrada_i, i == _escolhida)
		n += 1
	if n == 0:
		Interface.texto(t, Vector2(x, y + 20.0), "sem balas, sem pedra, sem garrafa", 13, Interface.ESCURO, 0)
	y += _linhas(n, CONTADOS_POR_LINHA) * passo_y + 4.0

	_desenhar_a_receita(Vector2(x, y), largura)

	# A ficha do que esta escolhido.
	var ficha := Rect2(p.end.x - 24.0 - LARGURA_DA_FICHA, p.position.y + 74.0, LARGURA_DA_FICHA, p.size.y - 74.0 - 52.0)
	if entradas.is_empty():
		Interface.painel(t, ficha, Color(0.0, 0.0, 0.0, 0.3), Color(Interface.CREME, 0.12), 1, 8)
		Interface.paragrafo(t, ficha.position + Vector2(18.0, 24.0), "Você não está carregando nada.", ficha.size.x - 36.0, 14, Interface.APAGADO)
	else:
		_desenhar_a_ficha(ficha, entradas[_escolhida])

	_desenhar_o_rodape(p)
	t.draw_set_transform(Vector2.ZERO)

## Quantas linhas `quantos` slots ocupam, `por_linha` em cada (uma, no minimo:
## a linha vazia tambem tem altura).
static func _linhas(quantos: int, por_linha: int) -> int:
	return maxi(1, ceili(quantos / float(por_linha)))

## O tamanho do painel para o que ha para mostrar: o de sempre (TAMANHO) mais
## o que as linhas a mais da mochila e do cinto pedirem. Na campanha (ate
## seis itens, duas armas, dois calibres, pedra e garrafa) e sempre o TAMANHO.
func tamanho_do_painel(entradas: Array[Dictionary]) -> Vector2:
	var itens := 0
	var armas := 0
	var contados := 0
	for entrada in entradas:
		match String(entrada["tipo"]):
			"item": itens += 1
			"arma": armas += 1
			_: contados += 1
	var a_mais := (_linhas(itens, SLOTS_POR_LINHA) - 1) * (LADO_DO_SLOT + ENTRE_SLOTS)
	a_mais += (_linhas(armas, ARMAS_POR_LINHA) - 1 + _linhas(contados, CONTADOS_POR_LINHA) - 1) * (ALTURA_DO_CINTO + ENTRE_LINHAS_DO_CINTO)
	return TAMANHO + Vector2(0.0, a_mais)

## O titulo de uma parte ("NA MOCHILA") e, em letra apagada, a regra dela.
func _rotulo(onde: Vector2, titulo: String, regra: String, largura: float) -> void:
	var fim := onde.x + Interface.texto(_tela, onde, titulo, 12, Interface.AMBAR, 0)
	Interface.texto(_tela, Vector2(fim + 10.0, onde.y + 1.0), regra, 11, Interface.ESCURO.lightened(0.25), 0)
	_tela.draw_line(Vector2(onde.x, onde.y + 18.0), Vector2(onde.x + largura, onde.y + 18.0), Color(Interface.CREME, 0.12), 1.0)

func _slot_do_item(r: Rect2, item: String, escolhido: bool) -> void:
	var t := _tela
	Interface.slot(t, r, escolhido)
	if not escolhido:
		# Item de missao tem a moldura ambar mesmo sem estar escolhido: mais fina.
		Interface.painel(t, r, Color(0, 0, 0, 0), Color(Interface.AMBAR, 0.45), 1, 6)
	Interface.icone_do_item(t, item, r.position + Vector2((r.size.x - 48.0) / 2.0, 6.0), 3.0)
	Interface.texto(t, Vector2(r.position.x + 2.0, r.end.y - 19.0), item, 11,
		Interface.AMBAR_CLARO if escolhido else Interface.AMBAR, 2, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 4.0)

func _slot_da_arma(r: Rect2, arma: String, escolhido: bool) -> void:
	var t := _tela
	Interface.slot(t, r, escolhido, Interface.CREME)
	Interface.pixel_em(t, _sprite_da_arma(arma), Rect2(r.position + Vector2(6.0, 18.0), Vector2(r.size.x - 12.0, 32.0)), Color.WHITE, 4.0)
	Interface.texto(t, r.position + Vector2(8.0, 4.0), arma, 11, Interface.CREME if escolhido else Interface.APAGADO, 0)
	if arma == Travessia.arma and Travessia.na_mao == "arma":
		var etiqueta := "na mão"
		var largura := Interface.largura_do_texto(etiqueta, 10) + 10.0
		Interface.painel(t, Rect2(r.end.x - largura - 4.0, r.position.y + 4.0, largura, 15.0), Color(Interface.AMBAR, 0.9), Color(0, 0, 0, 0), 0, 7)
		Interface.texto(t, Vector2(r.end.x - largura + 1.0, r.position.y + 4.0), etiqueta, 10, Color("1a1512"), 0)

## As balas de um calibre, a pedra ou a garrafa: o icone e quantas.
func _slot_contado(r: Rect2, entrada: Dictionary, escolhido: bool) -> void:
	var t := _tela
	Interface.slot(t, r, escolhido, Interface.CREME)
	var icone := String(entrada["nome"])
	var legenda := icone
	if entrada["tipo"] == "municao":
		icone = "cartucho" if entrada["calibre"] == "12" else "bala"
		legenda = String(entrada["calibre"])
	Interface.icone(t, icone, r.position + Vector2(6.0, 5.0), 2.0)
	Interface.texto(t, Vector2(r.position.x, r.position.y + 10.0), "×%d" % int(entrada["quantas"]), 15,
		Interface.CREME, 2, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 8.0)
	Interface.texto(t, Vector2(r.position.x, r.end.y - 19.0), legenda, 11,
		Interface.CREME if escolhido else Interface.APAGADO, 0, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)

## A receita do doutor, quando ja e conhecida: os tres ingredientes e onde
## esta cada um. E a mesma conta da HUD da rua (rua/hud.gd).
func _desenhar_a_receita(onde: Vector2, largura: float) -> void:
	var t := _tela
	var indice := Travessia.MISSOES.find(Travessia.campanha)
	var conhecida := indice >= 0 and indice >= Travessia.MISSOES.find("agua_benta")
	var com_a_cura := Travessia.tem_a_cura or _mochila.tem(Travessia.CURA)
	if not conhecida and not com_a_cura:
		return
	_rotulo(onde, "A RECEITA DO DOUTOR", "só conta o que já entrou em casa", largura)
	var x := onde.x
	var y := onde.y + 22.0
	var passo := largura / 3.0
	for ingrediente in Travessia.INGREDIENTES:
		var r := Rect2(x, y, 40.0, 40.0)
		var estado := "falta"
		var cor := Interface.ESCURO.lightened(0.2)
		if com_a_cura or (Travessia.campanha == "entrega" and not Travessia.tem_os_ingredientes()):
			estado = "com o doutor" if not com_a_cura else "na cura"
			cor = Interface.VERDE
		elif ingrediente in Travessia.ingredientes:
			estado = "em casa"
			cor = Interface.VERDE
		elif _mochila.tem(ingrediente):
			estado = "na mochila"
			cor = Interface.AMBAR
		if estado == "falta":
			Interface.painel(t, r, Color(0.0, 0.0, 0.0, 0.4), Color(Interface.APAGADO, 0.3), 1, 6)
			Interface.icone_do_item(t, ingrediente, r.position + Vector2(4.0, 4.0), 2.0, Color(0.5, 0.47, 0.44, 0.8))
		else:
			Interface.painel(t, r, Interface.FUNDO_CLARO, cor, 2, 6)
			Interface.icone_do_item(t, ingrediente, r.position + Vector2(4.0, 4.0), 2.0)
		Interface.texto(t, Vector2(x + 48.0, y + 3.0), ingrediente, 13, Interface.CREME if estado != "falta" else Interface.APAGADO, 0)
		Interface.texto(t, Vector2(x + 48.0, y + 21.0), estado, 11, cor, 0)
		x += passo

## A ficha: a figura grande, o nome, o tipo, o que e e para que serve.
func _desenhar_a_ficha(r: Rect2, entrada: Dictionary) -> void:
	var t := _tela
	var tipo := String(entrada["tipo"])
	var nome := String(entrada["nome"])
	var cor := Interface.AMBAR if tipo == "item" else Interface.CREME
	Interface.painel(t, r, Color(0.0, 0.0, 0.0, 0.34), Color(cor, 0.35), 1, 8)
	var dentro := r.grow(-16.0)
	var y := dentro.position.y

	# A figura.
	var quadro := Rect2(dentro.position.x + (dentro.size.x - 72.0) / 2.0, y, 72.0, 72.0)
	if tipo == "arma":
		# O desenho da arma e comprido e baixo (ate 46 x 11 px desde
		# 01/12/2026): no quadro quadrado a arma longa saia em escala 1, um
		# risco. O quadro dela e largo, e a longa cabe em escala 4.
		quadro = Rect2(dentro.position.x + (dentro.size.x - 208.0) / 2.0, y, 208.0, 58.0)
	var pulso := 0.5 + 0.5 * sin(_tempo * 2.5)
	Interface.painel(t, quadro, Interface.FUNDO_CLARO, Color(cor, 0.45 + 0.3 * pulso), 2, 8)
	match tipo:
		"arma":
			Interface.pixel_em(t, _sprite_da_arma(nome), quadro.grow(-6.0), Color.WHITE, 4.0)
		"municao":
			Interface.icone(t, "cartucho" if entrada["calibre"] == "12" else "bala", quadro.position + Vector2(4.0, 4.0), 4.0)
		_:
			Interface.icone_do_item(t, nome, quadro.position + Vector2(4.0, 4.0), 4.0)
	y += quadro.size.y + 8.0

	# O nome e o tipo.
	var titulo := nome.capitalize() if tipo != "arma" else nome
	Interface.texto(t, Vector2(dentro.position.x, y), titulo, 20, Interface.CREME, 0, HORIZONTAL_ALIGNMENT_CENTER, dentro.size.x)
	y += 25.0
	var etiqueta := {
		"item": "ITEM DE MISSÃO", "arma": "ARMA", "municao": "MUNIÇÃO", "arremessavel": "PARA JOGAR",
	}[tipo] as String
	if entrada.has("quantas"):
		etiqueta += "  ×%d" % int(entrada["quantas"])
	var largura_da_etiqueta := Interface.largura_do_texto(etiqueta, 11) + 18.0
	var pilula := Rect2(dentro.position.x + (dentro.size.x - largura_da_etiqueta) / 2.0, y, largura_da_etiqueta, 19.0)
	Interface.painel(t, pilula, Color(cor, 0.16), Color(cor, 0.7), 1, 9)
	Interface.texto(t, pilula.position + Vector2(9.0, 2.0), etiqueta, 11, cor, 0)
	y += 26.0

	var sobre := _sobre(entrada)
	y += Interface.paragrafo(t, Vector2(dentro.position.x, y), sobre[0], dentro.size.x, 14, Interface.CREME) + 10.0
	if tipo == "arma":
		y = _barras_da_arma(Vector2(dentro.position.x, y), dentro.size.x, nome) + 6.0
	y += Interface.paragrafo(t, Vector2(dentro.position.x, y), sobre[1], dentro.size.x, 13, Color(cor, 0.95)) + 8.0

	# O que o E faz com isto.
	var base := r.end.y - 34.0
	t.draw_line(Vector2(dentro.position.x, base - 8.0), Vector2(dentro.end.x, base - 8.0), Color(Interface.CREME, 0.12), 1.0)
	if tipo == "item":
		var fim := dentro.position.x + Interface.tecla(t, Vector2(dentro.position.x, base), "E", 12, Interface.AMBAR_CLARO)
		Interface.texto(t, Vector2(fim + 8.0, base + 2.0), "largar no chão", 13, Interface.AMBAR_CLARO, 0)
	else:
		Interface.texto(t, Vector2(dentro.position.x, base + 2.0), "fica no cinto: não se larga", 12, Interface.APAGADO, 0)

## O texto da ficha de uma entrada: [o que e, para que serve].
func _sobre(entrada: Dictionary) -> Array:
	var nome := String(entrada["nome"])
	match String(entrada["tipo"]):
		"item":
			return SOBRE.get(nome, SOBRE_QUALQUER)
		"arremessavel":
			return SOBRE_O_ARREMESSO.get(nome, SOBRE_QUALQUER)
		"arma":
			var ficha: Dictionary = Travessia.Arma.ARMAS.get(nome, {})
			var classe: String = NOME_DA_CLASSE.get(ficha.get("classe", ""), "Arma")
			var o_que := "%s. Usa %s." % [classe, Construcao.MUNICOES.get(ficha.get("municao", ""), "bala")]
			if int(ficha.get("projeteis", 1)) > 1:
				o_que += " Cada tiro espalha %d chumbos." % int(ficha["projeteis"])
			# Uma linha so: com as barras, a ficha da escopeta (que tem a linha
			# dos chumbos) passava do pe do quadro. A tecla Q esta no slot da HUD.
			return [o_que, "Todo zumbi que ouvir o tiro vem ver."]
		_:
			var armas := PackedStringArray()
			for arma in _armas():
				if Travessia.Arma.ARMAS.get(arma, {}).get("municao", "") == entrada.get("calibre", ""):
					armas.append(arma)
			var de_quem := "Nenhuma arma sua usa este calibre." if armas.is_empty() else "Munição de: %s." % ", ".join(armas)
			return [de_quem, "O vasculho rende uma caixinha por vez. Bala gasta não volta."]

## Dano, alcance e barulho da arma, cada um contra a maior das oito.
func _barras_da_arma(onde: Vector2, largura: float, nome: String) -> float:
	var t := _tela
	var ficha: Dictionary = Travessia.Arma.ARMAS.get(nome, {})
	var maior := { "dano": 1.0, "alcance": 1.0, "estrondo": 1.0 }
	for outra in Travessia.Arma.ARMAS.values():
		maior["dano"] = maxf(maior["dano"], float(outra["dano"]) * float(outra["projeteis"]))
		maior["alcance"] = maxf(maior["alcance"], float(outra["alcance"]))
		maior["estrondo"] = maxf(maior["estrondo"], float(outra["estrondo"]))
	var linhas := [
		["dano", float(ficha.get("dano", 0.0)) * float(ficha.get("projeteis", 1)) / float(maior["dano"]), Interface.VERMELHO_CLARO],
		["alcance", float(ficha.get("alcance", 0.0)) / float(maior["alcance"]), Interface.AZUL],
		["barulho", float(ficha.get("estrondo", 0.0)) / float(maior["estrondo"]), Interface.AMBAR],
	]
	var y := onde.y
	for linha in linhas:
		Interface.texto(t, Vector2(onde.x, y), String(linha[0]), 11, Interface.APAGADO, 0)
		var trilha := Rect2(onde.x + 58.0, y + 4.0, largura - 58.0, 8.0)
		t.draw_rect(trilha, Color(0.0, 0.0, 0.0, 0.55))
		t.draw_rect(Rect2(trilha.position, Vector2(trilha.size.x * clampf(float(linha[1]), 0.0, 1.0), trilha.size.y)), linha[2] as Color)
		y += 17.0
	return y

## O rodape: o que acabou de cair no chao, e as teclas.
func _desenhar_o_rodape(p: Rect2) -> void:
	var t := _tela
	var y := p.end.y - 32.0
	t.draw_line(Vector2(p.position.x + 24.0, y - 10.0), Vector2(p.end.x - 24.0, y - 10.0), Color(Interface.CREME, 0.12), 1.0)
	var x := p.position.x + 24.0
	for par in [["W", ""], ["S", "escolher"], ["E", "largar no chão"], ["Tab", "fechar"]]:
		x += Interface.tecla(t, Vector2(x, y), String(par[0]), 12) + 6.0
		if par[1] != "":
			x += Interface.texto(t, Vector2(x, y + 2.0), String(par[1]), 13, Interface.APAGADO, 0) + 18.0
	if not _ultimo_largado.is_empty():
		var aviso := "largou: %s — está no chão, aos seus pés" % _ultimo_largado
		Interface.texto(t, Vector2(p.position.x, y + 2.0), aviso, 13, Interface.AMBAR_CLARO, 0,
			HORIZONTAL_ALIGNMENT_RIGHT, p.size.x - 24.0)

## Se a caixa de fala esta na tela com uma fala de radio (rua/caixa_de_fala.gd).
func _o_radio_esta_falando() -> bool:
	var pai := get_parent()
	var caixa := pai.get_node_or_null("CaixaDeFala") if pai != null else null
	return caixa != null and caixa.has_method("na_tela") and caixa.na_tela()
