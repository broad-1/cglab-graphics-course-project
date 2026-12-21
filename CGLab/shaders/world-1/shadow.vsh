#version 130
#define CGLAB_NETHER
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
in vec3 mc_Entity;
out vec2 vUV;
out vec4 vColor;
out float vMaterial;
void main() {
    vec4 p = gl_Vertex;
#if WIND == 1
    if (abs(mc_Entity.x - 10003.0) < 0.5) {
        vec3 w = p.xyz + cameraPosition;
        p.xz += vec2(0.035, 0.018) * sin(frameTimeCounter * 1.7 + w.x * 0.65 + w.z * 0.47);
    }
#endif
    gl_Position = gl_ProjectionMatrix * gl_ModelViewMatrix * p;
    vUV = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vColor = gl_Color;
    vMaterial = mc_Entity.x;
}
