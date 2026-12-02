extends RefCounted
## Salvar a partida (01/12/2026). O Joao: "quero que o jogo tenha save, pra
## continuar partidas em mais de um dia".
##
## **O que se grava e o `Travessia` inteiro**: tudo o que atravessa de um dia
## para o outro ja mora la (o dia, a campanha, os ingredientes, as armas, as
## balas, os moveis vazios, o mapa visto). Por isso nao ha lista escrita a
## mao: a gravacao percorre as variaveis de script do autoload
## (`get_script_property_list`), e variavel nova entra sozinha. **Estado que
## tem que durar mora em variavel do travessia.gd, em tipo simples** - o que
## tiver um objeto dentro fica de fora, com aviso no console (e o
## rua/conferir_fim.gd reprova).
##
## **Quando grava.** Sozinho, nas duas horas em que nada esta no meio do
## caminho: quando a cena da casa abre (a noite daquele dia, com o que entrou
## pela porta ja entregue) e quando a cena da rua abre (a manha, antes do
## primeiro passo). Quem decide e o travessia.gd, que escuta a troca de cena
## (`_ao_trocar_de_cena`). Quem fecha o jogo no meio do dia continua daquela
## manha; no meio da noite, do comeco daquela noite. O fim de jogo, em
## qualquer desfecho, apaga a gravacao: partida acabada nao continua.
##
## **So grava em partida de verdade** (`ligado`). Quem liga e a tela de
## titulo, em "Jogar" e em "Continuar". As ferramentas de conferencia, o robo
## e as de foto trocam de cena o tempo todo, e sem isto escreveriam por cima
## da partida de quem joga - a pasta `user://` e uma so na maquina.
##
## **Arquivo ruim nao trava o jogo.** Cortado, de outro jogo, de versao que
## nao se le mais ou com estado impossivel: `ler` devolve vazio, o titulo fica
## sem "Continuar" e a vida segue. O arquivo ruim so some quando outra
## gravacao passa por cima dele.
##
## Funcoes estaticas, sem autoload novo: registrar outro autoload seria mexer
## no project.godot.

## Onde a partida mora e a primeira linha do arquivo, que diz que ele e deste
## jogo.
const ARQUIVO := "user://partida.save"
const ASSINATURA := "voce-me-amaria-se-eu-fosse-um-zumbi"
## Sobe quando uma gravacao antiga deixa de fazer sentido (a campanha mudou de
## forma). Gravacao de versao diferente e ignorada.
const VERSAO := 1

## As duas horas em que se grava: a noite em casa e a manha na rua.
const NA_CASA := "casa"
const NA_RUA := "rua"

## Se esta sessao e uma partida de verdade (ver o cabecalho).
static var ligado := false
## O arquivo em uso: as ferramentas de conferencia trocam por um delas.
static var arquivo := ARQUIVO

## Os tipos que vao para o arquivo como estao. Array e Dictionary entram se o
## que tem dentro tambem for destes.
const TIPOS_SIMPLES := [
	TYPE_NIL, TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING, TYPE_STRING_NAME,
	TYPE_VECTOR2, TYPE_VECTOR2I, TYPE_RECT2, TYPE_RECT2I, TYPE_VECTOR3, TYPE_VECTOR3I, TYPE_COLOR,
	TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY,
	TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY, TYPE_PACKED_STRING_ARRAY,
	TYPE_PACKED_VECTOR2_ARRAY, TYPE_PACKED_COLOR_ARRAY,
]

# --- gravar -------------------------------------------------------------------

## Grava a partida como esta agora. `onde` diz em que cena ela continua.
## Escreve num arquivo ao lado e so entao troca: a luz que cai no meio da
## gravacao nao pode levar a partida anterior junto.
static func gravar(travessia: Node, onde: String) -> bool:
	var dados := {
		"versao": VERSAO,
		"onde": onde,
		"quando": Time.get_datetime_string_from_system(false, true),
		"estado": estado_de(travessia),
	}
	var provisorio := arquivo + ".novo"
	var f := FileAccess.open(provisorio, FileAccess.WRITE)
	if f == null:
		push_warning("salvamento: nao consegui abrir %s para gravar" % provisorio)
		return false
	f.store_buffer(_cabeca())
	f.store_var(dados)
	f.close()
	var pasta := DirAccess.open(arquivo.get_base_dir())
	if pasta == null:
		return false
	if pasta.file_exists(arquivo.get_file()):
		pasta.remove(arquivo.get_file())
	return pasta.rename(provisorio.get_file(), arquivo.get_file()) == OK

## A assinatura como vai no comeco do arquivo.
static func _cabeca() -> PackedByteArray:
	return (ASSINATURA + "\n").to_utf8_buffer()

## Todas as variaveis de script de `no`, pelo nome. E a gravacao, e tambem o
## que as ferramentas comparam antes e depois de carregar.
static func estado_de(no: Node) -> Dictionary:
	var estado := {}
	for nome in variaveis_de(no):
		var valor: Variant = no.get(nome)
		if not e_simples(valor):
			push_warning("salvamento: a variavel '%s' tem um objeto dentro e nao foi gravada" % nome)
			continue
		estado[nome] = valor
	return estado

