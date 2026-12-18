"""Build the portable HTML from the original Mac demo sources."""
import sys,subprocess,base64,json,re,os,shutil,tempfile
from pathlib import Path
here=Path(__file__).resolve().parent
os.chdir(here)
src=here.parent/'src'
sys.dont_write_bytecode=True
sys.path.insert(0,str(src))
import coasts
zig=os.environ.get('ZIG') or shutil.which('zig') or 'zig'
def wasm(name,path,version):
    out=path/(name+'.wasm')
    target='wasm32-wasi' if name=='music' else 'wasm32-freestanding'
    flags=['-mexec-model=reactor'] if name=='music' else ['-nostdlib','-Wl,--no-entry']
    subprocess.run([zig,'cc','-target',target,f'-DVERSION={version}','-O3','-ffast-math','-fno-math-errno','-Wl,--export-memory','-Wl,--strip-all',*flags,'-I',str(path),'-I',str(src),name+'.c','-o',str(out)],check=True)
    print(name,out.stat().st_size)
    return base64.b64encode(out.read_bytes()).decode()
def data(path,version):
    scores=json.loads((src/'score.json').read_text())
    (path/'scores.h').write_text('static const unsigned char scores[3][40]={'+','.join('{'+','.join(map(str,scores[k] if version in (0,int(k)) else [0]*40))+'}' for k in ('64','16','4'))+'};')
    words=[int(v) for v in re.findall(r'(\d+)u',coasts.array())]
    assert len(words)==384*24
    spans=[]
    for i in range(384):
        row=''.join(format(word,'032b')[::-1] for word in words[24*i:24*(i+1)])
        runs=[m.span() for m in re.finditer('1+',row)]
        spans+=[len(runs)]+[n for boundaries in runs for n in boundaries]
    (path/'atlas.h').write_text('static const unsigned short spans[]={' + ','.join(map(str,spans))+'};')
def convert(t):
    t=re.sub(r'//[^\n]*','',t)
    t=t.replace('constant ','const ').replace('atan2(','atan(').replace('int3','ivec3').replace('int2','ivec2')
    t=t.replace('all(xyz==ivec3(0))','all(equal(xyz,ivec3(0)))')
    t=t.replace('patch','detail').replace('across','transverse').replace('+6*b+', '+6.*b+').replace('j*18*PI','j*18.*PI').replace('40*a+3*t','40.*a+3.*t').replace('12*r+','12.*r+')
    t=t.replace('uint ','int ').replace('uint(','int(')
    t=t.replace('float d=10;','float d=10.;')
    t=t.replace('const U hub[]={','const U hub[32]=U[32](').replace('U(100,14)};','U(100,14));')
    t=re.sub(r'const (int|float) (letters|widths)\[\]=\{(.*?)\};',lambda m:'const '+m[1]+' '+m[2]+'['+str(m[3].count(',')+1)+']='+m[1]+'[]('+m[3]+');',t)
    t=t.replace('land[k.y*24+(k.x>>5)]','texelFetch(land,ivec2(k.x>>5,k.y),0).r')
    t=re.sub(r'vertex Point vert\(.*?\)\{','Point vert(int i,float t){',t)
    t=re.sub(r'(?<!struct )Light\{(.*?)\};',r'Light(\1);',t)
    t=t.replace('Light l={U(0),1.,V(0)};', 'Light l=Light(U(0),1.,V(0));')
    t=t.replace('saturate(','sat(')
    return t.strip()+'\n'
