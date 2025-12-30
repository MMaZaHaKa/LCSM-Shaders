VARYING HIGHP vec2 v_texcoord;
VARYING HIGHP vec4 v_colour;

UNIFORM HIGHP sampler2D tex_sampler0;

void main()
{	
	vec4 tex = TEX2D(tex_sampler0, v_texcoord);

	gl_FragColor = vec4( tex.w * tex.xyz * v_colour.xyz, tex.w * v_colour.w);
}