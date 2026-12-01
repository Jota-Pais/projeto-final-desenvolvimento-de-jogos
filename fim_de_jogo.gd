extends Control
## A tela de fim de jogo, nos dois desfechos que o High Concept declara.
##
## **A derrota e o diferencial do projeto**, e por isso ela nao e uma tela de
## game over: e uma **parodia de final feliz de casal**. O quadro diz que
## viveram felizes para sempre; a letra pequena diz que o prazo acabou, ela saiu
## do quarto e agora os dois estao do mesmo lado da porta. O jogo nunca fala a
## palavra "derrota" em cima - ela vem embaixo, em corpo pequeno, como um aviso
## legal.
##
## Isso e material direto para o pitch de investimentos, que pergunta pelo
## diferencial: o game over vestido de final feliz e a coisa mais vendavel que
## o jogo tem, e e de graca.
##
## E uma tela SO de texto, como a casa: quem fizer arte troca isto por uma de
## verdade. O que precisa sobreviver a essa troca e o tom - o final feliz por
## fora, o game over por dentro.

const COR_FELIZ := Color("e8b061")
const COR_CURA := Color("8fc08a")
const COR_CORPO := Color("d8cbb6")
const COR_LETRA_MIUDA := Color("8a7f70")
const COR_GAME_OVER := Color("c0463c")

## O som das duas derrotas e o `possivel_game_over` do Drive - o nome diz que
## e candidato. A vitoria toca o tema dela com a harmonia em maior
## (01/12/2026; design/sintetizar_musica.js).
func _ready() -> void:
	Som.ambiente("")
	match Travessia.desfecho:
		Travessia.Desfecho.VITORIA:
			_vitoria()
			Som.musica("musica/vitoria")
		Travessia.Desfecho.CAIU_NA_RUA:
			_caiu_na_rua_em_parodia()
			Som.musica("possivel_game_over", false)
		_:
			_derrota_em_parodia()
			Som.musica("possivel_game_over", false)
	($Conteudo/Numeros as Label).text = _os_numeros()

func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("vasculhar") or evento.is_action_pressed("ui_accept"):
		Travessia.recomecar()

func _vitoria() -> void:
	var titulo := $Conteudo/Titulo as Label
	titulo.text = "A CURA FICOU PRONTA"
	titulo.add_theme_color_override("font_color", COR_CURA)

	# A ultima linha e do doutor (30/11/2026): a cura e a receita dele, e a
	# "esposa" dele e uma vassoura - a piada fecha junto com a partida.
	($Conteudo/Corpo as Label).text = (
		"Ela abriu os olhos e chamou você pelo nome.\n\n"
		+ "Lá fora o bairro continua sendo o que é. Aqui dentro, não.\n\n"
		+ "No hospital, o doutor jura que a Vassília também melhorou."
	)

	var rodape := $Conteudo/Rodape as Label
	rodape.text = "você ganhou — a cura ficou pronta antes do prazo"
	rodape.add_theme_color_override("font_color", COR_LETRA_MIUDA)

## O quadro e de final feliz e o texto tambem - o que aconteceu de verdade so
## aparece se voce ler. E a piada, e ela e a peca inteira: nao escrever
## "derrota" em lugar nenhum grande e o que faz ela funcionar.
func _derrota_em_parodia() -> void:
	var titulo := $Conteudo/Titulo as Label
	titulo.text = "E FORAM FELIZES PARA SEMPRE"
	titulo.add_theme_color_override("font_color", COR_FELIZ)

	($Conteudo/Corpo as Label).text = (
		"O prazo acabou. Ela saiu do quarto, e você não correu.\n\n"
		+ "Agora vocês têm todo o tempo do mundo e nada mais para curar.\n"
		+ "Os dois seguem juntos — do mesmo lado da porta."
	)

	var rodape := $Conteudo/Rodape as Label
	rodape.text = "game over — o prazo da cura se esgotou"
	rodape.add_theme_color_override("font_color", COR_GAME_OVER)

## O terceiro desfecho, so do modo hardcore (15/10/2026): cair na rua. O mesmo
## truque da derrota - voto de casamento em cima, game over na letra miuda.
## O texto e proposta minha; a narrativa e da equipe.
func _caiu_na_rua_em_parodia() -> void:
	var titulo := $Conteudo/Titulo as Label
	titulo.text = "ATÉ QUE A MORTE OS SEPARE"
	titulo.add_theme_color_override("font_color", COR_FELIZ)

	($Conteudo/Corpo as Label).text = (
		"Você caiu na rua e não voltou.\n\n"
		+ "Ela continua no quarto, esperando o único que sabia o caminho de casa."
	)

	var rodape := $Conteudo/Rodape as Label
	rodape.text = "game over — você caiu na rua, e no modo hardcore ninguém acorda em casa"
	rodape.add_theme_color_override("font_color", COR_GAME_OVER)

## Os numeros da partida: os dias, ate onde a receita chegou e as balas que
## sobraram. Com a cura em casa a receita esta fechada, e e ela que aparece;
## senao, quantos dos tres ingredientes chegaram (ate 30/11/2026 eram os
## documentos da pesquisa).
func _os_numeros() -> String:
	var receita := "a cura"
	if not Travessia.tem_a_cura:
		receita = "%d de %d ingredientes" % [Travessia.ingredientes.size(), Travessia.INGREDIENTES.size()]
	return "%d dia%s   ·   %s   ·   %d balas no cinto" % [
		Travessia.dia,
		"" if Travessia.dia == 1 else "s",
		receita,
		Travessia.total_de_balas(),
	]
