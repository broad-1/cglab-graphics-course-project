#ifndef CGLAB_BUFFERS
#define CGLAB_BUFFERS
#ifndef RGBA8
#define RGBA8 32856
#define RGBA16F 34842
#define RGBA32F 34836
#endif
const int colortex0Format = RGBA8;
const int colortex1Format = RGBA16F;
const int colortex2Format = RGBA16F;
const int colortex3Format = RGBA16F;
const int colortex4Format = RGBA16F;
const int colortex5Format = RGBA16F;
const int colortex6Format = RGBA32F;
const int colortex7Format = RGBA16F;
const bool colortex5Clear = false;
const bool colortex6Clear = false;
const vec4 colortex0ClearColor = vec4(0.0, 0.0, 0.0, 0.0);
const vec4 colortex1ClearColor = vec4(0.5, 0.5, 0.8, 0.04);
const vec4 colortex2ClearColor = vec4(0.0, 1.0, 0.0, 1.0);
const bool shadowtex0Nearest = true;
#endif
