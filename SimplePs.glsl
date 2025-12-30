VARYING HIGHP vec4 v_colour;
VARYING HIGHP vec4 v_normal;

void main()
{
    gl_FragColor = vec4(v_colour.x, v_colour.y, v_colour.z, v_colour.w);
}