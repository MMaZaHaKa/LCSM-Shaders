VARYING HIGHP vec4 v_normal;
VARYING HIGHP vec4 v_colour;

UNIFORM HIGHP sampler2D tex_sampler0;

void main()
{
	vec4 tex0 = texture(tex_sampler0, v_normal.xy);
	
	gl_FragColor = tex0;
}