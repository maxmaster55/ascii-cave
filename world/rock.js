// The cave, 192 x 54 characters. Every character knows what it is made of, how strongly it answers to the fire
// and how high it stands. Shadows, colours and moving letters come later, in the shaders.
const W = 192, H = 54, WATER = 91;                      // the lake's surface, in half characters from the top
const AIR = 0, ROCK = 1, EDGE = 2, LAKE = 3, GEM = 4, LOG = 5, YOU = 6;   // the same numbers as in world.glsl
const clamp = (v, a = 0, b = 1) => Math.max(a, Math.min(b, v)), mix = (a, b, t) => a + (b - a) * t, ease = t => t * t * (3 - 2 * t);
const hash = (x, y, s) => { let h = Math.imul(x, 374761393) + Math.imul(y, 668265263) + Math.imul(s, 1274126177); h = Math.imul(h ^ (h >>> 13), 1274126177); return ((h ^ (h >>> 16)) >>> 0) / 4294967296; };
const noise = (x, y, s) => { const i = Math.floor(x), j = Math.floor(y), u = ease(x - i), v = ease(y - j); return mix(mix(hash(i, j, s), hash(i + 1, j, s), u), mix(hash(i, j + 1, s), hash(i + 1, j + 1, s), u), v); };
const fbm = (x, y, s) => noise(x, y, s) * .55 + noise(x * 2.1, y * 2.1, s + 1) * .3 + noise(x * 4.3, y * 4.3, s + 2) * .15;
const SPIKES = [[14, 5, 15], [27, 4, 24], [38, 3, 10], [58, 6, 34], [66, 3, 17], [83, 4, 12], [97, 5, 27], [104, 3, 15], [121, 4, 10], [130, 3, 7], [141, 5, 21], [150, 3, 12], [163, 6, 30], [172, 3, 15]];
const BUMPS = [[8, 7, 20], [20, 4, 9], [149, 5, 12], [158, 6, 24], [167, 5, 14]], GEMS = [[13, 78], [181, 62]];
// Square units: x 0..192, y 0..108, because a character is twice as tall as it is wide.
function ceiling(x, sleeping) {
  let c = 9 + 13 * fbm(x * .035, 3, 11) + 6 * noise(x * .3, 5, 13) + 26 * Math.pow(clamp((x - 166) / 26), 2) + 20 * Math.pow(clamp((14 - x) / 14), 2);
  for (const [cx, w, h] of SPIKES) { const t = 1 - Math.abs(x - cx) / w; if (t > 0) c += h * (sleeping && cx > 54 && cx < 138 ? .3 : 1) * Math.pow(t, 1.7); }
  return c;
}
function ground(x) {
  let f = 87 + 3 * fbm(x * .05, 9, 21) + 22 * ease(clamp((x - 24) / 10)) * ease(clamp((106 - x) / 9)) - 34 * Math.pow(clamp((x - 160) / 32), 1.6);
  for (const [cx, w, h] of BUMPS) { const t = 1 - Math.abs(x - cx) / w; if (t > 0) f -= h * Math.pow(t, 1.5); }
  return f;
}
const farTop = x => 24 + 26 * Math.pow(noise(x * .09, 2, 91), 1.6) + 5 * noise(x * .4, 4, 92), farLow = x => 80 - 30 * Math.pow(noise(x * .08, 7, 93), 2) - 5 * noise(x * .35, 6, 94);
const FIRE = [124, ground(124.5) - 1];

