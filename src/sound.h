// Stereo score. A phrase spans eight beats at 128 BPM.
#include <math.h>
#define SR 48000
#define NS (60*SR)
#define TAU 6.28318530718f
#define BEAT .46875f
static float mixbuf[NS][2],room[NS][2];
static unsigned rng=48293;
static inline float noise(void){rng=rng*1664525u+1013904223u;return (int)rng*4.65661287e-10f;}
static inline float env(float a){a=fminf(1,fmaxf(0,a));return a*a*(3-2*a);}
static inline float sine(float cycles){return sinf(TAU*cycles);}
enum {PAD, BASS, GLASS, KICK, TICK, RISE, HIT, SNARE, LEAD};
static void play(int type,float start,float len,float midi,float amp,float pan,float wet){
 int a=lrintf(SR*start),n=fminf(len*SR,NS-a);
 float f=440*exp2f((midi-69)/12),l=sqrtf(.5f-.5f*pan)*amp,r=sqrtf(.5f+.5f*pan)*amp;
 float lp=0,lp2=0,detune=(SIZECLASS==4?.005f:.0025f);
 for(int i=0;i<n;++i){
  float t=i*(1.f/SR),p=f*t,v=0,z=noise(),w=t/len;
  lp+=.055f*(z-lp);lp2+=.03f*(lp-lp2);
  switch(type){
   case PAD:
    v=(.48f*sine(p+.04f*sine(.31f*t))+.29f*sine(p*(1+detune))+.23f*sine(p*(1-detune))+.15f*sine(2*p+.03f*sine(.23f*t))+.06f*sine(3*p))
      *env(t/.88f)*env((len-t)/1.8f)*(.92f+.08f*sine(.44f*t+pan));break;
   case BASS:
    v=(sine(p)+.21f*sine(2*p)+.09f*sine(3*p))*env(t/.045f)*env((len-t)/.21f)*(.8f+.2f*env(fmodf(t,BEAT)/.18f));break;
   case GLASS:
    v=env(t/.008f)*expf(-3.3f*t)*(sine(p+.23f*expf(-9*t)*sine(2*p))+.34f*sine(2.003f*p)+.12f*sine(3.99f*p)*expf(-4*t));break;
   case LEAD:
    v=env(t/.013f)*expf(-1.48f*t)*(.77f*sine(p+.012f*sine(4*t))+.2f*sine(1.002f*p)+.26f*sine(2.001f*p)*expf(-t*1.7f)+.16f*sine(3.005f*p)*expf(-t*5));break;
   case KICK:
    v=env(t/.002f)*expf(-10*t)*(sine(49*t+2.7f*(1-expf(-42*t)))+.24f*z*expf(-160*t));break;
   case TICK:v=(z-5*lp)*expf(-55*t)*env(t/.0008f);break;
   case SNARE:v=(z-lp*3+lp2*2+.38f*sine(185*t)*expf(-22*t))*expf(-15*t)*env(t/.003f);break;
   case RISE:v=(lp2*5+lp*1.3f+.08f*sine(t*110+330*t*w*w))*w*w*w*env((len-t)/.07f);break;
   case HIT:v=env(t/.004f)*(.63f*sine(40*t+4*(1-expf(-9*t)))*expf(-2*t)+(.42f*lp+2.8f*lp2)*expf(-1.22f*t));break;
  }
  v*=env((len-t)/.012f);
  mixbuf[a+i][0]+=v*l;mixbuf[a+i][1]+=v*r;
  room[a+i][0]+=v*l*wet;room[a+i][1]+=v*r*wet;
 }
}
static void compose(const unsigned char *s){
 for(int j=0;j<15;j++){
  float t=j*8*BEAT;int root=s[j],third=3+s[16+j],ch[]={0,third,7,12,14,19};
  float power=j<3?.54f:j<6?.77f:j<9?.92f:j<13?1.f:j==13?.53f:.72f;
  for(int m=0;m<6;m++)play(PAD,t,5.55f,root+12+ch[m],(.078f-.006f*m)*power,(m%2?1:-1)*(.19f+.12f*m),.58f);
  play(BASS,t,j==14?5:3.74f,root,.19f*power,0,.06f);
  int steps=j<3?2:j<6?8:j<13?16:0;
  for(int i=0;i<steps;i++){
   int pick=s[32+((i+(j%2)*2)%8)];
   float t0=t+i*3.75f/steps;
   if(SIZECLASS==16&&i%4==3)continue;
   play(GLASS,t0,1.95f,root+24+ch[pick]+(SIZECLASS==4?12:0),(.066f+.045f*(i%4==0))*power,.65f*sine(i*.19f+j*.3f),.78f);
  }
  if(j<13){
   play(LEAD,t+(j%2?1:0)*BEAT,3.55f,root+24+ch[j%3==0?4:2],.153f,.16f,.74f);
   if(j%2||j>=9)play(LEAD,t+4.5f*BEAT,2.7f,root+24+ch[j%2?1:3],.117f,-.2f,.81f);
  }
  if(j>=3&&j<13)for(int b=0;b<8;b++){
   float bt=t+b*BEAT;
   if((b%4==0)||(j>=6&&(b==3||b==6))||(SIZECLASS==4&&b%2==0))play(KICK,bt,.55,0,.36*power,0,.075);
   if(j>=6&&b%4==2)play(SNARE,bt,.44,0,.095f,.04,.58);
   if(j>=5)play(TICK,bt+.5*BEAT,.16,0,.055f,.42f*sine(b*.17f),.3);
   if(j>=9)play(TICK,bt+.75*BEAT,.13,0,.023f,-.33,.22);
  }
  if(j==0||j==3||j==6||j==9||j==11||j==14){
   if(j)play(RISE,t-2.81f,2.81f,0,.19f,-.12f,.62f);
   play(HIT,t,3.7f,0,j==0?.33f:.61f,0,.6f);
  }
 }
 play(LEAD,52.5f,4,36+s[14],.21,-.19,.7);play(LEAD,52.5f+BEAT,4,31+s[14],.225,.17,.73);
 play(LEAD,52.5f+2*BEAT,5,24+s[14],.25,0,.88);
 // Damped feedback delay network. The orthogonal mix spreads early reflections.
 static float d[4][6400],h[4];int idx[4]={0},lengths[]={3581,4231,5297,6151};float peak=.001;
 for(int i=0;i<NS;i++){
  if(i>=16875){room[i][0]+=.38f*room[i-16875][1];room[i][1]+=.38f*room[i-16875][0];}
  float sum=0;
  for(int k=0;k<4;k++){h[k]+=.59f*(d[k][idx[k]]-h[k]);sum+=h[k];}
  for(int k=0;k<4;k++){d[k][idx[k]]=room[i][k%2]+.82f*(.5f*sum-h[k]);idx[k]=(idx[k]+1)%lengths[k];}
  for(int k=0;k<2;k++){
   float v=tanhf(1.43f*(mixbuf[i][k]+.21f*(h[k]+h[k+2])+.19f*room[i][k]))*env((NS-i)/(2.3f*SR))*env(i/(.05f*SR));
   mixbuf[i][k]=v;peak=fmaxf(peak,fabsf(v));
  }
 }
 for(int i=0;i<NS;i++)for(int k=0;k<2;k++)mixbuf[i][k]*=.88f/peak;
}
