// O retrato do Dr. Anderson Farias para a caixa de fala (02/12/2026).
//
// O Joao, jogando em 01/12: "muda a foto do anderson farias, essa imagem ta
// muito diferente da do antonio e nem temos direitos sobre o rosto da pessoa
// que a pessoa que fez isso usou [...] crie uma no mesmo estilo do antonio,
// mesmo nome e caracteristicas". O retrato de antes era a arte da equipe
// reduzida. Este e um personagem inventado, desenhado aqui, na linguagem dos
// retratos do Antonio e do protagonista (rua/arte/antonio/retrato.png,
// rua/arte/jogador/retrato.png): busto de frente, 64 x 64, fundo oliva chapado,
// contorno preto de 1 px, pele em dois ou tres tons, luz de cima.
//
// Quem ele e (design/narrativa.md): quarentao, cabelo curto escuro com
// entradas, pele morena, cara seria, jaqueta de couro marrom com gola de pelo
// creme, camiseta branca.
//
// **O desenho e uma fonte de texto** (o metodo da rodada 3): a metade esquerda
// do rosto e do busto esta escrita abaixo, linha a linha, em letras de uma
// paleta; a direita e o espelho dela, e uns poucos pixels quebram a simetria
// no fim (a luz no cabelo, os fios grisalhos). Mudou o desenho, muda-se a
// grade e roda-se de novo:
//
//   node design/desenhar_retrato_do_doutor.js rua/arte/doutor/retrato.png
//
// A paleta: o fundo, o contorno e o cabelo sao os do retrato do Antonio; a
// pele e um degrau abaixo da dele (a sombra do rosto do Antonio e o tom cheio
// daqui, e a luz e o tom medio do protagonista: pele morena); o couro e o marrom das alcas da mochila do
// protagonista; a camiseta e o branco-cinza da estampa do Antonio. So o creme
// da gola e rampa nova (tres tons), porque nenhum retrato tinha creme.
const fs = require('fs');
const zlib = require('zlib');

const PALETA = {
  '.': '3b473d', // fundo
  K: '060301', // contorno
  H: '150a09', // cabelo
  h: '2d1c1a', // cabelo, luz
  G: '6c6a73', // fio grisalho
  S: 'a4776b', // pele
  s: '896057', // pele, sombra
  d: '68463d', // pele, sombra funda
  L: 'b5887b', // pele, luz
  W: 'd0ced7', // branco do olho
  I: '2d1c1a', // iris
  J: '4e312e', // couro
  j: '382522', // couro, sombra
  B: '68463d', // couro, brilho
  C: 'd9cfb6', // gola de pelo
  c: 'b3a68a', // gola, meio-tom
  e: '8a7d63', // gola, sombra
  T: 'c4c0c4', // camiseta
  t: '8a8791', // camiseta, sombra
};

// O pelo da gola: claro, com tufos de meio-tom em diagonal e a sombra embaixo
// de cada tufo. `x` e `y` sao os da tela, para o desenho nao mudar de uma
// rodada para a outra.
function pelo(n, x, y) {
  let s = '';
  for (let k = 0; k < n; k++) {
    const u = (x + k) + y * 2;
    s += u % 7 === 0 ? 'c' : u % 7 === 1 && y % 2 === 0 ? 'e' : 'C';
  }
  return s;
}

// O couro: a base, com a sombra junto do contorno de dentro e um brilho curto
// no alto do ombro.
function couro(n, x, y) {
  let s = '';
  for (let k = 0; k < n; k++) {
    const xx = x + k;
    if (k >= n - 2) s += 'j';
    else if (y >= 49 && y <= 54 && xx >= 7 && xx <= 9 && (xx + y) % 2 === 0) s += 'B';
    else if (k === 0) s += 'j';
    else s += 'J';
  }
  return s;
}

