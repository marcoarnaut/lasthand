
shader_type canvas_item;

render_mode unshaded, blend_add;

uniform vec4 emissionCol = vec4(1.0, 0.85, 0.65, 1.0);
uniform float emissionSila = 1.0;

void fragment() {
    vec4 pxCol = texture(TEXTURE, UV);
	
	COLOR.rgb = pxCol.rgb * emissionCol.rgb * emissionSila;
	COLOR.a = pxCol.a * emissionCol.a;
}
