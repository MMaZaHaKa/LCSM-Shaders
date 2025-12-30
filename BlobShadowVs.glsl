ATTRIBUTE HIGHP vec3 in_position;
ATTRIBUTE HIGHP vec2 in_texcoord;
ATTRIBUTE HIGHP vec4 in_colour;

VARYING HIGHP vec4 v_colour;
VARYING HIGHP vec2 v_texcoord;

UNIFORM HIGHP mat4 vc_ins_mat4_transform;
UNIFORM HIGHP mat4 vc_scn_mat4_view;
UNIFORM HIGHP mat4 vc_scn_mat4_projection;
UNIFORM HIGHP vec4 vc_ins_vec4_texture_params;

void main()
{
	vec4 viewPos = (vc_scn_mat4_view * (vc_ins_mat4_transform * vec4(in_position.xyz, 1.0)));
	
	gl_Position = vc_scn_mat4_projection * viewPos;
    
	v_colour = in_colour/vec4(255.0,255.0,255.0,255.0);
	
	v_texcoord 	= in_texcoord.xy;
	
	v_texcoord 	= vec2(v_texcoord.x * vc_ins_vec4_texture_params.x + vc_ins_vec4_texture_params.y, v_texcoord.y * vc_ins_vec4_texture_params.z + vc_ins_vec4_texture_params.w);
}