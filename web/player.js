const $=id=>document.getElementById(id);
const art=$('art'),player=$('player'),tabs=[...document.querySelectorAll('nav button')];
const gl=art.getContext('webgl2',{alpha:false,antialias:false,depth:false,stencil:false,powerPreference:'high-performance'});
const bytes=s=>Uint8Array.from(atob(s),x=>x.charCodeAt(0));
let engine, atlas, buffers=[], active, hdr, quality=1;
const shaders=[], names=['synapse','resonanz','orbit'], colors=['#ffa562','#5cf0d6','#ff89b7'];
const initial=()=>singleScene??Math.max(0,names.indexOf(location.hash.slice(1).toLowerCase()));
let scene=initial();
let cover=true,playing=false,muted=false,ended=false,loading=false,cue=0,epoch=0,worker,music,audio,gain,node,job=0,raf,hideTimer;
function failure(error){
 console.error(error);
 $('issue').hidden=false;
 $('issue').firstElementChild.textContent=error.message.startsWith('Bitte')?error.message:'Die Animation konnte nicht starten. Öffne die HTML-Datei in einem Browser mit WebGL 2 und WebAssembly.';
}
function compile(vert,frag){
 const prefix='#version 300 es\nprecision highp float;precision highp int;\n';
 let p=gl.createProgram();
 for(let [type,src] of [[gl.VERTEX_SHADER,vert],[gl.FRAGMENT_SHADER,frag]]){
  let shader=gl.createShader(type);
  gl.shaderSource(shader,prefix+src);gl.compileShader(shader);
  if(!gl.getShaderParameter(shader,gl.COMPILE_STATUS))throw Error(gl.getShaderInfoLog(shader));
  gl.attachShader(p,shader);gl.deleteShader(shader);
 }
 gl.linkProgram(p);
 if(!gl.getProgramParameter(p,gl.LINK_STATUS))throw Error(gl.getProgramInfoLog(p));
 gl.useProgram(p);
 const u={};
 for(let k of ['clockTime','view','scalePx','direction','skip','land','field','bloom','mist'])u[k]=gl.getUniformLocation(p,k);
 for(let [i,k] of ['field','bloom','mist','land'].entries())if(u[k])gl.uniform1i(u[k],i);
 return {p,u};
}
const plane=`out vec2 uv;
void main(){
 uv=vec2(gl_VertexID==1?2.:0.,gl_VertexID==2?2.:0.);
 gl_Position=vec4(uv*2.-1.,0.,1.);}`;
