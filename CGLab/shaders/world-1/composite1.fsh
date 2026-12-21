#version 130
#define CGLAB_NETHER
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/math.glsl"
in vec2 texcoord;
/* RENDERTARGETS: 3 */
void main(){
    vec3 color=texture(colortex3,texcoord).rgb;
    float depth=texture(depthtex0,texcoord).r;
    float z=viewPosition(texcoord,min(depth,0.999999)).z;
    vec4 fog=vec4(0);
    float sum=0.0;
    vec2 halfSize=vec2(viewWidth,viewHeight)*0.5;
    vec2 anchor=(floor(texcoord*halfSize-0.5)+0.5)/halfSize;
    for(int y=0;y<2;++y)for(int x=0;x<2;++x){
        vec2 uv=anchor+vec2(x,y)/halfSize;
        float sd=texture(depthtex0,uv).r;
        float sz=viewPosition(uv,min(sd,0.999999)).z;
        float w=exp(-abs(sz-z)/max(0.5,abs(z)*0.06))+0.0001;
        fog+=texture(colortex4,uv)*w;sum+=w;
    }
    fog/=sum;
#if DEBUG_VIEW == 0
    // OptiFine draws particles after deferred lighting. Their depth is in
    // depthtex0, but colortex3 still contains the scene behind the sprite.
    if (isEyeInWater == 1) {
        vec4 particle = texelFetch(colortex2,ivec2(gl_FragCoord.xy),0);
        if (particle.b < -0.5) {
            bool bubble = particle.b < -1.5;
            vec3 tint = texelFetch(colortex0,ivec2(gl_FragCoord.xy),0).rgb;
            float sun = dayAmount() * (1.0 - 0.35 * rainStrength);
            float energy = 0.035 + 0.21 * sun + 0.28 * sun * particle.g
                         + 0.32 * particle.r + 0.16 * nightVision;
            vec3 lit = tint * energy * (bubble ? 1.55 : 0.92);
            lit *= 1.0 - saturate(blindness + darknessFactor * 0.75);
#if VOLUMETRIC_FOG == 1
            // Exact attenuation at both depths avoids upsampling fog across
            // a one-pixel rim. The water between the rim and wall stays visible.
            float backDepth = texture(depthtex1,texcoord).r;
            float distance = min(length(viewPosition(texcoord,depth)),120.0);
            float back = min(length(viewPosition(texcoord,min(backDepth,0.999999))),120.0);
            vec3 water = vec3(0.02,0.16,0.20);
            color = mix(water,color,exp(-0.055*max(back-distance,0.0)));
            float transmission = exp(-0.055*distance);
            fog = vec4(water*(1.0-transmission),transmission);
#endif
            float coverage = bubble ? mix(0.43,0.80,tint.r) : 0.26;
            color = mix(color,lit,coverage);
        }
    }
    color=color*fog.a+fog.rgb;
#elif DEBUG_VIEW == 9
    color=fog.rgb;
#endif
    gl_FragData[0]=vec4(color,1);
}
