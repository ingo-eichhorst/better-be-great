#include <stdint.h>
#if VERSION == 0 || VERSION == 64
#include "atlas.h"
// Each consecutive pair is the start and end of a horizontal span.
static uint32_t mask[384][24];
__attribute__((export_name("coastlines")))
uint32_t *coastlines(void){
 unsigned i=0;
 for(unsigned row=0; row<384; ++row){
  unsigned n=spans[i++];
  while(n--){
   unsigned x=spans[i++], right=spans[i++];
   for(;x<right;++x)mask[row][x/32]|=1u<<(x&31);
  }
 }
 return &mask[0][0];
}
#else
__attribute__((export_name("coastlines")))
uint32_t *coastlines(void){return 0;}
#endif
__attribute__((import_module("gpu"), import_name("draw")))
extern void draw(int pass,float t,int count,float x,float y,float zoom,float aspect,int stride);
__attribute__((export_name("frame")))
int frame(int scene, double seconds, int cover, float aspect, int stride){
 const float previews[]={43.72f,31.29f,43.4f};
 if(scene<0||scene>2||seconds>=60.)return 0;
 float t=cover?previews[scene]:(float)seconds;
 float x=0,y=0,z=1;
 if(cover){
  int portrait=aspect<1.08f;
  x=portrait?0.f:.408f*aspect;
  y=portrait?.441f:.028f;
  z=portrait?__builtin_fminf(.50f,aspect*.87f):__builtin_fminf(1.02f,.585f*aspect);
  if(scene!=0)z*=.76f;
 }
 int count=scene==0?432000:252000;
 if(t>53.f)count=scene==0?6200:3600;
 if(stride!=1 && stride!=5 && stride!=7)stride=1;
 for(int pass=0;pass<7;++pass)
  draw(pass,t,pass==1?(count+stride-1)/stride:3,x,y,z,aspect,stride);
 return 1;
}
