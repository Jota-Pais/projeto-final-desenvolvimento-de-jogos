// Ela, a Leticia, no quarto: a folha de quadros dela, desenhada por regra
// (01/12/2026). Joao, jogando: "deixa a esposa com um desenho mais detalhado,
// mais animada, e faz ela ir piorando com o tempo, com no comeco [...] ela
// ainda bem e com poucos sinais de zumbificacao". Ate entao ela era um boneco
// de 36 x 52 blocos montado em codigo no casa/desenho.gd, em 4 degraus.
//
// Agora sao 88 x 128 pixels - **meio bloco da foto** por pixel, o dobro do
// detalhe de antes: da para ter olho com iris, sobrancelha, boca, curativo,
// algema, veia. Ela esta ajoelhada na cama, de frente, as maos nas coxas, um
// pulso em cada corrente. A folha tem uma linha por degrau (6, os de
// casa/ela.gd) e uma coluna por quadro:
//
//   0, 1  olhando para fora (a cabeca virada ou caida), respirando
//   2     virando o rosto para quem entrou
//   3, 4  olhando para voce, respirando
//   5     piscando (dos degraus em que ela nao pisca mais: um tranco)
//   6, 7  puxando as correntes - um ajeitar de maos no comeco, o bote no fim
//
// O que piora de um degrau para o outro: a pele (de palida a cinza-verde), os
// olhos (vermelhos, amarelos, brancos), a boca (fechada, entreaberta, os
// dentes), as veias (do curativo para os bracos, o pescoco, o rosto), o
// cabelo, a camisola (limpa, manchada, rasgada, ensopada), o curativo (limpo,
// manchado, solto, nenhum), as unhas e a postura (reta, caida, curvada, no
// bote). A luz de cada degrau e a do quarto dele (design/sujar_quarto.js).
//
// Grava casa/arte/ela.png (a folha) e casa/arte/ela.json (o tamanho do quadro
// e onde esta cada pulso em cada quadro: e de la que o casa/desenho.gd puxa as
// correntes). Semente fixa, sem dependencia.
//
// Uso: node design/desenhar_ela.js [previa.png]
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const W = 88, H = 128, DEGRAUS = 6, QUADROS = 8;
const SAIDA = path.join(__dirname, '..', 'casa', 'arte');

function gravarPng(arquivo, w, h, rgba) {
  const crc32 = (buf) => { let c = 0xffffffff; for (let i = 0; i < buf.length; i++) { c ^= buf[i]; for (let k = 0; k < 8; k++) c = (c >>> 1) ^ (0xedb88320 & -(c & 1)); } return (~c) >>> 0; };
  const pedaco = (tipo, dados) => { const t = Buffer.alloc(4); t.writeUInt32BE(dados.length); const corpo = Buffer.concat([Buffer.from(tipo, 'ascii'), dados]); const c = Buffer.alloc(4); c.writeUInt32BE(crc32(corpo)); return Buffer.concat([t, corpo, c]); };
  const ihdr = Buffer.alloc(13); ihdr.writeUInt32BE(w, 0); ihdr.writeUInt32BE(h, 4); ihdr[8] = 8; ihdr[9] = 6;
  const linhas = Buffer.alloc((w * 4 + 1) * h);
  for (let y = 0; y < h; y++) rgba.copy(linhas, y * (w * 4 + 1) + 1, y * w * 4, (y + 1) * w * 4);
  fs.writeFileSync(arquivo, Buffer.concat([Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]), pedaco('IHDR', ihdr), pedaco('IDAT', zlib.deflateSync(linhas, { level: 9 })), pedaco('IEND', Buffer.alloc(0))]));
}

