# TEST, not approved yet (MOVEMENT 4.2, record 2026-12-29): run by chokehold.sh from the repo root.
# The chokehold from Tripo's attempts 1 (guard) and 5 (Agent): bodies retimed, arms by our own two-bone IK. Saves temp/work/choke/choke.blend
import bpy,sys,math,os
sys.path.insert(0,os.path.join(os.getcwd(),'tools/asset_generation')); import model_paths as mp
from mathutils import Vector as V,Quaternion as Q,Matrix as M
R=os.getcwd()+'/'; S=R+mp.agent('male','source','tripo_male_')
CURL=62; SH=5.2; END=11.0+SH; FPS=24; N=int(END*FPS)
late=lambda L:[(a+SH,b) for a,b in L]
AW=[(0,0),(2.6,2.6),(4.4,4.6),(6.3,2.8),(8.4,4.7)]+late([(5.0,5.2),(5.9,5.8),(6.8,6.3),(7.6,7.0),(8.4,7.7),(9.1,8.6),(10.5,10.0),(11,10.4)])
GW=[(0,0),(4.1,4.1),(5.7,2.45),(7.5,4.05),(9.6,2.7),(11+SH,2.5)]; GB=[(0,5.35)]+late([(4.5,5.35),(5.2,5.5),(5.9,5.72),(6.6,5.92),(7.2,6.12),(11,6.2)]); GC=[(0,7.0)]+late([(7.0,7.0),(11,9.7)])
def pw(T,t):
    for (a,x),(b,y) in zip(T,T[1:]):
        if t<=b: return x+(y-x)*(t-a)/(b-a)
    return T[-1][1]
def ss(a,b,t):
    if a>4.25: a+=SH; b+=SH
    u=max(0,min(1,(t-a)/(b-a))); return u*u*(3-2*u)
def hold(a,b,c,d,t): return ss(a,b,t)*(1-ss(c,d,t))
bpy.ops.wm.read_factory_settings(use_empty=True); sc=bpy.context.scene; sc.render.fps=FPS
def imp(p):
    b=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=p); n=[x for x in bpy.data.objects if x not in b]; return n,[x for x in n if x.type=='ARMATURE'][0]
def sample(p,maps):
    n,a=imp(p); out=[]
    for m in maps:
        L=[]
        for i in range(N+1):
            f=sum(pw(m,max(0,i+k)/FPS) for k in range(-7,8))/15*FPS; sc.frame_set(int(f),subframe=f-int(f)); L.append({b.name:(b.location.copy(),b.rotation_quaternion.copy()) for b in a.pose.bones})
        out.append(L)
    for x in n: bpy.data.objects.remove(x)
    return out
aS,=sample(S+'Chokehold.glb',[AW]); g1,g2,g3=sample(S+'strangled.glb',[GW,GB,GC])
HID=("Outfit_Coat","Outfit_Hat","Body_Hair_Hat","Outfit_Shirt_Coated","Outfit_Trousers_Coated","Outfit_Belt_Coated","Icosphere")
def fig(p,name):
    n,a=imp(p); print(name,[x.name for x in n if x.type=='MESH'])
    a.animation_data_clear(); a.name=name
    for x in n:
        if x.type=='MESH' and (x.name.split('.')[0] in HID or not any(m.type=='ARMATURE' for m in x.modifiers)): x.hide_render=True
        if x.type=='MESH': x.hide_viewport=True
    e=bpy.data.objects.new(name+'_root',None); sc.collection.objects.link(e)
    top=a
    while top.parent: top=top.parent
    top.parent=e
    for b in a.pose.bones: b.rotation_mode='QUATERNION'
    return a,e
A,Ae=fig(R+mp.agent('male','game','AGENT_MALE_LIGHT.glb'),'AGENT'); G,Ge=fig(R+mp.enemy('FID','guard_male','game','ENEMY_FID_MALE_LIGHT.glb'),'GUARD')
hn=[b.name for b in A.pose.bones if b.name.endswith('Hips')][0]; pre=hn[:-4]; print('prefix',repr(pre),pre+'Hips' in G.pose.bones)
up=bpy.context.view_layer.update
def B(a,n): return a.pose.bones[pre+n]
def P(a,n): return a.matrix_world@B(a,n).head
def turn(a,n,q):  # rotate a bone about its own head, q in world
    b=B(a,n); w=a.matrix_world@b.matrix; h=w.translation.copy(); w=M.Translation(h)@q.to_matrix().to_4x4()@M.Translation(-h)@w; lo=b.location.copy(); b.matrix=a.matrix_world.inverted()@w; b.scale=(1,1,1); b.location=lo; up()
