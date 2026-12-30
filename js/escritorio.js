// La portada: un escritorio entero que funciona.
import { T, $, $$, icono, nodo, cada, clamp, mix, Muelle, arrastra, rgb } from './util.js';
import { Escena, piel, tinta } from './cristal.js';
import { Barra, BARRAS } from './barra.js';
import { Isla, ISLAS, vida } from './isla.js';
import { MENUS, reproductor } from './menus.js';
import { Mascota } from './mascotas.js';
import { agujas, ponHora, caratula, sol, nubes, lluvia, onda } from './dibujos.js';

const HUMO = {};
export const ESTILOS = [
  ['Fluira', 0, 0, 'atardecer', HUMO, '#f5824e'], [T('Cristal líquido', 'Liquid glass'), 1, 3, 'orquidea', { accent: [360, 0, .96], liquid: {} }, '#e8e4f2'],
  [T('Papel', 'Paper'), 4, 12, 'olasSol', { tone: [45, .33, .98], cover: .75, accent: [216, 1, .52] }, '#faf7ef'], [T('Islas', 'Islands'), 9, 1, 'aurora', { tone: [240, .1, .07], cover: .1, accent: [158, .72, .6] }, '#3fd0a0'],
  [T('Burbujas', 'Bubbles'), 12, 5, 'agua', { tone: [208, .8, .22], cover: -.2, accent: [206, 1, .87] }, '#3f9ad8'], ['Terminal', 14, 9, 'hilos', { tone: [120, .16, .05], cover: .6, accent: [129, 1, .77] }, '#8cffa0'],
];
const WIDGETS = {
  clima: () => `<div class="w-clima"><header>${sol()}<b>13°</b><p>Alicante<small>${T('Soleado', 'Sunny')}</small></p></header><div>${[[T('jue', 'Thu'), nubes, 16], [T('vie', 'Fri'), lluvia, 14], [T('sáb', 'Sat'), sol, 17]].map(([d, i, g]) => `<span><small>${d}</small>${i()}<b>${g}°</b></span>`).join('')}</div></div>`,
  agua: () => '<div class="w-agua"></div>',
  musica: () => `<div class="w-musica">${caratula()}<div><b>${T('Olas de cristal', 'Waves of glass')}</b><small>${T('Marea Alta', 'High Tide')}</small></div>${onda()}<button type="button" data-m="toca" aria-label="${T('Tocar o parar', 'Play or pause')}">${icono('play')}</button></div>`,
  reloj: () => `<div class="w-reloj">${agujas()}</div>`,
  tareas: () => `<div class="w-tareas"><b>${T('Tareas', 'Tasks')}</b>${[[T('Regar las plantas', 'Water the plants'), 1], [T('Llamar a la abuela', 'Call grandma'), 0], [T('Probar Fluira', 'Try Fluira'), 0]].map(([t, v], i) => `<label><input type="checkbox" id="tarea-${i}" ${v ? 'checked' : ''}><span></span>${t}</label>`).join('')}</div>`,
};

