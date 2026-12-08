void mainImage(out vec4 O, vec2 F)
{
    vec2 uv = F / iResolution.xy;
    vec4 base = texture(iChannel0, uv);

    // Measure brightness of existing terminal content
    float brightness = dot(base.rgb, vec3(0.299, 0.587, 0.114));

    // If pixel is not dark (likely text), keep original
    if (brightness > 0.45) {
        O = base;
        return;
    }

    // === Original Singularity Animation ===

    float i = .2, a;
    vec2 r = iResolution.xy;
    vec2 p = (F+F-r)/r.y/.7;
    vec2 d = vec2(-1.,1.);
    vec2 b = p - i*d;

    vec2 c = p * mat2(1.,1., d/(.1+i/dot(b,b)));

    vec2 v = c * mat2(cos(.5*log(a=dot(c,c)) + iTime*i + vec4(0,33,11,0)))/i;

    vec2 w = vec2(0.);

    for(; i++<9.;)
    {
        w += 1.+sin(v);
        v += .7*sin(v.yx*i+iTime)/i + .5;
    }

    float disk = length(sin(v/.3)*.4 + c*(3.+d));

    vec3 effect = 1. - exp(
        -exp(c.x*vec3(.6,-.4,-1.))
        /(w.x+2.)
        /(2.+disk*disk/4.-disk)
        /(.5+1./a)
        /(.03+abs(length(p)-.7))
    );

    // === Catppuccin Mocha Tuning ===
    effect *= vec3(0.6, 0.7, 1.0);   // cool blue tone
    effect *= 0.6;                   // reduce intensity

    // Blend gently into background
    O = vec4(base.rgb + effect * 0.2, base.a);
}
