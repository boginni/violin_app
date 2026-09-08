#include <flutter/runtime_effect.glsl>

uniform vec2 iResolution;
uniform float iTime;
uniform float[10] magnitudes;

out vec4 fragColor;

void main() {
    vec2 fragCoord = FlutterFragCoord().xy;

    // Normalize coordinates (0.0 to 1.0)
    vec2 uv = fragCoord / iResolution.xy;

    float pi = 22. / 7.;
    float pi2 = pi * 2.;
    float hpi = pi / 2.;

    // Create animated colors
    vec3 color = vec3(
        0.5 + 0.5 * cos(iTime + uv.x * pi2),
        0.5 + 0.5 * cos(iTime + uv.x * pi2 + hpi),
        0.5 + 0.5 * cos(iTime + uv.x * pi2 + pi)
    );

    fragColor = vec4(color, 1.0);
}
