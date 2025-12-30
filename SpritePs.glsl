VARYING HIGHP vec4	v_colour;
VARYING HIGHP vec2 v_texcoord;

UNIFORM HIGHP sampler2D tex_sampler0;

void main()
{
    vec4 tex0 = TEX2D(tex_sampler0, v_texcoord);
#ifdef _ADDITIVE
	gl_FragColor.xyz = tex0.www * v_colour.xyz * tex0.xyz;
    gl_FragColor.w = 1.0;
#endif
#ifdef _ALPHA
	gl_FragColor.xyz = v_colour.xyz * tex0.xyz;
    gl_FragColor.w = v_colour.w * tex0.w;
#endif  
}