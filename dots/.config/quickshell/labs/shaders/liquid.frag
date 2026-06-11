#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float threshold;
    float edgeSoftness;
    float colorBoost;
    float neckPull;
};

layout(binding = 1) uniform sampler2D source;

void main() {
    vec4 c = texture(source, qt_TexCoord0);

    // Pull alpha toward center — makes neck stay connected longer
    float pulled = clamp(c.a * colorBoost, 0.0, 1.0);

    // Smooth liquid edge
    float alpha = smoothstep(threshold - edgeSoftness, threshold + edgeSoftness, pulled);

    // Renormalize rgb so colour stays saturated through the neck
    vec3 rgb = c.a > 0.001 ? c.rgb / max(c.a, 0.001) : c.rgb;

    // Slightly boost saturation in low-alpha zones (the neck region)
    float sat = 1.0 + (1.0 - alpha) * neckPull * 0.4;
    float lum = dot(rgb, vec3(0.299, 0.587, 0.114));
    rgb = mix(vec3(lum), rgb, sat);

    fragColor = vec4(rgb * alpha, alpha) * qt_Opacity;
}
