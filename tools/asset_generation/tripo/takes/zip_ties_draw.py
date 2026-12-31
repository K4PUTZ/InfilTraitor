# Draws one clip of zip_ties_build.py (its header has the command).
import bpy,sys,os,json,struct
sys.path.insert(0,os.path.abspath('tools/asset_generation')); import model_paths as mp
from mathutils import Vector as V, Quaternion as Q, Matrix as M
CL,STEP,VIEWS=sys.argv[-3],int(sys.argv[-2]),[int(x) for x in sys.argv[-1].split(',')]; D=json.load(open('temp/work/ties/%s.json'%CL))
C=M(((1,0,0),(0,0,-1),(0,1,0))); bpy.ops.wm.read_factory_settings(use_empty=True); s=bpy.context.scene
def mat(n,c): m=bpy.data.materials.new(n); m.diffuse_color=(*c,1); return m
def rest_of(path,pre):
    with open(path,'rb') as f: f.read(12); n=struct.unpack('<I',f.read(4))[0]; f.read(4); g=json.loads(f.read(n))
    N=g['nodes']; up={c:i for i,x in enumerate(N) for c in x.get('children',[])}
    def w(i): q=N[i].get('rotation',(0,0,0,1)); m=Q((q[3],*q[:3])).to_matrix(); return w(up[i])@m if i in up else m
    return {x['name']:w(i) for i,x in enumerate(N) if x.get('name','').startswith(pre)}
HID=("Outfit_Coat","Outfit_Hat","Body_Hair_Hat","Outfit_Shirt_Coated","Outfit_Trousers_Coated","Outfit_Belt_Coated","Icosphere")
class Fig:
    def __init__(o,path,cols):
        b=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=os.path.abspath(path)); new=[x for x in bpy.data.objects if x not in b]; o.a=[x for x in new if x.type=='ARMATURE'][0]; o.a.animation_data_clear()
        o.pre=[b.name for b in o.a.pose.bones if b.name.endswith('Hips')][0][:-4]
        for x in new:
            if x.type!='MESH': continue
            if x.name.split('.')[0] in HID or not any(m.type=='ARMATURE' for m in x.modifiers): x.hide_render=True; x.hide_viewport=True; continue
            x.data.materials.clear(); x.data.materials.append(mat(x.name,cols[0] if 'Head' in x.name or 'Hand' in x.name else cols[1] if 'Hair' in x.name else cols[2]))
        o.W=o.a.matrix_world.copy(); T=o.W.to_3x3().normalized(); o.sc=o.W.to_scale(); o.order=[b for b in o.a.pose.bones if b.name.startswith(o.pre)]; R=rest_of(path,o.pre)
        o.rest={b.name:C@R[b.name].transposed()@C.transposed()@T@o.a.data.bones[b.name].matrix_local.to_3x3().normalized() for b in o.order}; o.off={b.name:(b.parent.bone.matrix_local.inverted()@b.bone.matrix_local if b.parent else b.bone.matrix_local) for b in o.order}
    def pose(o,f):
        G,PM={},{}
        for b in o.order:
            k=b.name[len(o.pre):]
            if k not in f['bones']: continue
            x,y,z,w=f['bones'][k]; L=Q((w,x,y,z)).to_matrix(); p=b.parent.name[len(o.pre):] if b.parent else ''; G[k]=G[p]@L if p in G else L
            q=(C@G[k]@C.transposed()@o.rest[b.name]).to_4x4(); at=C@V(f['hips_pos']) if k=='Hips' else o.W@(PM[p]@o.off[b.name]).translation
            PM[k]=o.W.inverted()@M.Translation(at)@q@M.Diagonal((*o.sc,1)); b.rotation_mode='QUATERNION'
            b.matrix_basis=(PM[p]@o.off[b.name]).inverted()@PM[k] if p in PM else o.off[b.name].inverted()@PM[k]
        bpy.context.view_layer.update()
    def at(o,n): return o.W@o.a.pose.bones[o.pre+n].head
g=Fig(mp.enemy('FID','guard_male','game','ENEMY_FID_MALE_LIGHT.glb'),((.75,.52,.4),(.2,.15,.1),(.5,.44,.25))); a=Fig(mp.agent('male','game','AGENT_MALE_LIGHT.glb'),((.75,.52,.4),(.12,.1,.1),(.13,.14,.17)))
for i in range(-2,3):
    for ax in (0,1):
        p=(i+.5)*.816
        bpy.ops.mesh.primitive_cube_add(size=1,location=(p,0,0) if ax==0 else (0,p,0)); o=bpy.context.object; o.scale=(.006,4,.003) if ax==0 else (4,.006,.003); o.data.materials.append(mat('l',(.62,.65,.68)))
bpy.ops.mesh.primitive_plane_add(size=6,location=(0,0,-.003)); bpy.context.object.data.materials.append(mat('f',(.5,.53,.56)))
ties=[]
for i in (0,1): bpy.ops.mesh.primitive_torus_add(major_radius=.034,minor_radius=.006); o=bpy.context.object; o.data.materials.append(mat('t',(.95,.95,.9))); ties.append(o)
c=bpy.data.objects.new('c',bpy.data.cameras.new('c')); s.collection.objects.link(c); s.camera=c; c.data.type='ORTHO'; c.data.ortho_scale=1.7
r=s.render; r.engine='BLENDER_WORKBENCH'; r.resolution_x=r.resolution_y=480; s.display.shading.color_type='MATERIAL'; s.display.shading.show_shadows=True; s.display.shading.show_cavity=True; r.image_settings.file_format='JPEG'
F=range(0,len(D['guard']),STEP); mid=None
for k in F:
    g.pose(D['guard'][k]); a.pose(D['agent'][k])
    if mid is None: mid=(g.at('Hips')+a.at('Hips'))/2; mid.z=.2
    for t,n,m,on in zip(ties,('Hand','Foot'),('ForeArm','Leg'),D['tie'][k]):
        p,q=g.at('Left'+n),g.at('Right'+n); t.hide_render=not on; t.location=(p+q)/2; dirn=((p-g.at('Left'+m)).normalized()+(q-g.at('Right'+m)).normalized()); t.rotation_euler=dirn.to_track_quat('Z','Y').to_euler(); t.scale=(1.35,1,1)
    for v in VIEWS:
        d=V((3,-3,2.45)); d.rotate(M.Rotation(v*1.5708,3,'Z')); c.location=mid+d; c.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler(); r.filepath=os.path.abspath('temp/work/ties/f_%s_%d_%03d.jpg'%(CL,v,k)); bpy.ops.render.render(write_still=True)
