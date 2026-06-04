// "CRT Bloom" — phosphor-style glow around bright text.
// Reactive: samples a neighborhood of the terminal, extracts the bright
// parts, blurs them, and adds the glow back on top. Your text stays fully
// visible and gains a soft halo. Pairs well as the LAST shader in a stack.

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 texel = 1.0 / iResolution.xy;

    vec3 original = texture(iChannel0, uv).rgb;

    // Gaussian-ish blur of the *bright* parts only (the glowing text).
    const float threshold = 0.25;   // only pixels brighter than this bloom
    const int   R = 3;              // kernel radius in pixels
    const float spread = 2.2;       // sample step multiplier

    vec3 bloom = vec3(0.0);
    float total = 0.0;
    for (int x = -R; x <= R; x++) {
        for (int y = -R; y <= R; y++) {
            vec2 o = vec2(float(x), float(y)) * texel * spread;
            float w = exp(-float(x * x + y * y) / 4.0); // gaussian weight
            vec3 s = texture(iChannel0, uv + o).rgb;
            float lum = dot(s, vec3(0.2126, 0.7152, 0.0722));
            vec3 bright = s * smoothstep(threshold, threshold + 0.2, lum);
            bloom += bright * w;
            total += w;
        }
    }
    bloom /= total;

    const float glowStrength = 0.9; // how intense the halo is

    // Additive glow, then a gentle vignette for that CRT tube feel.
    vec3 col = original + bloom * glowStrength;
    vec2 vUV = uv - 0.5;
    col *= 1.0 - 0.25 * dot(vUV, vUV);

    fragColor = vec4(col, 1.0);
}
