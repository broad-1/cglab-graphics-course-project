"""Build an original showcase datapack. Only installed into QA copy by --qa."""
from pathlib import Path
import json, zipfile, sys
ROOT=Path(__file__).resolve().parents[1]
COMMANDS=[]
def cmd(s):COMMANDS.append(s)
def fill(x0,y0,z0,x1,y1,z1,block):cmd(f'fill {x0} {y0+100} {z0} {x1} {y1+100} {z1} {block}')
def block(x,y,z,name):cmd(f'setblock {x} {y+100} {z} {name}')
def build():
 cmd('gamerule doDaylightCycle false');cmd('gamerule doWeatherCycle false');cmd('gamerule doMobSpawning false')
 cmd('time set 2500');cmd('weather clear')
 # Open courtyard above ground. This function intentionally replaces this bounded volume.
 for x in range(-32,32,8): fill(x,101,-24,x+7,121,28,'air')
 fill(-32,99,-24,31,99,28,'smooth_stone')
 fill(-32,100,-24,31,100,28,'white_concrete')
 # Enclosed room for handheld torch tests.
 fill(21,101,-20,31,108,-8,'stone_bricks')
 fill(22,102,-19,30,107,-9,'air')
 for x in range(-32,32,8):
  fill(x,100,-24,x,100,28,'polished_andesite')
 for z in range(-24,29,8):
  fill(-32,100,z,31,100,z,'polished_andesite')
 # Reflection pool with varying bottom depth.
 fill(-27,97,-4,-7,100,20,'smooth_quartz')
 fill(-26,98,-3,-8,100,19,'water')
 fill(-26,97,-3,-8,97,19,'prismarine')
 fill(-26,98,-3,-22,98,19,'sand')
 fill(-26,99,-3,-25,99,19,'sand')
 for x in (-27,-7):
  for z in range(-4,21,4):block(x,101,z,'sea_lantern')
 # Cornell-inspired GI booth, open front.
 fill(3,101,-16,19,109,-16,'white_concrete')
 fill(3,101,-15,3,109,-5,'red_concrete')
 fill(19,101,-15,19,109,-5,'lime_concrete')
 fill(3,110,-16,19,110,-5,'white_concrete')
 fill(4,101,-15,18,101,-5,'white_concrete')
 fill(7,102,-13,9,105,-11,'white_concrete')
 fill(13,102,-10,15,104,-8,'white_concrete')
 fill(9,109,-12,13,109,-9,'sea_lantern')
 # Materials on individual plinths.
 materials=['iron_block','gold_block','copper_block','stone_bricks','oak_planks','glowstone']
 for i,material in enumerate(materials):
  x=0+i*5
  fill(x,101,6,x+2,101,8,'polished_blackstone')
  fill(x,102,6,x+2,104,8,material)
 # Slatted pergola, volumetric shadow stripes.
 for x in (-28,-10):
  for z in (-20,-8):fill(x,101,z,x,109,z,'stripped_oak_log')
 for z in range(-20,-7,2):fill(-29,110,z,-9,110,z,'oak_planks')
 # Trees for cutout alpha shadows.
 for x,z in [(-30,24),(-3,23),(26,23),(-30,-22)]:
  fill(x,101,z,x,107,z,'oak_log')
  fill(x-2,106,z-2,x+2,108,z+2,'oak_leaves[persistent=true]')
  fill(x-1,109,z-1,x+1,110,z+1,'oak_leaves[persistent=true]')
 # Colored glass and underwater silhouettes.
 for i,color in enumerate(['red','lime','blue','white']):
  fill(-24+i*4,101,16,-22+i*4,104,16,color+'_stained_glass')
 cmd('gamemode creative @a')
 cmd('tp @a 28 201 27 137 8')
 cmd('tellraw @a {"text":"CGLab showcase ready. /function cglab:day, :sunset, :night, :rain, :overview","color":"aqua"}')
 output=ROOT/'demo'/'CGLab_Showcase'
 path=output/'data'/'cglab'/'function';path.mkdir(parents=True,exist_ok=True)
 (output/'pack.mcmeta').write_text(json.dumps({'pack':{'pack_format':48,'description':'Original CGLab rendering showcase for Minecraft 1.21.1'}},indent=2),encoding='utf-8')
 functions={'build':'\n'.join(COMMANDS)+'\n','day':'time set 2500\nweather clear\n',
 'sunset':'time set 11500\nweather clear\n','night':'time set 18000\nweather clear\n',
 'rain':'time set 5000\nweather rain\n','overview':'tp @s 28 204 27 137 8\n',
 'gi':'tp @s 11 204 0 180 2\n','water':'tp @s -16 203 25 180 8\n',
 'fog':'time set 1000\ntp @s -18 203 1 180 -5\n',
 'dark':'tp @s 26 202 -11 180 0\ntime set 18000\n',
 'torch':'item replace entity @s weapon.offhand with minecraft:air\nitem replace entity @s weapon.mainhand with minecraft:torch\n',
 'offhand':'item replace entity @s weapon.mainhand with minecraft:air\nitem replace entity @s weapon.offhand with minecraft:torch\n',
 'empty':'item replace entity @s weapon.mainhand with minecraft:air\nitem replace entity @s weapon.offhand with minecraft:air\n'}
 for name,text in functions.items():(path/(name+'.mcfunction')).write_text(text,encoding='utf-8')
 (ROOT/'dist').mkdir(exist_ok=True)
 with zipfile.ZipFile(ROOT/'dist'/'CGLab_Showcase_Datapack.zip','w',zipfile.ZIP_DEFLATED) as z:
  for p in output.rglob('*'):
   if p.is_file():z.write(p,p.relative_to(output).as_posix())
 if '--qa' in sys.argv:
  target=ROOT/'.test-runtime'/'saves'/'CGLab_Test'/'datapacks'/'CGLab_Showcase'
  import shutil
  shutil.copytree(output,target,dirs_exist_ok=True)
 print('Showcase datapack ready')
if __name__=='__main__':build()
