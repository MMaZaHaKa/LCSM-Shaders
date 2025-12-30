VARYING HIGHP vec4	v_colour;
VARYING HIGHP vec2 v_texcoord;

#ifdef _TEXTURED
UNIFORM HIGHP sampler2D tex_sampler0;
#endif

void main()
{
#ifdef _TEXTURED
    vec4 tex0 = TEX2D(tex_sampler0, v_texcoord);
    gl_FragColor = v_colour * tex0.xyzw;
#else
    gl_FragColor = v_colour;
#endif
}