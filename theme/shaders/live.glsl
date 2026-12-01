// ============================================================================
// Kiseki Terminal — Asuka Langley Live Prism-Ember Shader (Ghostty postprocess)
//
// Sweeping diagonal crimson-amber prism shards, sapphire eye-glint & highlight
// breathing, and drifting warm-gold / cerulean light motes — text remains
// razor sharp via `kiseki_bg_mask` and narrow split-pane fade.
// ============================================================================

float kiseki_hash21(vec2 p) {
    p = fract(p * vec2(127.1, 311.7));
    p += dot(p, p + 34.5);
    return fract(p.x * p.y);
}

vec3 kiseki_unpremul(vec4 texel) {
    return texel.rgb / max(texel.a, 0.001);
}

// Diagonal sweeping luminous prism shards drifting gently up-right
// (top-left origin: uv.y = 0 at top -> +time moves shards up-right)
vec2 kiseki_shard_layer(vec2 dipUV, float gridScale, float speed, float seed, float shardSize) {
    // Tilt coordinates along the artwork's hair-sweep wind diagonal
    vec2 p = vec2(dipUV.x * 0.92 - dipUV.y * 0.38, dipUV.x * 0.38 + dipUV.y * 0.92) * gridScale;
    p.x -= iTime * speed * 0.62;
    p.y += iTime * speed * 0.28;

    vec2 id = floor(p);
    vec2 f = fract(p) - 0.5;
    float h = kiseki_hash21(id + seed);
    if (h < 0.66) {
        return vec2(0.0);
    }

    float h2 = kiseki_hash21(id * 1.91 + seed * 13.7);
    float phase = h * 18.0 + iTime * (1.1 + h2 * 1.2);
    vec2 offset = vec2(sin(phase * 0.65) * 0.18, cos(phase * 0.80) * 0.16);
    vec2 q = f - offset;

    float ang = (h2 - 0.5) * 0.9 + sin(phase * 0.5) * 0.25;
    float ca = cos(ang);
    float sa = sin(ang);
    vec2 rq = vec2(q.x * ca - q.y * sa, q.x * sa + q.y * ca);

    // Sharp diamond/prism shard distance (elongated crystal sliver)
    float s = shardSize * (0.65 + 0.65 * h2);
    float diamond = abs(rq.x) * 0.72 + abs(rq.y) * 2.35;
    float core = 1.0 - smoothstep(0.0, max(s, 0.006), diamond);
    float halo = (1.0 - smoothstep(0.0, max(s * 2.6, 0.015), length(rq))) * 0.28;
    float twinkle = 0.55 + 0.45 * sin(phase * 1.55);

    return vec2((core + halo) * twinkle, h2);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 res = max(iResolution.xy, vec2(1.0));
    vec2 uv = fragCoord / res;
    vec4 term = texture(iChannel0, uv);
    vec3 col = kiseki_unpremul(term);

    float bgMask = kiseki_bg_mask(term, uv);
    float narrow = kiseki_narrow_factor(res);

    // Keep left codeSafeZone calm while right art half shimmers vividly
    float zoneFade = mix(
        0.24,
        1.0,
        smoothstep(KISEKI_SAFE_ZONE_END_X - 0.14, KISEKI_SAFE_ZONE_END_X + 0.16, uv.x)
    );

    float refUnit = max(clamp(min(res.x, res.y), 720.0, 1350.0), 1.0);
    vec2 dipUV = fragCoord / refUnit;
    vec2 dipSize = res / refUnit;

    float speed = KISEKI_PARAM_SHARD_SPEED;
    float sOp = KISEKI_PARAM_SHARD_OPACITY;
    vec3 sapphire = vec3(0.298, 0.788, 1.0);

    // --- 1. Gentle highlight & sapphire gaze breathing on the artwork half --
    float luma = dot(col, vec3(0.299, 0.587, 0.114));
    float artZone = smoothstep(0.52, 0.70, uv.x) * bgMask * narrow;
    float highMask = smoothstep(0.36, 0.82, luma) * artZone;
    float pulse = 0.5 + 0.5 * sin(iTime * KISEKI_PARAM_GAZE_PULSE_HZ + uv.x * 2.8 - uv.y * 1.6);
    col += col * highMask * (0.11 * pulse);

    // Subtle sapphire starlight halo aligned with main eye (~0.683, 0.480)
    float eyeDist = length((uv - vec2(0.683, 0.480)) * vec2(1.55, 1.0));
    float eyeHalo = exp(-eyeDist * 14.0) * narrow;
    float eyePulse = 0.55 + 0.45 * sin(iTime * (KISEKI_PARAM_GAZE_PULSE_HZ * 1.25) + 0.8);
    col += sapphire * eyeHalo * (0.045 * eyePulse) * bgMask;

    // --- 2. Far drifting crimson & amber prism shards (Eco / Balanced / Ultra)
    vec2 farS = kiseki_shard_layer(dipUV, 6.4, 0.28 * speed, 3.1, 0.042);
    vec3 farCol = mix(KISEKI_ACCENT_PRIMARY, KISEKI_ACCENT_SECONDARY, farS.y);
    col += farCol * farS.x * (sOp * 0.72) * zoneFade * bgMask;

#if KISEKI_QUALITY_LEVEL >= 2
    // --- 3. Near larger golden-amber & sapphire prism shards ----------------
    vec2 nearS = kiseki_shard_layer(dipUV, 3.8, 0.46 * speed, 14.9, 0.062);
    vec3 nearWarm = mix(KISEKI_ACCENT_SECONDARY, vec3(1.0, 0.93, 0.82), 0.32);
    vec3 nearCol = mix(nearWarm, sapphire, step(0.68, nearS.y) * 0.75);
    col += nearCol * nearS.x * (sOp * 1.02) * zoneFade * bgMask * narrow;

    // --- 4. Floating warm amber, crimson & sapphire bokeh orbs --------------
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        vec2 center = vec2(
            0.40 + 0.54 * fract(sin(fi * 17.31 + 2.3) * 43758.5453),
            0.16 + 0.70 * fract(sin(fi * 67.19 + 4.1) * 43758.5453)
        );
        vec2 drift = vec2(
            sin(iTime * (0.26 + fi * 0.05) + fi * 2.1) * 0.055,
            cos(iTime * (0.22 + fi * 0.04) + fi * 1.7) * 0.045
        );
        vec2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float orbPulse = pow(0.5 + 0.5 * sin(iTime * (1.05 + fi * 0.24) + fi * 3.9), 2.2);
        float orb = exp(-d * 118.0) * 0.46 + exp(-d * 28.0) * 0.12;
        vec3 orbCol = (i == 0 || i == 3)
            ? sapphire
            : ((i == 1) ? KISEKI_ACCENT_PRIMARY : KISEKI_ACCENT_SECONDARY);
        col += orbCol * orb * orbPulse * zoneFade * bgMask * narrow;
    }
