shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

uniform vec4 deep_color : source_color = vec4(0.012, 0.105, 0.22, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.035, 0.36, 0.49, 1.0);
uniform vec4 foam_color : source_color = vec4(0.62, 0.82, 0.84, 1.0);
uniform float wave_speed = 0.55;
uniform float wave_scale = 0.20;

void vertex() {
    float t = TIME * wave_speed;
    float a = sin(VERTEX.x * 0.18 + t) * wave_scale;
    float b = cos(VERTEX.z * 0.23 - t * 1.27) * wave_scale * 0.62;
    float c = sin((VERTEX.x + VERTEX.z) * 0.11 + t * 0.7) * wave_scale * 0.35;
    VERTEX.y += a + b + c;
}

void fragment() {
    float t = TIME * 0.16;
    float wave_a = sin(UV.x * 52.0 + UV.y * 13.0 + t);
    float wave_b = cos(UV.y * 43.0 - UV.x * 17.0 - t * 1.4);
    float pattern = 0.5 + 0.5 * wave_a * wave_b;
    float crest = smoothstep(0.83, 0.98, pattern);
    vec3 water_color = mix(deep_color.rgb, shallow_color.rgb, pattern * 0.58);
    ALBEDO = mix(water_color, foam_color.rgb, crest * 0.18);
    ROUGHNESS = 0.16;
    METALLIC = 0.08;
    SPECULAR = 0.72;
}
