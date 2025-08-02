precision highp float;
uniform float time;
uniform vec2 resolution;

#define PI 3.14159265359
#define TWO_PI 6.28318530718

vec2 cMul(vec2 a, vec2 b) {
  return vec2(a.x * b.x - a.y * b.y, a.x * b.y + a.y * b.x);
}

vec2 cDiv(vec2 a, vec2 b) {
  float denom = dot(b, b);
  return vec2(dot(a, b), a.y * b.x - a.x * b.y) / denom;
}

vec2 cExp(vec2 z) {
  return exp(z.x) * vec2(cos(z.y), sin(z.y));
}

float fbm(vec2 p) {
  float sum = 0.0;
  float amp = 0.5;
  float freq = 1.0;
  for(int i = 0; i < 6; i++) {
    sum += amp * (sin(p.x * freq) + sin(p.y * freq));
    freq *= 2.0;
    amp *= 0.5;
    p = p * 1.1 + vec2(1.3, 1.7);
  }
  return sum;
}

vec3 palette(float t) {
  vec3 a = vec3(0.5, 0.5, 0.5);
  vec3 b = vec3(0.5, 0.5, 0.5);
  vec3 c = vec3(1.0, 1.0, 1.0);
  vec3 d = vec3(0.3, 0.2, 0.2);
  return a + b * cos(TWO_PI * (c * t + d));
}

void main() {
  vec2 uv = (gl_FragCoord.xy - 0.5 * resolution.xy) / min(resolution.x, resolution.y);

  float cycleLength = 4.0;
  float t = time * 0.2;
  float currentTime = mod(t, cycleLength);
  float transitionStart = cycleLength * 0.8;

  float zoom1 = exp2(currentTime);
  float zoom2 = exp2(currentTime - cycleLength);

  float blend = smoothstep(transitionStart, cycleLength, currentTime);

  vec2 z1 = uv * zoom1;
  vec2 z2 = uv * zoom2;
  z1 = fract(z1) * 2.0 - 1.0;
  z2 = fract(z2) * 2.0 - 1.0;
  vec2 z = mix(z1, z2, blend);

  vec3 finalColor = vec3(0.0);
  float intensity = 1.0;

  for(int i = 0; i < 8; i++) {
    float fi = float(i);
    vec2 w = z;
    w = cMul(w, cExp(vec2(0.0, time * 0.1 + fi * PI / 4.0)));

    w = fract(w) * 2.0 - 1.0;
    vec2 grid = w;

    float angle = atan(grid.y, grid.x) * 6.0;
    float radius = length(grid);

    float flower = sin(angle) * 0.5 + 0.5;
    flower *= smoothstep(0.5, 0.4, radius);

    float mandala = sin(angle * 3.0) * 0.5 + 0.5;
    mandala *= smoothstep(0.3, 0.2, radius);

    float pattern = max(flower, mandala);
    pattern += fbm(w * 2.0 + time * 0.1) * 0.2;

    vec3 color = palette(length(w) * 0.1 - time * 0.1 + fi * 0.2);
    color = mix(color, vec3(0.8, 0.2, 0.5), pattern * 0.5);

    float glow = exp(-radius * 4.0);
    color += vec3(0.5, 0.2, 0.8) * glow;

    finalColor += color * pattern * intensity;
    intensity *= 0.7;

    z = cMul(z, vec2(cos(PI/3.0), sin(PI/3.0)));
    z = fract(z) * 2.0 - 1.0;
  }

  finalColor = pow(finalColor * 0.6, vec3(0.9));
  finalColor *= 1.2;

  gl_FragColor = vec4(finalColor, 1.0);
}
