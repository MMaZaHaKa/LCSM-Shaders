ATTRIBUTE HIGHP vec3 in_position;

UNIFORM HIGHP vec4 u_vec4_position;
UNIFORM HIGHP vec4 u_vec4_scale;
UNIFORM HIGHP mat4 u_mat4_view_proj;

void main()
{
	gl_Position = u_mat4_view_proj * vec4(u_vec4_position.xyz + (in_position.xyz * u_vec4_scale.xyz), 1.0);
}