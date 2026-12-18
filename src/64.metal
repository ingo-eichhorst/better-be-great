constant V accent=V(1.,.342,.073),gold=V(1.,.614,.22),sky=V(.064,.413,1.),cyan=V(.151,.714,1.),snow=V(1.,.924,.81);
float rnd(U p){return hash(uint(int(p.x)*371+int(p.y)*713239));}
float noise2(U p){
 U q=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(rnd(q),rnd(q+U(1,0)),f.x),mix(rnd(q+U(0,1)),rnd(q+1.),f.x),f.y);
}
float radius(float t){return 1.57-.79*s(0.,10.,t)+.013*sin(t*1.52)+.26*s(9.,12.,t);}
float pupil(float t){return .414-.118*s(1.,6.,t)+.013*sin(t*2.7)+.043*s(7.,10.,t);}
U irisCenter(float t){return U(-.47,.125)*(1.-s(0.,8.5,t))+.015*polar(.81*t);}
V iris(U p,float t){
 U q=(p-irisCenter(t))/radius(t);
 float r=length(q),a=atan2(q.y,q.x)-.058*t,b=pupil(t);
 float z=(r-b)/(1.-b),m=sin(a*23.+z*8.)*.0025+sin(a*71.-z*2.)*.0013;
 float f=noise2(U(a*27.,z*3.+t*.047));
 float n=noise2(U((a+m)*109.,z*7.));
 float g=noise2(U((a+m)*312.,z*5.+.09*t));
 float ridge=.264+.13*(f-.5)+.043*sin(23.*a);
 float l=(.16+.63*n+g*g*1.14)*(.31+.98*f)*(.28+.62*bell((z-.32)/.43));
 float bend=bell((z-ridge)/.032);
 float eye=s(-.005,.014,z)*s(1.,.77,z);
 V c=mix(accent,sky,s(.12,.61,z+.41*(f-.5)+.18*n))*l*.32;
 c+=gold*(.53*bend*(g+.16)*f+.78*bell(z/.047)*(.14+n)*g);
 c+=sky*(.13*bell((z-.89)/.061)*g+.1*bell((z-.645)/.11)*f*f);
 c*=eye*(.17+.64*s(.2,4.1,t));
 c+=sky*.019*bell((r-.97)/.1)+sky*.017*bell((r-b)/.041);
 // Specular highlights on a curved cornea.
 U h=(q-U(-.242+.035*sin(t*.71),.243))*U(1.,1.61);
 h=rot(h,.52);
 c+=V(.47,.78,1.)*(.105*bell(length(h)/.155)+1.4*bell(length(h)/.043)+.59*bell(length(h+U(.081,.014))/.014));
 c+=sky*.037*bell((r-.71)/.044)*bell((q.x-.43)/.23)*s(.2,.6,-q.y);
 return c;
}
// Planar circuit board. The camera straightens as the die comes into focus.
float roll(float t){return .52*s(31.,21.,t)-.093*sin(t*.68);}
float tilt(float t){return .86*s(29.,20.,t)+.42*s(30.,36.,t);}
float zoom(float t){return .98+.49*s(29.,20.,t)+.19*s(30.,34.,t);}
U project(U p,float t){
 p=rot(p,roll(t));float z=sin(tilt(t))*p.y;
 p.y*=cos(tilt(t));return p*zoom(t)/(1.+.267*z);
}
U unproject(U p,float t){
 p/=zoom(t);float y=p.y/(cos(tilt(t))-.267*p.y*sin(tilt(t)));
 return rot(U(p.x*(1.+.267*y*sin(tilt(t))),y),-roll(t));
}
V metalDie(U p,float t){
 U q=unproject(p,t);float r=length(q);
 float d=box(q,U(.282))-.028;
 float a=atan2(q.y,q.x);
 float edge=bell((d-.005)/.0038)+.39*bell((d-.037)/.0027)+.43*bell((d+.047)/.0028);
 float phase=.5+.5*cos(a*3.+t*1.32);
 V c=mix(sky,accent,phase)*(.058*bell(d/.088)+edge*(.311+phase*.57));
 U f=abs(q);
 float side=max(f.x,f.y),across=min(f.x,f.y);
 float pins=bell((fract(across*37.)-.5)/.275)*s(.258,.239,across)*s(.352,.366,side)*s(.43,.39,side);
 c+=pins*(.37*gold+.24*sky*phase);
 float mask=s(-.018,-.029,d);
 float core=ki(q/.251);
 float halo=bell(max(core,0.)/.127);
 float show=s(22.33,23.2,t);
 c+=mask*(.009*sky+show*(snow*s(.005,-.005,core)*1.12+accent*(.204*halo+.058*bell(r/.23))*(.71+.36*pulse(t))));
 c+=cyan*mask*(.084*bell((q.y+.116*sin(t*1.49))/.0026)*s(.235,.212,abs(q.x)));
 // Fine routed tracks beneath the moving signals.
 float stride=.03125;
 float lane=across/stride;
 float x=floor(lane),progress=side-.425;
 float path=lane-min(max(0.,progress-.5*hash(uint(x+74.))),.24)/stride;
 float wires=bell((fract(path)-.5)/.055)+.32*bell((fract(path+.27)-.5)/.035);
 float boards=s(.444,.467,side)*(.18+.82*s(.035,.2,side-across));
 c+=boards*sky*.086*wires;
 c+=boards*cyan*.008*bell((fract(side*5.)-.5)/.023);
 return c;
}
float earthSize(float t){return .744+.65*s(41.,33.,t)+.069*s(42.,49.,t);}
float longitude(float t){return (t-44.)*.134+.197;}
U earthCenter(float t){return U(.34,-.53)*s(42.,33.,t);}
V planet(U p,float t){
 U q=(p-earthCenter(t))/earthSize(t);
 float r=length(q),b=r-1.;
 U sun=polar(2.46-.61*sin(.29*t));
 float light=dot(q,sun);
 float h=bell(length(q-sun)/.51);
 V c=sky*(.095*bell(b/.127)+.32*bell(b/.024)+.65*bell(b/.0041))*(.73+.52*light);
 c+=accent*h*(.49*bell(b/.19)+1.229*bell(b/.017));
 c+=sky*(.003+.062*pow(r,6.)*(1.+light))*s(1.,.984,r);
 c+=gold*(.82*bell(length(q-sun)/.034)+.25*bell((q.y-sun.y)/.004)*bell((q.x-sun.x)/.71));
 return c;
}
V canvas(U p,float t){
 V c=V(.0012,.0038,.0091)*bell(length(p)/1.52);
 if(t<12.)c+=iris(p,t)*s(.1,2.4,t)*s(11.92,9.25,t);
 if(t>9.&&t<24.)c+=sky*(.017+.019*sin(2.7*p.x+1.5*p.y+t*.59))*bell(length(p)/1.23)*s(9.,12.,t)*s(23.,20.,t);
 if(t>19.&&t<35.)c+=metalDie(p,t)*s(19.77,22.58,t)*s(34.85,32.36,t);
 if(t>33.&&t<51.)c+=planet(p,t)*s(33.64,37.,t)*s(50.9,48.73,t);
 float flash=bell((t-11.25)/.29)+bell((t-22.5)/.24)+bell((t-33.75)/.36)+bell((t-52.5)/.26);
 c+=flash*(accent*(.141*bell(length(p)/.94)+.629*bell(p.y/.009)*bell(p.x/.918))+gold*.79*bell(length(p)/.119));
 return c;
}
struct Light{U p;float size;V rgb;};
Light blendLight(Light a,Light b,float m){
 return Light{mix(a.p,b.p,m),mix(a.size,b.size,m),mix(a.rgb,b.rgb,m)};
}
Light fiber(uint i,float t,float u,float v,float w){
 uint id=i/216;
 float f=float(i%216)/216.;
 float a=hash(id)*TAU+.058*t;
 float b=pupil(t),phase=hash(id+6371);
 float r=b+(1.-b)*(f+.014*(v-.5));
 float curl=(.0015+.011*phase)*sin(21.*f+51.*phase+.121*t)+.023*sin(5.*f+23.*phase+.39*t);
 a+=curl+.003*(w-.5);
 float wave=bell((f-fract(.411*t+phase))/.086);
 U pos=irisCenter(t)+polar(a)*r*radius(t);
 float k=s(0.,5.42,t-1.42*v);
 pos+=polar(5.*u+t*.16)*(.14+w*1.35)*(1.-k);
 float bright=pow(phase,6.);
 V c=mix(accent,sky,s(.12,.74,f+.3*(phase-.5)));
 c=mix(c,snow,.52*bright);
 float e=(.027+.48*bright)*(.63+.52*u+wave*1.61)*s(1.,.75,f)*(.18+.82*k);
 return Light{pos,1.33+1.26*v+wave*bright*1.76,c*e};
}
// Each set of three axons starts at the same moving cell.
V soma(int3 xyz,float t){
 uint id=uint(xyz.x+xyz.y*381+xyz.z*1793+641);
 V p=V(xyz)*V(.51,.46,.88);
 p+=V(hash(id),hash(id+1372),hash(id+3192))*V(.414,.38,.77)-V(.207,.19,.385);
 p+=.072*V(sin(1.3*t+p.y*7.),cos(.83*t+p.z*8.),sin(.57*t+p.x*4.));
 if(all(xyz==int3(0)))p=V(0);
 return p;
}
Light nerve(uint i,float t,float u,float v,float w){
 uint link=i/540,id=link/3;
 int3 base=int3(int(id%11)-5,int((id/11)%8)-4,int(id/88)-1);
 int3 delta=link%3==0?int3(1,0,0):link%3==1?int3(0,1,0):int3(0,0,1);
 if(link%3==0&&hash(link)>.41)delta.y=1;
 if(link%3==1&&hash(link+717)>.53)delta.z=1;
 float f=float(i%540)/539.;
 V a=soma(base,t),b=soma(base+delta,t);
 float phase=hash(link+237);
 float e=min(f,1.-f),bulge=bell(e/.038),tip=bell(e/.008);
 V p=mix(a,b,f)+sphere(u,v)*w*(.0028+.031*bulge);
 p+=sin(PI*f)*V(.037*sin(4.*f+phase*TAU+t),.028*cos(7.*f+phase*TAU+t*.71),.038*cos(5.*f+t));
 p=spin(p,.42*(t-16.),.24*sin(.73*t),.212*sin(t*.71));
 float proj=1.48/(1.59-.54*p.z);
 proj*=1.22+.33*cos(.62*(t-13.));
 float packet=bell((f-fract(t/(beat*2.)+floor(phase*5.)*.2))/.079);
 float focus=abs(p.z-.61*sin(.71*t));
 float blur=pow(min(1.45,focus),3.)*3.4;
 float hot=pow(hash(id+8129),2.);
 V c=mix(sky,accent,s(.42,.64,phase));
 c=mix(c,gold,packet*.86);
 float gain=.104+.117*phase+packet*1.29+(.55+hot*2.7)*bulge+1.1*tip;
 float width=1.43+.75*v+3.*tip+1.4*packet+blur;
 gain*=.71/(1.+blur*blur*.18);
 gain*=.89+.31*pulse(t);
 return Light{p.xy*proj,width,c*gain};
}
Light trace(uint i,float t,float u,float v,float w){
 uint lane=i/3000;
 float f=float(i%3000)/3000.;
 float j=float(lane%36)-17.5;
 float x=.349+f*2.86;
 float m=hash(lane%36+1337);
 float y=j*.0148+sign(j)*clamp(x-.461-.009*abs(j),0.,abs(j)*.032);
 y+=sign(j)*clamp(x-1.31-.011*abs(j),0.,abs(j)*.019);
 float phase=hash(lane+953);
 float shift=fract(f+.36*t+phase);
 float bolt=bell((shift-.5)/.041);
 float lineGlow=bell((shift-.49)/.134);
 float core=bell((shift-.49)/.006);
 V c=mix(sky,accent,s(.28,.61,m));
 float width=1.56+.42*v+core*2.52;
 float intensity=(.026+.13*phase+bolt*.35+lineGlow*.21+core*1.36)*(.37+.62*m);
 if(i%7==0){y+=(w-.5)*.021;intensity*=.53;}
 if(i%11==0){
  x=.469+.119*floor(u*12.)+.006*(v-.5);
  y=j*.0148+sign(j)*clamp(x-.461-.009*abs(j),0.,abs(j)*.032)+.004*(w-.5);
  intensity=.062+.24*bolt;width=2.1;
 }
 U q=rot(U(x,y),PI*.5*float(lane/36));
 return Light{project(q,t),width,c*intensity};
}
// Longitude and latitude of the hubs. Links are curved in 3D space.
constant U hub[]={
 U(13,52),U(-74,41),U(139,36),U(2,49),U(77,28),U(121,31),U(-46,-23),U(31,30),
 U(-122,38),U(18,-34),U(-.1,51),U(104,1),U(37,56),U(-99,19),U(151,-34),U(55,25),
 U(4,6),U(-3,40),U(29,41),U(37,-1),U(116,40),U(72,19),U(10,60),U(114,22),
 U(-58,-35),U(-79,44),U(-9,39),U(-118,34),U(12,42),U(32,-26),U(-17,15),U(100,14)};
