// Acha, em cada quadro de frente e de costas da folha do jogador, os pixels de
// cada braco caido, e grava a mascara que o jogo usa para apaga-los
// (01/12/2026, Joao, jogando: "a animacao do personagem jogando pedra e
// garrafa ta deixando ele com 3 bracos").
//
// O boneco do PixelLab tem os dois bracos desenhados caidos do lado do corpo.
// Quando o codigo ergue um braco (rua/bracos.gd: o arremesso, a arma), o do
// desenho continuava la: cobrir a mao com um remendo nao basta, porque de
// frente e de costas o braco inteiro fica fora do tronco, e sobravam tres.
// Pintar por cima nao apaga silhueta; o que apaga e tirar os pixels, e para
// isso o jogo precisa saber quais sao.
//
// So de frente e de costas (sul e norte): ai o braco e uma coluna limpa, com
// o contorno do tronco de um lado e o vazio do outro. De lado e na diagonal o
// braco fica por cima do tronco e apagar abriria um buraco; la o codigo joga
// com o braco de tras, desenhado atras do corpo, e nao mexe no desenho.
//
// Como acha: desce linha a linha a partir do ombro. Numa linha ha braco solto
// quando, vindo de fora, vem o contorno, um trecho estreito de tecido (ou de
// pele, na mao), o contorno que separa o braco do tronco e tronco depois
// dele. O braco e o primeiro trecho de linhas seguidas assim, sem salto de
// uma para a outra; acaba na mao, quando ela aparece. O contorno do tronco
// fica; o resto da linha, para fora, sai. Sem depender da mao: andando de
// costas ela some na frente do corpo e a manga continua la.
//
// **As maos, em todos os quadros (02/12/2026).** O Joao, jogando: "mirar
// tambem ta deixando ele com 3 bracos". De lado e na diagonal o braco do
// desenho fica por cima do tronco, da cor do casaco: o que o denuncia como
// braco e a mao pendurada. Para cada mao da tabela (maos.json) este roteiro
// acha a mancha de pele e o contorno dela e decide, pixel a pixel, o que fica
// no lugar quando o codigo leva a mao para a arma:
//   - a linha do punho (o contorno entre a manga e a mao) vira a barra do
//     casaco, escura, da largura da mao;
//   - acima dela, a cor do casaco logo acima; abaixo, a cor do que esta logo
//     embaixo da mao (a perna), coluna a coluna;
//   - a coluna que nao tem nada embaixo (a mao fora da silhueta) some;
//   - o que passa a ser beira do boneco ganha contorno.
// O jogo escolhe quais maos cobrir pela posicao delas (rua/bracos.gd).
//
// Grava, ao lado da folha:
//   bracos.png    a mascara, do tamanho da folha, preta: vermelho = o braco
//                 da esquerda da tela, verde = o da direita; azul = a mao
//                 (255 pinta com a cor de remendos.png, 128 some);
//   remendos.png  as cores que entram no lugar das maos;
//   bracos.json   por animacao e quadro, [tem o da esquerda, tem o da direita].
//
// Uso: node design/apagar_bracos.js rua/arte/jogador/Jogador_rua-Idle.json [conferencia.png [maos.png]]
// Com o segundo argumento, grava tambem as linhas de sul e norte com o que
// sera apagado pintado de rosa, para olhar; com o terceiro, a folha inteira
// com todas as maos cobertas.
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const PELE = ['e6b9a1', 'd09781', 'b27560'];
// A manga: no maximo esta largura e pelo menos estas linhas; e o braco inteiro
// nao passa desta altura.
const LARGURA_DA_MANGA = 8;
const LINHAS_DA_MANGA = 8;
const ALTURA_DO_BRACO = 32;
// Quantas linhas de contorno pode haver entre a manga e a mao (o punho), e
// quanto de cada linha da mao sai para fora.
const PUNHO = 6;
const PARA_FORA = 10;
// Quantos px depois do contorno do tronco nao podem ter pele (ver linha_do_braco).
const DEPOIS_DO_CONTORNO = 10;
// Abaixo de quanta luz um pixel e contorno.
const CONTORNO = 22;
// A mao: ate onde a mancha de pele vai a partir do centro da tabela, e ate
// quantas linhas acima ou abaixo dela se procura o que fica no lugar.
const ALCANCE_DA_MAO = 9;
const PERTO_DA_MAO = 3;
// O pulso separado da palma: pele a ate PEDACO_DA_MAO px da mancha da mao, em
// pedaco de ate PULSO px. Maior que isso e outra coisa (o pescoco na gola).
const PEDACO_DA_MAO = 2;
const PULSO = 5;
// O rosto, que agachado desce para perto das maos (os mesmos numeros do
// design/achar_as_maos.js): a mancha de pele acima de ROSTO_ATE, ou a grande
// ate ROSTO_GRANDE_ATE. Nunca e coberto, nem serve de mao.
const ROSTO_ATE = 63;
const ROSTO_GRANDE_ATE = 67;
const ROSTO_GRANDE = 28;
// Em pe, acima desta linha (px da celula) a pele e pescoco, nao mao.
const GOLA_ATE = 60;
// Ate quantos pixels um pedaco solto do boneco, perto da mao, e resto de mao.
// Maior que isso e corpo: andando, a mao passa na frente da perna e a corta.
const RESTO_DE_MAO = 14;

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
const layout = JSON.parse(fs.readFileSync(json, 'utf8')).spritesheet;
const pasta = path.dirname(json);
const img = lerPng(path.join(pasta, layout.path));
const cw = layout.cell_size.width, ch = layout.cell_size.height;
const nomes = { south: 'sul', north: 'norte' };
// Opaca e preta onde nao ha braco: assim o que o Godot faz com a cor dos
// pixels transparentes ao importar nao muda nada.
const mascara = Buffer.alloc(img.w * img.h * 4);
for (let i = 3; i < mascara.length; i += 4) mascara[i] = 255;

