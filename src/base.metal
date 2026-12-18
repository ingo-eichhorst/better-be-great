#include <metal_stdlib>
using namespace metal;
constant float PI=3.14159265, TAU=6.283185307,beat=.46875;
#define V float3
#define U float2
float s(float a,float b,float t){float x=saturate((t-a)/(b-a));return x*x*(3.-2.*x);}
float bell(float x){return exp(-x*x);}
float pulse(float t){return exp(-fract(t/beat)*6.);}
float hash(uint x){x^=x>>16;x*=0x7feb352du;x^=x>>15;x*=0x846ca68bu;x^=x>>16;return float(x)*2.3283064e-10;}
U rot(U p,float a){float c=cos(a),b=sin(a);return U(c*p.x-b*p.y,b*p.x+c*p.y);}
U polar(float a){return U(cos(a),sin(a));}
V spin(V p,float a,float b,float c){p.xz=rot(p.xz,a);p.yz=rot(p.yz,b);p.xy=rot(p.xy,c);return p;}
V sphere(float u,float v){float y=2.*v-1.;U l=polar(u*TAU)*sqrt(max(0.,1.-y*y));return V(l.x,y,l.y);}
float box(U p,U b){U q=abs(p)-b;return length(max(q,0.))+min(0.,max(q.x,q.y));}
float line(U p,U a,U b){U d=b-a;return length(p-a-d*saturate(dot(p-a,d)/dot(d,d)));}
float ring(U p,float r,float w){return abs(length(p)-r)-w;}
float ki(U p){
 float a=box(p-U(.495,0),U(.113,.5));
 float b=box(p+U(.505,0),U(.113,.5));
 float c=max(abs((p.y-p.x-.305)*.707)-.107,box(p-U(-.16,.11),U(.347,.39)));
 float d=max(abs((p.y+1.32*p.x+.218)*.603)-.109,box(p+U(.016,.205),U(.246,.295)));
 return min(min(a,b),min(c,d));
}
struct Point{float4 pos [[position]];float size [[point_size]];half3 color;};
Point point(U p,float size,V rgb){
 Point v;v.pos=float4(p*U(.5625,1),0,1);v.size=clamp(size,1.,88.);v.color=half3(max(rgb,0.));return v;
}
Point dust(uint id,float t,V col,float gain){
 float u=hash(id+532),v=hash(id+3552),z=fract(hash(id)*.997+t*.028);
 U p=(U(u,v)-.5)*U(4.5,2.7)*(1.55-z)+.07*U(sin(t*.45+v*40.),cos(t*.17+u*41.));
 float r=pow(z,8.)*33.;
 return point(p,1.8+r,col*gain*s(0.,.2,z)*s(1.,.9,z)*(.08+.45*hash(id+21))/(1.+r*r*.115));
}
fragment half4 dotFrag(Point v [[stage_in]],float2 uv [[point_coord]]){
 half2 d=half2(uv)*2.h-1.h;half q=dot(d,d);half k=saturate(1.h-q);
 return half4(v.color*(k*k*k+.045h*k),1);
}
vertex float4 plane(uint i [[vertex_id]]){return float4(i==1?3.:-1.,i==2?3.:-1.,0,1);}
U coords(float4 p){return (p.xy-U(960,540))*U(1,-1)/540.;}
