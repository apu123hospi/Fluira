// «Olas de cristal», la canción de ejemplo de Fluira, compuesta aquí con el sonido del navegador: ni una grabación.
// El ecualizador de diez bandas la filtra de verdad, y sus graves mueven los fondos y las barras.
import { T, cada, clamp, mix } from './util.js';
import { sonido } from './cristal.js';

export const BANDAS = [31, 62, 125, 250, 500, 1000, 2000, 4000, 8000, 16000];
export const CURVAS = [
  ['Plano', 'Flat', [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]], ['Graves', 'Bass', [6, 5.5, 4.5, 2.5, .5, 0, 0, 0, 0, 0]], ['Agudos', 'Treble', [0, 0, 0, 0, 0, .5, 2, 3.5, 5, 6]],
  ['Voz', 'Voice', [-4, -3, -1.5, 0, 2, 3.5, 4, 3, 1, 0]], ['Rock', 'Rock', [4.5, 3.5, 2, 0, -1, -.5, 1, 2.5, 3.5, 4]], ['Pop', 'Pop', [-1, .5, 2, 3, 3, 2, .5, 0, .5, 1]],
  ['Electrónica', 'Electronic', [5, 4.5, 2, 0, -1.5, .5, 1, 2.5, 4, 4.5]], ['Hip-hop', 'Hip-hop', [5.5, 5, 2.5, 1.5, -.5, -.5, 1, .5, 2, 2.5]], ['Jazz', 'Jazz', [2.5, 2, 1, 1.5, -1, -1, 0, 1, 2, 3]],
  ['Clásica', 'Classical', [3, 2, 1, .5, 0, 0, -.5, 1, 2.5, 3]], ['Juegos', 'Games', [-3, -2, -1, 0, 1, 2, 4, 5, 3, 1]], ['Noche', 'Night', [-6, -4, -2, 0, 1, 1.5, 1.5, .5, -1, -2]],
];

const BPM = 84, PULSO = 60 / BPM, COMPAS = PULSO * 4, COMPASES = 24;
export const DURA = COMPAS * COMPASES;
/** Cada verso, en el compás en que empieza. */
export const LETRA = [
  [2, T('Se apaga el día en la ventana', 'The day grows dim at the window')], [4, T('y el mar se queda con tu voz', 'and the sea holds on to your voice')],
  [6, T('Olas de cristal que vienen y van', 'Waves made of glass that come and go')], [8, T('bailan despacio para los dos', 'dancing so slowly for us two')], [10, ''],
  [12, T('Que vuelva a salir el sol', 'Let the sun come out again')], [14, T('sobre las calles de sal', 'over these streets of salt')], [16, T('y que nadie se despida', 'and let nobody say goodbye')],
  [18, T('Olas de cristal', 'Waves made of glass')], [20, T('vienen y van', 'come and go')],
].map(([c, texto], i, all) => ({ en: c * COMPAS, dura: ((all[i + 1]?.[0] ?? 22) - c) * COMPAS * .78, texto }));

const nota = (m) => 440 * 2 ** ((m - 69) / 12);
const ACORDES = [[53, 57, 60, 64], [55, 59, 62, 66 - 2], [52, 55, 59, 62], [57, 60, 64, 67]];
const MELODIA = [[0, 72, 1.5], [1.5, 71, .5], [2, 69, 1], [3, 67, 1], [4, 69, 2.5], [8, 64, 1], [9, 67, 1], [10, 69, 1.5], [11.5, 71, .5], [12, 72, 3]];

