extends Node
## A tecla de anotacao do playtest (30/11/2026; a ideia e de 16/10/2026, que o
## Joao aceitou: "uma tecla que salva captura, posicao, dia e hora do jogo
## numa pasta, para o retorno dele ser concreto").
##
## **F9** grava a tela como esta e acrescenta uma linha em `notas.txt` com o
## dia, a hora do jogo, a missao da campanha, a cena e onde o jogador esta - na
## pasta `anotacoes-zumbi` da Area de Trabalho. Quem joga aperta F9 no momento
## em que algo incomoda e segue jogando; depois, a pasta diz o que era, onde e
## quando.
##
## **So fica ligada em teste**: rodando pelo editor (build de debug) ou, no
## jogo exportado, quando existe um arquivo `anotar.txt` ao lado do `.exe`. No
## build que vai para o professor o arquivo nao vai junto, e o F9 nao faz nada.
##
## Autoload (project.godot): vale na rua, na casa e nas telas.

const TECLA := KEY_F9
const PASTA := "anotacoes-zumbi"
const SEGUNDOS_DO_AVISO := 1.2

var _ligada := false
var _pasta := ""
var _aviso: Label
var _quantas := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.get_name() == "headless":
		return
	var ao_lado := OS.get_executable_path().get_base_dir().path_join("anotar.txt")
	_ligada = OS.is_debug_build() or FileAccess.file_exists(ao_lado)
	if not _ligada:
		return
	_pasta = OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP).path_join(PASTA)
	var camada := CanvasLayer.new()
	camada.layer = 100
	add_child(camada)
	_aviso = Label.new()
	_aviso.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_aviso.offset_left = -260.0
	_aviso.offset_top = 8.0
	_aviso.offset_right = -10.0
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_aviso.add_theme_font_size_override("font_size", 14)
	_aviso.add_theme_color_override("font_color", Color("e8d6a8"))
	_aviso.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	_aviso.add_theme_constant_override("outline_size", 4)
	_aviso.modulate.a = 0.0
	camada.add_child(_aviso)

func _unhandled_key_input(evento: InputEvent) -> void:
	if not _ligada:
		return
	var tecla := evento as InputEventKey
	if tecla != null and tecla.pressed and not tecla.echo and tecla.keycode == TECLA:
		_anotar()

func _anotar() -> void:
	DirAccess.make_dir_recursive_absolute(_pasta)
	_quantas += 1
	# O aviso de uma anotacao anterior nao entra na captura desta.
	_aviso.modulate.a = 0.0
	await RenderingServer.frame_post_draw
	var quando := Time.get_datetime_string_from_system().replace(":", "-").replace("T", "_")
	var nome := "%s_%02d.png" % [quando, _quantas]
	var imagem := get_viewport().get_texture().get_image()
	imagem.save_png(_pasta.path_join(nome))
	_escrever("%s | %s" % [nome, _contexto()])
	_aviso.text = "anotado (F9): %s" % nome
	_aviso.modulate.a = 1.0
	create_tween().tween_property(_aviso, "modulate:a", 0.0, 0.4).set_delay(SEGUNDOS_DO_AVISO)

## O que da para saber de onde o jogo esta, sem conhecer cena nenhuma: o
## Travessia, e o jogador e o relogio pelos grupos deles, se existirem.
func _contexto() -> String:
	var partes: Array[String] = []
	partes.append("dia %d de %d" % [Travessia.dia, Travessia.PRAZO_DA_CURA])
	var relogio := get_tree().get_first_node_in_group("relogio")
	if relogio != null and relogio.has_method("hora_texto"):
		partes.append("hora %s" % relogio.hora_texto())
	if Travessia.no_tutorial():
		partes.append("tutorial: %s" % Travessia.tutorial)
	elif Travessia.em_campanha():
		partes.append("missao: %s%s" % [Travessia.campanha, " (feita)" if Travessia.missao_feita else ""])
	var cena := get_tree().current_scene
	if cena != null:
		partes.append("cena %s" % cena.scene_file_path.get_file())
	var jogador := get_tree().get_first_node_in_group("jogador") as Node2D
	if jogador != null:
		partes.append("posicao (%d, %d)" % [roundi(jogador.global_position.x), roundi(jogador.global_position.y)])
		if jogador.get("vida") != null:
			partes.append("vida %d" % roundi(float(jogador.get("vida"))))
	partes.append("balas %d" % Travessia.total_de_balas())
	return " | ".join(partes)

func _escrever(linha: String) -> void:
	var caminho := _pasta.path_join("notas.txt")
	var arquivo := FileAccess.open(caminho, FileAccess.READ_WRITE)
	if arquivo == null:
		arquivo = FileAccess.open(caminho, FileAccess.WRITE)
	if arquivo == null:
		return
	arquivo.seek_end()
	arquivo.store_line(linha)
	arquivo.close()
