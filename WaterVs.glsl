ATTRIBUTE HIGHP vec3 in_position;
ATTRIBUTE HIGHP vec2 in_texcoord;
ATTRIBUTE HIGHP vec4 in_colour;

VARYING HIGHP vec2 v_texcoord;
VARYING HIGHP vec4 v_fog;
VARYING LOWP vec4 v_lighting;

UNIFORM HIGHP mat4 vc_scn_mat4_view;
UNIFORM HIGHP mat4 vc_scn_mat4_projection;
UNIFORM HIGHP vec4 vc_ins_vec4_texture_params;
UNIFORM HIGHP vec4 vc_scn_vec4_fog_colour;
UNIFORM HIGHP vec4 vc_scn_vec4_fog_parameters;

void main()
{
	vec4 worldPos = vec4(in_position.xyz, 1.0);
	vec4 viewPos = vc_scn_mat4_view * worldPos;
	gl_Position = vc_scn_mat4_projection * viewPos;
	
	LOWP float depth = clamp((length(-viewPos.xyz) - vc_scn_vec4_fog_parameters.x) / vc_scn_vec4_fog_parameters.y, 0.0, 1.0);
	v_fog = vec4(vc_scn_vec4_fog_colour.xyz, depth);

	v_texcoord 	= vec2(in_texcoord.x * vc_ins_vec4_texture_params.x + vc_ins_vec4_texture_params.y, in_texcoord.y * vc_ins_vec4_texture_params.z + vc_ins_vec4_texture_params.w);
	v_lighting = in_colour/vec4(255.0,255.0,255.0,255.0);
}