// O pixel (x, y) da celula que comeca em (cx, cy): '' vazio, 'p' pele,
// '#' contorno, 't' o resto (tecido).
function que(cx, cy, x, y) {
  if (x < 0 || y < 0 || x >= cw || y >= ch) return '';
  const i = ((cy + y) * img.w + cx + x) * 4;
  if (img.rgba[i + 3] < 128) return '';
  const r = img.rgba[i], g = img.rgba[i + 1], b = img.rgba[i + 2];
  if (PELE.includes([r, g, b].map((c) => c.toString(16).padStart(2, '0')).join(''))) return 'p';
  return 0.3 * r + 0.59 * g + 0.11 * b < CONTORNO ? '#' : 't';
}

// O braco na linha `y`, do lado `lado` da tela (-1 esquerda, 1 direita): o
// contorno de fora (ate 3 px), um trecho estreito de tecido ou de pele, o
// contorno que o separa do tronco, e tronco depois dele (tronco, e nao rosto:
// a borda do capuz ao lado do rosto tem o mesmo desenho). Devolve onde comeca
// por fora e onde acaba por dentro, ou null se a linha nao tem braco solto.
function linha_do_braco(cx, cy, y, lado) {
  let x = lado < 0 ? 0 : cw - 1;
  while (x >= 0 && x < cw && que(cx, cy, x, y) === '') x -= lado;
  if (x < 0 || x >= cw) return null;
  const fora = x;
  let n = 0;
  while (que(cx, cy, x, y) === '#' && n < 3) { x -= lado; n++; }
  let largura = 0, pele = false;
  while (que(cx, cy, x, y) === 't' || que(cx, cy, x, y) === 'p') { pele = pele || que(cx, cy, x, y) === 'p'; x -= lado; largura++; }
  if (largura === 0 || largura > LARGURA_DA_MANGA || que(cx, cy, x, y) !== '#') return null;
  let s = x, k = 0;
  while (que(cx, cy, s, y) === '#' && k < 4) { s -= lado; k++; }
  if (que(cx, cy, s, y) === '') return null;
  // Pele logo depois do contorno e o rosto: isto e a borda do capuz, nao um braco.
  for (let k = 0; k < DEPOIS_DO_CONTORNO; k++) if (que(cx, cy, s - lado * k, y) === 'p') return null;
  return { fora, dentro: x + lado, pele };
}