const hash = (x, y, k) => { let h = Math.imul(x | 0, 374761393) ^ Math.imul(y | 0, 668265263) ^ Math.imul(k | 0, 2147483647); h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
const mistura = (a, b, t) => [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t];
const vezes = (c, k) => [c[0] * k, c[1] * k, c[2] * k];
const lerp = (a, b, t) => a + (b - a) * t;

// ------------------------------------------------------------------ as cores

// Os materiais, para o que vem por cima saber onde pode cair (veia so em
// pele, sangue de camisola so em pano).
const PELE = 1, PANO = 2, CABELO = 3, CURATIVO = 4, METAL = 5, OLHO = 6, BOCA = 7;

const COR_DA_PELE = [[236, 204, 182], [224, 198, 178], [204, 190, 170], [176, 176, 154], [150, 162, 140], [128, 146, 124]];
const COR_DO_PANO = [[230, 224, 212], [224, 217, 204], [208, 200, 186], [190, 182, 166], [170, 160, 144], [148, 138, 124]];
const COR_DO_LABIO = [[190, 110, 104], [170, 112, 108], [148, 106, 104], [116, 94, 92], [88, 62, 60], [62, 36, 34]];
// Loira, como na cena inicial (02/12/2026, Joao: "faz a Leticia loira que
// nem na animacao"). Era castanho-escuro.
const COR_DO_CABELO = [198, 158, 86];
const COR_DO_CURATIVO = [236, 232, 220];
const COR_DO_SANGUE = [122, 26, 20];
const COR_DA_VEIA = [[96, 86, 104], [86, 78, 98], [70, 66, 86], [54, 52, 68], [38, 38, 48], [24, 24, 30]];
const ESCLERA = [[240, 236, 228], [236, 214, 206], [226, 176, 168], [216, 200, 126], [208, 206, 164], [238, 242, 222]];
const IRIS = [[92, 62, 42], [88, 60, 42], [60, 40, 30], [150, 138, 84], [176, 172, 132], [238, 242, 222]];
// A luz do quarto de cada degrau em cima dela: o sepia da foto e o escuro
// que cresce (os MEIO de design/sujar_quarto.js, mais ou menos).
const SEPIA = [0.96, 0.85, 0.72];
const CLARO = [0.94, 0.88, 0.82, 0.76, 0.7, 0.64];
const CONTORNO = [20, 13, 11];

// Tres tons de uma cor: a luz vem de cima e da esquerda.
const tom = (cor, n) => vezes(cor, n >= 1 ? 1.1 : n === 0 ? 1 : n === -1 ? 0.8 : 0.62);

// ------------------------------------------------------------------- a tela

function tela() { return { rgb: new Float32Array(W * H * 3), a: new Uint8Array(W * H), mat: new Uint8Array(W * H), cru: new Uint8Array(W * H) }; }
function pinta(im, x, y, cor, mat, cru) {
  x = Math.round(x); y = Math.round(y);
  if (x < 0 || y < 0 || x >= W || y >= H) return;
  const i = y * W + x;
  im.rgb[i * 3] = cor[0]; im.rgb[i * 3 + 1] = cor[1]; im.rgb[i * 3 + 2] = cor[2];
  im.a[i] = 1; if (mat !== undefined) im.mat[i] = mat; im.cru[i] = cru ? 1 : 0;
}
const mat_em = (im, x, y) => (x < 0 || y < 0 || x >= W || y >= H) ? 0 : im.mat[Math.round(y) * W + Math.round(x)];
function elipse(im, cx, cy, rx, ry, f) {
  for (let y = Math.floor(cy - ry); y <= Math.ceil(cy + ry); y++) for (let x = Math.floor(cx - rx); x <= Math.ceil(cx + rx); x++) {
    const dx = (x + 0.5 - cx) / rx, dy = (y + 0.5 - cy) / ry;
    if (dx * dx + dy * dy > 1) continue;
    const r = f(dx, dy, x, y); if (r) pinta(im, x, y, r[0], r[1]);
  }
}
// Um membro: do ponto a ao b, com raio ra numa ponta e rb na outra. f recebe
// de que lado do eixo o pixel esta (-1 a esquerda de quem vai de a para b).
function membro(im, ax, ay, bx, by, ra, rb, f) {
  const r = Math.max(ra, rb) + 1;
  const dx = bx - ax, dy = by - ay, L2 = dx * dx + dy * dy || 1, L = Math.sqrt(L2);
  for (let y = Math.floor(Math.min(ay, by) - r); y <= Math.ceil(Math.max(ay, by) + r); y++) for (let x = Math.floor(Math.min(ax, bx) - r); x <= Math.ceil(Math.max(ax, bx) + r); x++) {
    const px = x + 0.5 - ax, py = y + 0.5 - ay;
    const t = Math.max(0, Math.min(1, (px * dx + py * dy) / L2));
    const qx = px - dx * t, qy = py - dy * t, d = Math.hypot(qx, qy), raio = lerp(ra, rb, t);
    if (d > raio) continue;
    const lado = (px * dy - py * dx) / L / raio;
    const c = f(lado, t, x, y); if (c) pinta(im, x, y, c[0], c[1]);
  }
}
function dentro_do_poligono(pts, x, y) {
  let dentro = false;
  for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) {
    const [xi, yi] = pts[i], [xj, yj] = pts[j];
    if ((yi > y) !== (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) dentro = !dentro;
  }
  return dentro;
}
function poligono(im, pts, f) {
  let x0 = W, x1 = 0, y0 = H, y1 = 0;
  for (const [x, y] of pts) { x0 = Math.min(x0, x); x1 = Math.max(x1, x); y0 = Math.min(y0, y); y1 = Math.max(y1, y); }
  for (let y = Math.floor(y0); y <= Math.ceil(y1); y++) for (let x = Math.floor(x0); x <= Math.ceil(x1); x++) {
    if (!dentro_do_poligono(pts, x + 0.5, y + 0.5)) continue;
    const c = f(x, y); if (c) pinta(im, x, y, c[0], c[1]);
  }
}
function risco(im, ax, ay, bx, by, cor, mat, so_em) {
  const n = Math.ceil(Math.max(Math.abs(bx - ax), Math.abs(by - ay))) || 1;
  for (let i = 0; i <= n; i++) { const x = lerp(ax, bx, i / n), y = lerp(ay, by, i / n);
    if (so_em !== undefined && mat_em(im, x, y) !== so_em) continue;
    pinta(im, x, y, cor, mat); }
}

// ------------------------------------------------------------------ a pose

// Onde as correntes saem da parede, no espaco do quadro (as pontas da foto,
// medidas em casa/comodos.gd): e para la que os pulsos vao quando ela puxa.
const PAREDE = [[10, 65], [77, 67]];
const PULSO_PARADO = [[33, 93], [55, 93]];
// Quanto cada degrau cai para a frente, e quanto os bracos ja ficam esticados
// para as correntes mesmo parada (do degrau 4 em diante ela nao descansa).
const CURVA = [0, 1, 2, 4, 6, 8];
const TENSAO = [0, 0, 0, 0.08, 0.3, 0.5];
// Quanto os pulsos vao para a parede nos dois quadros de puxar.
const PUXAO = [[0.05, 0.08], [0.07, 0.11], [0.14, 0.22], [0.22, 0.36], [0.2, 0.34], [0.16, 0.3]];

function pose(s, q) {
  const fora = q <= 1 ? 1 : q === 2 ? 0.5 : 0;
  const puxa = q === 6 ? PUXAO[s][0] : q === 7 ? PUXAO[s][1] : 0;
  const respira = (q === 1 || q === 4) ? 1 : 0;
  const p = { s, q, fora, puxa };
  // Os ombros sobem um pixel quando o ar entra.
  p.ombro = 40 + CURVA[s] * 0.6 + respira + (puxa > 0 ? 1 + s * 0.4 : 0);
  // A cabeca: nos tres primeiros degraus "fora" e o rosto virado para o lado;
  // dai em diante e a cabeca caida, que levanta para olhar quem entrou.
  const caida = s >= 3 ? fora * (3 + s) : fora * 1.5;
  p.cx = 44 + [0, 0, -1, -2, 2, 0][s] + (s < 3 ? -1.5 * fora : 0) + (q === 7 ? (s % 2 ? 1 : -1) : 0);
  p.cy = 20 + CURVA[s] + respira + caida + (puxa > 0 ? 1 + s * 0.6 : 0) + (q === 5 && s >= 3 ? -1 : 0);
  p.vira = s < 3 ? fora : 0;
  p.caida = s >= 3 ? fora : 0;
  p.olhos = (q === 5 && s < 3) ? 'fechados' : 'abertos';
  if (s === 0 && q === 6) p.olhos = 'fechados';
  p.boca = [0, 0, 1, 2, 2, 3][s] + (puxa > 0 && s >= 2 ? 1 : 0);
  if (s >= 3 && q === 5) p.boca += 1;
  p.boca = Math.min(3, p.boca);
  p.pulso = [0, 1].map((i) => {
    const k = TENSAO[s] + puxa;
    return [lerp(PULSO_PARADO[i][0], PAREDE[i][0], k), lerp(PULSO_PARADO[i][1], PAREDE[i][1], k) + CURVA[s] * 0.3];
  });
  return p;
}

// ------------------------------------------------------------------ o corpo

function desenhar(s, q) {
  const im = tela(), p = pose(s, q);
  const pele = COR_DA_PELE[s], pano = COR_DO_PANO[s], O = p.ombro;
  const bagunca = [0, 0.15, 0.35, 0.6, 0.85, 1][s];
  const K = s * 100 + 7;

  // 1. O cabelo de tras: a massa em volta da cabeca e caindo atras dos ombros.
  const largo = 13.5 + bagunca * 2.5;
  elipse(im, p.cx, p.cy - 1, largo, 14.5 + bagunca, (dx, dy, x, y) => [tom(COR_DO_CABELO, dx > 0.5 ? -1 : 0), CABELO]);
  poligono(im, [[p.cx - largo, p.cy], [p.cx + largo, p.cy], [p.cx + largo + 3 + bagunca * 2, O + 24], [p.cx - largo - 3 - bagunca * 2, O + 24]], (x, y) => {
    // A barra do cabelo e em pontas, mais desfiada a cada degrau.
    const ponta = O + 24 - 2 - hash(x >> 1, 3, K) * (3 + bagunca * 7);
    if (y > ponta) return null;
    return [tom(COR_DO_CABELO, x > p.cx + 6 ? -1 : (hash(x, y >> 2, K) < 0.12 ? 1 : 0)), CABELO];
  });

  // 2. As coxas (ela esta ajoelhada, de frente) e o curativo na perna.
  const coxa = (cx, lado) => membro(im, cx, 101 + CURVA[s] * 0.2, cx - lado, 114, 10.6, 10.6, (l, t, x, y) => {
    const fora_ = l * -lado; // > 0 do lado de fora da perna
    let n = fora_ > 0.62 ? -1 : (fora_ < -0.2 && y < 110 ? 1 : 0);
    if (y > 121) n = -1;
    if (y < 105) n = -1; // a sombra da barra da camisola
    return [tom(pele, n), PELE];
  });
  // As coxas encostam uma na outra, e a sombra entre elas e curta, so no alto
  // (02/12/2026, Joao: "tem um risco entre as pernas dela"): com um vao de
  // 2 px o contorno descia preto ate o chao, e a sombra ia ate abaixo dos
  // joelhos, para fora do desenho.
  coxa(33, 1); coxa(55, -1);
  for (let y = 103; y < 111; y++) if (mat_em(im, 44, y) === PELE) pinta(im, 44, y, tom(pele, -1), PELE);
  if (s <= 3) {
    // O curativo: a faixa em volta da coxa (a mordida foi na perna, na cena
    // inicial). Limpo, manchado, encardido, e por fim solto.
    for (let y = 105; y <= 112; y++) for (let x = 18; x <= 43; x++) {
      if (mat_em(im, x, y) !== PELE) continue;
      if (s === 3 && hash(x >> 1, y >> 1, K) < 0.3) continue;
      const borda = y === 105 || y === 112 || (y === 108 && x % 6 < 4);
      const sujo = mistura(COR_DO_CURATIVO, [150, 120, 96], [0, 0.12, 0.4, 0.62][s]);
      pinta(im, x, y, tom(sujo, borda ? -1 : (x < 23 ? -1 : 0)), CURATIVO);
    }
    const raio = [1.1, 3.6, 5, 6][s];
    elipse(im, 30, 109, raio * 1.25, Math.max(1.1, raio * 0.8), (dx, dy, x, y) => {
      if (mat_em(im, x, y) !== CURATIVO) return null;
      return [mistura(COR_DO_SANGUE, [60, 22, 16], s >= 2 ? 0.55 : hash(x, y, K) * 0.3), CURATIVO];
    });
    if (s === 3) { risco(im, 22, 112, 20, 122, tom(COR_DO_CURATIVO, -1), CURATIVO); risco(im, 37, 112, 39, 119, tom(COR_DO_CURATIVO, -1), CURATIVO); }
  } else {
    // Sem curativo: a mordida aberta, escura.
    elipse(im, 30, 108.5, 6, 4, (dx, dy, x, y) => mat_em(im, x, y) === PELE ? [dx * dx + dy * dy < 0.4 ? [28, 12, 12] : [78, 20, 18], PELE] : null);
  }

  // 3. A camisola: ombros, mangas curtas, o corpo ate a cintura e a barra
  // aberta por cima das coxas.
  const corpo = [[38, O - 3], [50, O - 3], [60, O], [66, O + 7], [67, O + 16], [58, O + 17], [57, O + 34], [63, 101], [25, 101], [31, O + 34], [30, O + 17], [21, O + 16], [22, O + 7], [28, O]];
  poligono(im, corpo, (x, y) => {
    // A barra ondula; do degrau 3 em diante esta rasgada.
    let barra = 101 - 1.5 + 1.5 * Math.sin(x * 0.55);
    if (s >= 3) barra -= hash(x >> 1, 9, K) < 0.3 + bagunca * 0.25 ? 2 + hash(x >> 1, 11, K) * (2 + bagunca * 6) : 0;
    if (y > barra) return null;
    let n = x > 56 ? -1 : (x < 31 && y < O + 30 ? 1 : 0);
    // As pregas: tres, abaixo da cintura, e a sombra do busto.
    if (y > O + 30 && (x === 36 || x === 51 || (x === 44 && y > O + 40))) n = -1;
    if (y === O + 21 && x > 34 && x < 54) n = Math.min(n, -1);
    if (y < O + 17 && (x < 30 || x > 58) && y > O + 13) n = -1; // a barra da manga
    let cor = tom(pano, n);
    // Suor e encardido, do degrau 1 em diante.
    if (s >= 1 && hash(x >> 2, y >> 2, K + 1) < 0.06 + bagunca * 0.16) cor = vezes(cor, 0.9);
    return [cor, PANO];
  });
  // O decote redondo, com a clavicula.
  elipse(im, 44, O - 1, 6.6, 5.2, (dx, dy, x, y) => y >= O - 3 ? [tom(pele, dy > 0.45 ? -1 : 0), PELE] : null);
  risco(im, 39, O + 1, 42, O + 2, tom(pele, -1), PELE, PELE); risco(im, 46, O + 2, 49, O + 1, tom(pele, -1), PELE, PELE);

  // 4. O pescoco, com a sombra do queixo.
  for (let y = Math.round(p.cy + 8); y <= O - 1; y++) for (let x = 40; x <= 47; x++) {
    const xx = x + Math.round((p.cx - 44) * 0.5);
    // So a linha logo abaixo do queixo e escura; o resto do pescoco e meia
    // sombra (a faixa toda escura parecia barba).
    const n = y >= p.cy + 15 && y < p.cy + 17 ? -2 : (y < p.cy + 17 || x >= 46 ? -1 : 0);
    pinta(im, xx, y, tom(pele, n), PELE);
  }

  // 5. O rosto.
  const hx = p.cx, hy = p.cy;
  // A metade de baixo e mais comprida que a de cima e afina no queixo
  // (02/12/2026, Joao: "arruma um pouco o rosto dela, ela ta sem queixo"):
  // com 12 px a boca ficava a 2 px da borda e a sombra do pescoco colava nela.
  const BAIXO = 15;
  for (let y = Math.floor(hy - 12); y <= hy + BAIXO; y++) for (let x = Math.floor(hx - 10); x <= hx + 10; x++) {
    const dx = x + 0.5 - hx, dy = y + 0.5 - hy;
    const r = dy > 0 ? BAIXO : 12;
    const meia = 10 * Math.sqrt(Math.max(0, 1 - (dy / r) * (dy / r))) * (1 - 0.3 * Math.max(0, dy / r));
    if (Math.abs(dx) > meia) continue;
    // A sombra do lado direito do rosto, e do rosto inteiro quando esta caido.
    let n = dx > meia - 2.2 ? -1 : (dx < -meia + 2 && dy < 4 ? 1 : 0);
    if (p.vira > 0.4 && dx > 2) n = -1;
    if (p.caida > 0.4) n = dy < -2 ? -1 : -2;
    pinta(im, x, y, tom(pele, n), PELE);
  }
  // As feicoes andam para o lado quando o rosto vira.
  const fx = Math.round(hx - 0.5 + p.vira * -3), fy = Math.round(hy);
  const olha = p.vira > 0.4 ? -1 : 0;
  if (p.caida < 0.4) {
    // A olheira, mais funda a cada degrau; no fim e a orbita inteira.
    const olheira = mistura(pele, [70, 44, 50], [0.16, 0.3, 0.44, 0.58, 0.72, 0.9][s]);
    for (const lado of [-1, 1]) {
      const ex = fx + lado * 5;
      if (s >= 4) for (let y = fy - 2; y <= fy + 4; y++) for (let x = ex - 3; x <= ex + 3; x++) if (mat_em(im, x, y) === PELE && Math.hypot(x - ex, (y - fy - 1) * 1.2) < 3.6) pinta(im, x, y, olheira, PELE);
      for (let x = ex - 2; x <= ex + 2; x++) pinta(im, x, fy + 3, olheira, PELE);
      if (s >= 2) for (let x = ex - 1; x <= ex + 2; x++) pinta(im, x, fy + 4, mistura(pele, olheira, 0.6), PELE);
      // A sobrancelha: preocupada no comeco (a ponta de dentro para cima),
      // fechada depois; no ultimo degrau nao sobra.
      if (s < 5) for (let k = -2; k <= 2; k++) {
        const dentro = k * -lado; // > 0 perto do nariz
        const sobe = s < 3 ? (dentro >= 1 ? -1 : 0) : (dentro >= 1 ? 1 : 0);
        pinta(im, ex + k, fy - 3 + sobe, vezes(COR_DO_CABELO, 0.55), PELE);
      }
      if (p.olhos === 'fechados') {
        for (let x = ex - 2; x <= ex + 2; x++) pinta(im, x, fy + 1, [50, 32, 28], OLHO);
        continue;
      }
      // O olho: cilios, o branco, a iris e a pupila, duas linhas de altura.
      for (let x = ex - 2; x <= ex + 2; x++) pinta(im, x, fy - 1, [44, 28, 24], OLHO);
      for (let y = fy; y <= fy + 1; y++) for (let x = ex - 2; x <= ex + 2; x++) {
        if (y === fy + 1 && Math.abs(x - ex) === 2) { pinta(im, x, y, tom(pele, -1), PELE); continue; }
        const d = x - (ex + olha);
        let cor = ESCLERA[s];
        if (s <= 3 && Math.abs(d) <= 1) cor = IRIS[s];
        if (s === 2 && Math.abs(d) <= 1) cor = [22, 14, 12];           // a pupila aberta inteira
        if (s <= 1 && d === 0) cor = [22, 14, 12];
        if (s === 3 && d === 0 && y === fy) cor = [30, 22, 16];          // um ponto so
        if (s === 4 && d === 0 && y === fy) cor = [96, 92, 70];
        if (s <= 1 && d === -1 && y === fy) cor = mistura(IRIS[s], [255, 255, 255], 0.55); // o brilho
        // Do degrau 1 ao 3 o canto do olho esta vermelho.
        if (s >= 1 && s <= 3 && Math.abs(x - ex) === 2) cor = mistura(ESCLERA[s], [200, 70, 60], 0.3 + s * 0.15);
        pinta(im, x, y, cor, OLHO, s === 5);
      }
    }
    // O nariz e a boca.
    pinta(im, fx + 1, fy + 5, tom(pele, -1), PELE); pinta(im, fx + 1, fy + 6, tom(pele, -1), PELE); pinta(im, fx - 1, fy + 7, tom(pele, -2), PELE); pinta(im, fx + 1, fy + 7, tom(pele, -2), PELE);
    const labio = COR_DO_LABIO[s], by = fy + 9;
    if (p.boca === 0) {
      for (let x = fx - 2; x <= fx + 2; x++) pinta(im, x, by, labio, BOCA);
      if (s === 0) { pinta(im, fx - 3, by - 1, mistura(pele, labio, 0.6), BOCA); pinta(im, fx + 3, by - 1, mistura(pele, labio, 0.6), BOCA); }
      for (let x = fx - 1; x <= fx + 1; x++) pinta(im, x, by + 1, mistura(pele, labio, 0.45), BOCA);
    } else {
      const meia = p.boca, alto = p.boca === 1 ? 1 : p.boca;
      for (let y = by - 1; y <= by + alto; y++) for (let x = fx - meia - 1; x <= fx + meia + 1; x++) {
        const beira = y === by - 1 || y === by + alto || Math.abs(x - fx) === meia + 1;
        let cor = beira ? labio : [26, 10, 10];
        // Os dentes: a fileira de cima sempre, a de baixo no bote.
        if (!beira && p.boca >= 2 && y === by) cor = s >= 4 ? [196, 180, 120] : [224, 216, 196];
        if (!beira && p.boca >= 3 && y === by + alto - 1 && (x + 99) % 2 === 0) cor = [196, 180, 120];
        pinta(im, x, y, cor, BOCA);
      }
    }
    // O rosado da bochecha, so enquanto ela esta bem.
    if (s === 0) for (const lado of [-1, 1]) { pinta(im, fx + lado * 6, fy + 5, mistura(pele, [226, 150, 140], 0.5), PELE); pinta(im, fx + lado * 6 - lado, fy + 5, mistura(pele, [226, 150, 140], 0.35), PELE); }
  }

  // 6. O cabelo da frente: a risca no meio, a testa, e as duas mechas que
  // descem pela frente dos ombros.
  const risca = hx + p.vira * -2;
  for (let y = Math.floor(hy - 14); y <= O + 22; y++) for (let x = Math.floor(hx - 15); x <= hx + 15; x++) {
    const dx = x + 0.5 - risca, dy = y + 0.5 - hy;
    const lado = Math.abs(x + 0.5 - hx);
    let e_cabelo = false;
    // A testa: a linha do cabelo sobe no meio e desce para as temporas.
    if (dy < -5.5 + 0.05 * dx * dx + p.caida * 9 && lado <= 11 && dy > -13.5) e_cabelo = true;
    // As mechas: do lado do rosto ate o peito, ondulando e afinando.
    const fim = O + 20 - hash(Math.sign(dx) + 5, 2, K) * 4;
    const onda = Math.sin(y * 0.33 + (dx > 0 ? 1.5 : 0)) * 1.1;
    const dentro_ = 8.2 - Math.max(0, (y - hy - 9) * 0.12) + onda - p.caida * 3 - (dx > 0 ? p.vira * 3 : -p.vira * 1.5);
    const fora_ = 12.6 + onda + bagunca * 1.5 - Math.max(0, (y - fim + 10) * 0.35);
    if (lado >= dentro_ && lado <= fora_ && dy > -9 && y < fim) e_cabelo = true;
    // Despenteado: fios soltos que crescem com o degrau.
    if (!e_cabelo && bagunca > 0.2 && lado <= fora_ + 2 && dy > -15 && y < fim + 3 && hash(x, y >> 1, K + 2) < bagunca * 0.07 && im.a[y * W + x]) e_cabelo = true;
    if (!e_cabelo) continue;
    let n = hash(x >> 1, (y / 5) | 0, K + 3) < 0.2 ? 1 : 0;
    if (dx > 6) n = -1;
    if (Math.abs(dx) < 0.6 && dy < -6) n = 1; // a risca
    pinta(im, x, y, tom(COR_DO_CABELO, n), CABELO);
  }
  // Do degrau 3 em diante, fios na cara.
  if (s >= 3 && p.caida < 0.4) for (let k = 0; k < s - 1; k++) {
    const x0 = hx - 7 + hash(k, 1, K) * 14;
    risco(im, x0, hy - 9, x0 + (hash(k, 2, K) - 0.5) * 6, hy + 2 + hash(k, 3, K) * 9, tom(COR_DO_CABELO, 0), CABELO);
  }

  // 7. Os bracos: do ombro ao cotovelo, do cotovelo ao pulso, a mao e a
  // algema. Por cima da camisola.
  for (const i of [0, 1]) {
    const lado = i === 0 ? -1 : 1;
    const ombro = [44 + lado * 19, O + 13], pulso = p.pulso[i];
    // O cotovelo: no meio do caminho, empurrado para fora.
    const meio = [(ombro[0] + pulso[0]) / 2, (ombro[1] + pulso[1]) / 2];
    const dobra = Math.max(1.5, 9 - Math.hypot(pulso[0] - ombro[0], pulso[1] - ombro[1]) * 0.12);
    const cot = [meio[0] + lado * dobra, meio[1] + 2];
    const sombra = (l) => (l * lado < -0.5 ? -1 : (l * lado > 0.45 ? 1 : 0));
    membro(im, ombro[0], ombro[1], cot[0], cot[1], 3.7, 3.3, (l) => [tom(pele, lado > 0 ? Math.min(0, sombra(l)) : sombra(l)), PELE]);
    membro(im, cot[0], cot[1], pulso[0], pulso[1], 3.3, 2.8, (l) => [tom(pele, lado > 0 ? Math.min(0, sombra(l)) : sombra(l)), PELE]);
    // A mao: aberta na coxa no comeco; em garra, com as unhas, no fim.
    const dir = [pulso[0] - cot[0], pulso[1] - cot[1]], L = Math.hypot(dir[0], dir[1]) || 1;
    const mx = pulso[0] + dir[0] / L * 4.5, my = pulso[1] + dir[1] / L * 4.5;
    elipse(im, mx, my, 4.2, 3.8, (dx, dy) => [tom(pele, dy > 0.5 ? -1 : 0), PELE]);
    for (let d = -1; d <= 1; d++) {
      const px = mx + d * 2 + dir[0] / L * 3, py = my + dir[1] / L * 3 + 1;
      pinta(im, px, py, tom(pele, -1), PELE);
      if (s >= 2) pinta(im, px, py + 1, s >= 4 ? [30, 24, 22] : mistura(pele, [60, 50, 54], 0.6), PELE);
      if (s >= 4) pinta(im, px, py + 2, [30, 24, 22], PELE);
    }
    // A algema: uma argola de ferro no pulso, com o brilho em cima.
    elipse(im, pulso[0], pulso[1], 4.3, 2.4, (dx, dy) => [dy < -0.2 ? [150, 148, 142] : [74, 72, 70], METAL]);
    pinta(im, pulso[0] - 1, pulso[1] - 1, [206, 204, 196], METAL);
    pinta(im, pulso[0] + lado * 4, pulso[1], [60, 58, 56], METAL);
  }

  // 8. As veias escuras: saem da mordida e sobem. So em pele.
  function veia(x, y, passos, vx, vy, k) {
    const cor = COR_DA_VEIA[s];
    for (let i = 0; i < passos; i++) {
      if (mat_em(im, x, y) === PELE) pinta(im, x, y, mistura([im.rgb[(Math.round(y) * W + Math.round(x)) * 3], im.rgb[(Math.round(y) * W + Math.round(x)) * 3 + 1], im.rgb[(Math.round(y) * W + Math.round(x)) * 3 + 2]], cor, 0.75), PELE);
      x += vx + (hash(i, k, K + 5) - 0.5) * 1.6; y += vy + (hash(i, k + 1, K + 5) - 0.5) * 0.8;
    }
  }
  if (s >= 1) { veia(27, 104, 5 + s * 2, -0.2, -1, 1); veia(34, 104, 4 + s * 2, 0.3, -1, 2); }
  if (s >= 2) for (const i of [0, 1]) { const w = p.pulso[i]; veia(w[0], w[1] - 3, 5 + s * 2, i ? 0.4 : -0.4, -1, 3 + i); }
  if (s >= 3) { veia(41, O - 1, 6 + s, -0.1, -1, 5); veia(47, O - 1, 6 + s, 0.2, -1, 6); veia(60, 116, 6, 0.2, -1, 7); }
  if (s >= 4 && p.caida < 0.4) { veia(hx - 7, hy + 9, 8, 0.2, -1, 8); veia(hx + 7, hy + 9, 8, -0.2, -1, 9); veia(hx - 4, hy - 4, 5, -0.5, 0.6, 10); }
  if (s >= 5 && p.caida < 0.4) { veia(hx + 3, hy - 6, 6, 0.5, 0.7, 11); veia(hx - 2, hy + 12, 5, 0.1, -1, 12); }

  // 9. O sangue: da gengiva para o queixo e o decote, e a mancha no peito
  // que cresce.
  const sangue = (x, y, so) => { if (mat_em(im, x, y) === so) pinta(im, x, y, hash(x, y, K + 6) < 0.3 ? vezes(COR_DO_SANGUE, 0.6) : COR_DO_SANGUE, so); };
  if (s >= 1 && p.caida < 0.4 && p.olhos !== 'fechados') sangue(fx + 2, fy + 10, PELE);
  if (s >= 2) for (let k = 0; k < 2 + s * 2; k++) sangue(40 + Math.floor(hash(k, 1, K + 7) * 9), O + 3 + Math.floor(hash(k, 2, K + 7) * (3 + s * 2)), PANO);
  if (s >= 3) {
    const r = [0, 0, 0, 3, 6, 10][s];
    elipse(im, 45.5, O + 12, r, r * 1.2, (dx, dy, x, y) => (mat_em(im, x, y) === PANO && dx * dx + dy * dy < 0.5 + hash(x, y, K + 8) * 0.6) ? [hash(x, y, K + 9) < 0.35 ? vezes(COR_DO_SANGUE, 0.55) : COR_DO_SANGUE, PANO] : null);
    for (let k = 0; k < s; k++) { const x = 41 + Math.floor(hash(k, 4, K + 7) * 9); for (let y = O + 12; y < O + 16 + hash(k, 5, K + 7) * (6 + s * 3); y++) sangue(x, y, PANO); }
  }
  if (s >= 4 && p.caida < 0.4) { for (let y = fy + 10; y <= fy + 12; y++) for (let x = fx - 2; x <= fx + 2; x++) if (hash(x, y, K + 10) < 0.7) sangue(x, y, PELE); for (let y = Math.round(hy + 12); y < O; y++) sangue(fx + (y % 2), y, PELE); }

  // 10. A luz do quarto e o contorno escuro, que e o que a separa da foto.
  const rgba = Buffer.alloc(W * H * 4);
  for (let i = 0; i < W * H; i++) {
    if (!im.a[i]) continue;
    for (let c = 0; c < 3; c++) rgba[i * 4 + c] = Math.max(0, Math.min(255, Math.round(im.rgb[i * 3 + c] * (im.cru[i] ? 1 : SEPIA[c] * CLARO[s]))));
    rgba[i * 4 + 3] = 255;
  }
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    if (im.a[y * W + x]) continue;
    const vizinho = (x > 0 && im.a[y * W + x - 1]) || (x < W - 1 && im.a[y * W + x + 1]) || (y > 0 && im.a[(y - 1) * W + x]) || (y < H - 1 && im.a[(y + 1) * W + x]);
    if (!vizinho) continue;
    const o = (y * W + x) * 4; rgba[o] = CONTORNO[0]; rgba[o + 1] = CONTORNO[1]; rgba[o + 2] = CONTORNO[2]; rgba[o + 3] = 255;
  }
  return { rgba, pulsos: p.pulso.map((w, i) => [Math.round(w[0] + (i ? 4 : -4)), Math.round(w[1])]) };
}

