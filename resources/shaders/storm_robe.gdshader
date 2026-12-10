shader_type canvas_item;

// Yellow robe for the storm wizard (T-0161). The base sprite is purple and a
// multiply `modulate` can only darken it, so the variant wears a material that
// rewrites the hue of the violet band into yellow while keeping each pixel's
// saturation and value: the folds, the shading and the outlines survive.
// Applied only to `scenes/enemies/electric_wizard.tscn`: the purple wizard and
// the other variants never load it.
// Skin and staff sit outside the band and pass through untouched.

// Hue window of the robe (0.58 blue-violet .. 0.88 magenta-violet).
uniform float robe_hue_min : hint_range(0.0, 1.0) = 0.58;
uniform float robe_hue_max : hint_range(0.0, 1.0) = 0.88;
// Yellow end of the window: orange-yellow in the shadows, lime-yellow in the
// light, so the robe keeps the sprite's own light-to-dark ordering.
uniform float robe_hue_low : hint_range(0.0, 1.0) = 0.09;
uniform float robe_hue_high : hint_range(0.0, 1.0) = 0.16;
// Violet pixels are usually quite saturated; the boost keeps the robe electric.
uniform float robe_saturation : hint_range(0.5, 2.0) = 1.2;
// Grey and near-black pixels (outlines, staff wood) keep their colour.
uniform float robe_min_saturation : hint_range(0.0, 1.0) = 0.18;

vec3 rgb_to_hsv(vec3 c) {
	vec4 k = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, k.wz), vec4(c.gb, k.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	float e = 1.0e-10;
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)), d / (q.x + e), q.x);
}

vec3 hsv_to_rgb(vec3 c) {
	vec4 k = vec4(1.0, 2.0 / 3.0, 1.0 / 3.0, 3.0);
	vec3 p = abs(fract(c.xxx + k.xyz) * 6.0 - k.www);
	return c.z * mix(k.xxx, clamp(p - k.xxx, 0.0, 1.0), c.y);
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 hsv = rgb_to_hsv(tex.rgb);
	float band = smoothstep(robe_hue_min, robe_hue_min + 0.06, hsv.x)
		* (1.0 - smoothstep(robe_hue_max - 0.06, robe_hue_max, hsv.x));
	float colourful = smoothstep(robe_min_saturation, robe_min_saturation + 0.2, hsv.y);
	float mask = band * colourful;
	float t = clamp((hsv.x - robe_hue_min) / max(robe_hue_max - robe_hue_min, 0.001), 0.0, 1.0);
	hsv.x = mix(hsv.x, mix(robe_hue_low, robe_hue_high, t), mask);
	hsv.y = clamp(mix(hsv.y, hsv.y * robe_saturation, mask), 0.0, 1.0);
	// Keep the modulated colour on top: the hit flash still tints the sprite.
	COLOR = vec4(hsv_to_rgb(hsv), tex.a) * COLOR;
}
