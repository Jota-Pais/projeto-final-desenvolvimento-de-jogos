// Os icones da interface da rua (01/12/2026, Joao: "quero uma hud de dentro do
// jogo muito mais bonita e visual, e mesma coisa com o inventario"). A HUD era
// so texto; agora cada coisa tem o seu desenho: a vida, a bala, a pedra, a
// garrafa, a mochila, o mapa, o sol e a lua do relogio, a casa, o marcador do
// objetivo, o radio e os itens das missoes.
//
// Cada icone e desenhado a mao, letra por pixel, numa grade de 16 x 16 (linha
// curta e completada com vazio e o desenho e centrado na celula). Saem todos
// num atlas so, `rua/arte/hud/icones.png`, uma celula por icone, na ordem de
// ICONES - que e a mesma de `Interface.ICONE` (rua/interface.gd): mudou aqui,
// muda la. A interface mostra em escala inteira (2x na HUD, 3x na mochila).
//
// Uso: node design/desenhar_hud.js rua/arte/hud
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const pasta = process.argv[2];
if (!pasta) throw new Error('passe a pasta de saida');
fs.mkdirSync(pasta, { recursive: true });

const CELULA = 16;

// A paleta: a do jogo (marrom quente, ambar, creme) mais o que cada item pede.
const CORES = {
  k: '1a1512', // contorno
  w: 'f2ede2', g: 'b9b3a7', d: '6e6a62', t: '45423d',
  r: 'c0463c', R: 'e2705f', m: '7e2a26', p: 'e9a79b',
  a: 'e8b061', A: 'f6d79a', o: 'b9783a', b: '7a5230', B: '4d3320',
  y: 'f0c64a', Y: 'fbe6a0',
  e: '6fa86a', E: 'a8d49a', f: '3e6b3e', F: '2a4a2c',
  u: '5a86b8', U: 'a9cde8', n: '2e4266',
  s: '8d98a0', S: 'c9d2d6', c: '4f5960',
};

