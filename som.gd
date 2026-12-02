extends Node
## O audio do jogo. Autoload, como o Travessia: chama-se "Som" de qualquer
## lugar, e e o unico arquivo que sabe onde os sons moram e como tocam.
##
## Os arquivos estao em `res://som/`, na mesma arvore da pasta "sons" do Drive
## da equipe (20/10/2026): a raiz, `armas/` e `menu/`. Quem chama pede pelo
## caminho sem extensao - `Som.tocar("armas/Beretta")`. Ficou de fora o
## `NAO_USAR_MOMENTANEAMENTE` (o nome diz). A `personagens/` (as vozes da
## caixa de fala) entrou em 21/10/2026, convertida - ver `falar`. A `musica/`
## (01/12/2026) nao e do Drive: e sintetizada por design/sintetizar_musica.js.
##
## Tres canais, e nenhum deles e de cena - por isso o som atravessa a troca de
## cena (a porta de casa bate na rua e se ouve ja na casa):
##
##  - **efeitos** (`tocar`): um player por som, com polifonia, entao o mesmo
##    som pode se sobrepor ate `vozes` vezes sem criar no a cada tiro;
##  - **efeitos no mundo** (`tocar_em`): um AudioStreamPlayer2D solto na cena
##    atual, que some quando termina - longe da camera, baixo ou mudo;
##  - **musica** e **ambiente** (`musica`, `ambiente`): um loop cada, trocado
##    com fade. Cada cena diz o que quer no _ready, e "" e silencio.
##
## **Volumes: proposta**, de ouvido nenhum - os arquivos chegaram sem mixagem,
## e quem calibra e quem ouvir. Estao todos em VOLUME, num lugar so.

const PASTA := "res://som/"

## Quanto dura a troca de um loop por outro (metade saindo, metade entrando).
## O mp3 importa sem loop: e `musica` e `ambiente` que ligam.
const SEGUNDOS_DO_FADE := 0.8

## Volume de cada som, em dB. O que nao esta aqui toca a 0.
const VOLUME := {
	"menu/menu": -8.0,
	"menu/mouse_passar_botao": -10.0,
	"possivel_game_over": -6.0,
	"ambiente_dentro_lugares": -10.0,
	"andar_previa": -10.0,
	"andar_previa_2": -10.0,
	"andar_madeira_previa": -8.0,
	"armas/estojo_caindo": -12.0,
	"armas/impacto_bala": -6.0,
	"armas/click_arma_sem_municao": -4.0,
	"zumbi": -4.0,
	"geladeira": -4.0,
	"porta": -2.0,
	"arremesso/arremessar": -10.0,
	"arremesso/pedra": -4.0,
	"arremesso/garrafa": -4.0,
	# O retorno ao jogador (30/11/2026; rua/retorno.gd e rua/caixa_de_fala.gd):
	# marcadores sintetizados, baixos de proposito - sao aviso, nao musica.
	"retorno/achou": -9.0,
	"retorno/missao": -7.0,
	"retorno/radio": -15.0,
	# A musica (01/12/2026; design/sintetizar_musica.js): o mesmo tema em
	# quatro arranjos, sintetizados. A da rua e a mais baixa, para nao cobrir
	# o gemido que avisa do zumbi.
	"musica/abertura": -10.0,
	"musica/rua": -12.0,
	"musica/casa": -14.0,
	"musica/vitoria": -9.0,
}

## Sem tela nao ha som: os conferidores rodam headless e saem no meio de um
## tiro, e o servidor de audio fica segurando o que tocava - o Godot acusa
## vazamento na saida. Headless, o Som fica mudo e o resto do jogo nao nota.
var mudo := DisplayServer.get_name() == "headless"

## A voz de quem fala na caixa de fala (21/10/2026, Joao: "tem sons pras
## falas dos personagens, pra tocar enquanto as palavras aparecem"). Sao as
## gravacoes da pasta "personagens" do Drive (mulher, PP, velho, veterano,
## vizinho) - m4a, que o Godot nao abre -, convertidas para wav e cortadas nos
## trechos de fala de cada uma, com o volume igualado (vieram baixas):
## `personagens/<voz>_<n>`, de 1 em diante. Os trechos curtos e quase mudos
## (respiracao, ruido) ficaram de fora.
const PASTA_DAS_VOZES := "personagens/"
## Quanto antes do fim de um trecho a voz ainda pode comecar (s): cada linha
## entra num ponto sorteado do trecho, para a mesma gravacao nao soar igual.
const SOBRA_DO_TRECHO := 0.8
const SEGUNDOS_PARA_CALAR := 0.08

