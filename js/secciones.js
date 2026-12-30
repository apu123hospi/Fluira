import { T, $, $$, icono, nodo, cada, clamp, mix, suave, Muelle, arrastra, visible, RAIZ, REALCES, css, QUIETO } from './util.js';
import { Escena, piel, tinta, fps } from './cristal.js';
import { FONDOS } from './fondos.js';
import { Barra, BARRAS, APPS, app, hora, dia } from './barra.js';
import { Isla, ISLAS } from './isla.js';
import { MENUS, reproductor, mandos } from './menus.js';
import { musica, CURVAS, BANDAS, LETRA, DURA, reloj_ } from './musica.js';
import { Mascota, ANIMALES } from './mascotas.js';
import { caratula, onda } from './dibujos.js';

const fichas = (caja, nombres, alElegir, sel = 0) => { caja.innerHTML = nombres.map((n, i) => `<button type="button" class="chapa" aria-pressed="${i === sel}">${n}</button>`).join(''); const bs = $$('button', caja), pon = (i) => bs.forEach((b, j) => b.setAttribute('aria-pressed', i === j)); bs.forEach((b, i) => b.addEventListener('click', () => { pon(i); alElegir(i); })); return pon; };

export function labBarra(el) {
  const e = new Escena($('.escena', el), 'grafito'), b = new Barra(e, { menus: MENUS, olas: true, abiertas: ['web', 'juegos', 'musica'] });
  const fondos = ['grafito', 'orquidea', 'noche', 'aurora', 'marea', 'estrellas', 'mezcla', 'retro', 'olasSol', 'hilosOro', 'sedaGrana', 'olas', 'agua', 'seda', 'hilos'], S = {};
  for (const [id, min, max] of [['height', 38, 92], ['radius', 0, 46], ['icon', 18, 60], ['margin', 0, 44]]) { const i = $(`[data-k=${id}]`, el); S[id] = i; i.min = min; i.max = max; i.addEventListener('input', () => b.cambia(id, +i.value)); }
  const lee = () => { for (const k in S) { S[k].value = Math.min(S[k].max, b.forma[k]); S[k].dispatchEvent(new Event('input', { bubbles: true })); } };
  const lee2 = () => { const f = { ...b.forma }; for (const k in S) { S[k].value = Math.min(S[k].max, f[k]); S[k].style.setProperty('--v', `${(S[k].value - S[k].min) / (S[k].max - S[k].min) * 100}%`); } };
  fichas($('.modelos', el), BARRAS.map((m) => m.nombre), (i) => { b.cierra(); b.pon(i); e.pon(fondos[i]); lee2(); $$('.realces button', el).forEach((x) => x.setAttribute('aria-pressed', false)); }); lee2();
  const r = $('.realces', el); r.innerHTML = REALCES.map((c, i) => `<button type="button" style="--c:${css(c)}" aria-pressed="${!i}" aria-label="${T('Realce', 'Accent')} ${i + 1}"></button>`).join('');
  r.addEventListener('click', (ev) => { const x = ev.target.closest('button'); if (!x) return; const i = $$('button', r).indexOf(x); $$('button', r).forEach((q, j) => q.setAttribute('aria-pressed', i === j)); b.pinta({ ...b.pintura, accent: REALCES[i] }); });
  $('.olas', el).addEventListener('click', () => musica.alterna()); const o = $('.olas', el), pone = () => { o.innerHTML = icono(musica.suena ? 'pause' : 'play') + (musica.suena ? T('Parar la música', 'Stop the music') : T('Ponle música', 'Play some music')); o.setAttribute('aria-pressed', musica.suena); }; musica.oyentes.add(pone); pone();
  e.cada(() => { const t = b.forma.top && e.w; $('.rotulo-escena', el).classList.toggle('abajo', !!t); });
}

