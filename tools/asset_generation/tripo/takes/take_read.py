# What a clip really does, read from its GLB alone (no Blender): the way of the hips, the steps, the slide of a planted foot, the knee that goes down.
import json,struct,sys,os
import numpy as np
def load(p):
    b=open(p,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); o=20+n; m=struct.unpack('<I',b[o:o+4])[0]; return j,b[o+8:o+8+m]
def acc(j,B,i):
    a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; k={'SCALAR':1,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]
    t={5126:'<f4',5123:'<u2',5121:'u1',5122:'<i2',5120:'i1'}[a['componentType']]; o=v.get('byteOffset',0)+a.get('byteOffset',0)
    x=np.frombuffer(B,t,a['count']*k,o).reshape(-1,k).astype(float)
    if a.get('normalized'): x=x/{5122:32767.,5120:127.,5123:65535.,5121:255.}[a['componentType']]
    return x
def rot(q):
    x,y,z,w=q; return np.array([[1-2*(y*y+z*z),2*(x*y-z*w),2*(x*z+y*w)],[2*(x*y+z*w),1-2*(x*x+z*z),2*(y*z-x*w)],[2*(x*z-y*w),2*(y*z+x*w),1-2*(x*x+y*y)]])
def world(p,fps=24):
    j,B=load(p); N=j['nodes']; par={c:i for i,n in enumerate(N) for c in n.get('children',[])}; A=j['animations'][0]; ch={}
    end=0
    for c in A['channels']:
        s=A['samplers'][c['sampler']]; t=acc(j,B,s['input'])[:,0]; v=acc(j,B,s['output']); 
        if s.get('interpolation')=='CUBICSPLINE': v=v[1::3]
        ch[(c['target']['node'],c['target']['path'])]=(t,v); end=max(end,t[-1])
    T=np.arange(0,end+1e-6,1/fps); order=[]; 
    def walk(i): order.append(i); [walk(c) for c in N[i].get('children',[])]
    for i in range(len(N)):
        if i not in par: walk(i)
    P={i:np.zeros((len(T),3)) for i in order}
    for f,t in enumerate(T):
        M={}
        for i in order:
            n=N[i]; L=np.eye(4)
            if 'matrix' in n: L=np.array(n['matrix']).reshape(4,4).T
            else:
                g=lambda path,d:(np.array([np.interp(t,ch[(i,path)][0],ch[(i,path)][1][:,k]) for k in range(len(d))]) if (i,path) in ch else np.array(n.get(path,d),float))
                q=g('rotation',[0,0,0,1]); q=q/np.linalg.norm(q); L[:3,:3]=rot(q)*g('scale',[1,1,1]); L[:3,3]=g('translation',[0,0,0])
            M[i]=(M[par[i]]@L) if i in par else L; P[i][f]=M[i][:3,3]
    name={N[i].get('name','').replace('mixamorig:','').replace('mixamorig_',''):i for i in order}
    return T,{k:P[i] for k,i in name.items()}
if __name__=='__main__':
    print('%-52s %5s %6s %6s %6s %6s %6s %6s'%('clip','s','path','net','steps','slide','low L','low R'),' (lengths in hip heights; slide = the worst a planted foot moves; low = a knee over the floor)')
    for p in sys.argv[1:]:
        T,W=world(p); H=W['Hips']; up=1; fl=min(W['LeftToeBase'][:,up].min(),W['RightToeBase'][:,up].min()); h=np.median(H[:,up])-fl; g=[0,2]
        path=np.linalg.norm(np.diff(H[:,g],axis=0),axis=1).sum()/h; net=np.linalg.norm(H[-1,g]-H[0,g])/h; steps=0; slide=0
        for s in('Left','Right'):
            toe=W[s+'ToeBase']; v=np.linalg.norm(np.gradient(toe,1/24,axis=0)[:,g],axis=1)/h; low=toe[:,up]-fl<0.06*h; pl=low&(v<0.35); k=0
            while k<len(T):
                if pl[k]:
                    e=k
                    while e+1<len(T) and pl[e+1]: e+=1
                    if e-k>=3: steps+=1; slide=max(slide,np.linalg.norm(toe[k:e+1][:,g]-toe[k][g],axis=1).max()/h)
                    k=e+1
                else: k+=1
        print('%-52s %5.2f %6.2f %6.2f %6d %6.3f %6.2f %6.2f'%(os.path.basename(p)[:-4][:52],T[-1],path,net,steps,slide,(W['LeftLeg'][:,up].min()-fl)/h,(W['RightLeg'][:,up].min()-fl)/h))
