shader_type canvas_item;

void fragment() {
	// Called for every pixel the material is visible on.
	vec4 tex_color = texture(TEXTURE, UV);
	COLOR = tex_color / 2.0 + vec4(0.2, 0.5, 0.5, 0.0);
}