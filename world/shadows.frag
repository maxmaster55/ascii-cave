// How much of the fire each character sees (red), and light from the fireflies (green) and the pointer (blue).
layout(binding = 3) uniform sampler2D ground;   // from heights.frag
layout(binding = 4) uniform sampler2D old;      // this pass, one tick ago
float lid = 99.;   // big letters stand on their panel, so panels (16 high) don't shade them

// Walks along the ray; 0 when something is in the way.
float open(vec3 a, vec3 b, float j) {
  vec3 d = b - a; int n = int(clamp(length(d.xy) * .7, 5., 70.));
  for (int i = 1; i < n; i++) {
    vec3 p = a + d * ((float(i) + j - .5) / float(n));
    float h = textureLod(ground, p.xy / vec2(192., 108.), 0.).r;
    if (h > p.z + .1 && h < lid) return 0.;
  }
  return 1.;
}

void main() {
  ivec2 c = here(); Cell k = cellAt(c); vec2 p = middle(c); vec3 s = vec3(0.);
  if (k.kind != PANEL && k.kind < GLOW || k.kind == STONE) {
    vec3 r = fract(rnd(ivec3(c, 3)) + float(uFrame & 4095) * vec3(.754877666, .569840291, .618033988));
    bool front = k.kind > PANEL; vec3 P = vec3(p, k.high + 1.);
    if (front) P = vec3(p + k.a.xy * vec2(1.6, 2.2), k.kind == STONE ? 9.6 : 2.);
    if (k.kind == STONE) lid = 12.;
    // the fire is a body, not a point: four places in it make soft shadows
    for (int i = 0; i < 4; i++) {
      vec3 L = vec3(FIRE.x + (fract(r.y + float(i) * .618) - .5) * (3. + 5. * uFuel), FIRE.y - (float(i) + r.x) / 4. * (3. + 13. * uFuel), 5.4), d = normalize(L - P);
      s.r += open(P + vec3(d.xy, 0.), L, r.z) * (front ? max(0., dot(normalize(vec3(k.a.xy, .35)), d)) : 1.) * .25;
    }
    for (int i = 0; i < 5; i++) {
      vec4 l = lamp(i); float g = distance(vec3(p, 0.), l.xyz) / l.w;
      if (g < 4.) s[i < 4 ? 1 : 2] += open(P, l.xyz, r.y) / pow(1. + g * g, 1.8);
    }
  }
  o = vec4(mix(texelFetch(old, c, 0).rgb, s, uEase), 1.);
}
