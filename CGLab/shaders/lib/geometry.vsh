in vec3 mc_Entity;
in vec4 at_tangent;
out vec2 vUV;
out vec2 vLight;
out vec4 vColor;
out vec3 vNormal;
out vec3 vTangent;
out float vHandedness;
out vec3 vWorld;
flat out float vMaterial;
void main() {
    vec4 view = gl_ModelViewMatrix * gl_Vertex;
    vec3 world = (gbufferModelViewInverse * view).xyz;
    float material = mc_Entity.x;
#ifdef PASS_BLOCK
    material = float(blockEntityId);
#endif
#ifdef PASS_ENTITY
    material = 20000.0;
#endif
#if WIND == 1
    if (abs(material - 10003.0) < 0.5) {
        vec3 absolutePosition = world + cameraPosition;
        float wave = sin(frameTimeCounter * 1.7 + absolutePosition.x * 0.65 + absolutePosition.z * 0.47);
        world.xz += vec2(0.035, 0.018) * wave;
        view = gbufferModelView * vec4(world, 1);
    }
#endif
#if WATER_WAVES == 1
    if (abs(material - 10001.0) < 0.5) {
        vec2 p = (world + cameraPosition).xz;
        world.y += 0.035 * sin(p.x * 0.8 + p.y * 0.5 + frameTimeCounter * 1.4);
        view = gbufferModelView * vec4(world, 1);
    }
#endif
    gl_Position = gl_ProjectionMatrix * view;
    vUV = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    vLight = clamp((gl_TextureMatrix[1] * gl_MultiTexCoord1).xy, vec2(0.0), vec2(1.0));
    vColor = gl_Color;
    vNormal = safeNormalize(mat3(gbufferModelViewInverse) * (gl_NormalMatrix * gl_Normal));
    vTangent = safeNormalize(mat3(gbufferModelViewInverse) * (gl_NormalMatrix * at_tangent.xyz));
    vHandedness = at_tangent.w;
    vWorld = world;
    vMaterial = material;
}