// O braco do lado `lado`: o primeiro trecho de linhas seguidas, de cima para
// baixo, em que ha braco solto e ele nao da salto de uma linha para a outra.
// Acaba na mao, se ha mao. Devolve os pixels a apagar, ou null.
function braco(cx, cy, lado) {
  let trecho = [];
  const fecha = () => trecho.length >= LINHAS_DA_MANGA;
  for (let y = 0; y < ch; y++) {
    const l = linha_do_braco(cx, cy, y, lado);
    const antes = trecho.length ? trecho[trecho.length - 1] : null;
    const segue = l && antes && Math.abs(l.dentro - antes.dentro) <= 1 && Math.abs(l.fora - antes.fora) <= 2;
    if (l && (!antes || segue) && trecho.length < ALTURA_DO_BRACO) { trecho.push({ y, ...l }); continue; }
    if (fecha()) break;
    trecho = l ? [{ y, ...l }] : [];
  }
  if (!fecha()) return null;
  // Com mao, o braco acaba na ultima linha dela, e nas linhas da mao sai tudo
  // ate a borda de dentro mais funda (a mao tem contorno no meio).
  const com_pele = trecho.filter((l) => l.pele);
  if (com_pele.length) {
    const ultima = com_pele[com_pele.length - 1].y;
    trecho = trecho.filter((l) => l.y <= ultima);
    const funda = com_pele.reduce((m, l) => (lado < 0 ? Math.max(m, l.dentro) : Math.min(m, l.dentro)), com_pele[0].dentro);
    for (const l of trecho) if (l.y >= com_pele[0].y - 1) l.dentro = funda;
  }
  const sai = [];
  const marcado = new Set();
  const marcar = (x, y) => { if (que(cx, cy, x, y) !== '' && !marcado.has(y * cw + x)) { marcado.add(y * cw + x); sai.push([x, y]); } };
  for (const l of trecho) for (let x = l.dentro; (x - l.fora) * lado <= 0; x += lado) marcar(x, l.y);
  // A mao depois do punho: quando a manga acaba numa linha de contorno (o
  // punho) e a mao vem logo abaixo, saem o punho e a mao - em cada linha, da
  // pele mais perto do tronco para fora.
  if (!com_pele.length) {
    const fim = trecho[trecho.length - 1];
    const para_fora = (dentro, y) => { for (let k = 0; k <= PARA_FORA; k++) marcar(dentro + lado * k, y); };
    // Toda a pele logo abaixo da manga, na largura dela, e o resto das manchas
    // em que ela esta (a mao tem contorno no meio e as vezes vem em pedacos).
    const visto = new Set();
    const fila = [];
    for (let y = fim.y + 1; y <= fim.y + PUNHO + 1; y++)
      for (let x = fim.dentro - lado * 2; (x - (fim.fora + lado * 2)) * lado <= 0; x += lado)
        if (que(cx, cy, x, y) === 'p') { visto.add(y * cw + x); fila.push([x, y]); }
    if (fila.length) {
      const por_linha = {};
      while (fila.length) {
        const [px, py] = fila.pop();
        (por_linha[py] = por_linha[py] || []).push(px);
        for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
          const nx = px + dx, ny = py + dy;
          if (visto.has(ny * cw + nx) || que(cx, cy, nx, ny) !== 'p') continue;
          visto.add(ny * cw + nx); fila.push([nx, ny]);
        }
      }
      const ultima = Math.max(...Object.keys(por_linha).map(Number));
      for (let y = fim.y + 1; y <= ultima; y++) {
        if (!por_linha[y]) {
          // O punho: com o tom que estiver colado nele do lado do tronco.
          let d = fim.dentro;
          while (que(cx, cy, d - lado, y) === 't' && Math.abs(d - lado - fim.dentro) <= 2) d -= lado;
          para_fora(d, y);
          continue;
        }
        let dentro = lado < 0 ? Math.max(...por_linha[y]) : Math.min(...por_linha[y]);
        // O tom escuro da pele, colado na mao, sai com ela.
        while (que(cx, cy, dentro - lado, y) === 't' && Math.abs(dentro - lado - fim.dentro) <= 2) dentro -= lado;
        para_fora(dentro, y);
      }
      trecho.push({ y: ultima, fora: fim.fora + lado * 2, dentro: fim.dentro - lado * 2 });
    }
  }
  // A tampa do ombro: o contorno em cima da primeira linha, se em cima dele
  // ja e vazio. E o que sobra embaixo da ultima: o que estava pendurado no
  // que saiu e nao tem nada por baixo.
  const topo = trecho[0];
  for (const passo of [1, 2]) for (let x = topo.dentro; (x - topo.fora) * lado <= 0; x += lado) {
    const y = topo.y - passo;
    if (marcado.has((y + 1) * cw + x) && que(cx, cy, x, y) === '#' && que(cx, cy, x, y - 1) === '') marcar(x, y);
  }
  const pe = trecho[trecho.length - 1];
  for (const passo of [1, 2, 3]) for (let k = 0; k <= PARA_FORA + 2; k++) {
    const x = pe.dentro + lado * k, y = pe.y + passo;
    const embaixo = que(cx, cy, x, y + 1) === '' || marcado.has((y + 1) * cw + x);
    if (marcado.has((y - 1) * cw + x) && embaixo && que(cx, cy, x, y + 1) === '') marcar(x, y);
  }
  return sai;
}

