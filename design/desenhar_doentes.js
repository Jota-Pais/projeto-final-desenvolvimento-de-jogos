// Os doentes do hospital, deitados nas macas (02/12/2026).
//
// O Joao, jogando em 01/12: "o hospital poderia ter mais algumas pessoas
// doentes [...] o anderson poderia acabar sendo morto por uma das pessoas que
// estao no hospital e viraram zumbi". Sao tres desenhos para a campanha por em
// cima das macas (rua/arte/objetos/maca.png):
//
//   doente_0  um homem de cabelo escuro, dormindo, de lencol branco;
//   doente_1  uma mulher de cabelo comprido, de cobertor verde, com um braco
//             enfaixado;
//   doente_2  o que esta virando: a pele ja cinza-esverdeada do zumbi, os
//             olhos vermelhos e sangue no lencol.
//
// **Cada PNG tem o tamanho da maca (60 x 44) e fundo transparente**: e so
// desenhar por cima dela, no mesmo canto - a cabeca cai no travesseiro, que
// fica a esquerda, e o corpo cobre o colchao ate a manta dobrada no pe.
//
// O traco e o da mobilia (1 px do desenho = 1 px do mundo, o dobro do pixel
// dos bonecos): contorno escuro de 1 px, tres tons por material. A paleta e a
// da propria maca (lencol, cobertor, sangue, contorno) mais a pele e o cabelo
// dos retratos do elenco; a pele do que esta virando e a do zumbi.
//
// O desenho e uma fonte de texto: a cabeca de cada um e uma grade de letras
// de 9 x 9 (vista de cima, o alto da cabeca para a esquerda), e o corpo
// debaixo do pano sai de uma regra so, com o que muda de um para o outro.
//
// Uso: node design/desenhar_doentes.js rua/arte/hospital [conferencia.png]
// Com o segundo argumento grava os tres ja em cima da maca, lado a lado.
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const L = 60, A = 44;
const CONTORNO = '17130f';
// Onde a cabeca comeca (o travesseiro da maca vai de x 7 a 17, y 8 a 16) e
// onde o corpo comeca e acaba.
const CABECA = [8, 8];
const OMBRO = 17, PE = 46;
const MEIO = 12; // a linha do meio do corpo

const CABECAS = {
  homem: [
    '..KKKKK..',
    '.KHHSSSK.',
    'KHHSSSSSK',
    'KHHSeSSSK',
    'KHHSSSsbK',
    'KHHSeSSSK',
    'KHHSSSSSK',
    '.KHHSSSK.',
    '..KKKKK..',
  ],
  mulher: [
    '.HKKKKK..',
    'HHHHSSSK.',
    'HHHSSSSSK',
    'HHHSeSSSK',
    'HHHSSSsbK',
    'HHHSeSSSK',
    'HHHSSSSSK',
    'HHHHSSSKH',
    '.HKKKKKHH',
  ],
  virando: [
    '..KKKKK..',
    '.KHSSSSK.',
    'KHSSSSSSK',
    'KHSSvSSSK',
    'KHSSSSsbK',
    'KHSSvSSSK',
    'KHSSSSSSK',
    '.KHSSSSK.',
    '..KKKKK..',
  ],
};

