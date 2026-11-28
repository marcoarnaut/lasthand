shader_type canvas_item;

render_mode blend_add, unshaded;

uniform sampler2D scrTexture: hint_screen_texture;
instance uniform float opacity = 1.0;

void fragment() {
	vec4 pxCol = texture(scrTexture, SCREEN_UV);
	
	ivec2 size = textureSize(scrTexture, 0);
	
	float uvXstep = 1.0 / float(size.x);
	float uvYstep = 1.0 / float(size.y);
	
	float UVmodier = cos(SCREEN_UV.y) + sin(SCREEN_UV.x);
	
	float modifierG = pow(UVmodier, 2.0);
	float modifierB = pow(UVmodier, 5.0);
	float modifierR = pow(UVmodier, 2.5);
	
	float baseOffset = -5.0;
	
	vec2 offsetForR = vec2(baseOffset * modifierR, baseOffset * modifierR);
	vec4 downLeftPxForR = texture(scrTexture, SCREEN_UV + offsetForR * vec2(uvXstep, uvYstep));
	
	vec2 offsetForG = vec2(baseOffset * modifierG, baseOffset * modifierG);
	vec4 downLeftPxForG = texture(scrTexture, SCREEN_UV + offsetForG * vec2(uvXstep, uvYstep));
	
	vec2 offsetForB = vec2(baseOffset * modifierB, baseOffset * modifierB);
	vec4 downLeftPxForB = texture(scrTexture, SCREEN_UV + offsetForB * vec2(uvXstep, uvYstep));
	
	vec4 overallCol = vec4(downLeftPxForR.r * 2.0, downLeftPxForG.g * 0.1, downLeftPxForB.b * 0.5, 1.0);
	
	COLOR = opacity * overallCol * 0.5;
}