/** La gota: una carta que se despega de la barra. El puente de líquido se estira hasta que se rompe. */
export function labGota(el) {
  const esc = $('.escena', el), e = new Escena(esc, 'orquidea'), g = e.grupo({ capa: 0, melt: 30 }); g.piel = piel({ material: 'hueso', liquid: { depth: .62, shine: .85 } });
  const carta = nodo(`<div class="gota-carta" tabindex="0" role="group" aria-label="${T('Arrástrame, o muéveme con las flechas', 'Drag me, or move me with the arrow keys')}">${caratula()}<div><b>${T('Olas de cristal', 'Waves of glass')}</b><small>${T('Marea Alta', 'High Tide')}</small>${mandos()}</div></div>`), bar = nodo(`<div class="gota-barra">${APPS.slice(0, 6).map((a) => `<span>${icono(a[1])}</span>`).join('')}</div>`); esc.append(bar, carta); reproductor(carta); tinta(carta, g.piel); tinta(bar, g.piel);
  const x = new Muelle(0, 17, .28), y = new Muelle(0, 17, .28), hilo = new Muelle(1, 15, .3), jx = new Muelle(0, 11, .55), jy = new Muelle(0, 11, .55); let W = 0, H = 0, ox, oy, tocada = false, unida = true, veces = 0, t = 0;
  const dim = () => ({ cw: Math.min(312, W - 40), ch: 132, bw: Math.min(470, W - 32), bh: 72, bx: W / 2, by: H - 118 });
  arrastra(carta, { empieza: () => { tocada = true; ox = x.a; oy = y.a; esc.classList.add('moviendo'); }, mueve: (dx, dy) => { const d = dim(); x.a = clamp(ox + dx, d.cw / 2 + 8, W - d.cw / 2 - 8); y.a = clamp(oy + dy, d.ch / 2 + 8, H - d.ch / 2 - 8); }, acaba: () => { esc.classList.remove('moviendo'); const d = dim(); if (y.a > d.by - 120) y.a = d.by - 36 - d.ch / 2 - 14; } });
  carta.addEventListener('keydown', (ev) => { const m = { ArrowUp: [0, -40], ArrowDown: [0, 40], ArrowLeft: [-40, 0], ArrowRight: [40, 0] }[ev.key]; if (!m) return; ev.preventDefault(); tocada = true; const d = dim(); x.a = clamp(x.a + m[0], d.cw / 2 + 8, W - d.cw / 2 - 8); y.a = clamp(y.a + m[1], d.ch / 2 + 8, d.by - 36 - d.ch / 2 - 10); });
  e.cada((dt) => {
    if (e.w !== W || e.h !== H) { W = e.w; H = e.h; const d = dim(); x.ya(W / 2); y.ya(d.by - 36 - d.ch / 2 - 60); }
    const d = dim(); t += dt; if (!tocada && !QUIETO) { y.a = d.by - 36 - d.ch / 2 - 58 - 52 * (.5 - .5 * Math.cos(t * .9)); x.a = W / 2 + Math.sin(t * .6) * 26; }
    const cx = x.paso(dt), cy = y.paso(dt), base = d.by - d.bh / 2, pie = cy + d.ch / 2, ax = clamp(cx, d.bx - d.bw / 2 + 60, d.bx + d.bw / 2 - 60), px = clamp(ax, cx - d.cw / 2 + 40, cx + d.cw / 2 - 40), lejos = Math.hypot(base - pie, ax - px), corta = 176;
    if (unida && lejos > corta) { unida = false; hilo.a = 0; veces++; jx.s += (px - ax) * 2; jy.s -= 170; $('.gota-cuenta b', el).textContent = veces; } else if (!unida && lejos < 74) { unida = true; hilo.a = 1; jy.s += 120; }
    const k = hilo.paso(dt); jx.paso(dt); jy.paso(dt);
    g.shapes = [{ x: d.bx - d.bw / 2 - Math.abs(jy.v) * .3, y: d.by - d.bh / 2 + jy.v * .06, w: d.bw + Math.abs(jy.v) * .6, h: d.bh, r: d.bh / 2 }, { x: cx - d.cw / 2 - jy.v * .05, y: cy - d.ch / 2, w: d.cw + jy.v * .1, h: d.ch, r: 34 }];
    // El puente: cuatro gotas entre las dos piezas, más finas cuanto más se estira.
    const fino = clamp(1 - lejos / (corta + 26), 0, 1), hay = suave(4, 30, lejos);
    for (let i = 0; i < 4; i++) {
      const p = (i + .5) / 4, medio = 1 - 1.5 * p * (1 - p) * (1.2 - fino), r = Math.max(0, (7 + 25 * fino) * medio * hay), recoge = 1 - k, q = p < .5 ? mix(p, -.1, recoge) : mix(p, 1.1, recoge), rr = r * clamp(k * 1.05, 0, 1.2) + (recoge > .02 && recoge < .98 ? 6 * (1 - Math.abs(recoge * 2 - 1)) : 0);
      if (rr > .4) g.shapes.push({ x: mix(ax, px, q) - rr, y: mix(base + 6, pie - 6, q) - rr, w: rr * 2, h: rr * 2, r: rr });
    }
    g.alone = g.shapes.length; g.melt = 34; const r = e.raton; g.hover = { x: r?.[0] ?? 0, y: r?.[1] ?? 0, rise: 0, wide: 1, lit: r ? 1 : 0 };
    carta.style.width = d.cw + 'px'; carta.style.height = d.ch + 'px'; carta.style.transform = `translate3d(${cx - d.cw / 2}px,${cy - d.ch / 2}px,0)`; bar.style.width = d.bw + 'px'; bar.style.transform = `translate3d(${d.bx - d.bw / 2}px,${d.by - 36}px,0)`;
  });
}

export function labIsla(el) {
  const e = new Escena($('.escena', el), 'marea'), is = new Isla(e, { y: 34, fija: true }); is.abierta = true;
  const F = ['marea', 'mezcla', 'grafito', 'orquidea', 'agua', 'olas', 'aurora', 'retro', 'olasSol', 'noche', 'hilosOro', 'atardecer', 'sedaGrana'];
  fichas($('.modelos', el), ISLAS.map((i) => i.nombre), (i) => { is.abierta = false; is.pon(i); e.pon(F[i]); clearTimeout(is.tt); is.tt = setTimeout(() => { is.abierta = true; }, 1100); });
  $('.cierra', el).addEventListener('click', () => { is.abierta = !is.abierta; });
}

