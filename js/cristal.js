// El cristal de Fluira en el navegador: las mismas cuentas que `glass.wgsl`, el shader de la aplicación, en WebGL2.
// Un solo contexto dibuja todas las escenas; cada una copia la suya en su lienzo.
import { fuente, FONDOS } from './fondos.js';
import { cada, visible, clamp, mix, rgb, css, brillo, tono, QUIETO, REALCES } from './util.js';

const VS = `#version 300 es
out vec2 uv; void main(){vec2 p=vec2(float((gl_VertexID<<1)&2),float(gl_VertexID&2));uv=vec2(p.x,1.-p.y);gl_Position=vec4(p*2.-1.,0,1);}`;
const COPIA = `#version 300 es
precision highp float;in vec2 uv;out vec4 o;uniform sampler2D t;void main(){o=texture(t,vec2(uv.x,1.-uv.y));}`;
const BAJA = `#version 300 es
precision highp float;in vec2 uv;out vec4 o;uniform sampler2D t;uniform vec2 h;void main(){vec2 u=vec2(uv.x,1.-uv.y);
vec4 s=texture(t,u)*4.;s+=texture(t,u-h)+texture(t,u+h)+texture(t,u+vec2(h.x,-h.y))+texture(t,u-vec2(h.x,-h.y));o=vec4(s.rgb/8.,1);}`;
const SUBE = `#version 300 es
precision highp float;in vec2 uv;out vec4 o;uniform sampler2D t;uniform vec2 h;void main(){vec2 u=vec2(uv.x,1.-uv.y);
vec4 s=texture(t,u+vec2(-h.x*2.,0))+texture(t,u+vec2(0,h.y*2.))+texture(t,u+vec2(h.x*2.,0))+texture(t,u+vec2(0,-h.y*2.));
s+=(texture(t,u+vec2(-h.x,h.y))+texture(t,u+h)+texture(t,u+vec2(h.x,-h.y))+texture(t,u-h))*2.;o=vec4(s.rgb/12.,1);}`;