def ik(a,side,T,pole,w,hand=None):  # limb: arm or leg; T world, pole a direction the joint points to
    if w<=0: return 0
    u,l,e=(side+'Arm',side+'ForeArm',side+'Hand') if hand!='leg' else (side+'UpLeg',side+'Leg',side+'Foot')
    s,k,h=P(a,u),P(a,l),P(a,e); L1,L2=(k-s).length,(h-k).length
    T=h.lerp(T,w); d=T-s; D=min(d.length,(L1+L2)*.995); miss=d.length-D; n=d.normalized()
    p0=(k-s)-n*(k-s).dot(n); p1=pole-n*pole.dot(n); p=(p0.normalized()*(1-w)+p1.normalized()*w); p=(p-n*p.dot(n)).normalized()
    c=(L1*L1+D*D-L2*L2)/(2*L1*D); K=s+n*(L1*c)+p*(L1*math.sqrt(max(0,1-c*c)))
    keep=(a.matrix_world@B(a,e).matrix).to_quaternion()
    turn(a,u,(k-s).rotation_difference(K-s)); k,h=P(a,l),P(a,e); turn(a,l,(h-k).rotation_difference(s+n*D-k))
    if hand=='leg': turn(a,e,keep@(a.matrix_world@B(a,e).matrix).to_quaternion().inverted())
    elif hand is not None:
        h=P(a,e); f=P(a,side+'HandMiddle1')-h; turn(a,e,Q().slerp(f.rotation_difference(hand),w))
    return miss*w
def curl(a,side,deg,w):
    for f in('Index','Middle','Ring','Pinky'):
        for j in '123':
            b=B(a,side+'Hand'+f+j); b.rotation_quaternion=b.rotation_quaternion@Q((1,0,0),math.radians(deg*w))
    up()
def apply(a,L):
    for b in a.pose.bones: b.location,b.rotation_quaternion=L[b.name]; b.scale=(1,1,1)
def mix(x,y,w): return {k:(x[k][0].lerp(y[k][0],w),x[k][1].slerp(y[k][1],w)) for k in x}
# 1st pass: where the guard must stand so that his neck stays before the Agent's
AX=.055; off=[]
gs=[mix(mix(g1[i],g2[i],ss(4.5,5.1,i/FPS)),g3[i],ss(6.7,7.7,i/FPS)) for i in range(N+1)]
for i in range(N+1):
    t=i/FPS; Ae.location=(AX,0,0); Ge.location=(0,0,0); apply(A,aS[i]); apply(G,gs[i]); up()
    off.append(P(A,'Neck').y-P(G,'Neck').y-(.085+.05*ss(6,8,t)))
ref=sum(off[int(2.2*FPS):int(9.4*FPS)])/len(off[int(2.2*FPS):int(9.4*FPS)]); rel=int((7.8+SH)*FPS)
off=[ref+(off[min(i,rel)]-ref)*ss(4.8,5.8,i/FPS) for i in range(N+1)]
off=[max(off[:i+1]) if i>(4.8+SH)*FPS else o for i,o in enumerate(off)]  # dragged backwards only (+y is behind him)
k=8; off=[sum(off[max(0,i-k):i+k+1])/len(off[max(0,i-k):i+k+1]) for i in range(N+1)]
print('guard stands %.2f ahead, dragged back %.2f'%(-ref,off[-1]-ref))
for ax in((1,0,0),(-1,0,0),(0,0,1),(0,0,-1)):
    apply(A,aS[0]); up()
    for f_ in('Index','Middle','Ring','Pinky'):
        for j_ in '123': b=B(A,'RightHand'+f_+j_); b.rotation_quaternion=b.rotation_quaternion@Q(ax,math.radians(55))
    up(); w_=P(A,'RightHand'); d_=P(A,'RightHandMiddle4')-w_; print('curl axis',ax,'tip %.3f from the wrist'%d_.length,'towards',tuple(round(v,3) for v in d_))
