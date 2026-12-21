#version 130
#define CGLAB_NETHER
#include "/lib/uniforms.glsl"
in vec2 vUV;
in vec4 vColor;
in float vMaterial;
void main() {
    if (abs(vMaterial - 10001.0) < 0.5 || abs(vMaterial - 10002.0) < 0.5) discard;
    vec4 c = texture(gtexture, vUV) * vColor;
    if (c.a < max(alphaTestRef, 0.1)) discard;
}
