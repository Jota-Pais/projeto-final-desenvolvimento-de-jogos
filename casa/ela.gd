extends RefCounted
## Ela, no quarto: em que ponto a transformacao esta, e o que o exame mostra.
## (Ate 16/10/2026 ela ficava no porao; a casa das fotos nao tem porao.)
##
## E o exame de *No, I'm Not a Human* virado do avesso. La, cada parte do corpo
## examinada custa energia e responde se a visita e gente; aqui, responde
## **quanto dela ainda sobra**. E o prazo da cura em forma de pessoa: a HUD da
## rua diz em numero quantos dias faltam, o quarto diz com o corpo dela.
##
## Ela e a Leticia (Joao, 21/10/2026). Os laudos descrevem so o corpo, e nada
## aqui diz como foi mordida nem o que ela ainda lembra - isso e da cena
## inicial e da narrativa. Ficaram como texto do jogo em 30/11/2026, quando o
## Joao pediu as frases "como se fosse versao final".

const PARTES := ["olhos", "dentes", "pele", "maos"]

const NOME_DA_PARTE := {
	"olhos": "os olhos",
	"dentes": "os dentes",
	"pele": "o braço",
	"maos": "as mãos",
}

## Quantos degraus a transformacao tem. O dia 1 e o primeiro, o ultimo dia do
## prazo e o ultimo.
const ESTAGIOS := 4

## O estagio de hoje. Linear no prazo: sem regra escondida, o corpo dela e um
## relogio que anda no mesmo ritmo do calendario - o prazo cortado em
## ESTAGIOS fatias iguais.
##
## **Refeito para o prazo de 10 dias (30/11/2026).** A conta de antes
## (`(dia - 1) / (prazo - 1)`, pensada para 30) punha o ultimo estagio ja no
## dia 8 de 10: tres noites seguidas no pior dela, e o fim do prazo sem nada
## para piorar. Agora sao os dias 1-3, 4-5, 6-8 e 9-10: quem faz a campanha
## sem perder dia (sete dias) da a cura com ela no terceiro estagio, e o
## ultimo so aparece nas duas noites finais, que sao a folga acabando.
static func estagio(dia: int, prazo: int) -> int:
	if prazo <= 1 or dia >= prazo:
		return ESTAGIOS - 1
	return clampi(int(float(dia - 1) * ESTAGIOS / float(prazo)), 0, ESTAGIOS - 1)

## O que se ve em cada parte, estagio a estagio.
const LAUDO := {
	"olhos": [
		"Vermelhos nos cantos, como de quem não dorme. Ela ainda aperta os olhos contra a luz.",
		"As veias tomaram o branco do olho. A pupila não fecha mais com a luz.",
		"Amarelados e secos. Ela não pisca.",
		"Brancos, leitosos. Não dá para saber para onde ela está olhando.",
	],
	"dentes": [
		"A gengiva sangra um pouco. Os dentes ainda são os dela.",
		"Gengiva escura, recuada. Um dente mole na frente.",
		"Os dentes amarelaram. Tem sangue seco entre eles.",
		"Faltam dois dentes. Os que sobraram parecem mais compridos.",
	],
	"pele": [
		"Pálida e fria, mas com pulso. A mordida ainda está inchada.",
		"Veias escuras subindo pelo braço, a partir da mordida.",
		"Acinzentada. Aperta e a marca não volta.",
		"Verde-acinzentada, fina como papel. As veias estão pretas.",
	],
	"maos": [
		"Unhas roídas. As mãos tremem.",
		"As pontas dos dedos escureceram. As unhas estão quebradiças.",
		"As unhas cresceram e escureceram. Ela puxa a corrente quando você chega perto.",
		"Unhas pretas e compridas. Os dedos não dobram mais direito.",
	],
}
