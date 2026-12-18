fragment half4 background(float4 pixel [[position]],constant float& t [[buffer(0)]]){
 U p=coords(pixel);
 return half4(half3(max(canvas(p,t),0.)),1);
}
// Custom geometric capitals, height 1, baseline 0.
float rect(U p,float x,float y,float a,float b){return box(p-U(x+a,y+b)*.5,U(a-x,b-y)*.5);}
float arcD(U p,float x,float y,float r){return abs(length(p-U(x,y))-r)-.097;}
float glyph(U p,int g){
 float stem=rect(p,0.,0.,.20,1.);
 if(g==0){ // B
  float a=min(arcD(p,.402,.721,.182),arcD(p,.423,.291,.194));
  return min(stem,min(max(a,.394-p.x),min(rect(p,0.,.812,.407,1.),min(rect(p,0.,.456,.423,.627),rect(p,0.,0.,.43,.19)))));
 }
 if(g==1)return min(stem,min(rect(p,.1,.818,.664,1.),min(rect(p,.1,.414,.602,.593),rect(p,.1,0.,.675,.182))));
 if(g==2)return min(rect(p,.285,0.,.488,1.),rect(p,0.,.811,.773,1.));
 if(g==3){
  float top=min(max(arcD(p,.4,.674,.229),.39-p.x),min(rect(p,.1,.812,.402,1.),rect(p,.1,.35,.404,.533)));
  return min(stem,min(top,max(abs(p.x+.606*p.y-.626)*.855-.101,abs(p.y-.205)-.205)));
 }
 if(g==4){ // G
  float a=max(arcD(p,.507,.5,.413),min(min(p.y-.523,.73-p.y),p.x-.554));
  return min(a,min(rect(p,.513,.363,1.01,.537),max(rect(p,.814,.05,1.01,.44),arcD(p,.507,.5,.413))));
 }
 float a=max(abs(abs(p.x-.455)+.363*p.y-.346)*.94-.102,abs(p.y-.5)-.5);
 return min(a,rect(p,.18,.19,.73,.359));
}
float mark(U p){
 const int letters[]={0,1,2,2,1,3,0,1,4,3,1,5,2};
 const float widths[]={.72,.675,.773,.75,1.02,.91};
 p+=U(5.778,.5);float d=10;
 for(int k=0;k<13;k++){
  int g=letters[k];
  if(p.x>-.055&&p.x<widths[g]+.055)d=min(d,glyph(p,g));
  p.x-=widths[g]+.083+(k==5||k==7?.328:0.);
 }
 return d;
}
fragment half4 finish(float4 pixel [[position]],constant float& t [[buffer(0)]],texture2d<float> field [[texture(0)]],texture2d<float> glow [[texture(1)]],texture2d<float> haze [[texture(2)]]){
 constexpr sampler sm(coord::normalized,address::clamp_to_edge,filter::linear);
 U uv=pixel.xy/U(1920,1080),p=coords(pixel);
 V raw=field.sample(sm,uv).rgb;
 V c=raw+.64*glow.sample(sm,uv).rgb+.76*haze.sample(sm,uv).rgb;
 c*=1.-.39*dot(uv-.5,uv-.5);
 c=1.-exp(-c*1.35);
 c=pow(max(c,0.),V(.54))+V(.009,.015,.029);
 float intro=s(52.38,53.96,t);
 if(t>51.){
  float a=s(51.5,52.65,t);
  U z=p-U(0,mix(0.,.263,intro));
  float r=length(z),angle=atan2(z.y,z.x);
  float rays=abs(sin(12.*(angle-.19*t+2.6*r)));
  float stamp=s(.122,.118,r)*s(.038,.041,r)*s(.44,.19,rays);
  c+=accent*(stamp*intro+.17*bell(r/.17)+.94*bell(r/.027)*(1.-intro))*a;
  U q=(p+U(0,.104+.048*(1.-intro)))/(.178+.007*(1.-intro));
  float mask=s(.006,-.006,mark(q));
  c=mix(c,V(.976,.969,.942),mask*s(52.41,53.44,t-.32*p.x));
 }
 float grain=hash(uint(pixel.x)+1920*uint(pixel.y)+2073600*uint(t*30))-.5;
 c+=grain*.005;
 return half4(half3(c*s(0.,.9,t)*s(60.,58.24,t)),1);
}
