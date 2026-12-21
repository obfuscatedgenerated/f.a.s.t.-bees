shader_type canvas_item;

uniform float vignette_strength : hint_range(0.0, 1.0) = 0.6;
uniform float vignette_radius : hint_range(0.0, 1.5) = 0.8;
uniform float vignette_softness : hint_range(0.01, 1.0) = 0.5;
uniform vec4 vignette_color : source_color = vec4(0.15, 0.08, 0.0, 1.0);

void fragment() {
	vec2 centred_uv = UV - vec2(0.5);
	float distance_from_centre = length(centred_uv);
	float vignette_amount = smoothstep(vignette_radius - vignette_softness, vignette_radius, distance_from_centre);
	COLOR = vec4(vignette_color.rgb, vignette_amount * vignette_strength);
}