V geodetic(U ll,float t){
 U a=ll*PI/180.;a.x-=longitude(t);
 V p=V(sin(a.x)*cos(a.y),sin(a.y),cos(a.x)*cos(a.y));
 p.yz=rot(p.yz,.32);p.xy=rot(p.xy,-.123);
 return p;
}
float isLand(U ll){
 int2 k=int2(floor((ll+U(180,90))*(768./360.)));
 if(k.y<0||k.y>383)return 0.;
 k.x=(k.x+768)%768;
 return float((land[k.y*24+(k.x>>5)]>>(k.x&31))&1u);
}
Light globe(uint i,float t,float u,float v,float w){
 V p,c;float width,gain;
 if(i<342000){
  float lat=asin((float(i/760)+.5)/225.-1.)*180./PI;
  float lon=(float(i%760)+.5*float((i/760)%2))*(360./760.)-180.;
  U ll=U(lon,lat);
  ll+=.32*(U(u,v)-.5);
  float mask=isLand(ll+.52*(U(v,w)-.5));
  p=geodetic(ll,t);
  float edge=s(0.,.59,p.z);
  float patch=noise2(ll*.21);
  float lights=pow(u,7.)*s(.12,.93,patch)*s(78.,50.,abs(lat));
  float wave=bell((fract(lon/360.+t*.141)-.5)/.062);
  c=mix(sky,cyan,.29+.57*patch);
  c=mix(c,gold,s(.064,.26,lights));
  gain=mix(.005,(.198+.4*patch+.39*wave)*(.31+.7*w)+lights*3.5,mask)*(.62+.52*edge);
  width=1.46+mask*(.81+1.65*lights);
  gain*=s(-.002,.073,p.z);
 }else if(i<414000){
  uint id=(i-342000)/1000;
  float f=float(i%1000)/999.;
  uint A=id%32,B=uint(hash(id+6212)*31.999);
  if(A==B)B=(B+11)%32;
  V a=geodetic(hub[A],t),b=geodetic(hub[B],t);
  float arc=.098+.29*hash(id+178);
  p=normalize(mix(a,b,f))*(1.+arc*sin(f*PI));
  float phase=fract(t/(beat*4.)+hash(id+1737));
  float bright=bell((phase-f)/.029),tail=bell((phase-f)/.1);
  c=mix(accent,sky,step(.6,hash(id+8911)));
  c=mix(c,snow,.81*bright);
  width=1.96+bright*1.83;
  gain=.322+.51*tail+1.11*bright;
  gain*=s(.062,.35,dot(a,b)+1.)*s(35.,42.,t-hash(id+683)*2.);
  gain*=max(s(-.05,.05,p.z),s(1.,1.05,length(p.xy)));
 }else{
  uint id=i%32;
  p=geodetic(hub[id],t);
  float r=.032*u*u;
  p.xy+=polar(v*TAU)*r;
  width=1.9+1.56*w;
  c=mix(accent,snow,1.-u);gain=(.14+.24*pulse(t))*(1.-u)*s(0.,.3,p.z)*s(34.,38.,t);
 }
 return Light{earthCenter(t)+earthSize(t)*p.xy,width,c*gain};
}
vertex Point vert(uint i [[vertex_id]],constant float& t [[buffer(0)]]){
 float u=hash(i+72143),v=hash(i+574481),w=hash(i+1701443);
 if(i<6200)return dust(i,t,mix(sky,gold,w),.59);
 if(t>53.)return point(U(3.),1.,V(0.));
 Light l={U(0),1.,V(0)};
 float net=s(8.7,12.27,t-.72*v),board=s(18.9,22.69,t-.95*w),world=s(31.87,36.89,t-.93*u);
 if(net<1.)l=fiber(i,t,u,v,w);
 if(net>0.&&board<1.)l=blendLight(l,nerve(i,t,u,v,w),net);
 if(board>0.&&world<1.)l=blendLight(l,trace(i,t,u,v,w),board);
 if(world>0.)l=blendLight(l,globe(i,t,u,v,w),world);
 float collapse=s(48.69,52.46,t-.38*w);
 l.p=rot(l.p,collapse*(3.28+u*.44))*(1.-collapse);
 l.rgb*=s(.994,.55,collapse);
 return point(l.p,l.size,l.rgb);
}
