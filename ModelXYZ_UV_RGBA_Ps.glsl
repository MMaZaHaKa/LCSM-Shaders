#ifdef _SDWPASS
VARYING MEDIUMP vec4 v_position;
#else
VARYING MEDIUMP vec2 v_texcoord;
VARYING LOWP vec4 v_lighting;
VARYING LOWP vec4 v_fog;
#endif

#ifdef _TEX
UNIFORM LOWP sampler2D tex_sampler0;
#endif
UNIFORM LOWP vec4 fc_ins_vec4_custom4;

#ifdef _HIGHLIGHT
UNIFORM LOWP vec4 fc_ins_vec4_custom5;
#endif
void main()
{
#ifdef _SDWPASS
	MEDIUMP float d = v_position.z / v_position.w;
	gl_FragColor = vec4(d, d, d, 1.0);
#else
#ifdef _TEX
	LOWP vec4 tex = TEX2D(tex_sampler0, v_texcoord);
	#ifdef _ALPHATEST
	if (tex.w < 0.1)
		discard;
	#endif
	LOWP vec4 shading = tex.xyzw * v_lighting;
#else
	LOWP vec4 shading = v_lighting;
#endif
	gl_FragColor.xyz = mix(shading.xyz, v_fog.xyz, v_fog.w);
	gl_FragColor.w = shading.w;
	//gl_FragColor.xyz += fc_ins_vec4_custom4.xyz * 0.5;
	
	#ifdef _HIGHLIGHT
	gl_FragColor.xyzw += fc_ins_vec4_custom4.xyzw;
	#endif
#endif
}