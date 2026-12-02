extends Node
## Ferramenta. Confere os detalhes da rua (rua/detalhes_da_rua.gd). Roda
## headless e sai com 0 (passou) ou 1.
##
##  1. **Nenhum poste no asfalto** (02/12/2026; o Joao, jogando: "tem um poste
##     no meio da rua"). O poste vai para a calcada do lado do guia dele, a um
##     palmo do meio-fio do eixo de rua mais perto - e numa esquina esse lugar
##     caia no asfalto da outra rua, ou na curva do meio-fio. O pe do poste, e
##     um passo para cada lado dele, tem que estar fora do asfalto.
##  2. O que foi posto a mao na calcada (placa, orelhao, lixeira) tambem.

const Detalhes := preload("res://rua/detalhes_da_rua.gd")
const Mapa := preload("res://rua/mapa.gd")

## Quanto em volta do pe tem que estar fora do asfalto (o poste tem 8 px).
const FOLGA := 6.0

var _falhas := 0

func _ready() -> void:
	print("1. os postes")
	var postes := 0
	for fileira in Detalhes.postes():
		for p in fileira:
			postes += 1
			var onde := _no_asfalto(p)
			if onde != "":
				_erro("o poste em %s esta no asfalto (%s)" % [p, onde])
	print("  %d postes conferidos" % postes)

	print("2. o que fica solto na calcada")
	var soltos := 0
	for coisa in Detalhes.NA_RUA:
		soltos += 1
		var p := Detalhes.fora_do_asfalto(Mapa.ponto_do_png(coisa["png"]))
		if Detalhes.classe_em(p) == "asfalto":
			_erro("%s em %s esta no asfalto" % [coisa["tipo"], p])
	print("  %d coisas conferidas" % soltos)

	print("PASSOU" if _falhas == 0 else "FALHOU: %d" % _falhas)
	get_tree().quit(0 if _falhas == 0 else 1)

## "" se o pe do poste em `p` esta fora do asfalto; senao, de que lado encosta.
func _no_asfalto(p: Vector2) -> String:
	var lados := { "no pe": Vector2.ZERO, "a oeste": Vector2(-FOLGA, 0.0), "a leste": Vector2(FOLGA, 0.0),
		"ao norte": Vector2(0.0, -FOLGA), "ao sul": Vector2(0.0, FOLGA) }
	for nome in lados:
		if Detalhes.classe_em(p + lados[nome]) == "asfalto":
			return nome
	return ""

func _erro(texto: String) -> void:
	_falhas += 1
	print("  FALHA: " + texto)
