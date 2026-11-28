shader_type canvas_item;

uniform float light_strength : hint_range(0.0, 1.0) = 0.25;

void fragment() {
    COLOR = texture(TEXTURE, UV) * COLOR;
}

void light() {
    LIGHT.rgb = LIGHT_COLOR.rgb * COLOR.rgb * LIGHT_ENERGY * light_strength;
	LIGHT.a = LIGHT_COLOR.a;
}