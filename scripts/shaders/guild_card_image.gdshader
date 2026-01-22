shader_type canvas_item;

uniform float speed : hint_range(0.0, 2.0) = 0.25;
uniform float scale : hint_range(0.1, 8.0) = 1.2;
uniform float contrast : hint_range(0.5, 3.0) = 1.4;

uniform vec3 color_deep : source_color = vec3(0.04, 0.06, 0.18);
uniform vec3 color_mid  : source_color = vec3(0.10, 0.18, 0.42);
uniform vec3 color_high : source_color = vec3(0.14, 0.28, 0.70);

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    vec2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.6;
    for (int i = 0; i < 5; i++) {
        v += a * noise(p);
        p = p * 2.02 + vec2(1.7, 9.2);
        a *= 0.5;
    }
    return v;
}

void fragment() {
    vec2 uv = UV * scale;
    float t = TIME * speed;

    // Two drifting layers for a soft cloud feel
    float n1 = fbm(uv + vec2(0.0, t * 0.15));
    float n2 = fbm(uv * 1.8 + vec2(t * 0.08, -t * 0.05));
    float n = mix(n1, n2, 0.5);

    n = pow(n, contrast);

    vec3 col = mix(color_deep, color_mid, n);
    col = mix(col, color_high, smoothstep(0.65, 0.95, n));

    COLOR = vec4(col, 1.0);
}
