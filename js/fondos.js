// Los fondos animados de Fluira, llevados de WGSL a GLSL. Cada uno pone su `paint`; lo demás lo comparten.
// `pliegues` es el de las fotos de la aplicación, dibujado aquí para que se mueva.

const BASE = `#version 300 es
precision highp float;
uniform vec2 size; uniform float time; uniform float beat; uniform vec2 hand;
uniform float zoom; uniform float much; uniform float soft; uniform float turn; uniform float light;
uniform vec3 tones[4];
in vec2 uv; out vec4 result;
const float TAU = 6.2831853;
float sat(float v){return clamp(v,0.,1.);}
float hash1(float n){return fract(sin(n*127.1)*43758.547);}
float hash2(vec2 p){vec3 q=fract(vec3(p.xyx)*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
vec2 hash22(vec2 p){vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));q+=dot(q,q.yzx+33.33);return fract((q.xx+q.yz)*q.zy);}
float noise(vec2 p){vec2 i=floor(p),f=p-i,u=f*f*f*(f*(f*6.-15.)+10.);
  return mix(mix(hash2(i),hash2(i+vec2(1,0)),u.x),mix(hash2(i+vec2(0,1)),hash2(i+vec2(1,1)),u.x),u.y);}
float cloud(vec2 p,int layers){float sum=0.,force=.5,all=0.;
  for(int i=0;i<layers;i++){sum+=noise(p)*force;all+=force;force*=.5;p=vec2(p.x*1.6-p.y*1.2,p.x*1.2+p.y*1.6)+17.3;}return sum/all;}
vec2 spin(vec2 p,float a){float c=cos(a),s=sin(a);return vec2(p.x*c-p.y*s,p.x*s+p.y*c);}
vec3 tone(float at){float t=sat(at)*3.;int i=min(int(t),2);float f=t-float(i);
  vec3 a=i==0?tones[0]:(i==1?tones[1]:tones[2]),b=i==0?tones[1]:(i==1?tones[2]:tones[3]);return mix(a,b,f*f*(3.-2.*f));}
vec3 glow(vec3 under,vec3 l){return 1.-(1.-clamp(under,0.,1.))*exp(-max(l,0.));}
float pixel(){return 1./size.y;}
`;

const MAIN = `
void main(){
  vec2 at=vec2((uv.x-.5)*size.x/size.y,.5-uv.y);
  vec3 c=paint(at,uv)*light;
  c+=(hash2(uv*size+fract(time)*61.)+hash2(uv*size+91.7)-1.)*(.8/255.);
  result=vec4(clamp(c,0.,1.),1.);
}`;

