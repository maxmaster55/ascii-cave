// The letters of a picture made with veil.glsl, at full size over what is behind them.
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; vec2 uGrid; vec4 uGround; };
layout(binding = 1) uniform sampler2D cells;
layout(binding = 2) uniform sampler2D letters;
void main() {
  ivec2 p = ivec2(qt_TexCoord0 * uGrid * vec2(CELL)), c = p / CELL;
  vec4 k = texelFetch(cells, c, 0); float share = fract(k.a) / .99, a = ink(letters, int(k.a), p - c * CELL);
  o = vec4(mix(uGround.rgb * share, k.rgb, a), mix(share, 1., a));
}
