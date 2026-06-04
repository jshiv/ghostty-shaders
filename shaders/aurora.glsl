// "Aurora" — slow vertical curtains of green/violet light.
// Domain-warped fBm shaped into vertical bands, blended into the
// terminal's dark background so text stays readable.

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 345.45));
    p += dot(p, p + 34.345);
    return fract(p.x * p.y);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float amp = 0.5;
    for (int i = 0; i < 5; i++) {
        v += amp * noise(p);
        p *= 2.0;
        amp *= 0.5;
    }
    return v;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    float t = iTime * 0.06;

    // Slowly drifting, horizontally-warped field -> wavy vertical curtains.
    float warp = fbm(vec2(uv.x * 3.0 + t, uv.y * 1.5 - t * 0.5)) * 0.6;
    float curtain = fbm(vec2(uv.x * 5.0 + warp + t * 0.7, t * 0.3));

    // Vertical falloff: brightest in the upper third, fading toward the bottom.
    float vertical = smoothstep(0.0, 0.9, 1.0 - uv.y);
    float intensity = pow(curtain, 2.0) * vertical;

    // Filamentary banding within the curtains.
    intensity *= 0.6 + 0.4 * sin((uv.x * 18.0 + warp * 6.0) + t * 2.0);
    intensity = max(intensity, 0.0);

    // Green core shifting toward violet at the top edges.
    vec3 green  = vec3(0.1, 1.0, 0.45);
    vec3 violet = vec3(0.55, 0.25, 1.0);
    vec3 aurora = mix(green, violet, smoothstep(0.3, 1.0, curtain)) * intensity;

    // --- blend into terminal background ---
    vec2 terminalUV = fragCoord / iResolution.xy;
    vec4 terminalColor = texture(iChannel0, terminalUV);
    float terminalBrightness = dot(terminalColor.rgb, vec3(0.2126, 0.7152, 0.0722));
    float bgMask = 1.0 - smoothstep(0.08, 0.35, terminalBrightness);

    const float blendStrength = 0.55;
    fragColor = vec4(terminalColor.rgb + aurora * blendStrength * bgMask, 1.0);
}