const header=`uniform float clockTime;uniform vec4 view;uniform float scalePx;
uniform int skip;uniform highp usampler2D land;\n`;
const frag=`in vec2 uv;out vec4 result;uniform sampler2D field,bloom,mist;
vec2 coords(){return ((uv*2.-1.)*vec2(view.w,1.)-view.xy)/view.z;}\n`;
function programs(index){
 if(shaders[index])return shaders[index];
 const [sceneBase,anim]=source.scenes[index], defs=header+source.base+sceneBase;
 const bg=compile(plane,defs+frag+`
 void main(){result=vec4(max(canvas(coords(),clockTime),0.),1.);}`);
 const points=compile(defs+source.dust+anim+`
 out vec3 tint;
 void main(){
   Point a=vert(gl_VertexID*skip+(skip==1?0:int(hash(gl_VertexID+17)*float(skip))),clockTime);
   gl_Position=vec4((a.p*view.z+view.xy)/vec2(view.w,1.),0.,1.);
   float sz=clamp(a.size,1.,88.)*scalePx*sqrt(float(skip));
   gl_PointSize=clamp(sz,1.,78.);
   tint=a.rgb*min(1.,sz*sz);
 }`,`in vec3 tint;out vec4 result;
 void main(){vec2 d=gl_PointCoord*2.-1.;float k=max(0.,1.-dot(d,d));result=vec4(tint*(k*k*k+.045*k),1.);}`);
 const blur=compile(plane,`in vec2 uv;uniform sampler2D field;uniform vec2 direction;out vec4 result;
 void main(){
  vec3 c=texture(field,uv).rgb*.19648255;
  for(int j=0;j<2;j++){
   vec2 d=j==0?direction:-direction;
   c+=texture(field,uv+1.411765*d).rgb*.29690696;
   c+=texture(field,uv+3.294118*d).rgb*.0944704;
   c+=texture(field,uv+5.176471*d).rgb*.01038136;
  }
  result=vec4(c,1.);
 }`);
 const final=compile(plane,header+source.base+sceneBase.split('\n')[0]+'\n'+frag+source.logo+`
 void main(){
  float t=clockTime;
  vec2 p=coords();
  vec3 c=texture(field,uv).rgb+.64*texture(bloom,uv).rgb+.76*texture(mist,uv).rgb;
  `+source.finish+`
  c+=.005*(hash(int(gl_FragCoord.x)+1920*int(gl_FragCoord.y)+2073600*int(t*30.))-.5);
  result=vec4(c*s(0.,.9,t)*s(60.,58.24,t),1.);
 }`);
 return shaders[index]=[bg,points,blur,final];
}
function texture(unit,tex){
 gl.activeTexture(gl.TEXTURE0+unit);gl.bindTexture(gl.TEXTURE_2D,tex);
}
function target(w,h){
 const tex=gl.createTexture();texture(0,tex);
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR);
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.LINEAR);
 for(let k of [gl.TEXTURE_WRAP_S,gl.TEXTURE_WRAP_T])gl.texParameteri(gl.TEXTURE_2D,k,gl.CLAMP_TO_EDGE);
 gl.texStorage2D(gl.TEXTURE_2D,1,hdr?gl.RGBA16F:gl.RGBA8,w,h);
 const fb=gl.createFramebuffer();gl.bindFramebuffer(gl.FRAMEBUFFER,fb);
 gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,tex,0);
 if(gl.checkFramebufferStatus(gl.FRAMEBUFFER)!==gl.FRAMEBUFFER_COMPLETE)throw Error('Framebuffer');
 return {tex,fb,w,h};
}
function resize(){
 const ratio=cover?innerWidth/innerHeight:16/9;
 const dpr=Math.min(devicePixelRatio,2);
 const cap=quality===1?1080:quality===5?720:540;
 let h=Math.max(216,Math.min(cap,innerWidth*dpr/ratio,innerHeight*dpr,1920/ratio));
 let w=8*Math.max(1,Math.round(h*ratio/8));h=8*Math.round(h/8);
 if(buffers.length&&art.width===w&&art.height===h)return;
 for(let b of buffers){gl.deleteTexture(b.tex);gl.deleteFramebuffer(b.fb)}
 art.width=w;art.height=h;
 buffers=[1,2,2,8,8].map(n=>target(w/n,h/n));
}
function draw(pass,t,count,x,y,z,aspect,stride){
 const out=pass===6?null:buffers[Math.max(0,pass-1)];
 const {p,u}=active[pass<2?pass:pass===6?3:2];
 gl.useProgram(p);
 gl.bindFramebuffer(gl.FRAMEBUFFER,out?.fb||null);
 gl.viewport(0,0,out?.w||art.width,out?.h||art.height);
 gl.uniform1f(u.clockTime,t);gl.uniform4f(u.view,x,y,z,aspect);
 gl.uniform1f(u.scalePx,art.height/1080*z);gl.uniform1i(u.skip,stride);
 if(pass===1){
  texture(3,atlas);
  gl.enable(gl.BLEND);gl.blendFunc(gl.ONE,gl.ONE);gl.drawArrays(gl.POINTS,0,count);
  gl.disable(gl.BLEND);return;
 }
 if(pass>=2&&pass<=5){
  const first=pass===2||pass===4;
  texture(0,buffers[pass-2].tex);
  const px=(pass<4?3.6:18.8)*Math.min(1,art.height/1080);
  gl.uniform2f(u.direction,first?px/art.width:0,first?0:px/art.height);
 }else if(pass===6){
  texture(0,buffers[0].tex);texture(1,buffers[2].tex);texture(2,buffers[4].tex);
 }
 gl.drawArrays(gl.TRIANGLES,0,count);
}
function render(t){
 engine.frame(scene,t,cover?1:0,cover?art.width/art.height:16/9,quality);
}
function init(){
 if(!gl||!window.WebAssembly)throw Error('Bitte aktiviere WebGL 2 und WebAssembly in deinem Browser.');
 hdr=gl.getExtension('EXT_color_buffer_float')||gl.getExtension('EXT_color_buffer_half_float');
 engine=new WebAssembly.Instance(new WebAssembly.Module(bytes(engineCode)),{gpu:{draw}}).exports;
 atlas=gl.createTexture();texture(3,atlas);
 gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.NEAREST);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,gl.NEAREST);
 const ptr=engine.coastlines();
 gl.texImage2D(gl.TEXTURE_2D,0,gl.R32UI,ptr?24:1,ptr?384:1,0,gl.RED_INTEGER,gl.UNSIGNED_INT,ptr?new Uint32Array(engine.memory.buffer,ptr,24*384):null);
 for(let i=0;i<24;i++)$('seal').innerHTML+='<path d="M7 0 Q15 -1 22 -6" transform="rotate('+15*i+')"/>';
 if(!player.requestFullscreen&&!player.webkitRequestFullscreen)$('full').hidden=true;
 select(scene);
}
function synthesize({code,scene}){
 let synth;
 const wasi_snapshot_preview1={random_get:(p,n)=>{crypto.getRandomValues(new Uint8Array(synth.memory.buffer,p,n));return 0}};
 synth=new WebAssembly.Instance(new WebAssembly.Module(code),{wasi_snapshot_preview1}).exports;
 synth._initialize();
 const a=synth.soundtrack(scene);
 const pcm=new Float32Array(synth.memory.buffer,a,5760000);
 const L=new Float32Array(2880000),R=new Float32Array(2880000);
 for(let i=0;i<L.length;i++){L[i]=pcm[2*i];R[i]=pcm[2*i+1]}
 return {L,R};
}
let workerURL;
function release(){
 if(workerURL)URL.revokeObjectURL(workerURL);
 worker?.terminate();worker=null;workerURL=null;
}
function prepare(){
 release();music=null;
 const id=++job, input={scene,code:bytes(musicCode)};
 function ready(data){
  if(id!==job)return;
  release();
  music=new AudioBuffer({numberOfChannels:2,length:2880000,sampleRate:48000});
  music.copyToChannel(data.L,0);music.copyToChannel(data.R,1);
  if(loading)begin();
 }
 function fallback(){
  if(id!==job)return;
  release();
  setTimeout(()=>{if(id===job)try{ready(synthesize(input))}catch(e){failure(e)}},40);
 }
 try{
  workerURL=URL.createObjectURL(new Blob([synthesize.toString(),'\nonmessage=e=>{const x=synthesize(e.data);postMessage(x,[x.L.buffer,x.R.buffer])}'],{type:'text/javascript'}));
  worker=new Worker(workerURL);
  worker.onerror=e=>{e.preventDefault();fallback()};
  worker.onmessage=({data})=>ready(data);
  worker.postMessage(input);
 }catch(e){fallback()}
}
function select(i){
 try{
  scene=i;tabs.forEach((b,k)=>b.setAttribute('aria-pressed',String(i===k)));
  player.style.setProperty('--accent',colors[i]);
  if(singleScene===null){
   const link=$('single');
   link.href='./'+names[i]+'.html';
   link.textContent='Einzelversion · '+singleSizes[i]+' Byte ↗';
  }
  active=programs(scene);ended=false;loading=false;quality=1;
  $('startLabel').textContent='Abspielen';
  resize();render(0);prepare();
 }catch(e){failure(e)}
}
function label(id,name,path){
 const b=$(id);b.title=name;b.setAttribute('aria-label',name);
 if(path)b.innerHTML='<svg viewBox="0 0 24 24"><path d="'+path+'"/></svg>';
}
function sound(){
 if(gain)gain.gain.setTargetAtTime(muted?0:.92,audio.currentTime,.012);
 label('sound',muted?'Ton an':'Ton aus','M3 9h4l5-4v14l-5-4H3Z '+(muted?'M16 9l6 6m-6 0 6-6':'M16 8q4 4 0 8m3-11q7 7 0 14'));
}
function update(t){
 const value=Math.min(60,Math.max(0,t));
 $('current').textContent=value>=60?'01:00':'00:'+String(Math.floor(value)).padStart(2,'0');
 $('time').value=value;
 $('time').style.setProperty('--progress',value/60*100+'%');
}
function wake(){
 player.classList.remove('sleep');clearTimeout(hideTimer);
 if(playing)hideTimer=setTimeout(()=>{if(playing)player.classList.add('sleep')},1900);
}
function stopNode(){
 if(node){node.stop();node.disconnect();node=null}
 cancelAnimationFrame(raf);
}
function home(finished=false){
 stopNode();playing=false;loading=false;cover=true;cue=0;ended=finished;quality=1;
 player.className='cover';$('startLabel').textContent=ended?'Noch einmal':'Abspielen';
 resize();render(0);wake();
}
function pause(){
 if(!playing)return;
 cue=Math.min(59.99,Math.max(0,audio.currentTime-epoch));playing=false;stopNode();
 label('toggle','Weiter','M5 3 21 12 5 21Z');wake();update(cue);render(cue);
}
let last,monitor,counter;
function tick(now){
 if(!playing)return;
 const t=Math.max(0,audio.currentTime-epoch);
 if(t>=60){home(true);return}
 if(now-last>30){
  render(t);update(t);last=now;counter++;
  if(now-monitor>2300){
   if(counter*1000/(now-monitor)<19&&quality<7){quality=quality===1?5:7;resize()}
   monitor=now;counter=0;
  }
 }
 raf=requestAnimationFrame(tick);
}
function begin(){
 try{
  if(!audio){
   audio=new AudioContext();gain=audio.createGain();gain.connect(audio.destination);sound();
  }
  audio.resume().catch(failure);
  if(!music){loading=true;$('startLabel').textContent='Musik wird erzeugt …';return}
  loading=false;cover=false;playing=true;stopNode();
  player.className='';resize();render(cue);update(cue);
  node=audio.createBufferSource();node.buffer=music;node.connect(gain);epoch=audio.currentTime+.035-cue;
  node.start(epoch+cue,cue);
  last=0;monitor=performance.now();counter=0;
  label('toggle','Pause','M8 5v14m8-14v14');wake();raf=requestAnimationFrame(tick);
 }catch(e){failure(e)}
}
function toggle(){playing?pause():begin()}
function fullscreen(){
 const method=document.fullscreenElement||document.webkitFullscreenElement?
  (document.exitFullscreen||document.webkitExitFullscreen).bind(document):
  (player.requestFullscreen||player.webkitRequestFullscreen)?.bind(player);
 if(method)Promise.resolve(method()).catch(()=>{});
}
function seek(t){
 const resume=playing;
 if(resume)pause();
 cue=Math.max(0,Math.min(59.99,t));update(cue);render(cue);
 if(resume)begin();
}
tabs.forEach((b,i)=>b.onclick=()=>{if(scene!==i)location.hash=names[i]});
addEventListener('hashchange',()=>{
 if(initial()===scene)return;
 if(!cover)home();
 select(initial());
});
$('launch').onclick=begin;$('toggle').onclick=toggle;$('screen').onclick=toggle;
$('return').onclick=()=>home();$('sound').onclick=()=>{muted=!muted;sound()};
$('full').onclick=fullscreen;
let wasPlaying=false;
$('time').onpointerdown=()=>{wasPlaying=playing;pause()};
$('time').oninput=e=>seek(+e.target.value);
addEventListener('pointerup',()=>{if(wasPlaying&&!cover&&!playing)begin();wasPlaying=false});
addEventListener('pointercancel',()=>{wasPlaying=false});
addEventListener('pointermove',wake);addEventListener('focusin',wake);
addEventListener('keydown',e=>{
 if(e.ctrlKey||e.metaKey||e.altKey||!$('issue').hidden)return;
 wake();
 if(e.code==='Escape'&&!cover)home();
 if(e.code==='KeyF')fullscreen();
 if(e.code==='KeyM')$('sound').click();
 if(e.code==='Space'&&(!cover||e.target===document.body)){e.preventDefault();toggle()}
 if(!cover&&e.target!==$('time')&&['ArrowLeft','ArrowRight'].includes(e.code)){
  e.preventDefault();seek((playing?audio.currentTime-epoch:cue)+(e.code==='ArrowRight'?5:-5));
 }
});
addEventListener('resize',()=>{if(engine&&active){resize();render(cue)}});
document.addEventListener('visibilitychange',()=>{if(document.hidden)pause()});
document.addEventListener('fullscreenchange',()=>label('full',document.fullscreenElement?'Vollbild beenden':'Vollbild'));
art.addEventListener('webglcontextlost',e=>{e.preventDefault();stopNode();playing=false;failure(Error('Bitte lade die Seite neu. Die Verbindung zur Grafikkarte wurde unterbrochen.'))});
try{sound();init()}catch(e){failure(e)}
