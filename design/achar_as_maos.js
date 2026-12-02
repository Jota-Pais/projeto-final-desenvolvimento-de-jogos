// Acha as maos do jogador em cada quadro da folha do PixelLab e grava
// rua/arte/jogador/maos.json, que rua/bracos.gd le para desenhar os bracos
// segurando a arma (21/10/2026, Joao: "faz as animacoes de segurando e usando
// cada arma"; questionario: "Por codigo agora").
//
// O boneco tem os bracos desenhados caidos do lado do corpo. Para ele segurar
// a arma sem ficar com quatro bracos (o defeito que o Joao achou no morto do
// zumbi), o codigo cobre a mao desenhada com a manga e leva o antebraco dali
// ate o cabo - e para isso precisa saber onde a mao esta em cada quadro.
//
// A mao e a mancha de pele abaixo do pescoco. Ate 02/12/2026 eram so os tres
// tons claros da pele; os quadros andando tem outros, e a mao de alguns nao
// era achada (o braco de codigo ficava sem saber onde ela estava, e o remendo
// nao a cobria). Agora e pele qualquer tom quente e rosado (o couro da mochila
// tem bem menos azul), so em pe e andando; a mancha sem nenhum dos tres tons
// da lista vale se nao for o pescoco na gola nem o tornozelo (ver
// maosDaCelula). Agachado continua pelos tres tons. Grava, por animacao e
// direcao, a lista de maos de cada quadro em px da celula.
//
// Uso: node design/achar_as_maos.js rua/arte/jogador/Jogador_rua-Idle.json
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const PELE = ['e6b9a1', 'd09781', 'b27560'];
const MENOR_MANCHA = 3;
// Mancha sem nenhum dos tres tons da lista so e mao se tiver este tamanho,
// estiver a esta distancia abaixo da linha do pescoco (a gola) e longe assim
// da pele parada que nao e mao. E abaixo de CANELA e tornozelo.
const MAO_SEM_TOM_DA_LISTA = 4;
const GOLA = 8;
const PERTO_DA_GOLA = 3;
const CANELA = 82;
// O azul da pele e pelo menos tantos por cento do vermelho; no couro da
// mochila fica em uns 34.
const AZUL_DA_PELE = 42;
// Agachado, o rosto desce abaixo da linha do pescoco e entrava na lista como
// mao: a garrafa parada era desenhada em cima do olho (01/12/2026). Nos
// quadros agachados fica de fora a mancha que esta acima de ROSTO_ATE, e a
// grande (de ROSTO_GRANDE px para cima) que esta ate ROSTO_GRANDE_ATE: as maos
// tem de 3 a 30 px e ficam do joelho para baixo; o rosto tem de 30 a 120.
const ROSTO_ATE = 63;
const ROSTO_GRANDE_ATE = 67;
const ROSTO_GRANDE = 28;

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
      if (f === 0) p = 0; else if (f === 1) p = a; else if (f === 2) p = b;
      else if (f === 3) p = (a + b) >> 1;
      else { const q = a + b - c; const pa = Math.abs(q - a), pb = Math.abs(q - b), pc = Math.abs(q - c); p = pa <= pb && pa <= pc ? a : pb <= pc ? b : c; }
      rgba[y * linha + x] = (v + p) & 255;
    }
  }
  return { w, h, rgba };
}

const json = process.argv[2];
const layout = JSON.parse(fs.readFileSync(json, 'utf8')).spritesheet;
const img = lerPng(path.join(path.dirname(json), layout.path));
const cw = layout.cell_size.width, ch = layout.cell_size.height;
const nomes = { south: 'sul', 'south-east': 'sudeste', east: 'leste', 'north-east': 'nordeste', north: 'norte', 'north-west': 'noroeste', west: 'oeste', 'south-west': 'sudoeste' };

function cor(x, y) {
  const i = (y * img.w + x) * 4;
  if (img.rgba[i + 3] < 128) return '';
  return [0, 1, 2].map((c) => img.rgba[i + c].toString(16).padStart(2, '0')).join('');
}

// Pele, contando os tons de sombra e de luz que a lista nao tem.
function e_pele(x, y) {
  const i = (y * img.w + x) * 4;
  if (img.rgba[i + 3] < 128) return false;
  const r = img.rgba[i], g = img.rgba[i + 1], b = img.rgba[i + 2];
  return r > g && g > b && r >= 100 && g - b <= 40 && b * 100 >= r * AZUL_DA_PELE;
}

