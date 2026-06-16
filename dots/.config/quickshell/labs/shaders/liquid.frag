#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;

    vec2 itemSize;
    float progress;
    float edgeSoftness;
    float smoothK;
    float neckStrength;
    float pinchStrength; // Kept in uniform to avoid breaking QML properties
    float gravity;

    float volumePreservation;
    float breatheAmplitude;
    float rimStrength;
    float time;

    float separationProgress;
    float surfaceAlpha;
    float reserved0;
    float reserved1;

    vec4 fillColor;
    vec4 anchorRect;
    vec4 bodyRect;
    vec4 radii;
};

const float PI = 3.14159265359;

float saturate(float v) {
    return clamp(v, 0.0, 1.0);
}

float sdRoundedBox(vec2 p, vec4 rect, float radius) {
    vec2 halfSize = max(rect.zw * 0.5, vec2(0.001));
    vec2 center = rect.xy + halfSize;
    float r = min(radius, min(halfSize.x, halfSize.y));
    vec2 q = abs(p - center) - halfSize + vec2(r);
    return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r;
}

float sminCubic(float a, float b, float k) {
    if (k <= 0.001) return min(a, b);
    float h = max(k - abs(a - b), 0.0) / k;
    return min(a, b) - h * h * h * k * (1.0 / 6.0);
}

vec4 scaleRect(vec4 rect, vec2 scale) {
    vec2 center = rect.xy + rect.zw * 0.5;
    vec2 size = max(rect.zw * scale, vec2(0.001));
    return vec4(center - size * 0.5, size);
}

float cheapWave(vec2 p) {
    vec2 n = p * 0.025 + vec2(time * 0.030, -time * 0.023);
    vec2 f = fract(n) - 0.5;
    return (f.x * f.y) * 2.0;
}

float liquidSdf(vec2 p) {
    float phase = saturate(progress);
    float pulse = pow(max(sin(phase * PI), 0.0), 0.72);
    float release = smoothstep(separationProgress - 0.10, separationProgress + 0.04, phase);
    float connect = 1.0 - release;
    float volume = volumePreservation * pulse;

    vec4 aRect = scaleRect(anchorRect, vec2(1.0 + volume * 0.035, 1.0 - volume * 0.080));
    vec4 bRect = scaleRect(bodyRect, vec2(1.0 + volume * 0.045, 1.0 + volume * 0.020));

    float dAnchor = sdRoundedBox(p, aRect, radii.x);
    float dBody = sdRoundedBox(p, bRect, radii.y);

    vec2 ac = aRect.xy + aRect.zw * 0.5;
    vec2 bc = bRect.xy + bRect.zw * 0.5;
    
    vec2 axis = bc - ac;
    float axisLen = max(length(axis), 0.001);
    vec2 dir = axis / axisLen;
    vec2 normal = vec2(-dir.y, dir.x);

    float anchorReach = min(aRect.z, aRect.w) * 0.40;
    float bodyReach = min(bRect.z, bRect.w) * 0.34;
    vec2 aEdge = ac + dir * anchorReach;
    vec2 bEdge = bc - dir * bodyReach;
    vec2 span = bEdge - aEdge;
    float spanLen2 = max(dot(span, span), 0.001);
    float t = saturate(dot(p - aEdge, span) / spanLen2);

    float sag = gravity * pulse * sin(t * PI);
    vec2 spine = mix(aEdge, bEdge, t) + normal * sag;
    
    float lateral = length(p - spine);
    float minSide = min(min(aRect.z, aRect.w), min(bRect.z, bRect.w));
    float neckBase = minSide * (0.18 + 0.30 * neckStrength);
    
    float endBulge = 1.0 + 0.22 * neckStrength * (1.0 - abs(t * 2.0 - 1.0));
    float neckRadius = max(0.0, neckBase * pulse * connect * endBulge); 
    float dNeck = lateral - neckRadius;
    
    float dynamicK = smoothK * (0.20 + 0.80 * pulse) * pow(connect, 2.0);
    
    float d = sminCubic(dAnchor, dBody, dynamicK);
    d = sminCubic(d, dNeck, max(dynamicK * 0.75, 0.001));

    if (breatheAmplitude > 0.001) {
        float breath = breatheAmplitude * (0.20 + 0.80 * phase) * cheapWave(p);
        d += breath * smoothstep(12.0, 0.0, abs(d));
    }

    return d;
}

void main() {
    vec2 p = qt_TexCoord0 * itemSize;
    float d = liquidSdf(p);
    float aa = max(fwidth(d), edgeSoftness);
    float alpha = (1.0 - smoothstep(-aa, aa, d)) * surfaceAlpha;
    float rim = smoothstep(8.0, 0.0, abs(d)) * rimStrength;
    float shade = 1.0 + rim * 0.32 - smoothstep(0.0, 18.0, -d) * 0.055;
    float colorAlpha = fillColor.a;
    vec3 base = colorAlpha > 0.001 ? fillColor.rgb / colorAlpha : fillColor.rgb;
    vec3 rgb = base * shade;

    fragColor = vec4(rgb * alpha * colorAlpha, alpha * colorAlpha) * qt_Opacity;
}