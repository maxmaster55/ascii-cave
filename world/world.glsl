// What stands in each cell, for the passes of the cave. Every pass declares the whole block, whatever it uses.
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix; float qt_Opacity;
  float uT, uSince;      // the cave's clock; seconds since the front was painted
  float uFuel, uLight;   // battery, and how strong light and shadow are, 0 to 1
  float uSleep, uMoving; // 0 or 1
  float uEase;           // the share of the new shadows in the average
  int uFrame, uFlies;
  vec4 uAccent, uTorch;  // uTorch: the pointer's place, height and reach
};
layout(binding = 1) uniform sampler2D rock;   // from bake.js
layout(binding = 2) uniform sampler2D front;  // from Scene.qml: what the desktop puts in front of the rock

const int AIR = 0, ROCK = 1, EDGE = 2, LAKE = 3, GEM = 4, LOG = 5, YOU = 6, PANEL = 7, FRAME = 8, GLOW = 9, STONE = 10, WAVE = 11, STAR = 12;

ivec2 here() { return ivec2(floor(qt_TexCoord0 * GRID)); }

float two(vec3 t) { return (floor(t.r * 255. + .5) * 256. + floor(t.g * 255. + .5)) / 65535.; }
float light(vec3 t) { return two(t) * 4.; }
float height(vec3 t) { return two(t) * 64. - 16.; }
int whole(float v) { return int(v * 255. + .5); }
vec3 block(sampler2D s, ivec2 c, int n) { return texelFetch(s, ivec2(c.x, c.y + n * 54), 0).rgb; }

struct Cell {
  int kind, code;
  vec3 a;        // rock: answer to the fire, crystal light, own faint colour.  frame and stone: the side it faces, share of the way down
                 // glow, wave, star: column, rows below it, rows in all
  float high, extra, teal;
  vec3 ink;
  float age;     // seconds since this letter is there
};
Cell cellAt(ivec2 c) {
  vec3 f = block(front, c, 0); int kind = whole(f.r);
  if (kind > 0) {
    vec3 a = floor(block(front, c, 2) * 255. + .5);
    if (kind <= FRAME || kind == STONE) a = vec3(a.xy - 1., a.z / 255.);
    return Cell(kind, whole(f.g), a, 0., 0., 0., block(front, c, 1), uSince + f.b * 2.55);
  }
  vec3 r0 = block(rock, c, 0), r1 = block(rock, c, 1);
  return Cell(whole(r0.b), whole(r1.b), vec3(light(r0), light(r1), light(block(rock, c, 2))), height(block(rock, c, 4)), height(block(rock, c, 5)), light(block(rock, c, 3)), vec3(0.), 99.);
}

float reach() { return mix(9., 62., pow(uFuel, .85)); }   // how far the fire's light goes
float power() {                                           // how strong it is, with its flicker
  float flick = .07 * sin(uT * 8.3) * sin(uT * 3.1) + .05 * sin(uT * 13.7 + 1.);
  return mix(.35, 1.15, uFuel) * (1. + flick * uLight * 1.6);
}
// Four fireflies and the pointer: place, height, reach.
vec4 lamp(int i) {
  if (i == 4) return uTorch;
  if (i >= uFlies) return vec4(0., 0., 0., .001);
  const vec2 HOME[4] = vec2[4](vec2(96., 52.), vec2(148., 44.), vec2(78., 66.), vec2(118., 34.));
  float f = float(i);
  return vec4(HOME[i] + vec2(sin(uT * .37 + f * 2.1) * 20. + sin(uT * 1.3 + f) * 2., sin(uT * .61 + f * 1.7) * 11.), 4., 7.);
}
