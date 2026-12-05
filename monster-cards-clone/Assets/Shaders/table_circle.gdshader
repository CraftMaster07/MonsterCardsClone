shader_type canvas_item;

uniform float node_size = 1.0;

void fragment() {
	float d = distance(UV, vec2(0.5) * node_size);
	if (d < (node_size * 0.495)) {
		COLOR.a = 1.0;
	} else if (d < ((node_size * 0.5))) {
		COLOR = vec4(0, 0, 0, 1);
	} else {
		COLOR.a = 0.0;
	}
}
