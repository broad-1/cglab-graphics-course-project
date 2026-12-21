out vec2 texcoord;
#ifdef CGLAB_HEADLESS
in vec2 in_position;
in vec2 in_uv;
void main() { gl_Position = vec4(in_position, 0, 1); texcoord = in_uv; }
#else
void main() { gl_Position = ftransform(); texcoord = gl_MultiTexCoord0.st; }
#endif