const DOENTES = [
  { nome: 'doente_0', dobrado: true, cabeca: 'homem', pele: ['ddad9f', 'b5887b'], cabelo: '2d1c1a', pano: ['e6e7de', 'c9cbc2', '9ea199'], roupa: '9fb0aa', sangue: false, faixa: false },
  { nome: 'doente_1', cabeca: 'mulher', pele: ['dcaa99', 'a4776b'], cabelo: '68463d', pano: ['71827c', '5a6964', '43484b'], roupa: '9fb0aa', sangue: false, faixa: true },
  { nome: 'doente_2', cabeca: 'virando', pele: ['989b87', '787776'], cabelo: '2d2e2e', pano: ['e6e7de', 'c9cbc2', '9ea199'], roupa: '9fb0aa', sangue: true, faixa: false },
];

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
function lerPng(arquivo) {
  const buf = fs.readFileSync(arquivo);
  let i = 8, w = 0, h = 0, idat = [];
  while (i < buf.length) {
    const n = buf.readUInt32BE(i), t = buf.toString('ascii', i + 4, i + 8);
    const d = buf.subarray(i + 8, i + 8 + n);
    if (t === 'IHDR') { w = d.readUInt32BE(0); h = d.readUInt32BE(4); }
    if (t === 'IDAT') idat.push(d);
    i += n + 12;
  }
  const cru = zlib.inflateSync(Buffer.concat(idat));
  const rgba = Buffer.alloc(w * h * 4);
  const linha = w * 4;
  for (let y = 0; y < h; y++) {
    const f = cru[y * (linha + 1)];
    for (let x = 0; x < linha; x++) {
      const v = cru[y * (linha + 1) + 1 + x];
      const a = x >= 4 ? rgba[y * linha + x - 4] : 0;
      const b = y > 0 ? rgba[(y - 1) * linha + x] : 0;
      const c = x >= 4 && y > 0 ? rgba[(y - 1) * linha + x - 4] : 0;
      let p = 0;
      if (f === 1) p = a; else if (f === 2) p = b; else if (f === 3) p = (a + b) >> 1;
      else if (f === 4) { const q = a + b - c; const pa = Math.abs(q - a), pb = Math.abs(q - b), pc = Math.abs(q - c); p = pa <= pb && pa <= pc ? a : pb <= pc ? b : c; }
      rgba[y * linha + x] = (v + p) & 255;
    }
  }
  return { w, h, rgba };
}

function desenhar(d) {
  const g = [];
  for (let y = 0; y < A; y++) g.push(new Array(L).fill(''));
  const por = (x, y, cor) => { if (x >= 0 && y >= 0 && x < L && y < A) g[y][x] = cor; };
  const [claro, meio, escuro] = d.pano;

  // O corpo debaixo do pano: largo no ombro (5 px para cada lado do meio),
  // afinando ate os pes, que fazem dois calombos no fim.
  const meia = (x) => (x < OMBRO + 3 ? 4 + (x - OMBRO > 0 ? 1 : 0) : x < 36 ? 5 : x < 42 ? 4 : 3);
  for (let x = OMBRO; x <= PE; x++) {
    const m = meia(x);
    for (let y = MEIO - m; y <= MEIO + m; y++) {
      // A luz vem de cima: o alto do corpo claro, a barriga no meio-tom, o
      // lado de baixo na sombra.
      const cor = y <= MEIO - m + 1 ? claro : y >= MEIO + m - 1 ? escuro : y > MEIO + 1 ? meio : claro;
      por(x, y, cor);
    }
    por(x, MEIO - m - 1, CONTORNO);
    por(x, MEIO + m + 1, CONTORNO);
  }
  // O vao entre as pernas, do joelho para baixo, e os dois pes.
  for (let x = 37; x <= PE; x++) por(x, MEIO, meio);
  for (let y = MEIO - meia(PE); y <= MEIO + meia(PE); y++) por(PE + 1, y, CONTORNO);
  por(PE + 1, MEIO, '');
  for (const dy of [-2, 2]) { por(PE + 1, MEIO + dy, claro); por(PE + 2, MEIO + dy - 1, CONTORNO); por(PE + 2, MEIO + dy, CONTORNO); por(PE + 2, MEIO + dy + 1, CONTORNO); }
  // As dobras do pano: riscos curtos de meio-tom, atravessados.
  for (const x of [26, 33]) for (let k = 0; k < 3; k++) por(x + k, MEIO - 3 + k, meio);

  // O peito: a camisola aparece do ombro ate onde o pano comeca, com a dobra.
  for (let x = OMBRO; x <= OMBRO + 3; x++) for (let y = MEIO - meia(x); y <= MEIO + meia(x); y++) por(x, y, d.roupa);
  for (let y = MEIO - meia(OMBRO + 4); y <= MEIO + meia(OMBRO + 4); y++) por(OMBRO + 4, y, escuro);
  // O pescoco, entre a cabeca e o peito.
  for (let y = MEIO - 1; y <= MEIO + 1; y++) { por(OMBRO - 1, y, d.pele[1]); por(OMBRO, y, d.pele[1]); }

  // Os bracos por cima do pano, com a mao na ponta: estendidos ao lado do
  // corpo, ou (`dobrado`) o de cima atravessado sobre a barriga.
  for (const lado of [-1, 1]) {
    const dobrado = d.dobrado && lado < 0;
    const pontos = [];
    for (let k = 0; k <= 10; k++) {
      // Do ombro para a mao: reto ao longo do corpo, ou descendo para o meio.
      const x = OMBRO + 3 + (dobrado ? Math.min(k, 6) : k);
      const y = MEIO + lado * 5 - (dobrado ? lado * Math.max(0, k - 5) : 0);
      pontos.push([x, y, k]);
    }
    for (const [x, y] of pontos) for (const [dx, dy] of [[0, -1], [0, 2], [-1, 0], [-1, 1], [1, 0], [1, 1]]) por(x + dx, y + dy, CONTORNO);
    for (const [x, y, k] of pontos) {
      const manga = k <= 2;
      const faixa = d.faixa && lado > 0 && k >= 5 && k <= 7;
      por(x, y, manga ? d.roupa : faixa ? 'e6e7de' : d.pele[0]);
      por(x, y + 1, manga ? d.roupa : faixa ? 'c9cbc2' : d.pele[1]);
    }
  }
  // O sangue do que esta virando: uma mancha no pano, na altura da barriga.
  if (d.sangue) for (const [x, y, cor] of [[27, 10, '8a4a3a'], [28, 10, '8a4a3a'], [28, 11, '6a352c'], [29, 11, '8a4a3a'], [29, 12, '8a4a3a'], [30, 12, '6a352c'], [30, 13, '8a4a3a'], [27, 11, '8a4a3a'], [31, 11, '8a4a3a'], [26, 13, '8a4a3a']]) por(x, y, cor);

  // A cabeca, da grade.
  const letras = { K: CONTORNO, H: d.cabelo, S: d.pele[0], s: d.pele[1], e: '2d1c1a', b: '68463d', v: 'ac554c' };
  CABECAS[d.cabeca].forEach((linha, j) => linha.split('').forEach((letra, i) => { if (letra !== '.') por(CABECA[0] + i, CABECA[1] + j, letras[letra]); }));
  return g;
}

