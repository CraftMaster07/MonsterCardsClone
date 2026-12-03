shader_type canvas_item;

uniform float node_size = 1.0;

void fragment() {
	if (distance(UV, vec2(0.5) * node_size) < (node_size * 0.5)) {
		COLOR.a = 1.0;
	} else {
		COLOR.a = 0.0;
	}
}
