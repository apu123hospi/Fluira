import { T, EN } from './util.js';
let n = 0;
/** La carátula de «Olas de cristal». */
export const caratula = () => { const id = 'c' + n++; return `<svg class="caratula" viewBox="0 0 100 100" aria-hidden="true"><defs><linearGradient id="${id}" x2="0" y2="1"><stop stop-color="#f58a5c"/><stop offset="1" stop-color="#c9606a"/></linearGradient><linearGradient id="${id}b" x2="0" y2="1"><stop stop-color="#4a3f8f"/><stop offset="1" stop-color="#1b1a4a"/></linearGradient></defs><rect width="100" height="100" fill="url(#${id})"/><circle cx="50" cy="47" r="17" fill="#ffd894"/><path d="M0 56q12-5 25 0t25 0 25 0 25 0v44H0z" fill="url(#${id}b)"/><g fill="none" stroke="#6a5fb8" stroke-opacity=".5"><path d="M0 68q12-4 25 0t25 0 25 0 25 0M0 79q12-4 25 0t25 0 25 0 25 0M0 90q12-4 25 0t25 0 25 0 25 0"/></g></svg>`; };
export const sol = () => `<svg class="tiempo" viewBox="0 0 48 48" aria-hidden="true"><g stroke="#ffb938" stroke-width="4" stroke-linecap="round">${[0, 45, 90, 135, 180, 225, 270, 315].map((a) => `<path d="M24 4v5" transform="rotate(${a} 24 24)"/>`).join('')}</g><circle cx="24" cy="24" r="10.500" fill="#ffc34d"/></svg>`;
const nube = (c, x = 0, y = 0) => `<path transform="translate(${x} ${y})" d="M14 34a8 8 0 0 1 .8-16A11 11 0 0 1 36 20a7.200 7.200 0 0 1-1 14z" fill="${c}"/>`;
export const nubes = () => `<svg class="tiempo" viewBox="0 0 48 48" aria-hidden="true"><circle cx="31" cy="16" r="8.500" fill="#ffc34d"/>${nube('#eef2f8', 0, 3)}</svg>`;
export const lluvia = () => `<svg class="tiempo" viewBox="0 0 48 48" aria-hidden="true">${nube('#dfe6f0', 0, -6)}<g stroke="#69a9ff" stroke-width="3" stroke-linecap="round"><path d="M18 34l-2 6M26 34l-2 6M34 34l-2 6"/></g></svg>`;
export const onda = () => `<span class="onda" aria-hidden="true"><i></i><i></i><i></i><i></i><i></i></span>`;

/** Un mes, con el lunes primero en español y el domingo en inglés. */
export function mes(corre = 0) {
  const hoy = new Date(), d = new Date(hoy.getFullYear(), hoy.getMonth() + corre, 1), lengua = EN ? 'en-GB' : 'es-ES';
  const salta = (d.getDay() + 6) % 7, ultimo = new Date(d.getFullYear(), d.getMonth() + 1, 0).getDate();
  const nombre = d.toLocaleDateString(lengua, { month: 'long', year: 'numeric' });
  return { nombre: nombre[0].toUpperCase() + nombre.slice(1), html: `<div class="mes">${(EN ? ['M', 'T', 'W', 'T', 'F', 'S', 'S'] : ['L', 'M', 'X', 'J', 'V', 'S', 'D']).map((x) => `<small>${x}</small>`).join('')}${'<i></i>'.repeat(salta)}${Array.from({ length: ultimo }, (_, i) => `<span class="${!corre && i + 1 === hoy.getDate() ? 'hoy' : ''}${(i + salta) % 7 > 4 ? ' finde' : ''}">${i + 1}</span>`).join('')}</div>` };
}
/** Un reloj de agujas, que se pone en hora solo. */
export const agujas = () => `<svg class="reloj" viewBox="0 0 100 100" role="img" aria-label="${T('Reloj', 'Clock')}"><g stroke="currentColor" stroke-linecap="round">${Array.from({ length: 12 }, (_, i) => `<path d="M50 ${i % 3 ? 11 : 9}v${i % 3 ? 3 : 7}" stroke-width="${i % 3 ? 1.1 : 2.2}" opacity="${i % 3 ? .5 : 1}" transform="rotate(${i * 30} 50 50)"/>`).join('')}</g><g stroke-linecap="round"><path class="ah" d="M50 50V30" stroke="currentColor" stroke-width="4.600"/><path class="am" d="M50 50V20" stroke="currentColor" stroke-width="3.400"/><path class="as" d="M50 58V15" stroke="var(--realce)" stroke-width="1.300"/></g><circle cx="50" cy="50" r="2.800" fill="var(--realce)"/></svg>`;
export function ponHora(svg) {
  const d = new Date(), s = d.getSeconds() + d.getMilliseconds() / 1000, m = d.getMinutes() + s / 60, h = d.getHours() % 12 + m / 60;
  for (const [q, a] of [['.ah', h * 30], ['.am', m * 6], ['.as', s * 6]]) svg.querySelector(q).setAttribute('transform', `rotate(${a.toFixed(2)} 50 50)`);
}
