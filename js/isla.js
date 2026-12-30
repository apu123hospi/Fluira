// La isla: en reposo enseña lo justo, y al acercarse se abre con sus partes.
import { T, $, $$, icono, nodo, Muelle, cada, clamp, mix, suave, QUIETO } from './util.js';
import { piel, tinta, fps } from './cristal.js';
import { musica, reloj_, DURA } from './musica.js';
import { hora } from './barra.js';
import { caratula, sol, nubes, lluvia, onda } from './dibujos.js';
import { mandos, reproductor, deslizador } from './menus.js';

export const ISLAS = [
  ['Fluira', 'Fluira', 'capsula', {}], ['Isla negra', 'Black island', 'capsula', { tone: [0, 0, 0], cover: 1 }], ['Muesca', 'Notch', 'muesca', { tone: [0, 0, 0], cover: 1, accent: [42, 1, .62] }],
  ['Cristal líquido', 'Liquid glass', 'capsula', { accent: [360, 0, .96], liquid: {} }], ['Gota', 'Drop', 'gota', { tone: [215, .74, .16], cover: .1, accent: [190, 1, .65] }],
  ['Burbujas', 'Bubbles', 'burbujas', { tone: [218, .2, .08], cover: .1, accent: [158, .72, .6] }], ['Aurora', 'Aurora', 'capsula', { tone: [272, .6, .32], to: [173, .66, .3], cover: .45, accent: [163, .85, .78] }],
  ['Neón', 'Neon', 'capsula', { tone: [240, .26, .04], cover: .7, accent: [304, 1, .62] }, 1], ['Entrada', 'Ticket', 'cuadro', { tone: [42, .74, .87], cover: .8, accent: [17, .88, .4] }], ['Píxel', 'Pixel', 'pixel', { tone: [240, .37, .17], cover: 1, accent: [47, 1, .62] }],
  ['Hilo', 'Thread', 'hilo', { tone: [240, .08, .07], cover: .4, accent: [158, .72, .6] }], ['Atardecer', 'Sunset', 'muesca', { tone: [304, .51, .2], to: [12, .9, .56], cover: .55, accent: [38, 1, .85] }], ['Papel', 'Paper', 'capsula', { tone: [45, .33, .98], cover: .9, accent: [216, 1, .52] }],
].map(([es, en, forma, pinta, neon]) => ({ nombre: T(es, en), forma, pinta, neon: neon || 0 }));

