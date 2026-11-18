#version 140

in highp vec4 var_position;
in mediump vec3 var_normal;
in mediump vec2 var_texcoord0;

out vec4 out_fragColor;

uniform sampler2D tex0;

uniform fs_uniforms
{
    lowp vec4 tint;
    mediump vec4 uv_scale;
};

void main()
{
    vec2 uv = var_texcoord0 * uv_scale.xy + uv_scale.zw;
    vec4 tex = texture(tex0, uv);

    vec3 light_dir = normalize(vec3(0.45, 0.85, 0.35));
    float diff = max(dot(normalize(var_normal), light_dir), 0.0);
    float l = clamp(diff * 0.62 + 0.55, 0.0, 1.25);

    vec3 c = tex.rgb * tint.rgb * l;
    out_fragColor = vec4(c, tex.a * tint.a);
}
