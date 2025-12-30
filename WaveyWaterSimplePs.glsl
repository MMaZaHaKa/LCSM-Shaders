VARYING MEDIUMP vec2 v_texcoord;
VARYING HIGHP vec4 v_lighting;
VARYING HIGHP vec4 v_fog;
VARYING HIGHP vec3 v_specular;

#ifdef _TEX
UNIFORM HIGHP sampler2D tex_sampler0;
#endif

void main()
{	
	LOWP vec4 shading = v_lighting;
	HIGHP vec3 specular = v_specular;

#ifdef _TEX
    LOWP vec4 tex = TEX2D(tex_sampler0, v_texcoord);
	#ifdef _ALPHATEST
	if (tex.w < 0.1)
		discard;
	#endif
	shading *= tex.xyzw;
	specular *= tex.r; // grey scale texture
#endif

	gl_FragColor.xyz = mix(shading.xyz, v_fog.xyz, v_fog.w) + specular;
	gl_FragColor.w = shading.w;
}
