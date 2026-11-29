shader_type canvas_item;

uniform vec4 sand_color : source_color;
uniform sampler2D container_mask;
uniform sampler2D previous_state_texture;

const vec2 ABOVE = vec2(0, -1);
const vec2 ABOVE_LEFT = vec2(-1, -1);
const vec2 ABOVE_RIGHT = vec2(1, -1);
const vec2 BELOW = vec2(0, 1);
const vec2 BELOW_LEFT = vec2(-1, 1);
const vec2 BELOW_RIGHT = vec2(1, 1);

bool is_out_of_bounds(vec2 uv){
	if (texture(container_mask, uv).r == 1.0){
		return false;
	} else{
		return true;
	}
}

bool has_sand(vec2 uv){
	if (texture(previous_state_texture, uv + ABOVE) == sand_color){
		return true;
	} else{
		return false;
	}
}

bool can_sand_fall(vec2 uv){
	if (!has_sand(uv + BELOW))
		return true;
	else if (!has_sand(uv + BELOW_LEFT))
		return true;
	else if (!has_sand(uv + BELOW_RIGHT))
		return true;
	else
		return false;
}

vec2 get_new_sand_uv(vec2 uv){
	if (!has_sand(uv + BELOW))
		return uv + BELOW;
	else if (!has_sand(uv + BELOW_LEFT))
		return uv + BELOW_LEFT;
	else if (!has_sand(uv + BELOW_RIGHT))
		return uv + BELOW_RIGHT;
	else
		return uv;
}

void fragment(){
	vec4 final_color;
	if (is_out_of_bounds(UV)){
		final_color = vec4(0);
	} 
	COLOR = final_color;
}

vec4 simulate(vec2 uv){
	vec4 new_color;
	// Case 1: EMPTY -> CHECK_IF_ABOVE_CAN_MOVE_DOWN -> MOVE_DOWN_AND_SET_SAND
	// Case 2: SAND -> CHECK_IF_BELOW_CAN_MOVE_DOWN -> SET_EMPTY
	return new_color;
}