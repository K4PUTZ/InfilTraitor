# A Tripo take on its own model, the camera on the hips: blender -b -P take_render.py -- <glb> <out prefix> <side|quarter>
import bpy,sys,math
from mathutils import Vector
g,o,v=sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.context.scene.render.fps=24
bpy.ops.import_scene.gltf(filepath=g); s=bpy.context.scene
for x in list(bpy.data.objects):
    if x.type=='MESH' and not any(m.type=='ARMATURE' for m in x.modifiers): bpy.data.objects.remove(x)
arm=[x for x in bpy.data.objects if x.type=='ARMATURE'][0]; f0,f1=map(round,arm.animation_data.action.frame_range); s.frame_start,s.frame_end=f0,f1; print('FRAMES',f0,f1)
bpy.ops.mesh.primitive_grid_add(x_subdivisions=32,y_subdivisions=32,size=16); fl=bpy.context.object; m=bpy.data.materials.new('f'); m.diffuse_color=(.22,.24,.27,1); fl.data.materials.append(m)
c=bpy.data.objects.new('c',bpy.data.cameras.new('c')); s.collection.objects.link(c); s.camera=c; c.data.type='ORTHO'; c.data.ortho_scale=1.75
d=Vector((1,0,.12) if v=='side' else (.75,-.75,.62)).normalized(); t=Vector((0,.05,.42)); c.location=t+d*6; c.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler()
r=s.render; r.engine='BLENDER_WORKBENCH'; r.resolution_x=640; r.resolution_y=640; s.display.shading.light='STUDIO'; s.display.shading.color_type='TEXTURE'; s.display.shading.show_shadows=True; s.display.render_aa='5'
r.image_settings.file_format='JPEG'; r.image_settings.quality=92; r.filepath=o
fl.modifiers.new('w','WIREFRAME').thickness=.012; fl.modifiers['w'].use_replace=False; fl.data.materials.append(bpy.data.materials.new('l')); fl.data.materials[1].diffuse_color=(.6,.65,.7,1); fl.modifiers['w'].material_offset=1
for n,(px,pz),col in():
    bpy.ops.mesh.primitive_torus_add(location=(px,-pz,0),major_radius=.2,minor_radius=.015); q=bpy.data.materials.new(n); q.diffuse_color=col; bpy.context.object.data.materials.append(q)
hip=[b for b in arm.pose.bones if b.name.endswith('Hips')][0]; c.data.ortho_scale=2.2
for f in range(f0,f1+1):
    s.frame_set(f); h=(arm.matrix_world@hip.matrix).translation; c.location=Vector((h.x,h.y,.42))+d*12; r.filepath='%s%04d.jpg'%(o,f); bpy.ops.render.render(write_still=True)
