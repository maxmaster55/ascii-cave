// The letter and colour of each cell: more light means a heavier letter and a warmer colour. Flame, sparks, smoke and
// water are letters too. Result: colour, and the letter's code in alpha.
layout(binding = 3) uniform sampler2D shadows;

const int ROCKS[11] = int[11](32, 46, 44, 58, 59, 61, 43, 42, 120, 37, 35), WALLS[7] = int[7](32, 46, 46, 39, 58, 33, 124);
const int F1[4] = int[4](35, 37, 38, 64), F2[4] = int[4](42, 37, 36, 38), F3[4] = int[4](39, 94, 44, 96);
const int SPARKS[6] = int[6](42, 43, 39, 39, 46, 46), SMOKE[5] = int[5](126, 34, 39, 45, 46);

vec3 hot(int i) { return warm(i, uAccent.rgb); }
vec3 ember(float x) { x = clamp(x, 0., 6.); int i = int(x); return mix(hot(i), hot(min(i + 1, 6)), x - float(i)); }
// Warm near the fire, teal near the crystals, slate everywhere else.
vec3 tone(float w, float t, float a) {
  vec3 c = a < .2 ? mix(COOL[0], COOL[1], smoothstep(.10, .2, a)) : mix(COOL[1], COOL[2], smoothstep(.2, .32, a));
  vec3 f = mix(c, ember(min(5., 1.3 * log2(max(w, .02) / .055))), smoothstep(.040, .062, w));
  vec3 g = mix(c, t < .26 ? mix(TEAL[0], TEAL[1], smoothstep(.1, .26, t)) : mix(TEAL[1], TEAL[2], smoothstep(.26, .48, t)), smoothstep(.08, .11, t));
  return mix(f, g, smoothstep(-.012, .012, t - w));
}

// Three tongues that sway; returns heat and the side of the tongue.
vec2 flame(vec2 p) {
  float tall = 3.2 + 14.8 * uFuel, wide = 1.3 + 4.4 * uFuel, v = 0., side = 0.;
  vec3 at = vec3(0., -.55, .5), size = vec3(1., .62, .7), ph = vec3(0., 2.1, 4.2);
  for (int i = 0; i < 3; i++) {
    float up = p.y / (tall * size[i] * (1. + .11 * sin(uT * 2.7 + ph[i]) + .06 * sin(uT * 6.7 + ph[i] * 2.)));
    if (up >= 1. || up < 0.) continue;
    float dx = p.x - at[i] * wide - sin(uT * 2. + ph[i] + up * 3.2) * up * (.5 + 1.1 * uFuel) - (wave(vec2(up * 4. - uT * 3., ph[i]), 5) - .5) * 2.4 * up;
    float n = 1. - abs(dx) / (wide * (i == 0 ? .8 : .5) * pow(1. - up, .62) * (1. + .35 * sin(up * 3.1)) + .35);
    if (n > 0. && n * (1.15 - up * .7) > v) { v = n * (1.15 - up * .7); side = dx; }
  }
  return vec2(v, side);
}

// Letters that fly: 0-25 sparks, 26-69 smoke, 70-72 drops from the ceiling, 73-76 fireflies, 77-79 the sleeper's z.
// Returns the code of number i (0: not there now), its place and its colour.
int flying(int i, out vec2 p, out vec3 col) {
  vec3 r = rnd(ivec3(i, 1, 1)); float wind = sin(uT * .31) * .6 + .5; p = vec2(-1.); col = vec3(0.);
  if (i < 26) {
    if (rnd(ivec3(i, 2, 2)).z >= uFuel) return 0;
    float t = uT * mix(.09, .19, r.x) + r.y, a = fract(t); vec3 k = rnd(ivec3(i, int(t), 4)); col = ember(5. - a * 4.6);
    p = vec2(FIRE.x + (k.x - .5) * 7. * uFuel + sin(a * 9. + k.y * 20.) * (1. + 6. * a) + a * a * 20. * (wind - .55), FIRE.y - 2. - 8. * uFuel - (1. - pow(1. - a, 1.6)) * mix(12., 48., k.z));
    return SPARKS[min(5, int(a * 5.5 + k.y))];
  }
  if (i < 70) {
    float t = uT * mix(.045, .075, r.x) + r.y, a = fract(t); vec3 k = rnd(ivec3(i, int(t), 5)); col = mix(COOL[2], COOL[0], a);
    p = vec2(FIRE.x + (k.x - .5) * 5. + sin(a * 5. + k.y * 9. + uT * .3) * (1.5 + 8. * a) + a * 10. * (wind - .6), FIRE.y - 8. - 14. * uFuel - a * 60.);
    return SMOKE[int(fract(k.z + uT * .12) * 5.)];
  }
  if (i < 73) {
    int j = i - 70; float t = uT * .22 + float(j) * .37, a = fract(t); if (a >= .08) return 0;
    p = vec2(34. + 66. * rnd(ivec3(int(t), j, 9)).x, mix(18., 91., pow(a / .08, 2.))); col = COOL[3];
    return a > .03 ? 124 : 39;
  }
  if (i < 77) {
    if (i - 73 >= uFlies) return 0;
    p = lamp(i - 73).xy; col = vec3(.86, .98, .46);
    return sin(uT * 7. + float(i) * 2.) > 0. ? 42 : 43;
  }
  if (uSleep < .5) return 0;
  float a = fract(uT * .14 + float(i) / 3.); p = YOU_AT + vec2(2. + a * 9. + sin(a * 7.), -2. - a * 13.); col = mix(COOL[3], COOL[1], a * a);
  return a > .6 ? 90 : 122;
}

