#version 130
#define CGLAB_NETHER
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/math.glsl"
#define PASS_WEATHER
/* RENDERTARGETS: 3 */
#include "/lib/sky.glsl"
#include "/lib/brdf.glsl"
#include "/lib/shadows.glsl"
#include "/lib/raytrace.glsl"
#include "/lib/transparent.fsh"
