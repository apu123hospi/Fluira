// Las mascotas de Fluira: las ha dibujado su propio motor, pose a pose. Aquí andan, se cogen, comen y se duermen.
import { T, nodo, cada, clamp, RAIZ, QUIETO, arrastra } from './util.js';

export const ANIMALES = [['gato', 'Gato', 'Cat'], ['shiba', 'Shiba', 'Shiba'], ['zorro', 'Zorro', 'Fox'], ['capibara', 'Capibara', 'Capybara'], ['panda', 'Panda', 'Panda'], ['ajolote', 'Ajolote', 'Axolotl'], ['dragon', 'Dragón', 'Dragon'], ['pinguino', 'Pingüino', 'Penguin'], ['rana', 'Rana', 'Frog'], ['fantasma', 'Fantasma', 'Ghost']].map(([id, es, en]) => ({ id, nombre: T(es, en) }));
const HACE = { anda: [0, 8, 11], sienta: [8, 8, 5], feliz: [16, 4, 7], come: [20, 4, 6], duerme: [24, 4, 2], cuelga: [28, 4, 6] };
const W = 120, H = 104, PIE = 93;

export class Mascota {
  /** `suelos()` da lo que se puede pisar: [x, y, ancho, id?]. */
  constructor(caja, animal, suelos, { escala = 1, x = 80, y = null } = {}) {
    Object.assign(this, { caja, suelos, k: escala, x, y: y ?? 0, vx: 0, vy: 0, hace: 'sienta', dura: 1.5, t: 0, mira: Math.random() < .5 ? -1 : 1, suelo: null });
    this.el = nodo(`<div class="mascota" role="button" tabindex="0"><i></i></div>`); this.i = this.el.firstElementChild; caja.append(this.el); this.pon(animal);
    arrastra(this.el, {
      empieza: () => { this.cogida = true; this.ox = this.x; this.oy = this.y; this.vx = this.vy = 0; this.rastro = []; },
      mueve: (dx, dy, e) => { this.x = this.ox + dx; this.y = this.oy + dy; this.rastro.push([performance.now(), this.x, this.y]); },
      acaba: (e, lejos) => { this.cogida = false; const n = performance.now(), r = this.rastro.filter((p) => n - p[0] < 110); if (lejos && r.length > 1) { const a = r[0], b = r.at(-1), s = Math.max(.016, (b[0] - a[0]) / 1000); this.vx = clamp((b[1] - a[1]) / s, -900, 900); this.vy = clamp((b[2] - a[2]) / s, -1000, 900); } },
      clic: () => this.acaricia(),
    });
    this.el.addEventListener('keydown', (e) => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); this.acaricia(); } });
  }
  pon(a) { this.animal = a; const m = ANIMALES.find((n) => n.id === a); this.el.setAttribute('aria-label', `${m.nombre}. ${T('Acaríciala', 'Pet it')}`); this.i.style.backgroundImage = `url(${RAIZ}assets/mascotas/${a}.webp)`; }
  acaricia() { this.haz('feliz', 2.2); this.meta = null; for (let i = 0; i < 4; i++) this.suelta('heart', i); }
  suelta(q, i = 0) { const c = nodo(`<span class="chispa" style="left:${this.x + (Math.random() - .5) * 40}px;top:${this.y - 60 * this.k}px;--d:${i * .11}s;--x:${(Math.random() - .5) * 46}px">${q === 'heart' ? '<svg viewBox="0 0 24 24"><path fill="#ff6f91" d="M12 21C5 15 2 12 2 8a5 5 0 0 1 10-2 5 5 0 0 1 10 2c0 4-3 7-10 13z"/></svg>' : 'z'}</span>`); this.caja.append(c); setTimeout(() => c.remove(), 1900); }
  haz(q, s) { this.hace = q; this.dura = s; this.t = 0; }
  paso(dt) {
    this.t += dt; const S = this.suelos();
    if (this.cogida) this.hace = 'cuelga';
    else {
      const bajo = S.filter(([x, y, w]) => this.x > x - 4 && this.x < x + w + 4 && y >= this.y - 14 - Math.max(0, this.vy * dt)).sort((a, b) => a[1] - b[1])[0], piso = bajo ? bajo[1] : this.caja.clientHeight;
      if (this.y < piso - 1.5 || this.vy < 0) {
        this.vy += 2100 * dt; this.x += this.vx * dt; this.vx *= Math.exp(-dt * .8); this.y += this.vy * dt; this.hace = 'cuelga';
        if (this.y >= piso && this.vy > 0) { this.y = piso; this.vx = this.vy = 0; this.haz('sienta', .7 + Math.random()); }
      } else {
        this.y = piso; const [x0, , w0] = bajo || [0, 0, this.caja.clientWidth], m = Math.min(26 * this.k, w0 / 3);
        const comida = this.busca?.(this);
        if (comida && this.hace !== 'feliz' && this.hace !== 'come') { const d = comida.x - this.x; if (Math.abs(d) > 30 * this.k) { this.mira = Math.sign(d); this.haz('anda', .4); this.corre = 1.7; } else if (Math.abs(comida.y - this.y) < 30) { this.mira = Math.sign(d) || 1; this.haz('come', 2); comida.come(); } } else if (this.t > this.dura) {
          this.corre = 1; const r = Math.random();
          if (this.hace === 'come') this.acaricia(); else if (this.hace !== 'anda' && r < .62 && !QUIETO) { this.haz('anda', 1.5 + Math.random() * 4); if (Math.random() < .5) this.mira *= -1; } else if (r < .74) this.haz('duerme', 5 + Math.random() * 5); else this.haz('sienta', 2 + Math.random() * 3);
        }
        if (this.hace === 'anda') { this.x += this.mira * 42 * this.k * (this.corre || 1) * dt; if (this.x < x0 + m) { this.x = Math.max(this.x, x0 + m - 2); this.mira = 1; } if (this.x > x0 + w0 - m) { this.x = Math.min(this.x, x0 + w0 - m + 2); if (!this.salta || Math.random() < .5) this.mira = -1; } }
        if (this.hace === 'duerme' && (this.zz = (this.zz || 0) + dt) > 1.4) { this.zz = 0; this.suelta('z'); }
      }
    }
    this.x = clamp(this.x, 10, this.caja.clientWidth - 10); if (this.y > this.caja.clientHeight + 200) this.y = 0;
    const [de, n, v] = HACE[this.hace], q = de + (QUIETO ? 0 : Math.floor(this.t * v * (this.hace === 'anda' ? this.corre || 1 : 1)) % n);
    this.i.style.backgroundPosition = `${-(q % 8) * W}px ${-(q >> 3) * H}px`;
    const alza = this.cogida ? 34 : 0; this.el.style.transform = `translate3d(${(this.x - W / 2).toFixed(1)}px,${(this.y - PIE + alza).toFixed(1)}px,0) scale(${this.k * this.mira},${this.k})`;
  }
}
