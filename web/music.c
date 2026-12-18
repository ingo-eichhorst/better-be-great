#include "scores.h"
#if VERSION
#define SIZECLASS VERSION
#else
static int sceneSize;
#define SIZECLASS sceneSize
#endif
#include "sound.h"
__attribute__((export_name("soundtrack")))
float *soundtrack(int scene){
 if(scene<0||scene>2)return 0;
#if !VERSION
 sceneSize=scene==0?64:scene==1?16:4;
#endif
 compose(scores[scene]);
 return &mixbuf[0][0];
}
