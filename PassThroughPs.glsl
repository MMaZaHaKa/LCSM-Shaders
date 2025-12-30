VARYING HIGHP vec2 v_texcoord;

#ifdef _NOTEX
UNIFORM LOWP vec4 fc_ins_vec4_custom1;
#else
UNIFORM HIGHP sampler2D tex_sampler0;
#endif

void main()
{
#ifdef _NOTEX
	gl_FragColor = fc_ins_vec4_custom1;
#else
	gl_FragColor = TEX2D(tex_sampler0, v_texcoord);
#endif
}