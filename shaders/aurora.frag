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
  float x = uv.x * 6.2831853;
  float t = uTime * 0.12;

  float ridgeBlue = 0.20 + 0.07 * sin(x * 0.72 + t) +
      0.025 * sin(x * 1.8 - t * 1.3);
  float ridgeRed = 0.41 + 0.06 * sin(x * 0.62 - t * 0.7) +
      0.025 * cos(x * 1.5 + t);
  float ridgeYellow = 0.63 + 0.06 * sin(x * 0.68 + t * 0.8) +
      0.02 * sin(x * 1.7 - t);
  float ridgeGreen = 0.82 + 0.05 * cos(x * 0.58 - t * 0.9) +
      0.02 * sin(x * 1.6 + t * 0.7);

  float offsetBlue = uv.y - ridgeBlue;
  float offsetRed = uv.y - ridgeRed;
  float offsetYellow = uv.y - ridgeYellow;
  float offsetGreen = uv.y - ridgeGreen;
  float coreBlue = exp(-offsetBlue * offsetBlue * 115.0);
  float hazeBlue = exp(-offsetBlue * offsetBlue * 18.0);
  float coreRed = exp(-offsetRed * offsetRed * 110.0);
  float hazeRed = exp(-offsetRed * offsetRed * 17.0);
  float coreYellow = exp(-offsetYellow * offsetYellow * 105.0);
  float hazeYellow = exp(-offsetYellow * offsetYellow * 16.0);
  float coreGreen = exp(-offsetGreen * offsetGreen * 100.0);
  float hazeGreen = exp(-offsetGreen * offsetGreen * 15.0);

  float pulse = 0.92 + 0.08 * sin(x * 0.55 + t * 1.3);
  float gain = clamp(uStrength * 2.7, 0.0, 1.0);
  float blendBlue = clamp(
    (coreBlue * 0.50 + hazeBlue * 0.16) * pulse * gain,
    0.0,
    1.0
  );
  float blendRed = clamp(
    (coreRed * 0.48 + hazeRed * 0.15) * pulse * gain,
    0.0,
    1.0
  );
  float blendYellow = clamp(
    (coreYellow * 0.46 + hazeYellow * 0.14) * pulse * gain,
    0.0,
    1.0
  );
  float blendGreen = clamp(
    (coreGreen * 0.44 + hazeGreen * 0.13) * pulse * gain,
    0.0,
    1.0
  );

  vec3 googleBlue = vec3(0.2588, 0.5216, 0.9569);
  vec3 googleRed = vec3(0.9176, 0.2627, 0.2078);
  vec3 googleYellow = vec3(0.9843, 0.7373, 0.0196);
  vec3 googleGreen = vec3(0.2039, 0.6588, 0.3255);

  vec3 color = mix(uBase, uColorA, uStrength * 0.08);
  color = mix(color, uColorB, uStrength * 0.06);
  color = mix(color, googleBlue, blendBlue);
  color = mix(color, googleRed, blendRed);
  color = mix(color, googleYellow, blendYellow);
  color = mix(color, googleGreen, blendGreen);
  fragColor = vec4(color, 1.0);
}