// A metade esquerda (x de 0 a 31), de cima para baixo. Cada linha e uma lista
// de pedacos: texto literal, ou [funcao, quantos].
const P = pelo, Co = couro;
const ESQUERDA = [
  ['................................'],
  ['................................'],
  ['................................'],
  ['............................KKKK'],
  ['.........................KKKHhHH'],
  ['.......................KKHHhHHhH'],
  ['.....................KKHHhHHhHHh'],
  ['....................KHHHhHHhHHhH'],
  ['...................KHHHhHHhHHhHH'],
  ['..................KHHHHhHHHhHHHH'],
  ['..................KHHHssssHHHHHH'],
  ['..................KHHHsSSSSsHHHH'],
  ['..................KHHsSSSLLSsHHH'],
  ['..................KHHsSSSLLLSSss'],
  ['...................KHHSSSSLLLSSS'],
  ['...................KHHSSSSSSSSSS'],
  ['...................KHHSSSSSSSSSS'],
  ['...................KHHSSSSSSSSSS'],
  ['...................KHHsSSSSSssss'],
  ['...................KHHsSSSSSSSSS'],
  ['...................KHhsSSSSSSSSS'],
  ['...................KHHsSSSSSSSSS'],
  ['...................KHhsSSSSSSSSS'],
  ['...................KHHsSSSSSSSSS'],
  ['...................KHsSKKKKKSSSs'],
  ['...................KHsSSSKKKKKSs'],
  ['................KKKKsSSsssssssdS'],
  ['...............KSSsdsSSKKKKKKSsL'],
  ['...............KSdsdsSSKWIIWKSsL'],
  ['...............KSdsdsSSsddddsSsL'],
  ['...............KSSsdsSSSssssSSsL'],
  ['...............KsSsdsSSSSSSSSSsL'],
  ['...............KssddsSSSSSSSSSsL'],
  ['................KKKKsSSSSSSSSSsL'],
  ['...................KsSSSSSSSSsSL'],
  ['...................KsSSSSSSSSSsd'],
  ['....................KssSSSSSSSss'],
  ['....................KsssSSSSssss'],
  ['....................KsssSSsddddd'],
  ['....................KsssSSdsSSSS'],
  ['.....................KsssssSssss'],
  ['..................KKKKKssssSSSSS'],
  ['.................K', [P, 5], 'KKssSSSSS'],
  ['...............K', [P, 9], 'KKKssss'],
  ['.............K', [P, 10], 'KdddKKKK'],
  ['............K', [P, 12], 'Kdddddd'],
  ['...........K', [P, 14], 'Kdssss'],
  ['..........K', [P, 16], 'Kssss'],
  ['.......K', [Co, 3], 'K', [P, 16], 'Ksss'],
  ['......K', [Co, 5], 'K', [P, 15], 'KKKK'],
  ['.....K', [Co, 7], 'K', [P, 14], 'KTTT'],
  ['....K', [Co, 9], 'K', [P, 14], 'KTT'],
  ['....K', [Co, 10], 'K', [P, 13], 'KTT'],
  ['...K', [Co, 12], 'K', [P, 12], 'KtT'],
  ['...K', [Co, 13], 'K', [P, 12], 'KT'],
  ['...K', [Co, 14], 'K', [P, 11], 'KT'],
  ['..K', [Co, 16], 'K', [P, 10], 'Kt'],
  ['..K', [Co, 17], 'K', [P, 10], 'K'],
  ['..K', [Co, 18], 'K', [P, 9], 'K'],
  ['..K', [Co, 20], 'K', [P, 7], 'K'],
  ['..K', [Co, 23], 'K', [P, 4], 'K'],
  ['..K', [Co, 25], 'KKKK'],
  ['..K', [Co, 28], 'K'],
  ['..K', [Co, 28], 'K'],
];

// O que quebra a simetria, depois do espelho: [x, y, letra].
const RETOQUES = [
  // O ziper: a linha do meio so de um lado.
  [32, 57, 'j'], [32, 58, 'j'], [32, 59, 'j'], [32, 60, 'j'], [32, 61, 'j'], [32, 62, 'j'], [32, 63, 'j'],
];

function linha(pedacos, y) {
  let s = '';
  for (const p of pedacos) s += typeof p === 'string' ? p : p[0](p[1], s.length, y);
  if (s.length !== 32) throw new Error('linha ' + y + ' tem ' + s.length + ' letras, e nao 32: ' + s);
  return s;
}

const TABELA_CRC = (() => {
  const t = new Uint32Array(256);
  for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; t[n] = c >>> 0; }
  return t;
})();
function crc(buf) { let c = 0xffffffff; for (const b of buf) c = TABELA_CRC[(c ^ b) & 255] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; }
function gravarPng(arquivo, w, h, rgba) {
  const cru = Buffer.alloc(h * (w * 4 + 1));
  for (let y = 0; y < h; y++) rgba.copy(cru, y * (w * 4 + 1) + 1, y * w * 4, (y + 1) * w * 4);
  const pedaco = (tipo, dados) => {
    const b = Buffer.alloc(dados.length + 12);
    b.writeUInt32BE(dados.length, 0); b.write(tipo, 4, 'ascii'); dados.copy(b, 8);
    b.writeUInt32BE(crc(b.subarray(4, dados.length + 8)), dados.length + 8);
    return b;
  };
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(w, 0); ihdr.writeUInt32BE(h, 4); ihdr[8] = 8; ihdr[9] = 6;
  fs.writeFileSync(arquivo, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    pedaco('IHDR', ihdr), pedaco('IDAT', zlib.deflateSync(cru, { level: 9 })), pedaco('IEND', Buffer.alloc(0))]));
}

if (ESQUERDA.length !== 64) throw new Error('a grade tem ' + ESQUERDA.length + ' linhas, e nao 64');
const grade = ESQUERDA.map((pedacos, y) => {
  const e = linha(pedacos, y);
  return (e + e.split('').reverse().join('')).split('');
});
for (const [x, y, letra] of RETOQUES) grade[y][x] = letra;
// A luz vem da esquerda de quem olha: o cabelo da direita fica sem os fios claros.
for (let y = 0; y < 16; y++) for (let x = 35; x < 64; x++) if (grade[y][x] === 'h') grade[y][x] = 'H';

const rgba = Buffer.alloc(64 * 64 * 4);
grade.forEach((l, y) => l.forEach((letra, x) => {
  const hex = PALETA[letra];
  if (!hex) throw new Error('letra sem cor na linha ' + y + ': ' + letra);
  const i = (y * 64 + x) * 4;
  rgba[i] = parseInt(hex.slice(0, 2), 16); rgba[i + 1] = parseInt(hex.slice(2, 4), 16); rgba[i + 2] = parseInt(hex.slice(4, 6), 16); rgba[i + 3] = 255;
}));
const destino = process.argv[2] || 'rua/arte/doutor/retrato.png';
gravarPng(destino, 64, 64, rgba);
console.log('retrato do doutor:', destino);
