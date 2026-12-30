# The chokehold test, built and drawn (~15 s; STEP=1 draws every frame, ~1 min). VIEWS="side quarter near nearside" STEP=1 bash tools/asset_generation/tripo/takes/chokehold.sh
cd "$(dirname "$0")/../../../.."; mkdir -p temp/work/choke; O=temp/work/choke; BL=/Applications/Blender.app/Contents/MacOS/Blender
$BL -b --python-exit-code 1 -P tools/asset_generation/tripo/takes/chokehold_build.py > $O/build.log 2>&1 || { tail -15 $O/build.log; exit 1; }
grep "curl\|thumb\|miss\|guard stands" $O/build.log
for v in ${VIEWS:-side quarter other}; do $BL -b $O/choke.blend --python-exit-code 1 -P tools/asset_generation/tripo/takes/chokehold_render.py -- "$PWD/$O" $v ${STEP:-6} > $O/$v.log 2>&1 & done; wait
python3 - $O ${VIEWS:-side quarter other} <<'P'
import sys
from PIL import Image,ImageDraw
o,*V=sys.argv[1:]; ts=[0,.25,.5,.75,1.25,2,4.5,6.25,8,9,9.75,10.5,11,11.75,12.5,14.25]; w=300
for h in(0,1):
    im=Image.new('RGB',(8*w,len(V)*w))
    for i,t in enumerate(ts[h*8:h*8+8]):
        for k,v in enumerate(V):
            a=Image.open('%s/%s_%04d.jpg'%(o,v,round(t*24))).resize((w,w)); ImageDraw.Draw(a).text((6,6),f'{t}s',fill='yellow'); im.paste(a,(i*w,k*w))
    im.save(f'{o}/sheet{h}.png')
P