const ICONES = [
  ['coracao', [
    '..kkk....kkk',
    '.kRRRk..krrrk',
    'kRwwRrkkrrrrrk',
    'kRwRrrrrrrrrmk',
    'kRRrrrrrrrrrmk',
    'krrrrrrrrrrmmk',
    '.krrrrrrrrrmk',
    '..krrrrrrrmk',
    '...krrrrrmk',
    '....krrrmk',
    '.....krmk',
    '......kk',
  ]],
  ['bala', [
    '..kk',
    '.kook',
    '.koak',
    'kooaok',
    'kkkkkk',
    'kyYyyk',
    'kyYyyk',
    'kyYyyk',
    'kyYyyk',
    'kyYyyk',
    'kyYyyk',
    'kkkkkk',
    'kbyybk',
    'kkkkkk',
  ]],
  ['cartucho', [
    'kkkkkkkk',
    'krRrrrmk',
    'krRrrrmk',
    'krRrrrmk',
    'krRrrrmk',
    'krRrrrmk',
    'krRrrrmk',
    'krRrrrmk',
    'kkkkkkkk',
    'kyYyyybk',
    'kyYyyybk',
    'kyYyyybk',
    'kkkkkkkk',
  ]],
  ['pedra', [
    '....kkkkkk',
    '..kkgggggdkk',
    '.kgggSSgggddk',
    'kgggSSggggdddk',
    'kggggggggddddk',
    'kgggggdgggdddk',
    'kggdggggggddck',
    'kgggggggddddck',
    '.kggggdddddcck',
    '..kkdddddcckk',
    '....kkkkkkk',
  ]],
  ['garrafa', [
    '...kkk',
    '...kbk',
    '...kek',
    '...kek',
    '..kkekk',
    '.kfeEefk',
    'kfeEEeefk',
    'kfeEeeefk',
    'kfeEeeefk',
    'kfwwwwwfk',
    'kfwwwwwfk',
    'kfeEeeefk',
    'kfeeeeefk',
    'kFfffffFk',
    '.kkkkkkk',
  ]],
  ['mochila', [
    '....kkkkkk',
    '...kbk..kbk',
    '..kkkkkkkkkk',
    '.koooAAooobk',
    'koooAooooobBk',
    'koooooooooobk',
    'kokkkkkkkkobk',
    'kokaaaaaakobk',
    'kokaAaaaakobk',
    'kokaaakkakobk',
    'kokaaaaaakobk',
    'kokkkkkkkkobk',
    'koooooooooobk',
    '.kbbbbbbbbBk',
    '..kkkkkkkkk',
  ]],
  ['mapa', [
    '.kkkk....kkkk',
    'kwwwwkkkkwwwwkk',
    'kwwewwwkwwwwwwk',
    'kweeewwkwwrwwwk',
    'kwwewwwkwwwrwwk',
    'kwwwwuukwwwwrwk',
    'kwwwuuwkwrrrrwk',
    'kwuuuwwkwwwwwwk',
    'kuuwwwwkwewwwwk',
    'kwwwwwwkweewwwk',
    'kwwwwkkkkwewwkk',
    'kkkkk....kkkk',
  ]],
  ['sol', [
    '.......y',
    '.......y',
    '..y.........y',
    '...y..yyy..y',
    '.....yYYYy',
    '....yYwYYYy',
    'yy..yYYYYYy..yy',
    '....yYYYYYy',
    '.....yYYYy',
    '...y..yyy..y',
    '..y.........y',
    '.......y',
    '.......y',
  ]],
  ['lua', [
    '....kkkk',
    '..kkUUUk',
    '.kUUUkk',
    'kUUUUk',
    'kUUUk',
    'kUwUk',
    'kUUUk',
    'kUUUUk.......k',
    'kUUUUUk.....kUk',
    '.kUUUUUkkkkkUk',
    '..kUUUUUUUUUk',
    '...kkUUUUUkk',
    '.....kkkkk',
  ]],
  ['casa', [
    '......kk',
    '.....kRrk',
    '....kRrrrk',
    '...kRrrrrrk',
    '..kRrrrrrrrk',
    '.kRrrrrrrrrrk',
    'kkkkkkkkkkkkkk',
    '.kwwwwwwwwwwk',
    '.kwwkkkwwuUwk',
    '.kwwkbkwwuuwk',
    '.kwwkbkwwwwwk',
    '.kwwkakwwwwwk',
    '.kkkkkkkkkkkk',
  ]],
  ['alvo', [
    '...kkkkkk',
    '..kaaAAaak',
    '.kaaAAAAaak',
    'kaaAkkkkaaok',
    'kaAkwwwwkaok',
    'kaAkwwwwkaok',
    'kaaAkkkkaaok',
    '.kaaaaaaaok',
    '..kaaaaaok',
    '...kaaaok',
    '....kaok',
    '.....kk',
  ]],
  ['radio', [
    '.......kk',
    '.......kk',
    '.......kk',
    '.kkkkkkkkkk',
    '.kccccccsSk',
    '.kckkkkkkck',
    '.kckeEeEkck',
    '.kckkkkkkck',
    '.kcccccccck',
    '.kcdcdcdcck',
    '.kcccccccck',
    '.kcdcdcdcck',
    '.kcccccccck',
    '.kkkkkkkkkk',
  ]],
  ['antiacido', [
    '..kkkkkk',
    '..kwwwgk',
    '..kkkkkk',
    '.kuuuuuuk',
    '.kuUUuuuk',
    '.kwwwwwwk',
    '.kwwrrwwk',
    '.kwrrrrwk',
    '.kwwrrwwk',
    '.kwwwwwwk',
    '.kuUuuuuk',
    '.kuuuuunk',
    '.kkkkkkkk',
  ]],
  ['agua_benta', [
    '...kkkk',
    '...kbBk',
    '...kUUk',
    '..kkUUkk',
    '.kUUwUUUk',
    'kUUwyyUUUk',
    'kUUUyyUUUk',
    'kUyyyyyyUk',
    'kUUUyyUUuk',
    'kUUUyyUuuk',
    'kuUUyyuuuk',
    '.kuuuuuuk',
    '..kkkkkk',
  ]],
  ['cachaca', [
    '...kkk',
    '...krk',
    '...kwk',
    '...kwk',
    '..kkwkk',
    '.kwYYYwk',
    'kwYYYYYwk',
    'kaaaaaaak',
    'kawwwwwak',
    'kawkkkwak',
    'kaaaaaaak',
    'kwYYYYYwk',
    'kwyYYYywk',
    'kwyyyyywk',
    '.kkkkkkk',
  ]],
  ['melancia', [
    '....kkkkkkk',
    '..kkFeFeFefkk',
    '.kFeEFeFeFeFfk',
    'kFeEeFeFeFeFefk',
    'kFeEeFeFeFeFefk',
    'kFeeeFeFeFeFefk',
    'kFeFeFeFeFeFefk',
    'kFeFeFeFeFeFefk',
    '.kFeFeFeFeFeFk',
    '..kkFeFeFeFkk',
    '....kkkkkkk',
  ]],
  ['cura', [
    '...kkkk',
    '...kbBk',
    '..kkkkkk',
    '...kwwk',
    '...kwwk',
    '..kwwwwk',
    '.kwEEEEwk',
    'kwEEwEEEEk',
    'kEEwEeeeEk',
    'kEEeeYeeEk',
    'kEeeeeeefk',
    '.kEeeeefk',
    '..kkkkkk',
  ]],
  ['pepperoni', [
    '..kkkkkkkkkk',
    '.kmrrrrrrrrpk',
    'kmrrwrrrwrrrpk',
    'kmrrrrwrrrrwpk',
    'kmrwrrrrrwrrpk',
    'kmrrrwrrrrrrpk',
    'kmrrrrrrwrrrpk',
    '.kmrrrrrrrrpk',
    '..kkkkkkkkkk',
  ]],
  ['caixa', [
    '..kkkkkkkkkk',
    '.koooooooooak',
    'kkkkkkkkkkkkak',
    'kaaaaakaaaakak',
    'kaaaaakaaaakak',
    'kaAaaaaaaaakak',
    'kaaaaaaaaaakak',
    'kaaaaaaaaaakak',
    'kaaaaaaaaaakk',
    'kkkkkkkkkkkk',
  ]],
  ['mao', [
    '....kk.kk',
    '...kpkkpkkk',
    '...kpkkpkpk',
    '.kkkpkkpkpkkk',
    '.kpkpppppppkpk',
    '.kpkppppppppk',
    '.kppppppppppk',
    '..kppppppppk',
    '..kpppppppk',
    '...kpppppk',
    '...kpppppk',
    '....kkkkk',
  ]],
  ['agachado', [
    '.....kkk',
    '....kwwwk',
    '....kwwwk',
    '.....kkk',
    '..kkkkwwkk',
    '.kwwwwwwwwk',
    '.kwkkkwwkwk',
    '..k.kwwwkk',
    '...kwwkwwk',
    '..kwwk.kwwk',
    '.kwwk...kwk',
    '.kkk....kkk',
  ]],
  ['caveira', [
    '...kkkkkkk',
    '..kwwwwwwwk',
    '.kwwwwwwwwwk',
    '.kwkkwwwkkwk',
    '.kwkkwwwkkwk',
    '.kwwwwkwwwwk',
    '..kwwwkwwwk',
    '..kwkwkwkwk',
    '...kkkkkkk',
  ]],
  // A porta da seta de saida da HUD (01/12/2026, rodada 2).
  ['porta', [
    '.kkkkkkkkkk',
    'kwwwwwwwwwwk',
    'kwkkkkkkkkwk',
    'kwkooooobkwk',
    'kwkoaaaobkwk',
    'kwkoaaaobkwk',
    'kwkooooobkwk',
    'kwkooooobkwk',
    'kwkoooyobkwk',
    'kwkooooobkwk',
    'kwkoaaaobkwk',
    'kwkoaaaobkwk',
    'kwkooooobkwk',
    'kkkkkkkkkkkk',
  ]],
];

