// O quarto dela, um por degrau da transformacao (01/12/2026). Joao, jogando:
// "faz ela ir piorando com o tempo, com no comeco o quarto limpo e ela ainda
// bem". Ate entao havia um quarto so, o macabro, do primeiro ao ultimo dia.
//
// Sao 6 degraus (casa/ela.gd, ESTAGIOS), do limpo ao destruido:
//
//   0  o quarto limpo: a foto da equipe de cama feita, sem a mancha de sangue
//      da colcha, com o chuvisco da foto alisado, as paredes sem o encardido,
//      a luz de abajur aberta e as correntes da parede em aco, sem ferrugem;
//   1  a mesma foto com a mancha na colcha, menos limpa e menos clara;
//   2  a foto ainda de cama feita, com os primeiros arranhoes no painel, o
//      crucifixo, as primeiras manchas e as correntes comecando a enferrujar;
//   3  a cama destruida (casa-equipe/quarto_colado.png: a foto com a cama e as
//      correntes do PixelLab coladas, de 16/10/2026), com mofo comecando;
//   4  mais sangue, mais arranhao, a primeira marca de mao;
//   5  o quarto macabro inteiro, que ate 01/12/2026 era o unico.
//
// Tudo na grade real da foto (207 x 156, blocos de ~7 px): escurece, poe
// mofo, manchas, respingos com escorrido, arranhoes e marcas de mao - cada
// coisa a partir do seu degrau - e amplia de volta bloco a bloco com as
// fronteiras da foto original, ja cortando em 16:9 para a tela da casa
// (casa/arte/quarto_<degrau>.png, 1280 x 720; o corte e o do casa_fotos.js).
// As correntes da parede dos degraus 0 a 2 sao as da foto colada, trazidas
// para a foto de cama feita. Semente fixa por degrau: rodar de novo da os
// mesmos quartos. Sem dependencia.
//
// **O degrau 0 nao parecia limpo (01/12/2026, rodada 2).** Era a foto so um
// pouco mais clara: continuava escura e sepia, e as correntes, cor de
// ferrugem sobre o painel escuro, se liam como sangue escorrido na parede. A
// foto da equipe e uma foto de noite, entao o limpo e feito por regra, e vale
// cada vez menos ate o degrau 2 (LIMPA): alisa o grao, leva as paredes
// claras para a cor mediana delas, abre as sombras (GAMA), acende o abajur
// (ABAJUR) e pinta as correntes de aco (FERRUGEM). Do 3 em diante a conta e a
// de antes, e o 5 continua sendo o macabro de 16/10.
//
// Uso: node design/sujar_quarto.js
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const PASTA = path.join(__dirname, 'casa-equipe');
const FOTO = path.join(PASTA, 'pixel', 'quarto_sujo.png');
const COLADA = path.join(PASTA, 'quarto_colado.png');
const SAIDA = path.join(__dirname, '..', 'casa', 'arte');
const DEGRAUS = 6;
// O corte em 16:9, como em casa_fotos.js: a tela tem 320 unidades de largura
// e mostra 180 de altura a partir de CORTE.
const LARGURA = 1280, ALTURA = 720, TELA_LARGURA = 320, CORTE = 26;

