VARYING HIGHP vec2 v_texcoord;
VARYING HIGHP vec4 v_colour;

UNIFORM HIGHP sampler2D tex_sampler0;

void main()
{	
#ifdef _TEX
	vec4 tex = TEX2D(tex_sampler0, v_texcoord);
	gl_FragColor = v_colour * tex.xyzw;
#else
	gl_FragColor = v_colour;
#endif
}