// As manchas de pele da celula abaixo da linha do pescoco, pelo teste `pele`:
// o centro, o tamanho e quantos pixels tem um dos tres tons da lista.
function manchas(cx, cy, pescoco, pele) {
  const visto = new Set();
  const lista = [];
  for (let y = pescoco; y < ch; y++) for (let x = 0; x < cw; x++) {
    const k = y * cw + x;
    if (visto.has(k) || !pele(cx + x, cy + y)) continue;
    const fila = [[x, y]]; visto.add(k);
    let sx = 0, sy = 0, n = 0, da_lista = 0, x0 = x, x1 = x, y0 = y, y1 = y;
    while (fila.length) {
      const [px, py] = fila.pop();
      sx += px; sy += py; n++;
      x0 = Math.min(x0, px); x1 = Math.max(x1, px); y0 = Math.min(y0, py); y1 = Math.max(y1, py);
      if (PELE.includes(cor(cx + px, cy + py))) da_lista++;
      for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
        const nx = px + dx, ny = py + dy;
        if (nx < 0 || ny < pescoco || nx >= cw || ny >= ch) continue;
        const nk = ny * cw + nx;
        if (visto.has(nk) || !pele(cx + nx, cy + ny)) continue;
        visto.add(nk); fila.push([nx, ny]);
      }
    }
    if (n >= MENOR_MANCHA) lista.push({ x: sx / n, y: sy / n, n, da_lista, x0, x1, y0, y1 });
  }
  return lista;
}

// Agachado, a mancha de pele que e o rosto (ver ROSTO_ATE).
function e_rosto(m) {
  return m.y < ROSTO_ATE || (m.y <= ROSTO_GRANDE_ATE && m.n >= ROSTO_GRANDE);
}

// As maos da celula. Agachado, so os tres tons da lista, sem o rosto (ver
// ROSTO_ATE). Em pe e andando entram os outros tons de pele: a mancha que tem
// tom da lista vale; a que nao tem so vale se for grande, estiver abaixo do
// pescoco e longe da pele que nao e mao (`fixas`: o que a rotacao parada da
// mesma direcao tem de pele sem tom da lista - o pescoco na gola). Tornozelo
// nao e mao.
function maosDaCelula(cx, cy, pescoco, agachado, fixas) {
  let lista;
  if (agachado) {
    // O rosto inteiro, com todos os tons: o que esta dentro dele e rosto, mesmo
    // que os tres tons da lista o deixem em pedacos (o queixo virava "mao").
    const rostos = manchas(cx, cy, 0, e_pele).filter(e_rosto);
    lista = manchas(cx, cy, pescoco, (x, y) => PELE.includes(cor(x, y)))
      .filter((m) => !e_rosto(m) && !rostos.some((r) => m.x >= r.x0 - 1 && m.x <= r.x1 + 1 && m.y >= r.y0 - 1 && m.y <= r.y1 + 1));
  } else {
    lista = manchas(cx, cy, pescoco, e_pele).filter((m) => {
      if (m.y > CANELA) return false;
      if (m.da_lista > 0) return true;
      if (m.n < MAO_SEM_TOM_DA_LISTA || m.y < pescoco + GOLA) return false;
      return !fixas.some((f) => Math.abs(f.x - m.x) <= PERTO_DA_GOLA && Math.abs(f.y - m.y) <= PERTO_DA_GOLA);
    });
  }
  return lista.map((m) => [Math.round(m.x * 10) / 10, Math.round(m.y * 10) / 10]).sort((p, q) => p[0] - q[0]);
}

// O rosto da rotacao sul: a pele mais baixa acima do meio da celula.
let fimDoRosto = 0;
for (let y = 0; y < ch / 2; y++) for (let x = 0; x < cw; x++) if (PELE.includes(cor(x, y))) fimDoRosto = y;
const pescoco = fimDoRosto + 4;

const saida = { celula: [cw, ch], pescoco, maos: {} };
const fixas = {};
for (const linha of layout.rows) {
  const y0 = linha.row * ch;
  if (linha.type === 'rotations') {
    linha.directions.forEach((d, i) => {
      // A pele parada que nao e mao desta direcao: a que nao tem tom da lista.
      fixas[nomes[d]] = manchas(i * cw, y0, pescoco, e_pele).filter((m) => m.da_lista === 0);
      saida.maos['parado_' + nomes[d]] = [maosDaCelula(i * cw, y0, pescoco, false, fixas[nomes[d]])];
    });
    continue;
  }
  const acao = linha.animation.replace(/-v\d+$/, '');
  const quadros = [];
  for (let i = 0; i < linha.frame_count; i++) quadros.push(maosDaCelula(i * cw, y0, pescoco, acao.startsWith('agachado'), fixas[nomes[linha.direction]] || []));
  saida.maos[acao + '_' + nomes[linha.direction]] = quadros;
}
const destino = path.join(path.dirname(json), 'maos.json');
fs.writeFileSync(destino, JSON.stringify(saida, null, '\t').replace(/\n/g, '\r\n') + '\r\n');
for (const [nome, q] of Object.entries(saida.maos)) console.log(nome.padEnd(18), q.map((m) => m.length).join(' '), JSON.stringify(q[0]));
console.log('pescoco', pescoco, '->', destino);
