#version 460 core

#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform vec3 uBase;
uniform vec3 uColorA;
uniform vec3 uColorB;
uniform float uStrength;

out vec4 fragColor;

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  vec2 p = uv * vec2(uSize.x / uSize.y, 1.0) * 2.0;
  float t = uTime * 0.12;

  vec2 center = vec2(1.0 + sin(t), 1.0 + cos(t * 1.3));
  float w = sin(p.x * 1.7 + t * 2.0) +
      sin(p.y * 2.3 - t * 1.5) +
      sin((p.x + p.y) * 1.3 + t) +
      sin(length(p - center) * 3.0 - t * 2.0);
  float a = smoothstep(0.0, 1.0, w * 0.125 + 0.5);
  float b = clamp(1.0 - uv.y + 0.3 * sin(p.x * 1.2 + t * 3.0), 0.0, 1.0);

  vec3 color = mix(uBase, uColorA, a * uStrength);
  color = mix(color, uColorB, b * (1.0 - a) * uStrength * 0.8);
  fragColor = vec4(color, 1.0);
}