const tem = {};
const conferir = [];
function quadro(nome, indice, cx, cy) {
  const achados = [false, false];
  [[-1, 0], [1, 1]].forEach(([lado, canal]) => {
    const sai = braco(cx, cy, lado);
    if (sai === null) return;
    achados[canal] = true;
    for (const [x, y] of sai) {
      const i = ((cy + y) * img.w + cx + x) * 4;
      mascara[i + canal] = 255;
    }
  });
  (tem[nome] = tem[nome] || [])[indice] = achados;
}

for (const linha of layout.rows) {
  const y0 = linha.row * ch;
  if (linha.type === 'rotations') {
    linha.directions.forEach((d, i) => { if (nomes[d]) { quadro('parado_' + nomes[d], 0, i * cw, y0); conferir.push([i * cw, y0, 1]); } });
    continue;
  }
  if (!nomes[linha.direction]) continue;
  const nome = linha.animation.replace(/-v\d+$/, '') + '_' + nomes[linha.direction];
  for (let i = 0; i < linha.frame_count; i++) quadro(nome, i, i * cw, y0);
  conferir.push([0, y0, linha.frame_count]);
}

// ---------------------------------------------------------------- as maos

const TODAS = { south: 'sul', 'south-east': 'sudeste', east: 'leste', 'north-east': 'nordeste', north: 'norte', 'north-west': 'noroeste', west: 'oeste', 'south-west': 'sudoeste' };
const tabela_das_maos = JSON.parse(fs.readFileSync(path.join(pasta, 'maos.json'), 'utf8')).maos;
const remendos = Buffer.alloc(img.w * img.h * 4);
for (let i = 3; i < remendos.length; i += 4) remendos[i] = 255;
const QUATRO = [[1, 0], [-1, 0], [0, 1], [0, -1]];

function rgb(cx, cy, x, y) {
  const i = ((cy + y) * img.w + cx + x) * 4;
  return [img.rgba[i], img.rgba[i + 1], img.rgba[i + 2]];
}