#else
    for (int i = 0; i < 2; i++) {
        float fi = float(i);
        vec2 center = vec2(
            0.54 + 0.36 * fract(sin(fi * 17.31 + 2.3) * 43758.5453),
            0.22 + 0.56 * fract(sin(fi * 67.19 + 4.1) * 43758.5453)
        );
        vec2 drift = vec2(
            sin(iTime * (0.26 + fi * 0.05) + fi * 2.1) * 0.045,
            cos(iTime * (0.22 + fi * 0.04) + fi * 1.7) * 0.040
        );
        vec2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float orbPulse = pow(0.5 + 0.5 * sin(iTime * (1.05 + fi * 0.24) + fi * 3.9), 2.2);
        float orb = exp(-d * 118.0) * 0.40 + exp(-d * 28.0) * 0.10;
        vec3 orbCol = (i == 0) ? sapphire : KISEKI_ACCENT_SECONDARY;
        col += orbCol * orb * orbPulse * zoneFade * bgMask * narrow;
    }
#endif

#if KISEKI_QUALITY_LEVEL >= 3
    // --- 5. Ultra fine iridescent starlight prism dust ----------------------
    vec2 dustS = kiseki_shard_layer(dipUV, 10.2, 0.19 * speed, 29.7, 0.028);
    vec3 dustCol = mix(sapphire, vec3(1.0, 0.72, 0.88), dustS.y);
    col += dustCol * dustS.x * (sOp * 0.65) * zoneFade * bgMask * narrow;
#endif

    vec3 outRgb = clamp(col, 0.0, 1.0);
    fragColor = vec4(outRgb * term.a, term.a);
}
