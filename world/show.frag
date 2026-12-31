// The picture: the letters at full size on plain dark ground.
layout(binding = 1) uniform sampler2D cells;
layout(binding = 2) uniform sampler2D letters;
void main() {
  ivec2 p = ivec2(qt_TexCoord0 * GRID * vec2(CELL)), c = p / CELL;
  vec4 k = texelFetch(cells, c, 0);
  o = vec4(mix(GROUND, k.rgb, ink(letters, int(k.a * 255. + .5), p - c * CELL)), 1.);
}
