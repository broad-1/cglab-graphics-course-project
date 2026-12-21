#version 130
#define CGLAB_NETHER
#include "/lib/settings.glsl"
#include "/lib/uniforms.glsl"
#include "/lib/math.glsl"
#include "/lib/ai_weights.glsl"
in vec2 texcoord;
/* RENDERTARGETS: 4 */
void main(){
    vec2 pixel=2.0/vec2(viewWidth,viewHeight);
    float d=texture(depthtex0,texcoord).r;
    vec3 p=viewPosition(texcoord,min(d,0.999999));
    vec3 n=octDecode(texture(colortex1,texcoord).rg);
    vec4 center=texture(colortex4,texcoord),sum=vec4(0);
    float weights=0.0, first=0.0, second=0.0;
    for(int y=-2;y<=2;++y) for(int x=-2;x<=2;++x){
        vec2 uv=clamp(texcoord+vec2(x,y)*pixel,vec2(0.001),vec2(0.999));
        float sd=texture(depthtex0,uv).r;
        vec3 sn=octDecode(texture(colortex1,uv).rg);
        float sz=viewPosition(uv,min(sd,0.999999)).z;
        float w=exp(-abs(sz-p.z)/max(0.12,abs(p.z)*0.025))*pow(max(dot(n,sn),0.0),24.0);
        w*=exp(-float(x*x+y*y)*0.25);
        vec4 value=texture(colortex4,uv);
        sum+=value*w;weights+=w;
        if(abs(x)<=1 && abs(y)<=1){float l=luminance(value.rgb);first+=l;second+=l*l;}
    }
    vec4 filtered=sum/max(weights,1e-5);
#if AI_DENOISE == 1
    float features[10];
    float mean=first/9.0,var=max(second/9.0-mean*mean,0.0);
    features[0]=clamp(luminance(center.rgb)/5.0,0.0,1.0);
    features[1]=clamp(luminance(filtered.rgb)/5.0,0.0,1.0);
    features[2]=clamp(sqrt(var)/5.0,0.0,1.0);
    features[3]=clamp(abs(luminance(center.rgb)-luminance(filtered.rgb))/5.0,0.0,1.0);
    features[4]=clamp(-p.z/64.0,0.0,1.0);
    features[5]=texture(colortex1,texcoord).z;
    features[6]=weights/9.0;
    features[7]=center.a;
    features[8]=float(GI_RAYS)/4.0;
    features[9]=1.0;
    float strength=aiDenoiseWeight(features);
    filtered=mix(center,filtered,strength);
#endif
    gl_FragData[0]=filtered;
}
