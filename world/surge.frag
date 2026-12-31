// The charger was plugged in: the fire gets new food. Flames run up from the lower edge of the screen, throw sparks
// and sink again. Above them everything stays free.
const int RAMP[9] = int[9](46, 58, 45, 61, 43, 42, 35, 37, 64);
void main() {
  ivec2 c = pixel() / CELL; vec2 p = middle(c), size = uGrid * vec2(1., 2.); o = vec4(0.);
  float up = size.y - p.y, mid = abs(p.x / size.x - .5) * 2.;                      // from the edge; 0 in the middle, 1 at the sides
  float t = uT - mid * .12, grown = smoothstep(0., .3, t) * (1. - smoothstep(.45, .88, t));  // starts in the middle
  float tall = grown * 62. * (.3 + .55 * wave(vec2(p.x * .07 + 3., uT * 5.), 21) + .3 * wave(vec2(p.x * .23, uT * 9.), 22));
  float h = up / max(tall, .01), licks = wave(vec2(p.x * .42 + sin(up * .16 - uT * 11.) * 1.4, up * .11 + uT * 26.), 23);
  float f = (1.1 - h) * (.45 + .85 * licks);
  if (h < 1. && f > .12) {
    float odd = rnd(ivec3(c, int(uT * 24.))).x * .12;
    o = letter(RAMP[int(clamp((f + odd) * 8.5, 0., 8.))], heat(f * 1.05), smoothstep(.1, .4, f));
  }
  for (int i = 0; i < 40; i++) {
    vec3 r = rnd(ivec3(i, 9, 4)), s = rnd(ivec3(i, 9, 6)); float a = (uT - .1 - r.z * .4) / mix(.25, .5, s.x);
    if (a <= 0. || a >= 1.) continue;
    vec2 at = vec2(r.x * size.x + sin(a * 5. + r.y * 9.) * 3., size.y - 8. - a * (2. - a) * mix(25., 85., r.y));
    if (ivec2(floor(at * vec2(1., .5))) == c) o = letter(a < .4 ? 42 : a < .75 ? 43 : 39, heat(1.15 - a), 1.);
  }
}
