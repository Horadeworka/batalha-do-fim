shader_type canvas_item;

uniform sampler2D grass : source_color, filter_linear, repeat_enable;
uniform sampler2D dry_grass : source_color, filter_linear, repeat_enable;
uniform vec2 field_size = vec2(1070.0, 502.0);

void fragment() {
	vec2 ground = UV * field_size;
	float broad = sin(ground.x * 0.011 + sin(ground.y * 0.019));
	float finer = cos(ground.x * 0.022 - ground.y * 0.015);
	float wear = smoothstep(0.0, 0.88, broad * 0.52 + finer * 0.28 + 0.16);
	vec3 green = texture(grass, ground / 82.0).rgb;
	vec4 straw = texture(dry_grass, ground / 112.0 + vec2(0.33, 0.12));
	vec3 color = mix(green, straw.rgb, straw.a * wear * 0.57);
	float shade = smoothstep(0.0, 0.82, length((UV - vec2(0.44, 0.41)) * vec2(1.06, 0.98)));
	color *= mix(vec3(1.04, 1.02, 0.94), vec3(0.65, 0.76, 0.66), shade);
	COLOR = vec4(color, 1.0);
}