// Pele, contando os tons que a lista PELE nao tem: quente e rosada (o azul e
// pelo menos 42% do vermelho; no couro da mochila fica em uns 34).
function e_pele(cx, cy, x, y) {
  const q = que(cx, cy, x, y);
  if (q === 'p') return true;
  if (q !== 't') return false;
  const [r, g, b] = rgb(cx, cy, x, y);
  return r > g && g > b && r >= 100 && g - b <= 40 && b * 100 >= r * 42;
}

// O marrom escuro da sombra da mao, que e tambem o do couro da mochila: so
// conta como mao colado em pele de verdade.
function e_sombra(cx, cy, x, y) {
  if (que(cx, cy, x, y) !== 't' || e_pele(cx, cy, x, y)) return false;
  const [r, g, b] = rgb(cx, cy, x, y);
  return r > g && g > b && r - b >= 40 && g - b <= 36 && r >= 100;
}

// Os pixels de pele da celula que sao rosto ou pescoco, e nao podem virar mao:
// agachado, a mancha acima de ROSTO_ATE ou grande ate ROSTO_GRANDE_ATE; em pe,
// tudo acima de GOLA_ATE.
function pele_que_nao_e_mao(cx, cy, agachado) {
  const fora = new Set();
  const visto = new Set();
  for (let y = 0; y < ch; y++) for (let x = 0; x < cw; x++) {
    if (visto.has(y * cw + x) || !e_pele(cx, cy, x, y)) continue;
    const pedaco = [[x, y]];
    visto.add(y * cw + x);
    let sy = 0;
    for (let i = 0; i < pedaco.length; i++) {
      const [px, py] = pedaco[i];
      sy += py;
      for (const [dx, dy] of QUATRO) {
        const nx = px + dx, ny = py + dy;
        if (visto.has(ny * cw + nx) || !e_pele(cx, cy, nx, ny)) continue;
        visto.add(ny * cw + nx); pedaco.push([nx, ny]);
      }
    }
    const meio = sy / pedaco.length;
    const rosto = agachado ? (meio < ROSTO_ATE || (meio <= ROSTO_GRANDE_ATE && pedaco.length >= ROSTO_GRANDE)) : false;
    for (const [px, py] of pedaco) if (rosto || (!agachado && py < GOLA_ATE)) fora.add(py * cw + px);
  }
  return fora;
}