const MAX = 7;
const VIDRIO = `#version 300 es
precision highp float;
uniform vec2 size;uniform float dpr;uniform vec4 shapes[${MAX}];uniform vec4 props[${MAX}];uniform int count;uniform int alone;
uniform float melt;uniform vec4 neck;uniform vec4 box;
uniform vec3 body;uniform vec4 bodyEnd;uniform vec3 accent;uniform vec4 lens;uniform vec4 lens2;uniform vec4 hover;uniform vec2 hover2;
uniform vec4 music;uniform float opacity;uniform float neon;uniform float upside;
uniform sampler2D sharp;uniform sampler2D blur;
in vec2 uv;out vec4 o;

float box_(vec2 p,vec2 b,float r){
  // La esquina continua: una superelipse, que vuelve a ser un círculo cuando la forma es una pastilla.
  float m=min(b.x,b.y),t=clamp((m-r)/max(.528*r,1e-4),0.,1.),n=2.+3.*t,k=r*(1.+.528*t);vec2 q=abs(p)-b+k;
  if(min(q.x,q.y)<=0.)return max(q.x,q.y)-k;if(k<=1e-3)return length(q)-k;
  vec2 a=q/k;return k*pow(pow(a.x,n)+pow(a.y,n),1./n)-k;}
float smin(float a,float b,float k){float h=clamp(.5+.5*(b-a)/max(k,1e-4),0.,1.);return mix(b,a,h)-k*h*(1.-h);}

// La gota de debajo del ratón, y la ola de la música: levantan el borde que da a la pantalla.
float rise(vec2 p,vec4 s,float r){
  float far=(p.x-hover.x-hover2.x*(p.y-s.y)*-upside)/max(hover.w,1.),ends=clamp((s.z-abs(p.x-s.x))/max(r,1.),0.,1.);
  float up=hover.z*(1.22*exp(-far*far)-.22*exp(-.22*far*far))*ends;
  if(music.x>0.){float ax=sqrt((p.x-box.x)*(p.x-box.x)/(dpr*dpr)+1600.),w1=.5+.5*sin(ax/30.-2.3*music.y),w2=.5+.5*sin(ax/62.+1.1*music.y);
    up+=dpr*music.x*(.6*w1*w1+.4*w2)*(.25+.75*exp(-pow(abs(p.x-box.x)/(.38*max(box.z,1.)),2.)))*smoothstep(s.z,s.z-1.5*s.w,abs(p.x-s.x));}
  return up;}
float one(int i,vec2 p){vec4 s=shapes[i];float r=min(props[i].x,min(s.z,s.w));
  if(i<alone){float up=rise(p,s,r);return box_(p-s.xy+vec2(0,.5*up*upside),s.zw+vec2(0,.5*up),clamp(r,0.,s.w+.5*up));}
  return box_(p-s.xy,s.zw,r);}
float shape(vec2 p){
  float d=1e5;
  for(int i=0;i<alone;i++)d=i==0?one(i,p):smin(d,one(i,p),melt);
  if(count>alone){float q=(p.x-neck.x)/max(neck.y,1.),k=neck.z*exp(-q*q)+.01;for(int i=alone;i<count;i++)d=smin(d,one(i,p),k);}
  return d;}
// Lo que tapa cada trozo: el menú lleva más humo que la barra de la que sale.
vec2 covers(vec2 p){vec2 sum=vec2(0);float all=0.;
  for(int i=0;i<count;i++){float w=exp(-max(one(i,p)+4.*dpr,0.)/(9.*dpr))+1e-5;sum+=props[i].yz*w;all+=w;}return sum/all;}

vec3 tap(sampler2D t,vec2 p){return texture(t,vec2(p.x,size.y-p.y)/size).rgb;}
float pw(float x,float y){return pow(max(x,1e-6),y);}
vec3 paint(vec2 p){if(bodyEnd.w<.01)return body;
  float t=smoothstep(0.,1.,clamp((p.x-box.x+box.z)/(2.*box.z)+bodyEnd.w-1.,0.,1.));return mix(body,bodyEnd.rgb,t);}

void main(){
  vec2 p=vec2(uv.x,uv.y)*size;
  float d0=shape(p);
  if(d0>42.*dpr){o=vec4(0);return;}
  float flat_=max(lens.x,26.*dpr);
  vec2 n=vec2(0);float steep=1.;
  if(d0>-flat_*1.15){n=vec2(shape(p+vec2(1,0))-shape(p-vec2(1,0)),shape(p+vec2(0,1))-shape(p-vec2(0,1)));steep=max(1.,.5*length(n));}
  float d=d0/steep;n=normalize(n+vec2(0,1e-6));
  float alpha=1.-smoothstep(-.75,.75,d);
  // La sombra, con la luz desde arriba, y el resplandor del neón.
  float ds=shape(p-vec2(0,2.*dpr)),dw=shape(p-vec2(0,6.*dpr));
  float pen=1.-smoothstep(-6.*dpr,26.*dpr,dw),shade=.16*(1.-smoothstep(-1.*dpr,5.*dpr,ds))+.24*pen*pen;
  vec3 aura=accent*neon*.7*(1.-smoothstep(-2.*dpr,16.*dpr,abs(d)));float auraA=max(max(aura.r,aura.g),aura.b);
  if(alpha<=0.){o=opacity*vec4(aura,max(shade*(1.-auraA)+auraA*.6,0.));return;}

  vec2 cov=covers(p);
  vec2 beside=p-hover.xy;float close=hover2.y*exp(-dot(beside,beside)/(2600.*dpr*dpr));
  vec3 col;float inside=max(-d,0.);
  if(lens.x>0.){
    // Cristal líquido: en medio se ve lo de detrás tal cual, y el canto, que es grueso, lo dobla.
    float edge=clamp(1.-inside/lens.x,0.,1.),deep=edge*edge;
    vec2 bend=n*lens.y*(.55*deep+.45*(1.-sqrt(1.-deep*.9999))),seen=p-beside*.13*close;
    vec3 a=vec3(tap(sharp,seen-bend*(1.-lens.z)).r,tap(sharp,seen-bend).g,tap(sharp,seen-bend*(1.+lens.z)).b);
    vec3 b=vec3(tap(blur,seen-bend*(1.-lens.z)).r,tap(blur,seen-bend).g,tap(blur,seen-bend*(1.+lens.z)).b);
    col=mix(a,b,lens.w*(1.-.2*deep));float g=dot(col,vec3(.3,.59,.11));
    float cover=max(cov.x,mix(cov.x,cov.y,smoothstep(.25,.75,g)));
    col=mix(col,paint(p),cover);
    float facing=dot(n,vec2(-.47,-.88)),run=(p.x-box.x)/max(box.z,1.)*(n.y<0.?1.:-1.);
    float both=.1+.9*pw(abs(facing),1.6)*mix(1.,.3,clamp(run*.5+.5,0.,1.)),into=inside/dpr,shine=lens2.y;
    float thread=clamp(1.15-abs(into-.6),0.,1.)*both*shine*.8,haze=deep*deep*(.1+.16*clamp(facing,0.,1.))*lens2.w;
    float lip=clamp(1.-abs(into-lens.x/dpr*.42)*.5,0.,1.)*clamp(facing,0.,1.)*shine*.09;
    float near=exp(-beside.x*beside.x/(4200.*dpr*dpr)),glint=shine*hover2.y*near*(clamp(1.3-abs(into-.7),0.,1.)*.6+deep*.12)*clamp(1.-abs(beside.y)/(70.*dpr),0.,1.);
    col+=thread+haze+lip+glint-deep*clamp(-facing,0.,1.)*lens2.w*.2;
  }else{
    // Cristal ahumado: menisco, prisma en el borde, labio de arriba y luz de abajo.
    float s=clamp(-d/(26.*dpr),0.,1.),h=sqrt(max(0.,1.-(1.-s)*(1.-s))),rimF=1.-h,bend=pw(rimF,1.85);
    vec2 q=p-n*bend*36.*dpr*(1.+.35*close)-beside*.10*close;
    vec2 disp=n*2.2*dpr*smoothstep(-3.*dpr,0.,d);float mx=.62*mix(.5,1.,pw(rimF,.8));
    col=vec3(mix(tap(blur,q+disp).r,tap(sharp,q+disp).r,mx),mix(tap(blur,q).g,tap(sharp,q).g,mx),mix(tap(blur,q-disp).b,tap(sharp,q-disp).b,mx));
    float luma=dot(col,vec3(.2126,.7152,.0722));col=max(mix(vec3(luma),col,1.3),0.);
    float cover=max(cov.x,mix(cov.x,cov.y,smoothstep(.20,.70,dot(col,vec3(.2126,.7152,.0722)))));
    float top=smoothstep(0.,.95,-n.y),bottom=smoothstep(.25,.9,n.y),fres=smoothstep(-1.3*dpr,-.3*dpr,d);
    float gl=close*smoothstep(-5.*dpr,-.5*dpr,d);
    col=mix(col,paint(p),cover*(1.-.6*fres));
    float inner=smoothstep(-16.*dpr,0.,d);col*=1.-.08*inner*inner*(.55+.45*clamp(n.y,0.,1.));
    col=mix(col,vec3(1),min(fres*(.17+.24*top+.10*bottom),1.));
    col=mix(col,vec3(1),pw(rimF,1.3)*top*(1.-fres)*.13);
    col=mix(col,vec3(1),smoothstep(box.y,box.y-box.w,p.y)*(1.-fres)*.045);
    col=mix(col,vec3(1),pw(rimF,1.6)*bottom*(1.-fres)*.06);
    col=mix(col,vec3(1),gl*.42);
  }
  // Las olas de la música, por detrás de los iconos.
  if(music.z>0.){float x=p.x/dpr,h=music.z*dpr,base=box.y+box.w;
    float a=base-h*(.55+.30*sin(x/54.-music.y*1.4)+.15*sin(x/23.+music.y*2.1)),b=base-h*(.42+.30*sin(x/71.+music.y*1.1+2.)+.16*sin(x/31.-music.y*1.7));
    col=mix(col,accent,.30*smoothstep(-1.,1.,p.y-b));col=mix(col,accent,.34*smoothstep(-1.,1.,p.y-a));
    col+=accent*.5*exp(-abs(p.y-a)/(1.1*dpr));}
  if(neon>0.)col=mix(col,accent,neon*(smoothstep(-2.4*dpr,-1.2*dpr,d)));
  vec4 glass=vec4(clamp(col,0.,1.)*alpha,alpha);
  o=opacity*(glass+(1.-alpha)*vec4(aura,shade*(1.-auraA)+auraA*.6));
}`;

