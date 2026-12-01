extends Node2D
## O doutor na rua (30/11/2026, a campanha): o Dr. Anderson Farias, parado
## dentro do hospital. Como o Antonio (rua/antonio.gd), nao anda nem fala por
## aqui - a conversa e a caixa de fala (rua/caixa_de_fala.gd), com o retrato
## dele, e quem decide quando e a campanha (rua/campanha.gd). Ele so vira para
## quem chega e, na cena da entrega, desliza ate a maca da esposa: a folha so
## tem o parado, e o trecho e de dois passos.
##
## **A arte e a da equipe**: o personagem da pasta `personagens/dr_AF` do Drive
## (jaqueta de couro marrom com gola de la, camiseta branca), levado para o
## boneco da rua. Enquanto a folha dele nao estiver em rua/arte/doutor/, o
## boneco usa a do Antonio com outra tinta, para a campanha rodar inteira sem
## o arquivo.

const Boneco := preload("res://rua/boneco.gd")
const FOLHA := "res://rua/arte/doutor/Doutor_rua-Idle.json"
const RETRATO := "res://rua/arte/doutor/retrato.png"
## A reserva, enquanto a arte dele nao chega.
const FOLHA_PROVISORIA := "res://rua/arte/antonio/Antonio_rua-Idle.json"
const RETRATO_PROVISORIO := "res://rua/arte/antonio/retrato.png"
## A tinta que separa o provisorio do Antonio de verdade.
const TINTA_DO_PROVISORIO := Color(0.82, 0.9, 1.0)

var _boneco: AnimatedSprite2D
var _olhando := Vector2.DOWN

## Se a folha do doutor ja esta no projeto (o JSON e o PNG importado).
static func tem_a_folha() -> bool:
	return FileAccess.file_exists(FOLHA) and ResourceLoader.exists(FOLHA.get_basename() + ".png")

## O retrato da caixa de fala: o dele, ou o do Antonio enquanto nao ha.
static func retrato() -> Texture2D:
	var caminho := RETRATO if ResourceLoader.exists(RETRATO) else RETRATO_PROVISORIO
	return load(caminho) as Texture2D

func _ready() -> void:
	_boneco = AnimatedSprite2D.new()
	_boneco.set_script(Boneco)
	var dele := tem_a_folha()
	_boneco.folha = FOLHA if dele else FOLHA_PROVISORIA
	_boneco.pe = 20.0
	add_child(_boneco)
	if not dele:
		_boneco.modulate = TINTA_DO_PROVISORIO
	_boneco.mostrar("parado", _olhando)

## Vira para um ponto do mundo, parado.
func olhar_para(ponto: Vector2) -> void:
	var para := ponto - global_position
	if para.length() > 1.0:
		_olhando = para.normalized()
		if _boneco != null:
			_boneco.mostrar("parado", _olhando)

## Vai ate `ponto` (mundo) em `segundos`, olhando para la - a cena da entrega,
## em que ele leva o Fabiano ate a maca. Espera-se com `await`.
func ir_ate(ponto: Vector2, segundos: float) -> void:
	olhar_para(ponto)
	var passo := create_tween()
	passo.tween_property(self, "global_position", ponto, segundos).set_trans(Tween.TRANS_SINE)
	await passo.finished
