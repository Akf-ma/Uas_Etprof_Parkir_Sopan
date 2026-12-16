#!/usr/bin/env bun
/**
 * Menghasilkan SVG tiap layar mockup Parkir Sopan supaya bisa diimpor ke Figma.
 * Jalankan: bun tool/figma_mockups.mjs
 * Hasil: mockup_figma/*.svg
 *
 * Warna, ukuran, dan teks diambil dari lib/theme.dart, lib/widgets/*, lib/screens/*.
 */

import fs from 'node:fs';
import path from 'node:path';

const C = {
  bg: '#1B1C2B',
  fg: '#F4F1DE',
  panel: '#2D2F47',
  panelAlt: '#3A3D59',
  accent: '#FFCC33',
  ink: '#1B1C2B',
  bad: '#FF5A4F',
  good: '#52D273',
  black: '#000000',
  muted: '#9A9CB8',
};

const FONT = 'Pixelify Sans';
const W = 390;
const PADL = 16;
const PADR = 19;
const CW = W - PADL - PADR; // 355
const X0 = PADL;
const X1 = W - PADR;
const MIN_H = 844;

/* ------------------------------------------------------------------ */
/* primitives                                                          */
/* ------------------------------------------------------------------ */

const n = (v) => Math.round(v * 100) / 100;

function esc(s) {
  return String(s)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;');
}

function rect(x, y, w, h, fill) {
  return `<rect x="${n(x)}" y="${n(y)}" width="${n(w)}" height="${n(h)}" fill="${fill}"/>`;
}

function twidth(str, size, weight = 500) {
  const per = weight >= 600 ? 0.62 : 0.58;
  return String(str).length * size * per;
}

function text(x, y, str, o = {}) {
  const { size = 16, color = C.fg, weight = 500, ls = 0, anchor = 'start', shadow = 0 } = o;
  const attrs =
    `font-family="${FONT}" font-size="${n(size)}" font-weight="${weight}"` +
    (anchor !== 'start' ? ` text-anchor="${anchor}"` : '') +
    (ls ? ` letter-spacing="${ls}"` : '');
  let out = '';
  if (shadow) {
    out += `<text x="${n(x + shadow)}" y="${n(y + shadow)}" ${attrs} fill="${C.black}">${esc(str)}</text>`;
  }
  out += `<text x="${n(x)}" y="${n(y)}" ${attrs} fill="${color}">${esc(str)}</text>`;
  return out;
}

function wrap(str, maxW, size, weight = 500) {
  const words = String(str).split(' ');
  const lines = [];
  let cur = '';
  for (const word of words) {
    const candidate = cur ? `${cur} ${word}` : word;
    if (!cur || twidth(candidate, size, weight) <= maxW) {
      cur = candidate;
    } else {
      lines.push(cur);
      cur = word;
    }
  }
  if (cur) lines.push(cur);
  return lines;
}

/** Satu paragraf; mengembalikan tinggi blok. */
function paragraph(P, x, y, str, o = {}) {
  const { size = 16, color = C.fg, weight = 500, lh = 1.25, maxW = CW, anchor = 'start' } = o;
  const lines = wrap(str, maxW, size, weight);
  const step = size * lh;
  lines.forEach((line, i) => {
    P.push(text(x, y + size * 0.78 + i * step, line, { size, color, weight, anchor }));
  });
  return lines.length * step;
}

function button(P, x, y, w, h, label, o = {}) {
  const { primary = false, size = 16 } = o;
  const bg = primary ? C.accent : C.panel;
  const fg = primary ? C.ink : C.fg;
  P.push(rect(x, y, w, h, C.black));
  P.push(rect(x + 3, y + 3, w - 6, h - 6, bg));
  P.push(rect(x + 3, y + 3, w - 6, h - 6, 'url(#hl)'));
  P.push(text(x + w / 2, y + h / 2 + size * 0.36, label, { size, weight: 700, color: fg, anchor: 'middle' }));
}

function chip(P, x, y, label, o = {}) {
  const {
    color = C.panel,
    textColor = C.fg,
    size = 13,
    bw = 2,
    padH = 8,
    padV = 4,
  } = o;
  const w = twidth(label, size, 600) + padH * 2 + bw * 2;
  const h = size * 1.1 + padV * 2 + bw * 2;
  P.push(rect(x, y, w, h, C.black));
  P.push(rect(x + bw, y + bw, w - 2 * bw, h - 2 * bw, color));
  P.push(text(x + w / 2, y + h / 2 + size * 0.38, label, { size, weight: 600, color: textColor, anchor: 'middle' }));
  return { w, h };
}

/** Kotak arkade: border hitam tebal + bayangan keras. Mengembalikan area isi. */
function frame(P, x, y, w, h, o = {}) {
  const { fill = C.panel, pad = 12, bw = 3, shadow = 3 } = o;
  if (shadow) P.push(rect(x + shadow, y + shadow, w, h, C.black));
  P.push(rect(x, y, w, h, C.black));
  P.push(rect(x + bw, y + bw, w - 2 * bw, h - 2 * bw, fill));
  P.push(rect(x + bw, y + bw, w - 2 * bw, h - 2 * bw, 'url(#hl)'));
  return { x: x + bw + pad, y: y + bw + pad, w: w - 2 * bw - 2 * pad };
}

function header(P, title, o = {}) {
  const { y = 0, back = true } = o;
  if (back) button(P, X0, y, 46, 42, '◀', { size: 14 });
  P.push(text(back ? X0 + 56 : X0, y + 21 + 23 * 0.36, title, { size: 23, weight: 700, ls: 1, shadow: 3 }));
  return 42;
}

/* ------------------------------------------------------------------ */
/* lapangan parkir (port dari parking_lot_canvas.dart)                 */
/* ------------------------------------------------------------------ */

const SLOT_ROWS = [3, 7, 9];

const NAMES = ['Ucok', 'Butet', 'Regar', 'Lina', 'Budi', 'Sari', 'Togar', 'Ayu', 'Joni', 'Rian', 'Melda', 'Tumpal'];
const BIKE_COLORS = ['#E8483F', '#3F8FE8', '#52B45A', '#B96AD9', '#F08C2E', '#E85D9B', '#2FB8B0', '#E8E4D8'];

// [x, y, vertical]
const BIKE_DATA = {
  0: [
    [3, 10, false],
    [6, 7, true],
    [1, 9, true],
    [4, 3, true],
    [2, 11, true],
    [8, 9, true],
  ],
  1: [
    [3, 10, false],
    [6, 7, true],
    [1, 9, true],
    [4, 3, true],
    [2, 11, true],
    [8, 9, true],
    [5, 4, true],
    [7, 7, false],
    [6, 3, true],
  ],
  2: [
    [2, 10, false],
    [7, 9, true],
    [1, 7, true],
    [4, 3, true],
    [10, 11, true],
    [8, 7, true],
    [5, 4, true],
    [3, 9, false],
    [9, 3, true],
    [6, 9, true],
    [10, 7, true],
    [2, 7, false],
  ],
};

function bikesForDay(day) {
  return BIKE_DATA[day].map(([x, y, vertical], i) => ({
    id: i,
    x,
    y,
    vertical,
    color: BIKE_COLORS[i % BIKE_COLORS.length],
    name: NAMES[i % NAMES.length],
  }));
}

