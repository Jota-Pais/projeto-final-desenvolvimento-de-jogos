// A musica do jogo (01/12/2026, Joao: "o jogo precisa de uma musiquinha"),
// sintetizada por regra, no molde de sintetizar_retorno.js. E um tema so - o
// dela, a Leticia -, em quatro arranjos, um por momento do jogo:
//
//   abertura  a cena inicial: piano lento, o tema inteiro, triste.
//   rua       o dia na rua: baixo e acordes em pizzicato, andando na ponta do
//             pe; o tema so entra no meio e some de novo.
//   casa      a noite em casa: o tema numa caixinha de musica, para ela.
//   vitoria   o fim com a cura: o mesmo tema com a harmonia em maior.
//
// **Sao marcadores**, como os outros sons sintetizados: ninguem ouviu antes de
// entrar, so se mediu (pico, volume, emenda do loop). Trocar e por um arquivo
// com o mesmo nome em som/musica/ - e o Som.carregar procura o .mp3 antes do
// .wav, entao um mp3 ao lado ja ganha.
//
// O tema esta em la menor e anda so por nota do acorde, com nota de passagem
// no tempo fraco: dezesseis compassos, e o ultimo para na dominante (mi), que
// pede o la do primeiro - por isso o loop fecha sem costura. Cada arquivo e
// rendido em circulo (a cauda da ultima nota e a reverberacao caem no comeco)
// e leva o trecho "smpl" do WAV com o loop, que o importador do Godot le.
//
// Uso: node design/sintetizar_musica.js som/musica
const fs = require('fs');
const path = require('path');

const pasta = process.argv[2];
if (!pasta) throw new Error('passe a pasta de saida');
fs.mkdirSync(pasta, { recursive: true });

const TAXA = 22050;
let semente = 2026;
const aleatorio = () => { semente = (semente * 1103515245 + 12345) & 0x7fffffff; return semente / 0x7fffffff; };
const ruido = () => aleatorio() * 2 - 1;

// ---------------------------------------------------------------- as notas

