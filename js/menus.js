// Lo que llevan los menús que salen de la barra.
import { T, $, $$, icono, cada, clamp } from './util.js';
import { APPS, app } from './barra.js';
import { musica, reloj_, DURA } from './musica.js';
import { caratula, mes } from './dibujos.js';

export const mandos = () => `<div class="mandos"><button type="button" data-m="atras" aria-label="${T('Al principio', 'Back to start')}">${icono('previous')}</button><button type="button" data-m="toca" aria-label="${T('Tocar o parar', 'Play or pause')}">${icono('play')}</button><button type="button" data-m="sigue" aria-label="${T('Adelantar', 'Skip ahead')}">${icono('next')}</button></div>`;
/** Hace que los mandos y la raya de un reproductor funcionen. */
export function reproductor(el) {
  el.addEventListener('click', (e) => { const m = e.target.closest('[data-m]')?.dataset.m; if (m === 'toca') musica.alterna(); if (m === 'atras') musica.ve(0); if (m === 'sigue') musica.ve((musica.pos + 14) % DURA); });
  const pone = () => $$('[data-m=toca]', el).forEach((b) => { b.innerHTML = icono(musica.suena ? 'pause' : 'play'); }); musica.oyentes.add(pone); pone();
  $$('.pista', el).forEach((p) => p.addEventListener('pointerdown', (e) => { const r = p.getBoundingClientRect(); musica.ve((e.clientX - r.left) / r.width * DURA); }));
  let antes = -1; cada(() => { if (Math.abs(antes - musica.pos) < .1) return; antes = musica.pos; for (const p of $$('.pista', el)) p.style.setProperty('--va', musica.pos / DURA); for (const t of $$('.va', el)) t.textContent = reloj_(musica.pos); });
}
export const deslizador = (id, v, nombre) => `<input type="range" min="0" max="100" value="${v}" id="${id}" aria-label="${nombre}" style="--v:${v}%">`;
document.addEventListener('input', (e) => { const i = e.target; if (i.type === 'range') i.style.setProperty('--v', `${(i.value - i.min) / (i.max - i.min) * 100}%`); });

const cuenta = (t) => { t = t.replace(/,/g, '.').replace(/x|×/gi, '*').replace(/÷/g, '/'); if (!/^[\d\s.+\-*/()]+$/.test(t) || !/\d\s*[+\-*/]\s*[\d(.-]/.test(t)) return null; try { const v = Function(`"use strict";return (${t})`)(); return Number.isFinite(v) ? +v.toFixed(6) : null; } catch { return null; } };

export const MENUS = {
  inicio(el, barra) {
    const NOMBRES = [...APPS.map((a) => ({ id: a[0], html: app(a), n: T(a[2], a[3]) }))];
    el.innerHTML = `<div class="m-inicio"><label class="busca">${icono('search')}<input id="busca-inicio" type="text" autocomplete="off" placeholder="${T('Busca, o haz una cuenta: 12 × 8', 'Search, or do a sum: 12 × 8')}"></label>
      <p class="rotulo">${T('Anclados', 'Pinned')}</p><div class="rejilla"></div>
      <p class="rotulo">${T('Sigue por donde ibas', 'Pick up where you left off')}</p><div class="recientes">${[['list', 'file', T('Presupuesto 2027.xlsx', 'Budget 2027.xlsx'), T('Hace 12 min', '12 min ago'), '#35b06f'], ['', 'image', T('Playa.jpg', 'Beach.jpg'), T('Hace 3 h', '3 h ago'), '#d9468f']].map(([, i, n, h, c]) => `<span style="--a:${c}"><em>${icono(i)}</em><b>${n}</b><small>${h}</small></span>`).join('')}</div></div>`;
    const caja = $('.rejilla', el), campo = $('input', el);
    const llena = () => { const t = campo.value.trim(), c = cuenta(t), q = t.toLowerCase(); caja.innerHTML = c != null ? `<output>= ${String(c).replace('.', T(',', '.'))}</output>` : NOMBRES.filter((a) => a.n.toLowerCase().includes(q)).map((a) => `<button type="button" data-app="${a.id}">${a.html}<small>${a.n}</small></button>`).join('') || `<output>${T('Nada con ese nombre', 'Nothing by that name')}</output>`; };
    campo.addEventListener('input', llena); llena();
    caja.addEventListener('click', (e) => { const id = e.target.closest('[data-app]')?.dataset.app; if (id) { barra.cierra(); if (id === 'musica') barra.abre('musica'); else if (barra.cosas.some((c) => c.id === id)) { barra.activa = null; barra.pulsa(id); } } });
    return { w: 460, h: 408, abre: () => { campo.value = ''; llena(); if (matchMedia('(hover:hover)').matches) setTimeout(() => campo.focus({ preventScroll: true }), 260); } };
  },
  musica(el) {
    el.innerHTML = `<div class="m-musica">${caratula()}<div><b>${T('Olas de cristal', 'Waves of glass')}</b><small>${T('Marea Alta', 'High Tide')}</small></div><div class="pista"></div><p class="tiempos"><span class="va">0:00</span><span>${reloj_(DURA)}</span></p>${mandos()}</div>`;
    reproductor(el); return { w: 300, h: 424 };
  },
  volumen(el) {
    const filas = [['volume-2', T('Todo', 'Everything'), 64], ['music', T('Música', 'Music'), 80], ['message-circle', T('Llamada', 'Call'), 52], ['globe', T('Navegador', 'Browser'), 30], ['gamepad-2', T('Juegos', 'Games'), 70]];
    el.innerHTML = `<div class="m-volumen">${filas.map(([i, n, v], k) => `<div>${icono(i)}<span>${n}</span>${deslizador('vol-' + k, v, n)}<output>${v}</output></div>`).join('')}</div>`;
    const ajusta = () => musica.volumen($('#vol-0', el).value / 100 * $('#vol-1', el).value / 80);
    el.addEventListener('input', (e) => { e.target.nextElementSibling.textContent = e.target.value; ajusta(); });
    return { w: 360, h: 252 };
  },
  hora(el) {
    let c = 0; const otras = [[T('Nueva York', 'New York'), 'America/New_York', 'moon'], [T('Tokio', 'Tokyo'), 'Asia/Tokyo', 'sun']];
    const pinta = () => { const m = mes(c); el.innerHTML = `<div class="m-hora"><header><b>${m.nombre}</b><button type="button" data-c="-1" aria-label="${T('Mes anterior', 'Previous month')}">${icono('chevron-left')}</button><button type="button" data-c="1" aria-label="${T('Mes siguiente', 'Next month')}">${icono('chevron-right')}</button></header>${m.html}<footer>${otras.map(([n, z, i]) => `<p>${icono(i)}<span>${n}</span><b>${new Date().toLocaleTimeString('es-ES', { timeZone: z, hour: 'numeric', minute: '2-digit' })}</b></p>`).join('')}</footer></div>`; };
    el.addEventListener('click', (e) => { const b = e.target.closest('[data-c]'); if (b) { c = clamp(c + +b.dataset.c, -24, 24); pinta(); } });
    pinta(); return { w: 296, h: 412, abre: () => { c = 0; pinta(); } };
  },
};