// Cobre a mao que a tabela poe em (hx, hy) na celula (cx, cy). `fora` e a
// pele que nao e mao (pele_que_nao_e_mao). Devolve quantos pixels mudaram.
function cobrir(cx, cy, hx, hy, fora) {
  let semente = null, melhor = 99;
  for (let dy = -3; dy <= 3; dy++) for (let dx = -3; dx <= 3; dx++) {
    const x = Math.round(hx) + dx, y = Math.round(hy) + dy;
    if (que(cx, cy, x, y) === 'p' && !fora.has(y * cw + x) && dx * dx + dy * dy < melhor) { melhor = dx * dx + dy * dy; semente = [x, y]; }
  }
  // A mao que so tem tons fora da lista (design/achar_as_maos.js acha): qualquer pele serve.
  if (semente === null) for (let dy = -3; dy <= 3; dy++) for (let dx = -3; dx <= 3; dx++) {
    const x = Math.round(hx) + dx, y = Math.round(hy) + dy;
    if (e_pele(cx, cy, x, y) && !fora.has(y * cw + x) && dx * dx + dy * dy < melhor) { melhor = dx * dx + dy * dy; semente = [x, y]; }
  }
  if (semente === null) return 0;
  const k = (x, y) => y * cw + x;
  // A mancha de pele (H) e o contorno encostado nela (O). A mao vem as vezes
  // em pedacos (o pulso separado da palma por um contorno): entra tambem a
  // pele que esta a ate PEDACO_DA_MAO px da mancha. E a sombra marrom colada
  // na pele, um passo so (o mesmo marrom e a mochila).
  const H = new Map();
  // Enche a partir de `de` e devolve o pedaco; se passar de `ate` pixels,
  // desiste e devolve null (nao e pulso, e outra coisa).
  const encher = (de, ate) => {
    const pedaco = [de];
    const visto = new Set([k(...de)]);
    for (let i = 0; i < pedaco.length; i++) {
      const [px, py] = pedaco[i];
      for (const [dx, dy] of QUATRO) {
        const nx = px + dx, ny = py + dy;
        if (visto.has(k(nx, ny)) || H.has(k(nx, ny)) || fora.has(k(nx, ny))) continue;
        if (Math.abs(nx - hx) > ALCANCE_DA_MAO || Math.abs(ny - hy) > ALCANCE_DA_MAO || !e_pele(cx, cy, nx, ny)) continue;
        visto.add(k(nx, ny)); pedaco.push([nx, ny]);
        if (pedaco.length > ate) return null;
      }
    }
    return pedaco;
  };
  for (const p of encher(semente, Infinity)) H.set(k(...p), p);
  const caixa = [...H.values()].reduce((c, [x, y]) => [Math.min(c[0], x), Math.min(c[1], y), Math.max(c[2], x), Math.max(c[3], y)], [cw, ch, 0, 0]);
  for (let y = caixa[1] - PEDACO_DA_MAO; y <= caixa[3] + PEDACO_DA_MAO; y++)
    for (let x = caixa[0] - PEDACO_DA_MAO; x <= caixa[2] + PEDACO_DA_MAO; x++) {
      if (H.has(k(x, y)) || fora.has(k(x, y)) || !e_pele(cx, cy, x, y)) continue;
      const pulso = encher([x, y], PULSO);
      if (pulso !== null) for (const p of pulso) H.set(k(...p), p);
    }
  for (const [px, py] of [...H.values()]) for (const [dx, dy] of QUATRO)
    if (!H.has(k(px + dx, py + dy)) && e_sombra(cx, cy, px + dx, py + dy)) H.set(k(px + dx, py + dy), [px + dx, py + dy]);
  const O = new Map();
  for (const [px, py] of H.values()) for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) {
    const nx = px + dx, ny = py + dy;
    if (!H.has(k(nx, ny)) && que(cx, cy, nx, ny) === '#') O.set(k(nx, ny), [nx, ny]);
  }
  const na_mao = (x, y) => H.has(k(x, y)) || O.has(k(x, y));
  // O corpo: o que sobra do boneco sem a mao. O pedacinho que fica solto perto
  // dela (um tom do polegar que nao passou por pele, o contorno do lado de
  // fora) e mao tambem - senao sobra pendurado, ou serve de "perna embaixo"
  // para uma coluna que devia sumir.
  const pedaco_de = new Map();
  const tamanho_de = [];
  let n_pedacos = 0;
  for (let y = 0; y < ch; y++) for (let x = 0; x < cw; x++) {
    if (que(cx, cy, x, y) === '' || na_mao(x, y) || pedaco_de.has(k(x, y))) continue;
    const id = n_pedacos++;
    let tamanho = 0;
    const pilha = [[x, y]];
    pedaco_de.set(k(x, y), id);
    while (pilha.length) {
      const [px, py] = pilha.pop();
      tamanho++;
      for (const [dx, dy] of QUATRO) {
        const nx = px + dx, ny = py + dy;
        if (que(cx, cy, nx, ny) === '' || na_mao(nx, ny) || pedaco_de.has(k(nx, ny))) continue;
        pedaco_de.set(k(nx, ny), id); pilha.push([nx, ny]);
      }
    }
    tamanho_de[id] = tamanho;
  }
  for (const [chave, id] of pedaco_de) {
    if (tamanho_de[id] > RESTO_DE_MAO) continue;
    const x = chave % cw, y = (chave - x) / cw;
    if (Math.abs(x - hx) > ALCANCE_DA_MAO + 2 || Math.abs(y - hy) > ALCANCE_DA_MAO + 2) continue;
    (que(cx, cy, x, y) === '#' ? O : H).set(chave, [x, y]);
  }
  const do_corpo = (x, y) => pedaco_de.has(k(x, y)) && !na_mao(x, y);
  const tecido = (x, y) => do_corpo(x, y) && que(cx, cy, x, y) === 't' && !e_pele(cx, cy, x, y);
  // O resto do boneco que nao e contorno: contorno encostado so em contorno e
  // o da propria mao, colado no da perna, e ficaria pendurado como um gancho.
  const resto = (x, y) => do_corpo(x, y) && que(cx, cy, x, y) !== '#';
  const todos = [...H.values(), ...O.values()];
  // A linha do punho: o contorno com manga em cima e mao embaixo.
  const votos = {};
  for (const [x, y] of O.values()) if (tecido(x, y - 1) && na_mao(x, y + 1)) votos[y] = (votos[y] || 0) + 1;
  let punho = -1;
  for (const [y, n] of Object.entries(votos)) if (punho < 0 || n > votos[punho] || (n === votos[punho] && Number(y) > punho)) punho = Number(y);
  // Por coluna, a cor logo acima e a cor logo abaixo da mao.
  const colunas = {};
  for (const [x, y] of todos) {
    const c = colunas[x] = colunas[x] || { de: y, ate: y };
    c.de = Math.min(c.de, y); c.ate = Math.max(c.ate, y);
  }
  for (const [xs, c] of Object.entries(colunas)) {
    const x = Number(xs);
    for (let d = 1; d <= PERTO_DA_MAO && !c.cima; d++) if (tecido(x, c.de - d)) c.cima = rgb(cx, cy, x, c.de - d);
    for (let d = 1; d <= PERTO_DA_MAO && !c.baixo; d++) if (tecido(x, c.ate + d)) c.baixo = rgb(cx, cy, x, c.ate + d);
  }
  // O que cada pixel vira: uma cor (pintado), 'c' contorno, 'f' fica, ou nada (some).
  const vira = new Map();
  for (const [x, y] of todos) {
    const c = colunas[x];
    if (punho >= 0 && y === punho && c.cima) vira.set(k(x, y), 'c');
    else if (punho >= 0 && y < punho && c.cima) vira.set(k(x, y), c.cima);
    else if (y > punho && c.baixo) vira.set(k(x, y), c.baixo);
  }
  // O contorno que nao entrou e encosta no resto do boneco fica como esta.
  for (const [x, y] of O.values()) if (!vira.has(k(x, y)) && QUATRO.some(([dx, dy]) => resto(x + dx, y + dy))) vira.set(k(x, y), 'f');
  // E o que encosta, de um lado, no que ficou pintado e, do outro, no vazio.
  const vazio = (x, y) => que(cx, cy, x, y) === '' || (na_mao(x, y) && !vira.has(k(x, y)));
  const beira = [];
  for (const [x, y] of O.values()) {
    if (vira.has(k(x, y))) continue;
    const pintado = QUATRO.some(([dx, dy]) => Array.isArray(vira.get(k(x + dx, y + dy))));
    if (pintado && QUATRO.some(([dx, dy]) => que(cx, cy, x + dx, y + dy) === '')) beira.push([x, y]);
  }
  for (const [x, y] of beira) vira.set(k(x, y), 'f');
  // O pintado que ficou na beira vira contorno.
  const na_beira = [];
  for (const [x, y] of todos) if (Array.isArray(vira.get(k(x, y))) && QUATRO.some(([dx, dy]) => vazio(x + dx, y + dy))) na_beira.push([x, y]);
  for (const [x, y] of na_beira) vira.set(k(x, y), 'c');
  // A cor do contorno: a mais comum no contorno desta mao.
  const escuros = {};
  for (const [x, y] of O.values()) { const h = rgb(cx, cy, x, y).join(','); escuros[h] = (escuros[h] || 0) + 1; }
  const escuro = (Object.entries(escuros).sort((a, b) => b[1] - a[1])[0] || ['5,4,3'])[0].split(',').map(Number);
  let mudou = 0;
  for (const [x, y] of todos) {
    const v = vira.get(k(x, y));
    const i = ((cy + y) * img.w + cx + x) * 4;
    if (v === 'f') continue;
    if (v === undefined) { mascara[i + 2] = 128; mudou++; continue; }
    const cor = v === 'c' ? escuro : v;
    const era = rgb(cx, cy, x, y);
    if (cor[0] === era[0] && cor[1] === era[1] && cor[2] === era[2]) continue;
    mascara[i + 2] = 255;
    remendos[i] = cor[0]; remendos[i + 1] = cor[1]; remendos[i + 2] = cor[2];
    mudou++;
  }
  return mudou;
}

