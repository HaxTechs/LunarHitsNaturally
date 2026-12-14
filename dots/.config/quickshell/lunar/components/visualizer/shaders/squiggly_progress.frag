#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 uColor;
    vec4 uSecondaryColor;
    vec4 uTrackColor;
    // x = progress (0..1), y = widthPx, z = heightPx, w = phaseRad
    vec4 uParams;
    // x = waveAmpPx (0..4), y = thicknessPx (3.5..6), z = wavelengthPx (22..32), w = thumbGapPx
    vec4 uWave;
};

void main() {
    float w = max(1.0, uParams.y);
    float h = max(1.0, uParams.z);
    float px = qt_TexCoord0.x * w;
    float py = qt_TexCoord0.y * h;
    float midY = h * 0.5;

    float progPx = clamp(uParams.x, 0.0, 1.0) * w;
    float halfThick = uWave.y * 0.5;
    float gap = uWave.w;
    float aa = 1.15;

    vec4 outPremul = vec4(0.0);

    // Played segment (to the left of thumb gap)
    float playedEnd = max(0.0, progPx - gap);
    if (progPx > 1.5 && px <= playedEnd + aa) {
        float waveEnv = smoothstep(0.0, 12.0, px) * smoothstep(playedEnd + 2.0, max(0.0, playedEnd - 10.0), px);
        float amp = uWave.x * waveEnv;
        float k = 6.28318530718 / max(8.0, uWave.z);
        float centerY = midY + amp * sin(px * k - uParams.w);

        float distY = abs(py - centerY);
        float endCapLeft = smoothstep(-aa, aa, px - halfThick);
        // Rounded end before thumb
        float dLine = distY - halfThick;
        if (px < halfThick) {
            dLine = length(vec2(px - halfThick, py - centerY)) - halfThick;
        } else if (px > playedEnd - halfThick) {
            dLine = length(vec2(px - (playedEnd - halfThick), py - centerY)) - halfThick;
        }

        float alpha = (1.0 - smoothstep(-aa * 0.5, aa, dLine)) * clamp(endCapLeft + 1.0, 0.0, 1.0);
        vec3 col = mix(uColor.rgb, uSecondaryColor.rgb, clamp(px / max(1.0, progPx), 0.0, 1.0));
        float a = clamp(alpha * uColor.a, 0.0, 1.0);
        outPremul = vec4(col * a, a);
    }

    // Unplayed trailing track (to the right of thumb gap)
    float trackStart = min(w, progPx + gap);
    if (progPx <= 1.5) {
        trackStart = 0.0;
    }
    if (px >= trackStart - aa && trackStart < w - 1.5) {
        float tHalf = max(1.5, halfThick * 0.85);
        float dTrack = abs(py - midY) - tHalf;
        if (px < trackStart + tHalf) {
            dTrack = length(vec2(px - (trackStart + tHalf), py - midY)) - tHalf;
        } else if (px > w - tHalf) {
            dTrack = length(vec2(px - (w - tHalf), py - midY)) - tHalf;
        }
        float alpha = 1.0 - smoothstep(-aa * 0.5, aa, dTrack);
        float a = clamp(alpha * uTrackColor.a, 0.0, 1.0);
        // Composite over empty or edge anti-aliased zone cleanly
        vec4 trackPremul = vec4(uTrackColor.rgb * a, a);
        outPremul = outPremul + trackPremul * (1.0 - outPremul.a);
    }

    fragColor = outPremul * qt_Opacity;
}
