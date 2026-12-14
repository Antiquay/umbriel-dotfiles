vec4 screen(vec2 uv) {
    vec4 pixel = umbriel_sample(uv);
    return vec4(pixel.rgb * 0.70, pixel.a);
}
