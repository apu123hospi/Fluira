// La barra: sus modelos son los de la aplicación (`look.rs`), con sus medidas y sus colores.
import { T, EN, $, icono, nodo, Muelle, cada, clamp, mix, suave, css, rgb, REALCES, QUIETO } from './util.js';
import { piel, tinta } from './cristal.js';
import { musica } from './musica.js';

const suelta = (height, icon, gap, mas = {}) => ({ wide: 1, height, icon, gap, radius: height / 2, margin: 12, pieces: 'una', mark: 'raya', ...mas });
const junta = (height, radius, icon, gap, margin, mas = {}) => ({ wide: 0, height, icon, gap, radius, margin, pieces: 'una', mark: 'raya', ...mas });
export const BARRAS = [
  ['Fluira', 'Fluira', junta(76, 28, 46, 18, 14), {}],
  ['Cristal líquido', 'Liquid glass', suelta(64, 36, 16, { mark: 'brillo' }), { accent: [360, 0, .96], liquid: {} }],
  ['Muelle', 'Dock', junta(68, 23, 46, 10, 10, { mark: 'punto' }), { tone: [230, .2, .96], cover: -.25, accent: [212, .75, .43] }],
  ['Cristal', 'Glass', junta(74, 31, 48, 10, 12, { mark: 'punto' }), { material: 'agua', accent: [212, 1, .66] }],
  ['Una sola mano', 'One hand', junta(78, 32, 44, 20, 20, { tinted: 1 }), { tone: [240, .1, .99], cover: .2, accent: [211, 1, .5] }],
  ['Flotante', 'Floating', suelta(58, 30, 18, { mark: 'punto', tinted: 1 }), { tone: [240, .16, .1], cover: .15, accent: [256, 1, .78] }],
  ['Material', 'Material', suelta(62, 30, 20, { mark: 'caja', tinted: 1 }), { tone: [257, .1, .17], cover: .55, accent: [256, 1, .87] }],
  ['Neón', 'Neon', suelta(58, 30, 18, { radius: 16, mark: 'brillo', tinted: 1 }), { tone: [240, .24, .05], cover: .6, accent: [184, 1, .5] }],
  ['Atardecer', 'Sunset', suelta(58, 30, 18, { radius: 20, mark: 'punto', tinted: 1 }), { tone: [12, .86, .56], to: [264, .8, .46], cover: .45, accent: [50, 1, .71] }],
  ['Islas', 'Islands', suelta(56, 30, 16, { pieces: 'islas', mark: 'punto', tinted: 1 }), { tone: [240, .1, .07], cover: .1, accent: [158, .72, .6] }],
  ['Rosal', 'Rose', suelta(52, 28, 16, { pieces: 'islas', radius: 16, mark: 'punto', tinted: 1 }), { tone: [249, .22, .12], cover: .7, accent: [2, .55, .83] }],
  ['Pastillas', 'Pills', suelta(48, 26, 14, { pieces: 'pastillas', tinted: 1 }), { tone: [240, .1, .98], cover: .6, accent: [252, .55, .52] }],
  ['Burbujas', 'Bubbles', junta(62, 31, 30, 22, 14, { pieces: 'pastillas', mark: 'brillo', tinted: 1, plates: 1 }), { tone: [208, .8, .42], cover: -.45, accent: [206, 1, .87] }],
  ['Squircle', 'Squircle', junta(60, 19, 30, 20, 12, { pieces: 'pastillas', mark: 'punto', tinted: 1, plates: 1 }), { tone: [240, .07, .16], cover: .2, accent: [17, 1, .66] }],
  ['Terminal', 'Terminal', { ...suelta(40, 20, 14, { mark: 'ancha', tinted: 1 }), left: 1, top: 1, radius: 0, margin: 0 }, { tone: [120, .16, .05], cover: .85, accent: [129, 1, .77] }],
].map(([es, en, forma, pinta]) => ({ nombre: T(es, en), forma, pinta }));