function isLegal(bike) {
  if (!bike.vertical) return false;
  if (!SLOT_ROWS.includes(bike.y)) return false;
  if (bike.x < 1) return false;
  if (bike.y === 3 && (bike.x === 4 || bike.x === 5)) return false;
  return true;
}

function bikeSVG(bike) {
  const px = bike.x * 16;
  const py = bike.y * 16 + (bike.vertical ? 0 : 16);
  const parts = [
    ['rgba(0,0,0,0.4)', 4, 3, 10, 28],
    ['#111111', 6, 1, 4, 7],
    ['#111111', 6, 24, 4, 7],
    ['#888888', 3, 7, 10, 2],
    ['#222222', 2, 6, 2, 4],
    ['#222222', 12, 6, 2, 4],
    [bike.color, 5, 8, 6, 18],
    [bike.color, 4, 12, 8, 10],
    ['rgba(255,255,255,0.4)', 5, 12, 1, 9],
    ['#FFF2A8', 7, 5, 2, 3],
    ['#222222', 6, 15, 4, 8],
    ['#E33333', 7, 26, 2, 2],
  ]
    .map(([fill, x, y, w, h]) => rect(x, y, w, h, fill))
    .join('');
  return `<g transform="translate(${px},${py}) rotate(${bike.vertical ? 0 : -90})">${parts}</g>`;
}

/** Gambar lapangan 160x224 diskalakan ke lebar w. */
function lotSVG(x, y, w, day) {
  const bikes = bikesForDay(day);
  const s = w / 160;
  const o = [];
  const R = (fill, rx, ry, rw, rh) => o.push(rect(rx, ry, rw, rh, fill));

  // aspal
  R('#565A63', 0, 0, 160, 224);
  for (let i = 0; i < 240; i++) {
    R('#4D515A', (i * 53) % 160, (i * 97) % 224, 2, 1);
  }

  // warung + kanopi
  R('#B5543B', 0, 0, 160, 32);
  for (let cx = 0; cx < 160; cx += 8) {
    R('#D96A4A', cx, 0, 4, 10);
    R('#F4E4C1', cx + 4, 0, 4, 10);
  }
  R('#3A2418', 66, 13, 28, 19);
  R('#7A4A2A', 68, 15, 11, 17);
  R('#7A4A2A', 81, 15, 11, 17);
  for (const wx of [8, 32, 108, 132]) {
    R('#2B3A55', wx, 15, 18, 11);
    R('#8FD0E8', wx + 2, 17, 6, 7);
    R('#8FD0E8', wx + 10, 17, 6, 7);
  }

  // trotoar
  R('#C7BBA4', 0, 32, 160, 16);
  for (let tx = 0; tx < 160; tx += 16) R('#A99D86', tx, 32, 1, 16);
  R('#8A7F6B', 0, 47, 160, 1);

  // garis kotak parkir
  for (const sy of SLOT_ROWS) {
    for (let sx = 1; sx < 10; sx++) {
      if (sy === 3 && (sx === 4 || sx === 5)) continue;
      R('#E9E6D8', sx * 16, sy * 16, 1, 32);
      R('#E9E6D8', sx * 16 + 15, sy * 16, 1, 32);
      R('#E9E6D8', sx * 16, sy === 9 ? sy * 16 + 31 : sy * 16, 16, 1);
    }
  }

  // area bergaris kuning di depan pintu
  R('#8D4A38', 64, 48, 32, 32);
  for (let i = 0; i < 32; i += 8) {
    R(C.accent, 64 + i, 48 + i, 8, 2);
    R(C.accent, 88 - i, 48 + i, 8, 2);
  }

  // marka jalur
  for (let mx = 20; mx < 160; mx += 24) {
    R(C.accent, mx, 95, 10, 2);
    R(C.accent, mx, 191, 10, 2);
  }

  // parit + tanaman
  R('#2C6B68', 0, 213, 160, 11);
  for (let gx = 4; gx < 160; gx += 14) R('#4A9B92', gx, 217, 6, 2);
  R('#565A63', 0, 208, 20, 16);

  // motor
  for (const bike of bikes) o.push(bikeSVG(bike));

  // tanda seru di motor yang belum rapi
  for (const bike of bikes) {
    if (isLegal(bike)) continue;
    const bw = bike.vertical ? 16 : 32;
    const bx = bike.x * 16 + bw / 2 - 4;
    const by = bike.y * 16 - 6;
    R(C.black, bx - 1, by - 1, 10, 12);
    R(C.bad, bx, by, 8, 10);
    R('#FFFFFF', bx + 3, by + 2, 2, 4);
    R('#FFFFFF', bx + 3, by + 7, 2, 2);
  }

  // satu pejalan kaki di trotoar
  R('#3B2A20', 80, 35, 4, 2);
  R('#E8B48A', 80, 37, 4, 3);
  R('#3F8FE8', 79, 40, 6, 5);
  R('#222A44', 80, 45, 2, 2);
  R('#222A44', 82, 45, 2, 3);

  return `<g transform="translate(${n(x)},${n(y)}) scale(${n(s)})"><g clip-path="url(#lotclip)" shape-rendering="crispEdges">${o.join('')}</g></g>`;
}

/* ------------------------------------------------------------------ */
/* layar 1: menu                                                       */
/* ------------------------------------------------------------------ */

function buildMenu() {
  const P = [];
  const chipH = 11 * 1.1 + 8 + 4;
  chip(P, X0, 0, 'MOCKUP UI', { color: C.accent, textColor: C.ink, size: 11 });
  const sound = '♪ SUARA HIDUP';
  const soundW = twidth(sound, 11, 600) + 16 + 4;
  chip(P, X1 - soundW, 0, sound, { size: 11, textColor: C.fg });

  let y = chipH + 26;
  P.push(text(W / 2, y + 13 * 0.78, 'JURU PARKIR WARUNG', { size: 13, color: C.accent, weight: 600, ls: 3, anchor: 'middle' }));
  y += 13 * 1.25 + 6;

  P.push(text(W / 2, y + 54 * 0.78, 'PARKIR', { size: 54, weight: 700, ls: 1, anchor: 'middle', shadow: 3 }));
  P.push(text(W / 2, y + 49.68 + 54 * 0.78, 'SOPAN', { size: 54, weight: 700, ls: 1, anchor: 'middle', shadow: 3 }));
  y += 99.36 + 12;

  // garis pixel
  const dashW = 10;
  const gap = 4;
  const ruleW = 15 * dashW + 14 * gap;
  for (let i = 0; i < 15; i++) {
    P.push(rect(X0 + (CW - ruleW) / 2 + i * (dashW + gap), y, dashW, 3, i % 2 === 0 ? C.accent : C.panelAlt));
  }
  y += 3 + 16;

  // kartu warung
  const cardH = 134.4 + 20 + 6;
  const inner = frame(P, X0, y, CW, cardH, { pad: 10 });
  P.push(lotSVG(inner.x, inner.y, 96, 0));
  const colX = inner.x + 96 + 12;
  const colW = inner.w - 96 - 12;
  const bodyH = wrap(
    'Kau juru parkirnya. Motor yang parkir asal ditandai ! dan harus dirapikan sebelum warga marah.',
    colW,
    12.5,
  ).length * 12.5 * 1.35;
  const colH = 15 * 1.25 + 4 + bodyH + 8 + 11.5 * 1.25;
  let cy = inner.y + (134.4 - colH) / 2;
  P.push(text(colX, cy + 15 * 0.78, 'WARUNG BU TETEH', { size: 15, weight: 700, color: C.accent }));
  cy += 15 * 1.25 + 4;
  cy += paragraph(P, colX, cy, 'Kau juru parkirnya. Motor yang parkir asal ditandai ! dan harus dirapikan sebelum warga marah.', {
    size: 12.5,
    lh: 1.35,
    maxW: colW,
  });
  cy += 8;
  P.push(text(colX, cy + 11.5 * 0.78, '7 · 11 · 15 motor / hari', { size: 11.5, color: C.muted }));

  y += cardH + 22;
  button(P, X0, y, CW - 3, 58, 'MULAI', { primary: true, size: 22 });
  y += 58 + 10;
  button(P, X0, y, CW - 3, 50, 'LEVEL SPESIAL', { size: 16 });
  y += 50 + 10;
  button(P, X0, y, CW - 3, 50, 'CARA MAIN', { size: 16 });
  y += 50 + 10;
  button(P, X0, y, CW - 3, 50, 'ALUR APLIKASI', { size: 16 });
  y += 50 + 20;
  P.push(text(W / 2, y + 11.5 * 0.78, 'Mockup Flutter · belum ada logika permainan', { size: 11.5, color: C.muted, anchor: 'middle' }));
  y += 11.5 * 1.25;

  return { parts: P, total: y + 19, fixed: false };
}