export function portada(el) {
  const e = new Escena(el, 'atardecer'), H = {};
  const barra = new Barra(e, { capa: 1, menus: MENUS, olas: true, abajo: true }), movil = () => innerWidth < 760;
  const isla = new Isla(e, { capa: 1, y: movil() ? 66 : 13 }); addEventListener('resize', () => { isla.y = movil() ? 66 : 13; });
  barra.alAbrir = (v) => { if (v) isla.abierta = false; };
  // Los widgets, todos en un mismo cristal: si se acercan, se pegan como dos gotas.
  const g = e.grupo({ capa: 0, melt: 16 }), ws = Object.entries(WIDGETS).map(([id, html]) => { const n = nodo(`<div class="widget">${html()}</div>`); el.append(n); return { id, el: n, x: new Muelle(0, 14, .2), y: new Muelle(0, 14, .2), z: new Muelle(1, 18, .3) }; });
  g.piel = piel(HUMO);
  const sitio = (W, A) => {
    if (W >= 1120) { const y = Math.max(84, A / 2 - 218), d = Math.min(64, (W - 1120) / 6 + 24); return { clima: [d, y, 236, 156], agua: [d, y + 172, 236, 122], musica: [d, y + 310, 236, 76], reloj: [W - d - 190, y, 190, 190], tareas: [W - d - 236, y + 206, 236, 180] }; }
    if (W >= 760) { const y = A - 300, x = W / 2 - 362; return { clima: [x, y, 236, 156], agua: [x + 252, y + 17, 220, 122], tareas: [x + 488, y - 12, 236, 180] }; }
    const an = Math.min(W - 32, 420), x = (W - an) / 2; return A > 700 ? { clima: [x, A - 268, an * .6 - 6, 144], reloj: [x + an * .6 + 6, A - 268, an * .4 - 6, 144] } : { musica: [x, A - 188, an, 72] };
  };
  const pone = (ya) => { const s = sitio(e.w, e.h); for (const w of ws) { const r = s[w.id]; w.el.hidden = !r; w.vive = !!r; if (!r) continue; w.w = r[2]; w.h = r[3]; w.el.style.width = r[2] + 'px'; w.el.style.height = r[3] + 'px'; for (const [k, v] of [['x', r[0]], ['y', r[1]]]) ya ? w[k].ya(v) : (w[k].a = v); } H.w = e.w; H.h = e.h; };
  for (const w of ws) arrastra(w.el, {
    empieza: () => { w.ox = w.x.a; w.oy = w.y.a; w.z.a = 1.04; el.classList.add('moviendo');  },
    mueve: (dx, dy) => { w.x.a = clamp(w.ox + dx, 8, e.w - w.w - 8); w.y.a = clamp(w.oy + dy, 66, e.h - w.h - 96); },
    acaba: () => { w.z.a = 1;  el.classList.remove('moviendo'); w.x.a = Math.round(w.x.a / 8) * 8; w.y.a = Math.round(w.y.a / 8) * 8; },
  });
  const agua = () => { const n = $('.w-agua', el); n.innerHTML = `<header><b>${vida.vasos}</b>${T('de 8 vasos', 'of 8 glasses')}</header><p>${Array.from({ length: 8 }, (_, i) => `<button type="button" class="vaso${i < vida.vasos ? ' lleno' : ''}" data-v="${i + 1}" aria-label="${i + 1} ${T('vasos', 'glasses')}"><i></i></button>`).join('')}</p>`; };
  agua(); vida.oyentes.add(agua); $('.w-agua', el).addEventListener('click', (ev) => { const v = ev.target.closest('[data-v]')?.dataset.v; if (v) vida.bebe(+v === vida.vasos ? v - 1 : +v); });
  reproductor($('.w-musica', el));
  const pinta = (p) => { g.piel = piel(p); for (const w of ws) tinta(w.el, g.piel); }; pinta(HUMO);
  const gato = new Mascota(el, 'gato', () => [...barra.trozos.map((t) => [t.x.v + 16, barra.m.y.v + 3, t.w.v - 32]), ...ws.filter((w) => w.vive).map((w) => [w.x.v + 10, w.y.v + 2, w.w - 20])].filter((s) => !barra.forma.top || s[1] > 60).concat(barra.forma.top ? [[0, e.h - 2, e.w]] : []), { escala: .86, x: innerWidth * .3 });
  e.cada((dt) => {
    if (e.w !== H.w || e.h !== H.h) pone(!H.w || Math.abs(e.w - H.w) > 40);
    g.shapes = []; for (const w of ws) if (w.vive) {
      const x = w.x.paso(dt), y = w.y.paso(dt), z = w.z.paso(dt), dw = w.w * (z - 1), dh = w.h * (z - 1);
      g.shapes.push({ x: x - dw / 2, y: y - dh / 2, w: w.w + dw, h: w.h + dh, r: w.id === 'reloj' ? Math.min(w.w, w.h) * .5 : 26 }); w.el.style.transform = `translate3d(${x.toFixed(1)}px,${y.toFixed(1)}px,0) scale(${z.toFixed(4)})`;
    }
    g.alone = g.shapes.length; const r = e.raton; g.hover = r ? { x: r[0], y: r[1], rise: 0, wide: 1, lit: 1 } : null;
    ponHora($('.w-reloj svg', el)); if (gato.y === 0 && barra.m.y.v) gato.y = barra.m.y.v - 200; gato.paso(dt);
  });
  // Los estilos completos.
  const fila = $('#estilos'); let actual = 0;
  fila.innerHTML = ESTILOS.map(([n, , , , , c], i) => `<button type="button" aria-pressed="${!i}" data-e="${i}"><i style="background:${c}"></i>${n}</button>`).join('') + `<button type="button" id="sorpresa">${icono('shuffle')}${T('Sorpréndeme', 'Surprise me')}</button>`;
  const estilo = (b, is, f, p) => { barra.cierra(); barra.pon(b); isla.pon(is); e.pon(f); pinta(p); };
  fila.addEventListener('click', (ev) => {
    const b = ev.target.closest('button'); if (!b) return; let i = +b.dataset.e;
    if (b.id === 'sorpresa') { i = -1; const al = (n) => Math.floor(Math.random() * n), t = al(360); const claro = Math.random() < .2; estilo(al(BARRAS.length), al(ISLAS.length), ['atardecer', 'grafito', 'orquidea', 'marea', 'olas', 'seda', 'aurora', 'estrellas', 'retro', 'noche', 'gotas', 'agua', 'hilos', 'mezcla'][al(14)], { tone: claro ? [t, .3, .95] : [t, .45, .12], cover: .2, accent: [(t + 150) % 360, .9, claro ? .45 : .7] }); } else { const s = ESTILOS[i]; estilo(s[1], s[2], s[3], s[4]); }
    actual = i; $$('[data-e]', fila).forEach((x) => x.setAttribute('aria-pressed', +x.dataset.e === i));
  });
  return { e, barra, isla };
}
