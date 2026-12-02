// O boneco do Dr. Anderson Farias na rua, nas oito direcoes (02/12/2026).
//
// O Joao, jogando em 01/12: "o sprite do anderson ta o do antonio ainda,
// arruma isso". O doutor usava a folha do Antonio tingida de azul, a espera de
// uma geracao do PixelLab que foi recusada treze vezes entre 30/11 e 01/12
// ("free generations are temporarily unavailable").
//
// Este script o faz por regra, **a partir das rotacoes do zumbi**
// (rua/arte/zumbi/Zumbi_rua-Idle.png): e o unico boneco do elenco com o corpo
// e a cabeca que o doutor pede - porte medio, cabelo curto e escuro, parado de
// pe nas oito direcoes, no mesmo traco e na mesma escala. O Antonio e gordo e
// cabeludo, o protagonista esta de capuz e mochila; dos dois sobraria pouco.
// O que muda, pixel a pixel, pela cor e pelo lugar do pixel no corpo:
//
//  - **a pele** cinza-esverdeada vira morena (a rampa do retrato dele);
//  - **o rosto**: a ferida da testa some, a boca aberta fecha, os olhos
//    arregalados ganham pupila (ele e o doutor maluco: os olhos ficam grandes);
//  - **a regata suja** vira a jaqueta de couro marrom, e o sangue some. Os
//    bracos nus viram mangas: cada braco e uma mancha de pele abaixo do
//    pescoco, e so as ultimas linhas dela (a mao) continuam pele;
//  - **a gola de pelo creme**: as primeiras linhas da jaqueta em volta do
//    pescoco; de frente, o V da camiseta branca por baixo;
//  - **os pes descalcos** viram botas marrons; a calca escura fica.
//
// Sai a folha no formato do PixelLab so com a linha das rotacoes (ele fica
// parado; rua/doutor.gd troca sozinho quando a folha existe):
//
//   node design/desenhar_doutor_da_rua.js rua/arte/zumbi/Zumbi_rua-Idle.json rua/arte/doutor
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

// As cores da folha do zumbi, pelo que sao.
const PELE = { '989b87': 'a4776b', '919483': '896057' };
const REGATA = { cdc4c0: '4e312e', e9eaea: '68463d', '787776': '382522' };
const SANGUE = ['893420', 'ac554c'];
const CINZAS = ['3c3a44', '49494b', '5c5b5c', '787776'];
const OLHO = ['9c97b9', 'e9eaea'];
const CONTORNO = ['050403', '0a0909', '11100e', '191814'];
const CABELO = ['2d2e2e', '1a191e', '1f1e1d', '1e1d28'];
// A boca de cada direcao em que o rosto aparece: [quanto o meio do rosto
// foge do meio da cabeca (de perfil: 1 se olha para a direita, -1 para a
// esquerda), meia largura do risco (0 de perfil), linhas abaixo dos olhos].
const BOCA = {
  south: [0, 2, 5], 'south-east': [4, 2, 5], 'south-west': [-4, 2, 5],
  east: [1, 0, 5], west: [-1, 0, 5],
};
// As do doutor.
const PELE_SOMBRA = '896057', PELE_FUNDA = '68463d';
const COURO = '4e312e', COURO_SOMBRA = '382522', COURO_BRILHO = '68463d';
const CREME = 'd9cfb6', CREME_MEIO = 'b3a68a', CREME_SOMBRA = '8a7d63';
const CAMISETA = 'c4c0c4';
const BRANCO_DO_OLHO = 'd0ced7', PUPILA = '2d1c1a';
const BOTA = { '989b87': '68463d', '919483': '4e312e' };

// Quantas linhas de baixo de um braco sao a mao, a altura da gola, a meia
// largura dela a partir do meio da cabeca, e a altura do V da camiseta.
const MAO = 6;
const GOLA = 4;
const MEIA_GOLA = 9;
const DECOTE = 6;
// Ate quantas linhas abaixo da linha do pescoco o queixo pode descer.
const QUEIXO = 8;
// As direcoes em que se ve o peito, e para que lado o V da camiseta puxa.
const DE_FRENTE = { south: 0, 'south-east': 2, 'south-west': -2 };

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
const destino = process.argv[3] || 'rua/arte/doutor';
const layout = JSON.parse(fs.readFileSync(json, 'utf8')).spritesheet;
const img = lerPng(path.join(path.dirname(json), layout.path));
const cw = layout.cell_size.width, ch = layout.cell_size.height;
const rotacoes = layout.rows.find((l) => l.type === 'rotations');
const saida = Buffer.alloc(cw * rotacoes.directions.length * ch * 4);
const largura = cw * rotacoes.directions.length;

