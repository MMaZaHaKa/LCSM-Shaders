ATTRIBUTE HIGHP vec3 in_position;
ATTRIBUTE HIGHP vec2 in_texcoord;
ATTRIBUTE HIGHP vec4 in_colour;

VARYING HIGHP vec4 v_colour;
VARYING HIGHP vec2 v_texcoord;

UNIFORM HIGHP vec4 vc_scn_vec4_screen_dimensions;

void main()
{
    float x = in_position.x;
    x /= vc_scn_vec4_screen_dimensions.z;
    x = (x*2.0) - 1.0;

    float y = in_position.y;
    y /= vc_scn_vec4_screen_dimensions.w;
#ifdef _OPENGLES
    y = ((1.0-y)*2.0) - 1.0;
#else
    y = (y*2.0) - 1.0;
#endif
    
    const float invP = 1.0 / 32767.0;
    float z = 1.0 - (in_position.z * invP);

    gl_Position = vec4(x, y, z, 1.0);
    
    v_colour = in_colour/vec4(255.0,255.0,255.0,255.0);
	v_texcoord 	= in_texcoord.xy/vec2(65535.0,65535.0);
}