export function labMusica(el) {
  const e = new Escena($('.escena', el), 'olasSol'); $('.disco', el).insertAdjacentHTML('afterbegin', caratula()); $('.reproduce', el).insertAdjacentHTML('beforeend', mandos()); reproductor(el); $('.total', el).textContent = reloj_(DURA);
  const L = $('.letra', el); L.innerHTML = LETRA.map((l, i) => l.texto ? `<button type="button" data-i="${i}">${l.texto}</button>` : `<button type="button" data-i="${i}" class="pausa" aria-label="${T('Solo música', 'Instrumental')}"><i></i><i></i><i></i></button>`).join('');
  const vs = $$('button', L); L.addEventListener('click', (ev) => { const i = ev.target.closest('button')?.dataset.i; if (i != null) { musica.ve(LETRA[i].en); if (!musica.suena) musica.toca(); } });
  const eq = $('.bandas', el); eq.innerHTML = BANDAS.map((b, i) => `<label><input type="range" min="-12" max="12" step=".5" data-b="${i}" aria-label="${b} Hz"><small>${b < 1000 ? b : b / 1000 + 'k'}</small></label>`).join('');
  const is = $$('input', eq), ms = is.map((_, i) => new Muelle(musica.curva[i], 14, .2)); is.forEach((x, i) => { x.value = musica.curva[i]; x.addEventListener('input', () => { ms[i].ya(+x.value); musica.ecualiza(i, +x.value); pon(-1); }); });
  const pon = fichas($('.curvas', el), CURVAS.map((c) => T(c[0], c[1])), (n) => CURVAS[n][2].forEach((v, i) => { ms[i].a = v; musica.ecualiza(i, v); }), 4);
  const cv = $('.espectro', el), x = cv.getContext('2d'), disco = $('.disco', el); let giro = 0, ultimo = -2, sube = new Muelle(0, 10, .1);
  e.cada((dt) => {
    ms.forEach((m, i) => { const v = m.paso(dt); if (Math.abs(is[i].value - v) > .2 && document.activeElement !== is[i] || m.v !== m.a) is[i].value = v; });
    if (musica.suena && !QUIETO) giro += dt * 40; disco.style.setProperty('--giro', giro + 'deg'); disco.style.setProperty('--sale', musica.suena ? 1 : 0);
    const n = musica.verso(); if (n !== ultimo) { ultimo = n; vs.forEach((v, i) => { v.classList.toggle('esta', i === n); v.classList.toggle('fue', i < n); }); }
    if (vs[n]) vs[n].style.setProperty('--v', `${clamp((musica.pos - LETRA[n].en) / LETRA[n].dura, 0, 1) * 112}%`);
    const q = vs[Math.max(n, 0)]; sube.a = -(q.offsetTop - L.parentElement.clientHeight * .34); L.style.transform = `translate3d(0,${sube.paso(dt)}px,0)`;
    const W = cv.clientWidth, H = cv.clientHeight, k = Math.min(devicePixelRatio, 2); if (cv.width !== Math.round(W * k)) { cv.width = W * k; cv.height = H * k; } x.setTransform(k, 0, 0, k, 0, 0); x.clearRect(0, 0, W, H);
    const nb = musica.bandas.length, bw = W / nb; x.fillStyle = 'rgb(255 255 255 / .10)'; for (let i = 0; i < nb; i++) { const h = musica.bandas[i] * H * .8; x.beginPath(); x.roundRect(i * bw + 2, H - h, bw - 4, h, 3); x.fill(); }
    const P = ms.map((m, i) => [(i + .5) * W / 10, H / 2 - m.v / 12 * (H / 2 - 15)]); x.beginPath(); x.moveTo(0, P[0][1]); x.lineTo(...P[0]); for (let i = 0; i < 9; i++) { const mx = (P[i][0] + P[i + 1][0]) / 2; x.bezierCurveTo(mx, P[i][1], mx, P[i + 1][1], ...P[i + 1]); } x.lineTo(W, P[9][1]);
    x.strokeStyle = '#f5824e'; x.lineWidth = 2.5; x.stroke(); x.lineTo(W, H / 2); x.lineTo(0, H / 2); x.fillStyle = 'rgb(245 130 78 / .16)'; x.fill();
  });
}

