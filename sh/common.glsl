uniform vec4 U[24];
uniform sampler2D N,A,F;
out vec4 O;
#define T U[0].x
#define B U[0].y
#define KK U[0].z
#define AAP U[0].w
#define R U[1].xy
#define FADE U[1].z
#define RO U[2].xyz
#define FOV U[2].w
#define BP U[6].xyz
#define WH (U[10].x+BL)
#define WS U[10].y
#define FL U[10].z
#define PO U[10].w
#define GLS U[11].x
#define SCF U[11].y
#define HB U[11].w
#define TRV (U[16].x+BL)
#define Q U[17]
#define Q2 U[18]
const float PI=3.14159265;
float BL=0.;vec2 AP=vec2(0.); /* where in the shutter and in the lens this sample is */
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
float h1(float n){return fract(sin(n*12.9898)*43758.5453);}
float h2(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float n2(vec2 x){vec2 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return textureLod(N,(i+f+.5)/256.,0.).y;}
float n3(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);vec2 u=i.xy+vec2(37.,17.)*i.z+f.xy;vec2 g=textureLod(N,(u+.5)/256.,0.).yx;return mix(g.x,g.y,f.z);}
float fb2(vec2 p){float a=.5,s=0.;for(int i=0;i<5;i++){s+=a*n2(p);p=mat2(1.6,1.2,-1.2,1.6)*p;a*=.5;}return s;}
float fb3(vec3 p){float a=.5,s=0.;for(int i=0;i<4;i++){s+=a*n3(p);p=p.yzx*2.03+3.1;a*=.5;}return s;}
float fall(float r){float q=sqrt(r);return q*r/1.5+2.*q-log((q+1.)/(q-1.));} /* far-away clock time a freely falling thing still needs at radius r (rs = c = 1) */
vec2 u2(vec2 a,vec2 b){return a.x<b.x?a:b;}
float cap(vec3 p,vec3 a,vec3 b,float r){vec3 q=p-a,d=b-a;return length(q-d*clamp(dot(q,d)/dot(d,d),0.,1.))-r;}
float con(vec3 p,vec3 a,vec3 b,float r,float s){vec3 q=p-a,d=b-a;float h=clamp(dot(q,d)/dot(d,d),0.,1.);return length(q-d*h)-mix(r,s,h);}
float ell(vec3 p,vec3 r){float k=length(p/r);return k*(k-1.)/length(p/(r*r));}
float sm(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float bx(vec3 p,vec3 b,float r){p=abs(p)-b;return length(max(p,0.))+min(max(p.x,max(p.y,p.z)),0.)-r;}

/* ---- the sloth, the bicycle, and nothing else that matters ----
 materials: 1 fur 2 nose 3 smile 4 eye 5 claw 6 paint 7 chrome 8 rubber 9 leather 10 mask 11 scarf 12 shades 13 lamp 14 face */
vec2 sloth(vec3 p){
  vec3 q=vec3(p.xy,abs(p.z));
  bool rt=p.z>0.;
  /* wheels (one evaluated, mirrored in x) */
  vec2 w=p.xy-vec2(p.x<0.?-1.5:1.5,1.);
  float r=length(w);
  vec2 d=vec2(length(vec2(r-.93,p.z))-.068,8.);
  d=u2(d,vec2(length(max(abs(vec2(r-.845,p.z))-vec2(.022,.03),0.))-.008,7.));
  float n=PI/9.,a=mod(atan(w.y,w.x)+WH,n)-n*.5;
  d=u2(d,vec2(max(length(vec2(r*sin(a),q.z-.1*(1.-r/.85)))-.009,r-.85),7.));
  d=u2(d,vec2(max(r-.065,q.z-.14),7.));
  d=u2(d,vec2(max(length(max(abs(vec2(r-1.07,p.z))-vec2(.004,.075),0.))-.01,(p.x<0.?-w.x*.35:w.x*.6)-w.y+.1),6.));
  /* frame */
  float f=cap(p,vec3(-.25,.95,0),vec3(-.62,2.2,0),.05);
  f=min(f,cap(p,vec3(-.25,.95,0),vec3(1.06,2.08,0),.06));
  f=min(f,cap(p,vec3(-.6,2.12,0),vec3(.98,2.36,0),.048));
  f=min(f,cap(p,vec3(1.1,1.98,0),vec3(.96,2.48,0),.07));
  f=min(f,cap(q,vec3(-.25,.95,.07),vec3(-1.5,1.,.13),.03));
  f=min(f,cap(q,vec3(-.6,2.1,.05),vec3(-1.5,1.,.13),.026));
  f=min(f,cap(q,vec3(1.1,2.,.1),vec3(1.24,1.55,.12),.036));
  f=min(f,cap(q,vec3(1.24,1.55,.12),vec3(1.5,1.,.13),.032));
  d=u2(d,vec2(f,6.));
  /* steel */
  f=cap(p,vec3(-.62,2.2,0),vec3(-.7,2.5,0),.032);
  f=min(f,cap(p,vec3(.96,2.48,0),vec3(.92,2.72,0),.035));
  f=min(f,cap(q,vec3(.92,2.72,0),vec3(.9,2.74,.46),.028));
  vec2 c=p.xy-vec2(-.25,.95);
  float cr=length(c);
  f=min(f,max(abs(cr-.24)-.035,abs(p.z-.14)-.012));
  vec3 pd=(rt?U[14]:U[15]).xyz;
  vec3 ab=vec3(-.25,.95,.2);
  f=min(f,cap(q,ab,vec3(pd.xy+vec2(0.,-.07),.2),.028));
  f=min(f,cap(q,vec3(-.25,.95,0),ab,.04));
  f=min(f,cap(p,vec3(-.25,1.2,.14),vec3(-1.5,1.09,.14),.013));
  f=min(f,cap(p,vec3(-.25,.7,.14),vec3(-1.5,.91,.14),.013));
  d=u2(d,vec2(f,7.));
  f=min(bx(q-vec3(pd.xy+vec2(0.,-.075),.34),vec3(.11,.018,.1),.01),cap(q,vec3(.9,2.74,.46),vec3(.6,2.68,.52),.042));
  f=min(f,sm(ell(p-vec3(-.82,2.55,0),vec3(.27,.085,.21)),cap(p,vec3(-.8,2.56,0),vec3(-.4,2.57,0),.055),.1));
  d=u2(d,vec2(f,9.));
  d=u2(d,vec2(con(p,vec3(1.08,2.34,0),vec3(1.24,2.34,0),.06,.11),13.));

  /* lanky legs, furred, with three curved claws on the pedals */
  vec3 kn=(rt?U[12]:U[13]).xyz;
  d=u2(d,vec2(con(q,kn,pd,.09,.06),1.));
  vec3 ft=pd+vec3(.08,-.01,0.);
  d=u2(d,vec2(ell(q-ft,vec3(.14,.05,.08)),1.));
  d=u2(d,vec2(min(min(cap(q,ft+vec3(.05,.01,.05),ft+vec3(.26,-.1,.09),.022),cap(q,ft+vec3(.06,0.,0.),ft+vec3(.32,-.12,.01),.022)),cap(q,ft+vec3(.05,.01,-.045),ft+vec3(.26,-.1,-.07),.022)),5.));
  /* hunched shaggy torso: round shoulders, high back, short neck */
  vec3 e=p-vec3(-.38,3.22,0);
  e.xy=rot(.58)*e.xy;
  float b=ell(e,vec3(.88,.66,.58));
  b=sm(b,ell(p-vec3(-.7,3.62,0),vec3(.56,.48,.46)),.24);
  b=sm(b,ell(p-vec3(-1.02,3.18,0),vec3(.4,.36,.38)),.18);
  b=sm(b,con(q,vec3(-.36,2.95,.28),kn,.28,.095),.18);
  float hb=HB;
  vec3 h=vec3(.4+hb*.36,4.46+hb*.2,0);
  b=sm(b,con(p,vec3(.02,3.68,0),h,.3,.28),.18);
  b=sm(b,ell(p-h,vec3(.55,.53,.51)),.12);
  b=sm(b,ell(q-h-vec3(-.18,.08,.4),vec3(.16,.22,.1)),.08);
  float bm=1.;
  /* very long arms reaching the bars */
  vec3 sho=vec3(-.04,3.72,.28),elb=vec3(.4,3.18,.62),hdn=vec3(.88,2.74,.46);
  float g=con(q,sho,elb,.145,.105);
  g=min(g,con(q,elb,hdn,.11,.08));
  g=sm(g,ell(q-hdn,vec3(.1,.065,.075)),.04);
  b=sm(b,g,.08);
  d=u2(d,vec2(b,bm));
  /* three long curved claws wrapping the grip */
  d=u2(d,vec2(min(min(cap(q,hdn+vec3(.02,-.01,.055),hdn+vec3(.26,-.22,.12),.028),cap(q,hdn+vec3(.03,-.02,0.),hdn+vec3(.32,-.26,.015),.028)),cap(q,hdn+vec3(.02,-.01,-.05),hdn+vec3(.26,-.22,-.1),.028)),5.));
  /* cream face disc; mask, smile painted flush in shading */
  vec3 fa=p-h;
  d=u2(d,vec2(ell(fa-vec3(.36,-.02,0),vec3(.24,.3,.34)),14.));
  d=u2(d,vec2(ell(fa-vec3(.54,-.03,0),vec3(.07,.06,.075)),2.));
  vec3 ey=vec3(p.xy,abs(p.z))-h-vec3(.48,.1,.2);
  d=u2(d,vec2(length(ey)-.038,4.));
  if(GLS>.0){
    vec3 gg=vec3(p.xy,abs(p.z))-h-vec3(.14,.08+(1.-GLS)*2.2,0.);
    float v=ell(gg,vec3(.56,.36,.38)),l=mix(.06,-.22,smoothstep(.08,.26,q.z))+.26*max(-gg.x,0.),kk=-gg.x-.01;
    d=u2(d,vec2(max(abs(v)-.008,max(max(gg.y-.18,l-gg.y),kk))*.8,12.));
    d=u2(d,vec2(min(max(abs(v)-.024,max(abs(gg.y-.19)-.024,kk))*.8,cap(gg,vec3(0.,.16,.36),vec3(-.46,.1,.26),.026)),6.));
  }
  if(SCF>0.){
    vec3 s=p-h+vec3(.06,.38,0);s.xy=rot(-.2)*s.xy;
    f=length(vec2(length(s.xz)-.24,s.y*.75))-.07;
    float l=clamp((.42-p.x)/1.9,0.,1.);
    vec3 v=p-vec3(0.,h.y-.38+.18*sin(p.x*3.4+T*11.)*l+.1*l,.12+.22*sin(p.x*2.3+T*8.)*l);
    v.y+=v.z*.3;
    float gg=length(max(vec3(abs(p.x+.53)-.95,abs(v.y)-.11-.05*l,abs(v.z)-.012),0.))-.012;
    d=u2(d,vec2(min(f,gg*.6),11.));
  }
  return d;
}
vec3 bn(vec3 p,float e){
  vec3 n=vec3(0.);
  for(int i=0;i<4;i++){vec3 k=.5773*(2.*vec3(((i+3)>>1)&1,(i>>1)&1,i&1)-1.);n+=k*sloth(p+k*e).x;}
  return normalize(n);
}
vec2 bbox(vec3 ro,vec3 rd){
  float z=.95;
  vec3 c=vec3(.05,2.7,0),b=vec3(2.7,2.85,z);
  vec3 m=1./rd,n=m*(ro-c),k=abs(m)*b,a=-n-k,e=-n+k;
  return vec2(max(max(a.x,a.y),a.z),min(min(e.x,e.y),e.z));
}
/* returns t, material (0 = miss), nearest miss distance */
vec3 march(vec3 ro,vec3 rd,float mx,int st){
  vec2 b=bbox(ro,rd);
  float t=max(b.x,0.),e=min(b.y,mx),m=0.,nr=9.;
  if(t<e)for(int i=0;i<st;i++){
    vec2 d=sloth(ro+rd*t);
    nr=min(nr,d.x);
    if(d.x<.0009*t){m=d.y;break;}
    t+=d.x;
    if(t>e)break;
  }
  return vec3(t,m,nr);
}
float shad(vec3 ro,vec3 rd,float k,int st){
  vec2 b=bbox(ro,rd);
  float t=max(b.x,.03),s=1.;
  if(t<b.y)for(int i=0;i<st;i++){
    float d=sloth(ro+rd*t).x;
    s=min(s,k*d/t);
    t+=clamp(d,.03,.5);
    if(s<.02||t>b.y)break;
  }
  s=clamp(s,0.,1.);return s*s*(3.-2.*s);
}
float occ(vec3 p,vec3 n){
  float o=0.;for(int i=1;i<4;i++){float h=.09*float(i*i);o+=max(h-sloth(p+n*h).x,0.)/h*.33;}
  return clamp(1.-o,0.,1.);
}
/* world <-> bike */
vec3 toB(vec3 v){return vec3(dot(v,U[7].xyz),dot(v,U[8].xyz),dot(v,U[9].xyz));}
vec3 toW(vec3 v){return U[7].xyz*v.x+U[8].xyz*v.y+U[9].xyz*v.z;}
/* albedo + shaggy fur. g = gloss, rf = mirror */
vec3 mat(float m,vec3 p,inout vec3 n,out float g,out float rf){
  g=.15;rf=0.;
  vec3 c=vec3(1.);
  if(m<1.5||(m>9.5&&m<10.5)){
    float shg=n3(p*vec3(18.,42.,18.)),stk=n3(p*vec3(8.,55.,8.)+2.);
    n=normalize(n+(n3(p*vec3(22.,60.,22.))-.5)*.55+vec3(.04,.18,.02)*(stk-.5));
    c=mix(vec3(.4,.32,.26),vec3(.26,.2,.16),shg*.65+stk*.35);
    c=mix(c,vec3(.5,.4,.32),smoothstep(3.5,4.5,p.y)*.25);
    g=.07;
  }else if(m<2.5){c=vec3(.06,.04,.03);g=.5;}
  else if(m<3.5){c=vec3(.12,.07,.05);g=.2;}
  else if(m<4.5){c=vec3(.012);g=3.;rf=.12;}
  else if(m<5.5){c=vec3(.2,.15,.1);g=.45;}
  else if(m<6.5){c=U[19].xyz;g=2.;rf=.12;}
  else if(m<7.5){c=vec3(.7,.72,.75);g=2.;rf=.6;}
  else if(m<8.5){c=vec3(.025);n=normalize(n+vec3(0.,0.,.4*sin(atan(p.y-1.,p.x+(p.x<0.?1.5:-1.5))*90.+WH*90.)));g=.15;}
  else if(m<9.5){c=vec3(.34,.13,.05);g=.5;}
  else if(m<11.5){c=vec3(.85,.03,.05);g=.1;}
  else if(m<12.5){c=.5+.5*cos(6.2831*(p.y*1.8+n.y*.3-n.x*.3+vec3(.85,.33,.62)));g=4.;rf=.3;}
  else if(m<13.5){c=vec3(1.,.95,.75);g=1.;}
  else {
    vec3 fa=p-vec3(.4+HB*.36,4.46+HB*.2,0);
    float tear=min(length((fa-vec3(.47,.1,.19))*vec3(1.,1.25,1.)),length((fa-vec3(.47,.1,-.19))*vec3(1.,1.25,1.)));
    float smile=abs(length(vec2(fa.x-.44,fa.y+.2))-.12);
    c=vec3(.84,.72,.54);
    if(tear<.22)c=vec3(.07,.045,.03);
    if(smile<.018&&fa.y<-.14&&abs(fa.z)<.12)c=vec3(.1,.06,.04);
    g=.22;
  }
  return c;
}
vec4 render(vec2 fc);
vec3 ray(vec2 fc){vec2 u=(2.*fc-R)/R.y;return normalize(U[3].xyz*u.x+U[4].xyz*u.y+U[5].xyz*FOV);}
/* shaggy fur: cheap overlapping tufts. returns shade, bends the normal */
float plume(vec3 p,inout vec3 n){
  float q=n3(p*vec3(14.,36.,14.)),r=n3(p*vec3(7.,58.,7.)+3.);
  n=normalize(n+vec3(q-.5,(r-.5)*1.4,n3(p.yzx*22.)-.5)*.42);
  return .7+.22*q+.16*r;
}
void skin(float m,vec3 p,inout vec3 n,inout vec3 a,inout float g){
    if(m<1.5||m>9.5&&m<10.5){float f=plume(p,n);a=mix(vec3(.4,.32,.26),vec3(.24,.19,.15),n3(p*vec3(10.,28.,10.)))*f;}
    if(m==2.){a=vec3(.055,.035,.025);g=.35;}
    if(m==14.){
      vec3 fa=p-vec3(.4+HB*.36,4.46+HB*.2,0);
      float tear=min(length((fa-vec3(.47,.1,.19))*vec3(1.,1.25,1.)),length((fa-vec3(.47,.1,-.19))*vec3(1.,1.25,1.)));
      float smile=abs(length(vec2(fa.x-.44,fa.y+.2))-.12);
      a=vec3(.86,.74,.56)*(.92+.08*n2(p.xy*8.));
      if(tear<.22)a=vec3(.065,.04,.028);
      if(smile<.018&&fa.y<-.14&&abs(fa.z)<.12)a=vec3(.1,.06,.04);
      g=.22;
    }
}
/* sunlight leaking through thin parts, 0 to 1 */
float leak(vec3 p,vec3 l,vec3 n){return smoothstep(-.09,.12,sloth(p+l*.2).x)*smoothstep(.5,-.3,dot(n,l));}
