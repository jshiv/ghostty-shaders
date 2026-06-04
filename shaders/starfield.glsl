// "Starfield" — parallax point stars across three depth layers.
// Stars drift slowly and twinkle; added into the terminal's dark
// background so text stays readable. No nebula, just stars moving by.

float hash21(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

// One layer of stars on a scrolling grid. `density` shrinks the star size,
// `speed` and `bright` scale drift and luminance for parallax depth.
vec3 starLayer(vec2 uv, float speed, float bright, float twinkleSeed) {
    uv += vec2(iTime * speed, iTime * speed * 0.25); // diagonal drift
    vec2 cell = floor(uv);
    vec2 f = fract(uv) - 0.5;

    float rnd = hash21(cell);
    // only some cells contain a star
    float present = step(0.78, rnd);

    // random position jitter within the cell
    vec2 offset = (vec2(hash21(cell + 1.3), hash21(cell + 7.1)) - 0.5) * 0.7;
    float d = length(f - offset);

    // point star with soft glow
    float star = present * smoothstep(0.03, 0.0, d);
    star += present * 0.25 * smoothstep(0.25, 0.0, d);

    // twinkle
    float tw = 0.6 + 0.4 * sin(iTime * 3.0 + rnd * 100.0 + twinkleSeed);

    // subtle color variation (white -> warm -> cool)
    vec3 tint = mix(vec3(1.0), vec3(0.8, 0.85, 1.0), hash21(cell + 3.7));
    tint = mix(tint, vec3(1.0, 0.9, 0.8), step(0.5, hash21(cell + 9.2)) * 0.5);

    return star * bright * tw * tint;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;

    vec3 stars = vec3(0.0);
    stars += starLayer(uv * 6.0,  0.02, 0.45, 0.0);   // far, slow, dim
    stars += starLayer(uv * 11.0, 0.05, 0.75, 13.0);  // mid
    stars += starLayer(uv * 18.0, 0.09, 1.0,  29.0);  // near, fast, bright

    // --- blend into terminal background ---
    vec2 terminalUV = fragCoord / iResolution.xy;
    vec4 terminalColor = texture(iChannel0, terminalUV);
    float terminalBrightness = dot(terminalColor.rgb, vec3(0.2126, 0.7152, 0.0722));
    float bgMask = 1.0 - smoothstep(0.08, 0.35, terminalBrightness);

    const float blendStrength = 0.9;
    fragColor = vec4(terminalColor.rgb + stars * blendStrength * bgMask, 1.0);
}