export function labFondos(el) {
  const esc = $('.escena', el), e = new Escena(esc, 'seda'), ids = ['seda', 'gotas', 'aurora', 'retro', 'olas', 'agua', 'estrellas', 'hilosOro', 'noche', 'montes', 'mezcla', 'hilos', 'sedaGrana', 'orquidea', 'atardecer'];
  const g = $('.galeria', el), nombre = $('.nombre-fondo', el); let hecho = false;
  g.innerHTML = ids.map((id, i) => `<button type="button" aria-pressed="${!i}"><span></span><small>${T(FONDOS[id].es, FONDOS[id].en)}</small></button>`).join('');
  visible(g, (v) => { if (!v || hecho) return; hecho = true; const bs = $$('button span', g); let i = 0; const uno = () => { if (i < ids.length) { bs[i].append(Escena.foto(ids[i])); i++; setTimeout(uno, 40); } }; uno(); }, '300px');
  g.addEventListener('click', (ev) => { const b = ev.target.closest('button'); if (!b) return; const i = $$('button', g).indexOf(b); $$('button', g).forEach((x) => x.setAttribute('aria-pressed', x === b)); e.pon(ids[i]); nombre.textContent = T(FONDOS[ids[i]].es, FONDOS[ids[i]].en); });
  // La nieve cuaja sobre el reloj y las ventanas; la estela sigue al ratón.
  const c = nodo('<canvas class="capa" aria-hidden="true"></canvas>'); esc.append(c); const x = c.getContext('2d'); let W = 0, H = 0, nieva = false, estela = 0, copos = [], parts = [], monton = null, punta = null, antes = null;
  const bn = $('[data-q=nieve]', el); bn.addEventListener('click', () => { nieva = !nieva; bn.setAttribute('aria-pressed', nieva); });
  fichas($('.estelas', el), [T('Sin estela', 'No trail'), T('Chispas', 'Sparks'), T('Burbujas', 'Bubbles'), T('Corazones', 'Hearts'), T('Cinta', 'Ribbon')], (i) => { estela = i; });
  const losa = $('.gran-reloj', el), h = $('b', losa), s = $('small', losa); const pone = () => { h.textContent = hora(); s.textContent = dia(); }; pone(); setInterval(pone, 4000);
  const corazon = (r) => { x.beginPath(); x.moveTo(0, r); x.bezierCurveTo(-r * 1.6, -r * .1, -r * .8, -r * 1.3, 0, -r * .4); x.bezierCurveTo(r * .8, -r * 1.3, r * 1.6, -r * .1, 0, r); x.fill(); };
  e.cada((dt) => {
    if (e.w !== W || e.h !== H) { W = e.w; H = e.h; const k = Math.min(devicePixelRatio, 1.5); c.width = W * k; c.height = H * k; x.setTransform(k, 0, 0, k, 0, 0); const a = losa.getBoundingClientRect(), b = esc.getBoundingClientRect(); monton = { x: a.left - b.left, y: a.top - b.top, w: a.width, h: new Float32Array(Math.ceil(a.width / 4) + 1), suelo: new Float32Array(Math.ceil(W / 4) + 1) }; copos = []; }
    x.clearRect(0, 0, W, H); const r = e.raton, va = r && antes ? [r[0] - antes[0], r[1] - antes[1]] : [0, 0]; antes = r ? [...r] : null;
    if (nieva && copos.length < Math.min(260, W / 4)) for (let i = 0; i < 3; i++) copos.push({ x: Math.random() * W, y: -10 - Math.random() * 60, r: 1 + Math.random() * 2.4, f: Math.random() * 6, v: 0 });
    x.fillStyle = '#fff'; const fila = (m, n, y, x0) => { if (Math.max(...m) < .4) return; x.beginPath(); const a = x0 ? 5 : 0; x.moveTo(x0 + a * 4, y + 1); for (let i = a; i < n - a; i++) x.lineTo(x0 + i * 4, y - m[i] * (x0 ? Math.min(1, (i - a) / 5, (n - a - 1 - i) / 5) : 1)); x.lineTo(x0 + (n - 1 - a) * 4, y + 1); x.fill(); };
    copos = copos.filter((p) => {
      p.f += dt; p.v += va[0] * .6 * (r ? Math.exp(-((p.x - r[0]) ** 2 + (p.y - r[1]) ** 2) / 9000) : 0); p.v *= 1 - dt * 2; p.x += (Math.sin(p.f * 1.3) * 16 + p.v * 12) * dt; p.y += (26 + p.r * 24) * dt;
      const L = monton, i = Math.round((p.x - L.x) / 4), borde = 22; const cae = (m, j, q) => { for (let d = -2; d <= 2; d++) if (m[j + d] != null) m[j + d] = Math.min(q, m[j + d] + p.r * .22 * (1 - Math.abs(d) / 3)); };
      if (i > borde / 4 && i < L.h.length - borde / 4 && p.y > L.y - L.h[i] && p.y < L.y + 14) { cae(L.h, i, 15 * Math.min(1, Math.min(i - 4, L.h.length - i - 5) / 10)); return false; }
      const j = Math.round(p.x / 4); if (p.y > H - (L.suelo[j] || 0)) { cae(L.suelo, j, 30); return false; } x.globalAlpha = .9; x.beginPath(); x.arc(p.x, p.y, p.r, 0, 7); x.fill(); return true;
    });
    const L = monton, sopla = r && (Math.abs(va[0]) + Math.abs(va[1])) > 0; for (const [m, x0, y] of [[L.h, L.x, L.y], [L.suelo, 0, H]]) for (let i = 1; i < m.length - 1; i++) { const med = (m[i - 1] + m[i + 1]) / 2; m[i] += (med - m[i]) * dt * 2; if (!nieva) m[i] *= 1 - dt * .5; if (sopla && Math.abs(r[0] - x0 - i * 4) < 16 && Math.abs(r[1] - y + m[i]) < 26 && m[i] > .5) { if (Math.random() < .3) copos.push({ x: x0 + i * 4, y: y - m[i] - 8, r: 1.6, f: Math.random() * 6, v: clamp(va[0], -8, 8) }); m[i] *= .7; } }
    x.globalAlpha = .96; fila(L.h, L.h.length, L.y + 1, L.x, 0); fila(L.suelo, L.suelo.length, H, 0, 0);
    // La estela
    if (r && estela && (va[0] || va[1])) { const n = Math.min(4, 1 + Math.hypot(...va) / 14); if (estela < 4) for (let i = 0; i < n; i++) parts.push({ x: r[0] - va[0] * i / n, y: r[1] - va[1] * i / n, vx: (Math.random() - .5) * 60, vy: (Math.random() - .5) * 60 - (estela === 2 ? 40 : estela === 3 ? 30 : -20), t: 0, d: .6 + Math.random() * .7, r: 2 + Math.random() * 5, c: css(REALCES[Math.floor(Math.random() * 8)]), k: estela }); else parts.push({ x: r[0], y: r[1], vx: 0, vy: 0, t: 0, d: .55, k: 4 }); }
    parts = parts.filter((p) => (p.t += dt) < p.d); x.globalAlpha = 1; const cinta = parts.filter((p) => p.k === 4); for (let i = 1; i < cinta.length; i++) { const f = 1 - cinta[i].t / cinta[i].d; x.strokeStyle = css(REALCES[Math.floor(i / 6) % 8], f); x.lineWidth = 12 * f; x.lineCap = 'round'; x.beginPath(); x.moveTo(cinta[i - 1].x, cinta[i - 1].y); x.lineTo(cinta[i].x, cinta[i].y); x.stroke(); }
    for (const p of parts) { if (p.k === 4) continue; const f = 1 - p.t / p.d; p.x += p.vx * dt; p.y += p.vy * dt; x.globalAlpha = f; x.save(); x.translate(p.x, p.y); if (p.k === 1) { x.fillStyle = p.c; x.rotate(p.t * 5); const q = p.r * f; x.beginPath(); for (let i = 0; i < 8; i++) { const a = i * Math.PI / 4, l = i % 2 ? q * .35 : q * 1.5; x.lineTo(Math.cos(a) * l, Math.sin(a) * l); } x.fill(); } else if (p.k === 2) { x.strokeStyle = '#fff'; x.lineWidth = 1.3; x.beginPath(); x.arc(0, 0, p.r * (1.6 - f * .6), 0, 7); x.stroke(); x.fillStyle = 'rgb(255 255 255 / .15)'; x.fill(); } else { x.fillStyle = '#ff6f91'; corazon(p.r * 1.2); } x.restore(); }
    x.globalAlpha = 1;
  });
}

