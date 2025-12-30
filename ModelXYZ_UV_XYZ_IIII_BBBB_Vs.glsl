ATTRIBUTE HIGHP vec4 in_position;
ATTRIBUTE HIGHP vec4 in_texcoord;
ATTRIBUTE HIGHP vec4 in_normal;
ATTRIBUTE HIGHP vec4 in_texcoord1; //bone indices
ATTRIBUTE HIGHP vec4 in_texcoord2; //blend weights

#ifdef _SDWPASS
VARYING MEDIUMP vec4 v_position;
#else
VARYING MEDIUMP vec2 v_texcoord;
VARYING MEDIUMP vec4 v_normal;
VARYING LOWP vec4 v_lighting;
VARYING LOWP vec4 v_fog;
VARYING LOWP vec4 v_specular;
#endif

UNIFORM HIGHP mat4 vc_ins_mat4_transform;
UNIFORM HIGHP mat4 vc_scn_mat4_view;
UNIFORM HIGHP mat4 vc_scn_mat4_projection;
UNIFORM MEDIUMP vec4 vc_ins_vec4_texture_params;

#ifndef _SDWPASS
UNIFORM HIGHP vec4 vc_ins_vec4_custom1;
UNIFORM HIGHP vec4 vc_ins_vec4_custom2;

UNIFORM HIGHP vec4 vc_scn_vec4_ambient_colour;
UNIFORM HIGHP vec4 vc_scn_vec4_light0_dir;
UNIFORM HIGHP vec4 vc_scn_vec4_light0_col;

UNIFORM HIGHP vec4 vc_scn_vec4_light1_dir;
UNIFORM HIGHP vec4 vc_scn_vec4_light1_col;
UNIFORM HIGHP vec4 vc_scn_vec4_light2_dir;
UNIFORM HIGHP vec4 vc_scn_vec4_light2_col;
UNIFORM HIGHP vec4 vc_scn_vec4_light3_dir;
UNIFORM HIGHP vec4 vc_scn_vec4_light3_col;

UNIFORM HIGHP vec4 vc_scn_vec4_fog_colour;
UNIFORM HIGHP vec4 vc_scn_vec4_fog_parameters;
#endif

UNIFORM HIGHP vec4 vc_ins_mat4_transforms[64 * 3];