// ------------------------------------------------------------------ a folha

const folha = Buffer.alloc(W * QUADROS * H * DEGRAUS * 4);
const pulsos = [];
for (let s = 0; s < DEGRAUS; s++) {
  pulsos.push([]);
  for (let q = 0; q < QUADROS; q++) {
    const { rgba, pulsos: w } = desenhar(s, q);
    pulsos[s].push(w);
    for (let y = 0; y < H; y++) rgba.copy(folha, ((s * H + y) * W * QUADROS + q * W) * 4, y * W * 4, (y + 1) * W * 4);
  }
}
gravarPng(path.join(SAIDA, 'ela.png'), W * QUADROS, H * DEGRAUS, folha);
fs.writeFileSync(path.join(SAIDA, 'ela.json'), JSON.stringify({ largura: W, altura: H, degraus: DEGRAUS, quadros: QUADROS, parede: PAREDE, pulsos }) + '\n');
console.log(`casa/arte/ela.png ${W * QUADROS} x ${H * DEGRAUS}, casa/arte/ela.json`);

// A previa, para olhar: a folha ampliada 3x sobre o tom do quarto.
if (process.argv[2]) {
  const k = 3, LW = W * QUADROS * k, LH = H * DEGRAUS * k, grande = Buffer.alloc(LW * LH * 4);
  for (let y = 0; y < LH; y++) for (let x = 0; x < LW; x++) {
    const o = (y * LW + x) * 4, i = (Math.floor(y / k) * W * QUADROS + Math.floor(x / k)) * 4;
    const a = folha[i + 3] / 255, fundo = (Math.floor(x / k / W) + Math.floor(y / k / H)) % 2 ? [52, 40, 32] : [112, 92, 72];
    for (let c = 0; c < 3; c++) grande[o + c] = folha[i + c] * a + fundo[c] * (1 - a);
    grande[o + 3] = 255;
  }
  gravarPng(process.argv[2], LW, LH, grande);
  console.log(process.argv[2]);
}