/* ------------------------------------------------------------------ */
/* layar 2: cara main                                                  */
/* ------------------------------------------------------------------ */

const RULES = [
  ['Ketuk motornya', 'Motor yang parkir asal ditandai tanda ! merah. Ketuk untuk memilih.'],
  ['Geser pakai panah', 'Tombol ▲ ▼ ◀ ▶ menggeser motor satu petak. Kalau terhalang, geser motor sebelahnya dulu.'],
  ['Putar kalau melintang', 'Motor yang melintang menutup dua petak. Tombol Putar menegakkannya.'],
  ['Jaga kepuasan warga', 'Meter di atas lapangan turun selama masih ada motor berantakan. Kalau habis, hari gagal.'],
  ['Kotak hijau berarti rapi', 'Motor di dalam kotak parkir dan tidak menutup pintu, trotoar, atau jalur keluar.'],
];

function buildHowTo() {
  const P = [];
  header(P, 'CARA MAIN');
  let y = 42 + 14;

  RULES.forEach(([title, body], i) => {
    const innerW = CW - 6 - 20;
    const textW = innerW - 26 - 10;
    const bodyLines = wrap(body, textW, 13);
    const contentH = Math.max(26, 16 * 1.25 + 3 + bodyLines.length * 13 * 1.35);
    const cardH = contentH + 20 + 6;
    const inner = frame(P, X0, y, CW, cardH, { pad: 10 });

    // nomor
    P.push(rect(inner.x, inner.y, 26, 26, C.black));
    P.push(rect(inner.x + 2, inner.y + 2, 22, 22, C.accent));
    P.push(text(inner.x + 13, inner.y + 13 + 14 * 0.36, String(i + 1), { size: 14, weight: 700, color: C.ink, anchor: 'middle' }));

    const tx = inner.x + 36;
    P.push(text(tx, inner.y + 16 * 0.78, title, { size: 16, weight: 700 }));
    paragraph(P, tx, inner.y + 16 * 1.25 + 3, body, { size: 13, lh: 1.35, color: C.muted, maxW: textW });

    y += cardH + 10;
  });

  y += 6 - 10;
  const inner = frame(P, X0, y, CW, 46, { pad: 12 });
  for (const [label, color, offset] of [
    ['rapi', C.good, 0],
    ['berantakan', C.bad, 1],
  ]) {
    const sx = inner.x + (offset === 0 ? 0 : 22 + 18 + twidth('rapi', 13) + 8);
    P.push(rect(sx, inner.y, 22, 22, C.black));
    P.push(rect(sx + 2, inner.y + 2, 18, 18, color));
    P.push(text(sx + 30, inner.y + 11 + 13 * 0.36, label, { size: 13 }));
  }
  y += 46 + 18;
  button(P, X0, y, CW - 3, 52, 'MENGERTI', { primary: true, size: 18 });
  y += 52;

  return { parts: P, total: y + 19, fixed: false };
}

/* ------------------------------------------------------------------ */
/* layar 3: pilih hari                                                 */
/* ------------------------------------------------------------------ */

const DAYS = [
  {
    num: '1',
    title: 'Hari 1 · Santai',
    info: '7 motor · PAGI · 30 dtk',
    note: 'Pagi cerah, lapangan masih lega.',
    level: 1,
    color: C.good,
    ink: C.ink,
  },
  {
    num: '2',
    title: 'Hari 2 · Rame',
    info: '10 motor · SORE · 35 dtk',
    note: 'Sore sibuk, motor mulai berdesakan.',
    level: 2,
    color: '#FF9F43',
    ink: C.ink,
  },
  {
    num: '3',
    title: 'Hari 3 · Padat',
    info: '13 motor · MALAM · 39 dtk',
    note: 'Malam ramai, hampir semua parkir asal.',
    level: 3,
    color: '#8E7CFF',
    ink: '#FFFFFF',
  },
];