const PINTA = {
pliegues: `
float curva(float x,float n,float t){
  return -.62*x-.30*tanh((x+.10*sin(t*.31+n))*2.3)+.075*sin(x*2.1+n*.9+t*.35)+.03*sin(x*4.7-n*1.3-t*.22);
}
vec3 paint(vec2 at,vec2 uv){
  vec2 p=at/zoom+hand*vec2(.02,-.02);
  float t=time*.32;
  vec3 rgb=tones[0]*.7;
  for(int i=0;i<7;i++){
    float n=float(i);
    float high=1.10-n*.43-.05*sin(n*2.4)+.018*sin(t*.8+n*1.7)+beat*.012*sin(n*3.);
    float x=p.x+n*.045;
    float y=high+curva(x,n,t);
    float e=.004,slope=(curva(x+e,n,t)-curva(x-e,n,t))/(2.*e);
    float far=(y-p.y)/sqrt(1.+slope*slope);
    float one=pixel()/zoom;
    float inside=smoothstep(-one,one,far);
    rgb*=1.-.62*exp(-max(-far,0.)*mix(15.,7.,soft))*(1.-inside);
    float wide=.40+.06*sin(n*1.9+x*1.6);
    float d=sat(far/wide);
    float lit=.5+.5*sin(x*1.9+n*2.2+t*.5);
    vec3 c=mix(tones[3],tones[2],smoothstep(0.,mix(.10,.30,lit),d));
    c=mix(c,tones[1],smoothstep(.10+.16*lit,.70,d));
    c=mix(c,tones[0],.86*smoothstep(.50,1.05,d));
    c*=mix(.70,1.06,lit*.6+.4*sat(.7-d));
    c=glow(c,mix(tones[3],vec3(1),.4)*exp(-max(far,0.)/(one*1.7+.0009))*(.25+.6*lit));
    rgb=mix(rgb,c,inside);
  }
  return rgb;
}`,
olas: `
vec3 paint(vec2 at,vec2 uv){
  vec2 p=spin(at,turn);float t=time;
  vec3 rgb=mix(tones[1],tones[0],smoothstep(-.55,.5,p.y));
  int count=2+int(much*5.+.5);float x=p.x/zoom;
  for(int i=0;i<count;i++){
    float n=float(i),k=(n+.5)/float(count),away=hand.x*.04*(.3+k);
    float tall=(.075+.045*(1.-k))*(1.+beat*.7)*zoom;
    float a=(x+away)*(2.3+.55*n)+n*1.9+t*(.21+.05*n),b=(x+away)*(4.1-.35*n)-n*2.7-t*(.13+.04*n);
    float top=mix(.21,-.36,k)+tall*(sin(a)+.42*sin(b))+hand.y*.012*k;
    float slope=tall/zoom*((2.3+.55*n)*cos(a)+.42*(4.1-.35*n)*cos(b));
    float under=(top-p.y)/sqrt(1.+slope*slope),one=pixel(),inside=smoothstep(-one,one,under);
    vec3 color=mix(tones[2],tones[3],k);
    float body=mix(.10,.62,exp(-max(under,0.)*mix(3.2,9.,soft)))*mix(.75,1.,k);
    rgb=mix(rgb,color,inside*body);
    rgb*=1.-.20*exp(-max(-under,0.)*26.)*(1.-inside);
    float facing=clamp(.62+slope*.9,.15,1.),rim=exp(-abs(under-one*1.5)/(one*1.6+.0012))*facing;
    float sheen=exp(-max(under,0.)*42.)*inside*facing;
    rgb=glow(rgb,vec3(rim*.75+sheen*.22)*mix(color,vec3(1),.72));
  }
  return rgb;
}`,
seda: `
float fold(vec2 p){float t=time*.13;vec2 q=p*(1.55/zoom);
  q+=.50*sin(q.yx*1.05+vec2(t,-t*.8)+vec2(0,1.7));q+=.19*sin(q.yx*2.1+vec2(-t*1.2,t*.9)+vec2(2.1,.4));
  float a=q.x*1.45+q.y*.85+beat*.25,b=q.y*1.15-q.x*.55;
  return .62*sin(a*1.7+t)+.30*sin(a*3.6+1.3*sin(b*1.5+t*.7))+.10*sin(a*7.3+1.9*sin(b*2.2-t));}
vec3 paint(vec2 at,vec2 uv){
  vec2 p=spin(at+hand*vec2(.03,-.03),turn);float e=.0025,h=fold(p);
  vec2 slope=vec2(fold(p+vec2(e,0))-h,fold(p+vec2(0,e))-h)/e;
  vec3 n=normalize(vec3(-slope*mix(.05,.19,much),1.)),sun=normalize(vec3(-.50,.58,.64));
  float facing=dot(n,sun),half_=sat(dot(n,normalize(sun+vec3(0,0,1)))),tight=mix(90.,14.,soft);
  vec3 rgb=tone(smoothstep(-.05,1.04,facing+h*.07));rgb*=mix(.55,1.06,smoothstep(-.10,.75,facing));
  float shine=.30*pow(half_,tight*.28)+.62*pow(half_,tight);
  return glow(rgb,mix(tones[3],vec3(1),.45)*shine*smoothstep(.35,.95,facing));
}`,
aurora: `
vec2 curtain(vec2 p,float n){float t=time*.055,x=p.x/zoom;
  float fold=x+.16*sin(x*3.4+t*2.1+n*2.)+.05*sin(x*8.3-t*3.3+n);
  float sway=(noise(vec2(fold*1.3+t*(1.+.3*n),n*7.+t))-.5)*.36+(noise(vec2(fold*4.6-t*1.7,n*3.-t*2.))-.5)*.10;
  float foot=-.06+.115*n+sway,up=p.y-foot;
  float ray=.40+.66*noise(vec2(fold*17.+sway*30.,t*5.+n*9.))+.34*(noise(vec2(fold*58.+sway*50.,t*9.+n))-.5);
  float reach=mix(.07,.26,soft)*(.45+1.10*noise(vec2(fold*6.+n*5.,t*2.)));
  float body=up>0.?.30*exp(-up/(reach*.22))+.70*exp(-up/reach):exp(up/.016);
  float have=smoothstep(.24,.72,noise(vec2(fold*1.5-t*1.4+n*4.,n*11.+t*1.5))+much*.42-.10);
  return vec2(body*ray*have,sat(up/(reach*1.8)));}
vec3 sky(vec2 p){vec3 rgb=mix(tones[0]*1.35+tones[1]*.07,tones[0]*.85,smoothstep(-.28,.42,p.y));
  vec2 grid=p*95.,cell=floor(grid),seed=hash22(cell);
  float star=smoothstep(.09,0.,length(grid-cell-.2-seed*.6))*step(.90,hash2(cell+7.7));
  rgb+=star*(.45+.55*sin(time*(.6+seed.x*1.6)+seed.y*TAU))*.75;vec3 l=vec3(0);
  for(int i=0;i<3;i++){vec2 c=curtain(p,float(i));vec3 low=mix(tones[1],tones[3],float(i)*.42);l+=mix(low,tones[2],c.y)*c.x*(1.10-.26*float(i));}
  return glow(rgb,l*1.45*(1.+beat*.9));}
float bank(float x){return .014+.050*noise(vec2(x*2.6,4.))*noise(vec2(x*1.1,9.));}
vec3 paint(vec2 at,vec2 uv){float shore=-.25;vec2 p=at+vec2(hand.x*.02,0);
  if(p.y>shore){float x=p.x*120.,i=floor(x),tree=(1.-abs(fract(x)*2.-1.))*(.35+.65*hash1(i))*.017,trees=shore+bank(p.x)+tree;
    return mix(sky(p),tones[0]*.26,smoothstep(trees+pixel(),trees-pixel(),p.y));}
  float deep=shore-p.y,ripple=(noise(vec2(p.x*7.,deep*150./(.25+deep*3.)+time*.55))-.5)*(.012+deep*.13);
  vec2 m=vec2(p.x+ripple,shore+deep*1.75+abs(ripple)*.6);float edge=shore+bank(m.x)+.008;
  return mix(sky(m),tones[0]*.26,smoothstep(edge+.008,edge-.008,m.y))*mix(.70,.42,smoothstep(0.,.26,deep));
}`,
retro: `
vec3 paint(vec2 at,vec2 uv){float horizon=-.10+hand.y*.006,one=pixel(),y=at.y-horizon;vec3 rgb;
  if(y>0.){rgb=mix(tones[1],tones[0],pow(sat(y/.52),mix(.42,.85,soft)));
    vec2 grid=at*70.,cell=floor(grid),seed=hash22(cell);
    rgb+=smoothstep(.09,0.,length(grid-cell-.2-seed*.6))*step(.93,hash2(cell+2.))*smoothstep(.12,.40,y)*(.5+.5*sin(time*(.6+seed.x)+seed.y*TAU));
    float r=.225*zoom*(1.+beat*.05);vec2 q=vec2(at.x+hand.x*.012,y-r*.72);float d=length(q),level=sat((q.y+r)/(2.*r));
    vec3 sun=mix(tones[1]*1.05,tones[2],smoothstep(.10,.78,level));
    float band=fract(level*11.+time*.10),gap=mix(.62,0.,smoothstep(0.,.60,level)),sf=5.5*one/r+.002;
    float slit=gap<.01?1.:smoothstep(gap-sf,gap+sf,band);
    rgb=glow(rgb,tones[2]*.55*exp(-max(d-r,0.)*7.5)*(1.+beat));rgb=mix(rgb,sun,smoothstep(r+one,r-one,d)*slit);
    float peaks=.035+.115*abs(noise(vec2(at.x*4.6+3.,2.))*2.-1.)*smoothstep(.10,.75,abs(at.x))+.018*noise(vec2(at.x*17.,5.)),ridge=peaks-y;
    rgb=mix(rgb,tones[0]*.42,smoothstep(-one,one,ridge));rgb=glow(rgb,tones[3]*exp(-abs(ridge)/(one*1.4+.0008))*.55);
  }else{float far=.115/max(-y,.0005),cells=mix(3.,8.5,much);
    vec2 ground=vec2((at.x+hand.x*.02)*far*cells,far*cells*1.05+time*.62);float rush=far/max(-y,.0005)*cells*one;
    vec2 w=vec2(far*cells*one+abs(at.x)*rush,rush*1.05),near=abs(fract(ground-.5)-.5)/max(w,vec2(.0001));
    float wide=1.15*max(size.y/1080.,.7);vec2 calm=1.-smoothstep(vec2(.25),vec2(.62),w);
    vec2 line=(1.-smoothstep(vec2(wide-.5),vec2(wide+1.),near))*calm,halo=exp(-near/7.)*calm*.30;
    float lit=max(line.x,line.y)+max(halo.x,halo.y);
    rgb=mix(tones[0]*.40,tones[1]*.55,exp(y*16.));rgb=glow(rgb,tones[3]*lit*mix(1.6,.75,smoothstep(0.,-.40,y))*(1.+beat*.9));}
  return glow(rgb,mix(tones[2],tones[1],.5)*.85*exp(-abs(y)*46.));
}`,
montes: `
float ridge(float x,float n){float sum=0.,force=.55,q=x;for(int i=0;i<6;i++){float v=noise(vec2(q,n*9.+float(i)));
  sum+=force*mix(v,1.-abs(v*2.-1.),.48);force*=.46;q=q*2.05+5.1;}return sum;}
vec3 paint(vec2 at,vec2 uv){float one=pixel();vec3 rgb=mix(tones[1],tones[0],smoothstep(-.12,.50,at.y));
  vec2 seat=vec2(.30,.20)-hand*vec2(.010,-.010);float d=length(at-seat),r=.052*zoom;
  rgb=glow(rgb,tones[2]*(.62*exp(-max(d-r,0.)*6.5)+.35*exp(-max(d-r,0.)*26.))*(1.+beat*.6));
  rgb=mix(rgb,mix(tones[2],vec3(1),.55),smoothstep(r+one*1.5,r-one*1.5,d));int count=3+int(much*4.+.5);
  for(int i=0;i<count;i++){float n=float(i),k=(n+1.)/float(count);
    float x=(at.x*mix(.9,1.5,k))/zoom+n*13.7+time*.0085*k*k+hand.x*.045*k*k;
    float top=mix(.06,-.52,pow(k,1.12))+(ridge(x*mix(2.,1.25,k),n)-.32)*mix(.24,.42,k),under=top-at.y,inside=smoothstep(-one,one,under);
    vec3 color=mix(mix(tones[1],tones[3],.24),tones[3]*.62,pow(k,.85));
    float mist=smoothstep(0.,mix(.34,.20,soft),under)*mix(.35,.92,soft)*(1.-k*.72);
    float drift=.72+.56*(cloud(vec2(at.x*2.4-time*.018*(1.+n*.3),at.y*6.+n*3.),3)-.5);
    vec3 body=mix(color,mix(tones[1],tones[2],.22),sat(mist*drift));
    float rim=exp(-abs(under)/(one*2.+.0015))*exp(-abs(at.x-seat.x)*2.2)*.30*(1.-k*.6);
    rgb=mix(rgb,glow(body,tones[2]*rim),inside);}
  return rgb;
}`,
estrellas: `
vec3 field(vec2 p,float cells,float chance,float n){vec2 grid=p*cells,cell=floor(grid),seed=hash22(cell+n*17.);
  if(hash2(cell+n*3.3)>chance)return vec3(0);float d=length(grid-cell-.22-seed*.56),big=pow(hash2(cell+n*7.1),5.);
  float blink=.72+.28*sin(time*(.5+2.2*seed.x)+seed.y*TAU),core=smoothstep(.075+.10*big,0.,d),halo=big*.10*exp(-d*7.);
  return mix(vec3(1),mix(tones[2],tones[3],seed.x),.42)*(core*(.30+.95*big)+halo)*blink;}
vec3 paint(vec2 at,vec2 uv){vec2 drift=spin(vec2(time*.0035,0),turn),p=at/zoom,h=hand*vec2(.012,-.012);
  vec2 q=spin(p,.62)+drift*.4+h*.5,warp=vec2(cloud(q*2.2+3.1,4),cloud(q*2.2+9.4+time*.006,4))-.5;
  float gas=cloud(q*2.+warp*1.9,5),b0=(q.y+warp.x*.42)/mix(.13,.36,soft),belt=exp(-b0*b0),dust=smoothstep(.40,.74,cloud(q*4.3+warp*2.2+21.,5));
  vec3 rgb=mix(tones[0],tones[1]*.55,belt*smoothstep(.25,.85,gas)*.8);
  rgb=glow(rgb,(mix(tones[1],tones[2],gas)*smoothstep(.42,.85,gas)*belt*1.25+tones[3]*smoothstep(.62,.95,gas)*belt*.80)*(1.+beat*.7));
  rgb*=1.-.55*dust*belt;float many=.10+.34*much;
  rgb+=field(p+drift*.5+h,62.,many+.25*belt,1.)*.75;rgb+=field(p+drift+h*2.,34.,many,2.);rgb+=field(p+drift*1.8+h*3.5,15.,many*.75,3.)*1.15;
  float each=7.5,trn=floor(time/each),when=fract(time/each)*each;
  vec2 from_=(hash22(vec2(trn,4.))-vec2(.5,.15))*vec2(1.5,.6),way=normalize(vec2(hash1(trn)>.5?1.:-1.,-.45-.35*hash1(trn+2.))),head=from_+way*when*.95;
  float back=dot(head-at,way),side=abs(dot(at-head,vec2(-way.y,way.x)));
  float tail=smoothstep(0.,.004,back)*exp(-max(back,0.)*11.)*exp(-side*side/(.0000022+.000004*max(back,0.)));
  return rgb+tail*smoothstep(0.,.08,when)*smoothstep(.85,.45,when)*step(hash1(trn+5.),.72);
}`,
gotas: `
vec3 wall(vec2 p){float t=time*.05;vec2 q=p+.16*sin(p.yx*3.1+vec2(t,-t*1.4));
  vec3 rgb=mix(tones[0],tones[1],smoothstep(-.75,.75,q.x*.6+q.y+.25*sin(q.x*2.4+t*2.)));
  vec2 a=q-vec2(.45,-.22),b=q+vec2(.52,-.20);rgb=mix(rgb,tones[2],.85*exp(-dot(a,a)*5.));rgb=mix(rgb,tones[3],.75*exp(-dot(b,b)*6.5));
  float band=.5+.5*sin((q.x*.8+q.y*1.5)*13.+1.6*sin(q.x*2.2-t*3.)+t*4.);return rgb*(.94+.13*band*band);}
vec3 paint(vec2 at,vec2 uv){float t=time*.15;int count=5+int(much*11.);float field=0.;vec2 slope=vec2(0);
  for(int i=0;i<count;i++){float n=float(i),own=hash1(n+3.),r=(.045+.095*own*own)*zoom*(1.+beat*.25*hash1(n+9.));
    vec2 seat=vec2(.88*sin(t*(.40+.40*hash1(n))+n*2.13),.44*sin(t*(.52+.45*hash1(n+5.))+n*3.71)),d=at-seat-hand*vec2(.03,-.03)*hash1(n+1.);
    float away=dot(d,d)+.00002,force=r*r/away;field+=force*force;slope-=4.*force*force*d/away;}
  float steep=max(length(slope),.0001),own_r=4.*pow(field,1.25)/steep,inside=own_r-4.*field/steep,one=pixel(),cover=smoothstep(-one,one,inside);
  vec2 outward=-slope/steep;
  vec3 rgb=wall(at)*(1.-.34*smoothstep(-.060,.004,inside+.016*dot(outward,vec2(.45,-.89)))*(1.-cover));
  if(cover>0.){float thick=min(mix(.022,.070,soft)*zoom,own_r*.75),edge=clamp(1.-inside/thick,0.,1.),bend=edge*edge*edge;
    vec2 seen=at-outward*bend*.26*zoom;vec3 body=vec3(wall(seen+outward*bend*.012).r,wall(seen).g,wall(seen-outward*bend*.012).b);
    body=mix(body,vec3(1),.05+.06*edge);vec2 sun=normalize(vec2(-.55,.83));float lit=max(dot(outward,sun),0.),back=max(-dot(outward,sun),0.);
    float rim=exp(-inside/(.0030*zoom+one));body=glow(body,vec3(rim*(.16+1.30*lit*lit+.62*back*back*back)));
    body=glow(body,vec3(.46*smoothstep(.80,.97,lit)*smoothstep(.30,.52,edge)*smoothstep(.86,.66,edge)));body*=1.-.10*edge*back;rgb=mix(rgb,body,cover);}
  return rgb;
}`,
agua: `
float net(vec2 p,float t){vec2 i=floor(p),f=p-i;float near=9.,next=9.;
  for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 g=vec2(x,y),d=g+.5+.42*sin(t+hash22(i+g)*TAU)-f;float l=dot(d,d);if(l<near){next=near;near=l;}else if(l<next)next=l;}
  return sqrt(next)-sqrt(near);}
vec3 paint(vec2 at,vec2 uv){float t=time*.55,deep=1./(1.35-at.y*.95);
  vec2 p=vec2(at.x*deep,deep*1.25)*(5.6/zoom)+hand*vec2(.15,-.10);
  p+=.22*sin(p.yx*1.3+vec2(t*.6,-t*.45))+.10*sin(p.yx*3.1-vec2(t*.8,t*.5));
  float tight=mix(17.,5.,soft),a=exp(-net(p,t*.9)*tight),b=exp(-net(p*1.37+4.4,t*1.15+2.)*tight);
  float l=(a*b*1.8+.15*(a+b))*mix(.55,1.45,much)*(1.+beat*.7),high=smoothstep(-.55,.55,at.y);
  vec3 rgb=mix(tones[1],tones[0],pow(high,.8));rgb=glow(rgb,mix(tones[2],tones[3],sat(a*b*1.6))*l*mix(1.15,.18,high));
  float qx=at.x+.42*(.72-at.y),rays=cloud(vec2(qx*4.2+time*.035,time*.06),3)*cloud(vec2(qx*9.-time*.05,3.),2);
  return glow(rgb,tones[2]*smoothstep(.12,.55,rays)*.62*smoothstep(-.50,.50,at.y));
}`,
hilos: `
vec3 paint(vec2 at,vec2 uv){vec2 p=spin(at,turn)/zoom;float t=time*.24;
  vec3 rgb=mix(tones[1],tones[0],smoothstep(0.,.60,abs(p.y+.10*sin(p.x*1.6+t*.5))*1.15)),sum=vec3(0);
  int count=14+int(much*42.);float thin=(.55+1.1*soft)*max(pixel(),.0007)/zoom;
  for(int i=0;i<count;i++){float k=float(i)/float(count-1),s=k-.5,open_=.30+.70*(.5+.5*sin(p.x*1.25-t*.55));
    float y=.150*sin(p.x*1.9+t+s*1.7)*(1.+beat*.55)+.070*sin(p.x*4.3-t*1.35+s*4.6)+s*.46*open_+hand.y*.03*s;
    float slope=.285*cos(p.x*1.9+t+s*1.7)+.301*cos(p.x*4.3-t*1.35+s*4.6),d=abs(p.y-y)/sqrt(1.+slope*slope);
    float run=.42+.58*pow(.5+.5*sin(p.x*2.4-t*2.6+k*11.),3.),line=thin/(d+thin*.55);vec3 c=mix(tones[2],tones[3],k);
    sum+=c*line*line*run*.62+c*exp(-d*60.)*.012*run;}
  return glow(rgb,sum);
}`,
mezcla: `
vec3 paint(vec2 at,vec2 uv){float t=time*.10;vec2 p=spin(at,turn)/zoom+hand*vec2(.05,-.05);float bend=mix(.06,.30,much);
  p+=bend*sin(p.yx*2.9+vec2(t*1.3,-t)+vec2(.4,2.2));p+=bend*.55*sin(p.yx*5.3+vec2(-t*.9,t*1.7)+1.3);
  float tight=mix(24.,5.,soft),all=0.;vec3 sum=vec3(0);
  for(int i=0;i<8;i++){float n=float(i);vec2 home=vec2(-.72+.48*float(i%4),i>3?-.24:.24)+vec2(i>3?.22:0.,0);
    vec2 seat=home+vec2(.30*sin(t*(.8+.13*n)+n*2.4),.20*cos(t*(.7+.17*n)+n*4.1)),d=(p-seat)*vec2(.86,1.);int which=(i+i/4*2)%4;
    float w=exp(-dot(d,d)*tight)*(1.+beat*.6*float(which==3))+.0006;sum+=tones[which]*w;all+=w;}
  return sum/all;
}`,
};

