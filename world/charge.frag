// The charger comes or goes. Coming: a cable shoots in and its plug hits the battery, lightning runs over the screen,
// and fire fills the battery up to its charge. Going: the plug is pulled out and the fire sinks to embers.
// The battery is a real 3D shape, asked for once per character and lit by its own fire; the number is QML's, see
// shell/Charger.qml. uMore: the charge from 0 to 1, how much of it is shown, 1 for coming, the seconds it all takes.
const float R = 11.;                                    // one unit of the 3D world in square units
const int RAMP[10] = int[10](46, 58, 45, 61, 43, 120, 42, 35, 37, 64);
#define COMING (uMore.z > .5)
float sec, gap, since;                                  // seconds; between plug and battery; since they met or parted

float tube(vec3 p, float x, float half_, float r) { vec2 d = vec2(length(p.yz) - r, abs(p.x - x) - half_); return min(max(d.x, d.y), 0.) + length(max(d, 0.)); }
float block(vec3 p, vec3 b, float r) { vec3 d = abs(p) - b + r; return length(max(d, 0.)) + min(max(d.x, max(d.y, d.z)), 0.) - r; }
// Distance and material: 1 glass, 2 metal, 3 plug, 4 cable, 5 pins.
vec2 scene(vec3 p) {
  vec2 d = vec2(tube(p, 0., 2.25, .9), 1.);
  float metal = min(min(tube(p, -2.3, .28, 1.05), tube(p, 2.3, .28, 1.05)), min(tube(p, 2.75, .25, .42), tube(p, 0., .07, 1.)));
  if (metal < d.x) d = vec2(metal, 2.);
  vec3 q = p - vec3(-3.65 - gap, 0., 0.);
  float body = min(block(q, vec3(.6, .62, .5), .16), tube(q, -.75, .25, .3));
  if (body < d.x) d = vec2(body, 3.);
  float pins = min(block(q - vec3(.85, .28, 0.), vec3(.45, .08, .13), .02), block(q - vec3(.85, -.28, 0.), vec3(.45, .08, .13), .02));
  if (pins < d.x) d = vec2(pins, 5.);
  float back = max(0., -q.x - .9), whip = exp(-max(since, 0.) * 3.) * sin(q.x * 1.3 + sec * 22.) * .5;
  vec2 bend = vec2(sin(back * .55) * .55 + whip * min(1., back * .4), 0.) * min(1., back * .6);
  float cable = max((length(q.yz - bend) - .17) * .8, q.x + .9);
  if (cable < d.x) d = vec2(cable, 4.);
  return d;
}
vec3 normal(vec3 p) { vec2 e = vec2(.01, 0.); return normalize(vec3(scene(p + e.xyy).x - scene(p - e.xyy).x, scene(p + e.yxy).x - scene(p - e.yxy).x, scene(p + e.yyx).x - scene(p - e.yyx).x)); }