function buildDaySelect() {
  const P = [];
  header(P, 'PILIH HARI');
  let y = 42 + 10;
  y += paragraph(
    P,
    X0,
    y,
    'Mockup: pilih hari untuk melihat tiap tingkat kesulitan. Di versi final, hari berjalan otomatis setelah hari sebelumnya selesai.',
    { size: 12.5, lh: 1.35, color: C.muted, maxW: CW },
  );
  y += 16;

  // Kartu level spesial
  {
    const pad = 10;
    const bw = 3;
    const innerW = CW - 2 * bw - 2 * pad;
    const textW = innerW - 52 - 12 - 8 - 82;
    const desc =
      'Kampus Fasilkom TI USU. Gerbang masuk/keluar sama di Jl. Universitas, jalur hijau masuk dan merah keluar beda di tengah. Parkir P di kiri.';
    const descLines = wrap(desc, textW, 12);
    const colH = 17 * 1.25 + 3 + descLines.length * 12 * 1.3;
    const rowH = Math.max(52, colH);
    const cardH = rowH + 9 + 14 + 20 + 6;
    const inner = frame(P, X0, y, CW, cardH, { pad });

    // ikon tiga jalur
    P.push(rect(inner.x, inner.y, 52, 52, C.black));
    P.push(rect(inner.x + 3, inner.y + 3, 46, 46, C.panelAlt));
    P.push(rect(inner.x + 14, inner.y + 12, 24, 5, '#2FBF57'));
    P.push(rect(inner.x + 14, inner.y + 21, 24, 5, '#E8483F'));
    P.push(rect(inner.x + 14, inner.y + 30, 24, 5, C.accent));

    const tx = inner.x + 64;
    P.push(text(tx, inner.y + 17 * 0.78, 'LEVEL SPESIAL', { size: 17, weight: 700 }));
    chip(P, tx + twidth('LEVEL SPESIAL', 17, 700) + 6, inner.y, 'BARU', {
      color: C.good,
      textColor: C.ink,
      size: 9,
      bw: 1.5,
      padH: 5,
      padV: 1,
    });
    descLines.forEach((line, i) => {
      P.push(
        text(tx, inner.y + 17 * 1.25 + 3 + 12 * 0.78 + i * 12 * 1.3, line, {
          size: 12,
          color: C.muted,
        }),
      );
    });
    const btnW = 82 - 3;
    button(P, X0 + CW - 3 - pad - btnW, inner.y + (52 - 44) / 2, btnW, 44, 'MAIN', {
      primary: true,
      size: 14,
    });

    const my = inner.y + rowH + 9;
    const laneDot = (sx, color, label) => {
      P.push(rect(sx, my, 10, 10, C.black));
      P.push(rect(sx + 1.5, my + 1.5, 7, 7, color));
      P.push(text(sx + 15, my + 9, label, { size: 10.5 }));
    };
    laneDot(inner.x, '#2FBF57', 'MASUK');
    laneDot(inner.x + 68, '#E8483F', 'KELUAR');
    P.push(text(inner.x + 150, my + 9, '12 motor · 36 detik', { size: 11, color: C.muted }));

    y += cardH + 18;
    P.push(text(X0, y + 11 * 0.78, 'HARI WARUNG', { size: 11, color: C.muted, weight: 600, ls: 2 }));
    y += 11 * 1.25 + 8;
  }

  for (const day of DAYS) {
    const bw = 3;
    const pad = 10;
    const innerW = CW - 2 * bw - 2 * pad;
    const textW = innerW - 52 - 12 - 8 - 82;
    const titleLines = wrap(day.title, textW, 17, 700);
    const infoLines = wrap(day.info, textW, 12);
    const noteLines = wrap(day.note, textW, 11.5);
    const colH =
      titleLines.length * 17 * 1.25 +
      2 +
      infoLines.length * 12 * 1.25 +
      2 +
      noteLines.length * 11.5 * 1.25 +
      8 +
      8;
    const cardH = Math.max(52, colH) + 20 + 6;
    const inner = frame(P, X0, y, CW, cardH, { pad });

    // nomor hari
    P.push(rect(inner.x, inner.y + (Math.max(52, colH) - 52) / 2, 52, 52, C.black));
    P.push(rect(inner.x + 3, inner.y + (Math.max(52, colH) - 52) / 2 + 3, 46, 46, day.color));
    P.push(text(inner.x + 26, inner.y + (Math.max(52, colH) - 52) / 2 + 26 + 26 * 0.36, day.num, {
      size: 26,
      weight: 700,
      color: day.ink,
      anchor: 'middle',
    }));

    const tx = inner.x + 64;
    let ty = inner.y + (Math.max(52, colH) - Math.min(colH, 52)) / 2;
    // samakan posisi vertikal isi kartu
    ty = inner.y + (Math.max(52, colH) - colH) / 2;
    P.push(text(tx, ty + 17 * 0.78, day.title, { size: 17, weight: 700 }));
    ty += 17 * 1.25 + 2;
    infoLines.forEach((line, i) => {
      P.push(text(tx, ty + 12 * 0.78 + i * 12 * 1.25, line, { size: 12, color: C.muted }));
    });
    ty += infoLines.length * 12 * 1.25 + 2;
    noteLines.forEach((line, i) => {
      P.push(text(tx, ty + 11.5 * 0.78 + i * 11.5 * 1.25, line, { size: 11.5, color: C.muted }));
    });
    ty += noteLines.length * 11.5 * 1.25 + 8;
    for (let i = 0; i < 3; i++) {
      const bx = tx + i * 22;
      P.push(rect(bx, ty, 18, 8, C.black));
      P.push(rect(bx + 1.5, ty + 1.5, 15, 5, i < day.level ? C.accent : C.panelAlt));
    }

    const btnW = 82 - 3;
    button(P, X0 + CW - 3 - 10 - btnW - 0, y + (cardH - 44) / 2, btnW, 44, 'MAIN', {
      primary: true,
      size: 14,
    });
    y += cardH + 12;
  }

  return { parts: P, total: y - 12 + 19, fixed: false };
}

/* ------------------------------------------------------------------ */
/* layar 4: bermain                                                    */
/* ------------------------------------------------------------------ */

function buildGame(day = 0) {
  const P = [];

  // HUD
  button(P, X0, 10, 42, 38, '◀', { size: 13 });
  chip(P, X0 + 48, 17, 'HARI 1', { color: C.accent, textColor: C.ink, size: 11 });
  const soundW = twidth('♪', 12, 600) + 14 + 4;
  chip(P, X1 - soundW, 18, '♪', { size: 12, textColor: C.accent, padH: 7, padV: 3 });
  P.push(text(X1 - soundW - 6, 29 + 13 * 0.36, 'Datang 4/7', { size: 13, anchor: 'end' }));

  // meter kepuasan
  P.push(rect(X0, 56, CW, 12, C.black));
  P.push(rect(X0 + 2, 58, CW - 4, 8, C.good));

  // pesan
  P.push(text(W / 2, 68 + 28 + 14 * 0.36, 'Hari 1: rapikan motor yang bertanda !', { size: 14, anchor: 'middle' }));

  // lapangan
  const lotW = CW - 6;
  const lotH = (lotW * 224) / 160;
  const frameH = lotH + 6;
  const areaTop = 124;
  const areaH = 593;
  const frameY = areaTop + (areaH - frameH) / 2;
  P.push(rect(X0 + 4, frameY + 4, CW, frameH, C.black));
  P.push(rect(X0, frameY, CW, frameH, C.black));
  P.push(lotSVG(X0 + 3, frameY + 3, lotW, day));

  // pad kontrol
  const padW = 250;
  const padX = X0 + (CW - padW) / 2;
  const gap = 5;
  const avail = padW - 2 * gap;
  const row1 = [
    [4, 'Putar', true],
    [3, '▲', false],
    [4, 'Selesai', false],
  ];
  let bx = padX;
  for (const [flex, label, primary] of row1) {
    const w = (avail * flex) / 11 - 3;
    button(P, bx, 729, w, 48, label, { primary, size: 14 });
    bx += w + 3 + gap;
  }
  const w2 = (padW - 2 * gap) / 3 - 3;
  let bx2 = padX;
  for (const label of ['◀', '▼', '▶']) {
    button(P, bx2, 729 + 48 + 5, w2, 48, label, { size: 15 });
    bx2 += w2 + 3 + gap;
  }

  return { parts: P, total: 844, fixed: true };
}

/* ------------------------------------------------------------------ */
/* layar 5 & 6: hasil                                                  */
/* ------------------------------------------------------------------ */

