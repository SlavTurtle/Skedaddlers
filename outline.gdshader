shader_type canvas_item;

uniform vec4 color_inner : source_color = vec4(1.0);
uniform vec4 color_outer : source_color = vec4(1.0);
uniform float width_inner : hint_range(0, 10) = 1.0;
uniform float width_outer : hint_range(0, 10) = 1.0;
uniform int pattern : hint_range(0, 2) = 0; // diamond, circle, square
uniform bool inside = false;
uniform bool add_margins = true; // only useful when inside is false

void vertex() {
	if (add_margins) {
		VERTEX += (UV * 2.0 - 1.0) * (width_inner+width_outer);
	}
}

bool hasContraryNeighbour(vec2 uv, vec2 texture_pixel_size, sampler2D texture) {
	for (float i = -ceil(width_inner+width_outer); i <= ceil(width_inner+width_outer); i++) {
		float x = abs(i) > (width_inner+width_outer) ? (width_inner+width_outer) * sign(i) : i;
		float offset;
		
		if (pattern == 0) {
			offset = (width_inner+width_outer) - abs(x);
		} else if (pattern == 1) {
			offset = floor(sqrt(pow((width_inner+width_outer) + 0.5, 2) - x * x));
		} else if (pattern == 2) {
			offset = (width_inner+width_outer);
		}
		
		for (float j = -ceil(offset); j <= ceil(offset); j++) {
			float y = abs(j) > offset ? offset * sign(j) : j;
			vec2 xy = uv + texture_pixel_size * vec2(x, y);
			
			if ((xy != clamp(xy, vec2(0.0), vec2(1.0)) || texture(texture, xy).a <= 0.0) == inside) {
				return true;
			}
		}
	}
	
	return false;
}

bool hasInnerContraryNeighbour(vec2 uv, vec2 texture_pixel_size, sampler2D texture) {
	for (float i = -ceil(width_inner); i <= ceil(width_inner); i++) {
		float x = abs(i) > (width_inner) ? (width_inner) * sign(i) : i;
		float offset;
		
		if (pattern == 0) {
			offset = (width_inner) - abs(x);
		} else if (pattern == 1) {
			offset = floor(sqrt(pow((width_inner) + 0.5, 2) - x * x));
		} else if (pattern == 2) {
			offset = (width_inner);
		}
		
		for (float j = -ceil(offset); j <= ceil(offset); j++) {
			float y = abs(j) > offset ? offset * sign(j) : j;
			vec2 xy = uv + texture_pixel_size * vec2(x, y);
			
			if ((xy != clamp(xy, vec2(0.0), vec2(1.0)) || texture(texture, xy).a <= 0.0) == inside) {
				return true;
			}
		}
	}
	
	return false;
}

void fragment() {
	vec2 uv = UV;
	
	if (add_margins) {
		vec2 texture_pixel_size = vec2(1.0) / (vec2(1.0) / TEXTURE_PIXEL_SIZE + vec2((width_inner+width_outer) * 2.0));
		
		uv = (uv - texture_pixel_size * (width_inner+width_outer)) * TEXTURE_PIXEL_SIZE / texture_pixel_size;
		
		if (uv != clamp(uv, vec2(0.0), vec2(1.0))) {
			COLOR.a = 0.0;
		} else {
			COLOR = texture(TEXTURE, uv);
		}
	} else {
		COLOR = texture(TEXTURE, uv);
	}
	
	if ((COLOR.a > 0.0) == inside && hasInnerContraryNeighbour(uv, TEXTURE_PIXEL_SIZE, TEXTURE)) {
		COLOR.rgb = inside ? mix(COLOR.rgb, color_inner.rgb, color_inner.a) : color_inner.rgb;
		COLOR.a += (1.0 - COLOR.a) * color_inner.a;
	}
	
	if ((COLOR.a > 0.0) == inside && hasContraryNeighbour(uv, TEXTURE_PIXEL_SIZE, TEXTURE)) {
		COLOR.rgb = inside ? mix(COLOR.rgb, color_outer.rgb, color_outer.a) : color_outer.rgb;
		COLOR.a += (1.0 - COLOR.a) * color_outer.a;
	}
	
}