export const APPS = [
  ['archivos', 'folder-open', 'Archivos', 'Files', '#ffd25e', '#e59a1f'], ['web', 'globe', 'Navegador', 'Browser', '#66b7ff', '#2467e0'], ['juegos', 'gamepad-2', 'Juegos', 'Games', '#ffa267', '#df5a20'],
  ['chat', 'message-circle', 'Llamada', 'Call', '#8f95ff', '#4b50d8'], ['musica', 'music', 'Música', 'Music', '#ff7fae', '#cf2f68'], ['codigo', 'terminal', 'Código', 'Code', '#4fd2bb', '#13806f'],
  ['fotos', 'image', 'Fotos', 'Photos', '#c79bff', '#7a43d6'], ['notas', 'file', 'Notas', 'Notes', '#8fdc86', '#2f8f45'],
];
export const app = ([id, ic, es, en, a, b]) => `<span class="app" style="--a:${a};--b:${b}">${icono(ic)}</span>`;
const LOGO = `<span class="app marca"><svg viewBox="0 0 24 24"><rect x="7" y="4.500" width="10" height="5" rx="2.500"/><rect x="2.500" y="13.500" width="19" height="7" rx="3.500"/></svg></span>`;
const DIAS = EN ? ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'] : ['dom', 'lun', 'mar', 'mié', 'jue', 'vie', 'sáb'];
const MESES = EN ? ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'] : ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sept', 'oct', 'nov', 'dic'];
export const hora = (d = new Date()) => `${d.getHours()}:${String(d.getMinutes()).padStart(2, '0')}`;
export const dia = (d = new Date()) => `${DIAS[d.getDay()]} ${d.getDate()} ${MESES[d.getMonth()]}`;

/** La gota de debajo del ratón (`motion.rs`): sale con un muelle, corre detrás del ratón y se inclina con la prisa. */
class Gota {
  constructor() { Object.assign(this, { rise: 0, push: 0, x: 0, drift: 0, speed: 0, last: 0 }); }
  paso(dt, x) {
    if (x != null) { if (this.rise < .02) { this.x = x; this.drift = this.speed = 0; } this.last = x; }
    const [goal, k, b] = x != null ? [1, 230, .58] : [0, 150, .86], c = 2 * b * Math.sqrt(k);
    for (let l = Math.min(dt, .05); l > 0; l -= .004) {
      const h = Math.min(l, .004); this.push += ((goal - this.rise) * k - this.push * c) * h; this.rise += this.push * h;
      this.drift += ((this.last - this.x) * 900 - this.drift * 57) * h; this.x += this.drift * h; this.speed += (this.drift - this.speed) * Math.min(1, h * 22);
    }
    if (this.rise < 0) { this.rise = 0; this.push = Math.max(0, this.push); }
  }
  hover(y, s) { const lean = clamp(this.speed / 1500, -1, 1); return { x: this.x, y, rise: 9 * this.rise * (1 - .28 * Math.abs(lean)) * s, wide: 34 * (1 + .55 * Math.abs(lean)) * Math.max(s, .7) * 1.25, lean: lean * .55, lit: clamp(this.rise, 0, 1) }; }
}

