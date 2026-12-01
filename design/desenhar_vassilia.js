// Desenha a Vassilia - a "esposa" do doutor Farias, que e uma vassoura de
// peruca deitada na maca do hospital (rua/campanha.gd, a revelacao do ultimo
// dia) - e grava <pasta>/vassilia.png. Por regra, sem dependencia, como
// desenhar_armas.js: PNG montado na mao (zlib do Node).
// Uso: node design/desenhar_vassilia.js rua/arte/objetos
//
// Deitada de lado, a cabeca para a esquerda: a peruca, a piacava com o rosto
// que o doutor pintou (dois olhos e a boca de batom), a amarracao, e o cabo
// debaixo do lencol ate a ponta, que sobra para fora como pe. O tamanho e o
// dos moveis da rua (40 px = 1 m): cabe em cima de rua/arte/objetos/maca.png.
const zlib = require('zlib');
const fs = require('fs');
const path = require('path');

const L = 74;
const A = 26;

// A paleta apagada da arte da rua: contorno, madeira do cabo, piacava,
// peruca, lencol, batom.
const COR = {
  contorno: [0x05, 0x04, 0x03, 255],
  cabo: [0x7a, 0x5a, 0x3c, 255],
  cabo_claro: [0x9a, 0x76, 0x50, 255],
  palha: [0xb8, 0x9a, 0x4e, 255],
  palha_clara: [0xd2, 0xb8, 0x6c, 255],
  palha_escura: [0x8c, 0x72, 0x38, 255],
  amarra: [0x6e, 0x2c, 0x26, 255],
  peruca: [0x5a, 0x2e, 0x20, 255],
  peruca_clara: [0x80, 0x48, 0x30, 255],
  peruca_escura: [0x3a, 0x1c, 0x16, 255],
  lencol: [0xc4, 0xc6, 0xbc, 255],
  lencol_claro: [0xdc, 0xde, 0xd4, 255],
  lencol_sombra: [0x96, 0x9a, 0x92, 255],
  batom: [0xa8, 0x30, 0x34, 255],
  olho: [0x1a, 0x16, 0x14, 255],
};

const tela = [];
for (let y = 0; y < A; y++) {
  const linha = [];
  for (let x = 0; x < L; x++) linha.push(null);
  tela.push(linha);
}

function ponto(x, y, cor) {
  if (x >= 0 && x < L && y >= 0 && y < A) tela[y][x] = cor;
}

function caixa(x, y, largura, altura, cor) {
  for (let j = y; j < y + altura; j++) for (let i = x; i < x + largura; i++) ponto(i, j, cor);
}

function elipse(cx, cy, rx, ry, cor) {
  for (let y = Math.floor(cy - ry); y <= Math.ceil(cy + ry); y++) {
    for (let x = Math.floor(cx - rx); x <= Math.ceil(cx + rx); x++) {
      const dx = (x - cx) / rx;
      const dy = (y - cy) / ry;
      if (dx * dx + dy * dy <= 1) ponto(x, y, cor);
    }
  }
}

const meio = 13;

// O cabo, de uma ponta a outra (o lencol cobre so o fim dele, depois).
caixa(29, meio - 1, 44, 3, COR.cabo);
caixa(29, meio - 1, 44, 1, COR.cabo_claro);

// A piacava: o "rosto". Abre em leque para a ponta de fora (a esquerda), como
// vassoura - e o que faz ela se ler como vassoura mesmo de peruca.
for (let x = 11; x <= 27; x++) {
  const abre = Math.round(10 - (x - 11) * 0.34);
  caixa(x, meio - abre, 1, abre * 2 + 1, COR.palha);
}
// Os fios: riscos claros e escuros ao comprido.
for (let y = meio - 9; y <= meio + 9; y += 2) {
  for (let x = 12; x <= 26; x++) {
    if (tela[y] && tela[y][x] === COR.palha) ponto(x, y, (x + y) % 3 === 0 ? COR.palha_escura : COR.palha_clara);
  }
}
// A amarracao, onde o cabo entra na piacava.
caixa(27, meio - 4, 3, 9, COR.amarra);

