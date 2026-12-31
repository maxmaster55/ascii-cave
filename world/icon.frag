// An app's icon in letters: the lighter a cell of the icon, the heavier its letter, in four steps of the accent.
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; vec2 uGrid; vec4 uAccent; };
layout(binding = 1) uniform sampler2D icon;
layout(binding = 2) uniform sampler2D letters;
const int STEPS[10] = int[10](46, 58, 45, 61, 43, 42, 120, 37, 35, 64);
void main() {
  ivec2 p = ivec2(qt_TexCoord0 * uGrid * vec2(CELL)), c = p / CELL; vec4 sum = vec4(0.);
  for (int y = 0; y < 5; y++) for (int x = 0; x < 5; x++) sum += textureLod(icon, (vec2(c) + (vec2(x, y) + .5) / 5.) / uGrid, 0.);
  sum /= 25.;
  float light = dot(sum.rgb, vec3(.299, .587, .114));   // the picture's colours are already multiplied by alpha
  int i = clamp(int(pow(light, .8) * 10.), 0, 9);
  float a = sum.a < .25 ? 0. : ink(letters, STEPS[i], p - c * CELL);
  o = vec4(warm(i < 3 ? 3 : i < 6 ? 4 : i < 8 ? 5 : 6, uAccent.rgb) * a, a) * qt_Opacity;
}