export class Barra {
  constructor(escena, { capa = 0, menus = {}, abiertas = ['archivos', 'web', 'musica'], modelo = 0, olas = false, abajo = false } = {}) {
    Object.assign(this, { escena, abajo, menus, olas, crece: true, gota: new Gota(), cartas: new Map(), extra: null, abiertas: new Set(abiertas), activa: 'web' });
    this.caja = nodo('<div class="barra"></div>'); escena.el.append(this.caja);
    const cosa = (id, clase, dentro, nombre) => { const b = nodo(`<button type="button" class="${clase}" data-id="${id}" aria-label="${nombre}"><i>${dentro}</i></button>`); this.caja.append(b); return { id, b, i: b.firstElementChild, x: new Muelle(0, 15, .12), salto: new Muelle(0, 20, .7) }; };
    this.cosas = [cosa('inicio', 'pieza', LOGO, T('Inicio', 'Start')), ...APPS.slice(0, 6).map((a) => cosa(a[0], 'pieza prog', app(a) + '<u></u>', T(a[2], a[3]))),
      cosa('red', 'chico', icono('wifi'), 'Wi-Fi'), cosa('volumen', 'chico', icono('volume-2'), T('Volumen', 'Volume')), cosa('hora', 'hora', `<b>${hora()}</b><small>${dia()}</small>`, T('La hora y el calendario', 'Time and calendar'))];
    this.raya = nodo('<div class="separa"></div>'); this.caja.append(this.raya);
    this.m = Object.fromEntries(['height', 'icon', 'gap', 'radius', 'margin', 'y', 'junto', 'raya'].map((k) => [k, new Muelle(0, 15, .16)]));
    this.trozos = [0, 1, 2, 3].map(() => ({ x: new Muelle(0, 14, .14), w: new Muelle(0, 14, .14) }));
    this.g = escena.grupo({ capa }); this.pon(modelo, true);
    this.caja.addEventListener('click', (e) => { const b = e.target.closest('button'); if (b) this.pulsa(b.dataset.id); });
    addEventListener('keydown', (e) => { if (e.key === 'Escape') this.cierra(); });
    addEventListener('pointerdown', (e) => { if (!e.target.closest?.('.carta,.barra')) this.cierra(); });
    escena.cada((dt) => this.paso(dt));
    setInterval(() => { const h = this.cosas.at(-1).b; $('b', h).textContent = hora(); $('small', h).textContent = dia(); }, 5000);
  }
  /** Pone un modelo, o uno con cosas cambiadas. */
  pon(modelo, ya = false) {
    const m = typeof modelo === 'number' ? BARRAS[modelo] : modelo;
    this.modelo = m; this.forma = { ...m.forma }; if (this.abajo) this.forma.top = 0; this.pinta(m.pinta);
    this.morph = ya ? 0 : 1; this.coloca(ya);
  }
  pinta(p) {
    this.pintura = p; this.nueva = piel(p); if (!this.g.piel) this.g.piel = { ...this.nueva };
    this.de = { ...this.g.piel, end: this.g.piel.end || this.g.piel.body }; this.tinte = 0; tinta(this.caja, this.nueva); for (const c of this.cartas.values()) tinta(c.el, this.pielCarta());
    this.caja.dataset.mark = this.forma?.mark || 'raya';
  }
  pielCarta() { const s = this.nueva; return s; }
  cambia(k, v) { this.forma[k] = v; this.coloca(); }
  coloca(ya) {
    const f = this.forma, W = this.escena.w, H = this.escena.h; if (!W) return;
    const estrecho = W < 720, wide = f.wide && !estrecho, chicos = estrecho ? [] : ['red', 'volumen'], small = 22;
    const progs = estrecho ? (W < 430 ? 4 : 5) : 6, horaW = wide ? 128 : 74, sep = 8, uno = f.pieces === 'una', pads = f.pieces === 'pastillas';
    this.ancha = wide;
    const forma = (s) => {
      const icon = f.icon * s, gap = f.gap * s, h = f.height * s, pad = Math.max(8 * s, (h - icon) / 2 + (uno ? 6 : 3) * s), r = f.radius;
      const g1 = progs * icon + (progs - 1) * gap, g2 = chicos.length ? chicos.length * small + (chicos.length - 1) * 14 : 0, g3 = horaW * Math.min(1, .55 + s * .45);
      const a = pads ? pad * 2 + sep : gap, b = uno ? gap + 16 * s : pad * 2 + sep, c = !g2 ? 0 : pads ? pad * 2 + sep : 18 * s;
      return { icon, gap, h, pad, g1, g2, g3, a, b, c, izq: icon + a + g1, der: g2 + c + g3, total: pad * 2 + icon + a + g1 + b + g2 + c + g3 };
    };
    let s = 1, L = forma(1);
    const cabe = W - (estrecho ? 20 : 24 + f.margin); if (L.total > cabe) { s = cabe / L.total; L = forma(s); if (L.total > cabe) L = forma(s *= cabe / L.total); }
    this.s = s;
    let x0, xd; // dónde empieza Inicio, y dónde acaba la hora
    if (wide) { x0 = f.left ? f.margin + L.pad : W / 2 - L.izq / 2; xd = W - f.margin - L.pad; x0 = Math.min(x0, xd - L.der - L.b - L.izq); } else { x0 = (W - L.total) / 2 + L.pad; xd = x0 + L.total - L.pad * 2; }
    const pos = {}, trozo = [];
    pos.inicio = x0 + L.icon / 2; const x1 = x0 + L.icon + L.a; APPS.slice(0, 6).forEach((a, i) => { pos[a[0]] = i < progs ? x1 + L.icon / 2 + i * (L.icon + L.gap) : null; });
    const x3 = xd - L.g3, x2 = x3 - L.c - L.g2; ['red', 'volumen'].forEach((id) => { const i = chicos.indexOf(id); pos[id] = i < 0 ? null : x2 + small / 2 + i * (small + 14); }); pos.hora = x3 + L.g3 / 2;
    const P = L.pad, todo = wide ? [f.margin, W - 2 * f.margin] : [x0 - P, xd - x0 + 2 * P], A = [x0 - P, L.izq + 2 * P], B = [(L.g2 ? x2 : x3) - P, L.der + 2 * P];
    if (uno) trozo.push(todo, todo, todo, todo); else if (!pads) trozo.push(A, A, B, B);
    else trozo.push([x0 - P, L.icon + 2 * P], [x1 - P, L.g1 + 2 * P], L.g2 ? [x2 - P, L.g2 + 2 * P] : [x3 - P, L.g3 + 2 * P], [x3 - P, L.g3 + 2 * P]);
    const pone = (m, v) => (ya ? m.ya(v) : (m.a = v));
    trozo.forEach(([x, w], i) => { pone(this.trozos[i].x, x); pone(this.trozos[i].w, w); });
    for (const c of this.cosas) { const x = pos[c.id]; c.b.hidden = x == null; if (x != null) pone(c.x, x); }
    pone(this.m.height, L.h); pone(this.m.icon, L.icon); pone(this.m.gap, L.gap); pone(this.m.radius, f.radius * (f.radius > 40 ? 1 : s)); pone(this.m.margin, f.margin);
    pone(this.m.y, f.top ? f.margin : H - f.margin - L.h - (estrecho && f.margin ? 0 : 0)); pone(this.m.junto, wide ? 1 : 0); pone(this.m.raya, uno && L.g2 ? 1 : 0);
    this.rayaX = (x1 + L.g1 + (L.g2 ? x2 : x3)) / 2; this.g.upside = f.top ? -1 : 1;
    this.caja.classList.toggle('enlinea', !!wide); this.caja.classList.toggle('placas', !!f.plates); this.caja.classList.toggle('tintada', !!f.tinted); this.caja.dataset.mark = f.mark;
    this.W = W; this.H = H;
  }
  pulsa(id) {
    const c = this.cosas.find((c) => c.id === id); if (c) c.salto.s += 9;
    if (this.menus[id]) { this.abre(id); return; }
    if (id === 'red') { this.sinred = !this.sinred; c.i.innerHTML = icono(this.sinred ? 'x' : 'wifi'); return; }
    if (APPS.some((a) => a[0] === id)) { if (this.activa === id) { this.abiertas.delete(id); this.activa = null; } else { this.abiertas.add(id); this.activa = id; } }
    this.cierra(); this.alPulsar?.(id);
  }
  abre(id) {
    const ya = this.cartas.get(id), estaba = ya?.p.a === 1; this.cierra(); if (estaba) return;
    let c = ya;
    if (!c) {
      const el = nodo(`<div class="carta" role="dialog" aria-label="${this.cosas.find((x) => x.id === id).b.ariaLabel || id}"></div>`); this.escena.el.append(el);
      c = { id, el, p: new Muelle(0, 13, .22), ...this.menus[id](el, this) }; this.cartas.set(id, c);
    }
    tinta(c.el, this.pielCarta()); c.p.a = 1; c.abre?.(); this.cosas.find((x) => x.id === id).b.setAttribute('aria-expanded', 'true'); this.alAbrir?.(true);
  }
  cierra() { let una = false; for (const c of this.cartas.values()) { if (c.p.a) una = true; c.p.a = 0; this.cosas.find((x) => x.id === c.id).b.setAttribute('aria-expanded', 'false'); } if (una) this.alAbrir?.(false); }
  paso(dt) {
    const e = this.escena; if (e.w !== this.W || e.h !== this.H) this.coloca(!this.W || Math.abs(e.w - this.W) > 2);
    for (const k in this.m) this.m[k].paso(dt);
    for (const t of this.trozos) { t.x.paso(dt); t.w.paso(dt); }
    this.morph *= Math.exp(-dt * 2.6); if (this.morph < .02) this.morph = 0;
    const h = this.m.height.v, y = this.m.y.v, icon = this.m.icon.v, g = this.g;
    // El color va de uno a otro.
    if (this.tinte < 1) {
      this.tinte = Math.min(1, this.tinte + dt * (QUIETO ? 99 : 2.8)); const t = suave(0, 1, this.tinte), A = this.de, B = this.nueva, v = (a, b) => a.map((x, i) => mix(x, b[i], t));
      g.piel = { ...B, body: v(A.body, B.body), end: B.end || A.end ? v(A.end, B.end || B.body) : null, accent: v(A.accent, B.accent), cover: mix(A.cover, B.cover, t), bright: mix(A.bright, B.bright, t) };
      if (this.tinte >= 1) g.piel = { ...B };
    }
    const r = e.raton, dentro = r && r[1] > y - 8 && r[1] < y + h + 8 && this.trozos.some((t) => r[0] > t.x.v - 2 && r[0] < t.x.v + t.w.v + 2);
    this.gota.paso(dt, dentro ? r[0] : null); g.hover = this.gota.hover(r ? r[1] : y + h / 2, Math.min(1, h / 60) * (this.forma.margin || this.forma.top ? 1 : .8));
    if (!this.crece) g.hover.rise = 0;
    // Los trozos: si van todos juntos, uno solo.
    const uno = !this.morph && this.forma.pieces === 'una', ts = uno ? [this.trozos[0]] : this.trozos;
    g.shapes = ts.map((t) => ({ x: t.x.v, y, w: Math.max(t.w.v, 4), h, r: Math.min(this.m.radius.v, h / 2) })); g.alone = g.shapes.length; g.melt = uno ? .01 : 34 * this.morph;
    const toca = this.olas && (musica.suena || this.olas === 'siempre');
    this.ola = mix(this.ola || 0, toca ? 1 : 0, Math.min(1, dt * 3)); g.tide = this.ola * h * .44; g.music = this.forma.margin ? this.ola * 3.2 * Math.min(1, h / 60) * (.4 + 1.2 * (musica.bandas[3] || 0)) : 0;
    // Los iconos crecen con una ola.
    for (const c of this.cosas) {
      if (c.b.hidden) continue; c.x.paso(dt); c.salto.paso(dt);
      const x = c.x.v, pieza = c.b.classList.contains('pieza'), n = this.crece && pieza ? Math.exp(-(((this.gota.x - x) / (icon * 1.05 + 14)) ** 2)) * this.gota.rise : 0;
      const s = (pieza ? icon / 64 : 1) * (1 + .27 * n), sube = -n * icon * .13 * g.upside - Math.abs(c.salto.v) * 14 * g.upside;
      c.b.style.transform = `translate3d(${x.toFixed(2)}px,${(y + h / 2 + sube).toFixed(2)}px,0) translate(-50%,-50%) scale(${s.toFixed(4)})`;
      if (c.id !== 'inicio' && pieza) { c.b.classList.toggle('abierta', this.abiertas.has(c.id)); c.b.classList.toggle('activa', this.activa === c.id); c.b.style.setProperty('--baja', `${((h / 2 - sube - 7) / s).toFixed(1)}px`); }
    }
    this.raya.style.transform = `translate3d(${this.rayaX}px,${y + h * .24}px,0) scaleY(${h * .52})`; this.raya.style.opacity = this.m.raya.v * .28;
    // Los menús: se despegan de la barra como una gota.
    g.neck = [0, 1, 0]; const s = this.nueva;
    for (const c of this.cartas.values()) {
      const p = c.p.paso(dt); if (p < .003 && !c.p.a) { c.el.style.visibility = 'hidden'; continue; }
      const cosa = this.cosas.find((x) => x.id === c.id), ax = cosa.x.v, w = Math.min(c.w, e.w - 20), H = Math.min(c.h, e.h - h - this.m.margin.v - 40), abajo = g.upside > 0;
      const fx = clamp(ax - w / 2, 10, e.w - w - 10), fy = abajo ? y - 14 - H : y + h + 14, q = Math.max(p, 0), ww = mix(58, w, q), hh = mix(h * .6, H, q);
      const cx = mix(ax, fx + w / 2, clamp(q, 0, 1)), base = abajo ? mix(y + h * .82, y - 14, q) : mix(y + h * .18, y + h + 14, q);
      g.shapes.push({ x: cx - ww / 2, y: abajo ? base - hh : base, w: ww, h: hh, r: mix(26, 26, q), cover: s.liquid ? .5 : Math.max(s.cover, s.light ? .82 : .62), bright: s.light ? 0 : Math.max(s.bright, .80) });
      if (c.p.a || !g.neck[2]) g.neck = [ax, 58, 60 * (1 - suave(.55, 1, q))];
      c.el.style.cssText += `;visibility:visible;width:${w}px;height:${H}px;transform:translate3d(${fx}px,${fy + (1 - q) * 26 * g.upside}px,0) scale(${mix(.86, 1, q)});transform-origin:${ax - fx}px ${abajo ? '100%' : '0'};opacity:${suave(.5, .95, q)};pointer-events:${c.p.a ? 'auto' : 'none'}`;
    }
    if (this.extra) this.extra(g, { y, h });
  }
}