/** De qué es un cristal, como en `look.rs`. */
export const MATERIAL = { humo: [0x0f0f0f, .50, .70], hueso: [0xf4efe7, .64, 0], agua: [0x0f0f0f, .10, .46], grafito: [0x1e1e1e, 1, 1] };
export const LIQUIDO = { blur: 0, bend: .7, depth: .5, fringe: .35, shine: .75, vivid: 0 };

/** Un cristal ya elegido: lo que hace falta para dibujarlo y para escribir encima. */
export function piel({ material = 'humo', tone, to, cover = 0, accent = REALCES[0], liquid }) {
  const own = !!tone, [b, c0, b0] = own ? [0, .60, .72] : MATERIAL[material];
  const body = own ? tono(...tone) : rgb(b), end = to ? tono(...to) : null;
  const light = (end ? (brillo(body) + brillo(end)) / 2 : brillo(body)) > .56;
  const go = (v) => (cover < 0 ? v * (1 + cover) : v + (1 - v) * cover);
  const s = { body, end, accent: Array.isArray(accent) && accent.length === 3 && accent[0] > 1 ? tono(...accent) : accent, liquid: liquid ? { ...LIQUIDO, ...liquid } : null };
  if (liquid) return { ...s, cover: go(light ? .12 : .10), bright: go(.30), light: false, ink: '#fff', soft: '#e7e7e7' };
  return light
    ? { ...s, cover: Math.max(go(c0), .42), bright: 0, light: true, ink: '#1e1e1e', soft: '#545454' }
    : { ...s, cover: go(c0), bright: Math.max(go(b0), .4), light: false, ink: '#f5f5f5', soft: '#cccccc' };
}