function buildResult(win) {
  const P = [];
  const lotW = W;
  const lotH = (lotW * 224) / 160;
  P.push(lotSVG(0, (MIN_H - lotH) / 2, lotW, win ? 0 : 1));
  P.push(rect(0, 0, W, MIN_H, 'rgba(27,28,43,0.9)'));

  const cardW = 350;
  const padX = 18;
  const bw = 3;
  const innerW = cardW - 2 * bw - 2 * padX;

  const stars = win ? '★★★' : '☆☆☆';
  const title = win ? 'PARKIRAN RAPI!' : 'WARGA MARAH';
  const line1 = win ? 'Kepuasan warga 88%.' : 'Parkiran terlalu lama berantakan.';
  const line2 = win ? 'Rapi-rapi begini yang bikin warga senang.' : 'Rapikan motor bertanda ! secepatnya.';
  const stats = win
    ? [
        ['Kepuasan warga', '88%'],
        ['Motor dirapikan', '5'],
        ['Hari', '1 / 3'],
      ]
    : [
        ['Kepuasan warga', '0%'],
        ['Motor dirapikan', '2'],
        ['Hari', '2 / 3'],
      ];
  const primary = win ? 'LANJUT HARI 2' : 'COBA LAGI';

  const sub1H = 14.5 * 1.25;
  const sub2Lines = wrap(line2, innerW, 13);
  const statsH = 3 * (15 * 1.25) + 2 * 6 + 20 + 4;
  const cardH = 20 + 38 + 10 + 31 + 10 + sub1H + 4 + sub2Lines.length * 13 * 1.25 + 16 + statsH + 18 + 54 + 8 + 46 + 16;
  const cardY = (MIN_H - cardH) / 2;
  const cardX = (W - cardW) / 2;

  const inner = frame(P, cardX, cardY, cardW, cardH, { pad: padX, shadow: 5, bw });
  // frame() memakai padding seragam; geser manual untuk padding atas/bawah
  const cx = W / 2;
  let y = cardY + 3 + 20;

  P.push(text(cx, y + 38 * 0.78, stars, { size: 38, color: C.accent, ls: 6, anchor: 'middle', shadow: 3 }));
  y += 38 + 10;
  P.push(text(cx, y + 25 * 0.78, title, { size: 25, weight: 700, color: win ? C.good : C.bad, anchor: 'middle', shadow: 2 }));
  y += 31 + 10;
  P.push(text(cx, y + 14.5 * 0.78, line1, { size: 14.5, anchor: 'middle' }));
  y += sub1H + 4;
  sub2Lines.forEach((line, i) => {
    P.push(text(cx, y + 13 * 0.78 + i * 13 * 1.25, line, { size: 13, color: C.muted, anchor: 'middle' }));
  });
  y += sub2Lines.length * 13 * 1.25;
  y += 16;

  // kotak statistik
  const statFrameH = statsH;
  P.push(rect(inner.x, y, innerW, statFrameH, C.black));
  P.push(rect(inner.x + 2, y + 2, innerW - 4, statFrameH - 4, C.bg));
  let sy = y + 2 + 10;
  for (const [label, value] of stats) {
    P.push(text(inner.x + 2 + 10, sy + 13 * 0.78, label, { size: 13, color: C.muted }));
    P.push(text(inner.x + innerW - 2 - 10, sy + 15 * 0.78, value, { size: 15, weight: 700, anchor: 'end' }));
    sy += 15 * 1.25 + 6;
  }
  y += statsH + 18;

  const pw = Math.min(innerW, twidth(primary, 17, 700) + 16 + 6);
  button(P, cx - pw / 2, y, pw, 54, primary, { primary: true, size: 17 });
  y += 54 + 8;
  const sw = twidth('KE MENU', 14, 700) + 16 + 6;
  button(P, cx - sw / 2, y, sw, 46, 'KE MENU', { size: 14 });

  return { parts: P, total: MIN_H, fixed: true };
}

/* ------------------------------------------------------------------ */
/* layar 7: alur aplikasi                                              */
/* ------------------------------------------------------------------ */

function buildFlow() {
  const P = [];
  header(P, 'ALUR APLIKASI');
  let y = 42 + 10;
  P.push(text(X0, y + 12.5 * 0.78, 'Ketuk kartu untuk membuka mockup layarnya.', { size: 12.5, color: C.muted }));
  y += 12.5 * 1.25 + 14;

  const node = (x, w, data) => {
    const bw = 3;
    const pad = 9;
    const innerW = w - 2 * bw - 2 * pad;
    const subLines = wrap(data.subtitle, innerW, 11.5);
    const subH = subLines.length * 11.5 * 1.3;
    const tagH = data.tag ? 7 + (9 * 1.1 + 4 + 3) : 0;
    const h = 26 + 6 + subH + tagH + 2 * pad + 2 * bw;
    const inner = frame(P, x, y, w, h, { pad, bw });

    P.push(rect(inner.x, inner.y, 26, 26, C.black));
    P.push(rect(inner.x + 2, inner.y + 2, 22, 22, C.panelAlt));
    P.push(text(inner.x + 13, inner.y + 13 + 12 * 0.36, data.number, {
      size: 12,
      weight: 700,
      color: C.accent,
      anchor: 'middle',
    }));
    P.push(text(inner.x + 34, inner.y + 13 + 15 * 0.36, data.title, { size: 15, weight: 700 }));
    P.push(text(inner.x + innerW - 2, inner.y + 13 + 12 * 0.36, '▶', { size: 12, color: C.accent, anchor: 'end' }));

    let ty = inner.y + 26 + 6;
    subLines.forEach((line, i) => {
      P.push(text(inner.x, ty + 11.5 * 0.78 + i * 11.5 * 1.3, line, { size: 11.5, color: C.muted }));
    });
    ty += subH;
    if (data.tag) {
      chip(P, inner.x, ty + 7, data.tag, {
        size: 9,
        color: data.tagColor ?? C.panelAlt,
        textColor: data.tagColor ? C.ink : C.muted,
        bw: 1.5,
        padH: 6,
        padV: 2,
      });
    }
    return h;
  };

  const arrow = (label) => {
    P.push(text(W / 2, y + 6 + 14 * 0.78, '▼', { size: 14, color: C.accent, anchor: 'middle' }));
    y += 6 + 14 * 1.25;
    if (label) {
      P.push(text(W / 2, y + 10 * 0.78, label, { size: 10, color: C.muted, anchor: 'middle' }));
      y += 10 * 1.25;
    }
    y += 6;
  };

  y += node(X0, CW, { number: '1', title: 'Menu utama', subtitle: 'Mulai · Cara main · Alur · Suara', tag: 'AWAL' }) + 0;
  arrow();
  const half = (CW - 10) / 2;
  const h1 = node(X0, half, { number: '2', title: 'Cara main', subtitle: 'Aturan & kontrol', tag: 'OPSIONAL' });
  const savedY = y;
  y = savedY;
  const h2 = node(X0 + half + 10, half, { number: '3', title: 'Pilih hari', subtitle: 'Hari 1–3, makin padat', tag: 'CABANG' });
  y = savedY + Math.max(h1, h2);
  arrow('MULAI / MAIN');
  y += node(X0, CW, { number: '4', title: 'Bermain', subtitle: 'HUD · meter warga · lapangan · pad', tag: 'INTI' });
  arrow('SELESAI');
  const a1 = node(X0, half, { number: '5a', title: 'Hasil menang', subtitle: 'Bintang + lanjut', tag: 'MENANG', tagColor: C.good });
  const savedY2 = y;
  y = savedY2;
  const a2 = node(X0 + half + 10, half, { number: '5b', title: 'Hasil kalah', subtitle: 'Warga marah', tag: 'KALAH', tagColor: C.bad });
  y = savedY2 + Math.max(a1, a2);
  arrow('LANJUT / ULANG');
  y += node(X0, CW, { number: '6', title: 'Hari berikutnya', subtitle: 'Hari 1 → 2 → 3, lalu kembali ke menu', tag: 'LOOP' });
  y += 18;

  const noteLines = wrap(
    'Versi final: hari berjalan otomatis setelah hari selesai. Layar Pilih Hari hanya ada di mockup untuk mencoba tiap tingkat.',
    CW - 4 - 24,
    12.5,
  );
  const noteH = noteLines.length * 12.5 * 1.4 + 24 + 4;
  frame(P, X0, y, CW, noteH, { pad: 12, fill: C.bg, shadow: 0, bw: 2 });
  paragraph(P, X0 + 2 + 12, y + 2 + 12, noteLines.join(' '), {
    size: 12.5,
    lh: 1.4,
    color: C.muted,
    maxW: CW - 4 - 24,
  });
  y += noteH;

  return { parts: P, total: y + 19, fixed: false };
}