function lerPng(arquivo) {
  const b = fs.readFileSync(arquivo); let p = 8, w, h, ct, idat = [];
  while (p < b.length) { const n = b.readUInt32BE(p), t = b.toString('ascii', p + 4, p + 8);
    if (t === 'IHDR') { w = b.readUInt32BE(p + 8); h = b.readUInt32BE(p + 12); ct = b[p + 17]; }
    if (t === 'IDAT') idat.push(b.subarray(p + 8, p + 8 + n)); p += 12 + n; }
  const bpp = ct === 6 ? 4 : ct === 2 ? 3 : ct === 4 ? 2 : 1;
  const raw = zlib.inflateSync(Buffer.concat(idat)); const stride = w * bpp;
  const out = Buffer.alloc(w * h * 4); let prev = Buffer.alloc(stride);
  for (let y = 0; y < h; y++) {
    const f = raw[y * (stride + 1)]; const linha = raw.subarray(y * (stride + 1) + 1, (y + 1) * (stride + 1)); const cur = Buffer.alloc(stride);
    for (let i = 0; i < stride; i++) { const a = i >= bpp ? cur[i - bpp] : 0, up = prev[i], c = i >= bpp ? prev[i - bpp] : 0; let v = linha[i];
      if (f === 1) v += a; else if (f === 2) v += up; else if (f === 3) v += (a + up) >> 1;
      else if (f === 4) { const pp = a + up - c, pa = Math.abs(pp - a), pb = Math.abs(pp - up), pc = Math.abs(pp - c); v += (pa <= pb && pa <= pc) ? a : (pb <= pc ? up : c); }
      cur[i] = v & 255; }
    for (let x = 0; x < w; x++) { const o = (y * w + x) * 4, s = x * bpp; out[o] = cur[s]; out[o + 1] = bpp >= 3 ? cur[s + 1] : cur[s]; out[o + 2] = bpp >= 3 ? cur[s + 2] : cur[s]; out[o + 3] = 255; }
    prev = cur; }
  return { w, h, px: out };
}

function gravarPng(arquivo, w, h, px) {
  const crc32 = (buf) => { let c = 0xffffffff; for (let i = 0; i < buf.length; i++) { c ^= buf[i]; for (let k = 0; k < 8; k++) c = (c >>> 1) ^ (0xedb88320 & -(c & 1)); } return (~c) >>> 0; };
  const pedaco = (tipo, dados) => { const t = Buffer.alloc(4); t.writeUInt32BE(dados.length); const corpo = Buffer.concat([Buffer.from(tipo, 'ascii'), dados]); const c = Buffer.alloc(4); c.writeUInt32BE(crc32(corpo)); return Buffer.concat([t, corpo, c]); };
  const ihdr = Buffer.alloc(13); ihdr.writeUInt32BE(w, 0); ihdr.writeUInt32BE(h, 4); ihdr[8] = 8; ihdr[9] = 2;
  const linhas = []; for (let y = 0; y < h; y++) { linhas.push(Buffer.from([0])); for (let x = 0; x < w; x++) linhas.push(px.subarray((y * w + x) * 4, (y * w + x) * 4 + 3)); }
  fs.writeFileSync(arquivo, Buffer.concat([Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]), pedaco('IHDR', ihdr), pedaco('IDAT', zlib.deflateSync(Buffer.concat(linhas), { level: 9 })), pedaco('IEND', Buffer.alloc(0))]));
}

// As fronteiras dos blocos da foto original: onde o pixel muda em mais de 30 %
// das linhas (ou colunas). Ampliar a grade com elas devolve a foto byte a byte.
function fronteiras(im) {
  const { w, h, px } = im;
  const dif = (a, b) => px[a] !== px[b] || px[a + 1] !== px[b + 1] || px[a + 2] !== px[b + 2];
  const col = new Array(w).fill(0), lin = new Array(h).fill(0);
  for (let y = 0; y < h; y++) for (let x = 1; x < w; x++) if (dif((y * w + x) * 4, (y * w + x - 1) * 4)) col[x]++;
  for (let y = 1; y < h; y++) for (let x = 0; x < w; x++) if (dif((y * w + x) * 4, ((y - 1) * w + x) * 4)) lin[y]++;
  const bordas = (arr, n, tam) => [0, ...arr.map((v, i) => [i, v]).filter(([, v]) => v > n * 0.3).map(([i]) => i), tam];
  return { bx: bordas(col, h, w), by: bordas(lin, w, h) };
}

const foto = lerPng(FOTO);
const { bx, by } = fronteiras(foto);
const W = bx.length - 1, H = by.length - 1;
const colada = lerPng(COLADA);
if (colada.w !== W || colada.h !== H) throw new Error(`a grade da foto (${W} x ${H}) nao bate com a colada (${colada.w} x ${colada.h})`);