apply(A,aS[0]); up(); print('thumb from wrist',tuple(round(v,3) for v in P(A,'RightHandThumb3')-P(A,'RightHand')),'open tip',tuple(round(v,3) for v in P(A,'RightHandMiddle4')-P(A,'RightHand')))
X=V((1,0,0)); prev={}
for i in range(N+1):
    t=i/FPS; Ae.location=(AX,0,0); Ge.location=(0,off[i],.05*ss(6.0,7.5,t)); apply(A,aS[i]); apply(G,gs[i]); up()
    h=hold(1.35,2.0,7.7,8.4,t); fall=hold(5.2,6.2,8.4,9.2,t)
    st=hold(1.3,1.9,8.8,9.6,t); feet=[P(A,'LeftFoot')+V((.13*(1-hold(1.9,2.3,5,5.6,t)),0,0)),P(A,'RightFoot')]
    struggle=hold(2.1,2.6,4.3,5.0,t); tire=1-.7*ss(2.6,4.2,2.6+max(0,t-3)/6.5*1.6)
    # both rock together, he pulls up and back in tugs; the guard's head drops when he is out
    tug=math.sin((t-2.2)*4.2); turn(G,'Spine',Q(X,math.radians((15-3.5*(tug+1)*tire)*struggle))); turn(G,'Spine1',Q((0,1,0),math.radians(5*math.sin(t*2.6)*struggle*tire)))
    lim=ss(4.6,5.2,t)*(1-ss(6.8,7.6,t)); turn(G,'Neck',Q(X,math.radians(14*lim))); turn(G,'Head',Q(X,math.radians(16*lim)))
    n=P(G,'Neck'); u=(P(G,'Head')-P(G,'Spine2')).normalized(); l=(P(G,'LeftArm')-P(G,'RightArm')); l=(l-u*l.dot(u)).normalized(); f=l.cross(u).normalized()
    turn(A,'Spine',Q(X,math.radians(-10*hold(5.2,6.0,6.3,7.0,t)+16*hold(6.4,7.3,8.0,9.0,t))))
    hug=hold(1.6,2.2,6.9,7.8,t); want=n-f*.088+l*.072+u*.006
    sp=P(A,'Spine'); q=(P(A,'Neck')-sp).rotation_difference(want-sp); ang=min(q.angle,math.radians(24)); turn(A,'Spine',Q(q.axis,ang*hug*.8))
    d=(want-P(A,'Neck'))*hug; d.z=max(-.06,min(.015,d.z)); d=d*min(1,.09/max(d.length,1e-6)); Ae.location+=d; up(); left_over=(want-P(A,'Neck')).length*hug
    ik(A,'Left',feet[0],V((.55,-1,0)),st,'leg'); ik(A,'Right',feet[1],V((-.25,-1,0)),hug,'leg') 
    turn(A,'Neck',Q((0,1,0),math.radians(12*h)))
    gap=.118
    for _ in range(90):  # heads side by side, never one in the other
        c0=(P(A,'Head')+P(A,'HeadTop_End'))/2; c1=(P(G,'Head')+P(G,'HeadTop_End'))/2; dd=c0-c1
        if dd.length>=gap*hug or hug<.05: break
        way=(dd.normalized()*.3+l*.8-f*.35).normalized(); nk=P(A,'Neck'); arm_=c0-nk; turn(A,'Neck',Q(arm_.cross(way).normalized(),math.radians(.5)))
    turn(A,'Head',Q(X,math.radians(-12*fall)))
    if i==72: print('forward check',f,'left',l,'up',u)
    # right arm: the elbow before the throat, the hand on his own left biceps; left arm: the hand behind the guard's head
    m1=ik(A,'Right',n+l*.082+f*.052+u*.006,f*1.0-l*.45-u*.15,h,(l*.9-f*.25-u*.1).normalized())
    # the left hand locks the right one: it is put on the right wrist itself, so the two hold each other whatever the bodies do
    rw,rk=P(A,'RightHand'),P(A,'RightHandMiddle1'); m2=ik(A,'Left',rw.lerp(rk,.55)+f*.026+l*.03-u*.012,l*.9-u*.8,hold(1.8,2.5,7.7,8.4,t),(-l*.95-f*.1+u*.25).normalized())
    curl(A,'Right',CURL,h); curl(A,'Left',CURL,h)
    # the guard's hands on the arm at his throat, one gives up after the other
    e,w=P(A,'RightForeArm'),P(A,'RightHand'); s0=P(A,'RightArm'); j=math.sin(t*7)*.007*tire
    gR=hold(1.95,2.4,4.35,4.9,t); gL=hold(2.05,2.55,4.6,5.3,t)
    m3=ik(G,'Right',e.lerp(s0,.10)+f*.052-u*(.050+j)+l*.01,-l*.8-u*.8+f*.3,gR,(u*1-f*.55+l*.15).normalized()); m4=ik(G,'Left',e.lerp(w,.45)+f*.056-u*(.052-j),l*.8-u*.8+f*.3,gL,(u*1-f*.6-l*.15).normalized())
    curl(G,'Right',CURL,gR); curl(G,'Left',CURL,gL)
    m3=max(m3,m4); m4=left_over
    # let go: two fingers on his neck, the other hand on his own knee
    c1=hold(7.7,8.4,9.2,9.8,t)
    m1+=ik(A,'Right',n-l*.05+f*.075+u*.0+V((0,.03,.03)),V((-1,.3,-.2)),c1,(V((.35,-.6,-.7))).normalized())
    curl(A,'Right',CURL,h); curl(A,'Left',CURL,h)
    if i%12==0: print('%4.1f miss R %.3f L %.3f | guard %.3f chest off %.3f | heads apart %.3f | neck h agent %.2f guard %.2f'%(t,m1,m2,m3,m4,((P(A,'Head')+P(A,'HeadTop_End')-P(G,'Head')-P(G,'HeadTop_End'))/2).length,P(A,'Neck').z,n.z))
    for a,e_ in((A,Ae),(G,Ge)):
        e_.keyframe_insert('location',frame=i)
        for b in a.pose.bones:
            q=b.rotation_quaternion.copy(); z=prev.get((a.name,b.name))
            if z and z.dot(q)<0: q.negate(); b.rotation_quaternion=q
            prev[(a.name,b.name)]=q; b.keyframe_insert('rotation_quaternion',frame=i)
            if b.name.endswith('Hips'): b.keyframe_insert('location',frame=i)
