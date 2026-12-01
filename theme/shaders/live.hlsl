// ============================================================================
// Kiseki Terminal — Asuka Langley Live Prism-Ember Shader (Windows Terminal)
//
// Sweeping diagonal crimson-amber prism shards, sapphire eye-glint & highlight
// breathing, and drifting warm-gold / cerulean light motes — code text stays
// razor sharp via Porter-Duff Source-Over compositing.
// ============================================================================

Texture2D shaderTexture : register(t0);
Texture2D imageTexture : register(t1);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
    float Time;
    float Scale;
    float2 Resolution;
    float4 Background;
};

float kiseki_hash21(float2 p) {
    p = frac(p * float2(127.1, 311.7));
    p += dot(p, p + 34.5);
    return frac(p.x * p.y);
}

float3 kiseki_sample_wall(float2 sampleUV, float2 imgSize, float texelPerPx) {
    float3 result;
#if KISEKI_QUALITY_LEVEL >= 2
    if (texelPerPx > 1.35) {
        float2 stepUV = texelPerPx / max(imgSize, float2(1.0, 1.0));
        float3 c0 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(-0.125, -0.375) * stepUV)).rgb;
        float3 c1 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(0.375, -0.125) * stepUV)).rgb;
        float3 c2 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(-0.375, 0.125) * stepUV)).rgb;
        float3 c3 = imageTexture.Sample(samplerState, saturate(sampleUV + float2(0.125, 0.375) * stepUV)).rgb;
        result = 0.25 * (c0 + c1 + c2 + c3);
    } else {
        result = imageTexture.Sample(samplerState, saturate(sampleUV)).rgb;
    }
#else
    result = imageTexture.Sample(samplerState, saturate(sampleUV)).rgb;
#endif
    return result;
}

float2 kiseki_shard_layer(float2 dipUV, float gridScale, float speed, float seed, float shardSize) {
    float2 p = float2(dipUV.x * 0.92 - dipUV.y * 0.38, dipUV.x * 0.38 + dipUV.y * 0.92) * gridScale;
    p.x -= Time * speed * 0.62;
    p.y += Time * speed * 0.28;

    float2 id = floor(p);
    float2 f = frac(p) - 0.5;
    float h = kiseki_hash21(id + seed);
    if (h < 0.66) {
        return float2(0.0, 0.0);
    }

    float h2 = kiseki_hash21(id * 1.91 + seed * 13.7);
    float phase = h * 18.0 + Time * (1.1 + h2 * 1.2);
    float2 offset = float2(sin(phase * 0.65) * 0.18, cos(phase * 0.80) * 0.16);
    float2 q = f - offset;

    float ang = (h2 - 0.5) * 0.9 + sin(phase * 0.5) * 0.25;
    float ca = cos(ang);
    float sa = sin(ang);
    float2 rq = float2(q.x * ca - q.y * sa, q.x * sa + q.y * ca);

    float s = shardSize * (0.65 + 0.65 * h2);
    float diamond = abs(rq.x) * 0.72 + abs(rq.y) * 2.35;
    float core = 1.0 - smoothstep(0.0, max(s, 0.006), diamond);
    float halo = (1.0 - smoothstep(0.0, max(s * 2.6, 0.015), length(rq))) * 0.28;
    float twinkle = 0.55 + 0.45 * sin(phase * 1.55);

    return float2((core + halo) * twinkle, h2);
}