const W = CELULA * ICONES.length, H = CELULA;
const px = Buffer.alloc(W * H * 4);

ICONES.forEach(([nome, linhas], indice) => {
  const largura = Math.max(...linhas.map((l) => l.length));
  if (largura > CELULA || linhas.length > CELULA) throw new Error(nome + ': passa de ' + CELULA + ' px');
  const dx = Math.floor((CELULA - largura) / 2), dy = Math.floor((CELULA - linhas.length) / 2);
  linhas.forEach((linha, y) => {
    for (let x = 0; x < linha.length; x++) {
      const letra = linha[x];
      if (letra === '.') continue;
      const cor = CORES[letra];
      if (!cor) throw new Error(nome + ': letra sem cor "' + letra + '"');
      const o = ((y + dy) * W + indice * CELULA + x + dx) * 4;
      px[o] = parseInt(cor.slice(0, 2), 16);
      px[o + 1] = parseInt(cor.slice(2, 4), 16);
      px[o + 2] = parseInt(cor.slice(4, 6), 16);
      px[o + 3] = 255;
    }
  });
});

function png(arquivo, largura, altura, rgba) {
  const linhas = Buffer.alloc((largura * 4 + 1) * altura);
  for (let y = 0; y < altura; y++) rgba.copy(linhas, y * (largura * 4 + 1) + 1, y * largura * 4, (y + 1) * largura * 4);
  const pedaco = (tipo, corpo) => {
    const cab = Buffer.alloc(8); cab.writeUInt32BE(corpo.length, 0); cab.write(tipo, 4);
    const crc = Buffer.alloc(4); crc.writeUInt32BE(zlib.crc32(Buffer.concat([Buffer.from(tipo), corpo])) >>> 0, 0);
    return Buffer.concat([cab, corpo, crc]);
  };
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(largura, 0); ihdr.writeUInt32BE(altura, 4); ihdr[8] = 8; ihdr[9] = 6;
  fs.writeFileSync(arquivo, Buffer.concat([
    Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    pedaco('IHDR', ihdr), pedaco('IDAT', zlib.deflateSync(linhas)), pedaco('IEND', Buffer.alloc(0)),
  ]));
}