// A foto da equipe na grade: um pixel por bloco.
const original = Buffer.alloc(W * H * 4);
for (let j = 0; j < H; j++) for (let i = 0; i < W; i++) {
  const sx = (bx[i] + bx[i + 1]) >> 1, sy = (by[j] + by[j + 1]) >> 1;
  foto.px.copy(original, (j * W + i) * 4, (sy * foto.w + sx) * 4, (sy * foto.w + sx) * 4 + 4);
}

// As superficies, na grade. Retangulos a mao sobre a foto.
const PAREDE_DIR = [112, 0, 50, 104];  // parede branca entre o painel e a janela
const PAREDE_ESQ = [0, 0, 44, 86];     // parede da esquerda
const JANELA = [162, 18, 45, 62];
const CAMA = [52, 66, 126, 90];        // a cama feita da foto da equipe
const CRUCIFIXO = [74, 14, 14, 22];
// As correntes da colada ficam no painel, acima da cama: e ate esta linha que
// elas vem para a foto de cama feita.
const PE_DAS_CORRENTES = 69;
const SANGUE = [[70, 20, 16], [56, 15, 12], [84, 28, 19], [46, 17, 13]];
const MOFO = [[44, 42, 34], [32, 31, 26], [54, 50, 40]];
const dentro = (x, y, r) => x >= r[0] && x < r[0] + r[2] && y >= r[1] && y < r[1] + r[3];

// A luz de cada degrau: quanto clareia ou escurece no meio, quanto os cantos
// fecham e quanta cor sobra. O 5 e a conta do quarto macabro de 16/10/2026.
const MEIO = [1.12, 1.07, 1.03, 0.99, 0.92, 0.86];
// O expoente da curva de luz: abaixo de 1 abre as sombras (a foto e de noite).
const GAMA = [0.56, 0.68, 0.8, 0.9, 0.96, 1.0];
// Quanto da limpeza vale em cada degrau, quanto o abajur acende e quanto as
// correntes da parede ja enferrujaram (0 aco, 1 a ferrugem da foto colada).
const LIMPA = [1.0, 0.7, 0.4, 0, 0, 0];
const ABAJUR = [0.2, 0.13, 0.06, 0, 0, 0];
const FERRUGEM = [0.0, 0.25, 0.55, 1, 1, 1];
// Onde a luz do abajur bate: [x, y, raio] na grade - a parede da esquerda,
// por cima do criado-mudo, e a da direita, ao lado da planta.
const LUZES = [[26, 70, 46], [138, 58, 34]];
const CANTOS = [0.06, 0.08, 0.1, 0.12, 0.14, 0.16];
const COR = [1.0, 0.95, 0.9, 0.85, 0.8, 0.75];

