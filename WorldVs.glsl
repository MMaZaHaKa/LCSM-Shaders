ATTRIBUTE HIGHP vec4 in_position;
ATTRIBUTE HIGHP vec4 in_texcoord0;
ATTRIBUTE HIGHP vec4 in_colour0;
#ifdef _WELDED
ATTRIBUTE HIGHP vec2 in_texcoord1;
#endif

#ifndef _SDWPASS
VARYING MEDIUMP vec2 v_texcoord;
VARYING LOWP vec3 v_vertColour;
VARYING HIGHP vec4 v_fog;
#ifdef _SDWMAP
VARYING MEDIUMP vec4 v_shadowPos;
#endif
#else
VARYING MEDIUMP vec4 v_position;
#endif

UNIFORM HIGHP mat4 vc_ins_mat4_transform;
UNIFORM HIGHP mat4 vc_scn_mat4_view_projection;
#ifndef _SDWPASS
#ifdef _SDWMAP
UNIFORM HIGHP mat4 vc_scn_mat4_sdw_view_projection;
#endif
UNIFORM HIGHP mat4 vc_scn_mat4_view;
UNIFORM LOWP vec4 vc_scn_vec4_fog_colour;
UNIFORM HIGHP vec4 vc_scn_vec4_fog_parameters;
#endif
#ifndef _WELDED
UNIFORM MEDIUMP vec2 vc_ins_vec4_custom1;
#endif

void main()
{
	const HIGHP float invP = 1.0 / 32767.0;
	HIGHP vec4 worldPos = vc_ins_mat4_transform * vec4(in_position.xyz * invP, 1.0);
	HIGHP vec4 screenPos = vc_scn_mat4_view_projection * worldPos;
	gl_Position = screenPos;

#ifndef _SDWPASS
	MEDIUMP vec2 scaleUV;
	#ifdef _WELDED
	scaleUV = in_texcoord1;
	#else
	scaleUV = vc_ins_vec4_custom1;
	#endif

	v_texcoord = vec2((in_texcoord0.x/255.0)*scaleUV.x, (in_texcoord0.y/255.0)*scaleUV.y);
	v_vertColour = vec3(in_colour0.x/255.0, in_colour0.y/255.0, in_colour0.z/255.0);

#if defined(_SDWMAP) || defined(_SDWPASS)
	v_shadowPos = vc_scn_mat4_sdw_view_projection * worldPos;
#endif

	//FOG
	HIGHP vec4 viewSpacePos = vc_scn_mat4_view * worldPos;
	HIGHP float depth = clamp((length(-viewSpacePos.xyz) - vc_scn_vec4_fog_parameters.x) / vc_scn_vec4_fog_parameters.y, 0.0, 1.0);
	v_fog = vec4(vc_scn_vec4_fog_colour.xyz, depth);
#else
	v_position = gl_Position;
#endif
}