png(path.join(pasta, 'icones.png'), W, H, px);
console.log('icones.png: ' + ICONES.length + ' icones, ' + W + ' x ' + H);
console.log('ordem: ' + ICONES.map((i) => i[0]).join(', '));

// Para olhar: `node design/desenhar_hud.js rua/arte/hud previa.png` grava ao
// lado uma folha ampliada 8x sobre o fundo escuro dos paineis.
if (process.argv[3]) {
  const E = 8, POR_LINHA = 11;
  const linhasDaFolha = Math.ceil(ICONES.length / POR_LINHA);
  const fw = POR_LINHA * CELULA * E, fh = linhasDaFolha * CELULA * E;
  const folha = Buffer.alloc(fw * fh * 4);
  for (let i = 0; i < fw * fh; i++) { folha[i * 4] = 0x24; folha[i * 4 + 1] = 0x20; folha[i * 4 + 2] = 0x1c; folha[i * 4 + 3] = 255; }
  ICONES.forEach((_, indice) => {
    const cx = (indice % POR_LINHA) * CELULA * E, cy = Math.floor(indice / POR_LINHA) * CELULA * E;
    for (let y = 0; y < CELULA * E; y++) for (let x = 0; x < CELULA * E; x++) {
      const o = (Math.floor(y / E) * W + indice * CELULA + Math.floor(x / E)) * 4;
      if (px[o + 3] === 0) continue;
      const d = ((cy + y) * fw + cx + x) * 4;
      folha[d] = px[o]; folha[d + 1] = px[o + 1]; folha[d + 2] = px[o + 2];
    }
  });
  png(process.argv[3], fw, fh, folha);
  console.log('previa: ' + process.argv[3]);
}
