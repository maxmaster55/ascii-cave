// For every pass. Places are in square units: 192 across and 108 down, because a character is twice as tall as wide.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 o;
const vec2 GRID = vec2(192., 54.);
const ivec2 CELL = ivec2(10, 20);   // a character in pixels
vec2 middle(ivec2 c) { return vec2(float(c.x) + .5, float(c.y) * 2. + 1.); }

// The fire's colours from dark rock to white heat: a ramp of its own for ember, mixed from the accent for the others.
vec3 warm(int i, vec3 accent) {
  const float TO[7] = float[7](.87, .73, .52, .25, 0., .45, .85);
  return distance(accent, EMBER[4]) < .01 ? EMBER[i] : mix(accent, i < 4 ? GROUND : WHITE, TO[i]);
}
// Random numbers from 0 to 1, and slow waves of them.
uvec3 pcg(uvec3 v) { v = v * 1664525u + 1013904223u; v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y; v ^= v >> 16u; v.x += v.y * v.z; v.y += v.z * v.x; v.z += v.x * v.y; return v; }
vec3 rnd(ivec3 v) { return vec3(pcg(uvec3(v + 32768)) >> 8u) / 16777216.; }
float wave(vec2 p, int s) {
  vec2 i = floor(p), f = p - i; f = f * f * (3. - 2. * f); ivec2 c = ivec2(i);
  return mix(mix(rnd(ivec3(c, s)).x, rnd(ivec3(c + ivec2(1, 0), s)).x, f.x), mix(rnd(ivec3(c + ivec2(0, 1), s)).x, rnd(ivec3(c + ivec2(1, 1), s)).x, f.x), f.y);
}
// How much of a pixel the letter covers. The alphabet has 16 letters in a row and a blank after each.
float ink(sampler2D letters, int code, ivec2 inCell) {
  int i = code - 32;
  return i > 0 && i < 95 ? texelFetch(letters, ivec2((i & 15) * 2 * CELL.x, (i >> 4) * CELL.y) + inCell, 0).r : 0.;
}
