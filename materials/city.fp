#version 140

// Gece sehri binalari. Pencere izgarasi dunya koordinatlarinda metre bazli
// hesaplanir; boylece her bina ayni gercek olcekte pencerelere sahip olur.
// bsize.x/y/z kullanilmaz, bsize.w her bina icin tohum olarak kullanilir.

in highp vec4 var_position;
in mediump vec3 var_normal;
in highp vec3 var_world;

out vec4 out_fragColor;

uniform fs_uniforms
{
    mediump vec4 tint;
    mediump vec4 bsize;
};

float hash21(vec2 p)
{
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

void main()
{
    vec3 n = normalize(var_normal);
    vec3 light_dir = normalize(vec3(0.45, 0.85, 0.35));
    float diff = max(dot(n, light_dir), 0.0);
    float l = clamp(diff * 0.75 + 0.42, 0.0, 1.0);

    vec3 base = tint.rgb;

    // alt yuz: gorunmez
    if (n.y < -0.55)
    {
        out_fragColor = vec4(base * 0.30, tint.a);
        return;
    }

    // cati: koyu beton + hafif leke
    if (n.y > 0.55)
    {
        float pad = hash21(floor(var_world.xz * 2.0) + bsize.w * 17.0);
        vec3 roof = vec3(0.070, 0.076, 0.098) + base * 0.30;
        roof *= 0.82 + 0.36 * pad;
        out_fragColor = vec4(roof * (0.80 + 0.30 * l), tint.a);
        return;
    }

    // yuzey uzerindeki metre koordinatlari (dunya uzayinda)
    float u = (abs(n.x) > 0.5) ? var_world.z : var_world.x;
    float v = var_world.y;

    const float FLOOR_H = 3.3;
    const float BAY_W = 2.8;

    float colf = u / BAY_W;
    float rowf = v / FLOOR_H;
    float fx = fract(colf);
    float fy = fract(rowf);

    // pencere dikdortgeni
    float w = 0.05;
    float winx = smoothstep(0.24 - w, 0.24 + w, fx) - smoothstep(0.76 - w, 0.76 + w, fx);
    float winy = smoothstep(0.30 - w, 0.30 + w, fy) - smoothstep(0.80 - w, 0.80 + w, fy);
    float win = clamp(winx * winy, 0.0, 1.0);

    // pencere ortasindaki ince kayit (daha "bina" hissi)
    float mull = 1.0 - smoothstep(0.0, 0.012, abs(fx - 0.5));

    // kameradan uzaklasan binalarda izgara pikselden kucuk kalir: titremek
    // yerine kat bazli cok hafif ortalama isiga gec
    float dist = length(var_position);
    float detail = 1.0 - smoothstep(90.0, 320.0, dist);

    // duvar: kat arasi golge bandi ve yon farki
    vec3 wall = base * (0.55 + 0.45 * l);
    wall *= 0.84 + 0.34 * smoothstep(0.0, 0.30, fy);
    if (abs(n.x) < 0.5)
    {
        wall *= 0.92;
    }

    // pencere: bazilari isikli, bazilari karanlik cam
    float h1 = hash21(vec2(floor(colf), floor(rowf)) + vec2(bsize.w * 31.0, bsize.w * 57.0));
    float h2 = hash21(vec2(floor(rowf), floor(colf)) + bsize.w * 13.0);
    float lit = step(0.46, h1);

    // zemin katlar: dukkan vitrinleri daha cok yanar
    float shop = 1.0 - smoothstep(5.5, 7.5, v);
    lit = mix(lit, 1.0, shop * 0.80);

    vec3 warm = vec3(1.00, 0.78, 0.42);
    vec3 cool = vec3(0.68, 0.85, 1.00);
    vec3 lamp = mix(warm, cool, step(0.64, h2)) * (0.78 + 0.26 * h2);
    lamp *= 0.85 + 0.30 * bsize.w;
    lamp = mix(lamp, vec3(1.00, 0.87, 0.64), shop * 0.75);

    vec3 glass = base * 0.32 + vec3(0.012, 0.018, 0.034) + vec3(0.05, 0.06, 0.09) * (1.0 - fy);
    vec3 win_col = mix(glass, lamp, lit) * (1.0 - 0.40 * mull);

    // uzak: kat bazli cok hafif, notr cam parlamasi
    float rowh = hash21(vec2(floor(rowf), bsize.w * 7.0));
    vec3 far_lamp = vec3(0.60, 0.65, 0.72);
    vec3 far_col = mix(wall, far_lamp, 0.08 + 0.12 * rowh);

    vec3 col = mix(far_col, mix(wall, win_col, win), detail);

    // zemine dogru koyulasan dikey gradyan
    float grad = 0.80 + 0.26 * clamp(v / 60.0, 0.0, 1.0);
    col *= grad;

    // isikli pencerelerin hafif tasmasi (yakin plan)
    col += lamp * lit * win * 0.12 * detail;

    out_fragColor = vec4(col, tint.a);
}