const destino = process.argv[2] || 'rua/arte/hospital';
fs.mkdirSync(destino, { recursive: true });
const prontos = [];
for (const d of DOENTES) {
  const g = desenhar(d);
  const rgba = Buffer.alloc(L * A * 4);
  g.forEach((l, y) => l.forEach((hex, x) => {
    if (hex === '') return;
    const i = (y * L + x) * 4;
    rgba[i] = parseInt(hex.slice(0, 2), 16); rgba[i + 1] = parseInt(hex.slice(2, 4), 16); rgba[i + 2] = parseInt(hex.slice(4, 6), 16); rgba[i + 3] = 255;
  }));
  gravarPng(path.join(destino, d.nome + '.png'), L, A, rgba);
  prontos.push(rgba);
  console.log(d.nome + ': ' + path.join(destino, d.nome + '.png'));
}

// A conferencia: os tres em cima da maca, lado a lado, sobre o piso claro.
if (process.argv[3]) {
  const maca = lerPng(path.join(__dirname, '..', 'rua', 'arte', 'objetos', 'maca.png'));
  const larg = (L + 6) * prontos.length + 6, alt = A + 12;
  const fora = Buffer.alloc(larg * alt * 4);
  for (let i = 0; i < larg * alt; i++) { fora[i * 4] = 0xb9; fora[i * 4 + 1] = 0xb6; fora[i * 4 + 2] = 0xa8; fora[i * 4 + 3] = 255; }
  prontos.forEach((rgba, n) => {
    for (const camada of [maca.rgba, rgba]) for (let y = 0; y < A; y++) for (let x = 0; x < L; x++) {
      const de = (y * L + x) * 4;
      if (camada[de + 3] < 128) continue;
      camada.copy(fora, ((y + 6) * larg + 6 + n * (L + 6) + x) * 4, de, de + 4);
    }
  });
  gravarPng(process.argv[3], larg, alt, fora);
  console.log('conferencia: ' + process.argv[3]);
}