void main()
{
    int i0 = int(in_texcoord1.x);
	int i1 = int(in_texcoord1.y);
	int i2 = int(in_texcoord1.z);
	int i3 = int(in_texcoord1.w);

	int b0 = int(in_texcoord2.x);
	int b1 = int(in_texcoord2.y);
	int b2 = int(in_texcoord2.z);
	int b3 = int(in_texcoord2.w);
	vec4 BoneWeight = vec4(float(b0)/65535.0,float(b1)/65535.0,float(b2)/65535.0,float(b3)/65535.0);
	ivec4 BlendIndexArray = ivec4(i0, i1, i2, i3);
	

	mat4 BoneToLocal;
	BoneToLocal[3] = vec4(0.0,0.0,0.0,1.0);

	BoneToLocal[0]  = vc_ins_mat4_transforms[BlendIndexArray.x*3+0] * BoneWeight.x;
	BoneToLocal[1]  = vc_ins_mat4_transforms[BlendIndexArray.x*3+1] * BoneWeight.x;
	BoneToLocal[2]  = vc_ins_mat4_transforms[BlendIndexArray.x*3+2] * BoneWeight.x;
	
	BoneToLocal[0] += vc_ins_mat4_transforms[BlendIndexArray.y*3+0] * BoneWeight.y;
	BoneToLocal[1] += vc_ins_mat4_transforms[BlendIndexArray.y*3+1] * BoneWeight.y;
	BoneToLocal[2] += vc_ins_mat4_transforms[BlendIndexArray.y*3+2] * BoneWeight.y;
	
	BoneToLocal[0] += vc_ins_mat4_transforms[BlendIndexArray.z*3+0] * BoneWeight.z;
	BoneToLocal[1] += vc_ins_mat4_transforms[BlendIndexArray.z*3+1] * BoneWeight.z;
	BoneToLocal[2] += vc_ins_mat4_transforms[BlendIndexArray.z*3+2] * BoneWeight.z;
	
	BoneToLocal[0] += vc_ins_mat4_transforms[BlendIndexArray.w*3+0] * BoneWeight.w;
	BoneToLocal[1] += vc_ins_mat4_transforms[BlendIndexArray.w*3+1] * BoneWeight.w;
	BoneToLocal[2] += vc_ins_mat4_transforms[BlendIndexArray.w*3+2] * BoneWeight.w;
	
	const float invP = 1.0 / 32767.0;
	vec4 bindPos = vec4(in_position.xyz * invP, 1);
	vec4 skinPos = bindPos * BoneToLocal;
	vec4 viewPos = vc_scn_mat4_view * skinPos;
	vec4 projPos = vc_scn_mat4_projection * viewPos; 

	MEDIUMP vec3 inNormal = vec3(in_normal.x / 127.0, in_normal.y / 127.0, in_normal.z / 127.0);
	MEDIUMP vec4 bindNormal = vec4(inNormal, 0);
	MEDIUMP vec4 skinNormal = vec4(bindNormal.xyz, 0) * BoneToLocal;
	skinNormal.xyz = normalize(skinNormal.xyz);
	
	gl_Position = projPos;

#ifdef _SDWPASS
	v_position = gl_Position;
#else
    v_normal 	= skinNormal;
	v_texcoord = vec2((in_texcoord.x/255.0)*vc_ins_vec4_texture_params.x, (in_texcoord.y/255.0)*vc_ins_vec4_texture_params.y);
	
	MEDIUMP float vNdotL = 0.0;
	
	MEDIUMP vec3 vLight0Dir = normalize(vc_scn_vec4_light0_dir.xyz);
	LOWP vec3 lighting = vec3(0.0, 0.0, 0.0);
	if (vc_scn_vec4_light0_dir.w > 0.0)
	{
		MEDIUMP float NdotL0 = dot(v_normal.xyz, -vLight0Dir);
		NdotL0 = min(max(NdotL0, 0.0), 1.0);
		lighting += vc_scn_vec4_light0_dir.w * NdotL0 * vc_scn_vec4_light0_col.xyz;
		vNdotL += NdotL0;
	}
	
	if (vc_scn_vec4_light1_dir.w > 0.0)
	{
		MEDIUMP vec3 vLight1Dir = -normalize(vc_scn_vec4_light1_dir.xyz);
		float NdotL1 = dot(v_normal.xyz, vLight1Dir);
		NdotL1 = min(max(NdotL1, 0.0), 1.0);
		lighting += vc_scn_vec4_light1_dir.w * NdotL1 * vc_scn_vec4_light1_col.xyz;
		vNdotL += NdotL1;
	}
	
	if (vc_scn_vec4_light2_dir.w > 0.0)
	{
		MEDIUMP vec3 vLight2Dir = -normalize(vc_scn_vec4_light2_dir.xyz);
		float NdotL2 = dot(v_normal.xyz, vLight2Dir);
		NdotL2 = min(max(NdotL2, 0.0), 1.0);
		lighting += vc_scn_vec4_light2_dir.w * NdotL2 * vc_scn_vec4_light2_col.xyz;
		vNdotL += NdotL2;
	}
	
	if (vc_scn_vec4_light3_dir.w > 0.0)
	{
		vec3 vLight3Dir = -normalize(vc_scn_vec4_light3_dir.xyz);
		float NdotL3 = dot(v_normal.xyz, vLight3Dir);
		NdotL3 = min(max(NdotL3, 0.0), 1.0);
		lighting += vc_scn_vec4_light3_dir.w * NdotL3 * vc_scn_vec4_light3_col.xyz;
		vNdotL += NdotL3;
	}
	
	//<Clamp accumulated light contribution and calculate overall lighting/shading>
	vNdotL = clamp(vNdotL, 0.0, 1.0);
	LOWP vec3 shading = vc_scn_vec4_ambient_colour.xyz + lighting;
	v_lighting = vec4(vc_ins_vec4_custom1.xyz * shading, vc_ins_vec4_custom1.w);
	//</>
	
	//<Extract view position from matrix>
	MEDIUMP vec4 vd = vec4(vc_scn_mat4_view[3].xyz, 0.0);
	MEDIUMP vec4 camPos = vec4(-vd.xyz, 0.0) * vc_scn_mat4_view;
	MEDIUMP vec3 viewVec = normalize(skinPos.xyz - camPos.xyz);
	MEDIUMP float vNdotV = dot(-skinNormal.xyz, viewVec.xyz);
	//</>

	//<Calculate NdotV for specular contribution>
	MEDIUMP vec3 r = normalize(2.0 * dot(vLight0Dir, v_normal.xyz) * v_normal.xyz - vLight0Dir);
    MEDIUMP float dotProduct = dot(r, viewVec);
    vNdotV = 1.0 * max(pow(dotProduct, vc_ins_vec4_custom2.x), 0.0);
	v_specular.xyz = vc_scn_vec4_light0_col.xyz * vNdotV * vc_ins_vec4_custom2.y;
	//</>
	
	//Calculate NdotL for directional lighting>
	vNdotL = dot(v_normal.xyz, vLight0Dir);
	vNdotL = clamp(vNdotL, 0.0, 1.0);
	//</>
	
	//<Fogging>
	LOWP float depth = clamp((length(-viewPos.xyz) - vc_scn_vec4_fog_parameters.x) / vc_scn_vec4_fog_parameters.y, 0.0, 1.0);
	v_fog = vec4(vc_scn_vec4_fog_colour.xyz, depth);
	//</>
#endif
}