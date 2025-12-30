ATTRIBUTE HIGHP vec4 in_position;
ATTRIBUTE HIGHP vec4 in_texcoord;
ATTRIBUTE HIGHP vec4 in_normal;

#ifdef _SDWPASS
VARYING MEDIUMP vec4 v_position;
#else
VARYING MEDIUMP vec2 v_texcoord;
VARYING LOWP vec4 v_lighting;
VARYING LOWP vec4 v_fog;
#ifdef _ENVMAP
VARYING MEDIUMP float v_NdotV;
VARYING LOWP float v_lightingCont;
VARYING MEDIUMP vec2 v_envMapCoords;
#endif
#endif

UNIFORM HIGHP mat4 vc_ins_mat4_transform;
UNIFORM HIGHP mat4 vc_scn_mat4_view;
UNIFORM HIGHP mat4 vc_scn_mat4_projection;
UNIFORM MEDIUMP vec4 vc_ins_vec4_texture_params;


#ifndef _SDWPASS
UNIFORM LOWP vec4 vc_ins_vec4_custom1;

UNIFORM LOWP vec4 vc_scn_vec4_ambient_colour;
UNIFORM LOWP vec4 vc_scn_vec4_emissive_colour;
UNIFORM MEDIUMP vec4 vc_scn_vec4_light0_dir;
UNIFORM LOWP vec4 vc_scn_vec4_light0_col;

UNIFORM MEDIUMP vec4 vc_scn_vec4_light1_dir;
UNIFORM LOWP vec4 vc_scn_vec4_light1_col;
UNIFORM MEDIUMP vec4 vc_scn_vec4_light2_dir;
UNIFORM LOWP vec4 vc_scn_vec4_light2_col;
UNIFORM MEDIUMP vec4 vc_scn_vec4_light3_dir;
UNIFORM LOWP vec4 vc_scn_vec4_light3_col;

UNIFORM LOWP vec4 vc_scn_vec4_fog_colour;
UNIFORM MEDIUMP vec4 vc_scn_vec4_fog_parameters;
#endif

void main()
{
	const HIGHP float invP = 1.0 / 32767.0;
	HIGHP vec4 localWorldPos = vc_ins_mat4_transform * vec4(in_position.xyz * invP, 1.0);
	HIGHP vec4 viewPos = (vc_scn_mat4_view * localWorldPos);
	
	gl_Position = vc_scn_mat4_projection * viewPos;

#ifdef _SDWPASS
	v_position = gl_Position;
#else
	MEDIUMP vec3 inNormal = vec3(in_normal.x / 127.0, in_normal.y / 127.0, in_normal.z / 127.0);
    MEDIUMP vec4 normal 	= normalize(vc_ins_mat4_transform * vec4(inNormal, 0.0));
	v_texcoord = vec2((in_texcoord.x/255.0)*vc_ins_vec4_texture_params.x, (in_texcoord.y/255.0)*vc_ins_vec4_texture_params.y);
	
#ifdef _ENVMAP	
	vec4 viewNormal = vc_scn_mat4_view * vec4(normal.xyz, 0.0);
	v_envMapCoords = vec2((viewNormal.x + 1.0) * 0.5, (viewNormal.y + 1.0) * 0.5);
#endif

	LOWP vec3 lighting = vec3(0.0, 0.0, 0.0);
#ifdef _ENVMAP	
	v_lightingCont = 0.0;
#endif
	if (vc_scn_vec4_light0_dir.w > 0.0)
	{
		MEDIUMP vec3 vLight0Dir = -normalize(vc_scn_vec4_light0_dir.xyz);
		LOWP float NdotL0 = dot(normal.xyz, vLight0Dir);
		NdotL0 = min(max(NdotL0, 0.0), 1.0);
		lighting += vc_scn_vec4_light0_dir.w * NdotL0 * vc_scn_vec4_light0_col.xyz;
	}
	
	if (vc_scn_vec4_light1_dir.w > 0.0)
	{
		MEDIUMP vec3 vLight1Dir = -normalize(vc_scn_vec4_light1_dir.xyz);
		LOWP float NdotL1 = dot(normal.xyz, vLight1Dir);
		NdotL1 = min(max(NdotL1, 0.0), 1.0);
		lighting += vc_scn_vec4_light1_dir.w * NdotL1 * vc_scn_vec4_light1_col.xyz;
	}
	
	if (vc_scn_vec4_light2_dir.w > 0.0)
	{
		MEDIUMP vec3 vLight2Dir = -normalize(vc_scn_vec4_light2_dir.xyz);
		LOWP float NdotL2 = dot(normal.xyz, vLight2Dir);
		NdotL2 = min(max(NdotL2, 0.0), 1.0);
		lighting += vc_scn_vec4_light2_dir.w * NdotL2 * vc_scn_vec4_light2_col.xyz;
	}
	
	if (vc_scn_vec4_light3_dir.w > 0.0)
	{
		MEDIUMP vec3 vLight3Dir = -normalize(vc_scn_vec4_light3_dir.xyz);
		LOWP float NdotL3 = dot(normal.xyz, vLight3Dir);
		NdotL3 = min(max(NdotL3, 0.0), 1.0);
		lighting += vc_scn_vec4_light3_dir.w * NdotL3 * vc_scn_vec4_light3_col.xyz;
	}
		
	LOWP float nDotUp = normal.z;
	LOWP vec3 combinedAmbient = mix(vc_scn_vec4_emissive_colour.xyz, vc_scn_vec4_ambient_colour.xyz, nDotUp);		
	LOWP vec3 shading = combinedAmbient + lighting;
	
#ifdef _ENVMAP
	v_lightingCont = max(0.5, (shading.x + shading.y + shading.z) / 3.0);
#endif
		
	v_lighting = vec4(vc_ins_vec4_custom1.xyz * shading, vc_ins_vec4_custom1.w);
	
	//FOG
	LOWP float depth = clamp((length(-viewPos.xyz) - vc_scn_vec4_fog_parameters.x) / vc_scn_vec4_fog_parameters.y, 0.0, 1.0);
	v_fog = vec4(vc_scn_vec4_fog_colour.xyz, depth);
	
#ifdef _ENVMAP	
	//<Extract view position from matrix>
	MEDIUMP vec4 vd = vec4(vc_scn_mat4_view[3].xyz, 0.0);
	HIGHP vec4 camPos = vec4(-vd.xyz, 0.0) * vc_scn_mat4_view;
	MEDIUMP vec3 viewVec = normalize(localWorldPos.xyz - camPos.xyz);
	v_NdotV = 1.0 - dot(-normal.xyz, viewVec.xyz);
	//</>
#endif
#endif
}