rotacoes.directions.forEach((direcao, coluna) => {
  const cx = coluna * cw, cy = rotacoes.row * ch;
  // A celula como grade de cores ('' = vazio).
  const g = [];
  for (let y = 0; y < ch; y++) {
    g.push([]);
    for (let x = 0; x < cw; x++) {
      const i = ((cy + y) * img.w + cx + x) * 4;
      g[y].push(img.rgba[i + 3] < 128 ? '' : [0, 1, 2].map((c) => img.rgba[i + c].toString(16).padStart(2, '0')).join(''));
    }
  }
  const conta = (y, cor) => g[y].filter((c) => c === cor).length;
  let topo = 0, pe = ch - 1;
  while (g[topo].every((c) => c === '')) topo++;
  while (g[pe].every((c) => c === '')) pe--;
  // O pescoco: duas linhas acima da primeira com regata.
  let pescoco = topo;
  while (pescoco < pe && conta(pescoco, 'cdc4c0') < 2) pescoco++;
  pescoco -= 2;
  // A cintura: o fim do bloco seguido de linhas com regata (de lado a calca e
  // estreita e de outra cor, e contar calca erra; e ha um pixel da cor da
  // regata no pe, entao nao serve a ultima linha com ela).
  let cintura = pescoco + 2;
  for (let y = pescoco + 2, vazias = 0; y < pe && vazias < 4; y++) {
    if (conta(y, 'cdc4c0') >= 2) { cintura = y + 1; vazias = 0; } else vazias++;
  }
  // O meio da cabeca.
  let x0 = cw, x1 = 0;
  for (let y = topo; y < pescoco; y++) for (let x = 0; x < cw; x++) if (g[y][x] !== '') { x0 = Math.min(x0, x); x1 = Math.max(x1, x); }
  const meio = Math.round((x0 + x1) / 2);
  const nova = g.map((l) => l.slice());
  // Onde a cabeca acaba em cada coluna. De frente e a linha do pescoco; de
  // lado e na diagonal o queixo desce alem dela, na frente do ombro: a
  // cabeca vai ate o fim da pele ligada a do rosto (ate QUEIXO linhas abaixo).
  const fim_da_cabeca = new Array(cw).fill(pescoco);
  {
    const vistos = new Set();
    const fila = [];
    for (let y = topo; y < pescoco; y++) for (let x = 0; x < cw; x++) if (PELE[g[y][x]]) { vistos.add(y * cw + x); fila.push([x, y]); }
    while (fila.length) {
      const [px, py] = fila.pop();
      if (py >= pescoco) fim_da_cabeca[px] = Math.max(fim_da_cabeca[px], py + 1);
      // Os oito vizinhos, e mais dois e tres pixels reto para baixo: a boca
      // aberta do zumbi separa o queixo do resto do rosto.
      const vizinhos = [[0, 2], [0, 3]];
      for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) vizinhos.push([dx, dy]);
      for (const [dx, dy] of vizinhos) {
        const nx = px + dx, ny = py + dy;
        if (ny < topo || ny >= pescoco + QUEIXO || nx < 0 || nx >= cw || vistos.has(ny * cw + nx) || !PELE[g[ny][nx]]) continue;
        vistos.add(ny * cw + nx); fila.push([nx, ny]);
      }
    }
  }

  // --- a cabeca ---
  const e_contorno = (c) => CONTORNO.includes(c);
  const e_escuro = (c) => CONTORNO.includes(c) || CABELO.includes(c);
  const na_cabeca = (x, y) => y >= topo && x >= 0 && x < cw && y < fim_da_cabeca[x];
  // 1. A pele; e o que nao e cabelo nem contorno (o cinza das olheiras, o
  // sangue da ferida e da boca, um pixel perdido da cor da regata) vira pele.
  for (let y = topo; y < pescoco + QUEIXO; y++) for (let x = 0; x < cw; x++) {
    const c = g[y][x];
    if (!na_cabeca(x, y) || c === '' || e_escuro(c) || OLHO.includes(c)) continue;
    nova[y][x] = PELE[c] || (CINZAS.includes(c) ? PELE_SOMBRA : PELE['989b87']);
  }
  // 2. Os olhos. O do zumbi e arregalado; o do doutor e so a linha do meio de
  // cada mancha: branco com a pupila no centro. O que esta acima vira
  // palpebra (sombra da pele) e o que esta abaixo, pele.
  const visto = new Set();
  const linhas_dos_olhos = [];
  for (let y = topo; y < pescoco + QUEIXO; y++) for (let x = 0; x < cw; x++) {
    if (!na_cabeca(x, y) || !OLHO.includes(g[y][x]) || visto.has(y * cw + x)) continue;
    const fila = [[x, y]]; visto.add(y * cw + x);
    const olho = [];
    while (fila.length) {
      const [px, py] = fila.pop();
      olho.push([px, py]);
      for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
        const nx = px + dx, ny = py + dy;
        if (!na_cabeca(nx, ny) || visto.has(ny * cw + nx) || !OLHO.includes(g[ny][nx])) continue;
        visto.add(ny * cw + nx); fila.push([nx, ny]);
      }
    }
    const oy0 = Math.min(...olho.map((p) => p[1])), oy1 = Math.max(...olho.map((p) => p[1]));
    // Mancha pequena demais, ou na parte de baixo da cabeca (os dentes da boca
    // aberta, que tem a cor do branco do olho): nao e olho, e pele.
    if (olho.length < 3 || oy0 > topo + (pescoco - topo) * 0.7) { for (const [px, py] of olho) nova[py][px] = PELE['989b87']; continue; }
    const linha_do_olho = Math.round((oy0 + oy1) / 2);
    linhas_dos_olhos.push(linha_do_olho);
    const da_linha = olho.filter((p) => p[1] === linha_do_olho).sort((p, q) => p[0] - q[0]);
    for (const [px, py] of olho) nova[py][px] = py < linha_do_olho ? PELE_SOMBRA : py > linha_do_olho ? PELE['989b87'] : BRANCO_DO_OLHO;
    const centro = da_linha[da_linha.length >> 1];
    nova[centro[1]][centro[0]] = PUPILA;
    if (da_linha.length >= 4) { const outro = da_linha[(da_linha.length >> 1) - 1]; nova[outro[1]][outro[0]] = PUPILA; }
  }
  linhas_dos_olhos.sort((p, q) => p - q);
  const linha_dos_olhos = linhas_dos_olhos.length ? linhas_dos_olhos[linhas_dos_olhos.length >> 1] : -1;
  // 3. Os tracos escuros soltos do rosto. O cabelo e o contorno da cabeca sao
  // uma mancha escura so, a que comeca no alto. As outras sao do rosto do
  // zumbi: acima da linha dos olhos ficam (sobrancelha, palpebra); na linha
  // dos olhos e logo abaixo viram sombra (a olheira, fraca); mais abaixo
  // somem (as marcas da bochecha e a boca aberta).
  const marcado = new Set();
  const mancha_escura = (sx, sy) => {
    const fila = [[sx, sy]]; marcado.add(sy * cw + sx);
    const lista = [];
    while (fila.length) {
      const [px, py] = fila.pop();
      lista.push([px, py]);
      for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
        const nx = px + dx, ny = py + dy;
        if (!na_cabeca(nx, ny) || marcado.has(ny * cw + nx) || !e_escuro(g[ny][nx])) continue;
        marcado.add(ny * cw + nx); fila.push([nx, ny]);
      }
    }
    return lista;
  };
  let primeira = true;
  for (let y = topo; y < pescoco + QUEIXO; y++) for (let x = 0; x < cw; x++) {
    if (!na_cabeca(x, y) || !e_escuro(g[y][x]) || marcado.has(y * cw + x)) continue;
    const lista = mancha_escura(x, y);
    if (primeira) { primeira = false; continue; }
    if (linha_dos_olhos < 0) continue;
    for (const [px, py] of lista) {
      if (py < linha_dos_olhos) continue;
      nova[py][px] = py <= linha_dos_olhos + 1 ? PELE_SOMBRA : PELE['989b87'];
    }
  }
  // 3b. O que sobra da boca aberta e das marcas do rosto no contorno
  // principal: risco de contorno, abaixo dos olhos, com pele dos dois lados
  // (ou em cima e embaixo) e uma marca no meio do rosto, e some. A linha do
  // queixo (pele em cima, gola embaixo) e a beira da cabeca ficam.
  if (linha_dos_olhos >= 0) {
    const e_pele_nova = (x, y) => nova[y] !== undefined && [PELE['989b87'], PELE['919483'], PELE_FUNDA].includes(nova[y][x]);
    const perto = (x, y, dx, dy) => e_pele_nova(x + dx, y + dy) || e_pele_nova(x + 2 * dx, y + 2 * dy);
    for (let volta = 0; volta < 2; volta++) for (let y = linha_dos_olhos + 2; y < pescoco + QUEIXO; y++) for (let x = 0; x < cw; x++) {
      if (!na_cabeca(x, y) || !e_contorno(nova[y][x])) continue;
      if ((perto(x, y, -1, 0) && perto(x, y, 1, 0)) || (perto(x, y, 0, -1) && perto(x, y, 0, 1))) nova[y][x] = PELE['919483'];
    }
  }
  // 4. A boca fechada: um risco curto, CINCO linhas abaixo dos olhos. De
  // frente, no meio do rosto; de perfil, na beira da frente dele.
  if (linha_dos_olhos >= 0 && direcao in BOCA) {
    const y = linha_dos_olhos + BOCA[direcao][2];
    const e_pele = (c) => c === PELE['989b87'] || c === PELE['919483'];
    if (BOCA[direcao][1] > 0) {
      const centro = meio + BOCA[direcao][0];
      for (let x = centro - BOCA[direcao][1]; x < centro + BOCA[direcao][1]; x++) if (y < pescoco + 2 && e_pele(nova[y][x])) nova[y][x] = PELE_FUNDA;
    } else {
      // De perfil: os dois primeiros pixels de pele a partir da frente do rosto.
      const passo = BOCA[direcao][0];
      let x = passo > 0 ? cw - 1 : 0;
      while (x >= 0 && x < cw && !e_pele(nova[y][x])) x -= passo;
      for (let k = 0; k < 2; k++) if (x - passo * k >= 0 && e_pele(nova[y][x - passo * k])) nova[y][x - passo * k] = PELE_FUNDA;
    }
  }

  // --- o corpo ---
  for (let y = pescoco; y <= pe; y++) for (let x = 0; x < cw; x++) {
    const c = g[y][x];
    if (na_cabeca(x, y)) continue;
    if (REGATA[c]) nova[y][x] = REGATA[c];
    // O sangue na roupa some no couro; o que escorre do queixo, junto do
    // pescoco, e pele.
    else if (SANGUE.includes(c)) nova[y][x] = y < pescoco + 6 && Math.abs(x - meio) <= 8 ? PELE_SOMBRA : COURO;
    else if (CINZAS.includes(c) && y < cintura) nova[y][x] = COURO_SOMBRA;
  }
  // As manchas de pele abaixo do pescoco: pes (viram botas), bracos (viram
  // mangas, menos a mao) e o que sobra do pescoco e do peito (pele).
  const vistas = new Set();
  for (let y = pescoco; y <= pe; y++) for (let x = 0; x < cw; x++) {
    if (na_cabeca(x, y) || !PELE[g[y][x]] || vistas.has(y * cw + x)) continue;
    const fila = [[x, y]]; vistas.add(y * cw + x);
    const mancha = [];
    while (fila.length) {
      const [px, py] = fila.pop();
      mancha.push([px, py]);
      for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
        const nx = px + dx, ny = py + dy;
        if (ny < pescoco || ny > pe || nx < 0 || nx >= cw || na_cabeca(nx, ny) || vistas.has(ny * cw + nx) || !PELE[g[ny][nx]]) continue;
        vistas.add(ny * cw + nx); fila.push([nx, ny]);
      }
    }
    const y_de_cima = Math.min(...mancha.map((p) => p[1])), y_de_baixo = Math.max(...mancha.map((p) => p[1]));
    const e_pe = y_de_baixo >= pe - 4;
    const e_braco = !e_pe && y_de_baixo - y_de_cima >= MAO + 3;
    for (const [px, py] of mancha) {
      const c = g[py][px];
      if (e_pe) nova[py][px] = BOTA[c];
      else if (e_braco && py <= y_de_baixo - MAO) nova[py][px] = py === y_de_baixo - MAO ? COURO_SOMBRA : (c === '989b87' ? COURO : COURO_SOMBRA);
      else nova[py][px] = PELE[c];
    }
  }
  // A gola de pelo: as primeiras linhas da jaqueta em volta do pescoco.
  const e_couro = (c) => c === COURO || c === COURO_SOMBRA || c === COURO_BRILHO;
  // Onde o couro comeca em cada coluna, medido antes de pintar a gola (senao
  // a gola pintada empurra o comeco para baixo e escorre pelo tronco).
  const topo_do_couro = [];
  for (let x = 0; x < cw; x++) {
    let y = Math.max(pescoco, fim_da_cabeca[x]);
    while (y <= pe && !e_couro(nova[y][x])) y++;
    topo_do_couro.push(y);
  }
  for (let y = pescoco; y < pescoco + QUEIXO + GOLA; y++) for (let x = meio - MEIA_GOLA; x <= meio + MEIA_GOLA; x++) {
    if (na_cabeca(x, y) || !e_couro(nova[y][x])) continue;
    // So conta como gola o couro ate GOLA linhas abaixo do topo da coluna, e
    // so se esse topo esta junto do pescoco.
    const fundo = y - topo_do_couro[x];
    if (fundo < 0 || fundo >= GOLA || topo_do_couro[x] > pescoco + QUEIXO) continue;
    nova[y][x] = fundo === GOLA - 1 ? CREME_SOMBRA : (x + y) % 3 === 0 ? CREME_MEIO : CREME;
  }
  // De frente: o V da camiseta branca, do pescoco para baixo.
  if (direcao in DE_FRENTE) {
    const centro = meio + DE_FRENTE[direcao];
    for (let k = 0; k < DECOTE; k++) {
      const y = Math.max(pescoco, fim_da_cabeca[centro]) + 1 + k;
      const meia = k < 2 ? 2 : k < 4 ? 1 : 0;
      for (let x = centro - meia; x <= centro + meia; x++) {
        const c = nova[y][x];
        if (c === '' || c === '050403' || c === '0a0909') continue;
        nova[y][x] = k === 0 ? PELE_SOMBRA : CAMISETA;
      }
      // As lapelas de pelo dos dois lados do V.
      for (const x of [centro - meia - 1, centro + meia + 1]) if (e_couro(nova[y][x])) nova[y][x] = k % 2 ? CREME_MEIO : CREME;
    }
  }

  for (let y = 0; y < ch; y++) for (let x = 0; x < cw; x++) {
    const hex = nova[y][x];
    if (hex === '') continue;
    const i = (y * largura + cx + x) * 4;
    saida[i] = parseInt(hex.slice(0, 2), 16); saida[i + 1] = parseInt(hex.slice(2, 4), 16); saida[i + 2] = parseInt(hex.slice(4, 6), 16); saida[i + 3] = 255;
  }
  console.log(direcao.padEnd(11), 'topo', topo, 'pescoco', pescoco, 'cintura', cintura, 'pe', pe, 'meio', meio);
});

fs.mkdirSync(destino, { recursive: true });
gravarPng(path.join(destino, 'Doutor_rua-Idle.png'), largura, ch, saida);
const folha = {
  character: {
    name: 'Doutor',
    prompt: 'feito por regra a partir das rotacoes do zumbi (design/desenhar_doutor_da_rua.js): homem de quarenta e tantos, cabelo curto escuro, pele morena, jaqueta de couro marrom com gola de pelo creme sobre camiseta branca, calca cinza escura, botas marrons',
    size: { width: cw, height: ch },
    directions: rotacoes.directions.length,
    view: 'high top-down',
  },
  spritesheet: {
    path: 'Doutor_rua-Idle.png',
    cell_size: { width: cw, height: ch },
    sheet_size: { width: largura, height: ch },
    columns: rotacoes.directions.length,
    pivot: 'cell-center',
    rows: [{ row: 0, type: 'rotations', frame_count: rotacoes.directions.length, directions: rotacoes.directions }],
  },
};
fs.writeFileSync(path.join(destino, 'Doutor_rua-Idle.json'), JSON.stringify(folha, null, 2).replace(/\n/g, '\r\n') + '\r\n');
console.log('boneco do doutor:', path.join(destino, 'Doutor_rua-Idle.png'));