export function labMascotas(el) {
  const esc = $('.escena', el), e = new Escena(esc, 'noche'), b = new Barra(e, { modelo: 5, abiertas: ['web'] }), vs = [];
  [[T('Notas', 'Notes'), .07, .32, 250, 168, '<p></p><p></p><p style="width:60%"></p>'], [T('Fotos', 'Photos'), .40, .16, 270, 186, '<i></i><i></i><i></i><i></i><i></i><i></i>'], [T('Música', 'Music'), .74, .40, 230, 118, onda()]].forEach(([n, fx, fy, w, h, d], i) => {
    const v = nodo(`<div class="ventana-mini v${i}" style="width:${w}px;height:${h}px"><header>${n}<span></span></header><div>${d}</div></div>`); esc.append(v); const o = { el: v, fx, fy, w, h, x: 0, y: 0 }; vs.push(o);
    arrastra(v, { empieza: () => { o.ox = o.x; o.oy = o.y; esc.classList.add('moviendo'); }, mueve: (dx, dy) => { o.x = clamp(o.ox + dx, 0, e.w - o.w); o.y = clamp(o.oy + dy, 60, e.h - o.h - 80); }, acaba: () => esc.classList.remove('moviendo') });
  });
  let W = 0, comidas = []; const suelos = () => [...vs.filter((v) => v.vive).map((v) => [v.x + 4, v.y + 1, v.w - 8]), [b.trozos[0].x.v + 20, b.m.y.v + 3, b.trozos[0].w.v - 40]];
  const ms = [new Mascota(esc, 'shiba', suelos, { escala: 1, x: 260 }), new Mascota(esc, 'dragon', suelos, { escala: 1, x: 640 })];
  const F = $('.animales', el); F.innerHTML = ANIMALES.map((a) => `<button type="button" data-a="${a.id}"><i style="background-image:url(${RAIZ}assets/mascotas/${a.id}.webp)"></i>${a.nombre}</button>`).join('');
  const marca = () => $$('button', F).forEach((q) => q.setAttribute('aria-pressed', ms.some((m) => m.animal === q.dataset.a))); marca();
  F.addEventListener('click', (ev) => { const a = ev.target.closest('button')?.dataset.a; if (!a) return; const i = ms.findIndex((m) => m.animal === a); if (i >= 0) { if (ms.length > 1) { ms[i].el.remove(); ms.splice(i, 1); } } else { if (ms.length >= 5) { ms[0].el.remove(); ms.shift(); } ms.push(new Mascota(esc, a, suelos, { x: e.w * (.15 + Math.random() * .7), y: -10 })); } busca(); marca(); });
  const busca = () => ms.forEach((m) => { m.busca = (yo) => comidas.filter((c) => c.quieta && Math.abs(c.y - yo.y) < 60).sort((p, q) => Math.abs(p.x - yo.x) - Math.abs(q.x - yo.x))[0]; m.salta = true; }); busca();
  const echa = (x) => { const n = nodo('<span class="galleta"></span>'); esc.append(n); const c = { x, y: 30, vy: 0, el: n, come() { comidas = comidas.filter((q) => q !== c); setTimeout(() => n.remove(), 600); } }; comidas.push(c); if (comidas.length > 6) comidas[0].come(); };
  $('.comer', el).addEventListener('click', () => { const m = ms[Math.floor(Math.random() * ms.length)]; echa(clamp(m.x + (Math.random() - .5) * 260, 40, e.w - 40)); });
  esc.addEventListener('dblclick', (ev) => { if (ev.target.closest('button,.mascota')) return; echa(ev.clientX - esc.getBoundingClientRect().left); });
  e.cada((dt) => {
    if (e.w !== W) { const est = e.w < 720; W = e.w; vs.forEach((v, i) => { v.vive = !(est && i === 2); v.el.hidden = !v.vive; const k = est ? .62 : 1; v.w = [250, 270, 230][i] * k; v.el.style.width = v.w + 'px'; v.x = est ? [14, e.w - v.w - 14][i] || 0 : v.fx * (e.w - 0); v.y = v.fy * e.h; if (est) v.y = [.42, .2][i] * e.h; }); ms.forEach((m, i) => { m.x = e.w * (.25 + i * .3); m.y = 20; }); }
    for (const v of vs) v.el.style.transform = `translate3d(${v.x}px,${v.y}px,0)`;
    for (const c of comidas) { const p = suelos().filter(([x, y, w]) => c.x > x && c.x < x + w && y >= c.y - 12).sort((a, q) => a[1] - q[1])[0], y = p ? p[1] : e.h - 4; c.vy += 1700 * dt; c.y += c.vy * dt; c.quieta = c.y >= y; if (c.quieta) { c.y = y; c.vy = 0; } c.el.style.transform = `translate3d(${c.x - 10}px,${c.y - 18}px,0)`; }
    for (const m of ms) m.paso(dt);
  });
}

