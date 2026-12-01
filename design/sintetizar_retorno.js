// Os sons do retorno ao jogador (30/11/2026), sintetizados por regra, no molde
// de sintetizar_arremesso.js: o "achou" de quando o item da missao entra na
// mochila, o fecho de quando a missao do dia se cumpre e o chiado do radio
// antes de alguem falar por ele. **Sao marcadores** ate a equipe de som trocar
// por gravacao - o nome do arquivo e o que o jogo chama (rua/retorno.gd,
// rua/caixa_de_fala.gd), entao trocar e so substituir o .wav.
//
// O clima e o do jogo: notas graves, de corda abafada, sem terca (nem alegre
// nem triste) e sem brilho - nada de fanfarra de jogo de plataforma.
//
// Uso: node design/sintetizar_retorno.js som/retorno
const fs = require('fs');
const path = require('path');

const pasta = process.argv[2];
if (!pasta) throw new Error('passe a pasta de saida');
fs.mkdirSync(pasta, { recursive: true });

const TAXA = 22050;
let semente = 30;
const aleatorio = () => { semente = (semente * 1103515245 + 12345) & 0x7fffffff; return semente / 0x7fffffff; };
const ruido = () => aleatorio() * 2 - 1;

function wav(nome, amostras, pico_final) {
  let pico = 0;
  for (const a of amostras) pico = Math.max(pico, Math.abs(a));
  const ganho = pico > 0 ? pico_final / pico : 1;
  const dados = Buffer.alloc(amostras.length * 2);
  amostras.forEach((a, i) => dados.writeInt16LE(Math.round(Math.max(-1, Math.min(1, a * ganho)) * 32767), i * 2));
  const cab = Buffer.alloc(44);
  cab.write('RIFF', 0); cab.writeUInt32LE(36 + dados.length, 4); cab.write('WAVE', 8);
  cab.write('fmt ', 12); cab.writeUInt32LE(16, 16); cab.writeUInt16LE(1, 20); cab.writeUInt16LE(1, 22);
  cab.writeUInt32LE(TAXA, 24); cab.writeUInt32LE(TAXA * 2, 28); cab.writeUInt16LE(2, 32); cab.writeUInt16LE(16, 34);
  cab.write('data', 36); cab.writeUInt32LE(dados.length, 40);
  fs.writeFileSync(path.join(pasta, nome + '.wav'), Buffer.concat([cab, dados]));
  console.log(nome + '.wav: ' + (amostras.length / TAXA).toFixed(2) + ' s');
}

// Uma nota de corda abafada: a fundamental e dois harmonicos fracos que somem
// antes dela, com um toque de ruido no ataque (o dedo na corda).
function nota(s, inicio, tom, forca, queda) {
  const de = Math.round(TAXA * inicio);
  for (let i = 0; de + i < s.length; i++) {
    const t = i / TAXA;
    const ataque = Math.min(1, t / 0.004);
    const corpo = Math.exp(-t * queda);
    if (corpo < 0.001) break;
    let a = Math.sin(2 * Math.PI * tom * t)
      + 0.32 * Math.sin(2 * Math.PI * tom * 2 * t) * Math.exp(-t * queda * 1.8)
      + 0.12 * Math.sin(2 * Math.PI * tom * 3 * t) * Math.exp(-t * queda * 3.0);
    a += 0.25 * ruido() * Math.exp(-t * 160);
    s[de + i] += forca * ataque * corpo * a;
  }
}

// O achou: duas notas subindo uma quarta (mi, la), curtas. "Peguei."
{
  const s = new Float32Array(Math.round(TAXA * 0.55));
  nota(s, 0.0, 164.81, 0.8, 11);
  nota(s, 0.11, 220.0, 1.0, 8);
  wav('achou', s, 0.8);
}

// O fecho da missao: tres notas em quinta aberta (la, mi, la), mais lentas e
// mais longas, com um grave por baixo. "Feito por hoje."
{
  const s = new Float32Array(Math.round(TAXA * 1.5));
  nota(s, 0.0, 110.0, 0.9, 4.5);
  nota(s, 0.2, 164.81, 0.8, 4.5);
  nota(s, 0.42, 220.0, 1.0, 3.2);
  nota(s, 0.42, 55.0, 0.5, 3.0);
  // O fim some inteiro, sem estalo.
  const fim = Math.round(TAXA * 0.25);
  for (let i = 0; i < fim; i++) s[s.length - 1 - i] *= i / fim;
  wav('missao', s, 0.8);
}

// O chiado do radio: o estalo do botao, um sopro de estatica na faixa da voz
// e o corte seco. Curtinho, so para dizer "tem alguem no radio".
{
  const n = Math.round(TAXA * 0.2); const s = new Float32Array(n);
  let baixo = 0, alto = 0, antes = 0;
  for (let i = 0; i < n; i++) {
    const t = i / TAXA;
    const r = ruido();
    // Passa-faixa barato: tira o grave (passa-alta) e depois o agudo demais.
    alto = 0.86 * (alto + r - antes); antes = r;
    baixo += 0.42 * (alto - baixo);
    const sobe = Math.min(1, t / 0.012);
    const corta = t > 0.165 ? Math.max(0, 1 - (t - 0.165) / 0.01) : 1;
    s[i] = baixo * sobe * corta * (0.75 + 0.25 * Math.sin(2 * Math.PI * 31 * t));
  }
  for (let i = 0; i < TAXA * 0.006; i++) s[i] += 0.9 * ruido() * Math.exp(-i / TAXA * 700);
  const fim = Math.round(TAXA * 0.17);
  for (let i = 0; i < TAXA * 0.004 && fim + i < n; i++) s[fim + i] += 0.5 * ruido() * Math.exp(-i / TAXA * 900);
  wav('radio', s, 0.6);
}
