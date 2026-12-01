shader_type canvas_item;

varying vec2 local_position;
uniform float filled_y_level;
uniform vec4 fill_color : source_color;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV) * COLOR;
	if (local_position.y >= filled_y_level - 1.0){
		COLOR = fill_color;
	}else{
		COLOR = base;
	}
}