let cobertas = 0, sem_semente = 0;
for (const linha of layout.rows) {
  const y0 = linha.row * ch;
  const celulas = [];
  if (linha.type === 'rotations') linha.directions.forEach((d, i) => celulas.push(['parado_' + TODAS[d], 0, i * cw]));
  else for (let i = 0; i < linha.frame_count; i++) celulas.push([linha.animation.replace(/-v\d+$/, '') + '_' + TODAS[linha.direction], i, i * cw]);
  for (const [nome, q, x0] of celulas) {
    const fora = pele_que_nao_e_mao(x0, y0, nome.startsWith('agachado'));
    for (const m of (tabela_das_maos[nome] || [])[q] || []) {
      if (cobrir(x0, y0, m[0], m[1], fora) > 0) cobertas++; else sem_semente++;
    }
  }
}
console.log('maos cobertas:', cobertas, '; sem mancha de pele no lugar:', sem_semente);

gravarPng(path.join(pasta, 'bracos.png'), img.w, img.h, mascara);
gravarPng(path.join(pasta, 'remendos.png'), img.w, img.h, remendos);
fs.writeFileSync(path.join(pasta, 'bracos.json'), JSON.stringify(tem, null, '\t').replace(/\n/g, '\r\n') + '\r\n');
for (const [nome, q] of Object.entries(tem)) console.log(nome.padEnd(24), q.map((p) => (p[0] ? 'E' : '-') + (p[1] ? 'D' : '-')).join(' '));

