#version 130
#define CGLAB_NETHER
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/math.glsl"
in vec2 texcoord;
/* RENDERTARGETS: 7 */
void main(){
    vec3 total=vec3(0);
#if BLOOM == 1 && DEBUG_VIEW == 0
    vec2 pixel=1.0/vec2(viewWidth,viewHeight);
    float weight=0.0;
    for(int ring=1;ring<=4;++ring){
        float radius=float(ring*ring)*2.0;
        for(int i=0;i<8;++i){
            float angle=float(i)*PI*0.25;
            vec3 c=texture(colortex3,texcoord+vec2(cos(angle),sin(angle))*pixel*radius).rgb;
            float w=1.0/float(ring);
            vec3 highlight=min(c*max(luminance(c)-1.5,0.0)/max(luminance(c),0.001),vec3(4.0));
            total+=highlight*w;
            weight+=w;
        }
    }
    total/=max(weight,0.001);
#endif
    gl_FragData[0]=vec4(total,1);
}
