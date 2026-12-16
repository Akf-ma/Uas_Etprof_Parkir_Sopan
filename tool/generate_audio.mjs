#!/usr/bin/env node
/**
 * Membuat aset audio 8-bit (WAV) untuk Parkir Sopan tanpa dependensi luar.
 * Jalankan: node tool/generate_audio.mjs
 * Hasil: assets/audio/*.wav
 */
import fs from 'node:fs';
import path from 'node:path';

const RATE = 22050;
const OUT = 'assets/audio';
fs.mkdirSync(OUT, { recursive: true });

const midi = (n) => 440 * Math.pow(2, (n - 69) / 12);

function writeWav(name, samples, rate = RATE) {
  const data = Buffer.alloc(samples.length * 2);
  for (let i = 0; i < samples.length; i++) {
    const s = Math.max(-1, Math.min(1, samples[i]));
    data.writeInt16LE(Math.round(s * 32767), i * 2);
  }
  const header = Buffer.alloc(44);
  header.write('RIFF', 0);
  header.writeUInt32LE(36 + data.length, 4);
  header.write('WAVE', 8);
  header.write('fmt ', 12);
  header.writeUInt32LE(16, 16);
  header.writeUInt16LE(1, 20);
  header.writeUInt16LE(1, 22);
  header.writeUInt32LE(rate, 24);
  header.writeUInt32LE(rate * 2, 28);
  header.writeUInt16LE(2, 32);
  header.writeUInt16LE(16, 34);
  header.write('data', 36);
  header.writeUInt32LE(data.length, 40);
  const fileName = name.endsWith('.wav') ? name : `${name}.wav`;
  fs.writeFileSync(path.join(OUT, fileName), Buffer.concat([header, data]));
  console.log(`${fileName}  ${(samples.length / rate).toFixed(2)}s  ${Math.round((44 + data.length) / 1024)} KB`);
}

function tone(buf, start, dur, freq, { vol = 0.18, wave = 'square', attack = 0.005, release = 0.03, slide = 0 } = {}) {
  const s0 = Math.floor(start * RATE);
  const n = Math.floor(dur * RATE);
  let phase = 0;
  for (let i = 0; i < n && s0 + i < buf.length; i++) {
    const t = i / RATE;
    let f = freq + slide * (t / dur);
    phase += f / RATE;
    const p = phase % 1;
    let v;
    if (wave === 'square') v = p < 0.5 ? 1 : -1;
    else if (wave === 'triangle') v = 1 - 4 * Math.abs(p - 0.5);
    else if (wave === 'saw') v = 2 * (p - Math.floor(p + 0.5));
    else v = Math.sin(p * Math.PI * 2);
    let env = 1;
    if (t < attack) env = t / attack;
    if (t > dur - release) env = Math.max(0, (dur - t) / release);
    buf[s0 + i] += v * vol * env;
  }
}

function noiseHit(buf, start, dur = 0.05, vol = 0.12) {
  const s0 = Math.floor(start * RATE);
  const n = Math.floor(dur * RATE);
  let seed = 12345;
  for (let i = 0; i < n && s0 + i < buf.length; i++) {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    const v = (seed / 0x3fffffff) - 1;
    const env = 1 - i / n;
    buf[s0 + i] += v * vol * env;
  }
}

function fadeEdges(buf, ms = 6) {
  const n = Math.floor((ms / 1000) * RATE);
  for (let i = 0; i < n; i++) {
    buf[i] *= i / n;
    buf[buf.length - 1 - i] *= i / n;
  }
}

