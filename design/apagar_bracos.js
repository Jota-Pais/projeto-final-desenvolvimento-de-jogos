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
// Grava, ao lado da folha:
//   bracos.png   a mascara, do tamanho da folha, preta: vermelho = o braco
//                da esquerda da tela, verde = o da direita;
//   bracos.json  por animacao e quadro, [tem o da esquerda, tem o da direita].
//
// Uso: node design/apagar_bracos.js rua/arte/jogador/Jogador_rua-Idle.json [conferencia.png]
// Com o segundo argumento, grava tambem as linhas de sul e norte com o que
// sera apagado pintado de rosa, para olhar.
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
        if (!por_linha[y]) { para_fora(fim.dentro, y); continue; }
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

gravarPng(path.join(pasta, 'bracos.png'), img.w, img.h, mascara);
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
