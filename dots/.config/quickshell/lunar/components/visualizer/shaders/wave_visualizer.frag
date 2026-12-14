#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uColor;
    vec4 uSecondaryColor;
    // x = mode (0=catmull, 1=smooth, 2=aurora, 3=mirror_wave, 4=circular, 5=radial_spokes, 6=mesh)
    // y = barCount (12..48), z = timeSeconds, w = opacityScale (0..1)
    vec4 uParams;
    // x = widthPx, y = heightPx, z = innerRadiusNorm (for circular/radial), w = reserved
    vec4 uGeom;
    vec4 b0;
    vec4 b1;
    vec4 b2;
    vec4 b3;
    vec4 b4;
    vec4 b5;
    vec4 b6;
    vec4 b7;
    vec4 b8;
    vec4 b9;
    vec4 b10;
    vec4 b11;
};

int clampInt(int v, int lo, int hi) {
    if (v < lo) return lo;
    if (v > hi) return hi;
    return v;
}

float getBand(int idx) {
    int count = int(floor(uParams.y + 0.5));
    if (count < 2) count = 2;
    int i = clampInt(idx, 0, count - 1);
    int vIdx = i / 4;
    int comp = i - vIdx * 4;
    vec4 v = vec4(0.0);
    if (vIdx == 0) v = b0;
    else if (vIdx == 1) v = b1;
    else if (vIdx == 2) v = b2;
    else if (vIdx == 3) v = b3;
    else if (vIdx == 4) v = b4;
    else if (vIdx == 5) v = b5;
    else if (vIdx == 6) v = b6;
    else if (vIdx == 7) v = b7;
    else if (vIdx == 8) v = b8;
    else if (vIdx == 9) v = b9;
    else if (vIdx == 10) v = b10;
    else v = b11;

    if (comp == 0) return v.x;
    if (comp == 1) return v.y;
    if (comp == 2) return v.z;
    return v.w;
}

