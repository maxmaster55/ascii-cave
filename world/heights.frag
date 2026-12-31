// How high everything stands: the rock, with the desktop's panels and big letters on it. Runs only when those change.
layout(binding = 3) uniform sampler2D heights;
void main() {
  int kind = whole(block(front, here(), 0).r);
  float z = kind == PANEL ? 16. : kind == STONE ? 9. : height(texelFetch(heights, ivec2(qt_TexCoord0 * vec2(384., 216.)), 0).rgb);
  o = vec4(z, 0., 0., 1.);
}
