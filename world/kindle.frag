// The first fire: a spark falls through the dark onto the cave's fireplace, the fire catches, and its light uncovers
// the desktop. Places are in square units as in tools.glsl.
const float LAST = 2.5, HIT = .5;   // seconds: all of it, and until the spark lands
const int RAMP[9] = int[9](46, 58, 45, 61, 43, 42, 35, 37, 64);
void main() {
  ivec2 c = pixel() / CELL; vec2 p = middle(c), size = uGrid * vec2(1., 2.), fire = FIRE / GRID / vec2(1., 2.) * size;
  float t = uT * LAST, since = t - HIT; o = vec4(uGround.rgb, 1.);

  if (since < 0.) {
    float fall = fire.y * pow(t / HIT, 2.), above = fall - p.y;
    if (c.x == int(fire.x) && above > -1. && above < 9.) o = letter(above < 1. ? 42 : above < 5. ? 39 : 46, heat(1. - above / 10.), 1.);
    return;
  }

  // The light grows. Its edge is a belt of letters: faint far away, white hot where it burns through.
  float grown = min(1., since / 1.6), reach = grown * grown * (3. - 2. * grown) * (length(max(fire, size - fire)) + 60.);
  float d = distance(p, fire), v = (reach - d) / 55. + (wave(p * vec2(.12, .1), 8) - .5) * .7 * min(1., grown * 4.);
  float odd = rnd(ivec3(c, 7)).x;   // frays the belt: letter by letter it burns away
  if (v > .72 + odd * .28) o = vec4(0.);
  else if (v > odd * .12) o = letter(RAMP[int(clamp(v * 7.5 + odd * 1.6, 0., 8.))], heat(v * .85), 1.);

  // The fire flares up and sinks again, onto the one that burns in the cave.
  float tall = 34. * smoothstep(0., .5, since) * (1. - smoothstep(.9, 1.9, since)), up = fire.y + 1. - p.y, side = abs(p.x + .5 - fire.x - sin(up * .25 - t * 9.) * up * .06);
  if (up > 0. && up < tall) {
    float h = up / tall, f = (1. - side / (tall * .36 * pow(1. - h, .7) + .5)) * (1.15 - h * .7) * (.65 + .7 * wave(vec2(p.x * .4, up * .3 + t * 14.), 3));
    if (f > .1) o = letter(RAMP[int(min(f, .99) * 9.)], heat(f + .25), 1.);
  }
  // Sparks fly out when it catches.
  for (int i = 0; i < 24; i++) {
    vec3 r = rnd(ivec3(i, 5, 5)); float a = since / mix(.5, 1.4, r.z);
    if (a >= 1.) continue;
    vec2 at = fire + vec2((r.x - .5) * 90. * a, -mix(20., 75., r.y) * a * (1.6 - a));
    if (ivec2(floor(at * vec2(1., .5))) == c) o = letter(a < .4 ? 42 : a < .7 ? 43 : 39, heat(1.1 - a), 1.);
  }
}