function quarto(s) {
  const px = Buffer.from(s <= 2 ? original : colada.px);
  let semente = 16100 + s * 977;
  const rnd = () => { semente = (semente + 0x6D2B79F5) >>> 0; let t = semente; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  const entre = (a, b) => a + rnd() * (b - a);
  const hash = (x, y, k) => { let h = Math.imul(x, 374761393) ^ Math.imul(y, 668265263) ^ Math.imul(k, 2147483647); h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
  const suave = (t) => t * t * (3 - 2 * t);
  const ruido = (x, y, k) => { const x0 = Math.floor(x), y0 = Math.floor(y), fx = suave(x - x0), fy = suave(y - y0);
    const a = hash(x0, y0, k), b = hash(x0 + 1, y0, k), c = hash(x0, y0 + 1, k), d = hash(x0 + 1, y0 + 1, k);
    return a + (b - a) * fx + (c - a) * fy + (a - b - c + d) * fx * fy; };
  const fbm = (x, y, k) => 0.55 * ruido(x / 9, y / 9, k) + 0.3 * ruido(x / 4, y / 4, k + 1) + 0.15 * ruido(x / 2, y / 2, k + 2);
  const pega = (x, y) => { const o = (y * W + x) * 4; return [px[o], px[o + 1], px[o + 2]]; };
  const poe = (x, y, c, a = 1) => { x = Math.round(x); y = Math.round(y); if (x < 0 || y < 0 || x >= W || y >= H) return; const o = (y * W + x) * 4;
    for (let i = 0; i < 3; i++) px[o + i] = Math.max(0, Math.min(255, Math.round(px[o + i] * (1 - a) + c[i] * a))); };
  const lum = (x, y) => { const [r, g, b] = pega(x, y); return (0.299 * r + 0.587 * g + 0.114 * b) / 255; };
  // Quanto de uma coisa que comeca no degrau `de` ja apareceu: 0 antes dele,
  // crescendo ate 1 no ultimo.
  const quanto = (de) => s < de ? 0 : (s - de + 1) / (DEGRAUS - de);

  // Onde ha corrente na parede: a limpeza nao alisa esses pixels, e e neles
  // que a ferrugem entra.
  const corrente = new Uint8Array(W * H);
  if (s <= 2) {
    // As correntes (e, do degrau 2 em diante, o crucifixo) vem da colada: so
    // o que mudou no painel, acima da cama.
    for (let y = 0; y < PE_DAS_CORRENTES; y++) for (let x = 50; x < 112; x++) {
      const o = (y * W + x) * 4;
      const d = Math.abs(original[o] - colada.px[o]) + Math.abs(original[o + 1] - colada.px[o + 1]) + Math.abs(original[o + 2] - colada.px[o + 2]);
      if (d <= 24 || (dentro(x, y, CRUCIFIXO) && s < 2)) continue;
      colada.px.copy(px, o, o, o + 3);
      if (!dentro(x, y, CRUCIFIXO)) corrente[y * W + x] = 1;
    }
  }
  if (s === 0) {
    // A cama limpa: o que e vermelho na colcha vira colcha, no tom dos
    // vizinhos que nao sao sangue.
    const vermelho = (x, y) => { const [r, g, b] = [original[(y * W + x) * 4], original[(y * W + x) * 4 + 1], original[(y * W + x) * 4 + 2]]; return r > 34 && r > g * 1.45 && r > b * 1.7; };
    for (let y = CAMA[1]; y < CAMA[1] + CAMA[3] && y < H; y++) for (let x = CAMA[0]; x < CAMA[0] + CAMA[2]; x++) {
      if (!vermelho(x, y)) continue;
      let r = 0, g = 0, b = 0, n = 0;
      for (let dy = -4; dy <= 4; dy++) for (let dx = -6; dx <= 6; dx++) {
        const xx = x + dx, yy = y + dy;
        if (xx < 0 || yy < 0 || xx >= W || yy >= H || vermelho(xx, yy)) continue;
        const o = (yy * W + xx) * 4; r += original[o]; g += original[o + 1]; b += original[o + 2]; n++;
      }
      if (n === 0) continue;
      const t = 0.9 + 0.2 * hash(x, y, 3);
      const o = (y * W + x) * 4; px[o] = Math.min(255, r / n * t); px[o + 1] = Math.min(255, g / n * t); px[o + 2] = Math.min(255, b / n * t);
    }
  }

  // 0. A limpeza dos primeiros degraus (rodada 2).
  const limpa = LIMPA[s];
  if (limpa > 0) {
    // O grao: cada pixel vai para a media dos vizinhos parecidos com ele, o
    // que apaga o chuvisco da foto sem borrar a borda dos moveis.
    const antes = Buffer.from(px);
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      if (corrente[y * W + x]) continue;
      const o = (y * W + x) * 4; let r = 0, g = 0, b = 0, n = 0;
      for (let dy = -2; dy <= 2; dy++) for (let dx = -2; dx <= 2; dx++) {
        const xx = x + dx, yy = y + dy;
        if (xx < 0 || yy < 0 || xx >= W || yy >= H || corrente[yy * W + xx]) continue;
        const p = (yy * W + xx) * 4;
        if (Math.abs(antes[p] - antes[o]) + Math.abs(antes[p + 1] - antes[o + 1]) + Math.abs(antes[p + 2] - antes[o + 2]) > 34) continue;
        r += antes[p]; g += antes[p + 1]; b += antes[p + 2]; n++;
      }
      const f = limpa * 0.9;
      px[o] = antes[o] + (r / n - antes[o]) * f; px[o + 1] = antes[o + 1] + (g / n - antes[o + 1]) * f; px[o + 2] = antes[o + 2] + (b / n - antes[o + 2]) * f;
    }
    // As paredes: o que e parede clara vai para a cor mediana da propria
    // parede - sai a nuvem de encardido, ficam a planta e o que esta na frente.
    for (const parede of [PAREDE_DIR, PAREDE_ESQ]) {
      const lums = [];
      for (let y = parede[1]; y < parede[1] + parede[3]; y++) for (let x = parede[0]; x < parede[0] + parede[2]; x++)
        if (!dentro(x, y, JANELA)) lums.push(lum(x, y));
      lums.sort((a, b) => a - b);
      const alvo = lums[Math.floor(lums.length * 0.62)];
      let mr = 0, mg = 0, mb = 0, mn = 0;
      for (let y = parede[1]; y < parede[1] + parede[3]; y++) for (let x = parede[0]; x < parede[0] + parede[2]; x++) {
        const l = lum(x, y); if (dentro(x, y, JANELA) || Math.abs(l - alvo) > 0.05) continue;
        const [r, g, b] = pega(x, y); mr += r; mg += g; mb += b; mn++;
      }
      if (mn === 0) continue;
      const cor = [mr / mn, mg / mn, mb / mn];
      for (let y = parede[1]; y < parede[1] + parede[3]; y++) for (let x = parede[0]; x < parede[0] + parede[2]; x++) {
        if (dentro(x, y, JANELA) || corrente[y * W + x]) continue;
        const l = lum(x, y);
        // So o que e parede: bem mais escuro que ela e movel, planta ou sombra;
        // e a cama (colcha e travesseiro sao claros como a parede) fica de
        // fora, com a limpeza sumindo nas linhas logo acima dela.
        const fora_da_cama = dentro(x, y, CAMA) ? 0 : Math.max(0, Math.min(1, (CAMA[1] - y) / 6 + (x < CAMA[0] || x >= CAMA[0] + CAMA[2] ? 1 : 0)));
        const eh = fora_da_cama * Math.max(0, Math.min(1, (l - alvo * 0.36) / (alvo * 0.2)));
        // Uma sombra leve subindo do rodape, para a parede nao virar chapa.
        const queda = 1 - 0.1 * Math.max(0, (y - parede[1]) / parede[3] - 0.5);
        poe(x, y, [cor[0] * queda, cor[1] * queda, cor[2] * queda], eh * Math.min(1, limpa * 0.94));
      }
    }
  }
  // As correntes da parede em aco, enferrujando com os degraus: a cor de
  // ferrugem da foto colada, sobre o painel escuro, parecia sangue escorrido.
  if (FERRUGEM[s] < 1) for (let y = 0; y < PE_DAS_CORRENTES; y++) for (let x = 50; x < 112; x++) {
    if (!corrente[y * W + x]) continue;
    const [r, g, b] = pega(x, y); const l = 0.299 * r + 0.587 * g + 0.114 * b;
    poe(x, y, [l * 0.7 + 30, l * 0.7 + 31, l * 0.7 + 33], 1 - FERRUGEM[s]);
  }

  // 1. A luz: abre as sombras (nos primeiros degraus), clareia ou escurece,
  // fecha os cantos, tira cor e acende o abajur.
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { let [r, g, b] = pega(x, y);
    r = 255 * Math.pow(r / 255, GAMA[s]); g = 255 * Math.pow(g / 255, GAMA[s]); b = 255 * Math.pow(b / 255, GAMA[s]);
    const l = 0.299 * r + 0.587 * g + 0.114 * b;
    const v = MEIO[s] - CANTOS[s] * Math.min(1, Math.hypot((x - W / 2) / (W / 2), (y - H * 0.55) / (H * 0.6)) ** 2);
    let luz = 0;
    if (ABAJUR[s] > 0) for (const [lx, ly, raio] of LUZES) luz += Math.max(0, 1 - Math.hypot(x - lx, (y - ly) * 1.15) / raio) ** 2;
    luz *= ABAJUR[s] * Math.min(1, l / 70 + 0.25);
    const o = (y * W + x) * 4;
    px[o] = Math.min(255, (l + (r - l) * COR[s]) * v + 255 * luz); px[o + 1] = Math.min(255, (l + (g - l) * COR[s]) * v + 214 * luz); px[o + 2] = Math.min(255, (l + (b - l) * COR[s]) * v + 150 * luz); }

  // 2. Mofo: desce do teto e sobe dos cantos, so nas paredes claras.
  const mofo = quanto(3);
  if (mofo > 0) for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    const dir = dentro(x, y, PAREDE_DIR), esq = dentro(x, y, PAREDE_ESQ);
    if (!(dir || esq) || dentro(x, y, JANELA)) continue;
    const perto = Math.max(1 - y / 34, dir ? 1 - Math.abs(x - 161) / 12 : 0, esq ? 1 - x / 14 : 0, esq ? 1 - Math.abs(x - 43) / 8 : 0);
    const n = fbm(x, y, 10) + perto * 0.45 - 0.66 - (1 - mofo) * 0.16;
    if (n > 0) poe(x, y, MOFO[Math.floor(ruido(x / 3, y / 3, 13) * 2.99)], Math.min(0.6, n * 2.2)); }

  // 3. Manchas grandes: sangue velho na cama e no chao, infiltracao no teto.
  function mancha(de, cx, cy, rx, ry, cor, forca, k) {
    const q = quanto(de); if (q <= 0) return;
    rx *= 0.6 + 0.4 * q; ry *= 0.6 + 0.4 * q; forca *= 0.6 + 0.4 * q;
    for (let y = Math.floor(cy - ry); y <= cy + ry; y++) for (let x = Math.floor(cx - rx); x <= cx + rx; x++) {
      const d = Math.hypot((x - cx) / rx, (y - cy) / ry); const n = d - fbm(x, y, k) * 0.9;
      if (n < 0.35) poe(x, y, cor, forca * Math.min(1, (0.35 - n) * 3)); } }
  mancha(3, 112, 104, 22, 9, SANGUE[1], 0.7, 20);
  mancha(4, 84, 118, 12, 6, SANGUE[3], 0.65, 21);
  mancha(4, 134, 126, 20, 6, SANGUE[3], 0.5, 22);
  mancha(2, 70, 140, 18, 5, [40, 26, 18], 0.55, 23);
  mancha(2, 150, 5, 30, 7, [56, 48, 32], 0.55, 24);
  mancha(3, 18, 4, 22, 6, [56, 48, 32], 0.5, 25);
  mancha(4, 186, 120, 16, 8, [30, 22, 16], 0.5, 26);

  // 4. Respingos com escorrido.
  function respingo(de, cx, cy, n, raio, escorre) {
    const q = quanto(de); if (q <= 0) return;
    n = Math.round(n * (0.5 + 0.5 * q));
    for (let i = 0; i < n; i++) { const a = entre(0, Math.PI * 2), r = raio * Math.sqrt(rnd()); const x = Math.round(cx + Math.cos(a) * r * 1.4), y = Math.round(cy + Math.sin(a) * r);
      poe(x, y, SANGUE[i % 4], entre(0.5, 0.9));
      if (escorre && rnd() < 0.3 && lum(x, y) > 0.16) { const L = Math.floor(entre(2, 8)); for (let k = 1; k <= L; k++) poe(x, y + k, SANGUE[1], 0.8 - k * 0.08); } } }
  respingo(4, 130, 44, 22, 7, true);
  respingo(5, 148, 28, 12, 5, true);
  respingo(3, 88, 46, 14, 8, false);
  respingo(4, 24, 54, 14, 6, true);
  respingo(3, 104, 142, 18, 9, false);

  // 5. Arranhoes de unha: tres ou quatro riscos de 1 px, a 3 px um do outro,
  // levemente curvos. Na parede clara, escuros (reboco arrancado); no painel
  // escuro, claros com sombra do lado (a madeira por baixo). Os primeiros
  // aparecem no degrau 2, ainda com a cama feita.
  function arranhao(de, x0, y0, comp, incl, n, claro) {
    if (s < de) return;
    for (let j = 0; j < n; j++) { const L = comp - Math.floor(entre(0, 4)), y1 = y0 + j * 0.6 + entre(-1, 1);
      for (let k = 0; k < L; k++) { const t = k / L, x = x0 + j * 3 + incl * k + 1.2 * Math.sin(t * Math.PI), y = y1 + k, a = 0.55 * (1 - 0.6 * Math.abs(t - 0.4));
        if (claro) { poe(x, y, [112, 92, 72], a); poe(x + 1, y, [14, 10, 8], a * 0.6); } else poe(x, y, [30, 24, 18], a + 0.1); } } }
  // no painel, fora das duas correntes (x ~60-85 e ~100-110) e do crucifixo (x 78-84, y 18-38)
  arranhao(3, 46, 18, 18, 0.15, 3, true);
  arranhao(2, 87, 42, 14, -0.1, 3, true);
  arranhao(4, 116, 60, 14, 0.2, 4, false);
  arranhao(5, 8, 34, 12, 0.3, 3, false);

  // 6. Marcas de mao, do tamanho de uma mao naquela parede (~8 x 10 da grade),
  // com falhas, e algumas arrastadas para baixo.
  const MAO = [
    '.#.#....',
    '.#.#.#..',
    '##.#.#.#',
    '##.#.#.#',
    '######.#',
    '########',
    '.#######',
    '.######.',
    '..#####.',
    '..####..'];
  function mao(de, x0, y0, arrasta, espelho, forca) {
    if (s < de) return;
    for (let j = 0; j < MAO.length; j++) for (let i = 0; i < 8; i++) { if (MAO[j][espelho ? 7 - i : i] !== '#' || rnd() < 0.18) continue;
      poe(x0 + i, y0 + j, SANGUE[rnd() < 0.7 ? 0 : 2], forca * entre(0.75, 1)); }
    for (let k = 1; k <= arrasta; k++) for (let i = 2; i < 7; i++) if (rnd() > 0.25 + k / (arrasta * 2)) poe(x0 + i, y0 + 9 + k, SANGUE[1], forca * (0.8 - k / (arrasta + 3))); }
  mao(4, 132, 30, 10, true, 0.75);
  mao(5, 118, 18, 0, false, 0.8);
  mao(5, 148, 46, 6, false, 0.7);
  mao(5, 22, 44, 5, true, 0.7);
  return px;
}

