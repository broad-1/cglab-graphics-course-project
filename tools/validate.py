"""Compile/link real GLSL on a local OpenGL compatibility context.

The headless fullscreen define changes only the quad vertex input.
OptiFine include expansion is mirrored here. Game integration is a separate test.
"""
from pathlib import Path
import argparse, json, re
import glfw, moderngl
ROOT=Path(__file__).resolve().parents[1]
SHADERS=ROOT/'CGLab'/'shaders'

def expand(path, options=None, stack=()):
    if path in stack: raise ValueError('Include cycle')
    text=path.read_text(encoding='utf-8')
    def include(m):
        name=m.group(1)
        target=SHADERS/name.lstrip('/') if name.startswith('/') else path.parent/name
        return expand(target,options,stack+(path,))
    text=re.sub(r'^\s*#include\s+"([^"]+)"\s*$',include,text,flags=re.M)
    if options:
        for key,value in options.items():
            text=re.sub(r'(^\s*#define\s+'+re.escape(key)+r')\s+\S+',r'\g<1> '+str(value),text,flags=re.M)
    return text

def context():
    if not glfw.init(): raise RuntimeError('GLFW initialization failed')
    glfw.window_hint(glfw.VISIBLE,False)
    glfw.window_hint(glfw.CONTEXT_VERSION_MAJOR,3)
    glfw.window_hint(glfw.CONTEXT_VERSION_MINOR,3)
    glfw.window_hint(glfw.OPENGL_PROFILE,glfw.OPENGL_COMPAT_PROFILE)
    window=glfw.create_window(320,180,'CGLab validation',None,None)
    if not window: raise RuntimeError('Compatibility context unavailable')
    glfw.make_context_current(window)
    return moderngl.create_context(),window

def validate():
    ctx,window=context()
    report={'renderer':ctx.info['GL_RENDERER'],'version':ctx.info['GL_VERSION'],'programs':[],'failures':[]}
    cases=[('default',{}),('quality',{'SOFT_SHADOWS':2,'GI_RAYS':4,'GI_STEPS':40,'FOG_STEPS':20,'SSR_STEPS':48}),
           ('fast',{'SSGI':0,'SSR':0,'VOLUMETRIC_FOG':0,'BLOOM':0,'FXAA':0}),
           ('labpbr-ai',{'PBR_MODE':1,'AI_DENOISE':1,'PHONG_MODE':1})]
    for case,options in cases:
        for frag in sorted(SHADERS.glob('*.fsh')):
            vert=frag.with_suffix('.vsh')
            if not vert.exists(): continue
            try:
                p=ctx.program(vertex_shader=expand(vert,options),fragment_shader=expand(frag,options))
                p.release()
                report['programs'].append(case+'/'+frag.stem)
            except Exception as error:
                report['failures'].append({'program':case+'/'+frag.stem,'error':str(error)})
    for dimension in ('world-1','world1'):
        for frag in sorted((SHADERS/dimension).glob('*.fsh')):
            try:
                p=ctx.program(vertex_shader=expand(frag.with_suffix('.vsh')),fragment_shader=expand(frag))
                p.release()
                report['programs'].append(dimension+'/'+frag.stem)
            except Exception as error: report['failures'].append({'program':dimension+'/'+frag.stem,'error':str(error)})
    out=ROOT/'tests';out.mkdir(exist_ok=True)
    (out/'compile_report.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
    print(report['renderer'],report['version'])
    print('Linked',len(report['programs']),'Failed',len(report['failures']))
    for item in report['failures'][:12]: print(item['program'],item['error'][:1800])
    glfw.destroy_window(window);glfw.terminate()
    if report['failures']: raise SystemExit(1)
if __name__=='__main__':validate()