// A conferencia: cada linha de sul e norte, com o que sai pintado de rosa.
if (process.argv[3]) {
  const larg = 8 * cw, alt = conferir.length * ch;
  const fora = Buffer.alloc(larg * alt * 4);
  conferir.forEach(([x0, y0, quantos], l) => {
    for (let q = 0; q < quantos; q++) for (let y = 0; y < ch; y++) for (let x = 0; x < cw; x++) {
      const de = ((y0 + y) * img.w + x0 + q * cw + x) * 4;
      const para = ((l * ch + y) * larg + q * cw + x) * 4;
      if (mascara[de] || mascara[de + 1]) { fora[para] = 255; fora[para + 1] = mascara[de + 1] ? 200 : 0; fora[para + 2] = 255; fora[para + 3] = 255; }
      else if (img.rgba[de + 3] >= 128) img.rgba.copy(fora, para, de, de + 4);
      else { fora[para] = 90; fora[para + 1] = 95; fora[para + 2] = 88; fora[para + 3] = 255; }
    }
  });
  gravarPng(process.argv[3], larg, alt, fora);
  console.log('conferencia:', process.argv[3], larg + 'x' + alt);
}

// A folha inteira com todas as maos cobertas, sobre cinza, para olhar.
if (process.argv[4]) {
  const fora = Buffer.alloc(img.w * img.h * 4);
  for (let i = 0; i < img.w * img.h; i++) {
    const p = i * 4;
    const some = mascara[p + 2] === 128 || img.rgba[p + 3] < 128;
    const cor = mascara[p + 2] === 255 ? [remendos[p], remendos[p + 1], remendos[p + 2]] : some ? [90, 95, 88] : [img.rgba[p], img.rgba[p + 1], img.rgba[p + 2]];
    fora[p] = cor[0]; fora[p + 1] = cor[1]; fora[p + 2] = cor[2]; fora[p + 3] = 255;
  }
  gravarPng(process.argv[4], img.w, img.h, fora);
  console.log('maos:', process.argv[4]);
}
