// Redesenha por regra os moveis de vasculho que destoavam do cenario
// (01/12/2026, Joao, na Farmacia: "esses itens nao tao numa posicao certa e
// nao combinam com o estilo grafico do cenario"). A prateleira, o arquivo e a
// maca tinham vindo do PixelLab em vista obliqua, quase isometrica, mostrando
// um lado; os outros moveis (estante, armario, geladeira, comoda) sao **de
// frente**: o tampo em cima e a face da frente embaixo, como as paredes e os
// muros do jogo. Um objeto so em outra projecao e o que salta aos olhos - a
// regra dos guias de pixel art vistos de cima (Slynyrd, Pixelblog 21; o guia
// de estilo do Liberated Pixel Cup) e que todo objeto siga a mesma.
//
// Grava <pasta>/prateleira.png, arquivo.png e maca.png, aparados no opaco: o
// pe do desenho e a ultima linha (rua/vasculhavel.gd poe o pe na borda de
// baixo da pegada). Sem dependencia: PNG montado na mao (zlib do Node), como
// desenhar_vassilia.js.
// Uso: node design/desenhar_mobilia.js rua/arte/objetos
const zlib = require('zlib');
const fs = require('fs');
const path = require('path');

const pasta = process.argv[2];
if (!pasta) throw new Error('passe a pasta de saida');
fs.mkdirSync(pasta, { recursive: true });

const cor = (hex, a = 255) => [parseInt(hex.slice(0, 2), 16), parseInt(hex.slice(2, 4), 16), parseInt(hex.slice(4, 6), 16), a];
const CONTORNO = cor('17130f');

// Sorteio com semente: o mesmo desenho toda vez que o script roda.
let semente = 7;
const sorteio = () => { semente = (semente * 1103515245 + 12345) & 0x7fffffff; return semente / 0x7fffffff; };
const entre = (a, b) => a + Math.floor(sorteio() * (b - a + 1));

function tela(L, A) {
  const px = [];
  for (let y = 0; y < A; y++) px.push(new Array(L).fill(null));
  const t = {
    L, A, px,
    // Cor com alfa escurece o que ja esta pintado (a sombra de um item), em vez
    // de furar o desenho.
    ponto(x, y, c) {
      if (x < 0 || x >= L || y < 0 || y >= A) return;
      const antes = px[y][x];
      if (c[3] < 255 && antes) {
        const k = c[3] / 255;
        px[y][x] = [0, 1, 2].map((i) => Math.round(antes[i] * (1 - k) + c[i] * k)).concat(255);
      } else px[y][x] = c;
    },
    caixa(x, y, l, a, c) { for (let j = y; j < y + a; j++) for (let i = x; i < x + l; i++) t.ponto(i, j, c); },
    moldura(x, y, l, a, c) {
      for (let i = x; i < x + l; i++) { t.ponto(i, y, c); t.ponto(i, y + a - 1, c); }
      for (let j = y; j < y + a; j++) { t.ponto(x, j, c); t.ponto(x + l - 1, j, c); }
    },
    disco(cx, cy, r, c) {
      for (let y = Math.floor(cy - r); y <= Math.ceil(cy + r); y++) {
        for (let x = Math.floor(cx - r); x <= Math.ceil(cx + r); x++) {
          if ((x - cx) * (x - cx) + (y - cy) * (y - cy) <= r * r) t.ponto(x, y, c);
        }
      }
    },
    gravar(nome) {
      const crcTabela = [];
      for (let n = 0; n < 256; n++) {
        let c = n;
        for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
        crcTabela.push(c >>> 0);
      }
      const crc32 = (b) => { let c = 0xffffffff; for (const v of b) c = crcTabela[(c ^ v) & 0xff] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; };
      const pedaco = (tipo, dados) => {
        const tam = Buffer.alloc(4); tam.writeUInt32BE(dados.length);
        const corpo = Buffer.concat([Buffer.from(tipo, 'ascii'), dados]);
        const crc = Buffer.alloc(4); crc.writeUInt32BE(crc32(corpo));
        return Buffer.concat([tam, corpo, crc]);
      };
      const ihdr = Buffer.alloc(13);
      ihdr.writeUInt32BE(L, 0); ihdr.writeUInt32BE(A, 4); ihdr[8] = 8; ihdr[9] = 6;
      const linhas = [];
      for (let y = 0; y < A; y++) {
        const bytes = [0];
        for (let x = 0; x < L; x++) bytes.push(...(px[y][x] || [0, 0, 0, 0]));
        linhas.push(Buffer.from(bytes));
      }
      fs.writeFileSync(path.join(pasta, nome + '.png'), Buffer.concat([
        Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
        pedaco('IHDR', ihdr), pedaco('IDAT', zlib.deflateSync(Buffer.concat(linhas))), pedaco('IEND', Buffer.alloc(0)),
      ]));
      console.log(nome + ': ' + L + ' x ' + A + ' px');
    },
  };
  return t;
}