const GRAUS = { C: 0, D: 2, E: 4, F: 5, G: 7, A: 9, B: 11 };
// "A4" -> 69 (numero MIDI). Aceita # e b.
function midi(nome) {
  const m = /^([A-G])(#|b)?(-?\d)$/.exec(nome);
  if (!m) throw new Error('nota invalida: ' + nome);
  return GRAUS[m[1]] + (m[2] === '#' ? 1 : m[2] === 'b' ? -1 : 0) + 12 * (Number(m[3]) + 1);
}
const hz = (m) => 440 * Math.pow(2, (m - 69) / 12);

// O que cada acorde entrega a cada instrumento: a raiz do baixo, as tres notas
// da cama (fechadas em volta do do central, para um acorde escorregar no outro
// sem salto) e as cinco do arpejo, de baixo para cima.
const ACORDES = {
  Am: { baixo: 'A2', cama: ['A3', 'C4', 'E4'], arpejo: ['A2', 'E3', 'A3', 'C4', 'E4'] },
  F: { baixo: 'F2', cama: ['A3', 'C4', 'F4'], arpejo: ['F2', 'C3', 'F3', 'A3', 'C4'] },
  C: { baixo: 'C3', cama: ['G3', 'C4', 'E4'], arpejo: ['C3', 'G3', 'C4', 'E4', 'G4'] },
  G: { baixo: 'G2', cama: ['G3', 'B3', 'D4'], arpejo: ['G2', 'D3', 'G3', 'B3', 'D4'] },
  E: { baixo: 'E2', cama: ['G#3', 'B3', 'E4'], arpejo: ['E2', 'B2', 'E3', 'G#3', 'B3'] },
  Em: { baixo: 'E2', cama: ['G3', 'B3', 'E4'], arpejo: ['E2', 'B2', 'E3', 'G3', 'B3'] },
  Dm: { baixo: 'D3', cama: ['A3', 'D4', 'F4'], arpejo: ['D3', 'A3', 'D4', 'F4', 'A4'] },
};

// O tema: [compasso, tempo, nota, quantos tempos]. Compasso de 4.
const TEMA = [
  [0, 0, 'A4', 1], [0, 1, 'C5', 1], [0, 2, 'E5', 2],
  [1, 0, 'F5', 1.5], [1, 1.5, 'E5', 0.5], [1, 2, 'C5', 2],
  [2, 0, 'G4', 1], [2, 1, 'C5', 1], [2, 2, 'E5', 2],
  [3, 0, 'D5', 3], [3, 3, 'B4', 1],
  [4, 0, 'A4', 1], [4, 1, 'C5', 1], [4, 2, 'E5', 2],
  [5, 0, 'A5', 1.5], [5, 1.5, 'G5', 0.5], [5, 2, 'F5', 2],
  [6, 0, 'E5', 1], [6, 1, 'D5', 1], [6, 2, 'B4', 2],
  [7, 0, 'A4', 3.5],
  [8, 0, 'C5', 1], [8, 1, 'F5', 1], [8, 2, 'A5', 2],
  [9, 0, 'B5', 1.5], [9, 1.5, 'A5', 0.5], [9, 2, 'G5', 2],
  [10, 0, 'G5', 1], [10, 1, 'E5', 1], [10, 2, 'B4', 2],
  [11, 0, 'C5', 3], [11, 3, 'B4', 1],
  [12, 0, 'A4', 1], [12, 1, 'C5', 1], [12, 2, 'F5', 2],
  [13, 0, 'G5', 1.5], [13, 1.5, 'F5', 0.5], [13, 2, 'D5', 2],
  [14, 0, 'F5', 1], [14, 1, 'E5', 1], [14, 2, 'D5', 2],
  [15, 0, 'E5', 2], [15, 2, 'B4', 1], [15, 3, 'G#4', 1],
];
const HARMONIA = ['Am', 'F', 'C', 'G', 'Am', 'F', 'E', 'Am', 'F', 'G', 'Em', 'Am', 'F', 'G', 'Dm', 'E'];

// O tema da vitoria: as mesmas notas, menos os dois fins de frase, que agora
// pousam no do (o tom maior vizinho) em vez do la e da dominante.
const TEMA_FELIZ = TEMA.filter((n) => n[0] !== 7 && n[0] !== 15).concat([
  [7, 0, 'C5', 3.5],
  [15, 0, 'E5', 2], [15, 2, 'C5', 2],
]);
const HARMONIA_FELIZ = ['F', 'F', 'C', 'G', 'Am', 'F', 'G', 'C', 'F', 'G', 'Em', 'Am', 'F', 'G', 'G', 'C'];

// ---------------------------------------------------------- os instrumentos

// Soma `n` amostras de f(t) em `s` a partir de `inicio` (s), dando a volta no
// fim do buffer: e o que faz a cauda do ultimo compasso cair no primeiro.
function somar(s, inicio, n, f) {
  const N = s.length;
  let k = ((Math.round(inicio * TAXA) % N) + N) % N;
  for (let i = 0; i < n; i++) {
    s[k] += f(i / TAXA);
    if (++k === N) k = 0;
  }
}

// Piano: oito parciais um pouco esticados (a corda de verdade e inarmonica),
// os de cima somem antes, e uma segunda corda um fio acima da primeira, que e
// o que da o batimento lento de piano. Nota mais aguda dura menos.
function piano(s, inicio, m, dur, forca) {
  const f = hz(m);
  const tau = 2.4 * Math.pow(2, -(m - 57) / 26);
  const brilho = 0.55 + 0.4 * forca;
  const parciais = [];
  for (let n = 1; n <= 8; n++) {
    const fn = f * n * Math.sqrt(1 + 0.00035 * n * n);
    if (fn > TAXA * 0.45) break;
    parciais.push({
      w: 2 * Math.PI * fn, a: Math.pow(n, -1.15) * Math.pow(brilho, n - 1),
      q: (1 + 0.5 * (n - 1)) / tau, fase: aleatorio() * 6.2832,
    });
  }
  const outra = 2 * Math.PI * f * 1.0006;
  const solta = 0.14;
  somar(s, inicio, Math.round((dur + solta * 6) * TAXA), (t) => {
    let a = 0.5 * Math.exp(-t / tau) * Math.sin(outra * t);
    for (const p of parciais) a += p.a * Math.exp(-t * p.q) * Math.sin(p.w * t + p.fase);
    const ataque = 1 - Math.exp(-t / 0.004);
    const fim = t < dur ? 1 : Math.exp(-(t - dur) / solta);
    return forca * ataque * fim * a;
  });
}

// Caixinha de musica: a fundamental limpa, um parcial de sino que some em
// decimos de segundo (o "plim" do pente) e o estalo do dente. Nao tem abafador:
// a nota soa ate morrer, por cima das seguintes.
function caixinha(s, inicio, m, forca) {
  const f = hz(m);
  const tau = 1.5 * Math.pow(2, -(m - 81) / 30);
  const parciais = [[1, 1.0, 1], [2, 0.14, 0.45], [2.76, 0.07, 0.22], [5.4, 0.1, 0.07]]
    .filter((p) => f * p[0] < TAXA * 0.45)
    .map((p) => ({ w: 2 * Math.PI * f * p[0], a: p[1], q: 1 / (tau * p[2]) }));
  somar(s, inicio, Math.round(tau * 6.5 * TAXA), (t) => {
    let a = 0.12 * ruido() * Math.exp(-t * 900);
    for (const p of parciais) a += p.a * Math.exp(-t * p.q) * Math.sin(p.w * t);
    return forca * (1 - Math.exp(-t / 0.0015)) * a;
  });
}

// A cama: o acorde em senoides, tres por nota e desafinadas entre si (e o que
// faz parecer um naipe e nao um apito), entrando e saindo devagar. A saida de
// um acorde cobre a entrada do seguinte.
function cama(s, inicio, notas, dur, forca) {
  const sobe = 1.1, desce = 1.6;
  const vozes = [];
  for (const m of notas) for (const c of [-6, 0, 6]) {
    vozes.push({ w: 2 * Math.PI * hz(m) * Math.pow(2, c / 1200), fase: aleatorio() * 6.2832, lfo: aleatorio() * 6.2832 });
  }
  somar(s, inicio, Math.round((dur + desce) * TAXA), (t) => {
    let env = t < sobe ? 0.5 - 0.5 * Math.cos(Math.PI * t / sobe) : 1;
    if (t > dur) env *= 0.5 + 0.5 * Math.cos(Math.PI * Math.min(1, (t - dur) / desce));
    let a = 0;
    for (const v of vozes) {
      const x = v.w * t + v.fase;
      a += (Math.sin(x) + 0.22 * Math.sin(2 * x) + 0.07 * Math.sin(3 * x)) * (1 + 0.15 * Math.sin(1.32 * t + v.lfo));
    }
    return forca * env * a / vozes.length;
  });
}

// Baixo sustentado: senoide com dois harmonicos que somem (sem eles a caixa
// pequena do notebook nao toca o grave).
function baixo(s, inicio, m, dur, forca) {
  const w = 2 * Math.PI * hz(m);
  const solta = 0.09;
  somar(s, inicio, Math.round((dur + solta * 6) * TAXA), (t) => {
    const ataque = 1 - Math.exp(-t / 0.008);
    const corpo = 0.55 + 0.45 * Math.exp(-t * 2.2);
    const fim = t < dur ? 1 : Math.exp(-(t - dur) / solta);
    return forca * ataque * corpo * fim
      * (Math.sin(w * t) + 0.45 * Math.sin(2 * w * t) * Math.exp(-t * 2.5) + 0.18 * Math.sin(3 * w * t) * Math.exp(-t * 5));
  });
}

// Pizzicato: corda beliscada e curta, com o ruido do dedo no ataque. E a
// corda abafada do retorno (design/sintetizar_retorno.js), com mais parciais.
function pizz(s, inicio, m, forca) {
  const f = hz(m);
  const queda = 7.5 * Math.pow(2, (m - 45) / 24);
  const parciais = [];
  for (let n = 1; n <= 6; n++) {
    if (f * n > TAXA * 0.45) break;
    parciais.push({ w: 2 * Math.PI * f * n, a: 1 / n, q: queda * (1 + 0.7 * (n - 1)) });
  }
  somar(s, inicio, Math.round(Math.min(0.9, 7 / queda) * TAXA), (t) => {
    let a = 0.3 * ruido() * Math.exp(-t * 220);
    for (const p of parciais) a += p.a * Math.exp(-t * p.q) * Math.sin(p.w * t);
    return forca * (1 - Math.exp(-t / 0.003)) * a;
  });
}

// Bumbo surdo: uma senoide que cai de 108 para 48 Hz. Mais batida de coracao
// que bateria.
function bumbo(s, inicio, forca) {
  somar(s, inicio, Math.round(0.4 * TAXA), (t) =>
    forca * Math.exp(-t * 13) * Math.sin(2 * Math.PI * (48 * t + (60 / 35) * (1 - Math.exp(-35 * t)))));
}

// Chocalho: um sopro de ruido sem grave.
function chocalho(s, inicio, forca) {
  let antes = 0;
  somar(s, inicio, Math.round(0.09 * TAXA), (t) => {
    const r = ruido();
    const agudo = r - antes; antes = r;
    return forca * Math.min(1, t / 0.004) * Math.exp(-t * 55) * agudo;
  });
}

// ------------------------------------------------------------------ a mesa

// Volume de uma pista contando so onde ela toca: uma pista que entra em
// metade da musica nao pode sair mais alta por causa do silencio.
function volume(s) {
  let pico = 0;
  for (const a of s) pico = Math.max(pico, Math.abs(a));
  if (pico === 0) return 0;
  let soma = 0, n = 0;
  for (const a of s) if (Math.abs(a) > pico * 0.02) { soma += a * a; n++; }
  return Math.sqrt(soma / n);
}

// Reverberacao de sala, no desenho de Schroeder (oito pentes abafados em
// paralelo, quatro passa-tudo em serie), com os atrasos do Freeverb pela
// metade, que esta taxa e metade da dele. Roda duas voltas no circulo e fica
// com a segunda: a cauda do fim ja esta soando no comeco.
function reverberar(envio) {
  const N = envio.length;
  const pentes = [558, 594, 638, 678, 711, 745, 778, 808].map((n) => ({ b: new Float32Array(n), i: 0, f: 0 }));
  const passa = [278, 220, 170, 112].map((n) => ({ b: new Float32Array(n), i: 0 }));
  const saida = new Float32Array(N);
  for (let volta = 0; volta < 2; volta++) {
    for (let k = 0; k < N; k++) {
      const x = envio[k];
      let y = 0;
      for (const p of pentes) {
        const fora = p.b[p.i];
        p.f = fora * 0.65 + p.f * 0.35;
        p.b[p.i] = x + p.f * 0.86;
        if (++p.i === p.b.length) p.i = 0;
        y += fora;
      }
      for (const a of passa) {
        const dentro = a.b[a.i];
        const fora = dentro - y;
        a.b[a.i] = y + dentro * 0.5;
        if (++a.i === a.b.length) a.i = 0;
        y = fora;
      }
      if (volta === 1) saida[k] = y;
    }
  }
  return saida;
}

function gravar(nome, s) {
  const dados = Buffer.alloc(s.length * 2);
  for (let i = 0; i < s.length; i++) dados.writeInt16LE(Math.round(Math.max(-1, Math.min(1, s[i])) * 32767), i * 2);
  const fmt = Buffer.alloc(24);
  fmt.write('fmt ', 0); fmt.writeUInt32LE(16, 4); fmt.writeUInt16LE(1, 8); fmt.writeUInt16LE(1, 10);
  fmt.writeUInt32LE(TAXA, 12); fmt.writeUInt32LE(TAXA * 2, 16); fmt.writeUInt16LE(2, 20); fmt.writeUInt16LE(16, 22);
  const data = Buffer.alloc(8);
  data.write('data', 0); data.writeUInt32LE(dados.length, 4);
  // O loop, do primeiro ao ultimo quadro: nove campos de cabecalho, um loop.
  const smpl = Buffer.alloc(8 + 36 + 24);
  smpl.write('smpl', 0); smpl.writeUInt32LE(36 + 24, 4);
  smpl.writeUInt32LE(Math.round(1e9 / TAXA), 8 + 8);
  smpl.writeUInt32LE(60, 8 + 12);
  smpl.writeUInt32LE(1, 8 + 28);
  smpl.writeUInt32LE(0, 8 + 36 + 4);
  smpl.writeUInt32LE(0, 8 + 36 + 8);
  smpl.writeUInt32LE(s.length - 1, 8 + 36 + 12);
  const riff = Buffer.alloc(12);
  riff.write('RIFF', 0); riff.writeUInt32LE(4 + fmt.length + data.length + dados.length + smpl.length, 4); riff.write('WAVE', 8);
  fs.writeFileSync(path.join(pasta, nome + '.wav'), Buffer.concat([riff, fmt, data, dados, smpl]));
}

// Uma faixa: `pistas` sao [nome, dB em relacao a melodia, quanto vai para a
// reverberacao, funcao que toca]. Cada pista e rendida sozinha e acertada pelo
// volume medido, e nao pela forca que o instrumento por acaso tem - e a
// mixagem possivel para quem nao ouve.
function faixa(nome, bpm, compassos, pistas) {
  const tempo = 60 / bpm;
  const N = Math.round(compassos * 4 * tempo * TAXA);
  // Onde cai a nota: compasso e tempo, com um nada de atraso de mao humana.
  const T = (compasso, t) => (compasso * 4 + t) * tempo + (aleatorio() - 0.5) * 0.012;
  const F = (forca) => forca * (0.92 + 0.16 * aleatorio());
  const seco = new Float32Array(N), envio = new Float32Array(N);
  for (const [, db, manda, tocar] of pistas) {
    const s = new Float32Array(N);
    tocar(s, T, F, tempo);
    const v = volume(s);
    if (v === 0) continue;
    const ganho = 0.1 * Math.pow(10, db / 20) / v;
    for (let i = 0; i < N; i++) { seco[i] += s[i] * ganho; envio[i] += s[i] * ganho * manda; }
  }
  const molhado = reverberar(envio);
  const sala = volume(seco) * Math.pow(10, -13 / 20) / (volume(molhado) || 1);
  const s = new Float32Array(N);
  // Tira o que sobrar de continua (duas voltas, para o filtro tambem fechar).
  let entrada = 0, fora = 0;
  for (let volta = 0; volta < 2; volta++) {
    for (let i = 0; i < N; i++) {
      const x = seco[i] + molhado[i] * sala;
      fora = 0.994 * (fora + x - entrada); entrada = x;
      s[i] = fora;
    }
  }
  let pico = 0, soma = 0;
  for (const a of s) pico = Math.max(pico, Math.abs(a));
  for (let i = 0; i < N; i++) { s[i] *= 0.7 / pico; soma += s[i] * s[i]; }
  gravar(nome, s);
  console.log(nome + '.wav: ' + (N / TAXA).toFixed(1) + ' s, ' + (20 * Math.log10(Math.sqrt(soma / N))).toFixed(1)
    + ' dB de volume, emenda de ' + Math.abs(s[0] - s[N - 1]).toFixed(4));
}

// ---------------------------------------------------------------- as faixas

// As notas do tema num instrumento. `de` e `ate` cortam por compasso, `sobe`
// transpoe e `em` desloca o compasso (a rua toca o tema no meio da faixa).
function tocar_tema(tema, de, ate, em, nota) {
  for (const [c, t, n, quanto] of tema) if (c >= de && c < ate) nota(c - de + em, t, midi(n), quanto);
}

// A mao esquerda do piano: o arpejo em colcheias, subindo e descendo.
function mao_esquerda(s, T, F, tempo, harmonia, forca) {
  harmonia.forEach((h, c) => {
    const a = ACORDES[h].arpejo;
    [0, 1, 2, 3, 4, 3, 2, 1].forEach((i, k) => piano(s, T(c, k / 2), midi(a[i]), tempo * 0.9, F(k === 0 ? forca * 1.2 : forca)));
  });
}

function a_cama(s, T, tempo, harmonia) {
  harmonia.forEach((h, c) => cama(s, T(c, 0), ACORDES[h].cama.map(midi), tempo * 4, 1));
}

faixa('abertura', 72, 16, [
  ['melodia', 0, 0.3, (s, T, F, tempo) =>
    tocar_tema(TEMA, 0, 16, 0, (c, t, m, q) => piano(s, T(c, t), m, q * tempo * 0.98, F(t === 0 ? 0.85 : 0.75)))],
  ['dobra', -11, 0.35, (s, T, F) =>
    tocar_tema(TEMA, 8, 16, 8, (c, t, m) => caixinha(s, T(c, t), m + 12, F(0.8)))],
  ['mao esquerda', -8, 0.22, (s, T, F, tempo) => mao_esquerda(s, T, F, tempo, HARMONIA, 0.5)],
  ['cama', -11, 0.4, (s, T, F, tempo) => a_cama(s, T, tempo, HARMONIA)],
  ['baixo', -9, 0.05, (s, T, F, tempo) =>
    HARMONIA.forEach((h, c) => { if (c >= 4) baixo(s, T(c, 0), midi(ACORDES[h].baixo), tempo * 3.8, F(0.8)); })],
]);

faixa('casa', 63, 16, [
  ['melodia', 0, 0.35, (s, T, F) =>
    tocar_tema(TEMA, 0, 16, 0, (c, t, m) => caixinha(s, T(c, t), m + 12, F(t === 0 ? 0.9 : 0.8)))],
  // O acompanhamento da caixinha: uma nota por tempo, raiz, oitava, terca, oitava.
  ['arpejo', -7, 0.3, (s, T, F) =>
    HARMONIA.forEach((h, c) => {
      const a = ACORDES[h].arpejo;
      [0, 2, 3, 2].forEach((i, k) => caixinha(s, T(c, k), midi(a[i]) + 12, F(k === 0 ? 0.8 : 0.6)));
    })],
  ['cama', -14, 0.4, (s, T, F, tempo) => a_cama(s, T, tempo, HARMONIA)],
]);

// A rua: quatro partes de oito compassos. 1, so o passo (baixo e acordes em
// pizzicato); 2 e 3, o tema por cima, com bumbo e chocalho; 4, o passo para e
// ficam a cama, o baixo longo e uns sinos soltos.
const RUA_1 = ['Am', 'Am', 'F', 'G', 'Am', 'Am', 'F', 'E'];
const RUA_4 = ['Am', 'Am', 'F', 'F', 'Dm', 'Dm', 'E', 'E'];
const RUA = RUA_1.concat(HARMONIA, RUA_4);
const SINOS = [
  [24, 0, 'E6'], [24, 2, 'A5'], [25, 1, 'C6'],
  [26, 0, 'F6'], [26, 2, 'C6'], [27, 1, 'A5'],
  [28, 0, 'F6'], [28, 2, 'D6'], [29, 1, 'A5'],
  [30, 0, 'E6'], [30, 2, 'B5'], [31, 1, 'G#5'], [31, 3, 'B5'],
];
faixa('rua', 100, 32, [
  ['baixo em pizzicato', -2, 0.15, (s, T, F) =>
    RUA.forEach((h, c) => {
      if (c >= 24) return;
      const a = ACORDES[h].arpejo;
      pizz(s, T(c, 0), midi(a[0]), F(0.9));
      pizz(s, T(c, 2), midi(a[1]), F(0.75));
      pizz(s, T(c, 3.5), midi(a[0]), F(0.5));
    })],
  ['acordes em pizzicato', -8, 0.25, (s, T, F) =>
    RUA.forEach((h, c) => {
      if (c >= 24) return;
      for (const t of [1, 3]) for (const n of ACORDES[h].cama) pizz(s, T(c, t), midi(n), F(0.6));
    })],
  ['melodia', -3, 0.3, (s, T, F, tempo) =>
    tocar_tema(TEMA, 0, 16, 8, (c, t, m, q) => piano(s, T(c, t), m, q * tempo * 0.98, F(t === 0 ? 0.75 : 0.65)))],
  ['dobra', -13, 0.35, (s, T, F) =>
    tocar_tema(TEMA, 8, 16, 16, (c, t, m) => caixinha(s, T(c, t), m + 12, F(0.8)))],
  ['bumbo', -9, 0, (s, T, F) => {
    for (let c = 8; c < 24; c++) for (const t of [0, 2]) bumbo(s, T(c, t), F(1));
  }],
  ['chocalho', -20, 0.1, (s, T, F) => {
    for (let c = 8; c < 24; c++) for (const t of [0.5, 1.5, 2.5, 3.5]) chocalho(s, T(c, t), F(t === 1.5 || t === 3.5 ? 1 : 0.7));
  }],
  ['cama', -12, 0.4, (s, T, F, tempo) => a_cama(s, T, tempo, RUA)],
  ['baixo longo', -6, 0.05, (s, T, F, tempo) => {
    for (let c = 24; c < 32; c++) baixo(s, T(c, 0), midi(ACORDES[RUA[c]].baixo), tempo * 3.8, F(0.8));
  }],
  ['sinos', -9, 0.45, (s, T, F) => {
    for (const [c, t, n] of SINOS) caixinha(s, T(c, t), midi(n), F(0.8));
  }],
]);

faixa('vitoria', 84, 16, [
  ['melodia', 0, 0.3, (s, T, F, tempo) =>
    tocar_tema(TEMA_FELIZ, 0, 16, 0, (c, t, m, q) => piano(s, T(c, t), m, q * tempo * 0.98, F(t === 0 ? 0.9 : 0.8)))],
  ['dobra', -8, 0.35, (s, T, F) =>
    tocar_tema(TEMA_FELIZ, 0, 16, 0, (c, t, m) => caixinha(s, T(c, t), m + 12, F(0.8)))],
  ['mao esquerda', -7, 0.22, (s, T, F, tempo) => mao_esquerda(s, T, F, tempo, HARMONIA_FELIZ, 0.55)],
  ['cama', -9, 0.4, (s, T, F, tempo) => a_cama(s, T, tempo, HARMONIA_FELIZ)],
  ['baixo', -7, 0.05, (s, T, F, tempo) =>
    HARMONIA_FELIZ.forEach((h, c) => {
      for (const t of [0, 2]) baixo(s, T(c, t), midi(ACORDES[h].baixo), tempo * 1.9, F(t === 0 ? 0.85 : 0.7));
    })],
]);
