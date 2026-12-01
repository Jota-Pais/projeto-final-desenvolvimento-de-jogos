extends Node
## A mochila do dia: os itens de missao que voce esta **carregando agora**, na
## rua.
##
## Nao e o que a casa le, e a diferenca entre as duas e o preco da noite: **so
## entra em casa o que passou pela porta de casa.** Ser pego pelo amanhecer na
## rua deixa tudo na calcada - e e isso que faz o aviso das 19:00 valer algo em
## vez de ser enfeite.
##
## Ela nao sabe quem a enche: o movel emite `vasculhado`, e quem liga os dois e
## o cenario, igual ao relogio. E nao sabe quem a esvazia: quando o dia acaba
## ela le o Travessia.fim_do_dia e decide sozinha entregar ou perder.
##
## ## O que ela carrega (30/11/2026)
##
## **Os itens das missoes da campanha**: o antiacido do Antonio, a agua benta,
## a cachaca, a melancia, a cura. Tudo o que o vasculho rende e nao e bala
## (vai para o cinto) nem pedra ou garrafa (vao para a mao) entra aqui. Sem
## capacidade: a campanha pede uma coisa por dia, e vaga que nunca falta nao e
## regra. De 30/09 a 30/11/2026 so carregava os seis documentos da cura, que
## sairam do jogo a pedido do Joao.
##
## Esta no grupo "mochila", que e como a HUD e a campanha a acham.

const Construcao := preload("res://rua/construcao.gd")

## Emitido a cada coisa que o vasculho rendeu - item ou balas. A HUD nao
## precisa disto (le direto), mas o som e o "+1" na tela sao polimento e se
## penduram aqui.
signal guardou(achado: String)

## Emitido quando o jogador tira um item da mochila pela tela dela.
##
## **Ela nao sabe onde a coisa cai.** Quem escuta e o cenario, que poe uma
## pilha no chao aos pes do jogador - mesmo arranjo do `vasculhado` do movel:
## a mochila nao conhece o mundo, e o mundo nao mexe na mochila.
signal largou(achado: String)

## O que entrou hoje, pelo nome.
var itens: Array[String] = []

func _ready() -> void:
	Travessia.chegou_em_casa.connect(_ao_acabar_o_dia)

## Ligado pelo cenario no sinal `vasculhado` de cada movel.
##
## **Tira da lista o que levou** - e a lista e o proprio `achados` do movel, o
## mesmo objeto e nao uma copia. Balas vao para o cinto, pedra e garrafa para
## a mao, e o que sobra - o item da missao - vai para a mochila.
func ao_vasculhar(_rotulo: String, achados: Array[String]) -> void:
	_pegar_as_balas(achados)
	_pegar_os_arremessaveis(achados)
	_guardar_os_itens(achados)

## A pedra e a garrafa vao para a mao, como as balas para o cinto: sao
## equipamento contado (Travessia.arremessaveis, 21/10/2026).
func _pegar_os_arremessaveis(achados: Array[String]) -> void:
	var i := 0
	while i < achados.size():
		var achado: String = achados[i]
		if achado in Travessia.ARREMESSAVEIS:
			Travessia.guardar_arremessavel(achado)
			achados.remove_at(i)
			guardou.emit(achado)
		else:
			i += 1

## As balas saem da lista e **nao vao para a mochila**: sao equipamento, ficam
## no cinto, nao ocupam vaga e nao se perdem no dia que deu errado. Cada
## caixinha vai para o calibre dela (Travessia.balas; 05/10/2026).
func _pegar_as_balas(achados: Array[String]) -> void:
	var i := 0
	while i < achados.size():
		var achado: String = achados[i]
		if Construcao.e_municao(achado):
			Travessia.guardar_balas(Construcao.calibre_de(achado), Construcao.MUNICAO_POR_ACHADO)
			achados.remove_at(i)
			guardou.emit(achado)
		else:
			i += 1

## O que sobrou depois das balas e dos arremessaveis e item de missao.
func _guardar_os_itens(achados: Array[String]) -> void:
	while not achados.is_empty():
		guardar(achados.pop_front())

## Poe um item na mochila direto, sem vasculho - o que alguem entrega na mao
## (a cura do doutor) e o que sai de casa de manha (os tres ingredientes no
## dia da entrega).
func guardar(item: String) -> void:
	itens.append(item)
	guardou.emit(item)

## Se o item esta na mochila.
func tem(item: String) -> bool:
	return item in itens

## Tira um item sem deixa-lo no chao - o que se entrega a alguem. Devolve se
## havia.
func tirar(item: String) -> bool:
	var i := itens.find(item)
	if i < 0:
		return false
	itens.remove_at(i)
	return true

func quantos() -> int:
	return itens.size()

## Tudo o que esta dentro, na ordem em que a tela mostra - e a mesma ordem que
## largar() indexa, de proposito.
func tudo() -> Array[String]:
	return itens.duplicate()

## Tira da mochila o item da linha `qual` de tudo(), e avisa quem escuta.
##
## **Largar e permitido**, mesmo sendo o item da missao: o que cai, cai no
## chao e da para pegar de volta. E com a melancia, largar e a saida de quem
## precisa das maos (carregando ela nao se corre nem se atira).
func largar(qual: int) -> String:
	if qual < 0 or qual >= itens.size():
		return ""
	var achado := itens[qual]
	itens.remove_at(qual)
	largou.emit(achado)
	return achado

## O dia acabou. So entrega quem voltou pela porta de casa.
func _ao_acabar_o_dia() -> void:
	if Travessia.fim_do_dia == Travessia.FimDoDia.PELA_PORTA:
		Travessia.receber(itens)
		return
	print("Ficou na rua: %s" % ", ".join(itens))
	Travessia.perder_na_rua(itens)
