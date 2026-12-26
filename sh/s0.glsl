/* act I: a masterpiece */
float sg(vec2 p,vec2 a,vec2 b){vec2 q=p-a,d=b-a;return length(q-d*clamp(dot(q,d)/dot(d,d),0.,1.));}
float el(vec2 p,vec2 r){float k=length(p/r);return k*(k-1.)/length(p/(r*r));}
vec3 C;float px;
void fil(float d,vec3 c){C=mix(C,c,smoothstep(px,-px,d));}
void ink(float d,float w,vec3 c){C=mix(C,c,smoothstep(px,-px,abs(d)-w));}
void sha(float d,vec3 c){fil(d,c);ink(d,.032,vec3(.05));}
vec4 render(vec2 fc){
  vec2 u=(2.*fc-R)/R.y;
  float z=Q.x;px=1.5*z/R.y;
  vec2 p=Q.yz+u*z;
  float s=Q.w,ez=smoothstep(.11,.45,z),am=.075*min(1.,z/3.)*ez; /* ez: the pupil leaves the black hole as a true circle */
  float fr=mix(1.5,1.5,1.);
  vec2 wo=vec2(n2(p*fr+s*7.3),n2(p*fr+40.+s*3.7))-.5;
  p+=wo*am;
  float bo=.07*mod(s,2.),an=-s*.55;
  C=vec3(1.);
  /* sun */
  vec2 su=p-vec2(4.1,4.75);
  for(int i=0;i<7;i++){float a=float(i)*.9+.2;vec2 d=vec2(cos(a),sin(a));ink(sg(su,d*.72,d*1.08),.035,vec3(1.,.8,.1));}
  fil(length(su)-.55,vec3(1.,.87,.2));
  /* ground */
  ink(p.y+.07-.05*p.x*.2,.045,vec3(.25,.7,.25));
  /* wheels, allegedly */
  vec2 a=p-vec2(-1.55,.95),b=p-vec2(1.62,.8);
  ink(length(a)-.95,.045,vec3(.1));ink(length(b)-.76,.045,vec3(.1));
  for(int i=0;i<3;i++){float t=an+float(i)*PI/3.;vec2 d=vec2(cos(t),sin(t));ink(sg(a,-d*.93,d*.93),.018,vec3(.45));d=vec2(cos(t*1.2),sin(t*1.2));ink(sg(b,-d*.7,d*.7),.018,vec3(.45));}
  /* frame that would not pass inspection */
  vec3 rd=vec3(.88,.15,.15);
  ink(sg(p,vec2(-1.5,1.),vec2(-.7,2.05)),.05,rd);ink(sg(p,vec2(-.7,2.05),vec2(1.15,1.95)),.05,rd);
  ink(sg(p,vec2(-1.5,1.),vec2(-.05,.85)),.05,rd);ink(sg(p,vec2(-.05,.85),vec2(1.15,1.95)),.05,rd);
  ink(sg(p,vec2(1.75,.95),vec2(1.12,2.4)),.05,rd);ink(sg(p,vec2(.85,2.5),vec2(1.35,2.42)),.05,vec3(.1));
  ink(sg(p,vec2(-1.05,2.22),vec2(-.5,2.2)),.07,vec3(.1));
  p.y-=bo;
  /* lanky sloth legs and three-toed claws */
  vec3 fu=vec3(.52,.37,.24),dk=vec3(.08,.05,.04),sk=vec3(.84,.72,.54);
  float sw=.13*sin(s*1.6);
  sha(sg(p,vec2(-.42,2.72),vec2(-.38+sw,1.55))-.07,fu);sha(sg(p,vec2(-.08,2.72),vec2(.08-sw,1.48))-.07,fu);
  sha(el(p-vec2(-.28+sw,1.48),vec2(.16,.07)),fu);sha(el(p-vec2(.18-sw,1.42),vec2(.16,.07)),fu);
  ink(sg(p,vec2(-.22+sw,1.46),vec2(-.02+sw,1.28)),.028,dk);ink(sg(p,vec2(-.22+sw,1.46),vec2(-.08+sw,1.22)),.026,dk);ink(sg(p,vec2(-.22+sw,1.46),vec2(-.28+sw,1.24)),.026,dk);
  ink(sg(p,vec2(.22-sw,1.4),vec2(.42-sw,1.22)),.028,dk);ink(sg(p,vec2(.22-sw,1.4),vec2(.48-sw,1.18)),.026,dk);ink(sg(p,vec2(.22-sw,1.4),vec2(.34-sw,1.16)),.026,dk);
  /* hunched shaggy body, long arms, round head */
  sha(el((p-vec2(-.46,3.28))*rot(.28),vec2(1.12,.7)),fu);
  sha(sg(p,vec2(-.02,3.62),vec2(.48,3.18))-.13,fu);
  sha(sg(p,vec2(.48,3.18),vec2(1.12,2.58))-.1,fu);
  sha(el(p-vec2(1.12,2.56),vec2(.12,.08)),fu);
  ink(sg(p,vec2(1.16,2.54),vec2(1.38,2.32)),.03,dk);ink(sg(p,vec2(1.16,2.54),vec2(1.42,2.46)),.028,dk);ink(sg(p,vec2(1.16,2.54),vec2(1.32,2.26)),.028,dk);
  sha(sg(p,vec2(.16,3.78),vec2(.42,4.18))-.18,fu);
  sha(length(p-vec2(.56,4.5))-.58,fu);
  fil(el(p-vec2(.74,4.48),vec2(.38,.36)),sk);
  fil(el(p-vec2(.68,4.66),vec2(.17,.13)),dk);
  fil(el(p-vec2(.92,4.66),vec2(.17,.13)),dk);
  fil(el(p-vec2(1.08,4.48),vec2(.12,.1)),dk);
  ink(sg(p,vec2(.9,4.28),vec2(1.14,4.34)),.024,dk);
  vec2 e=p-wo*am-vec2(.86,4.68);
  float bl=Q2.x;
  e+=wo*am*.4;
  fil(el(e,mix(vec2(.0846),vec2(.085,.085*bl+.004),ez)),vec3(0.));
  return vec4(pow(C,vec3(2.2)),1.);
}