# last: every key becomes the weighted mean of its neighbours (a quarter of a second in all), so no joint pops
W_=[1,3,6,7,6,3,1]
for o_ in(A,Ae,G,Ge):
    act=o_.animation_data.action
    for fc in act.layers[0].strips[0].channelbags[0].fcurves:
        k_=fc.keyframe_points; v_=[z.co[1] for z in k_]; m_=len(v_)
        for i in range(m_): k_[i].co[1]=sum(w*v_[max(0,min(m_-1,i+j-3))] for j,w in enumerate(W_))/27
        fc.update()
for x in bpy.data.objects:
    if x.type=='MESH': x.hide_viewport=False
sc.frame_set(108); dg=bpy.context.evaluated_depsgraph_get(); bd=[x for x in bpy.data.objects if x.name=='Body'][0]; ev=bd.evaluated_get(dg); me=ev.to_mesh()
top=sorted(range(len(me.vertices)),key=lambda k:-(ev.matrix_world@me.vertices[k].co).z)[:6]
for k in top: print('top miss',[round(c,2) for c in ev.matrix_world@me.vertices[k].co],[(bd.vertex_groups[g.group].name[10:],round(g.weight,2)) for g in bd.data.vertices[k].groups if g.weight>.01])
print('miss right hand',[round(c,2) for c in P(G,'RightHand')],[round(c,2) for c in P(G,'RightHandMiddle3')],'left',[round(c,2) for c in P(G,'LeftHand')],[round(c,3) for c in B(G,'RightHand').matrix.to_scale()])
sc.frame_start,sc.frame_end=0,N
bpy.ops.wm.save_as_mainfile(filepath=R+'temp/work/choke/choke.blend')