// ------------------------------------------------------------------ prateleira
//
// A estante de aco de loja, de frente: o tampo, os dois montantes, a coluna
// do meio e quatro tabuas, com o que o saque deixou - pouca coisa, espalhada,
// uma lata tombada. Serve de prateleira de farmacia, de mercado e de deposito.
{
  const t = tela(108, 70);
  const aco = cor('5b6165'), aco_claro = cor('8a9094'), aco_luz = cor('a5abae'), aco_escuro = cor('3d4246');
  const fundo = cor('2b2f33'), fundo_baixo = cor('24272a');
  // O tampo.
  t.caixa(0, 0, 108, 7, aco_claro);
  t.caixa(1, 1, 106, 1, aco_luz);
  t.caixa(1, 5, 106, 1, aco);
  // O fundo e os montantes.
  t.caixa(0, 7, 108, 63, fundo);
  t.caixa(0, 40, 108, 30, fundo_baixo);
  for (const x of [0, 104]) { t.caixa(x, 7, 4, 63, aco); t.caixa(x + 1, 7, 1, 63, aco_claro); }
  t.caixa(53, 7, 2, 63, aco);
  // As tabuas: a de cima de cada vao e a quina clara; embaixo, a sombra.
  const tabuas = [22, 37, 52, 66];
  for (const y of tabuas) { t.caixa(4, y, 100, 1, aco_claro); t.caixa(4, y + 1, 100, 1, aco_escuro); }
  t.caixa(0, 68, 108, 2, aco_escuro);
  // A mercadoria que sobrou. Cada item senta na tabua dele.
  const tintas = [cor('8e4438'), cor('44597a'), cor('556e4c'), cor('b08a3e'), cor('7a5a8a')];
  const claro = cor('d6d2c4'), papelao = cor('a98a5e'), papelao_escuro = cor('86693f');
  function lata(x, base, c) {
    t.caixa(x, base - 6, 5, 6, c); t.caixa(x, base - 6, 5, 1, claro); t.caixa(x + 4, base - 5, 1, 5, cor('000000', 70));
    t.caixa(x + 1, base - 4, 3, 2, claro);
  }
  function caixinha(x, base, c) {
    const l = entre(7, 9), a = entre(7, 10);
    t.caixa(x, base - a, l, a, claro); t.caixa(x, base - a + 2, l, 3, c); t.caixa(x + l - 1, base - a, 1, a, cor('000000', 60));
    return l;
  }
  function frasco(x, base, c) {
    t.caixa(x, base - 8, 4, 8, c); t.caixa(x + 1, base - 11, 2, 3, c); t.caixa(x + 1, base - 12, 2, 1, claro);
    t.caixa(x, base - 5, 4, 2, claro); t.caixa(x + 3, base - 8, 1, 8, cor('000000', 60));
  }
  function caixote(x, base) {
    t.caixa(x, base - 9, 13, 9, papelao); t.caixa(x, base - 9, 13, 2, papelao_escuro); t.caixa(x + 6, base - 7, 1, 7, papelao_escuro);
    t.caixa(x + 12, base - 9, 1, 9, cor('000000', 60));
  }
  for (const y of tabuas) {
    for (const [de, ate] of [[6, 51], [57, 102]]) {
      let x = de + entre(0, 6);
      while (x < ate - 10) {
        const c = tintas[entre(0, tintas.length - 1)];
        const qual = sorteio();
        if (qual < 0.3) { x += entre(8, 20); continue; }  // o buraco do saque
        if (qual < 0.5) { lata(x, y, c); x += 7; }
        else if (qual < 0.7) { x += caixinha(x, y, c) + 2; }
        else if (qual < 0.88) { frasco(x, y, c); x += 6; }
        else if (x < ate - 16) { caixote(x, y); x += 15; }
        else x += 4;
      }
    }
  }
  // A lata tombada na tabua de baixo.
  t.caixa(40, 62, 7, 4, cor('8e4438')); t.caixa(40, 62, 1, 4, claro); t.caixa(46, 62, 1, 4, cor('000000', 70));
  // O contorno, e a coluna do meio por cima da mercadoria.
  t.caixa(53, 7, 2, 61, aco); t.caixa(53, 7, 1, 61, aco_claro);
  t.moldura(0, 0, 108, 70, CONTORNO);
  t.caixa(0, 7, 108, 1, CONTORNO);
  t.gravar('prateleira');
}

