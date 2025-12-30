ATTRIBUTE HIGHP vec3 in_position;
ATTRIBUTE HIGHP vec2 in_texcoord;
ATTRIBUTE HIGHP vec4 in_colour;

VARYING HIGHP vec2 v_texcoord;
VARYING HIGHP vec4 v_colour;

UNIFORM HIGHP mat4 vc_scn_mat4_view;
UNIFORM HIGHP mat4 vc_scn_mat4_projection;

void main()
{
	gl_Position = vc_scn_mat4_projection * (vc_scn_mat4_view * vec4(in_position.xyz, 1.0));
    v_colour = in_colour/vec4(255.0,255.0,255.0,255.0);
	v_texcoord 	= in_texcoord.xy;
}