const PARTES = [['inicio', 'grid-2x2', 'Inicio', 'Home', 268], ['musica', 'music', 'Música', 'Music', 214], ['mandos', 'settings-2', 'Ajustes', 'Controls', 268], ['temporizador', 'timer', 'Temporizador', 'Timer', 226], ['agua', 'glass-water', 'Agua', 'Water', 226], ['rendimiento', 'activity', 'Rendimiento', 'Performance', 262], ['tiempo', 'cloud-sun', 'El tiempo', 'Weather', 262]];
/** Lo que comparten la isla y los widgets. */
export const vida = { vasos: 5, oyentes: new Set(), bebe(n) { this.vasos = clamp(n, 0, 8); for (const f of this.oyentes) f(); }, queda: 0, total: 300, corre: false };
cada((dt) => { if (vida.corre) { vida.queda -= dt; if (vida.queda <= 0) { vida.queda = 0; vida.corre = false; } } });
const anillo = (v) => `<svg class="anillo" viewBox="0 0 36 36"><circle cx="18" cy="18" r="15.500"/><circle class="v" cx="18" cy="18" r="15.500" pathLength="100" stroke-dasharray="${v} 100"/></svg>`;
const DIBUJA = {
  inicio: () => `<div class="p-inicio"><div class="ahora"><b class="h">${hora()}</b><small>${new Date().toLocaleDateString(T('es-ES', 'en-GB'), { weekday: 'long', day: 'numeric', month: 'long' })}</small><span>${sol()} 13° ${T('Soleado', 'Sunny')}</span></div>
    <div class="losa song">${caratula()}<div><b>${T('Olas de cristal', 'Waves of glass')}</b><small>${T('Marea Alta', 'High Tide')}</small></div>${mandos()}</div>
    <div class="losas"><button type="button" class="losa" data-ir="temporizador"><i>${anillo(vida.queda / vida.total * 100)}${icono('timer')}</i><b>${vida.queda ? reloj_(vida.queda) : '5:00'}</b><small>${T('Tiempo', 'Timer')}</small></button><button type="button" class="losa" data-ir="agua"><i>${anillo(vida.vasos / 8 * 100)}${icono('droplet')}</i><b>${vida.vasos}/8</b><small>${T('Vasos', 'Glasses')}</small></button><button type="button" class="losa" data-ir="rendimiento"><i>${anillo(100)}${icono('gauge')}</i><b class="fps">60</b><small>FPS</small></button></div></div>`,
  musica: () => `<div class="p-musica">${caratula()}<div><header><p><b>${T('Olas de cristal', 'Waves of glass')}</b><small>${T('Marea Alta', 'High Tide')}</small></p>${onda()}</header><div class="pista"></div><p class="tiempos"><span class="va">${reloj_(musica.pos)}</span><span>${reloj_(DURA)}</span></p>${mandos()}</div></div>`,
  mandos: () => `<div class="p-mandos"><label class="gordo">${icono('volume-2')}${deslizador('isla-vol', Math.round(musica.vol * 100), T('Volumen', 'Volume'))}</label><label class="gordo">${icono('sun')}${deslizador('isla-luz', 100, T('Brillo', 'Brightness'))}</label>${[['wifi', 'Wi-Fi', 1], ['bluetooth', 'Bluetooth', 1], ['sun-moon', T('Modo oscuro', 'Dark mode'), 1], ['mic-off', T('Micrófono', 'Microphone'), 0], ['coffee', T('Despierto', 'Stay awake'), 0], ['bell', T('Avisos', 'Alerts'), 1], ['lock', T('Bloquear', 'Lock'), 0], ['camera', T('Captura', 'Screenshot'), 0]].map(([i, n, v]) => `<button type="button" class="losa" aria-pressed="${!!v}">${icono(i)}<small>${n}</small></button>`).join('')}</div>`,
  temporizador: () => `<div class="p-tiempo"><div class="gran">${anillo(vida.queda / vida.total * 100)}<b class="queda">${reloj_(vida.queda || vida.total)}</b></div><div><p>${[1, 5, 15, 25].map((m) => `<button type="button" class="chapa" data-min="${m}">${m} min</button>`).join('')}</p><button type="button" class="chapa llena" data-crono>${vida.corre ? T('Parar', 'Pause') : T('Empezar', 'Start')}</button></div></div>`,
  agua: () => `<div class="p-agua"><div><b>${vida.vasos}</b><small>${T('de 8 vasos', 'of 8 glasses')}</small></div><p>${Array.from({ length: 8 }, (_, i) => `<button type="button" data-vaso="${i + 1}" class="vaso${i < vida.vasos ? ' lleno' : ''}" aria-label="${i + 1} ${T('vasos', 'glasses')}"><i></i></button>`).join('')}</p></div>`,
  rendimiento: () => `<div class="p-rend">${[['gauge', 'FPS', 'fps'], ['cpu', T('Hilos del procesador', 'CPU threads'), 'hilos'], ['monitor', T('Tu ventana', 'Your window'), 'ven']].map(([i, n, c]) => `<div class="losa"><small>${icono(i)}${n}</small><b class="${c}">&nbsp;</b><canvas width="180" height="40" data-g="${c}"></canvas></div>`).join('')}<p>${T('Lo mide tu navegador ahora mismo. Fluira enseña 20 medidas: temperaturas, consumo, memoria…', 'Your browser is measuring this right now. Fluira shows 20 readings: temperatures, power, memory…')}</p></div>`,
  tiempo: () => `<div class="p-clima"><header>${sol()}<b>13°</b><p><b>Alicante</b><small>${T('Soleado · Sensación 12°', 'Sunny · Feels like 12°')}</small></p><p class="mas"><small>${icono('droplets')}58 %</small><small>${icono('arrow-up')}12 km/h</small></p></header><div>${[['11', sol, 14], ['13', nubes, 16], ['15', nubes, 17], ['17', lluvia, 16], ['19', lluvia, 14], ['21', nubes, 12]].map(([h, d, g]) => `<span><small>${h}</small>${d()}<b>${g}°</b></span>`).join('')}</div></div>`,
};