/* ------------------------------------------------------------------ */
/* peta kampus Fasilkom TI USU (port dari campus_map_canvas.dart)      */
/* ------------------------------------------------------------------ */

const CAMPUS_W = 288;
const CAMPUS_H = 180;
const CAMPUS_ENTRY = [
  [270, 103],
  [209, 103],
  [209, 69],
  [147, 69],
  [147, 31],
  [102, 31],
  [102, 34],
];
const CAMPUS_EXIT = [
  [102, 26],
  [213, 24],
  [213, 86],
  [207, 93],
  [207, 98],
  [270, 98],
];
const CAMPUS_SLOTS = [
  [102, 48],
  [122, 48],
  [102, 62],
  [122, 62],
];
const CAMPUS_BLD = [
  [22, 27, 54, 15, 'TEN COFFEE'],
  [156, 40, 46, 21, 'FASILKOM'],
  [226, 41, 26, 35, 'PENDOPO'],
  [18, 113, 68, 27, 'MAGISTER'],
  [102, 120, 92, 27, 'DIREKTORAT SI'],
  [206, 125, 44, 31, 'S3 ILMU\nKOMPUTER'],
  [34, 143, 42, 13, 'USU PRESS'],
];

function laneLen(pts) {
  let total = 0;
  for (let i = 1; i < pts.length; i++) {
    total += Math.hypot(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]);
  }
  return total;
}

function lanePoint(pts, d) {
  let left = d;
  for (let i = 1; i < pts.length; i++) {
    const [ax, ay] = pts[i - 1];
    const [bx, by] = pts[i];
    const len = Math.hypot(bx - ax, by - ay);
    if (left <= len || i === pts.length - 1) {
      const t = len === 0 ? 0 : Math.min(1, Math.max(0, left / len));
      return [ax + (bx - ax) * t, ay + (by - ay) * t, Math.atan2(by - ay, bx - ax)];
    }
    left -= len;
  }
  const last = pts[pts.length - 1];
  return [last[0], last[1], 0];
}

function campusBikeSVG(px, py, deg, color, rider = false) {
  const parts = [
    ['rgba(0,0,0,0.33)', -4, -5, 9, 13],
    ['#15161E', -3, -8, 6, 3],
    ['#15161E', -3, 5, 6, 3],
    ['#2A2C38', -4, -6, 8, 12],
    [color, -3, -4, 6, 6],
    ['rgba(255,255,255,0.4)', -3, -4, 1, 5],
    ['#FFE9A8', -1, -7, 3, 2],
    ['#E33333', -1, 7, 2, 2],
  ];
  if (rider) {
    parts.push(
      ['#E8B48A', -3, -3, 1, 2],
      ['#E8B48A', 2, -3, 1, 2],
      ['#3F8FE8', -2, -2, 4, 4],
      ['#E8B48A', -1, -4, 2, 2],
      ['#15161E', -2, -6, 4, 2],
      ['#FFCC33', -2, -6, 4, 1],
    );
  }
  const body = parts.map(([fill, x, y, w, h]) => rect(x, y, w, h, fill)).join('');
  return `<g transform="translate(${n(px)},${n(py)}) rotate(${n((deg * 180) / Math.PI + 90)})">${body}</g>`;
}

function laneSVG(pts, color, arrows) {
  const d = pts.map(([x, y], i) => `${i ? 'L' : 'M'}${n(x)},${n(y)}`).join(' ');
  let out = `<path d="${d}" fill="none" stroke="${color}" stroke-opacity="0.92" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/>`;
  if (arrows) {
    const total = laneLen(pts);
    for (let d2 = 12; d2 < total - 8; d2 += 26) {
      const [px, py, a] = lanePoint(pts, d2);
      out += `<path d="M3,0 L-3,-3.2 L-3,3.2 Z" fill="#F4F1DE" transform="translate(${n(px)},${n(py)}) rotate(${n((a * 180) / Math.PI)})"/>`;
    }
  }
  return out;
}