// De volta ao tamanho da foto, bloco a bloco, ja no corte de 16:9 da tela.
const LW = bx[bx.length - 1], LH = by[by.length - 1];
const coluna = new Int32Array(LW), linha = new Int32Array(LH);
for (let i = 0; i < W; i++) for (let x = bx[i]; x < bx[i + 1]; x++) coluna[x] = i;
for (let j = 0; j < H; j++) for (let y = by[j]; y < by[j + 1]; y++) linha[y] = j;
const escala = LW / TELA_LARGURA;
for (let s = 0; s < DEGRAUS; s++) {
  const px = quarto(s);
  const tela = Buffer.alloc(LARGURA * ALTURA * 4);
  for (let y = 0; y < ALTURA; y++) {
    const j = linha[Math.min(LH - 1, Math.floor((CORTE + y * TELA_LARGURA / LARGURA) * escala))];
    for (let x = 0; x < LARGURA; x++) {
      const i = coluna[Math.floor(x * LW / LARGURA)];
      px.copy(tela, (y * LARGURA + x) * 4, (j * W + i) * 4, (j * W + i) * 4 + 4);
    }
  }
  gravarPng(path.join(SAIDA, `quarto_${s}.png`), LARGURA, ALTURA, tela);
  console.log(`casa/arte/quarto_${s}.png`);
}