/** Pone los colores del cristal en un elemento, para lo que se escribe encima. */
export function tinta(el, s) {
  el.style.setProperty('--tinta', s.ink); el.style.setProperty('--floja', s.soft); el.style.setProperty('--realce', css(s.accent));
  el.style.setProperty('--sombra', s.liquid ? '0 1px 9px rgb(0 0 0 / .55)' : 'none');
  el.style.setProperty('--velo', s.light ? '0 0 0' : '255 255 255');
}

let gl, lienzo, progs = {}, listo = false;
function prog(id, fs) {
  if (progs[id]) return progs[id];
  const p = gl.createProgram();
  for (const [t, src] of [[gl.VERTEX_SHADER, VS], [gl.FRAGMENT_SHADER, fs]]) {
    const s = gl.createShader(t); gl.shaderSource(s, src); gl.compileShader(s); gl.attachShader(p, s);
    if (!gl.getShaderParameter(s, gl.COMPILE_STATUS) && !gl.isContextLost()) console.error(id, gl.getShaderInfoLog(s));
  }
  gl.linkProgram(p);
  const u = {}; const n = gl.getProgramParameter(p, gl.ACTIVE_UNIFORMS) || 0;
  for (let i = 0; i < n; i++) { const a = gl.getActiveUniform(p, i); u[a.name.replace('[0]', '')] = gl.getUniformLocation(p, a.name); }
  return progs[id] = { p, u };
}
function enciende() {
  if (gl !== undefined) return listo;
  lienzo = document.createElement('canvas');
  gl = lienzo.getContext('webgl2', { alpha: true, premultipliedAlpha: true, antialias: false, powerPreference: 'high-performance' });
  listo = !!gl;
  document.documentElement.classList.toggle('sin-gl', !listo);
  if (!listo) return false;
  lienzo.addEventListener('webglcontextlost', (e) => { e.preventDefault(); listo = false; });
  lienzo.addEventListener('webglcontextrestored', () => { progs = {}; gl.bindVertexArray(gl.createVertexArray()); for (const e of escenas) e.fbo = null; listo = true; });
  gl.bindVertexArray(gl.createVertexArray());
  return true;
}
function textura(w, h) {
  const t = gl.createTexture(); gl.bindTexture(gl.TEXTURE_2D, t);
  gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA8, w, h, 0, gl.RGBA, gl.UNSIGNED_BYTE, null);
  for (const [k, v] of [[gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR], [gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE]]) gl.texParameteri(gl.TEXTURE_2D, k, v);
  const f = gl.createFramebuffer(); gl.bindFramebuffer(gl.FRAMEBUFFER, f);
  gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, t, 0);
  return { t, f, w, h };
}
const suelta = (x) => { if (x) { gl.deleteTexture(x.t); gl.deleteFramebuffer(x.f); } };
const pinta = () => gl.drawArrays(gl.TRIANGLES, 0, 3);
const pone = (n, t, u) => { gl.activeTexture(gl.TEXTURE0 + n); gl.bindTexture(gl.TEXTURE_2D, t); gl.uniform1i(u, n); };