let ac, entra, sale, volumen, analiza, filtros, eco, datos, reloj = 0, lista = 0, bucle;
export const musica = {
  suena: false, pos: 0, vol: .64, curva: [...CURVAS[4][2]], bandas: new Float32Array(28), oyentes: new Set(),
  avisa() { for (const f of this.oyentes) f(); },
  alterna() { this.suena ? this.para() : this.toca(); },
  async toca() {
    if (!ac) monta();
    this.suena = true; sonido.suena = true; this.avisa();
    try { await ac.resume(); } catch { this.para(); return; }
    if (!this.suena) return;
    entra.gain.cancelScheduledValues(ac.currentTime); entra.gain.setTargetAtTime(1, ac.currentTime, .05);
    reloj = ac.currentTime + .06 - this.pos; lista = Math.ceil(this.pos / (PULSO / 2) - .001);
    clearInterval(bucle); bucle = setInterval(programa, 60); programa();
  },
  para() {
    this.suena = false; sonido.suena = false; clearInterval(bucle);
    if (ac) { entra.gain.cancelScheduledValues(ac.currentTime); entra.gain.setTargetAtTime(0, ac.currentTime, .08); }
    this.avisa();
  },
  ve(s) { const va = this.suena; this.pos = clamp(s, 0, DURA - .1); if (va) { entra.gain.setTargetAtTime(0, ac.currentTime, .02); setTimeout(() => this.suena && this.toca(), 90); } this.avisa(); },
  volumen(v) { this.vol = v; if (ac) volumen.gain.setTargetAtTime(v * v * 1.1, ac.currentTime, .03); this.avisa(); },
  ecualiza(i, db) { this.curva[i] = clamp(db, -12, 12); if (filtros) filtros[i].gain.setTargetAtTime(this.curva[i], ac.currentTime, .03); },
  get tiempo() { return this.pos; },
  verso() { let n = -1; LETRA.forEach((l, i) => { if (this.pos >= l.en - .05) n = i; }); return n; },
};