export const fuente = (tipo) => BASE + PINTA[tipo] + MAIN;

const f = (tipo, es, en, tones, mas = {}) => ({ tipo, es, en, tones, speed: 1, zoom: 1, much: .4, soft: .5, turn: 0, light: 1, ...mas });

/** Los que se enseñan. Los colores y los ajustes son los de la aplicación. */
export const FONDOS = {
  atardecer: f('pliegues', 'Pliegues', 'Folds', [0x140f33, 0x56307a, 0xd9684f, 0xf4b98a]),
  grafito: f('pliegues', 'Pliegues de grafito', 'Graphite folds', [0x141416, 0x4a484d, 0x8d8586, 0xe4d8d4]),
  orquidea: f('pliegues', 'Pliegues de orquídea', 'Orchid folds', [0x10262c, 0x34466f, 0xa15fa8, 0xe79ad4]),
  marea: f('pliegues', 'Pliegues de marea', 'Tide folds', [0x0c2420, 0x255a5c, 0x7c5bb0, 0xc893e6]),
  olas: f('olas', 'Olas de cristal', 'Glass waves', [0x0b1424, 0x1c3a5e, 0x4f8fc9, 0xbfe3ff]),
  olasSol: f('olas', 'Olas al atardecer', 'Sunset waves', [0x2b1b3d, 0x6b3a6e, 0xe08a7a, 0xffd9b0], { much: .8, soft: .7, speed: .8 }),
  seda: f('seda', 'Seda negra', 'Black silk', [0x070708, 0x1e2024, 0x747a82, 0xf6f8fa], { zoom: .9, soft: .3, much: .6, turn: -50, speed: .7 }),
  sedaGrana: f('seda', 'Seda granate', 'Crimson silk', [0x1a0a12, 0x7a1f3d, 0xd9647a, 0xffe3d6], { turn: 35, soft: .35, much: .55 }),
  aurora: f('aurora', 'Aurora', 'Aurora', [0x07101f, 0x2bd98a, 0x7a4fe0, 0x35c6e8]),
  estrellas: f('estrellas', 'Cielo estrellado', 'Starry sky', [0x05070f, 0x2a2f6b, 0x7d6bd8, 0xf2a6c0]),
  retro: f('retro', 'Atardecer retro', 'Retro sunset', [0x120a2e, 0xe0457b, 0xffc56b, 0x35d6e8]),
  montes: f('montes', 'Montañas', 'Mountains', [0x3e5c8a, 0xf0c39a, 0xffe7b8, 0x223050]),
  noche: f('montes', 'Montañas de noche', 'Mountains at night', [0x0d1830, 0x31507a, 0xdce8f5, 0x0a1424], { much: .8, soft: .8 }),
  gotas: f('gotas', 'Gotas de cristal', 'Glass drops', [0x15233b, 0x32608f, 0xe59a6f, 0x7c6bd6]),
  agua: f('agua', 'Fondo del agua', 'Underwater', [0x043a5e, 0x0b6e8c, 0x63d3e0, 0xf2fff4]),
  hilos: f('hilos', 'Hilos de luz', 'Threads of light', [0x070a12, 0x142038, 0x4f8cff, 0xe58cff]),
  hilosOro: f('hilos', 'Hilos de oro', 'Golden threads', [0x0b0a08, 0x241c10, 0xe0a84f, 0xfff0c8], { much: .8, soft: .2 }),
  mezcla: f('mezcla', 'Colores que se mezclan', 'Blending colours', [0x2b1c33, 0x4e2f5c, 0xa8493f, 0x7d4a2c], { soft: .75 }),
};
