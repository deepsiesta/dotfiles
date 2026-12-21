// Static neon glow border for the focused window.
vec4 border(vec2 uv) {
  vec4 native = umbriel_sample(uv);
  float d = max(umbriel_border_distance(uv), 0.0);

  vec4 accent = umbriel_palette_count > 0
    ? umbriel_palette_at(0.0)
    : vec4(0.1882, 0.7529, 0.9412, 1.0);
  vec3 rgb = accent.a > 0.0 ? accent.rgb / accent.a : vec3(0.1882, 0.7529, 0.9412);

  float glowAlpha = (1.0 - smoothstep(1.0, 4.9, d)) * 0.88;
  vec4 glow = vec4(rgb * glowAlpha, glowAlpha);

  return native + glow * (1.0 - native.a);
}