function makeTrack(name, bpm, melody, bass, { vol = 0.55, swing = 0 } = {}) {
  const beat = 60 / bpm;
  const steps = melody.length;
  const total = steps * beat + 0.12;
  const buf = new Float32Array(Math.ceil(total * RATE));
  // melodi (lead)
  for (let i = 0; i < steps; i++) {
    const note = melody[i];
    if (note == null) continue;
    const st = i * beat + (swing && i % 2 === 1 ? beat * swing : 0);
    const freq = midi(note);
    tone(buf, st, beat * 0.82, freq, { vol: 0.16, wave: 'square', release: beat * 0.25 });
    tone(buf, st, beat * 0.82, freq * 2, { vol: 0.035, wave: 'triangle', release: beat * 0.25 });
  }
  // bass
  for (let i = 0; i < bass.length; i++) {
    const note = bass[i];
    if (note == null) continue;
    const st = i * beat;
    tone(buf, st, beat * 0.9, midi(note), { vol: 0.13, wave: 'triangle', release: beat * 0.2 });
  }
  // drum sederhana
  for (let i = 0; i < steps; i += 2) {
    noiseHit(buf, i * beat, 0.04, i % 4 === 0 ? 0.055 : 0.03);
  }
  for (let i = 0; i < buf.length; i++) buf[i] *= vol / 0.25;
  fadeEdges(buf);
  writeWav(name, buf);
}

// Musik level spesial: ceria, energik, nuansa arkade kampus.
// C major, 132 BPM, 32 ketuk.
const specialMelody = [
  72, 76, 79, 76, 72, 76, 79, 84,
  81, 79, 76, 72, 74, 76, 79, 76,
  72, 76, 79, 84, 83, 79, 76, 79,
  81, 79, 76, 74, 72, null, 67, null,
];
const specialBass = [
  48, 48, 55, 55, 48, 48, 55, 55,
  53, 53, 57, 57, 55, 55, 50, 50,
  48, 48, 55, 55, 52, 52, 55, 55,
  53, 53, 50, 50, 48, 48, 43, 43,
];
makeTrack('spesial_loop', 132, specialMelody, specialBass, { swing: 0.12 });

// Musik level warung: santai, lo-fi 8-bit.
// G major, 96 BPM, 32 ketuk.
const warungMelody = [
  67, null, 71, 74, 71, null, 67, 69,
  71, null, 74, 76, 74, null, 71, 67,
  69, null, 72, 76, 72, null, 69, 71,
  74, null, 71, 67, 66, 67, 69, null,
];
const warungBass = [
  43, 43, 47, 47, 43, 43, 47, 47,
  48, 48, 52, 52, 48, 48, 43, 43,
  45, 45, 48, 48, 45, 45, 48, 48,
  50, 50, 47, 47, 43, 43, 43, 43,
];
makeTrack('warung_loop', 96, warungMelody, warungBass, { swing: 0.08 });

// Efek suara pendek.
function sfx(name, notes) {
  const buf = new Float32Array(Math.ceil((notes.at(-1)[0] + notes.at(-1)[1] + 0.05) * RATE));
  for (const [start, dur, note, wave = 'square', vol = 0.2, slide = 0] of notes) {
    tone(buf, start, dur, midi(note), { wave, vol, slide });
  }
  fadeEdges(buf, 4);
  writeWav(name, buf);
}

sfx('sfx_wrong', [
  [0, 0.14, 57, 'square', 0.22],
  [0.13, 0.2, 52, 'saw', 0.2, -20],
]);
sfx('sfx_fix', [
  [0, 0.09, 76, 'square', 0.2],
  [0.08, 0.12, 79, 'square', 0.2],
  [0.17, 0.16, 84, 'square', 0.2],
]);
sfx('sfx_tap', [[0, 0.07, 72, 'square', 0.16]]);
sfx('sfx_win', [
  [0, 0.12, 72, 'square', 0.2],
  [0.11, 0.12, 76, 'square', 0.2],
  [0.22, 0.12, 79, 'square', 0.2],
  [0.33, 0.28, 84, 'square', 0.22],
]);
sfx('sfx_lose', [
  [0, 0.16, 60, 'saw', 0.18],
  [0.15, 0.18, 55, 'saw', 0.18],
  [0.32, 0.3, 48, 'saw', 0.2, -12],
]);
