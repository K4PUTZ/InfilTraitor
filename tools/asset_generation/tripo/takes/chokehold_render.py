# One view of temp/work/choke/choke.blend: -- <folder> <side|quarter|other|back|near|nearside> <frame step>
import bpy,sys
from mathutils import Vector
o,v,step=sys.argv[sys.argv.index('--')+1:]; s=bpy.context.scene
bpy.ops.mesh.primitive_grid_add(x_subdivisions=20,y_subdivisions=20,size=8,location=(0,0,0)); fl=bpy.context.object; m=bpy.data.materials.new('f'); m.diffuse_color=(.23,.25,.28,1)
for x in bpy.data.objects:
    if x.type=='MESH' and x.name in('Body','Head') and x.find_armature() and x.find_armature().name=='GUARD':
        k=bpy.data.materials.new('g'+x.name); k.diffuse_color=(.42,.36,.22,1) if x.name=='Body' else (.72,.5,.38,1); x.data.materials.clear(); x.data.materials.append(k)
if 1: pass; fl.data.materials.append(m)
c=bpy.data.objects.new('c',bpy.data.cameras.new('c')); s.collection.objects.link(c); s.camera=c; c.data.type='ORTHO'; c.data.ortho_scale=.62 if v.startswith('near') else 1.35
d={'side':Vector((1,0,.12)),'quarter':Vector((.75,-.75,.62)),'other':Vector((-.75,-.75,.62)),'near':Vector((.35,-1,.35)),'nearside':Vector((1,-.35,.25)),'back':Vector((.75,.75,.62))}[v].normalized(); c.location=(Vector((0,-.78,.72)) if v.startswith('near') else Vector((0,-.45,.42)))+d*6; c.rotation_euler=(-d).to_track_quat('-Z','Y').to_euler()
r=s.render; r.engine='BLENDER_WORKBENCH'; r.resolution_x=r.resolution_y=640; s.display.shading.light='STUDIO'; s.display.shading.color_type='TEXTURE'; s.display.shading.show_shadows=True; s.display.shading.show_cavity=True; r.image_settings.file_format='JPEG'; r.image_settings.quality=92; s.frame_step=int(step); r.filepath='%s/%s_'%(o,v); bpy.ops.render.render(animation=True)
