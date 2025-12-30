#ifndef _SDWPASS
VARYING MEDIUMP vec2 v_texcoord;
VARYING LOWP vec3 v_vertColour;
VARYING LOWP vec4 v_fog;
VARYING MEDIUMP vec4 v_shadowPos;
#else
VARYING MEDIUMP vec4 v_position;
#endif

#ifndef _SDWPASS
#ifdef _TEX
UNIFORM LOWP sampler2D tex_sampler0;
#endif
#ifdef _SDWMAP
UNIFORM LOWP sampler2D tex_sampler1;
UNIFORM HIGHP vec4 fc_ins_vec4_custom5;
#endif
UNIFORM HIGHP vec4 fc_ins_vec4_custom3;
UNIFORM LOWP vec4 fc_ins_vec4_custom4;
UNIFORM LOWP vec4 fc_ins_mat4_custom1;
UNIFORM LOWP vec4 fc_ins_mat4_custom2;

UNIFORM LOWP vec4 fc_scn_vec4_ambient_colour;
UNIFORM LOWP vec4 fc_scn_vec4_emissive_colour;
#endif

void main()
{
#ifdef _SDWPASS
	gl_FragColor = vec4(v_position.zzz, 1.0);
#else

	LOWP vec3 ambient = fc_scn_vec4_ambient_colour.xyz;
	#ifdef _SHOW_SHADOW
	LOWP vec3 sdwCol = vec3(0.0, 0.0, 0.0);
	#endif
#ifdef _SDWMAP
	// do shadow test
	vec3 shadowUVZ = v_shadowPos.xyz / v_shadowPos.w;
	shadowUVZ = (shadowUVZ + 1.0) * 0.5;

#ifdef _USEPOISSON
	float pixelSize = 1.0 / 1024.0;
	vec2 poissonDisk[4];
	poissonDisk[0] = vec2(-0.94201624, -0.39906216) * pixelSize;
	poissonDisk[1] = vec2(0.94558609, -0.76890725) * pixelSize;
	poissonDisk[2] = vec2(-0.094184101, -0.92938870) * pixelSize;
	poissonDisk[3] = vec2(0.34495938, 0.29387760) * pixelSize;
	
	float shadowed = 0.0;
	float sdwMapDepth = 0.0;
	for(int i=0; i<4; ++i)
	{
		sdwMapDepth = TEX2D(tex_sampler1, vec2(shadowUVZ.x + poissonDisk[i].x, shadowUVZ.y + poissonDisk[i].y)).x;
		if(sdwMapDepth < shadowUVZ.z)
		{
			shadowed += 0.25;
			#ifdef _SHOW_SHADOW
			sdwCol.g += 0.25;
			#endif
		}
		#ifdef _SHOW_SHADOW
		else
			sdwCol.r += 0.25;
		#endif
	}
#else
	float sdwMapDepth = TEX2D(tex_sampler1, shadowUVZ.xy).x;
	float shadowed = sdwMapDepth < shadowUVZ.z ? 1.0 : 0.0;
#endif


	//[OPTIM_TODO] : Move this to vertex shader so don't suffer dependant read
	vec2 vec = vec2(shadowUVZ.xy - vec2(fc_ins_vec4_custom5.x, fc_ins_vec4_custom5.y));
    // Since UV values fall in the range 0.0 to 1.0, the distance should be scaled to fit the range 0.0 to 1.0.
    // - This can be done by multiplying the distance by approximately 1.41 (root 2)
    float dist = length(vec) * 1.414213;
	float fade = clamp((fc_ins_vec4_custom5.z - dist) / (fc_ins_vec4_custom5.z - fc_ins_vec4_custom5.w), 0.0, 1.0);

	LOWP float shadow = mix(1.0, fc_ins_vec4_custom3.y, shadowed);
	ambient *= mix(shadow, 1.0, fade);
#endif

	#ifdef _LIGHTING_TEST
	LOWP vec3 vertCol = v_vertColour.xyz;

	vertCol.xyz = ((vertCol.xyz - 0.5) * max(fc_ins_mat4_custom1.x, 0.0)) + 0.5; //Contrast
	vertCol.xyz += fc_ins_mat4_custom1.y; //Brightness
	vertCol.xyz = max(vertCol.xyz, vec3(0.0,0.0,0.0));
	
	ambient.xyz = ((ambient.xyz - 0.5) * max(fc_ins_mat4_custom2.x, 0.0)) + 0.5; //Contrast
	ambient.xyz += fc_ins_mat4_custom2.y; //Brightness
	ambient.xyz = max(ambient.xyz, vec3(0.0,0.0,0.0));
	
	vec3 emissive;
	emissive.xyz = ((fc_scn_vec4_emissive_colour.xyz - 0.5) * max(fc_ins_mat4_custom2.z, 0.0)) + 0.5; //Contrast
	emissive.xyz += fc_ins_mat4_custom2.w; //Brightness
	emissive.xyz = max(emissive.xyz, vec3(0.0,0.0,0.0));
	LOWP vec3 lighting = emissive.xyz + (vertCol * ambient);
	#else
	LOWP vec3 lighting = fc_scn_vec4_emissive_colour.xyz + (v_vertColour.xyz * ambient);
	#endif
#ifdef _TEX
	LOWP vec4 tex = TEX2D(tex_sampler0, v_texcoord);
	#ifdef _ALPHATEST
	if (tex.w < 0.1)
		discard;
	#endif
	LOWP vec4 shading = vec4(tex.xyz * lighting, tex.w);
#else
	LOWP vec4 shading = vec4(lighting, 1.0);
#endif
	
	gl_FragColor.xyz = mix(shading.xyz, v_fog.xyz, v_fog.w);

	gl_FragColor.w = shading.w * fc_ins_vec4_custom3.x;
	
	#ifdef _SHOW_AMBIENT
	gl_FragColor.xyz = fc_scn_vec4_ambient_colour.xyz;
	#endif
	#ifdef _SHOW_EMISSIVE
	gl_FragColor.xyz = fc_scn_vec4_emissive_colour.xyz;
	#endif
	#ifdef _SHOW_VERTEX
	gl_FragColor.xyz = v_vertColour.xyz;
	#endif
	#ifdef _SHOW_SHADOW
		#ifdef _SDWMAP
	gl_FragColor.xyz = sdwCol.rgb;
		#else
	gl_FragColor.xyz = vec3(0.0, 0.0, 1.0);
		#endif
	#endif
	#ifdef _COLOUR_BY_BLEND
	gl_FragColor.xyz += fc_ins_vec4_custom4.xyz * 0.5;
	#endif
	
	#ifdef _LIGHTING_TEST
	gl_FragColor.xyz += vec3(0.5, 0.0, 0.5);
	#endif
#endif
}
