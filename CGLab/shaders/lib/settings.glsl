#ifndef CGLAB_SETTINGS
#define CGLAB_SETTINGS
// Original CGLab implementation. Standard OptiFine option syntax.
#define SHADOWS 1 // [0 1]
#define SOFT_SHADOWS 1 // [0 1 2]
#define BOUNCE_FILL 1.0 // [0.0 0.5 0.75 1.0 1.25 1.5]
#define SSGI 1 // [0 1]
#define GI_RAYS 4 // [1 2 4]
#define GI_STEPS 24 // [12 24 40]
#define GI_STRENGTH 0.65 // [0.0 0.35 0.65 1.0 1.5]
#define TEMPORAL_GI 1 // [0 1]
#define AI_DENOISE 0 // [0 1]
#define SSR 1 // [0 1]
#define SSR_STEPS 32 // [16 32 48]
#define VOLUMETRIC_FOG 1 // [0 1]
#define FOG_STEPS 12 // [6 12 20]
#define FOG_DENSITY 0.65 // [0.0 0.35 0.65 1.0 1.5]
#define WATER_WAVES 1 // [0 1]
#define WIND 1 // [0 1]
#define HAND_LIGHT 1 // [0 1]
#define HAND_LIGHT_RANGE 12.0 // [8.0 12.0 16.0]
#define HAND_LIGHT_STRENGTH 1.25 // [0.65 1.0 1.25 1.6 2.0]
#define PBR_MODE 0 // [0 1]
#define PHONG_MODE 0 // [0 1]
#define CLOUDS 1 // [0 1]
#define BLOOM 1 // [0 1]
#define BLOOM_STRENGTH 0.08 // [0.0 0.08 0.16 0.3]
#define EXPOSURE 1.1 // [0.65 0.85 1.1 1.35 1.65]
#define SATURATION 1.04 // [0.85 1.0 1.04 1.15]
#define FXAA 0 // [0 1]
#define DEBUG_VIEW 0 // [0 1 2 3 4 5 6 7 8 9]
const int shadowMapResolution = 2048; // [1024 2048 4096]
const float shadowDistance = 96.0; // [64.0 96.0 128.0]
const float sunPathRotation = -25.0;
const float shadowIntervalSize = 2.0;
const float wetnessHalflife = 70.0;
const float drynessHalflife = 140.0;
#endif
