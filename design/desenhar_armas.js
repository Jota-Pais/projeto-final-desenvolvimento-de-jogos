// Desenha as oito armas de lado, apontando para a direita, e grava um PNG de
// cada em <pasta>/<nome>.png. Sem dependencia: PNG montado na mao (zlib do Node).
// Uso: node design/desenhar_armas.js rua/arte/armas
//
// **Redesenhadas maiores em 01/12/2026** (Joao, jogando: a arma "so ta grudada
// na mao dele", e na tela a pistola era um risco de 12 x 7 px). Agora a
// pistola tem 18 px e o fuzil 46, contra um boneco de 80 de altura - maiores
// que o real de proposito, como em todo jogo de tiro visto de cima: e o que
// deixa ler qual arma e. Ganharam tambem um fio de luz no alto (o `l`), porque
// arma escura sobre casaco escuro some.
//
// Os pontos de cada desenho - a mao no cabo, a mao de apoio, a boca do cano e
// a janela por onde sai o estojo - estao na ficha em rua/arma.gd (`mao`,
// `apoio`, `boca`, `janela`): mudou o desenho, confira la.
const zlib = require('zlib');
const fs = require('fs');
const path = require('path');

// Contorno, aco claro (o fio de luz), aco, metal de arma, metal escuro,
// madeira clara, madeira, madeira escura, polimero claro e polimero.
const PALETA = {
  '#': [0x05, 0x04, 0x03, 255],
  'l': [0xa9, 0xad, 0xb3, 255],
  'h': [0x6f, 0x73, 0x78, 255],
  'g': [0x44, 0x47, 0x4c, 255],
  'd': [0x1c, 0x1c, 0x20, 255],
  'W': [0xb0, 0x8b, 0x62, 255],
  'w': [0x8b, 0x6a, 0x4a, 255],
  'v': [0x5e, 0x45, 0x2f, 255],
  'K': [0x5a, 0x58, 0x66, 255],
  'k': [0x3c, 0x3a, 0x44, 255],
  '.': [0, 0, 0, 0],
};

const ARMAS = {
  'revolver-38': [
    '....#######....#.',
    '...#hhhhhhh######',
    '..#glhhhlgg#llll#',
    '..#gdhhhdgg#hhhh#',
    '.#wgggggggg######',
    '#wWw######.......',
    '#wWw#.#d.#.......',
    '#www#..##........',
    '#www#............',
    '.###.............',
  ],
  'beretta-9mm': [
    '.################.',
    '#lllllllllllllllh#',
    '#hhhhdddhhhhhhhhg#',
    '#ggggggggggggggdd#',
    '.#kkkk###########.',
    '.#kkkk#d..#.......',
    '#kkKk#.###........',
    '#kkkk#............',
    '#kkkk#............',
    '.####.............',
  ],
  'doze-2-canos': [
    '............############################',
    '...........#llllllllllllllllllllllllllh#',
    '...#########ddddddddddddddddddddddddddd#',
    '.##WWWWWWWWghhhhhhhhhhhhhhhhhhhhhhhhhhg#',
    '#WwwwwwwwwwggwwwwwwwwwW#################',
    '#wwwwwwvv##g#d#wwwwwwww#................',
    '#wwwwvv##..###..########................',
    '.#####..................................',
  ],
  'benelli-semiauto': [
    '............###########################.',
    '...........#hhhhhhlllllllllllllllllllll#',
    '...#########gggdddg#####################',
    '.##KKKKKKKKKggggggghhhhhhhhhhhhhhhhhg#..',
    '#KkkkkkkkkkkgggKKKKKKKK##############...',
    '#kkkkkkKK##g#d#kkkkkkkk#................',
    '#kkkkKK##..###..########................',
    '.#####..................................',
  ],
  'ctt40': [
    '......####################....',
    '.....#hlhlhlhlhlhlhlhlhlhl#...',
    '..####gggggggggggggggggggg####',
    '.#KKKKggggggdddgggggggggghhhh#',
    '#KkkkkkggggggggggggKKKKK######',
    '#kkkkk##kkk#d#gg#KKKKK#.......',
    '#kkkk#.#kkk###gg#######.......',
    '.####..#kkk#..#gg#............',
    '.......#kkk#..#gg#............',
    '.......#####..####............',
  ],
  'fireagle-9mm': [
    '.......###################......',
    '......#hhhhhhhhhhhhhhhhhhh#.....',
    '.######gggggdddggggggggggg######',
    '#hhhhhhgggggggggggggggggggllllh#',
    '#h####ggggggggggggKKKKKKK#######',
    '#h#..##kkk#d#gg#KKKKKKK#........',
    '#hh####kkk###gg#########........',
    '.###..#kkk#..#gg#...............',
    '......#kkk#..#gg#...............',
    '......#####..#gg#...............',
    '.............####...............',
  ],
  'fall': [
    '..............#########.......................',
    '...........###hhhhhhhhh##############.#.......',
    '....#######ggggdddgggggggWWWWWWWWWWWW#########',
    '.###wwwwwwwgggggggggggggwwwwwwwwwwwwwhhhhhhhl#',
    '#Wwwwwwwwwwgggggggggggggvvvvvvvvvvvvv#########',
    '#wwwwwww###kkk#d#gggg################.........',
    '#wwwww##..#kkk###gggg#........................',
    '.#####....#kkk#..#gggg#.......................',
    '..........#kkk#..#gggg#.......................',
    '..........#####...#gggg#......................',
    '...................#####......................',
  ],
  'm4': [
    '.............##########.......##..........',
    '..........###hlhlhlhlhl#######gg#.........',
    '..########ggggdddggggggKKKKKKKKKK#########',
    '.#kkKKKKkkgggggggggggggkKkKkKkKkKhhhhhhhl#',
    '#kkkkkkkkkgggggggggggggKKKKKKKKKK#########',
    '#kkkkk####kkk#d#gggg#############.........',
    '#kkkk#...#kkk###gggg#.....................',
    '.####....#kkk#..#gggg#....................',
    '.........#kkk#...#gggg#...................',
    '.........#####...#gggg#...................',
    '..................####....................',
  ],
};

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

function png(desenho, nome) {
  const largura = desenho[0].length;
  const altura = desenho.length;
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(largura, 0);
  ihdr.writeUInt32BE(altura, 4);
  ihdr[8] = 8; ihdr[9] = 6; ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0;
  const linhas = [];
  for (const linha of desenho) {
    if (linha.length !== largura) throw new Error(nome + ': linha com largura errada: ' + linha);
    const bytes = [0];
    for (const c of linha) {
      const cor = PALETA[c];
      if (!cor) throw new Error(nome + ': cor desconhecida: ' + c);
      bytes.push(...cor);
    }
    linhas.push(Buffer.from(bytes));
  }
  return {
    largura, altura,
    bytes: Buffer.concat([
      Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
      chunk('IHDR', ihdr),
      chunk('IDAT', zlib.deflateSync(Buffer.concat(linhas))),
      chunk('IEND', Buffer.alloc(0)),
    ]),
  };
}

const pasta = process.argv[2];
if (!pasta) throw new Error('passe a pasta de saida');
fs.mkdirSync(pasta, { recursive: true });
for (const [nome, desenho] of Object.entries(ARMAS)) {
  const feito = png(desenho, nome);
  fs.writeFileSync(path.join(pasta, nome + '.png'), feito.bytes);
  console.log(nome + ': ' + feito.largura + ' x ' + feito.altura + ' px');
}