export function labJuegos(el) {
  const esc = $('.escena', el), e = new Escena(esc, 'montes'), svg = $('.mira', el), M = { largo: 12, hueco: 5, grueso: 3, punto: 1, circulo: 0, color: 3 };
  const dib = (m) => { const { largo: l, hueco: h, grueso: g } = m, c = css(REALCES[m.color]), t = `<g fill="${c}" stroke="#000" stroke-opacity=".55" stroke-width="1" paint-order="stroke">${l ? [0, 90, 180, 270].map((a) => `<rect x="${-g / 2}" y="${-h - l}" width="${g}" height="${l}" rx="${g / 4}" transform="rotate(${a})"/>`).join('') : ''}${m.punto ? `<circle r="${g * .75}"/>` : ''}</g>${m.circulo ? `<circle r="${h + l * .7}" fill="none" stroke="#000" stroke-opacity=".5" stroke-width="${g * .7 + 1.6}"/><circle r="${h + l * .7}" fill="none" stroke="${c}" stroke-width="${g * .7}"/>` : ''}`; return t; };
  const cambia = () => { svg.innerHTML = dib(M); $('.mira-muestra', el).innerHTML = dib(M); };
  $$('[data-j]', el).forEach((i) => i.addEventListener('input', () => { M[i.dataset.j] = i.type === 'checkbox' ? i.checked : +i.value; cambia(); }));
  const r = $('.realces', el); r.innerHTML = REALCES.map((c, i) => `<button type="button" style="--c:${css(c)}" aria-pressed="${i === M.color}" aria-label="${T('Color', 'Colour')} ${i + 1}"></button>`).join(''); r.addEventListener('click', (ev) => { const b = ev.target.closest('button'); if (!b) return; M.color = $$('button', r).indexOf(b); $$('button', r).forEach((q) => q.setAttribute('aria-pressed', q === b)); cambia(); });
  fichas($('.miras', el), [T('Cruz', 'Cross'), T('Punto', 'Dot'), T('Círculo', 'Circle'), T('Fina', 'Thin')], (i) => { Object.assign(M, [{ largo: 12, hueco: 5, grueso: 3, punto: 1, circulo: 0 }, { largo: 0, hueco: 4, grueso: 6, punto: 1, circulo: 0 }, { largo: 12, hueco: 6, grueso: 3, punto: 1, circulo: 1 }, { largo: 18, hueco: 3, grueso: 1.5, punto: 0, circulo: 0 }][i]); $$('[data-j]', el).forEach((q) => { if (q.type === 'checkbox') q.checked = !!M[q.dataset.j]; else { q.value = M[q.dataset.j]; q.style.setProperty('--v', `${(q.value - q.min) / (q.max - q.min) * 100}%`); } }); cambia(); }); cambia(); $$('[data-j][type=range]', el).forEach((q) => { q.value = M[q.dataset.j]; q.style.setProperty('--v', `${(q.value - q.min) / (q.max - q.min) * 100}%`); });
  // La partida: veinte segundos dándole a las dianas.
  const D = $('.diana', el), res = $('.resultado', el), bt = $('.empieza', el); let juega = 0, n = 0, falla = 0, sum = 0, nace = 0, x = 0, y = 0;
  const pone = () => { const m = 90; x = m + Math.random() * (e.w - m * 2); y = 90 + Math.random() * (e.h - 230); D.style.transform = `translate(${x - 32}px,${y - 32}px)`; D.classList.remove('sale'); void D.offsetWidth; D.classList.add('sale'); nace = performance.now(); };
  bt.addEventListener('click', () => { juega = 20; n = falla = sum = 0; D.hidden = false; res.hidden = true; bt.hidden = true; esc.classList.add('jugando'); pone(); });
  esc.addEventListener('pointerdown', (ev) => { if (juega <= 0 || ev.target === bt) return; const b = esc.getBoundingClientRect(), d = Math.hypot(ev.clientX - b.left - x, ev.clientY - b.top - y); if (d < 34) { n++; sum += performance.now() - nace; const p = nodo(`<span class="punto" style="left:${x}px;top:${y}px">+1</span>`); esc.append(p); setTimeout(() => p.remove(), 700); pone(); } else falla++; });
  const A = $('.medidor', el), g = $('canvas', A), c = g.getContext('2d'), hist = []; let tic = 0;
  e.cada((dt) => {
    const q = e.raton; svg.style.transform = q ? `translate(${q[0]}px,${q[1]}px)` : `translate(${e.w / 2}px,${e.h / 2}px)`;
    if (juega > 0) { juega -= dt; $('.marcador', el).textContent = `${Math.ceil(Math.max(juega, 0))} s · ${n}`; if (juega <= 0) { D.hidden = true; bt.hidden = false; res.hidden = false; esc.classList.remove('jugando'); bt.textContent = T('Otra vez', 'Play again'); res.innerHTML = `<b>${n}</b> ${T('dianas', 'targets')} · ${n ? Math.round(sum / n) : '—'} ms · ${n + falla ? Math.round(n / (n + falla) * 100) : 0} %`; $('.marcador', el).textContent = ''; } }
    if ((tic += dt) > .1) { tic = 0; $('b', A).textContent = Math.round(fps); $('.lat', A).textContent = `${(1000 / fps).toFixed(1)} ms`; hist.push(fps); if (hist.length > 60) hist.shift(); const mx = Math.max(60, ...hist); c.clearRect(0, 0, 240, 56); c.beginPath(); hist.forEach((v, i) => c.lineTo(i * 4.1, 54 - v / mx * 48)); c.strokeStyle = '#f5824e'; c.lineWidth = 3; c.lineJoin = 'round'; c.stroke(); mando(); }
  });
  const P = $('.mando', el), txt = $('.mando-texto', el); let hubo = null;
  function mando() { let p = null; try { p = [...(navigator.getGamepads?.() || [])].find(Boolean); } catch { return; } if (!!p !== hubo) { hubo = !!p; P.classList.toggle('hay', hubo); txt.textContent = p ? T('Mando conectado. Prueba los botones y las palancas.', 'Controller connected. Try the buttons and sticks.') : T('Conecta un mando y pulsa un botón: se verá aquí, como en pantalla.', 'Plug in a controller and press a button: it shows here, just as it does on screen.'); } if (!p) return; $$('[data-n]', P).forEach((q) => q.classList.toggle('si', !!p.buttons[q.dataset.n]?.pressed)); $$('[data-s]', P).forEach((q) => { const i = q.dataset.s * 2; q.setAttribute('transform', `translate(${(p.axes[i] || 0) * 7} ${(p.axes[i + 1] || 0) * 7})`); }); }
}

