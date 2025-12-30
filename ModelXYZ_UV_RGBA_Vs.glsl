ATTRIBUTE HIGHP vec4 in_position;
ATTRIBUTE HIGHP vec4 in_texcoord;
ATTRIBUTE HIGHP vec4 in_colour;

#ifdef _SDWPASS
VARYING MEDIUMP vec4 v_position;
#else
VARYING MEDIUMP vec2 v_texcoord;
VARYING LOWP vec4 v_lighting;
VARYING LOWP vec4 v_fog;
#endif

UNIFORM HIGHP mat4 vc_ins_mat4_transform;
UNIFORM HIGHP mat4 vc_scn_mat4_view;
UNIFORM HIGHP mat4 vc_scn_mat4_projection;

UNIFORM LOWP vec4 vc_ins_vec4_custom1;

UNIFORM LOWP vec4 vc_scn_vec4_ambient_colour;
UNIFORM LOWP vec4 vc_scn_vec4_light0_col;

UNIFORM LOWP vec4 vc_scn_vec4_fog_colour;
UNIFORM MEDIUMP vec4 vc_scn_vec4_fog_parameters;
UNIFORM MEDIUMP vec4 vc_ins_vec4_texture_params;

void main()
{
	const HIGHP float invP = 1.0 / 32767.0;
	HIGHP vec4 viewPos = (vc_scn_mat4_view * (vc_ins_mat4_transform * vec4(in_position.xyz * invP, 1.0)));
	
	gl_Position = vc_scn_mat4_projection * viewPos;
	
#ifdef _SDWPASS
	v_position = gl_Position;
#else
	v_texcoord = vec2((in_texcoord.x/255.0)*vc_ins_vec4_texture_params.x, (in_texcoord.y/255.0)*vc_ins_vec4_texture_params.y);
	LOWP vec3 vertColour = vec3(in_colour.x/255.0, in_colour.y/255.0, in_colour.z/255.0);
	v_lighting = vec4(vc_ins_vec4_custom1.xyz * (vc_scn_vec4_light0_col.xyz + (vertColour.xyz * vc_scn_vec4_ambient_colour.xyz)), vc_ins_vec4_custom1.w);
	
	//FOG
	MEDIUMP float depth = clamp((length(-viewPos.xyz) - vc_scn_vec4_fog_parameters.x) / vc_scn_vec4_fog_parameters.y, 0.0, 1.0);
	v_fog = vec4(vc_scn_vec4_fog_colour.xyz, depth);
#endif
}