function relief(sleeping) {
  // 1. heights, two points for every unit, for the shadow rays
  const MW = W * 2, MH = 216, z = new Float32Array(MW * MH), top = [], low = [], ft = [], fl = [];
  for (let i = 0; i < MW; i++) { const x = (i + .5) / 2; top[i] = ceiling(x, sleeping); low[i] = ground(x); ft[i] = farTop(x); fl[i] = farLow(x); }
  for (let j = 0; j < MH; j++) for (let i = 0; i < MW; i++) {
    const x = (i + .5) / 2, y = (j + .5) / 2, inside = Math.max(top[i] - y, y - low[i]);
    if (inside > 0) { const k = y > low[i] ? low : top, s = k[Math.min(MW - 1, i + 1)] - k[Math.max(0, i - 1)], d = inside / Math.min(4, Math.hypot(s, 1)); z[j * MW + i] = .6 + 3.6 * (1 - Math.exp(-d / 4.5)) + 2.6 * (fbm(x * .20, y * .24, 31) - .5); }
    else z[j * MW + i] = Math.max(y - fl[i], ft[i] - y) > 0 ? -7 : -13;
  }
  // 2. one entry for every character: [answer to the fire, crystal light, its own faint colour, height] and [kind, letter, extra, crystal light nearby]
  const A = new Float32Array(W * H * 4), B = new Float32Array(W * H * 4), at = (x, y) => (y * W + x) * 4, F = x => low[clamp(x * 2 + 1, 0, MW - 1)], C = x => top[clamp(x * 2 + 1, 0, MW - 1)], fx = FIRE[0], fy = FIRE[1] - 4;
  const put = (x, y, kind, ch, extra = 0) => { if (x < 0 || y < 0 || x >= W || y >= H) return; const i = at(x, y); B[i] = kind; B[i + 1] = ch ? ch.charCodeAt(0) : 0; B[i + 2] = extra; };
  const teal = (x, y) => GEMS.reduce((s, [gx, gy], i) => s + (i ? .44 : .55) / (1 + Math.pow(Math.hypot(x - gx, y - gy) / 9, 2.4)), 0);
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
    const i = at(x, y), yy = y * 2 + 1, cx = x + .5, c = C(x), f = F(x), g = teal(cx, yy), h = z[clamp(yy * 2, 0, MH - 1) * MW + x * 2 + 1]; B[i + 3] = g;
    if (yy > WATER && f > yy) { put(x, y, LAKE, '', yy - WATER); A.set([0, teal(cx, WATER - (yy - WATER) * .4) * 1.2, .1, 0], i); continue; }
    const inC = c - yy, inF = yy - f;
    if (inC > 0 || inF > 0) {
      const up = inF > 0, v = up ? inF : inC, k = up ? F : C, s = (k(Math.min(W - 1, x + 1)) - k(Math.max(0, x - 1))) / 2, n = Math.hypot(s, 1), d = v / Math.min(n, 4), dl = Math.hypot(fx - x, fy - yy) || 1, a = Math.abs(s), edge = v < 2 || v < a;
      const face = clamp(.25 + .95 * ((fx - x) * (up ? s : -s) + (fy - yy) * (up ? -1 : 1)) / n / dl), deep = Math.exp(-d / (up ? 6.5 : 7.5)) * (.62 + .76 * fbm(x * .22, yy * .3, 31));
      A.set([face * deep * (edge ? 2.25 : 1.5), g * deep * (edge ? 1.82 : 1.3), deep * (edge ? .5 : .36), h], i);
      if (edge) put(x, y, EDGE, a > 2.4 ? '|' : a > .55 ? (s > 0 ? '\\' : '/') : up ? (v < 1 ? '_' : '=') : v < 1 ? '"' : '-'); else put(x, y, ROCK, '');
    } else {
      const far = Math.max(yy - farLow(cx), farTop(cx) - yy), fold = noise(cx * .3 + 2 * noise(cx * .05, yy * .03, 43), yy * .035, 47), rim = far > 0 && far < 2;
      const wall = (far > 0 ? .55 : .3) * clamp(fbm(cx * .06, yy * .05, 41) * 1.5 - .25) * (.3 + 1.1 * fold);
      A.set([wall * 1.5, g * wall * 1.2, rim ? .16 : 0, h], i); put(x, y, AIR, '', rim ? (yy > 54 ? 45 : 34) : 0);
    }
  }
  // crystals: a lit side, a face and a dark side
  for (const [gx] of GEMS) for (const [dx, h, lean] of [[-6, 3, -1], [-2, 6, 0], [3, 4, 0], [6, 4, 1]]) {
    const bx = gx + dx, base = Math.floor(F(bx) / 2), side = lean < 0 ? '\\' : lean > 0 ? '/' : '|';
    for (let i = 0; i < h; i++) { const x = bx + lean * i, y = base - i;
      if (i === h - 1) { put(x + (lean ? lean : 1), y, GEM, lean ? side : '^', 1); continue; }
      const neck = !lean && i === h - 2; put(x, y, GEM, neck ? '/' : side, 1); put(x + 1, y, GEM, ':', .3); put(x + 2, y, GEM, neck ? '\\' : side, .45); }
  }
  const row = Math.floor(F(fx) / 2), px = fx - 11, py = Math.floor(F(px) / 2) - 1;
  [...'==x=X=x=='].forEach((ch, i) => put(fx - 4 + i, row, LOG, ch)); put(px, py, YOU, '@');
  return { z, MW, MH, A, B, row, you: [px, py], F };
}
module.exports = { W, H, FIRE, relief };