/** La despedida: el logotipo, hecho de cristal de verdad. Se separa, se junta y se aparta del ratón. */
export function labFinal(el) {
  const e = new Escena($('.escena', el), 'atardecer'), g = e.grupo({ capa: 0 }); g.piel = piel({ material: 'hueso', liquid: { depth: .75, shine: .95 } });
  const a = [new Muelle(0, 9, .45), new Muelle(0, 9, .45)], b = [new Muelle(0, 7, .4), new Muelle(0, 7, .4)]; let t = 0;
  e.cada((dt) => {
    t += QUIETO ? 0 : dt; const k = Math.min(1.1, e.w / 620, e.h / 880), cx = e.w / 2, cy = e.h * .3, r = e.raton, huye = (m, x, y, f) => { const dx = r ? x - r[0] : 0, dy = r ? y - r[1] : 0, d = Math.hypot(dx, dy) || 1, q = r ? f * Math.exp(-d / 170) : 0; m[0].a = dx / d * q; m[1].a = dy / d * q; };
    const abre = 34 + 30 * Math.sin(t * .8); huye(a, cx, cy - 50 * k, 70); huye(b, cx, cy + 50 * k, 46); for (const m of [...a, ...b]) m.paso(dt);
    const [w1, h1, w2, h2] = [150 * k, 68 * k, 330 * k, 104 * k];
    g.shapes = [{ x: cx - w1 / 2 + a[0].v, y: cy - abre * k - h1 + a[1].v, w: w1, h: h1, r: h1 / 2 }, { x: cx - w2 / 2 + b[0].v, y: cy + 14 * k + b[1].v, w: w2, h: h2, r: h2 / 2 }];
    g.alone = 2; g.melt = 58 * k; g.hover = { x: r?.[0] ?? 0, y: r?.[1] ?? 0, rise: 0, wide: 1, lit: r ? 1 : 0 };
  });
}

