constant V accent=V(.12,1.,.81),ice=V(.14,.41,1.),pearl=V(1,.85,.58);
V canvas(U p,float t){
 float r=length(p);
 float a=atan2(p.y,p.x);
 float k=s(25.,31.,t)*s(50.,47.,t);
 float rad=.201+.008*pulse(t);
 V c=V(.002,.009,.014)*bell(length(p-U(0,.15))/1.18);
 c+=k*(.052*accent*bell(r/.412)+.65*accent*bell((r-rad)/.003)+.84*V(.81,1.,.905)*s(.012,-.012,ki(p/.164)));
 c+=k*ice*.19*bell((r-rad-.02)/.02)*s(.51,.6,cos(74.*a-t));
 return c;
}
V helix(float f,float j,float t){
 float a=f*17.-t*1.84;
 return V(3.9*f-1.95,.447*j*polar(a));
}
V knot(float a,float phase){
 float r=.735+.279*cos(3.*a+phase);
 return V(polar(2.*a)*r,.345*sin(3.*a+phase));
}
vertex Point vert(uint i [[vertex_id]],constant float& t [[buffer(0)]]){
 float u=hash(i),v=hash(i+623456),w=hash(i+915623),f=float(i%1440)/1440.;
 float a=u*TAU;
 V color=mix(ice,accent,w);
 if(i<3800)return dust(i,t,color,.67);
 float wave=s(0.,10.,t),dna=s(11.,18.,t-.9*w),net=s(22.5,30.,t-1.34*u),world=s(35.,42.,t-1.81*v),end=s(48.,52.45,t-.4*v);
 float j=float((i/1440)%169)/168.;
 float x=f*4.6-2.3,z=j*2.-1.;
 float y=.29*sin(2.9*x+2.6*z-1.23*t)+.171*cos(4.4*x-1.7*z+t*.78)+.066*sin(5.*z+5.*x+t*2.7);
 V p=V(x,y+.13*z,z);
 p.y+=.078*pulse(t)*sin(2.9*x+2.6*z-1.23*t);
 p=spin(p,.1*sin(t),.4*sin(t*.5),.142*sin(.37*t));
 p+=sphere(u,w)*(1.-wave)*(.3+v*1.24)*(.8+.24*sin(a+t*1.7));
 float strength=.29+.5*pow(abs(z),5.);
 float size=1.78+.93*v;
 float h=i%2==0?1.:-1.;
 bool rung=i%10<3;
 V strand=helix(rung?floor(u*74.)/74.:f,rung?2.*v-1.:h,t);
 if(!rung)strand+=sphere(u,w)*.058*v;
 strand=spin(strand,.29*sin(t*.55),0.,.49*sin(.28*t));
 p=mix(p,strand,dna);
 float fly=bell((fract(f-.26*t)-.5)/.054);
 strength=mix(strength,rung?.087:.081+.54*fly,dna);
 color=mix(color,pearl,dna*(rung?.33:fly));
 float b=TAU*f+.29*t;
 V node=knot(b,.66*t);
 V normal=normalize(cross(normalize(knot(b+.002,.66*t)-node),V(0,0,1)));
 float off=j*TAU+6*b+1.8*t;
 node+=.092*(normal*cos(off)+V(0,0,1)*sin(off))*(.5+.5*sin(j*74.));
 node=spin(node,.69*cos(.35*t),.79*sin(.24*t),t*.28);
 p=mix(p,node,net);
 strength=mix(strength,.115+.7*fly,net);
 float lat=(floor(j*84.)/84.-.5)*PI;
 V ball=V(cos(lat)*polar(TAU*f),sin(lat)).xzy;
 if(i%3==0){ball=V(cos(PI*f),sin(PI*f)*polar(j*18*PI)).yxz;}
 ball=spin(ball,t*.26,.4*cos(.22*t),.27);
 p=mix(p,ball*(.81+.013*sin(9.*lat-4.*t)+.01*pulse(t)),world);
 strength=mix(strength,.17+.36*fly,world);
 if(i%14==1){
  float k=float(i%11);
  V arc=spin(V(polar(a+t*.38)*(1.+.037*k),0.),1.11,.1,k*.76+.16*t);
  p=mix(p,arc,world);
  strength=mix(strength,.37+1.33*bell((u-.5)/.025),world);color=mix(color,pearl,world);
 }
 p.xy=rot(p.xy,end*2.8)*(1.-end);
 float scale=3.1/(3.1-.63*p.z);
 strength*=s(.99,.51,end)*mix(1.,s(.216,.32,length(p.xy*scale)),net*(1.-end));
 float bright=pow(v,27.);
 return point(p.xy*scale,size*scale+bright*1.92,color*strength*(.685+bright*1.46)*(.87+.22*pulse(t)));
}