// --------------------------------------------------------------------- arquivo
//
// O arquivo de aco de tres gavetas, de frente, com a de baixo aberta e o
// papel aparecendo.
{
  const t = tela(50, 64);
  const aco = cor('5d6663'), claro = cor('7f8885'), luz = cor('9aa3a0'), escuro = cor('454d4a'), breu = cor('1f2322');
  const gaveta = cor('687270'), papel = cor('d2cdbb');
  t.caixa(0, 0, 50, 7, claro); t.caixa(1, 1, 48, 1, luz); t.caixa(1, 5, 48, 1, aco);
  t.caixa(0, 7, 50, 57, aco);
  t.caixa(46, 7, 4, 57, escuro);
  const gavetas = [[9, 16], [27, 16], [47, 15]];
  gavetas.forEach(([y, a], k) => {
    const aberta = k === 2;
    if (aberta) { t.caixa(3, y - 2, 42, 4, breu); t.caixa(8, y - 1, 12, 2, papel); t.caixa(24, y, 9, 1, papel); }
    t.caixa(3, y + (aberta ? 2 : 0), 42, a - (aberta ? 1 : 0), gaveta);
    t.moldura(3, y + (aberta ? 2 : 0), 42, a - (aberta ? 1 : 0), escuro);
    t.caixa(4, y + (aberta ? 3 : 1), 40, 1, claro);
    const meio = y + Math.floor(a / 2) + (aberta ? 2 : 0);
    // O porta-etiqueta e o puxador.
    t.caixa(20, meio - 5, 9, 4, papel); t.moldura(20, meio - 5, 9, 4, escuro);
    t.caixa(17, meio + 2, 15, 2, breu); t.caixa(17, meio + 1, 15, 1, luz);
  });
  t.caixa(0, 62, 50, 2, escuro);
  t.moldura(0, 0, 50, 64, CONTORNO);
  t.caixa(0, 7, 50, 1, CONTORNO);
  t.gravar('arquivo');
}

// ------------------------------------------------------------------------ maca
//
// A maca de hospital, de comprido: o colchao visto de cima com o travesseiro
// e a mancha, a beirada, a armacao e as rodinhas.
{
  const t = tela(60, 44);
  const lencol = cor('c9cbc2'), lencol_claro = cor('dcded5'), lencol_sombra = cor('9ea199');
  const aco = cor('6a7074'), aco_claro = cor('8f9599'), aco_escuro = cor('43484b');
  const mancha = cor('8a4a3a'), mancha_escura = cor('6a352c'), manta = cor('71827c'), manta_escura = cor('5a6964');
  // As grades da cabeceira e do pe, atras do colchao.
  for (const x of [1, 57]) { t.caixa(x, 0, 2, 26, aco); t.caixa(x, 0, 1, 26, aco_claro); }
  t.caixa(1, 0, 4, 2, aco); t.caixa(55, 0, 4, 2, aco);
  // O colchao, de cima.
  t.caixa(3, 4, 54, 17, lencol);
  t.caixa(5, 6, 50, 11, lencol_claro);
  for (let x = 20; x < 54; x += 9) t.caixa(x, 5, 1, 15, lencol_sombra);  // as dobras
  t.caixa(6, 7, 13, 11, cor('e6e7de')); t.moldura(6, 7, 13, 11, lencol_sombra);
  for (const [x, y, r] of [[36, 12, 4], [41, 10, 3], [33, 15, 2], [44, 14, 2]]) t.disco(x, y, r, mancha);
  t.disco(37, 12, 2, mancha_escura);
  t.caixa(47, 5, 9, 15, manta); t.caixa(47, 5, 9, 2, manta_escura); t.caixa(50, 7, 1, 13, manta_escura);
  // A beirada do colchao e a armacao.
  t.caixa(3, 21, 54, 4, lencol_sombra);
  t.caixa(2, 25, 56, 3, aco); t.caixa(2, 25, 56, 1, aco_claro);
  t.moldura(3, 4, 54, 21, CONTORNO);
  t.moldura(2, 25, 56, 3, CONTORNO);
  // As pernas, a travessa e as rodinhas.
  for (const x of [8, 50]) { t.caixa(x, 28, 2, 11, aco_escuro); t.caixa(x, 28, 1, 11, aco); }
  t.caixa(9, 33, 42, 1, aco_escuro);
  for (const x of [9, 51]) { t.disco(x, 40.5, 2.6, CONTORNO); t.ponto(x, 40, aco_claro); }
  t.gravar('maca');
}
