// How windows open and close: characters all over the window, which settle one by one into it.
// `cave look` puts this into both shaders of apps/niri.kdl.

vec3 rgb(int hex) {
    float n = float(hex);
    return mod(floor(vec3(n / 65536.0, n / 256.0, n)), 256.0) / 255.0;
}

float rnd(vec2 cell, float k) {
    vec3 q = fract(vec3(cell.xyx) * vec3(0.1031, 0.1030, 0.0973) + 0.1379 * k + niri_random_seed);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

// 4 x 6 dots, the dot in column x and row y is bit 4y + x. 24 bits are the most a float holds.
float glyph(float n) {
    if (n < 1.0) return 6249210.0; // #
    if (n < 2.0) return 9512073.0; // %
    if (n < 3.0) return 15061586.0; // &
    if (n < 4.0) return 5403216.0; // *
    if (n < 5.0) return 2257440.0; // +
    if (n < 6.0) return 983280.0; // =
    if (n < 7.0) return 3840.0; // -
    if (n < 8.0) return 131104.0; // :
    if (n < 9.0) return 1179680.0; // ;
    if (n < 10.0) return 1123464.0; // /
    if (n < 11.0) return 8659528.0; // <
    if (n < 12.0) return 1197089.0; // >
    return 4212886.0; // ?
}

float dot_at(float bits, vec2 at) {
    for (int y = 0; y < 5; y++) if (float(y) < at.y) bits = floor(bits / 16.0);
    for (int x = 0; x < 3; x++) if (float(x) < at.x) bits = floor(bits / 2.0);
    return mod(bits, 2.0);
}

// open: 0 is no window, 1 the whole window.
vec4 decoded(vec3 coords_geo, vec3 size_geo, float open) {
    vec4 window = texture2D(niri_tex, (niri_geo_to_tex * coords_geo).st);

    // A window's own shadow lies outside of its geometry.
    if (any(lessThan(coords_geo.xy, vec2(0.0))) || any(greaterThan(coords_geo.xy, vec2(1.0))))
        return window * open;

    vec2 px = floor(coords_geo.xy * size_geo.xy);
    vec2 cell = floor(px / vec2(10.0, 20.0));
    float appears = 0.3 * rnd(cell, 1.0);
    float settles = 0.3 + 0.68 * rnd(cell, 2.0);
    if (open >= settles) return window;
    if (open <= appears) return vec4(0.0);

    float age = (open - appears) / (settles - appears);
    vec4 color = vec4(rgb(0x@ground@), 1.0) * mix(0.55, 0.95, age);

    vec2 at = floor((px - cell * vec2(10.0, 20.0) - vec2(1.0, 4.0)) / 2.0);
    if (at.x >= 0.0 && at.x < 4.0 && at.y >= 0.0 && at.y < 6.0) {
        float change = floor(open * CHANGES + rnd(cell, 3.0));
        if (dot_at(glyph(floor(13.0 * rnd(cell, 4.0 + change))), at) > 0.5) {
            vec3 accent = rgb(0x@accent@);
            float heat = 0.4 * rnd(cell, 5.0) + 0.6 * age;
            color = vec4(heat < 0.5
                ? mix(accent * 0.35, accent, heat * 2.0)
                : mix(accent, rgb(0x@bright@), heat * 2.0 - 1.0), 1.0);
        }
    }
    return color;
}