def shaders():
    base=(src/'base.metal').read_text()
    shared=base[base.index('constant float'):base.index('struct Point')].replace('float3','vec3').replace('float2','vec2')
    fn=shared[shared.index('float hash'):shared.index('U rot')]
    shared=shared.replace(fn,'')
    shared='float sat(float v){return clamp(v,0.,1.);}\n'+convert(shared)+fn.replace('hash(uint x){','hash(int inputID){uint x=uint(inputID);')
    dust='struct Point{U p;float size;V rgb;};\nPoint point(U p,float size,V rgb){return Point(p,size,max(rgb,0.));}\n'+convert(base[base.index('Point dust'):base.index('fragment half4')])
    end=(src/'end.metal').read_text()
    logo=convert(end[end.index('float rect'):end.index('fragment half4 finish')])
    finish=convert(end[end.index(' c*=1.-.39'):end.index(' float grain')])
    scenes=[]
    for k in ('64','16','4'):
        ts=convert((src/(k+'.metal')).read_text())
        pivot=ts.index('struct Light' if k=='64' else ('V helix' if k=='16' else 'Point vert'))
        scenes.append([ts[:pivot],ts[pivot:]])
    return {'base':shared,'dust':dust,'logo':logo,'finish':finish,'scenes':scenes}
titles=['Synapse','Resonanz','Orbit']
descriptions=[
    'Eine Iris aus Licht wird zum Nervennetz. Ein KI-Chip verbindet die Welt.',
    'Wellen bilden eine Doppelhelix und umkreisen einen KI-Kern.',
    'Aus einem Spiralwirbel entstehen ein Gitter und leuchtende Umlaufbahnen.'
]
docs=here.parent/'docs'
baseURL='https://ingo-eichhorst.github.io/better-be-great/'
def format_size(n):
    return f'{n:,}'.replace(',','.')
def page(index, sizes):
    solo=index is not None
    version=[64,16,4][index] if solo else 0
    title=titles[index] if solo else 'Eine Welt im Wandel'
    desc=descriptions[index] if solo else 'Drei Animationen zeigen den Weg in eine Welt, in der künstliche Intelligenz im Zentrum steht. Bild und Musik entstehen im Browser.'
    with tempfile.TemporaryDirectory() as d:
        path=Path(d)
        data(path,version)
        doc=(here/'template.html').read_text()
        doc=doc.replace('@@TITLE@@',title).replace('@@DESCRIPTION@@',desc).replace('@@URL@@',baseURL)
        doc=doc.replace('@@ENGINE@@',wasm('engine',path,version)).replace('@@MUSIC@@',wasm('music',path,version))
        code=shaders()
        if solo:
            code['scenes']=[v if i==index else None for i,v in enumerate(code['scenes'])]
            nav=f'<nav class="single" aria-label="Version"><strong>{title}</strong><small>@@BYTE@@ Byte</small><a href="{baseURL}#{title.lower()}">Alle Versionen</a></nav>'
            doc=re.sub('<nav .*?</nav>',nav,doc,flags=re.S).replace('Zur Auswahl','Zum Start')
        doc=doc.replace('@@SOURCE@@',json.dumps(code,separators=(',',':')))
        doc=doc.replace('@@SCRIPT@@',(here/'player.js').read_text())
        doc=doc.replace('@@SCENE@@',json.dumps(index)).replace('@@SIZES@@',json.dumps(sizes))
        doc=doc.replace('@@SINGLE@@','' if solo else '<a id="single" href="./synapse.html">Einzelversion</a>')
        if solo:
            n=0
            while True:
                ready=doc.replace('@@BYTE@@',format_size(n))
                if len(ready.encode())==n: break
                n=len(ready.encode())
            doc=ready
        assert '@@' not in doc
        out=docs/(title.lower()+'.html' if solo else 'index.html')
        out.write_bytes(doc.encode('utf-8'))
        print(out,out.stat().st_size)
        return format_size(out.stat().st_size)
def main():
    docs.mkdir(exist_ok=True)
    (docs/'.nojekyll').touch()
    sizes=[page(i,[]) for i in range(3)]
    sizes.append(page(None,sizes))
    readme=here.parent/'README.md'
    if readme.exists():
        text=readme.read_text()
        for name,size in zip(titles+['Alle drei'],sizes):
            text=re.sub(r'(\| \['+name+r'\]\([^\n]+?\) \| )[\d.]+( Byte \|)',lambda m:m[1]+size+m[2],text)
        readme.write_text(text)
if __name__=='__main__':main()