void main() {
  ivec2 c = cell(); vec2 p = middle(c), size = uGrid * vec2(1., 2.), mid = size * vec2(.5, .44); o = vec4(0.);
  sec = uT * uMore.w;
  float hit = COMING ? .5 : .3, last = uMore.w - .45; since = sec - hit;
  gap = COMING ? 11. * (1. - pow(min(1., sec / hit), 2.2)) : since < 0. ? 0. : 13. * pow(since, 1.6);
  float odd = rnd(ivec3(c, 5)).x, seen = min(smoothstep(0., .35, sec), 1. - smoothstep(last, uMore.w - .05, sec));
  vec2 q = p - mid;
  float boom = since > 0. ? exp(-since * 5.) : 0.;
  q += boom * vec2(sin(sec * 90.), cos(sec * 77.)) * 2.;            // the blow shakes it
  bool there = odd < seen * 1.02;                                   // comes and goes letter by letter

  // A dark hole in what is behind, with a frayed edge.
  float hole = length((q - vec2(0., 11.)) / vec2(62., 38.)) + (wave(p * .16 + sec, 31) - .5) * .22;
  if (there && hole < 1.) o = letter(32, uGround.rgb, 1.);
  if (there && hole < 1. && hole > .93) o = letter(odd < .5 ? 39 : 46, heat(.3), 1.);

  bool number = abs(q.x) < 12. && q.y > 15. && q.y < 36.;           // stays readable

  // Rings run out from the blow.
  float shock = distance(q, vec2(-28., 0.)), ring = shock - since * 150.;
  if (since > 0. && since < 1. && abs(ring) < 3. + since * 3. && odd > since * .9 && !number)
    o = letter(abs(ring) < 1.5 ? 42 : 43, heat(1.1 - since), .9);

  // Lightning: from the plug to the edges, a new way every few pictures.
  if (since > 0. && since < (COMING ? 1.1 : .25) && !number) {
    int beat = int(sec * 14.);
    for (int i = 0; i < 7; i++) {
      vec3 r = rnd(ivec3(i, beat, 11)); if (r.z < since * .6) continue;
      float a = (float(i) + r.x) / 7. * 6.2832, reach = mix(50., 130., r.y) * (COMING ? 1. : .35);
      vec2 dir = vec2(cos(a), sin(a)), v = q - vec2(-28., 0.); float along = dot(v, dir), side = dot(v, vec2(-dir.y, dir.x));
      if (along < 6. || along > reach) continue;
      float s0 = (wave(vec2(along * .13, float(beat * 9 + i)), 12) - .5) * 26. * min(1., along / 30.);
      float s1 = (wave(vec2((along + 2.) * .13, float(beat * 9 + i)), 12) - .5) * 26. * min(1., (along + 2.) / 30.);
      float off = abs(side - s0);
      if (off < 1.15) {
        vec2 way = dir * 2. + vec2(-dir.y, dir.x) * (s1 - s0); float steep = way.y / (abs(way.x) + .001) * sign(way.x);
        int code = abs(steep) < .35 ? 45 : abs(steep) > 3. ? 124 : steep > 0. ? 92 : 47;
        o = letter(code, mix(uAccent.rgb, uBright.rgb, 1. - along / reach * .7), .95);
      }
    }
  }

  // The 3D shape, turned a little towards us and swaying.
  if (there && abs(q.y) < 30. && q.x < 48.) {
    float yaw = -.42 + sin(sec * 1.3) * .16 + boom * .15, tilt = -.34 + cos(sec * 1.1) * .07;
    mat3 turn = mat3(cos(yaw), 0., -sin(yaw), 0., 1., 0., sin(yaw), 0., cos(yaw)) * mat3(1., 0., 0., 0., cos(tilt), sin(tilt), 0., -sin(tilt), cos(tilt));
    vec3 from = turn * vec3(q / R * vec2(1., -1.), -14.), dir = turn * vec3(0., 0., 1.), at; vec2 d; float far = 0.;
    for (int i = 0; i < 48; i++) { at = from + dir * far; d = scene(at); far += d.x; if (d.x < .012 || far > 32.) break; }
    if (d.x < .05) {
      vec3 n = normal(at), sun = normalize(turn * vec3(-.5, .75, -.7));
      float light = max(dot(n, sun), 0.), shine = pow(max(dot(reflect(dir, n), sun), 0.), 14.);
      float level = -2.05 + 4.1 * uMore.y, glow = COMING ? 1. : mix(1., .5, smoothstep(0., 1., since));
      float fire = exp(-abs(at.x - clamp(at.x, -2.05, level)) * 1.6) * glow * step(.01, uMore.y);
      float v; vec3 col;
      if (d.y < 1.5) {                                              // through the glass
        float turnd = atan(at.z, at.y), edge = level + sin(turnd * 3. + sec * 6.) * .1 + sin(sec * 9. + turnd) * .06;
        float boil = wave(vec2(at.x * 3.2 - sec * 4., turnd * 2.6 + sec * 1.5), 41) * .65 + wave(vec2(at.x * 7. - sec * 9., turnd * 5.), 42) * .35;
        if (at.x < edge) { v = (.3 + boil * .8) * glow + smoothstep(.35, 0., edge - at.x) * .5; col = heat(v * 1.05); }
        else { v = light * .16 + shine * .9 + fire * .22; col = mix(uFaint.rgb, uBright.rgb, shine) + uAccent.rgb * fire * .3; }
        v = max(v, .05);
      } else {
        float ribs = d.y < 2.5 ? .82 + .18 * sin(atan(at.z, at.y) * 14.) : 1.;
        v = (.12 + light * .75) * ribs + shine * .7 + fire * .22 + boom * .5;
        col = mix(uFaint.rgb, uBright.rgb, clamp(light * .55 + shine, 0., 1.)) + uAccent.rgb * (fire * .3 + boom * .5);
        if (d.y > 3.5 && d.y < 4.5) {                               // power runs along the cable
          float beat = COMING && since > 0. ? pow(.5 + .5 * sin(at.x * 2.2 - sec * 16.), 4.) : 0.;
          v = max(v * .8, beat); col = mix(col, mix(uAccent.rgb, uBright.rgb, beat * .6), max(beat, .15));
        }
      }
      o = letter(RAMP[int(clamp(v * 9.5, 0., 9.))], min(col, vec3(1.)), 1.);
    }
  }

  // Sparks burst out where plug and battery meet and fall.
  if (since > 0.) for (int i = 0; i < 44; i++) {
    vec3 r = rnd(ivec3(i, 9, 4)), s = rnd(ivec3(i, 9, 6)); float a = (since - s.y * (COMING ? .5 : .05)) / mix(.4, 1.1, s.x);
    if (a <= 0. || a >= 1.) continue;
    float way = r.x * 6.2832; vec2 to = vec2(-28., 0.) + vec2(cos(way), sin(way) * .8) * mix(12., 58., r.y) * a * (1.7 - a) + vec2(0., 34. * a * a);
    if (ivec2(floor((to + mid) * vec2(1., .5))) == c) o = letter(a < .35 ? 42 : a < .7 ? 43 : 46, heat(1.2 - a), .9);
  }
}