// O rosto que o doutor pintou: dois olhos e a boca de batom. Ela esta
// deitada de lado, entao os olhos ficam um em cima do outro.
caixa(18, meio - 5, 2, 2, COR.olho);
caixa(18, meio + 4, 2, 2, COR.olho);
caixa(23, meio - 2, 1, 5, COR.batom);
ponto(22, meio - 2, COR.batom);
ponto(22, meio + 2, COR.batom);

// A peruca, por cima da ponta: cachos.
elipse(8, meio, 7.2, 10.5, COR.peruca);
elipse(12, meio - 8, 3.6, 3.2, COR.peruca);
elipse(12, meio + 8, 3.6, 3.2, COR.peruca);
for (const [x, y] of [[4, meio - 5], [7, meio - 8], [3, meio + 1], [6, meio + 6], [10, meio - 3], [9, meio + 3], [12, meio + 8]]) {
  ponto(x, y, COR.peruca_clara);
  ponto(x + 1, y, COR.peruca_clara);
}
for (const [x, y] of [[5, meio - 2], [8, meio + 1], [4, meio + 5], [9, meio - 6], [11, meio + 6], [6, meio + 9]]) {
  ponto(x, y, COR.peruca_escura);
  ponto(x, y + 1, COR.peruca_escura);
}

// O lencol, puxado so ate a "cintura": um bom pedaco de cabo fica a mostra
// entre a piacava e ele, e a ponta sobra para fora como pe.
caixa(47, meio - 8, 21, 17, COR.lencol);
caixa(47, meio - 8, 21, 2, COR.lencol_claro);
caixa(47, meio + 7, 21, 2, COR.lencol_sombra);
// A dobra do lencol e o volume magro do cabo por baixo.
caixa(47, meio - 8, 2, 17, COR.lencol_claro);
caixa(50, meio - 2, 17, 1, COR.lencol_claro);
caixa(50, meio + 2, 17, 1, COR.lencol_sombra);
for (let x = 53; x < 66; x += 6) caixa(x, meio + 4, 1, 3, COR.lencol_sombra);

// O contorno: todo pixel vazio encostado num cheio.
const borda = [];
for (let y = 0; y < A; y++) {
  for (let x = 0; x < L; x++) {
    if (tela[y][x]) continue;
    const vizinhos = [[1, 0], [-1, 0], [0, 1], [0, -1]];
    if (vizinhos.some(([dx, dy]) => tela[y + dy] && tela[y + dy][x + dx])) borda.push([x, y]);
  }
}
for (const [x, y] of borda) tela[y][x] = COR.contorno;

function crc32(buf) {
  let crc = 0xffffffff;
  for (let i = 0; i < buf.length; i++) {
    crc ^= buf[i];
    for (let k = 0; k < 8; k++) crc = (crc >>> 1) ^ (0xedb88320 & -(crc & 1));
  }
  return (~crc) >>> 0;
}

function chunk(tipo, dados) {
  const tamanho = Buffer.alloc(4);
  tamanho.writeUInt32BE(dados.length);
  const corpo = Buffer.concat([Buffer.from(tipo, 'ascii'), dados]);
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(crc32(corpo));
  return Buffer.concat([tamanho, corpo, crc]);
}

const ihdr = Buffer.alloc(13);
ihdr.writeUInt32BE(L, 0);
ihdr.writeUInt32BE(A, 4);
ihdr[8] = 8; ihdr[9] = 6; ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0;
const linhas = [];
for (let y = 0; y < A; y++) {
  const bytes = [0];
  for (let x = 0; x < L; x++) bytes.push(...(tela[y][x] || [0, 0, 0, 0]));
  linhas.push(Buffer.from(bytes));
}
const bytes = Buffer.concat([
  Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
  chunk('IHDR', ihdr),
  chunk('IDAT', zlib.deflateSync(Buffer.concat(linhas))),
  chunk('IEND', Buffer.alloc(0)),
]);

const pasta = process.argv[2];
if (!pasta) throw new Error('passe a pasta de saida');
fs.mkdirSync(pasta, { recursive: true });
fs.writeFileSync(path.join(pasta, 'vassilia.png'), bytes);
console.log('vassilia: ' + L + ' x ' + A + ' px');