void main() {
  ivec2 c = here(); Cell k = cellAt(c); vec3 A = k.a, E = texelFetch(shadows, c, 0).rgb, r = rnd(ivec3(c, 11)), col = vec3(0.);
  vec2 p = middle(c); int kind = k.kind, code = k.code;
  float d = distance(p, vec2(FIRE.x, FIRE.y - 4.)) / reach(), near = power() / pow(1. + d * d, 1.55);
  float w = near * mix(1., mix(.10, 1.12, E.r), uLight) * (1. - .12 * uLight + .24 * uLight * wave(vec2(p.x * .13, p.y * .11 + uT * 1.2), 8));
  float hand = E.b * .9, heat = kind == AIR ? A.x * (w + hand) : A.x * w + hand * max(A.x, A.z * 3.), t = A.y * (.88 + .12 * sin(uT * .9));
  float twitch = (rnd(ivec3(c, int(uT * (.5 + 2.5 * r.x) + r.y * 9.) + 50)).x - .5) * 1.5 * smoothstep(.05, .4, heat);

  if (kind == AIR) {   // the wall at the back, and dark air around the flame and the sleeper
    float gap = min(length((p - vec2(FIRE.x, FIRE.y - 8. - 7. * uFuel)) / vec2(7. + 9. * uFuel, 8. + 12. * uFuel)), length((p - YOU_AT) / 6.));
    heat *= clamp((gap - .8) * 3., 0., 1.);
    int i = int(pow(max(max(heat, t), E.g * .16), .7) * 10. + twitch * .8);
    bool rim = k.extra > .5;
    code = rim && gap > 1. && w + k.teal > .05 ? int(k.extra + .5) : i < 1 ? (r.z > .988 ? 46 : 0) : WALLS[min(i, 6)];
    col = rim ? tone(w * .45, k.teal * .5, .16) : tone(heat * .7, t * .8, .1);
  } else if (kind == ROCK) {
    code = ROCKS[clamp(int(pow(max(max(heat, t), A.z * .8), .72) * 11.5 + twitch), 0, 10)]; col = tone(heat, t, A.z);
  } else if (kind == EDGE) col = tone(heat, t, A.z);
  else if (kind == LAKE) {   // the fire and the crystals on moving water
    float deep = k.extra, n = wave(vec2(p.x * .16 - uT * .40, p.y * 1.15 + uT * .30), 12), m = wave(vec2(p.x * .33 + uT * .7, p.y * .7), 13), s = n * .7 + m * .3;
    float path = exp(-pow((p.x + (n - .5) * (4. + deep) - (FIRE.x - 23.)) / (6. + deep * .7), 2.)) * mix(.12, .95, uFuel), ring = 0.;
    for (int i = 0; i < 3; i++) {   // rings where a drop fell
      float a = uT * .22 + float(i) * .37, age = fract(a), x = 34. + 66. * rnd(ivec3(int(a), i, 9)).x;
      ring += smoothstep(1.3, 0., abs(abs(p.x - x) - age * 24.)) * (1. - age) * step(.08, age) * smoothstep(8., 0., abs(deep - 2. - age * 7.));
    }
    float f = max(path * (.25 + .9 * s), w * .55 * s), g = t * s; bool top = deep < 2.;
    code = top ? (s > .42 ? 126 : 45) : s > .68 ? 61 : s > .5 ? 126 : s > .36 ? 45 : s > .28 ? 46 : 0;
    col = f > .06 || g > .1 ? tone(f, g, .1) : BLUE[top ? 1 : 0];
    col = mix(col, BLUE[1], (1. - smoothstep(.05, .10, f)) * (top ? 1. : s * .6));
    if (ring > .25) { code = 126; col = mix(BLUE[1], COOL[3], ring * .8); }
  } else if (kind == GEM) {   // a spark climbs through the crystals now and then
    float band = fract(uT * .12 + p.y * .018 + r.y * .04);
    col = mix(TEAL[1], TEAL[2], clamp((k.extra - .3) * 1.5, 0., 1.) * (.85 + .15 * sin(uT * .9 + p.x * .25)));
    if (band < .06) { col = TEAL[2]; if (r.x > .4) code = F2[int(rnd(ivec3(c, int(uT * 8.))).x * 4.)]; }
  } else if (kind == LOG) col = ember(1.6 + wave(vec2(p.x * .7, uT * 1.1), 14) * 1.4 * uFuel);
  else if (kind == YOU) col = vec3(1.);
  else {   // the desktop in front of the cave: letters change when they are new, and when the sweep passes
    float sweep = fract((p.x * .7 + p.y) * .006 - uT * .11); int any = 33 + int(rnd(ivec3(c, int(uT * 16.))).x * 93.);
    bool swap = uMoving > .5 && sweep < .03 && r.x > .5 || k.age < .15 + r.x * .4; col = k.ink;
    if (kind == PANEL) {   // a wave of faint letters runs down a panel that opens
      float a = k.age * 3.4 - A.z - r.x * .25; code = a > 0. && a < .16 ? any : 0; col = COOL[1];
    } else if (kind == FRAME) col = mix(col, ember(3.4), min(.75, E.r * near * 2.6));
    else if (kind == STONE) {
      float far = d * reach();
      col = mix(col * vec3(.84, .66, .48), col, clamp(mix(.5, 1., 1. / (1. + far * far / 5200.)) * (.1 + 1.7 * E.r), 0., 1.)); if (swap) code = any;
    } else if (kind == WAVE) {
      float beat = wave(vec2(A.x * .55, uT * 3.1), 21) * .7 + wave(vec2(A.x * 1.7, uT * 6.3), 22) * .45, v = smoothstep(.22, .95, beat) * A.z * 1.12 - A.y;
      code = v > .85 ? 35 : v > .6 ? 124 : v > .35 ? 58 : v > .1 ? 46 : 0; col *= .6 + .4 * clamp(A.y / A.z + .35, 0., 1.);
    } else if (kind == STAR) {
      float s = wave(vec2(r.x * 90., uT * (.4 + r.y)), 23); col *= smoothstep(.2, .7, s); code = s > .7 ? 42 : s > .5 ? 43 : 46;
    } else if (swap) code = any;
  }

  if (kind < PANEL) {
    col = mix(col, vec3(.66, .80, .32), min(.65, E.g * .8));   // firefly light
    vec2 g = vec2(p.x - FIRE.x - .5, FIRE.y + 1. - p.y);
    if (abs(g.x) < 13. && g.y > -.5 && g.y < 26.) {
      vec2 v = flame(g);
      if (v.x > 0.) {
        int j = int(rnd(ivec3(c, int(uT * 6.) + 300)).x * 4.);
        col = v.x > .62 ? hot(6) : v.x > .34 ? hot(5) : v.x > .15 ? hot(4) : hot(3);
        code = v.x > .62 ? F1[j] : v.x > .34 ? F2[j] : v.x > .12 ? (v.y < 0. ? 40 : 41) : F3[j];
      }
    }
    // The highest number wins, so the search goes down. Sparks, smoke and drops (below 73) only show in the air.
    for (int i = 79; i >= (kind == AIR ? 0 : 73); i--) {
      vec2 at; vec3 ink; int letter = flying(i, at, ink);
      if (letter > 0 && ivec2(floor(at * vec2(1., .5))) == c) { col = ink; code = letter; break; }
    }
  }
  o = vec4(col, float(code) / 255.);
}