## Os nomes das variaveis de script de `no`, na ordem em que estao no arquivo.
static func variaveis_de(no: Node) -> PackedStringArray:
	var nomes := PackedStringArray()
	var script := no.get_script() as Script
	if script == null:
		return nomes
	for propriedade in script.get_script_property_list():
		if int(propriedade["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			nomes.append(String(propriedade["name"]))
	return nomes

## Se `valor` vai para o arquivo como esta (ver TIPOS_SIMPLES).
static func e_simples(valor: Variant) -> bool:
	match typeof(valor):
		TYPE_ARRAY:
			for item in (valor as Array):
				if not e_simples(item):
					return false
			return true
		TYPE_DICTIONARY:
			var dicionario := valor as Dictionary
			for chave in dicionario:
				if not e_simples(chave) or not e_simples(dicionario[chave]):
					return false
			return true
	return typeof(valor) in TIPOS_SIMPLES

# --- ler ----------------------------------------------------------------------

## A gravacao inteira, ou vazio se nao ha arquivo ou se ele nao serve. Confere
## a assinatura e o tamanho antes de decodificar: arquivo de outra coisa, ou
## cortado, sai daqui sem o motor reclamar de nada no console.
static func ler() -> Dictionary:
	if not FileAccess.file_exists(arquivo):
		return {}
	var f := FileAccess.open(arquivo, FileAccess.READ)
	if f == null:
		return {}
	var cabeca := _cabeca()
	if f.get_length() < cabeca.size() + 8 or f.get_buffer(cabeca.size()) != cabeca:
		return {}
	# O que o `store_var` grava: o tamanho em 4 bytes e depois o Variant.
	var tamanho := f.get_32()
	if tamanho <= 0 or tamanho > f.get_length() - f.get_position():
		return {}
	f.seek(f.get_position() - 4)
	var lido: Variant = f.get_var()
	f.close()
	if not (lido is Dictionary):
		return {}
	var dados := lido as Dictionary
	if dados.get("versao") != VERSAO:
		return {}
	if not (dados.get("estado") is Dictionary) or not (dados.get("onde") in [NA_CASA, NA_RUA]):
		return {}
	return dados

## Se ha um arquivo de partida que se le. Se o que esta nele ainda faz sentido
## e pergunta para o travessia.gd (`ha_partida_para_continuar`).
static func ha_partida() -> bool:
	return not ler().is_empty()

## O que o titulo mostra ao lado do "Continuar": o dia, o modo, onde a partida
## esta e quando foi gravada. Vazio sem partida.
static func resumo() -> Dictionary:
	var dados := ler()
	if dados.is_empty():
		return {}
	var estado := dados["estado"] as Dictionary
	return {
		"dia": int(estado.get("dia", 1)),
		"modo": int(estado.get("modo", 0)),
		"onde": String(dados["onde"]),
		"quando": String(dados.get("quando", "")),
	}

## Poe a partida gravada em `no` e devolve onde ela continua (NA_CASA ou
## NA_RUA); "" se nao ha o que carregar. Quem chama zera o `no` antes: a
## variavel que a gravacao nao tem fica com o valor de partida nova.
static func carregar(no: Node) -> String:
	var dados := ler()
	if dados.is_empty():
		return ""
	aplicar(no, dados["estado"] as Dictionary)
	return String(dados["onde"])

## Poe `estado` nas variaveis de `no`. Variavel que nao existe mais e
## ignorada, e a que mudou de tipo tambem.
##
## **Duas passadas.** Ha variavel com setter que escreve em outra (`municao`
## grava em `balas`, no calibre de `arma`): aplicada antes da hora, ela estraga
## a outra. Na segunda passada tudo ja esta no lugar, e cada uma cai certa.
static func aplicar(no: Node, estado: Dictionary) -> void:
	var existem := variaveis_de(no)
	for passada in 2:
		for nome in existem:
			if not estado.has(nome):
				continue
			var gravado: Variant = estado[nome]
			var atual: Variant = no.get(nome)
			if not _mesmo_tipo(atual, gravado):
				continue
			# Array e Dictionary com tipo (Array[String]) nao aceitam um sem tipo
			# por atribuicao; `assign` copia convertendo.
			if atual is Array:
				(atual as Array).assign(gravado as Array)
			elif atual is Dictionary:
				(atual as Dictionary).assign(gravado as Dictionary)
			else:
				no.set(nome, gravado)

static func _mesmo_tipo(atual: Variant, gravado: Variant) -> bool:
	var a := typeof(atual)
	var g := typeof(gravado)
	if a == g or a == TYPE_NIL:
		return true
	var numeros := [TYPE_INT, TYPE_FLOAT]
	var textos := [TYPE_STRING, TYPE_STRING_NAME]
	return (a in numeros and g in numeros) or (a in textos and g in textos)

## Apaga a partida gravada (o fim de jogo, e a partida nova por cima).
static func apagar() -> void:
	var pasta := DirAccess.open(arquivo.get_base_dir())
	if pasta == null:
		return
	for nome in [arquivo.get_file(), (arquivo + ".novo").get_file()]:
		if pasta.file_exists(nome):
			pasta.remove(nome)