/** Gambar denah kampus 288x180 diskalakan ke lebar w. */
function campusSVG(x, y, w) {
  const s = w / CAMPUS_W;
  const o = [];
  const R = (fill, rx, ry, rw, rh) => o.push(rect(rx, ry, rw, rh, fill));

  R('#DCE2EA', 0, 0, 288, 180);

  // taman dan pepohonan
  R('#6E9160', 0, 22, 8, 132);
  R('#6E9160', 0, 156, 256, 24);
  R('#7DA36C', 0, 156, 256, 2);
  for (const [tx, ty] of [
    [4, 60],
    [4, 96],
    [16, 164],
    [88, 168],
    [140, 170],
    [190, 168],
    [244, 164],
    [230, 174],
    [66, 174],
  ]) {
    R('#3D5A38', tx - 5, ty + 1, 10, 4);
    R('#4E7443', tx - 4, ty - 4, 8, 8);
    R('#63915A', tx - 3, ty - 5, 6, 5);
  }

  // Jl. Alumni (atas) + Jl. Universitas (kanan)
  R('#98A5B8', 0, 0, 288, 20);
  R('#C6D0DD', 0, 19, 288, 1);
  for (let mx = 6; mx < 284; mx += 16) {
    if (mx > 92 && mx < 186) continue;
    R('#E9EDF4', mx, 15, 8, 2);
  }
  R('#98A5B8', 258, 0, 30, 180);
  R('#C6D0DD', 258, 20, 1, 160);
  for (let my = 26; my < 174; my += 16) R('#E9EDF4', 271, my, 2, 8);

  // jalan internal kampus: mulut gerbang + lintasan memutar gedung
  R('#AAB6C7', 203, 94, 55, 15);
  R('#C9D3DF', 203, 93, 55, 1);
  R('#C9D3DF', 203, 109, 55, 1);
  R('#AAB6C7', 203, 22, 16, 87);
  R('#AAB6C7', 140, 63, 79, 13);
  R('#AAB6C7', 140, 25, 13, 51);
  R('#AAB6C7', 98, 21, 121, 15);
  R('#C9D3DF', 203, 22, 1, 72);
  R('#C9D3DF', 140, 63, 1, 13);
  R('#C9D3DF', 140, 75, 66, 1);
  R('#C9D3DF', 98, 21, 123, 1);

  // lapangan futsal Fasilkom
  R('#8FA86C', 10, 48, 62, 36);
  R('#7C9A60', 13, 51, 56, 30);
  R('#E9EDF4', 16, 54, 50, 1);
  R('#E9EDF4', 16, 77, 50, 1);
  R('#E9EDF4', 16, 54, 1, 24);
  R('#E9EDF4', 65, 54, 1, 24);
  R('#E9EDF4', 41, 54, 1, 24);
  R('#E9EDF4', 30, 61, 22, 12);

  // parkir di kiri (lambang P)
  R('#7B8596', 86, 36, 50, 36);
  R('#9AA5B6', 86, 36, 50, 1);
  R('#E9EDF4', 86, 71, 50, 1);
  for (const [sx, sy] of CAMPUS_SLOTS) {
    R('#E9EDF4', sx - 9, sy - 7, 1, 15);
    R('#E9EDF4', sx + 8, sy - 7, 1, 15);
    R('#E9EDF4', sx - 9, sy + 7, 17, 1);
  }

  // gedung
  for (const [bx, by, bw, bh] of CAMPUS_BLD) {
    R('rgba(0,0,0,0.2)', bx + 2, by + 2, bw, bh);
    R('#E7EBF2', bx, by, bw, bh);
    R('#8F99A9', bx, by, bw, 1);
    R('#8F99A9', bx, by + bh - 1, bw, 1);
    R('#8F99A9', bx, by, 1, bh);
    R('#8F99A9', bx + bw - 1, by, 1, bh);
    R('#D3D9E4', bx + 3, by + 3, bw - 6, bh - 6);
    for (let wx = bx + 5; wx < bx + bw - 6; wx += 8) {
      for (let wy = by + 5; wy < by + bh - 5; wy += 8) {
        R('#9BA6B6', wx, wy, 3, 3);
      }
    }
  }

  // jalur hijau (masuk) & merah (keluar)
  o.push(laneSVG(CAMPUS_ENTRY, '#2FBF57', true));
  o.push(laneSVG(CAMPUS_EXIT, '#E8483F', true));

  // gerbang masuk/keluar bersama
  R('#37404F', 251, 91, 2, 3);
  R('#37404F', 251, 108, 2, 3);
  R('#FFCC33', 251, 94, 2, 14);
  R('#000000', 251, 97, 2, 2);
  R('#000000', 251, 103, 2, 2);

  // label
  o.push(text(144, 12, 'JL. ALUMNI', { size: 7.5, weight: 700, color: '#37404F', anchor: 'middle' }));
  o.push(
    `<g transform="translate(283,86) rotate(90)">${text(0, 0, 'JL. UNIVERSITAS', { size: 6.5, weight: 700, color: '#37404F' })}</g>`,
  );
  o.push(text(235, 119, 'GERBANG', { size: 5.4, weight: 600, color: '#37404F', anchor: 'middle' }));

  // lambang P parkir
  R('#000000', 71.5, 38.5, 13, 13);
  R('#2F6FED', 73, 40, 10, 10);
  o.push(text(78, 48.5, 'P', { size: 11, weight: 700, color: '#FFFFFF', anchor: 'middle' }));
  o.push(text(111, 81, 'PARKIR', { size: 5.2, weight: 600, color: '#37404F', anchor: 'middle' }));

  o.push(text(41, 81, 'LAPANGAN', { size: 4.8, weight: 700, color: '#2F4030', anchor: 'middle' }));
  o.push(text(41, 86, 'FUTSAL', { size: 4.8, weight: 700, color: '#2F4030', anchor: 'middle' }));

  for (const [bx, by, bw, bh, label] of CAMPUS_BLD) {
    const lines = label.split('\n');
    const lineH = 5.8;
    const baseY = by + bh - 4 - (lines.length - 1) * lineH;
    lines.forEach((line, i) => {
      o.push(
        text(bx + 4, baseY + i * lineH, line, {
          size: bh < 16 ? 4.6 : 5.2,
          weight: 700,
          color: '#5C6573',
        }),
      );
    });
  }

  // motor terparkir
  o.push(campusBikeSVG(CAMPUS_SLOTS[0][0], CAMPUS_SLOTS[0][1], -Math.PI / 2, '#3F8FE8'));
  o.push(campusBikeSVG(CAMPUS_SLOTS[3][0], CAMPUS_SLOTS[3][1], -Math.PI / 2, '#B96AD9'));

  // motor masuk benar di jalur hijau (dengan pengendara)
  const onEntry = lanePoint(CAMPUS_ENTRY, 112);
  o.push(campusBikeSVG(onEntry[0], onEntry[1], onEntry[2], '#E8483F', true));

  // motor salah jalur: lewat jalur merah arah berlawanan + balon !
  const revExit = [...CAMPUS_EXIT].reverse();
  const wrong = lanePoint(revExit, 82);
  o.push(campusBikeSVG(wrong[0], wrong[1], wrong[2], '#52B45A', true));
  const wx = wrong[0] - 5;
  const wy = wrong[1] - 22;
  R('#000000', wx - 1.5, wy - 1.5, 13, 15);
  R('#FF5A4F', wx, wy, 10, 12);
  R('#FFD9D6', wx + 1, wy + 1, 8, 1);
  R('#FFFFFF', wx + 4, wy + 2.5, 2, 4.5);
  R('#FFFFFF', wx + 4, wy + 8.5, 2, 2);
  R('#FF5A4F', wrong[0] - 1.5, wy + 12, 3, 3);

  return `<g transform="translate(${n(x)},${n(y)}) scale(${n(s)})" shape-rendering="crispEdges">${o.join('')}</g>`;
}

/* ------------------------------------------------------------------ */
/* layar 8: level spesial                                              */
/* ------------------------------------------------------------------ */

