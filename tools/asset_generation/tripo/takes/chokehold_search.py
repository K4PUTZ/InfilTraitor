# Searches chokehold_build.py's GRIP so that the Agent's arm lies ON the guard and presses 1 to 2 cm, his chest and head beside him. From the repo root, seeds in parallel:
# blender -b --python-exit-code 1 -P tools/asset_generation/tripo/takes/chokehold_search.py -- <seed> <seconds> <times...>   (the builder's clock: 2.97 4.13 5 6.8 8.8 are in the hold)
# Prints the best GRIP and, in cm, how deep the forearm (elbow to wrist) and the upper arm (shoulder to elbow) go. It cuts the builder's text at its comments: keep those.
import sys,re,time,random,json
import numpy as np
seed,secs,*WHEN=sys.argv[sys.argv.index('--')+1:]
src=open('tools/asset_generation/tripo/takes/chokehold_build.py').read()
h,b=src.split("for i in range(N + 1):\n    t = T0 + i / FPS\n"); b=b[:b.index("    if i % 12 == 0: log.append")]
cut=b.index("    # ---- the Agent: his neck")
stop=b.index("    # ---- the guard's: up to the arm")
names="t off tug fight claw g_w n u l f lie".split()
set_i="    globals()['i']=i; KEPT.clear()\n"  # touch() reads the frame from outside, and must not start from another one's pose
code=h+"def guard(i):\n"+set_i+"    t = T0 + i / FPS\n"+b[:cut]+"    return dict("+",".join(f"{k}={k}" for k in names)+")\n"+"def agent(i, "+", ".join(names)+"):\n"+set_i+b[cut:stop]+"    return m1,m2\n"
exec(compile(code,'gen','exec'))
from mathutils.bvhtree import BVHTree
C=192
def skins(a): return [x for x in bpy.data.objects if x.type=='MESH' and not x.hide_render and x.find_armature()==a]
def build(a,drop=(),keep=None):
    L=[]
    for o in skins(a):
        g={x.index:x.name for x in o.vertex_groups};nv=len(o.data.vertices);bn=[k.name for k in a.pose.bones];ix={k:j for j,k in enumerate(bn)};W=np.zeros((nv,len(bn)));D=[]
        for v in o.data.vertices:
            for k in v.groups:
                if g[k.group] in ix: W[v.index,ix[g[k.group]]]=k.weight
            D.append(bn[int(W[v.index].argmax())].split(':')[-1])
        W/=np.maximum(W.sum(1,keepdims=True),1e-9);M0=np.array(a.matrix_world.inverted()@o.matrix_world);co=np.c_[[list(v.co) for v in o.data.vertices],np.ones(nv)]@M0.T
        L.append((co,W,D,[list(q.vertices) for q in o.data.polygons]))
    inv=[np.array(k.bone.matrix_local.inverted()) for k in a.pose.bones];return L,inv
def pose(a,S):
    L,inv=S;Mw=np.array(a.matrix_world);Ms=np.array([Mw@np.array(k.matrix)@iv for k,iv in zip(a.pose.bones,inv)]);return [(np.einsum('vb,bij,vj->vi',W,Ms,co)[:,:3],D,F) for co,W,D,F in L]
bpy.context.view_layer.update();SG=build(G);SA=build(A)
no=('ForeArm','Hand')
def tree(PG):
    V_,F_=[],[]
    for X,D,F in PG:
        k=len(V_);V_+=[V(x) for x in X];F_+=[[i+k for i in q] for q in F if not any(z in D[q[0]] for z in no)]
    return BVHTree.FromPolygons(V_,F_)
def sd(tr,p):
    c=tr.find_nearest(p); d=p-c[0]; return c[3]*(1 if d.dot(c[1])>=0 else -1)
ST=[]
for q in WHEN:
    i=round((float(q)-T0)*24);g=guard(i);ST.append((i,g,tree(pose(G,SG)),{b.name:(b.location.copy(),b.rotation_quaternion.copy()) for b in G.pose.bones}))
