extends SceneTree
## Grava um som do jogo tocando (sem alto-falante: headless usa o driver mudo)
## e imprime o envelope dele, para ver quantos estouros tem e onde.
## Godot --headless --path <jogo> --script ouvir.gd -- <res://som/...> [inicio_s fim_s saida.wav]
## Com `inicio_s`, `fim_s` e `saida.wav`, grava so esse trecho, com 60 ms de
## saida suave no fim.

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var stream := load(a[0]) as AudioStream
	if stream == null:
		print("nao carreguei ", a[0])
		quit(1)
		return
	var bus := AudioServer.bus_count
	AudioServer.add_bus(bus)
	AudioServer.set_bus_name(bus, "Gravar")
	var gravador := AudioEffectRecord.new()
	AudioServer.add_bus_effect(bus, gravador)
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = "Gravar"
	root.add_child(player)
	await process_frame
	gravador.set_recording_active(true)
	player.play()
	await create_timer(stream.get_length() + 0.4).timeout
	gravador.set_recording_active(false)
	var wav := gravador.get_recording()
	if wav == null:
		print("nao gravou nada")
		quit(1)
		return
	var dados := wav.data
	var canais := 2 if wav.stereo else 1
	var bytes := 2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1
	var quadros := dados.size() / (canais * bytes)
	print("%s: %.2f s no arquivo; gravado %d quadros a %d Hz, %d canal(is), formato %d" % [a[0], stream.get_length(), quadros, wav.mix_rate, canais, wav.format])
	# O envelope: o pico de cada janela de 25 ms, numa regua de 0 a 9.
	var janela := int(wav.mix_rate * 0.025)
	var linha := ""
	var picos: Array[float] = []
	for j in range(0, quadros, janela):
		var pico := 0.0
		for q in range(j, mini(j + janela, quadros)):
			var v := absf(float(dados.decode_s16(q * canais * bytes)) / 32768.0)
			pico = maxf(pico, v)
		picos.append(pico)
		linha += str(mini(9, int(pico * 10.0)))
	print("envelope (25 ms por casa): ", linha)
	# Os estouros: janela que sobe de menos de 0,15 para mais de 0,4.
	var estouros := []
	for k in range(1, picos.size()):
		if picos[k] > 0.4 and picos[k - 1] < 0.15:
			estouros.append("%.2f s" % (k * 0.025))
	print("estouros: ", estouros)
	if a.size() >= 4:
		var inicio := int(float(a[1]) * wav.mix_rate)
		var fim := mini(int(float(a[2]) * wav.mix_rate), quadros)
		var some := int(wav.mix_rate * 0.06)
		var novo := dados.slice(inicio * canais * bytes, fim * canais * bytes)
		for q in range(maxi(inicio, fim - some), fim):
			var ganho := float(fim - q) / float(some)
			for c in canais:
				var o := ((q - inicio) * canais + c) * bytes
				novo.encode_s16(o, int(novo.decode_s16(o) * ganho))
		var saida := AudioStreamWAV.new()
		saida.format = wav.format
		saida.mix_rate = wav.mix_rate
		saida.stereo = wav.stereo
		saida.data = novo
		print("gravei ", a[3], ": ", saida.save_to_wav(a[3]) == OK, " (%.2f s)" % (float(fim - inicio) / wav.mix_rate))
	quit(0)