function buildSpecial() {
  const P = [];

  // HUD
  button(P, X0, 10, 42, 38, '◀', { size: 13 });
  const chip1 = chip(P, X0 + 48, 17, 'SPESIAL', { color: C.accent, textColor: C.ink, size: 11 });
  chip(P, X0 + 48 + chip1.w + 6, 17, 'FASILKOM', { size: 11, textColor: C.muted });
  const soundW = twidth('♪', 12, 600) + 14 + 4;
  chip(P, X1 - soundW, 18, '♪', { size: 12, textColor: C.accent, padH: 7, padV: 3 });
  P.push(text(X1 - soundW - 6, 18 + 17 * 0.5 + 11 * 0.36, 'SISA 0:26', { size: 11, anchor: 'end' }));

  // meter + hitungan
  P.push(rect(X0, 56, CW - 112, 12, C.black));
  P.push(rect(X0 + 2, 58, CW - 116, 8, C.good));
  P.push(text(X1 - 54, 60 + 11.5 * 0.36, '2/12', { size: 11.5, color: C.muted, anchor: 'end' }));
  P.push(text(X1, 60 + 11.5 * 0.36, 'BALIK 1', { size: 11.5, color: C.accent, anchor: 'end' }));

  // pesan (dua baris seperti di layar Flutter)
  P.push(text(W / 2, 80 + 13 * 0.78, 'Salah jalur pak! Ada yang masuk lewat jalur keluar.', {
    size: 13,
    anchor: 'middle',
  }));
  P.push(text(W / 2, 98 + 13 * 0.78, 'Ketuk motornya supaya putar balik.', {
    size: 13,
    anchor: 'middle',
  }));

  // peta kampus (landscape 288x180)
  const mapW = CW - 6;
  const mapH = (mapW * CAMPUS_H) / CAMPUS_W;
  const frameY = 130;
  const frameH = mapH + 6;
  P.push(rect(X0 + 4, frameY + 4, CW, frameH, C.black));
  P.push(rect(X0, frameY, CW, frameH, C.black));
  P.push(campusSVG(X0 + 3, frameY + 3, mapW));

  // papan angka
  let y = frameY + frameH + 12;
  const boxW = (CW - 16) / 3;
  const boxes = [
    ['1', 'DIPUTAR BALIK', C.good],
    ['0', 'LOLOS SALAH', C.bad],
    ['2/12', 'MOTOR', C.accent],
  ];
  boxes.forEach(([value, label, color], i) => {
    const bx = X0 + i * (boxW + 8);
    P.push(rect(bx, y, boxW - 4, 58, C.black));
    P.push(rect(bx + 2, y + 2, boxW - 8, 54, C.bg));
    P.push(text(bx + (boxW - 4) / 2, y + 2 + 6 + 19 * 0.78, value, {
      size: 19,
      weight: 700,
      color,
      anchor: 'middle',
    }));
    P.push(text(bx + (boxW - 4) / 2, y + 2 + 6 + 22 + 9 * 0.78, label, {
      size: 9,
      color: C.muted,
      anchor: 'middle',
    }));
  });
  y += 58 + 10;

  // petunjuk
  const hintH = 2 * 3 + 9 * 2 + 2 * 3 + 4 * (11.5 * 1.3) + 6;
  const hint = frame(P, X0, y, CW, hintH, { pad: 9, fill: C.bg, shadow: 0, bw: 2 });
  let hy = hint.y + 11.5 * 0.78;
  P.push(text(hint.x, hy, 'MASUK: jalur hijau dari Jl. Universitas ke parkir P (kiri).', { size: 11.5 }));
  hy += 11.5 * 1.3 + 3;
  P.push(text(hint.x, hy, 'KELUAR: jalur merah dari parkir P kembali ke Jl. Universitas.', { size: 11.5 }));
  hy += 11.5 * 1.3 + 3;
  P.push(
    text(hint.x, hy, 'Gerbang sama, tengahnya beda. Motor ! salah jalur:', {
      size: 11.5,
      color: C.muted,
    }),
  );
  hy += 11.5 * 1.3;
  P.push(text(hint.x, hy, 'ketuk untuk putar balik.', { size: 11.5, color: C.muted }));
  y += hintH + 8;

  // legenda
  const legendH = 2 * 2 + 2 * 7 + 13;
  const legend = frame(P, X0, y, CW, legendH, { pad: 10, fill: C.bg, shadow: 0, bw: 2 });
  const swatch = (sx, color, label) => {
    P.push(rect(sx, legend.y, 12, 12, C.black));
    P.push(rect(sx + 1.5, legend.y + 1.5, 9, 9, color));
    P.push(text(sx + 18, legend.y + 9 + 4, label, { size: 10.5 }));
  };
  swatch(legend.x, '#2FBF57', 'JALUR MASUK');
  swatch(legend.x + 106, '#E8483F', 'JALUR KELUAR');
  P.push(text(X1 - 12, legend.y + 9 + 4, 'KETUK MOTOR !', { size: 10.5, color: C.muted, anchor: 'end' }));
  y += legendH + 10;

  button(P, X0, y, CW - 3, 46, 'SELESAIKAN', { size: 14 });
  y += 46;

  return { parts: P, total: y + 19, fixed: false };
}

/* ------------------------------------------------------------------ */
/* render                                                              */
/* ------------------------------------------------------------------ */

const DEFS = `<defs>
<linearGradient id="hl" x1="0" y1="0" x2="1" y2="1">
<stop offset="0" stop-color="#ffffff" stop-opacity="0.07"/>
<stop offset="1" stop-color="#ffffff" stop-opacity="0"/>
</linearGradient>
<pattern id="dots" width="16" height="16" patternUnits="userSpaceOnUse">
<rect x="6" y="6" width="2" height="2" fill="#23253A"/>
</pattern>
<clipPath id="lotclip">
<rect x="0" y="0" width="160" height="224"/>
</clipPath>
</defs>`;

function screenBody(screen) {
  const h = screen.fixed ? MIN_H : Math.max(MIN_H, screen.total);
  const offset = screen.fixed ? 0 : Math.max(0, (h - screen.total) / 2);
  return {
    h,
    svg:
      rect(0, 0, W, h, C.bg) +
      rect(0, 0, W, h, 'url(#dots)') +
      `<g transform="translate(0,${n(offset)})">${screen.parts.join('')}</g>`,
  };
}

function svgDoc(w, h, body) {
  return `<svg xmlns="http://www.w3.org/2000/svg" width="${n(w)}" height="${n(h)}" viewBox="0 0 ${n(w)} ${n(h)}" fill="none">${DEFS}${body}</svg>\n`;
}

function assertBalanced(svg, name) {
  const stack = [];
  const re = /<(\/?)([a-zA-Z][\w:-]*)([^>]*?)(\/?)>/g;
  let m;
  while ((m = re.exec(svg))) {
    const [, closing, tag, , selfClose] = m;
    if (selfClose) continue;
    if (closing) {
      const open = stack.pop();
      if (open !== tag) throw new Error(`${name}: tag </${tag}> menutup <${open}>`);
    } else {
      stack.push(tag);
    }
  }
  if (stack.length) throw new Error(`${name}: tag belum ditutup: ${stack.join(', ')}`);
}

const OUT = 'mockup_figma';
fs.mkdirSync(OUT, { recursive: true });

const screens = [
  ['01-menu', 'Menu utama', buildMenu()],
  ['02-cara-main', 'Cara main', buildHowTo()],
  ['03-pilih-hari', 'Pilih hari', buildDaySelect()],
  ['04-bermain', 'Bermain', buildGame(0)],
  ['05-hasil-menang', 'Hasil menang', buildResult(true)],
  ['06-hasil-kalah', 'Hasil kalah', buildResult(false)],
  ['07-alur-aplikasi', 'Alur aplikasi', buildFlow()],
  ['08-level-spesial', 'Level spesial', buildSpecial()],
];

const built = [];
for (const [slug, title, screen] of screens) {
  const { h, svg } = screenBody(screen);
  const doc = svgDoc(W, h, svg);
  assertBalanced(doc, slug);
  fs.writeFileSync(path.join(OUT, `${slug}.svg`), doc);
  built.push({ slug, title, h, svg });
  console.log(`${slug}.svg  ${W} x ${Math.round(h)}`);
}

// papan gabungan semua layar
const GAP = 60;
const LABEL = 46;
const boardW = built.length * W + (built.length + 1) * GAP;
const boardH = Math.max(...built.map((b) => b.h)) + LABEL + GAP * 2;
let board = rect(0, 0, boardW, boardH, '#12131F');
built.forEach((b, i) => {
  const x = GAP + i * (W + GAP);
  const y = GAP + LABEL;
  board += text(x, GAP + 26, b.title.toUpperCase(), { size: 20, weight: 700, color: C.accent, ls: 2, shadow: 2 });
  board += `<g transform="translate(${x},${y})">${b.svg}</g>`;
  board += rect(x - 1, y - 1, W + 2, b.h + 2, 'none');
});
const boardDoc = svgDoc(boardW, boardH, board);
assertBalanced(boardDoc, 'semua-layar');
fs.writeFileSync(path.join(OUT, 'semua-layar.svg'), boardDoc);
console.log(`semua-layar.svg  ${Math.round(boardW)} x ${Math.round(boardH)}`);