function monta() {
  ac = new (window.AudioContext || window.webkitAudioContext)();
  entra = ac.createGain(); entra.gain.value = 0;
  let de = entra;
  filtros = BANDAS.map((f, i) => { const b = ac.createBiquadFilter(); b.type = 'peaking'; b.frequency.value = f; b.Q.value = 1; b.gain.value = musica.curva[i]; de.connect(b); de = b; return b; });
  const tope = ac.createDynamicsCompressor(); tope.threshold.value = -10; tope.ratio.value = 6; de.connect(tope);
  volumen = ac.createGain(); volumen.gain.value = musica.vol ** 2 * 1.1; tope.connect(volumen); sale = volumen; sale.connect(ac.destination);
  analiza = ac.createAnalyser(); analiza.fftSize = 1024; analiza.smoothingTimeConstant = .78; tope.connect(analiza); datos = new Uint8Array(analiza.frequencyBinCount);
  eco = ac.createDelay(1); eco.delayTime.value = PULSO * .75; const vuelve = ac.createGain(), moja = ac.createGain(); vuelve.gain.value = .38; moja.gain.value = .32;
  eco.connect(vuelve).connect(eco); eco.connect(moja).connect(entra);
}
function voz(tipo, f, t, dura, fuerza, { ataque = .01, corte = 0, destino = entra, tiembla = 0, desafina = 0 } = {}) {
  const o = ac.createOscillator(), g = ac.createGain(); o.type = tipo; o.frequency.value = f; o.detune.value = desafina;
  if (tiembla) { const l = ac.createOscillator(), lg = ac.createGain(); l.frequency.value = 5.2; lg.gain.value = tiembla; l.connect(lg).connect(o.detune); l.start(t); l.stop(t + dura + .3); }
  g.gain.setValueAtTime(0, t); g.gain.linearRampToValueAtTime(fuerza, t + ataque); g.gain.setTargetAtTime(0, t + Math.max(dura - .1, ataque), Math.min(.25, dura / 3));
  if (corte) { const b = ac.createBiquadFilter(); b.type = 'lowpass'; b.frequency.value = corte; b.Q.value = .8; o.connect(b).connect(g); } else o.connect(g);
  g.connect(destino); o.start(t); o.stop(t + dura + 1.2);
}
let blanco;
function golpe(t, clase) {
  if (clase === 'bombo') {
    const o = ac.createOscillator(), g = ac.createGain(); o.frequency.setValueAtTime(120, t); o.frequency.exponentialRampToValueAtTime(42, t + .11);
    g.gain.setValueAtTime(.75, t); g.gain.exponentialRampToValueAtTime(.001, t + .34); o.connect(g).connect(entra); o.start(t); o.stop(t + .4); return;
  }
  if (!blanco) { blanco = ac.createBuffer(1, ac.sampleRate * .3, ac.sampleRate); const d = blanco.getChannelData(0); for (let i = 0; i < d.length; i++) d[i] = Math.random() * 2 - 1; }
  const s = ac.createBufferSource(), b = ac.createBiquadFilter(), g = ac.createGain(), caja = clase === 'caja'; s.buffer = blanco; b.type = caja ? 'bandpass' : 'highpass'; b.frequency.value = caja ? 1900 : 8200;
  g.gain.setValueAtTime(caja ? .26 : .07, t); g.gain.exponentialRampToValueAtTime(.0008, t + (caja ? .19 : .05)); s.connect(b).connect(g).connect(entra); s.start(t); s.stop(t + .3);
}
/** Deja preparadas las corcheas que vienen. */
function programa() {
  const total = COMPASES * 8;
  while (reloj + lista * PULSO / 2 < ac.currentTime + .22) {
    const n = lista % total, t = Math.max(reloj + lista * PULSO / 2, ac.currentTime), compas = n >> 3, c = n % 8, A = ACORDES[(compas >> 1) % 4], ritmo = compas >= 4 && compas < 22 && !(compas === 10 || compas === 11);
    if (n % 16 === 0) for (const m of A) for (const d of [-7, 6]) voz('sawtooth', nota(m), t, COMPAS * 2 - .1, .030, { ataque: .9, corte: 900 + (compas > 11 ? 700 : 0), desafina: d });
    if (compas > 0) { const m = A[[0, 2, 1, 3, 2, 1, 3, 2][c]] + 12; voz('triangle', nota(m), t, .22, .085, { destino: entra }); voz('sine', nota(m + 12), t, .16, .03, { destino: eco }); }
    if (compas >= 2 && (c === 0 || c === 3 || c === 6)) voz('sine', nota(A[0] - 12), t, PULSO * .9, .30, { ataque: .02 });
    if (ritmo) { if (c === 0 || c === 5) golpe(t, 'bombo'); if (c === 4) golpe(t, 'caja'); golpe(t, 'plato'); }
    if (compas >= 2 && compas < 22 && compas !== 10 && compas !== 11) {
      const paso = (compas % 2) * 4 + c / 2 + (((compas >> 1) % 2) ? 8 : 0);
      for (const [p, m, d] of MELODIA) if (Math.abs(p - paso) < .01) { voz('sine', nota(m), t, d * PULSO, .13, { ataque: .06, tiembla: 9 }); voz('triangle', nota(m), t, d * PULSO, .05, { ataque: .08, corte: 1600, destino: eco }); }
    }
    lista++;
  }
}

cada((dt) => {
  sonido.fase += dt * (musica.suena ? 1 : .25);
  if (musica.suena && ac) {
    musica.pos = Math.max(0, ac.currentTime - reloj) % DURA;
    analiza.getByteFrequencyData(datos);
    let grave = 0; for (let i = 1; i < 5; i++) grave += datos[i]; grave /= 4 * 255;
    sonido.beat += (Math.max(0, grave - .45) * 1.7 - sonido.beat) * Math.min(1, dt * 14);
    const n = musica.bandas.length;
    for (let i = 0; i < n; i++) { const a = Math.floor(1.6 * 1.21 ** i) + 1, b = Math.max(a + 1, Math.floor(1.6 * 1.21 ** (i + 1)) + 1); let m = 0; for (let j = a; j < b; j++) m = Math.max(m, datos[Math.min(j, 511)]); musica.bandas[i] = mix(musica.bandas[i], m / 255, Math.min(1, dt * 18)); }
  } else {
    sonido.beat *= Math.max(0, 1 - dt * 3);
    for (let i = 0; i < musica.bandas.length; i++) musica.bandas[i] *= Math.max(0, 1 - dt * 5);
  }
});
export const reloj_ = (s) => `${Math.floor(s / 60)}:${String(Math.floor(s % 60)).padStart(2, '0')}`;
