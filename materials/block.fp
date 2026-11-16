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
    vec3 ambient = vec3(0.42);
    vec3 light_dir = normalize(vec3(0.45, 0.85, 0.35));
    float diff = max(dot(normalize(var_normal), light_dir), 0.0);
    float l = clamp(diff * 0.75 + 0.42, 0.0, 1.0);
    out_fragColor = vec4(tint.rgb * l, tint.w);
}
