VARYING HIGHP vec2 v_texcoord;
VARYING HIGHP vec4 v_fog;
VARYING LOWP vec4 v_lighting;

#ifdef _TEX
UNIFORM HIGHP sampler2D tex_sampler0;
#endif

void main()
{	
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
	gl_FragColor.w = 1.0;
}