def rad(k): return .0285 if k<.3 else .0265
def cost(show=False):
    tot=0;out=[]
    for i,g,tr,st in ST:
        for b in G.pose.bones: b.location,b.rotation_quaternion=st[b.name]
        up();m1,m2=agent(i,**g);s_,e,w=P(A,'RightArm'),P(A,'RightForeArm'),P(A,'RightHand')
        fa=[(rad(k)-sd(tr,e.lerp(w,k)))*C for k in np.linspace(0,1,9)];ua=[(.030-sd(tr,s_.lerp(e,k)))*C for k in np.linspace(.35,.95,5)]
        PA=pose(A,SA);ch=[];hd=[]
        for X,D,F in PA:
            for j in range(0,len(D),5):
                if D[j].startswith(('Spine','Hips')): ch.append(-sd(tr,V(X[j]))*C)
                elif D[j] in('Head','HeadTop_End','Neck'): hd.append(-sd(tr,V(X[j]))*C)
        top=lambda L,n:float(np.mean(sorted(L)[-n:]))
        mid=max(fa[2:7]);touch=max(0,-mid)     # it must press, by 1 to 2 cm
        pen=sum(max(0,x-1.8)**2 for x in fa)*1.0+sum(max(0,x-2.2)**2 for x in ua)*.9+max(0,1-mid)**2*4
        c_=max(0,top(ch,6)-1.5)**2*2+max(0,-1-top(ch,6))**2*.6;h_=max(0,top(hd,6)-.5)**2*2
        W_=P(A,'RightHand');lo=(e-g['n']).dot(g['l'])*C;ll=(W_-g['n']).dot(g['l'])*C
        nat=max(0,m1*C-.3)**2*9+max(0,m2*C-.3)**2*9+max(0,lo+7)**2*.4+max(0,9-ll)**2*.5
        e_u=((e-g['n']).dot(g['u']))*C;nat+=max(0,e_u-8)**2*.3
        tot+=pen+c_+h_+nat
        if show: out.append((round(T0+i/24,2),'fore',[round(x,1) for x in fa],'upper',[round(x,1) for x in ua],'chest',round(top(ch,6),1),'head',round(top(hd,6),1),'miss',round(m1*C,1),round(m2*C,1),'cost',round(pen+c_+h_+nat,1)))
    q=GRIP;tot=tot/len(ST)+.0012*(q['yaw']-15)**2+.003*q['cf']**2+.006*q['cu']**2
    return (tot,out) if show else tot
random.seed(int(seed));sc_=dict(al=.03,af=.015,au=.02,yaw=14,cf=12,cu=8,wl=.012,wf=.015,wu=.012,pl=.4,pf=.4,pu=.4)
lim=dict(yaw=(-20,45),cf=(-5,38),cu=(-20,25))
c0,o0=cost(True)
if seed=='0': print('OPT0',round(c0,1),*o0,sep='\nOPT0 ')
GRIP.update(yaw=25,cf=20,cu=-8 if int(seed)%2 else 8,al=.0+.01*(int(seed)%3),af=-.115,au=.055,wf=.08,wu=.02)
best=cost();cur=dict(GRIP);t0=time.time();k=1.;nn=0
while time.time()-t0<float(secs):
    new=dict(cur)
    for x in random.sample(list(sc_),random.choice((1,2,3))): new[x]=cur[x]+random.gauss(0,1)*sc_[x]*k
    for x,(a_,b_) in lim.items(): new[x]=max(a_,min(b_,new[x]))
    GRIP.update(new);c=cost();nn+=1
    if c<best: best,cur=c,new;k=min(1.2,k*1.15)
    else: k=max(.12,k*.985)
GRIP.update(cur);c,o=cost(True);print('OPT',seed,nn,round(c,2),json.dumps({k:round(v,4) for k,v in cur.items()}),*o,sep='\nOPT   ')