var _efeitos := {}
var _musica: AudioStreamPlayer
var _ambiente: AudioStreamPlayer
var _voz: AudioStreamPlayer
## A voz falando agora ("" calada), e os trechos ja carregados de cada uma.
var _voz_atual := ""
var _trechos := {}
var _calando: Tween
## A troca em curso de cada loop (a musica, o ambiente): ver `_trocar_loop`.
var _trocas := {}
## As copias sem laco dos sons que alguem pos em loop (ver `_de_uma_vez`).
var _sem_laco := {}

func _ready() -> void:
	# O som nao para quando a arvore pausa: a fala de perto (rua/caixa_de_fala.gd)
	# para o jogo, e a musica e o ambiente seguem por baixo dela.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_musica = _novo_player()
	_ambiente = _novo_player()
	_voz = _novo_player()
	_voz.finished.connect(func() -> void:
		# O trecho acabou e a linha ainda esta sendo escrita: entra outro.
		if _voz_atual != "":
			_proximo_trecho())

## Ao fechar o jogo, cala tudo e solta os streams antes de o servidor de audio
## fechar (21/10/2026): fechar no meio de um som deixava o mp3 e a reproducao
## dele presos, e o Godot acusava instancia vazada na saida. Na rua o aviso
## sumiu; o loop que tocava no instante de fechar (a musica do menu, o ambiente
## da casa) ainda fica preso no servidor de audio, que so o solta na mixagem
## seguinte - e ela nao vem. So aparece no console, nunca para quem joga.
func _exit_tree() -> void:
	for player in [_musica, _ambiente, _voz] + _efeitos.values():
		(player as AudioStreamPlayer).stop()
		(player as AudioStreamPlayer).stream = null

## O stream de `nome`, ou null (com erro) se o arquivo nao existe.
func carregar(nome: String) -> AudioStream:
	for extensao in [".mp3", ".wav", ".ogg"]:
		if ResourceLoader.exists(PASTA + nome + extensao):
			return load(PASTA + nome + extensao) as AudioStream
	push_error("som: nao achei \"%s\" em %s" % [nome, PASTA])
	return null

## Toca um efeito que nao tem lugar no mundo - a interface, ou o que sai do
## proprio jogador, que e sempre o centro da tela. `vozes` e quantos deste som
## tocam juntos: 1 recomeca o som em vez de sobrepor (o gemido de dano, o
## mouse passando de botao em botao). `tom` muda a altura e a velocidade.
func tocar(nome: String, tom := 1.0, vozes := 4) -> void:
	if mudo:
		return
	var player: AudioStreamPlayer = _efeitos.get(nome)
	if player == null:
		var stream := _de_uma_vez(nome, carregar(nome))
		if stream == null:
			return
		player = _novo_player()
		player.stream = stream
		player.volume_db = VOLUME.get(nome, 0.0)
		_efeitos[nome] = player
	player.max_polyphony = vozes
	player.pitch_scale = tom
	if vozes == 1:
		player.stop()
	player.play()

## Toca um efeito num ponto do mundo da cena atual: se ouve mais baixo quanto
## mais longe da camera, e nada alem de `alcance` px.
func tocar_em(nome: String, onde: Vector2, alcance := 700.0, tom := 1.0) -> void:
	if mudo:
		return
	var cena := get_tree().current_scene
	if cena == null:
		return
	var stream := _de_uma_vez(nome, carregar(nome))
	if stream == null:
		return
	var player := AudioStreamPlayer2D.new()
	player.stream = stream
	player.volume_db = VOLUME.get(nome, 0.0)
	player.pitch_scale = tom
	player.max_distance = alcance
	player.finished.connect(player.queue_free)
	cena.add_child(player)
	player.global_position = onde
	player.play()