float catmullSample(float u, bool wrapLoop) {
    int count = int(floor(uParams.y + 0.5));
    if (count < 2) count = 2;
    float fIdx = u * float(wrapLoop ? count : (count - 1));
    int i1 = int(floor(fIdx));
    float t = fIdx - float(i1);

    int i0 = i1 - 1;
    int i2 = i1 + 1;
    int i3 = i1 + 2;

    if (wrapLoop) {
        if (i0 < 0) i0 += count;
        if (i0 >= count) i0 -= count;
        if (i1 < 0) i1 += count;
        if (i1 >= count) i1 -= count;
        if (i2 >= count) i2 -= count;
        if (i3 >= count) i3 -= count;
        if (i3 >= count) i3 -= count;
    } else {
        i0 = clampInt(i0, 0, count - 1);
        i1 = clampInt(i1, 0, count - 1);
        i2 = clampInt(i2, 0, count - 1);
        i3 = clampInt(i3, 0, count - 1);
    }

    float p0 = getBand(i0);
    float p1 = getBand(i1);
    float p2 = getBand(i2);
    float p3 = getBand(i3);

    float t2 = t * t;
    float t3 = t2 * t;
    float val = 0.5 * (
        (2.0 * p1) +
        (-p0 + p2) * t +
        (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 +
        (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
    );
    return clamp(val, 0.0, 1.05);
}

float smoothSample(float u) {
    int count = int(floor(uParams.y + 0.5));
    if (count < 2) count = 2;
    float fIdx = clamp(u, 0.0, 1.0) * float(count - 1);
    int i0 = clampInt(int(floor(fIdx)), 0, count - 1);
    int i1 = clampInt(i0 + 1, 0, count - 1);
    float t = smoothstep(0.0, 1.0, fIdx - float(i0));
    return mix(getBand(i0), getBand(i1), t);
}

void main() {
    vec2 uv = qt_TexCoord0;
    float pxHeight = max(1.0, uGeom.y);
    float pxWidth = max(1.0, uGeom.x);
    float aaY = 1.5 / pxHeight;
    int mode = int(floor(uParams.x + 0.5));

    vec4 outPremul = vec4(0.0);

    if (mode == 0 || mode == 1) {
        float amp = (mode == 0) ? catmullSample(uv.x, false) : smoothSample(uv.x);
        amp *= 0.92;
        float h = 1.0 - uv.y;
        float fillMask = 1.0 - smoothstep(amp - aaY, amp + aaY, h);
        float crestDist = abs(h - amp);
        float ridge = 1.0 - smoothstep(0.0, aaY * 2.2, crestDist);

        float gradAlpha = mix(0.28, 0.94, clamp(h / max(0.06, amp), 0.0, 1.0));
        vec3 col = mix(uColor.rgb, uSecondaryColor.rgb, clamp(uv.x * 0.45 + h * 0.35, 0.0, 1.0));
        float a = clamp((fillMask * gradAlpha + ridge * 0.52) * uParams.w, 0.0, 1.0);
        outPremul = vec4(col * a, a);
    } else if (mode == 2) {
        float h = 1.0 - uv.y;
        float shiftUv = clamp(uv.x * 0.88 + 0.06 + 0.018 * sin(uParams.z * 0.8 + uv.x * 6.2831), 0.0, 1.0);
        float amp1 = catmullSample(uv.x, false) * 0.86;
        float amp2 = catmullSample(shiftUv, false) * 0.68 + 0.06 * (0.5 + 0.5 * sin(uv.x * 9.0 - uParams.z * 1.4));

        float m1 = 1.0 - smoothstep(amp1 - aaY, amp1 + aaY, h);
        float m2 = 1.0 - smoothstep(amp2 - aaY, amp2 + aaY, h);
        float ridge1 = exp(-pow(abs(h - amp1) * pxHeight * 0.24, 2.0));
        float ridge2 = exp(-pow(abs(h - amp2) * pxHeight * 0.28, 2.0));

        vec3 c1 = uColor.rgb * (m1 * mix(0.22, 0.72, clamp(h / max(0.05, amp1), 0.0, 1.0)) + ridge1 * 0.55);
        vec3 c2 = uSecondaryColor.rgb * (m2 * 0.45 + ridge2 * 0.42);
        float a = clamp((max(m1 * 0.78, m2 * 0.55) + max(ridge1, ridge2) * 0.45) * uParams.w, 0.0, 1.0);
        vec3 combined = clamp(c1 + c2 * 0.75, 0.0, 1.0);
        outPremul = vec4(combined * uParams.w, a);
    } else if (mode == 3) {
        float amp = catmullSample(uv.x, false) * 0.82 + 0.04;
        float distMid = abs(uv.y - 0.5) * 2.0;
        float mask = 1.0 - smoothstep(amp - aaY * 2.0, amp + aaY * 2.0, distMid);
        float coreGlow = 1.0 - smoothstep(0.0, amp + 0.02, distMid);
        float ridge = 1.0 - smoothstep(0.0, aaY * 2.8, abs(distMid - amp));

        vec3 col = mix(uSecondaryColor.rgb, uColor.rgb, clamp(distMid / max(0.08, amp), 0.0, 1.0));
        float a = clamp((mask * mix(0.95, 0.35, 1.0 - coreGlow) + ridge * 0.42) * uParams.w, 0.0, 1.0);
        outPremul = vec4(col * a, a);
    } else if (mode == 4) {
        vec2 aspect = vec2(pxWidth, pxHeight) / min(pxWidth, pxHeight);
        vec2 p = (uv - 0.5) * 2.0 * aspect;
        float r = length(p);
        float ang = atan(p.y, p.x) + uParams.z * 0.28;
        float normAng = fract(ang / 6.28318530718);
        float amp = catmullSample(normAng, true);

        float baseR = clamp(uGeom.z, 0.15, 0.85);
        float outerR = mix(baseR, 0.96, pow(amp, 0.82));
        float pxScale = 2.5 / min(pxWidth, pxHeight);

        float outerMask = 1.0 - smoothstep(outerR - pxScale, outerR + pxScale, r);
        float innerMask = smoothstep(baseR - pxScale, baseR + pxScale, r);
        float bandMask = outerMask * mix(1.0, innerMask, step(0.18, uGeom.z));
        float glow = exp(-pow(max(0.0, r - outerR) * 14.0, 2.0)) * amp * 0.45;

        vec3 col = mix(uColor.rgb, uSecondaryColor.rgb, clamp((r - baseR) / max(0.08, 1.0 - baseR), 0.0, 1.0));
        float a = clamp((bandMask * (0.62 + amp * 0.38) + glow) * uParams.w, 0.0, 1.0);
        outPremul = vec4(col * a, a);
    } else if (mode == 5) {
        vec2 aspect = vec2(pxWidth, pxHeight) / min(pxWidth, pxHeight);
        vec2 p = (uv - 0.5) * 2.0 * aspect;
        float r = length(p);
        float ang = atan(p.y, p.x) + uParams.z * 0.16;
        float normAng = fract(ang / 6.28318530718);

        int count = int(floor(uParams.y + 0.5));
        if (count < 12) count = 12;
        float sector = normAng * float(count);
        float fIdx = floor(sector);
        float localAng = fract(sector) - 0.5;
        float amp = getBand(int(fIdx));

        float baseR = clamp(uGeom.z, 0.24, 0.78);
        float tipR = mix(baseR + 0.03, 0.95, amp);
        float pxScale = 2.5 / min(pxWidth, pxHeight);

        float arcHalfWidth = 0.24;
        float radialOk = smoothstep(baseR - pxScale, baseR + pxScale, r) * (1.0 - smoothstep(tipR - pxScale, tipR + pxScale, r));
        float angOk = 1.0 - smoothstep(arcHalfWidth - 0.06, arcHalfWidth + 0.06, abs(localAng));
        float spoke = radialOk * angOk;

        vec3 col = mix(uColor.rgb, uSecondaryColor.rgb, clamp((r - baseR) / max(0.08, 1.0 - baseR), 0.0, 1.0));
        float a = clamp(spoke * (0.72 + amp * 0.28) * uParams.w, 0.0, 1.0);
        outPremul = vec4(col * a, a);
    } else if (mode == 6) {
        int count = int(floor(uParams.y + 0.5));
        if (count < 8) count = 8;
        int rows = 8;
        float fx = uv.x * float(count);
        float fy = (1.0 - uv.y) * float(rows);
        int bx = clampInt(int(floor(fx)), 0, count - 1);
        int ry = clampInt(int(floor(fy)), 0, rows - 1);
        vec2 cellUv = vec2(fract(fx), fract(fy));

        float amp = getBand(bx);
        float activeRows = ceil(float(rows) * amp);
        float isLit = step(float(ry) + 0.1, activeRows);

        vec2 d = abs(cellUv - 0.5);
        float cellShape = (1.0 - smoothstep(0.32, 0.42, d.x)) * (1.0 - smoothstep(0.28, 0.40, d.y));
        float rowFade = 1.0 - (float(ry) / float(rows)) * 0.78;

        vec3 col = mix(uColor.rgb, uSecondaryColor.rgb, float(ry) / float(rows));
        float a = clamp(cellShape * (isLit * rowFade * 0.92 + (1.0 - isLit) * 0.04) * uParams.w, 0.0, 1.0);
        outPremul = vec4(col * a, a);
    }

    fragColor = outPremul * qt_Opacity;
}
