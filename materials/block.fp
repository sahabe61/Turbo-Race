#version 140

in highp vec4 var_position;
in mediump vec3 var_normal;

out vec4 out_fragColor;

uniform fs_uniforms
{
    mediump vec4 tint;
};

void main()
{
    vec3 n = normalize(var_normal);
    vec3 light_dir = normalize(vec3(0.45, 0.85, 0.35));
    vec3 view_dir = normalize(-var_position.xyz);

    float diff = max(dot(n, light_dir), 0.0);
    float hemi = 0.55 + 0.45 * n.y;
    float back = max(dot(n, normalize(vec3(-0.35, 0.25, -0.55))), 0.0) * 0.12;
    vec3 half_dir = normalize(light_dir + view_dir);
    float spec = pow(max(dot(n, half_dir), 0.0), 48.0) * 0.22;

    vec3 col = tint.rgb * (0.28 + hemi * 0.28 + diff * 0.62 + back) + vec3(1.0, 0.98, 0.95) * spec;

    float dist = length(var_position.xyz);
    float fog = smoothstep(320.0, 1600.0, dist);
    vec3 fog_col = vec3(0.40, 0.45, 0.55);
    col = mix(col, fog_col, fog * 0.30);

    out_fragColor = vec4(col, tint.w);
}
