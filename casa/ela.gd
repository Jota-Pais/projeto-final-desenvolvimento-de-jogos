extends RefCounted
## Ela, no quarto: em que ponto a transformacao esta, e o que se ve e se ouve
## dela em cada ponto. (Ate 16/10/2026 ela ficava no porao; a casa das fotos
## nao tem porao.)
##
## E o prazo da cura em forma de pessoa: a HUD da rua diz em numero quantos
## dias faltam, o quarto diz com o corpo dela - e com o proprio quarto, que
## comeca limpo e arrumado e acaba destruido (casa/desenho.gd,
## design/sujar_quarto.js, design/desenhar_ela.js).
##
## **Sem exame (01/12/2026).** Ate entao isto era o exame de *No, I'm Not a
## Human* virado do avesso: cada parte do corpo (olhos, dentes, pele, maos)
## custava um ponto de energia e respondia quanto dela ainda sobrava. O Joao,
## jogando: "tira essa mecanica de examinar, deixa a esposa com um desenho
## mais detalhado, mais animada, e faz ela ir piorando com o tempo, com no
## comeco o quarto limpo e ela ainda bem e com poucos sinais de zumbificacao".
## Os laudos viraram um texto so por degrau (`ESTADO`), que a casa mostra
## quando ele entra no quarto, e o que era fechado atras de um clique pago
## agora esta no desenho. Sobrou uma escolha, que nao custa nada: falar com
## ela (`CONVERSA`), que e onde se ve ela deixar de responder.
##
## Ela e a Leticia (Joao, 21/10/2026). Os textos descrevem o corpo e o que
## ela ainda faz; como foi mordida e da cena inicial (na perna, na fuga).

## Quantos degraus a transformacao tem. O dia 1 e o primeiro, o ultimo dia do
## prazo e o ultimo.
const ESTAGIOS := 6

## O degrau de hoje.
##
## **Refeito em 01/12/2026, com 6 degraus no lugar de 4.** A conta e
## `dia * (ESTAGIOS - 1) / prazo`, arredondada para baixo: no prazo de 10 dias
## da 0 no dia 1 e sobe um degrau a cada dia par (2, 4, 6, 8, 10). O dia 1 e o
## unico em que ela esta "ainda bem" - e a noite do choque de ve-la - e o
## primeiro sinal de piora cai na noite do dia 2, que e a da transmissao do
## doutor: ele ve ela pior e, na mesma noite, alguem no radio diz que tem a
## cura. Quem faz a campanha sem perder dia (sete dias) da a cura no degrau 3;
## o ultimo so aparece na ultima noite do prazo.
##
## A conta de antes (dias 1-3, 4-5, 6-8 e 9-10) deixava as tres primeiras
## noites iguais: nada piorava ate o jogador ja ter a receita.
static func estagio(dia: int, prazo: int) -> int:
	if prazo <= 1 or dia >= prazo:
		return ESTAGIOS - 1
	return clampi(int(float(maxi(dia, 0)) * (ESTAGIOS - 1) / float(prazo)), 0, ESTAGIOS - 2)

## O que ele ve ao entrar no quarto, degrau a degrau: o corpo (o que eram os
## laudos de olhos, dentes, pele e maos) e, no segundo paragrafo, o que ela
## ainda faz.
const ESTADO := [
	"Pálida, com olheiras, e fria quando você encosta. O curativo na perna está segurando."
		+ "\n\nEla ainda é ela: reclama do travesseiro e pergunta se você trancou a porta.",
	"Os olhos estão vermelhos nos cantos, e ela aperta as pálpebras contra a luz. A gengiva sangrou no travesseiro."
		+ "\n\nAs veias escuras já passaram do curativo. Ela demora para responder quando você chama.",
	"As veias tomaram o branco dos olhos, e a pupila não fecha mais com a luz. As pontas dos dedos escureceram."
		+ "\n\nEla não te chama mais pelo nome. Mas ainda vira o rosto quando ouve a sua voz.",
	"A pele acinzentou: você aperta o braço dela e a marca não volta. Os olhos estão amarelados, e ela não pisca."
		+ "\n\nQuando você chega perto, ela puxa a corrente.",
	"Os dentes amarelaram, com sangue seco entre eles. As unhas cresceram, escuras. O quarto cheira a ferro."
		+ "\n\nEla puxa a corrente o tempo todo agora, mesmo com você longe.",
	"Os olhos estão brancos, leitosos: não dá para saber para onde ela olha. A pele ficou fina como papel, com as veias pretas."
		+ "\n\nNão sobrou nada que te reconheça. É a corrente que segura o que ficou.",
]

## O que acontece quando ele fala com ela, degrau a degrau. Nao custa nada e
## nao muda nada: e so onde se ve a resposta dela ir embora.
const CONVERSA := [
	"— Você comeu? — ela pergunta."
		+ "\n\nComo se a doente fosse você.",
	"Você conta do seu dia. Ela escuta de olhos fechados."
		+ "\n\n— Fica mais um pouco — ela diz, sem abrir.",
	"Você fala o nome dela duas vezes. Na terceira, ela te acha."
		+ "\n\n— ...Fabiano? — E depois mais nada.",
	"Você fala. Ela inclina a cabeça, como quem ouve um barulho longe."
		+ "\n\nNão é com você.",
	"Você fala baixo. Ela avança até onde a corrente deixa."
		+ "\n\nVocê dá um passo para trás sem perceber.",
	"Você diz que está quase. Que falta pouco."
		+ "\n\nEla range os dentes. Você prefere acreditar que ouviu.",
]
