# How much each joint of choke.blend pops (third difference between frames) and how far the planted feet drift.
import bpy
s=bpy.context.scene; T={}
for f in range(s.frame_end+1):
    s.frame_set(f)
    for a in('AGENT','GUARD'):
        o=bpy.data.objects[a]
        for b in o.pose.bones:
            n=b.name.split(':')[-1]
            if n in('Head','HeadTop_End','Neck','Hips','LeftHand','RightHand','LeftForeArm','RightForeArm','LeftLeg','RightLeg','LeftFoot','RightFoot'): T.setdefault((a,n),[]).append((o.matrix_world@b.head).copy())
R=[]
for k,p in T.items():
    for i in range(2,len(p)-1): R.append(((p[i+1]-3*p[i]+3*p[i-1]-p[i-2]).length,k,round(i/24,2)))
R.sort(reverse=True); seen={}
for v,k,t in R:
    seen.setdefault(k,[]).append((round(v,4),t))
for k,v in sorted(seen.items(),key=lambda x:-x[1][0][0])[:9]: print('JIT',k,v[:5])
p=T[('AGENT','LeftFoot')]; q=T[('AGENT','RightFoot')]; g=T[('GUARD','LeftFoot')]; h=T[('GUARD','RightFoot')]
for n,z in(('agent L',p),('agent R',q),('guard L',g),('guard R',h)): print('JIT feet, how far they go in the hold (steps count), 1.3-8.1 s',n,round(max((z[i]-z[31]).length for i in range(31,195)),3))
