shader_type canvas_item;

render_mode unshaded, blend_add;

uniform sampler2D scrTexture: hint_screen_texture;

void fragment() {
	vec4 pxCol = texture(scrTexture, SCREEN_UV);
	
	ivec2 scrSize = textureSize(scrTexture, 0);
	
	float rad = 0.3;
	float fullRad = 0.02;
	
	float okrujnost = pow(((SCREEN_UV.x) - 0.5) * (float(scrSize.x) / float(scrSize.y)), 2.0) + pow((SCREEN_UV.y - 0.5), 2.0);
	
	if (okrujnost <= rad) {
		float opacityMod = min(1.0, (rad - okrujnost) / (rad - fullRad));
		
		COLOR = vec4(sin(SCREEN_UV.x), sin(SCREEN_UV.y), sin(SCREEN_UV.x + SCREEN_UV.y), opacityMod * 0.07);
	}
}