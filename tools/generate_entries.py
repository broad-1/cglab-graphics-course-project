"""Generate thin OptiFine entry points for shared original shaders."""
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1] / 'CGLab' / 'shaders'
def write(name, text): (ROOT / name).write_text(text, encoding='utf-8')
header = '#version 130\n'
common = '#include "/lib/settings.glsl"\n#include "/lib/uniforms.glsl"\n#include "/lib/math.glsl"\n'
geometry = {
 'terrain':'TERRAIN','block':'BLOCK','entities':'ENTITY','hand':'HAND',
 'basic':'BASIC','line':'BASIC','textured':'PARTICLE','textured_lit':'PARTICLE',
 'damagedblock':'DAMAGE','spidereyes':'EMISSIVE',
}
for name, flag in geometry.items():
 for stage in ('vsh','fsh'):
  source = header + f'#define PASS_{flag}\n' + common
  if stage == 'fsh': source += '/* RENDERTARGETS: 0,1,2 */\n'
  source += f'#include "/lib/geometry.{stage}"\n'
  write(f'gbuffers_{name}.{stage}', source)
for name in ('water','hand_water','weather','beaconbeam','armor_glint'):
 for stage in ('vsh','fsh'):
  source=header+common
  if name == 'hand_water': source += '#define PASS_HAND\n'
  if name == 'weather': source += '#define PASS_WEATHER\n'
  if name in ('beaconbeam','armor_glint'): source += '#define PASS_GLOW\n'
  if name == 'entities_translucent': source += '#define PASS_ENTITY\n'
  if name == 'block_translucent': source += '#define PASS_BLOCK\n'
  if stage == 'vsh': source += '#include "/lib/geometry.vsh"\n'
  else: source += '/* RENDERTARGETS: 3 */\n#include "/lib/sky.glsl"\n#include "/lib/brdf.glsl"\n#include "/lib/shadows.glsl"\n#include "/lib/raytrace.glsl"\n#include "/lib/transparent.fsh"\n'
  write(f'gbuffers_{name}.{stage}',source)
for name in ('skybasic','skytextured','clouds'):
 write(f'gbuffers_{name}.vsh',header+'void main() { gl_Position = ftransform(); }\n')
 write(f'gbuffers_{name}.fsh',header+'/* RENDERTARGETS: 0 */\nvoid main() { discard; }\n')
for name in ('deferred','deferred1','deferred2','deferred3','deferred4','composite','composite1','composite2','final'):
 write(name+'.vsh',header+'#include "/lib/fullscreen.vsh"\n')
for dimension, flag in [('world-1','CGLAB_NETHER'),('world1','CGLAB_END')]:
 folder=ROOT/dimension
 folder.mkdir(exist_ok=True)
 for path in list(ROOT.glob('*.vsh'))+list(ROOT.glob('*.fsh')):
  text=path.read_text(encoding='utf-8')
  text=text.replace('#version 130','#version 130\n#define '+flag,1)
  (folder/path.name).write_text(text,encoding='utf-8')
print('Generated entry points and dimension fallbacks')
