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

#ifdef _TEX
UNIFORM LOWP sampler2D tex_sampler0;
#endif
UNIFORM HIGHP vec4 fc_ins_vec4_custom4;
#ifdef _HIGHLIGHT
UNIFORM LOWP vec4 fc_ins_vec4_custom5;
#endif

#ifdef _ENVMAP
UNIFORM LOWP sampler2D tex_sampler1;

UNIFORM MEDIUMP vec4 fc_ins_vec4_custom1;
UNIFORM MEDIUMP vec4 fc_ins_vec4_custom2;
UNIFORM MEDIUMP vec4 fc_ins_vec4_custom6;
UNIFORM MEDIUMP vec4 fc_ins_vec4_custom7;
#endif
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
#endif

#ifdef _ENVMAP
	LOWP vec4 envtex = TEX2D(tex_sampler1, v_envMapCoords);
	MEDIUMP float fresnel = mix(fc_ins_vec4_custom1.w, fc_ins_vec4_custom1.w * 2.0, v_NdotV);
	
	LOWP vec3 skyColour = mix(fc_ins_vec4_custom6.xyz, fc_ins_vec4_custom7.xyz, envtex.y);
	LOWP vec3 envOut = mix(envtex.xxx, skyColour.xyz, envtex.z);
	fresnel = pow(v_NdotV * fc_ins_vec4_custom1.y, fc_ins_vec4_custom1.x);
	fresnel = clamp(fresnel * fc_ins_vec4_custom1.z, 0.0, 1.0);
	MEDIUMP float reflectivity = v_lightingCont * mix(fc_ins_vec4_custom2.x*fc_ins_vec4_custom1.w, fc_ins_vec4_custom2.y*fc_ins_vec4_custom1.w, fresnel);
	
	MEDIUMP float opacity = mix(fc_ins_vec4_custom2.z*v_lighting.w, fc_ins_vec4_custom2.w*v_lighting.w, fresnel);
	
	#ifdef _TEX
	LOWP vec4 shading = (tex.xyzw * v_lighting) + vec4(reflectivity * envOut.xyz, 0.0);
	gl_FragColor.w = tex.w * opacity;
	#else
	LOWP vec4 shading = v_lighting + vec4(reflectivity * envOut.xyz, 0.0);
	gl_FragColor.w = opacity;
	#endif
#else
	#ifdef _TEX
	LOWP vec4 shading = tex.xyzw * v_lighting;
	#else
	LOWP vec4 shading = v_lighting;
	#endif
	gl_FragColor.w = shading.w;
#endif
	
	gl_FragColor.xyz = mix(shading.xyz, v_fog.xyz, v_fog.w);
	//gl_FragColor.xyz += fc_ins_vec4_custom4.xyz * 0.5;
	
	#ifdef _HIGHLIGHT
	gl_FragColor.xyzw += fc_ins_vec4_custom4.xyzw;
	#endif
	
#endif
}