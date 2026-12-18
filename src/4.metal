constant V accent=V(1,.235,.52),blue=V(.25,.155,1);
V canvas(U p,float t){
 float r=length(p),a=atan2(p.y,p.x);
 float k=s(19.,23.,t)*s(50.,47.,t);
 float f=s(0.,8.,t)*s(23.,17.,t);
 float d=ki(p/.187);
 return (.006*blue+.001*accent)*bell(r/.99)+accent*f*(.055*bell(r/.43)+.28*bell(p.y/.008)*bell(p.x/.7))+
 k*(blue*.09*bell(r/.54)+accent*(.55*bell((r-.211)/.003)+.075*bell((r-.24)/.04)+1.2*s(.009,-.008,d))+.36*blue*bell((r-.24)/.0019)*s(.2,.3,sin(40*a+3*t)));
}
vertex Point vert(uint i [[vertex_id]],constant float& t [[buffer(0)]]){
 float u=hash(i),v=hash(i+719485),w=hash(i+1923553),a=u*TAU;
 V col=mix(blue,accent,s(.12,.87,v));
 if(i<3900)return dust(i,t,col,.5);
 float start=s(0.,13.,t),lattice=s(14.,23.,t-.86*w),orbit=s(29.,39.,t-1.6*v);
 float end=s(48.,52.55,t-.4*u);
 V p=sphere(v,w)*(1.+2.*u);
 p=spin(p,t*.15,t*.11,0.);
 float r=.035+pow(w,1.3)*2.1;
 float ang=r*4.4-t*.6+float(i%5)*TAU/5.+.54*(v-.5)+.2*sin(12*r+t*.7);
 V spiral=V(polar(ang)*r,(v-.5)*.11+.08*sin(r*4.+t));
 spiral=spin(spiral,.15,.68+.34*sin(t*.4),t*.24);
 p=mix(p,spiral,start);
 float j=float(i%9)/4.-1.,k=float((i/9)%9)/4.-1.;
 V g=V(j,k,u*2.-1.);
 if(i%3==0)g=g.zxy;if(i%3==1)g=g.yzx;
 float cut=length(g);g=spin(g*.613,t*.38,t*.24,-t*.14);
 p=mix(p,g,lattice);
 float id=float(i%13);
 V path=V(polar(a+.56*t)*(.41+.061*id+.009*(v-.5)),.014*(w-.5));
 path=spin(path,.64+.051*id,.52*sin(id*3.+t*.41),id*2.4+t*.139);
 p=mix(p,path,orbit);
 p.xy=rot(p.xy,end*3.1)*(1.-end);
 float z=3./(3.-p.z*.53);
 float spark=pow(hash(i+532522),14.);
 float hot=bell((fract(u+.17*t+id*.372)-.5)/.041);
 float b=mix(.55,1.05+.74*hot,start)*mix(1.,.32*s(1.75,1.35,cut),lattice*(1.-orbit));
 b=mix(b,.122+hot*.83,orbit);
 b*=mix(1.,s(.222,.39,length(p.xy*z)),lattice*(1.-end))*s(.99,.44,end);
 col=mix(col,mix(blue,accent,hash(i%13)),orbit);
 col=mix(col,V(1.,.8,.74),spark*.68);
 float node=pow(abs(cos(u*8.*PI)),180.);
 float lit=bell((fract((j+k)*.14+u*.36-t*.25)-.5)/.08);
 b*=1.+lattice*(1.-orbit)*(node*5.+lit*2.6);
 col=mix(col,V(1.,.67,.43),lattice*(1.-orbit)*lit);
 float trail=bell((fract(u+.003*id)-.5)/.008);
 b*=1.+orbit*trail*5.;
 spark+=trail*orbit*1.5;
 return point(p.xy*z,z*(1.51+1.48*v+spark*2.35),col*b*(.2+1.6*spark)*(.84+.53*pulse(t)));
}