## Um efeito toca uma vez. O stream e um recurso so para o jogo inteiro: se
## alguem o pos em loop (os passos do jogador ligam o `loop` do mp3 deles; a
## musica liga o do WAV), tocar o mesmo arquivo como efeito repetiria para
## sempre. Ai o efeito toca uma copia sem laco (01/12/2026).
func _de_uma_vez(nome: String, stream: AudioStream) -> AudioStream:
	if stream == null:
		return null
	var em_laco := false
	if "loop" in stream:
		em_laco = stream.loop
	elif stream is AudioStreamWAV:
		em_laco = (stream as AudioStreamWAV).loop_mode != AudioStreamWAV.LOOP_DISABLED
	if not em_laco:
		return stream
	if not _sem_laco.has(nome):
		var copia := stream.duplicate() as AudioStream
		if "loop" in copia:
			copia.loop = false
		elif copia is AudioStreamWAV:
			(copia as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_DISABLED
		_sem_laco[nome] = copia
	return _sem_laco[nome]

## A caixa de fala chama no comeco de cada linha: a voz `voz` fala (um trecho
## sorteado, de um ponto sorteado dele, e outro quando ele acaba) ate
## `calar_a_voz`, quando a linha termina de ser escrita. "" nao fala.
func falar(voz: String) -> void:
	if mudo or voz == "":
		return
	if _calando != null:
		_calando.kill()
	_voz_atual = voz
	_voz.volume_db = VOLUME.get(PASTA_DAS_VOZES + voz, 0.0)
	_proximo_trecho()

func calar_a_voz() -> void:
	_voz_atual = ""
	if mudo or not _voz.playing:
		return
	if _calando != null:
		_calando.kill()
	# Com o tempo parado (a pausa zera o Engine.time_scale) o tween nao anda,
	# e a voz seguiria falando por cima do menu: ai ela para na hora.
	if Engine.time_scale <= 0.0:
		_voz.stop()
		return
	_calando = create_tween()
	_calando.tween_property(_voz, "volume_db", -40.0, SEGUNDOS_PARA_CALAR)
	_calando.tween_callback(_voz.stop)

func _proximo_trecho() -> void:
	var trechos := _trechos_de(_voz_atual)
	if trechos.is_empty():
		_voz_atual = ""
		return
	var trecho: AudioStream = trechos.pick_random()
	_voz.stream = trecho
	_voz.play(randf_range(0.0, maxf(0.0, trecho.get_length() - SOBRA_DO_TRECHO)))

func _trechos_de(voz: String) -> Array:
	if not _trechos.has(voz):
		var lista := []
		var n := 1
		while ResourceLoader.exists("%s%s%s_%d.wav" % [PASTA, PASTA_DAS_VOZES, voz, n]):
			lista.append(load("%s%s%s_%d.wav" % [PASTA, PASTA_DAS_VOZES, voz, n]))
			n += 1
		if lista.is_empty():
			push_error("som: a voz \"%s\" nao tem trecho em %s%s" % [voz, PASTA, PASTA_DAS_VOZES])
		_trechos[voz] = lista
	return _trechos[voz]

## A musica, em loop a menos que `repetir` seja false (o game over toca uma
## vez); "" para. Pedir a que ja toca nao a recomeca.
func musica(nome: String, repetir := true) -> void:
	_trocar_loop(_musica, nome, repetir)

## O som de fundo em loop (dentro dos lugares, a casa); "" para.
func ambiente(nome: String) -> void:
	_trocar_loop(_ambiente, nome, true)

## **Uma troca de cada vez** (01/12/2026). O Joao, jogando: "arremessei uma
## garrafa e ficou com o som de arremessar em loop, so parou quando entrei em
## casa". Nenhum som do arremesso repete; o que ficava preso era o som de
## dentro dos lugares, tocando na rua. Cada pedido criava um tween e nenhum
## desfazia o anterior: saindo, entrando e saindo de um predio em menos de um
## segundo, o segundo "sair" chegava com o player parado (o primeiro ja o
## tinha calado) e ia embora sem fazer nada - e o tween do "entrar", que ainda
## esperava a vez, ligava o som depois, com ninguem mais pedindo para parar. So
## saia quando outro lugar pedia outro som: a casa. Agora o pedido novo mata a
## troca que estava em curso antes de comecar a dele.
func _trocar_loop(player: AudioStreamPlayer, nome: String, repetir: bool) -> void:
	if mudo:
		return
	var atual := player.get_meta("nome", "") as String
	if atual == nome:
		return
	player.set_meta("nome", nome)
	var em_curso: Tween = _trocas.get(player)
	if em_curso != null and em_curso.is_valid():
		em_curso.kill()
	var stream: AudioStream = null
	if nome != "":
		stream = carregar(nome)
	if not player.playing and stream == null:
		return
	var fade := create_tween()
	_trocas[player] = fade
	if player.playing:
		fade.tween_property(player, "volume_db", -60.0, SEGUNDOS_DO_FADE / 2.0)
		fade.tween_callback(player.stop)
	if stream == null:
		return
	if "loop" in stream:
		stream.loop = repetir
	elif stream is AudioStreamWAV:
		# O WAV nao tem `loop`: tem modo e pontos. Os da musica ja vem com o
		# loop do proprio arquivo; o que vier sem repete do comeco ao fim.
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD if repetir else AudioStreamWAV.LOOP_DISABLED
		if repetir and wav.loop_end <= 0:
			wav.loop_end = roundi(wav.get_length() * wav.mix_rate)
	fade.tween_callback(func() -> void:
		player.stream = stream
		player.volume_db = -60.0
		player.play())
	fade.tween_property(player, "volume_db", VOLUME.get(nome, 0.0), SEGUNDOS_DO_FADE / 2.0)

func _novo_player() -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	add_child(player)
	return player
