ATTRIBUTE HIGHP vec3 in_position;
ATTRIBUTE HIGHP vec2 in_texcoord;
ATTRIBUTE HIGHP vec3 in_normal;

VARYING MEDIUMP vec2 v_texcoord;
VARYING HIGHP vec4 v_lighting;
VARYING HIGHP vec4 v_fog;
VARYING HIGHP vec3 v_specular;

UNIFORM HIGHP mat4 vc_scn_mat4_view;
UNIFORM HIGHP mat4 vc_scn_mat4_projection;

UNIFORM HIGHP vec4 vc_ins_vec4_custom0; // colour
UNIFORM HIGHP vec4 vc_ins_vec4_custom1; // ambient near
UNIFORM HIGHP vec4 vc_scn_vec4_ambient_colour; // ambient far
UNIFORM HIGHP vec4 vc_ins_vec4_custom2; // ambient blend params (XY), saturate(Z)
UNIFORM HIGHP vec4 vc_ins_vec4_custom3; // normal blend params (XY)
UNIFORM HIGHP vec4 vc_ins_vec4_custom4; // spec power, spec inten, specular blend params (ZW)

UNIFORM MEDIUMP vec4 vc_scn_vec4_light0_dir;
UNIFORM HIGHP vec4 vc_scn_vec4_light0_col;

UNIFORM HIGHP vec4 vc_scn_vec4_fog_colour;
UNIFORM HIGHP vec4 vc_scn_vec4_fog_parameters;

void main()
{
	v_texcoord = in_texcoord;

	vec4 worldPos = vec4(in_position.xyz, 1.0);
	vec4 viewPos = vc_scn_mat4_view * worldPos;
	gl_Position = vc_scn_mat4_projection * viewPos;
	
	//<Calculate fog>
	LOWP float D = length(-viewPos.xyz);
	LOWP float depth = clamp((D - vc_scn_vec4_fog_parameters.x) / vc_scn_vec4_fog_parameters.y, 0.0, 1.0);
	v_fog = vec4(vc_scn_vec4_fog_colour.xyz, depth);
	//</>


	MEDIUMP float normalBlend = (D-vc_ins_vec4_custom3.x) / (vc_ins_vec4_custom3.y-vc_ins_vec4_custom3.x);
	normalBlend = clamp(normalBlend, 0.0, 1.0);
	MEDIUMP vec3 N = mix(in_normal, vec3(0.0, 0.0, 1), normalBlend);

	MEDIUMP vec3 L0 = normalize(vc_scn_vec4_light0_dir.xyz);
	MEDIUMP float NdotL0 = clamp(dot(N, L0), 0.0, 1.0);
	MEDIUMP vec3 lighting = (vc_scn_vec4_light0_dir.w * NdotL0 * vc_scn_vec4_light0_col.xyz);

	//<Clamp accumulated light contribution and calculate overall lighting/shading>
	float ambientBlend = clamp((D-vc_ins_vec4_custom2.x)/(vc_ins_vec4_custom2.y-vc_ins_vec4_custom2.x), 0.0, 1.0);
	LOWP vec3 ambient = mix(vc_ins_vec4_custom1.rgb, vc_scn_vec4_ambient_colour.rgb, ambientBlend) * vc_ins_vec4_custom2.w;
	LOWP vec3 shading = mix(ambient + lighting, vec3(1.0, 1.0, 1.0), vc_ins_vec4_custom2.z);
	v_lighting = vec4(vc_ins_vec4_custom0.xyz * shading, vc_ins_vec4_custom0.w);
	//</>
	
	//<Extract view position from matrix>
	MEDIUMP vec4 vd = vec4(vc_scn_mat4_view[3].xyz, 0.0);
	MEDIUMP vec4 camPos = vec4(-vd.xyz, 0.0) * vc_scn_mat4_view;
	MEDIUMP vec3 V = normalize(worldPos.xyz - camPos.xyz);
	//</>

	//<Calculate NdotV for specular contribution>
	MEDIUMP vec3 R = normalize(2.0 * NdotL0 * N - L0);
    MEDIUMP float RdotV = dot(R, V);
    MEDIUMP float NdotV = 1.0 * max(pow(RdotV, vc_ins_vec4_custom4.x), 0.0);
	v_specular = vc_scn_vec4_light0_col.xyz * NdotV * vc_ins_vec4_custom4.y;
	v_specular *= clamp((D-vc_ins_vec4_custom4.z)/(vc_ins_vec4_custom4.w-vc_ins_vec4_custom4.z), 0.0, 1.0);
	//</>
}