export class Isla {
  constructor(escena, { capa = 0, modelo = 0, y = 14, fija = false } = {}) {
    Object.assign(this, { escena, y, fija, parte: 'inicio', dentro: false });
    this.el = nodo(`<div class="isla" tabindex="0" role="group" aria-label="${T('La isla. Ábrela con Intro', 'The island. Press Enter to open it')}"><div class="reposo">${caratula()}<b class="h">${hora()}</b><span>${sol()}13°</span><span class="bat">${icono('bell')}2</span>${onda()}</div>
      <div class="abierta"><nav>${PARTES.map(([id, i, es, en]) => `<button type="button" data-ir="${id}" aria-label="${T(es, en)}">${icono(i)}<span>${T(es, en)}</span></button>`).join('')}</nav><div class="parte"></div></div></div>`);
    escena.el.append(this.el);
    this.w = new Muelle(300, 15, .24); this.h = new Muelle(46, 15, .24); this.a = new Muelle(0, 15, .1); this.oy = new Muelle(y, 15, .1); this.r = new Muelle(23, 15, .1);
    this.g = escena.grupo({ capa, upside: -1 }); this.pon(modelo); this.ve('inicio');
    reproductor(this.el);
    const abre = () => { clearTimeout(this.t); this.abierta = true; }, cierra = (s = 380) => { clearTimeout(this.t); if (!this.fija) this.t = setTimeout(() => { this.abierta = false; }, s); };
    this.el.addEventListener('pointerenter', (e) => { if (e.pointerType === 'mouse') { clearTimeout(this.t); this.t = setTimeout(abre, 90); } }); this.el.addEventListener('pointerleave', (e) => e.pointerType === 'mouse' && cierra());
    this.el.addEventListener('click', (e) => {
      const era = this.abierta; if (!era) { abre(); if (!e.target.closest('.abierta')) return; }
      const q = (s) => e.target.closest(s), ir = q('[data-ir]'), v = q('[data-vaso]'), m = q('[data-min]');
      if (ir) this.ve(ir.dataset.ir); else if (v) { vida.bebe(+v.dataset.vaso === vida.vasos ? vida.vasos - 1 : +v.dataset.vaso); } else if (m) { vida.total = vida.queda = m.dataset.min * 60; vida.corre = true; this.ve(this.parte); }
      else if (q('[data-crono]')) { if (!vida.queda) vida.queda = vida.total; vida.corre = !vida.corre; this.ve(this.parte); } else if (q('[aria-pressed]')) { const b = q('[aria-pressed]'); b.setAttribute('aria-pressed', b.getAttribute('aria-pressed') !== 'true'); }
    });
    this.el.addEventListener('keydown', (e) => { if (e.target === this.el && (e.key === 'Enter' || e.key === ' ')) { e.preventDefault(); abre(); } if (e.key === 'Escape') cierra(0); });
    this.el.addEventListener('input', (e) => { if (e.target.id === 'isla-vol') musica.volumen(e.target.value / 100); if (e.target.id === 'isla-luz') this.escena.el.style.setProperty('--luz', .35 + e.target.value / 100 * .65); });
    addEventListener('pointerdown', (e) => { if (this.abierta && !this.fija && !this.el.contains(e.target)) this.abierta = false; });
    vida.oyentes.add(() => this.parte === 'agua' && this.ve('agua')); escena.cada((dt) => this.paso(dt)); this.graf = { fps: [] };
  }
  pon(i) { this.modelo = typeof i === 'number' ? ISLAS[i] : i; this.piel = piel(this.modelo.pinta); this.g.piel = this.piel; tinta(this.el, this.piel); this.el.dataset.forma = this.modelo.forma; }
  ve(id) { this.parte = id; $('.parte', this.el).innerHTML = DIBUJA[id](); for (const b of $$('nav button', this.el)) b.classList.toggle('esta', b.dataset.ir === id); this.alto = 78 + ($('.parte', this.el).offsetHeight || PARTES.find((p) => p[0] === id)[4] - 54); for (const b of $$('.parte [data-m=toca]', this.el)) b.innerHTML = icono(musica.suena ? 'pause' : 'play'); for (const p of $$('.pista', this.el)) p.style.setProperty('--va', musica.pos / DURA); }
  paso(dt) {
    const W = this.escena.w, f = this.modelo.forma, ab = this.abierta, pegada = f === 'muesca', hilo = f === 'hilo' && !ab;
    const reposo = Math.min(W < 480 ? 268 : 304, W - 30);
    this.w.a = ab ? Math.min(560, W - 20) : hilo ? 190 : reposo; this.h.a = ab ? this.alto : hilo ? 8 : 46; this.a.a = ab ? 1 : 0; this.oy.a = pegada ? 0 : this.y; this.r.a = f === 'pixel' ? 0 : f === 'cuadro' ? 12 : ab ? 32 : pegada ? 20 : 23;
    const w = this.w.paso(dt), h = Math.max(this.h.paso(dt), 4), a = clamp(this.a.paso(dt), 0, 1), y = this.oy.paso(dt), r = this.r.paso(dt), x = W / 2 - w / 2, g = this.g;
    g.neon = mix(g.neon, this.modelo.neon, Math.min(1, dt * 6)); g.melt = .01;
    if (f === 'burbujas' && a < .98) {
      // Se separa en burbujas, y al abrirse se juntan.
      const s = 1 - suave(0, .6, a), hs = 46, tr = [[0, 46], [54, 78], [140, 92], [w - 46, 46]];
      g.melt = 26 * (1 - Math.abs(s * 2 - 1)) + .01; g.shapes = tr.map(([dx, ww], i) => ({ x: mix(x, x + dx, s), y, w: mix(w, i === 2 ? w - 46 - 8 - 140 : ww, s), h, r: Math.min(r, h / 2) }));
    } else {
      g.shapes = [{ x, y: pegada ? y - 40 : y, w, h: pegada ? h + 40 : h, r: Math.min(r, (pegada ? h + 40 : h) / 2) }];
      if (f === 'gota') { const t = performance.now() / 1000, c = 1 - a, k = 13 * c + .01; g.melt = 22 * c + .01; g.shapes.push({ x: W / 2 - k, y: y + h - k * 1.5 + (QUIETO ? 6 : 6 + 5 * Math.sin(t * 1.7)) * c, w: k * 2, h: k * 2, r: k }); }
    }
    g.alone = g.shapes.length;
    const e = this.escena.raton, en = e && e[0] > x && e[0] < x + w && e[1] < y + h && e[1] > y; this.luz = mix(this.luz || 0, en ? 1 : 0, Math.min(1, dt * 8)); g.hover = e ? { x: e[0], y: e[1], rise: 0, wide: 1, lit: this.luz } : { x: this.g.hover?.x || 0, y: this.g.hover?.y || 0, rise: 0, wide: 1, lit: this.luz };
    const s = this.el.style; s.transform = `translate3d(${x}px,${y}px,0)`; s.width = w + 'px'; s.height = h + 'px'; s.setProperty('--an', Math.min(560, W - 20) + 'px'); s.setProperty('--ab', a.toFixed(3)); s.borderRadius = Math.min(r, h / 2) + 'px'; this.el.classList.toggle('si', a > .5);
    // Lo que cambia solo.
    this.tic = (this.tic || 0) + dt; if (this.tic < .12) return; this.tic = 0;
    for (const b of $$('b.h', this.el)) if (b.textContent !== hora()) b.textContent = hora();
    if (!ab) return;
    this.alto = 70 + $('.parte', this.el).offsetHeight;
    for (const b of $$('.fps', this.el)) b.textContent = Math.round(fps);
    if (this.parte === 'temporizador') { $('.queda', this.el).textContent = reloj_(Math.ceil(vida.queda || vida.total)); $('.anillo .v', this.el).setAttribute('stroke-dasharray', `${vida.queda / vida.total * 100} 100`); }
    if (this.parte === 'rendimiento') {
      this.graf.fps.push(fps); if (this.graf.fps.length > 45) this.graf.fps.shift(); $('.hilos', this.el).textContent = navigator.hardwareConcurrency || '—'; $('.ven', this.el).textContent = `${innerWidth} × ${innerHeight}`;
      const c = $('canvas[data-g=fps]', this.el), x = c.getContext('2d'), max = Math.max(60, ...this.graf.fps); x.clearRect(0, 0, 180, 40); x.fillStyle = getComputedStyle(this.el).getPropertyValue('--realce'); this.graf.fps.forEach((v, i) => { const k = v / max * 36; x.globalAlpha = i > 42 ? 1 : .55; x.fillRect(i * 4, 40 - k, 3, k); });
    }
  }
}
