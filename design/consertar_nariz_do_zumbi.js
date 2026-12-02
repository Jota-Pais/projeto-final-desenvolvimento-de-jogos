// Tira o "narigao" do zumbi andando para oeste (02/12/2026).
//
// O Joao, jogando em 01/12, com a foto de um zumbi de perfil: "arruma esse
// sprite do zumbi, parece que ele ta com um narigao". Na folha do PixelLab
// (rua/arte/zumbi/Zumbi_rua-Idle.png) so a linha `vagar` de oeste tem o
// defeito, nos oito quadros: a mao do braco de la saiu desenhada colada na
// frente da boca, sem braco que a ligue ao corpo, e de longe e um nariz
// enorme caido. As outras linhas de perfil (parado, morrer, toque, dano, e o
// `vagar` de leste) tem o perfil certo.
//
// O conserto apaga essa mao, quadro a quadro, por regra:
//  - o plano do rosto e a coluna mais a esquerda da cabeca na altura da testa
//    e do olho (a mediana das linhas dali);
//  - abaixo do nariz, as linhas em que o desenho passa 2 px ou mais para fora
//    desse plano sao a mao;
//  - em cada uma, fica so o que esta do contorno do rosto para dentro: o
//    primeiro pixel escuro que tem rosto (pixel claro) logo a direita. O que
//    esta a esquerda dele sai.
// O nariz de verdade (1 px para fora do plano, na altura do olho) fica.
//
// Roda uma vez sobre a folha e grava por cima; rodar de novo nao muda nada
// (sem mao, nao ha linha para fora do plano).
//
// Uso: node design/consertar_nariz_do_zumbi.js rua/arte/zumbi/Zumbi_rua-Idle.json [so-conferir]
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

// A linha da folha com o defeito e as medidas da cabeca nela, em px a partir
// do topo do desenho na celula.
const ANIMACAO = 'vagar';
const DIRECAO = 'west';
const TESTA = [10, 20];      // onde se mede o plano do rosto
const ABAIXO_DO_NARIZ = 22;  // a partir de onde pode haver mao
const ALTURA_DA_CABECA = 36; // ate onde vai a cabeca
const PARA_FORA = 2;         // quantos px alem do plano ja e mao
const JANELA = 7;            // ate onde procurar o contorno do rosto, a partir do plano
const ESCURO = 40;           // abaixo de quanta luz um pixel e contorno

function lerPng(arquivo) {
  const buf = fs.readFileSync(arquivo);
  let i = 8, w = 0, h = 0, tipo = 0, idat = [];
  while (i < buf.length) {
    const n = buf.readUInt32BE(i), t = buf.toString('ascii', i + 4, i + 8);
    const d = buf.subarray(i + 8, i + 8 + n);
    if (t === 'IHDR') { w = d.readUInt32BE(0); h = d.readUInt32BE(4); tipo = d[9]; }
    if (t === 'IDAT') idat.push(d);
    i += n + 12;
  }
  if (tipo !== 6) throw new Error('so RGBA de 8 bits');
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

const json = process.argv[2];
const so_conferir = Boolean(process.argv[3]);
const layout = JSON.parse(fs.readFileSync(json, 'utf8')).spritesheet;
const folha = path.join(path.dirname(json), layout.path);
const img = lerPng(folha);
const cw = layout.cell_size.width, ch = layout.cell_size.height;
const linha_da_folha = layout.rows.find((l) => l.type === 'animation' && l.animation.replace(/-v\d+$/, '') === ANIMACAO && l.direction === DIRECAO);
if (!linha_da_folha) throw new Error('a folha nao tem ' + ANIMACAO + ' ' + DIRECAO);

// O pixel (x, y) da celula em (cx, cy): '' vazio, '#' escuro, 'c' claro.
function que(cx, cy, x, y) {
  if (x < 0 || y < 0 || x >= cw || y >= ch) return '';
  const i = ((cy + y) * img.w + cx + x) * 4;
  if (img.rgba[i + 3] < 128) return '';
  return 0.3 * img.rgba[i] + 0.59 * img.rgba[i + 1] + 0.11 * img.rgba[i + 2] < ESCURO ? '#' : 'c';
}
function apagar(cx, cy, x, y) { img.rgba.fill(0, ((cy + y) * img.w + cx + x) * 4, ((cy + y) * img.w + cx + x) * 4 + 4); }
function primeiro(cx, cy, y) { for (let x = 0; x < cw; x++) if (que(cx, cy, x, y) !== '') return x; return cw; }

let total = 0;
for (let q = 0; q < linha_da_folha.frame_count; q++) {
  const cx = q * cw, cy = linha_da_folha.row * ch;
  let topo = 0;
  while (topo < ch && primeiro(cx, cy, topo) === cw) topo++;
  // O plano do rosto: a mediana da coluna mais a esquerda, da testa ao olho.
  const bordas = [];
  for (let y = topo + TESTA[0]; y <= topo + TESTA[1]; y++) bordas.push(primeiro(cx, cy, y));
  bordas.sort((a, b) => a - b);
  const plano = bordas[bordas.length >> 1];
  let apagados = 0;
  const linhas = [];
  for (let y = topo + ABAIXO_DO_NARIZ; y <= topo + ALTURA_DA_CABECA; y++) {
    if (primeiro(cx, cy, y) > plano - PARA_FORA) { if (linhas.length) break; continue; }
    linhas.push(y);
  }
  for (const y of linhas) {
    // O contorno do rosto: o primeiro escuro com claro logo a direita.
    let borda = -1;
    for (let x = plano; x <= plano + JANELA; x++) if (que(cx, cy, x, y) === '#' && que(cx, cy, x + 1, y) === 'c') { borda = x; break; }
    if (borda < 0) borda = plano + 4;
    for (let x = 0; x < borda; x++) if (que(cx, cy, x, y) !== '') { apagar(cx, cy, x, y); apagados++; }
  }
  total += apagados;
  console.log('quadro ' + q + ': plano do rosto em x=' + plano + ', ' + linhas.length + ' linhas com a mao, ' + apagados + ' pixels');
}
if (!so_conferir && total > 0) gravarPng(folha, img.w, img.h, img.rgba);
console.log(total > 0 ? (so_conferir ? 'ha o que consertar' : 'gravado: ' + folha) : 'nada a consertar');
