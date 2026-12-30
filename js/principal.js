import { $, $$, T, nodo, icono, visible } from './util.js';
import { portada } from './escritorio.js';
import { musica } from './musica.js';
import * as S from './secciones.js';

for (const n of $$('[data-i]')) if (!n.closest('.letra')) n.outerHTML = icono(n.dataset.i);
portada($('#inicio'));
// Cada demostración se monta al acercarse a ella.
for (const [id, fn] of [['barra', S.labBarra], ['gota', S.labGota], ['isla', S.labIsla], ['musica', S.labMusica], ['fondos', S.labFondos], ['mascotas', S.labMascotas], ['juegos', S.labJuegos], ['alt', S.labAlt], ['descarga', S.labFinal]]) {
  const el = $('#' + id); let hecho = false; const io = new IntersectionObserver((e) => { if (e.some((x) => x.isIntersecting) && !hecho) { hecho = true; io.disconnect(); fn(el); } }, { rootMargin: '900px' }); io.observe(el);
}
// La isla de la página: dice dónde estás y lleva a cualquier parte.
const guia = $('.guia'), bt = $('button', guia), lista = $('ul', guia), nombre = $('b', bt), partes = $$('main > section[data-nombre]');
lista.innerHTML = partes.map((p) => `<li><a href="#${p.id}">${p.dataset.nombre}</a></li>`).join('');
const abre = (v) => { guia.classList.toggle('abierta', v); bt.setAttribute('aria-expanded', v); lista.inert = !v; }; abre(false);
bt.addEventListener('click', () => abre(!guia.classList.contains('abierta'))); lista.addEventListener('click', (e) => e.target.closest('a') && abre(false));
addEventListener('pointerdown', (e) => { if (!guia.contains(e.target)) abre(false); }); addEventListener('keydown', (e) => { if (e.key === 'Escape') abre(false); });
visible($('#inicio'), (v) => { document.body.classList.toggle('en-portada', v); if (v) abre(false); }, '-45% 0px 0px 0px');
const io = new IntersectionObserver((e) => { for (const x of e) if (x.isIntersecting) { nombre.textContent = x.target.dataset.nombre; $$('a', lista).forEach((a) => a.classList.toggle('esta', a.hash === '#' + x.target.id)); } }, { rootMargin: '-45% 0px -50% 0px' }); partes.forEach((p) => io.observe(p));
$$('[data-copia]').forEach((b) => b.addEventListener('click', async () => { try { await navigator.clipboard.writeText(b.dataset.copia); b.classList.add('hecho'); setTimeout(() => b.classList.remove('hecho'), 1500); } catch { getSelection().selectAllChildren(b.previousElementSibling); } }));
musica.oyentes.add(() => document.documentElement.classList.toggle('sonando', musica.suena));

// En el móvil no se puede instalar: el botón pasa el enlace al ordenador en vez de bajar un archivo que no sirve.
if (/Android|iPhone|iPad|iPod/i.test(navigator.userAgent) || (/Macintosh/.test(navigator.userAgent) && navigator.maxTouchPoints > 1)) {
  const url = location.origin + location.pathname, corta = (location.host + location.pathname).replace(/\/(index\.html)?$/, ''); let aviso, quita;
  const di = (html) => { clearTimeout(quita); aviso?.remove(); aviso = nodo(`<p class="aviso" role="status">${html}</p>`); document.body.append(aviso); quita = setTimeout(() => aviso.remove(), 7000); };
  $$('a[href$="Fluira.zip"]').forEach((a) => {
    a.innerHTML = `${icono('monitor')}<span>${T('Pásatela al ordenador', 'Send it to your PC')}</span>`; a.setAttribute('aria-label', T('Pásatela al ordenador', 'Send it to your PC')); a.href = url;
    a.addEventListener('click', async (e) => {
      e.preventDefault(); const abre = T('Ábrela en tu ordenador con Windows:', 'Open it on your Windows PC:');
      if (navigator.share) { try { await navigator.share({ title: document.title, url }); return; } catch (x) { if (x.name === 'AbortError') return; } }
      let copiado = false; try { await navigator.clipboard.writeText(url); copiado = true; } catch { /* sin permiso: se enseña la dirección */ }
      di(`${copiado ? T('Enlace copiado. ', 'Link copied. ') : ''}${abre}<b>${corta}</b>`);
    });
  });
  const s = $('.adios p'); s.textContent = T('Fluira es para Windows. Mándate el enlace y ábrelo en el ordenador.', 'Fluira is for Windows. Send yourself the link and open it on your PC.');
}
