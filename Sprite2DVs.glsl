ATTRIBUTE HIGHP vec4 in_position;
ATTRIBUTE HIGHP vec2 in_texcoord;
ATTRIBUTE HIGHP vec4 in_colour;

VARYING HIGHP vec4 v_colour;
VARYING HIGHP vec2 v_texcoord;

UNIFORM HIGHP vec4 vc_scn_vec4_screen_dimensions;

void main()
{
#ifdef _HUD //TODO: Stick the relevant precomputable bits into UNIFORM HIGHP
	float fRatio = (vc_scn_vec4_screen_dimensions.y / vc_scn_vec4_screen_dimensions.w);
	float hBorder = 0.5 * (vc_scn_vec4_screen_dimensions.x - (vc_scn_vec4_screen_dimensions.z * fRatio));
		
	float x = hBorder + (fRatio * in_position.x);
	#ifdef _HACK
	if (in_position.x < 320.0)
		x = x - hBorder;
	else if (in_position.x > 320.0)
		x = x + hBorder;
	#endif
	
	x = ((x / vc_scn_vec4_screen_dimensions.x)*2.0)-1.0;
#else
	float x = ((float(in_position.x) / vc_scn_vec4_screen_dimensions.z) * vc_scn_vec4_screen_dimensions.x);
	x = ((x / vc_scn_vec4_screen_dimensions.x)*2.0)-1.0;
#endif
    
    float y = ((float(in_position.y) / vc_scn_vec4_screen_dimensions.w) * vc_scn_vec4_screen_dimensions.y);
    y = ((1.0-(y / vc_scn_vec4_screen_dimensions.y))*2.0)-1.0;
    
    gl_Position = vec4(x, y, 0.0, 1.0);
    
    v_colour = in_colour/vec4(255.0,255.0,255.0,255.0);
	v_texcoord 	= in_texcoord.xy/vec2(65535.0,65535.0);
}