export function labAlt(el) {
  const caja = $('.alt', el), V = [['ventana', 'Fluira', 'settings'], ['widgets', 'Widgets', 'blocks'], ['chat', 'Chat', 'message-circle'], ['juegos', T('Juegos', 'Games'), 'gamepad-2'], ['equipo', T('Mi equipo', 'My PC'), 'cpu'], ['reloj', T('Relojes', 'Clocks'), 'watch'], ['dentro', T('Barras', 'Bars'), 'panel-bottom']], N = V.length, ing = document.documentElement.lang === 'en' ? '.en' : '';
  caja.innerHTML = V.map(([f, n, i], k) => `<button type="button" class="alt-v" data-k="${k}"><span>${icono(i)}<b>${n}</b></span><img src="${RAIZ}assets/fotos/${f}${ing}.webp" alt="" loading="lazy" decoding="async" draggable="false"></button>`).join(''); const vs = $$('.alt-v', caja), M = vs.map(() => ['x', 'y', 's', 'ry', 'rz', 'o'].map(() => new Muelle(0, 14, .16))); let sel = 1, modo = 0, W = 0, primera = true;
  const FORMA = [
    (i) => { const c = W < 640 ? 2 : 4, f = Math.floor(i / c), m = Math.floor((N - 1) / c), enf = f === m ? N - m * c : c, an = Math.min(W / c, 290); return [(i % c - (enf - 1) / 2) * an, (f - m / 2) * an * .66, an * .9 / 420, 0, 0, 1]; },
    (i, d) => [d * Math.min(300, W * .5), 0, d ? .56 : .74, 0, 0, Math.abs(d) > 3 ? 0 : 1],
    (i, d) => [Math.sign(d) * (Math.min(230, W * .3) + Math.abs(d) * 62), 0, d ? .78 : 1, -Math.sign(d) * 52, 0, Math.abs(d) > 3 ? 0 : 1],
    (i, d) => { const e = (i - sel + N) % N; return [e * Math.min(34, W * .035) - 50, e * -22 + 40, 1 - e * .055, 0, e ? (e % 2 ? 2.2 : -1.8) * Math.min(e, 3) * .6 : 0, e > 5 ? 0 : 1]; },
    (i) => [W < 640 ? 0 : -190, (i - (N - 1) / 2) * 52, .115, 0, 0, 1], (i) => [(i - (N - 1) / 2) * Math.min(104, W / (N + .5)), 0, .2, 0, 0, 1]];
  const pone = () => { caja.dataset.modo = modo; vs.forEach((v, i) => { let d = i - sel; const p = FORMA[modo](i, d); M[i].forEach((m, j) => { m.a = p[j]; if (primera) m.ya(p[j]); }); v.classList.toggle('esta', i === sel); v.style.zIndex = modo === 0 || modo > 3 ? (i === sel ? 9 : 1) : modo === 3 ? N - ((i - sel + N) % N) : 9 - Math.abs(d); v.tabIndex = i === sel ? 0 : -1; }); $('.alt-nombre', el).textContent = V[sel][1]; primera = false; };
  fichas($('.modelos', el), [T('Cuadrícula', 'Grid'), T('Tira', 'Strip'), T('Carrusel', 'Carousel'), T('Baraja', 'Deck'), T('Lista', 'List'), T('Iconos', 'Icons')], (i) => { modo = i; pone(); }, 2); modo = 2;
  const va = (n) => { sel = (sel + n + N) % N; pone(); }; caja.addEventListener('click', (ev) => { const b = ev.target.closest('.alt-v'); if (b) { sel = +b.dataset.k; pone(); } }); caja.addEventListener('keydown', (ev) => { const n = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[ev.key]; if (n) { ev.preventDefault(); va(n); vs[sel].focus({ preventScroll: true }); } });
  $('.antes', el).addEventListener('click', () => va(-1)); $('.despues', el).addEventListener('click', () => va(1));
  let ve = false; visible(caja, (v) => { ve = v; }); new ResizeObserver(() => { W = caja.clientWidth; pone(); }).observe(caja);
  cada((dt) => { if (!ve) return; vs.forEach((v, i) => { const [x, y, s, ry, rz, o] = M[i].map((m) => m.paso(dt)); v.style.transform = `translate(-50%,-50%) translate3d(${x.toFixed(1)}px,${y.toFixed(1)}px,0) rotateY(${ry.toFixed(2)}deg) rotate(${rz.toFixed(2)}deg) scale(${s.toFixed(4)})`; v.style.setProperty('--inv', 1 / Math.max(s, .05)); v.style.opacity = clamp(o, 0, 1); v.style.visibility = o < .02 ? 'hidden' : ''; }); });
}