/** Lo fino que se dibuja. Baja solo si el equipo no llega. */
const NIVELES = [2, 1.5, 1.15, .85, .6];
let nivel = innerWidth < 700 ? 1 : 0, lento = 0, bien = 0;
const escenas = new Set();
export const sonido = { beat: 0, fase: 0, suena: false };

export class Escena {
  /** `el` lleva un `canvas.fondo` y, si hay cristal por delante de lo escrito, un `canvas.frente`. */
  constructor(el, fondo = 'atardecer') {
    this.el = el; this.atras = el.querySelector('canvas.fondo'); this.frente = el.querySelector('canvas.frente');
    this.grupos = []; this.pasos = []; this.hora = 30 + Math.random() * 20; this.mano = [0, 0]; this.manoA = [0, 0];
    this.fondo = { ...FONDOS[fondo], tones: FONDOS[fondo].tones.map(rgb) }; this.cambio = null; this.w = this.h = 0; this.ve = false; this.velo = 1; this.pinta = 0;
    enciende(); escenas.add(this);
    this.ctx = [this.atras, this.frente].map((c) => c?.getContext('2d'));
    new ResizeObserver(() => this.mide()).observe(el); this.mide();
    visible(el, (v) => { this.ve = v; });
    el.addEventListener('pointermove', (e) => { const r = el.getBoundingClientRect(); this.raton = [e.clientX - r.left, e.clientY - r.top]; this.manoA = [this.raton[0] / r.width * 2 - 1, this.raton[1] / r.height * 2 - 1]; });
    el.addEventListener('pointerleave', () => { this.raton = null; this.manoA = [0, 0]; });
  }
  mide() { this.w = this.el.clientWidth; this.h = this.el.clientHeight; this.sucia = true; }
  /** Cambia el fondo, fundiendo uno con otro si no son del mismo tipo. */
  pon(id) {
    const f = FONDOS[id]; if (!f || f === this.id) return; this.id = f;
    this.cambio = { de: this.fondo, a: { ...f, tones: f.tones.map(rgb) }, t: 0 };
  }
  cada(fn) { this.pasos.push(fn); return this; }
  /** Un grupo de cristal: sus trozos se funden entre sí. */
  grupo(g) { const n = { capa: 0, shapes: [], alone: 0, melt: .01, neck: [0, 1, 0], hover: null, music: 0, tide: 0, opacity: 1, neon: 0, upside: 1, ...g }; this.grupos.push(n); return n; }

