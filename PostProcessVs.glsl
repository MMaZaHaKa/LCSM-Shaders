ATTRIBUTE HIGHP vec2 in_position;
ATTRIBUTE HIGHP vec2 in_texcoord;

VARYING HIGHP vec2 v_texcoord;

void main()
{
    gl_Position = vec4(in_position.x, in_position.y, 0.0, 1.0);
    v_texcoord = in_texcoord;
}