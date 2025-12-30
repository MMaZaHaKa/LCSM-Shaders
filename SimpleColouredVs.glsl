ATTRIBUTE HIGHP vec4 in_position;
ATTRIBUTE HIGHP vec4 in_texcoord;
ATTRIBUTE HIGHP vec4 in_colour;

VARYING HIGHP vec4 v_colour;
VARYING HIGHP vec4 v_normal;

UNIFORM HIGHP mat4 vc_ins_mat4_transform;
UNIFORM HIGHP mat4 vc_scn_mat4_view;
UNIFORM HIGHP mat4 vc_scn_mat4_projection;
UNIFORM HIGHP vec4 vc_ins_vec4_custom1;

void main()
{
	gl_Position = vc_scn_mat4_projection * (vc_scn_mat4_view * (vc_ins_mat4_transform * vec4(in_position.xyz, 1.0)));
    v_colour = vc_ins_vec4_custom1;
    v_normal = vc_ins_mat4_transform * vec4(in_texcoord.xyz, 0.0);
}