float4 main(float4 pos : SV_POSITION, float2 tex : TEXCOORD) : SV_TARGET {
    float texW, texH;
    shaderTexture.GetDimensions(texW, texH);
    float2 texSize = max(float2(texW, texH), float2(1.0, 1.0));
    float2 uv = saturate(pos.xy / texSize);
    float4 term = shaderTexture.Load(int3(pos.xy, 0));

    float imgW, imgH;
    imageTexture.GetDimensions(imgW, imgH);
    float2 imgSize = max(float2(imgW, imgH), float2(1.0, 1.0));
    float coverage, texelPerPx;
    float2 imgUV = kiseki_wallpaper_uv(uv, texSize, imgSize, coverage, texelPerPx);

    float narrow = kiseki_narrow_factor(texSize);
    float bgOpacity = KISEKI_BG_OPACITY * lerp(0.28, 1.0, narrow) * coverage;

    float3 wall = kiseki_sample_wall(imgUV, imgSize, texelPerPx);
    float3 animBg = lerp(KISEKI_BASE_BG, wall, bgOpacity);

    float zoneFade = lerp(
        0.24,
        1.0,
        smoothstep(KISEKI_SAFE_ZONE_END_X - 0.14, KISEKI_SAFE_ZONE_END_X + 0.16, uv.x)
    );

    float refUnit = max(clamp(min(texSize.x, texSize.y), 720.0, 1350.0), 1.0);
    float2 dipUV = pos.xy / refUnit;
    float2 dipSize = texSize / refUnit;

    float speed = KISEKI_PARAM_SHARD_SPEED;
    float sOp = KISEKI_PARAM_SHARD_OPACITY;
    float3 sapphire = float3(0.298, 0.788, 1.0);

    // --- 1. Gentle highlight & sapphire gaze breathing on the artwork half --
    float luma = dot(animBg, float3(0.299, 0.587, 0.114));
    float artZone = smoothstep(0.52, 0.70, uv.x) * narrow * coverage;
    float highMask = smoothstep(0.36, 0.82, luma) * artZone;
    float pulse = 0.5 + 0.5 * sin(Time * KISEKI_PARAM_GAZE_PULSE_HZ + uv.x * 2.8 - uv.y * 1.6);
    animBg += animBg * highMask * (0.11 * pulse);

    float eyeDist = length((uv - float2(0.683, 0.480)) * float2(1.55, 1.0));
    float eyeHalo = exp(-eyeDist * 14.0) * narrow;
    float eyePulse = 0.55 + 0.45 * sin(Time * (KISEKI_PARAM_GAZE_PULSE_HZ * 1.25) + 0.8);
    animBg += sapphire * eyeHalo * (0.045 * eyePulse);

    // --- 2. Far drifting crimson & amber prism shards -----------------------
    float2 farS = kiseki_shard_layer(dipUV, 6.4, 0.28 * speed, 3.1, 0.042);
    float3 farCol = lerp(KISEKI_ACCENT_PRIMARY, KISEKI_ACCENT_SECONDARY, farS.y);
    animBg += farCol * farS.x * (sOp * 0.72) * zoneFade;

#if KISEKI_QUALITY_LEVEL >= 2
    // --- 3. Near larger golden-amber & sapphire prism shards ----------------
    float2 nearS = kiseki_shard_layer(dipUV, 3.8, 0.46 * speed, 14.9, 0.062);
    float3 nearWarm = lerp(KISEKI_ACCENT_SECONDARY, float3(1.0, 0.93, 0.82), 0.32);
    float3 nearCol = lerp(nearWarm, sapphire, step(0.68, nearS.y) * 0.75);
    animBg += nearCol * nearS.x * (sOp * 1.02) * zoneFade * narrow;

    // --- 4. Floating warm amber, crimson & sapphire bokeh orbs --------------
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        float2 center = float2(
            0.40 + 0.54 * frac(sin(fi * 17.31 + 2.3) * 43758.5453),
            0.16 + 0.70 * frac(sin(fi * 67.19 + 4.1) * 43758.5453)
        );
        float2 drift = float2(
            sin(Time * (0.26 + fi * 0.05) + fi * 2.1) * 0.055,
            cos(Time * (0.22 + fi * 0.04) + fi * 1.7) * 0.045
        );
        float2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float orbPulse = pow(0.5 + 0.5 * sin(Time * (1.05 + fi * 0.24) + fi * 3.9), 2.2);
        float orb = exp(-d * 118.0) * 0.46 + exp(-d * 28.0) * 0.12;
        float3 orbCol = (i == 0 || i == 3)
            ? sapphire
            : ((i == 1) ? KISEKI_ACCENT_PRIMARY : KISEKI_ACCENT_SECONDARY);
        animBg += orbCol * orb * orbPulse * zoneFade * narrow;
    }
#else
    for (int i = 0; i < 2; i++) {
        float fi = float(i);
        float2 center = float2(
            0.54 + 0.36 * frac(sin(fi * 17.31 + 2.3) * 43758.5453),
            0.22 + 0.56 * frac(sin(fi * 67.19 + 4.1) * 43758.5453)
        );
        float2 drift = float2(
            sin(Time * (0.26 + fi * 0.05) + fi * 2.1) * 0.045,
            cos(Time * (0.22 + fi * 0.04) + fi * 1.7) * 0.040
        );
        float2 mp = (center + drift) * dipSize;
        float d = length(dipUV - mp);
        float orbPulse = pow(0.5 + 0.5 * sin(Time * (1.05 + fi * 0.24) + fi * 3.9), 2.2);
        float orb = exp(-d * 118.0) * 0.40 + exp(-d * 28.0) * 0.10;
        float3 orbCol = (i == 0) ? sapphire : KISEKI_ACCENT_SECONDARY;
        animBg += orbCol * orb * orbPulse * zoneFade * narrow;
    }
#endif

#if KISEKI_QUALITY_LEVEL >= 3
    // --- 5. Ultra fine iridescent starlight prism dust ----------------------
    float2 dustS = kiseki_shard_layer(dipUV, 10.2, 0.19 * speed, 29.7, 0.028);
    float3 dustCol = lerp(sapphire, float3(1.0, 0.72, 0.88), dustS.y);
    animBg += dustCol * dustS.x * (sOp * 0.65) * zoneFade * narrow;
#endif

    // --- 6. Exact Porter-Duff Source-Over compositing -----------------------
    float4 bgPremul = float4(saturate(animBg) * KISEKI_WINDOW_ALPHA, KISEKI_WINDOW_ALPHA);
    float4 outColor;
    outColor.rgb = term.rgb + bgPremul.rgb * (1.0 - term.a);
    outColor.a = term.a + bgPremul.a * (1.0 - term.a);
    return saturate(outColor);
}
