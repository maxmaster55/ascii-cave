// For the pictures that lie over a screen for a moment, see shell/Veil.qml. All colours come from the shell's theme.
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix; float qt_Opacity;
  float uT;     // how much of the time is over, 0 to 1
  vec2 uGrid;   // characters on this screen
  vec4 uGround, uFaint, uDim, uAccent, uBright;
};
layout(binding = 1) uniform sampler2D letters;

ivec2 pixel() { return ivec2(qt_TexCoord0 * uGrid * vec2(CELL)); }
// The accent from dark rock (0) to white heat (1).
vec3 heat(float v) { return v < .6 ? mix(uGround.rgb, uAccent.rgb, .15 + v / .6 * .85) : mix(uAccent.rgb, uBright.rgb, min(1., (v - .6) / .4)); }
// A letter on ground that covers `share` of what is behind it.
vec4 letter(int code, vec3 col, float share) {
  ivec2 p = pixel(); float a = ink(letters, code, p % CELL);
  return vec4(mix(uGround.rgb * share, col, a), mix(share, 1., a));
}
