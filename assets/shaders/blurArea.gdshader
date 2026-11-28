shader_type canvas_item;

uniform sampler2D scrTexture: hint_screen_texture;

uniform int blurRad = 5;

void fragment() {
	vec4 px = texture(scrTexture, SCREEN_UV); // vec4 цвет возвраащет rgba
	ivec2 size = textureSize(scrTexture, 0); // (X, Y)
	
	float uvXstep = 1.0 / float(size.x); // Сколько занимает пиксель в UV
	float uvYstep = 1.0 / float(size.y);
	
	vec4 accumulateCol = vec4(0.0, 0.0, 0.0, 0.0);
	float counter = 0.0;
	
	for (int offsetXuv = -blurRad; offsetXuv <= blurRad; offsetXuv++) {
		for (int offsetYuv = -blurRad; offsetYuv <= blurRad; offsetYuv++) {
			vec4 currPxCol = texture(scrTexture, SCREEN_UV + vec2(float(offsetXuv) * uvXstep, float(offsetYuv) * uvYstep));
			
			accumulateCol += currPxCol;
			counter += 1.0;
		}
	}
	
	vec4 meanCol = accumulateCol / counter;
	
	COLOR = vec4(meanCol.rgb * 3.65, 1.0);
}