  tamanos(k) {
    const w = Math.max(2, Math.round(this.w * k)), h = Math.max(2, Math.round(this.h * k));
    if (this.fbo && this.fbo.W === w && this.fbo.H === h) return;
    if (this.fbo) for (const f of Object.values(this.fbo)) if (f?.t) suelta(f);
    // El fondo no necesita tanta finura como los bordes del cristal.
    const q = Math.min(1, Math.sqrt(1.5e6 / (w * h))), a = Math.round(w * q), b = Math.round(h * q);
    this.fbo = { W: w, H: h, a: textura(a, b), b: textura(a >> 1 || 1, b >> 1 || 1), c: textura(a >> 2 || 1, b >> 2 || 1), d: textura(a >> 3 || 1, b >> 3 || 1), e: textura(a >> 2 || 1, b >> 2 || 1), f: textura(a >> 1 || 1, b >> 1 || 1) };
    for (const c of [this.atras, this.frente]) if (c) { c.width = w; c.height = h; }
  }
  papel(f, destino, opaco = 1) {
    const { p, u } = prog('fondo-' + f.tipo, fuente(f.tipo));
    gl.useProgram(p); gl.bindFramebuffer(gl.FRAMEBUFFER, destino.f); gl.viewport(0, destino.y || 0, destino.w, destino.h);
    gl.uniform2f(u.size, destino.w, destino.h); gl.uniform1f(u.time, this.hora); gl.uniform1f(u.beat, sonido.beat); gl.uniform2f(u.hand, ...this.mano);
    for (const k of ['zoom', 'much', 'soft', 'light']) gl.uniform1f(u[k], f[k]);
    gl.uniform1f(u.turn, f.turn * Math.PI / 180); gl.uniform3fv(u.tones, f.tones.flat());
    if (opaco < 1) { gl.enable(gl.BLEND); gl.blendColor(0, 0, 0, opaco); gl.blendFunc(gl.CONSTANT_ALPHA, gl.ONE_MINUS_CONSTANT_ALPHA); }
    pinta(); gl.disable(gl.BLEND);
  }
  pasa(id, fs, de, a, k) {
    const { p, u } = prog(id, fs); gl.useProgram(p); gl.bindFramebuffer(gl.FRAMEBUFFER, a.f); gl.viewport(0, 0, a.w, a.h);
    pone(0, de.t, u.t); gl.uniform2f(u.h, k / de.w, k / de.h); pinta();
  }
  vidrio(g, k) {
    const s = g.piel, n = Math.min(g.shapes.length, MAX); if (!n || g.opacity < .004) return;
    const { p, u } = prog('vidrio', VIDRIO); gl.useProgram(p);
    let x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9; const alone = g.alone || n;
    let bx0 = 1e9, by0 = 1e9, bx1 = -1e9, by1 = -1e9;
    const sh = new Float32Array(MAX * 4), pr = new Float32Array(MAX * 4);
    for (let i = 0; i < n; i++) {
      const { x, y, w, h, r = 20, cover = s.cover, bright = s.bright } = g.shapes[i];
      sh.set([(x + w / 2) * k, (y + h / 2) * k, Math.max(w, 1) / 2 * k, Math.max(h, 1) / 2 * k], i * 4); pr.set([r * k, cover, bright, 0], i * 4);
      x0 = Math.min(x0, x); y0 = Math.min(y0, y); x1 = Math.max(x1, x + w); y1 = Math.max(y1, y + h);
      if (i < alone) { bx0 = Math.min(bx0, x); by0 = Math.min(by0, y); bx1 = Math.max(bx1, x + w); by1 = Math.max(by1, y + h); }
    }
    const W = this.fbo.W, H = this.fbo.H, m = 38 + (g.hover?.rise || 0) + g.music;
    const sx = clamp(Math.floor((x0 - m) * k), 0, W), sy = clamp(Math.floor((y0 - m) * k), 0, H), ex = clamp(Math.ceil((x1 + m) * k), 0, W), ey = clamp(Math.ceil((y1 + m) * k), 0, H);
    if (ex <= sx || ey <= sy) return;
    gl.scissor(sx, lienzo.height - ey, ex - sx, ey - sy);
    gl.uniform2f(u.size, W, H); gl.uniform1f(u.dpr, k); gl.uniform4fv(u.shapes, sh); gl.uniform4fv(u.props, pr); gl.uniform1i(u.count, n); gl.uniform1i(u.alone, alone);
    gl.uniform1f(u.melt, Math.max(g.melt, .01) * k); gl.uniform4f(u.neck, g.neck[0] * k, g.neck[1] * k, g.neck[2] * k, 0);
    gl.uniform4f(u.box, (bx0 + bx1) / 2 * k, (by0 + by1) / 2 * k, (bx1 - bx0) / 2 * k, (by1 - by0) / 2 * k);
    gl.uniform3fv(u.body, s.body); gl.uniform4f(u.bodyEnd, ...(s.end || s.body), s.end ? 1 + (g.slide || 0) : 0); gl.uniform3fv(u.accent, s.accent);
    if (s.liquid) {
      const l = s.liquid, small = Math.max(2, Math.min(bx1 - bx0, by1 - by0)), dep = Math.max(1, Math.min((3 + 22 * l.depth) * Math.min(1, .5 + small / 240), small * .24)), haze = l.blur * l.blur * 24;
      gl.uniform4f(u.lens, dep * k, dep * 1.8 * l.bend * k, l.fringe * .4, Math.min(1, haze / 1.8)); gl.uniform4f(u.lens2, l.vivid, l.shine, 1, l.shine * .42);
    } else { gl.uniform4f(u.lens, 0, 0, 0, 0); gl.uniform4f(u.lens2, 0, 0, 1, 0); }
    const h = g.hover; gl.uniform4f(u.hover, ...(h ? [h.x * k, h.y * k, h.rise * k, h.wide * k] : [-1e4, -1e4, 0, 1])); gl.uniform2f(u.hover2, h?.lean || 0, h?.lit || 0);
    gl.uniform4f(u.music, g.music, sonido.fase, g.tide, 0); gl.uniform1f(u.opacity, g.opacity); gl.uniform1f(u.neon, g.neon); gl.uniform1f(u.upside, g.upside);
    pone(0, this.fbo.a.t, u.sharp); pone(1, this.fbo.f.t, u.blur); pinta();
  }
  /** Sin tarjeta gráfica: un degradado y cristales lisos, para que todo se siga pudiendo usar. */
  sencilla() {
    this.el.classList.add('lista');
    if (this.cambio) { this.fondo = this.cambio.a; this.cambio = null; }
    [this.atras, this.frente].forEach((c, capa) => {
      if (!c) return; if (c.width !== this.w || c.height !== this.h) { c.width = this.w; c.height = this.h; }
      const x = this.ctx[capa]; x.clearRect(0, 0, this.w, this.h);
      if (!capa) { const g = x.createLinearGradient(0, 0, this.w, this.h); this.fondo.tones.forEach((t, i) => g.addColorStop(i / 3, css(t.map((v) => v * .8)))); x.fillStyle = g; x.fillRect(0, 0, this.w, this.h); }
      for (const g of this.grupos) if (g.capa === capa) for (const s of g.shapes) { x.globalAlpha = g.opacity; x.fillStyle = css(g.piel.body, s.cover != null ? .94 : .72); x.beginPath(); x.roundRect(s.x, s.y, Math.max(1, s.w), Math.max(1, s.h), Math.max(0, s.r)); x.fill(); x.globalAlpha = 1; }
    });
  }
  /** Una foto pequeña de un fondo, para elegirlo. */
  static foto(id, w = 208, h = 128) {
    const c = document.createElement('canvas'); c.width = w; c.height = h; const x = c.getContext('2d'), f = { ...FONDOS[id], tones: FONDOS[id].tones.map(rgb) };
    if (!enciende()) { const g = x.createLinearGradient(0, 0, w, h); f.tones.forEach((t, i) => g.addColorStop(i / 3, css(t))); x.fillStyle = g; x.fillRect(0, 0, w, h); return c; }
    if (lienzo.width < w || lienzo.height < h) { lienzo.width = Math.max(w, lienzo.width); lienzo.height = Math.max(h, lienzo.height); }
    gl.disable(gl.SCISSOR_TEST); gl.disable(gl.BLEND);
    Escena.prototype.papel.call({ hora: 42, mano: [0, 0] }, f, { f: null, w, h, y: lienzo.height - h });
    x.drawImage(lienzo, 0, 0, w, h, 0, 0, w, h); return c;
  }
  dibuja(dt) {
    for (const f of this.pasos) f(dt);
    if (!this.w || !this.h) return;
    if (!listo) return this.sencilla();
    const k = Math.min(NIVELES[nivel], Math.max(devicePixelRatio || 1, 1)) * Math.min(1, 2600 / this.w);
    this.tamanos(k); const o = this.fbo;
    if (!QUIETO) this.hora += dt * this.fondo.speed;
    for (const i of [0, 1]) this.mano[i] += (this.manoA[i] - this.mano[i]) * Math.min(1, dt * 3);
    gl.disable(gl.BLEND); gl.disable(gl.SCISSOR_TEST);
    this.papel(this.fondo, o.a);
    if (this.cambio) {
      const c = this.cambio; c.t = Math.min(1, c.t + dt * (QUIETO ? 100 : 1.5)); const e = c.t * c.t * (3 - 2 * c.t);
      this.papel(c.a, o.a, e); if (c.t >= 1) { this.fondo = c.a; this.cambio = null; }
    }
    if (this.grupos.length) {
      this.pasa('baja', BAJA, o.a, o.b, .8); this.pasa('baja', BAJA, o.b, o.c, 1); this.pasa('baja', BAJA, o.c, o.d, 1.1);
      this.pasa('sube', SUBE, o.d, o.e, .7); this.pasa('sube', SUBE, o.e, o.f, .7);
    }
    if (lienzo.width < o.W || lienzo.height < o.H) { lienzo.width = Math.max(lienzo.width, o.W); lienzo.height = Math.max(lienzo.height, o.H); }
    gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    for (const capa of this.frente ? [0, 1] : [0]) {
      gl.disable(gl.SCISSOR_TEST); gl.disable(gl.BLEND); gl.viewport(0, lienzo.height - o.H, o.W, o.H);
      if (capa) { gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT); } else { const { p, u } = prog('copia', COPIA); gl.useProgram(p); pone(0, o.a.t, u.t); pinta(); }
      gl.enable(gl.SCISSOR_TEST); gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA);
      for (const g of this.grupos) if (g.capa === capa) this.vidrio(g, k);
      gl.disable(gl.SCISSOR_TEST);
      const c = this.ctx[capa]; if (capa) c.clearRect(0, 0, o.W, o.H); c.drawImage(lienzo, 0, 0, o.W, o.H, 0, 0, o.W, o.H);
    }
    if (!this.lista) { this.lista = true; this.el.classList.add('lista'); }
  }
}

export let fps = 60; let media = 1 / 60;
cada((dt, t) => {
  media = mix(media, dt, .05); fps = 1 / media;
  let alguna = false;
  for (const e of escenas) if (e.ve && !document.hidden) { e.dibuja(dt); alguna = true; }
  if (!alguna || t < 3) return;
  // Si no llega a unas 45 por segundo durante un rato, se dibuja menos fino.
  if (dt > .023) { if (++lento > 45 && nivel < NIVELES.length - 1) { nivel++; lento = 0; } bien = 0; } else if (++bien > 60) { lento = 0; bien = 0; }
});
