import { DIBUJOS } from './iconos.js';

export const EN = document.documentElement.lang === 'en';
/** El texto, en el idioma de la página. */
export const T = (es, en) => (EN ? en : es);
/** Dónde están los recursos: la página en inglés cuelga de una carpeta. */
export const RAIZ = new URL('../', import.meta.url).href;

export const $ = (q, de = document) => de.querySelector(q);
export const $$ = (q, de = document) => [...de.querySelectorAll(q)];
export const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
export const mix = (a, b, t) => a + (b - a) * t;
export const suave = (a, b, v) => { const t = clamp((v - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); };
export const QUIETO = matchMedia('(prefers-reduced-motion: reduce)').matches;

export function icono(nombre, clase = '') {
  const d = DIBUJOS[nombre] || '';
  const lleno = d[0] === '~';
  return `<svg class="i ${clase}" viewBox="0 0 24 24" aria-hidden="true" ${lleno ? '' : 'fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"'}>${lleno ? d.slice(1) : d}</svg>`;
}

export function nodo(html) {
  const t = document.createElement('template');
  t.innerHTML = html.trim();
  return t.content.firstElementChild;
}

/** Un muelle, como los de la aplicación: `pull` es lo deprisa que va y `bounce` lo que rebota. */
export class Muelle {
  constructor(v = 0, pull = 16, bounce = .18) { this.v = v; this.a = v; this.s = 0; this.pull = pull; this.bounce = bounce; }
  paso(dt) {
    if (QUIETO) { this.v = this.a; this.s = 0; return this.v; }
    const w = this.pull, c = 2 * w * (1 - this.bounce);
    for (let left = Math.min(dt, .05); left > 0; left -= .004) {
      const h = Math.min(left, .004);
      this.s += ((this.a - this.v) * w * w - this.s * c) * h;
      this.v += this.s * h;
    }
    if (Math.abs(this.a - this.v) < 1e-4 && Math.abs(this.s) < 1e-3) { this.v = this.a; this.s = 0; }
    return this.v;
  }
  ya(v) { this.v = this.a = v; this.s = 0; }
}

/** Un color como en la aplicación: tono, viveza y luz. */
export const tono = (h, s, l) => {
  const p = (n) => { const k = (n + h / 30) % 12, a = s * Math.min(l, 1 - l); return clamp(l - a * clamp(Math.min(k - 3, 9 - k), -1, 1), 0, 1); };
  return [p(0), p(8), p(4)];
};
export const rgb = (hex) => [hex >> 16 & 255, hex >> 8 & 255, hex & 255].map((v) => v / 255);
export const css = (c, a = 1) => `rgb(${c.map((v) => Math.round(v * 255)).join(' ')} / ${a})`;
export const brillo = (c) => .2126 * c[0] + .7152 * c[1] + .0722 * c[2];

export const REALCES = [[17, 1, .66], [42, 1, .62], [95, .62, .62], [158, .72, .60], [187, .90, .60], [212, 1, .66], [256, 1, .78], [318, .95, .72], [350, .95, .66], [0, 0, .96]].map((t) => tono(...t));

/** Lo que se repinta cada imagen, todo en el mismo latido. */
const tareas = new Set();
let antes = 0;
export function cada(fn) { tareas.add(fn); return () => tareas.delete(fn); }
function latido(t) {
  const dt = Math.min((t - antes) / 1000, .05) || .016;
  antes = t;
  for (const fn of tareas) fn(dt, t / 1000);
  requestAnimationFrame(latido);
}
requestAnimationFrame(latido);

/** Llama con `true` o `false` según se vea o no. */
export function visible(el, fn, margen = '80px') {
  new IntersectionObserver((e) => fn(e[e.length - 1].isIntersecting), { rootMargin: margen }).observe(el);
}

/** Arrastrar con ratón, dedo o lápiz. Si apenas se mueve, es un clic. */
export function arrastra(el, { empieza, mueve, acaba, clic }) {
  el.addEventListener('pointerdown', (e) => {
    if (e.button || e.target.closest('button,input,a,[data-suelto]') && e.target.closest('button,input,a,[data-suelto]') !== el) return;
    if (empieza?.(e) === false) return;
    const x0 = e.clientX, y0 = e.clientY; let lejos = false;
    el.setPointerCapture(e.pointerId);
    const go = (m) => { if (Math.hypot(m.clientX - x0, m.clientY - y0) > 4) lejos = true; mueve?.(m.clientX - x0, m.clientY - y0, m); };
    const fin = (m) => {
      el.removeEventListener('pointermove', go); el.removeEventListener('pointerup', fin); el.removeEventListener('pointercancel', fin);
      acaba?.(m, lejos); if (!lejos && m.type === 'pointerup') clic?.(m);
    };
    el.addEventListener('pointermove', go); el.addEventListener('pointerup', fin); el.addEventListener('pointercancel', fin);
  });
}
