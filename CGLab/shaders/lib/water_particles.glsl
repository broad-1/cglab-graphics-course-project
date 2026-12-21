// OptiFine shares its textured programs among many particle types. Identify
// underwater motes and bubble rims from their sprite, without fixed atlas UVs.
bool writeWaterParticle(vec4 sprite) {
    // The nearly white glint inside the ring is also slightly cyan. It can
    // be separated from the actual rim by a transparent texel.
    bool rim = sprite.b > 0.75 && sprite.g > 0.55 && sprite.b >= sprite.g &&
               sprite.g - sprite.r > 0.025 && min(min(vColor.r,vColor.g),vColor.b) > 0.75;
    bool mote = false;
    if (!rim) {
        // Only accept isolated white texels on neutral or cool motes.
        if (min(min(sprite.r,sprite.g),sprite.b) < 0.90 ||
            abs(vColor.r-vColor.g) >= 0.10 || vColor.b < vColor.r-0.04) return false;
        ivec2 size = textureSize(gtexture,0);
        ivec2 cell = ivec2(vUV * vec2(size));
        if (any(lessThan(cell,ivec2(1))) || any(greaterThanEqual(cell,size-1))) return false;
        vec4 a = texelFetchOffset(gtexture,cell,0,ivec2(1,0));
        vec4 b = texelFetchOffset(gtexture,cell,0,ivec2(-1,0));
        vec4 c = texelFetchOffset(gtexture,cell,0,ivec2(0,1));
        vec4 d = texelFetchOffset(gtexture,cell,0,ivec2(0,-1));
        if (max(max(a.a,b.a),max(c.a,d.a)) >= 0.1) return false;
        mote = true;
    }
    if (sprite.a*vColor.a < 0.10) discard;
    vec2 light = clamp((vLight-0.03125)/0.9375,vec2(0),vec2(1));
    vec3 tint = mote ? vec3(0.16,0.54,0.65)
                     : mix(vec3(0.24,0.72,0.91),vec3(0.92,1.0,1.0),sprite.r);
    // A negative emission channel marks a scattering sprite. Keep the G-buffer
    // alpha opaque so blending cannot mix the flag with a solid behind it.
    gl_FragData[0] = vec4(tint,1.0);
    gl_FragData[1] = vec4(0.5,0.5,1.0,0.04);
    gl_FragData[2] = vec4(light, mote ? -1.0 : -2.0, 1.0);
    return true;
}
