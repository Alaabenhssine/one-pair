shader_type canvas_item;
uniform int palette = 1;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float green = smoothstep(0.0, 0.15, c.g - c.r) * smoothstep(0.0, 0.12, c.g - c.b);
	if (palette == 1) {
		vec3 sea = vec3(c.r * 0.88, c.g * 1.02, min(1.0, c.b * 1.18 + 0.06));
		c.rgb = mix(c.rgb, sea, green * 0.85);
	} else if (palette == 2) {
		vec3 night = c.rgb * vec3(0.70, 0.69, 0.90) + vec3(0.025, 0.02, 0.055);
		c.rgb = mix(c.rgb, night, 0.65);
	}
	if (palette == 3) { c.rgb = mix(c.rgb, c.rgb * vec3(1.08,0.93,0.79) + vec3(0.035,0.015,0.0),0.55); }
	if (palette == 4) { c.rgb = mix(c.rgb, c.rgb * vec3(1.09,0.88,0.80) + vec3(0.045,0.025,0.015),0.72); }
	if (palette == 5) { c.rgb = mix(c.rgb, c.rgb * vec3(0.73,0.91,0.81) + vec3(0.015,0.035,0.04),0.68); }
	// 0.26.0 palettes. Greens are re-tinted most so platforms stay readable.
	if (palette == 6) { vec3 blossom = c.rgb * vec3(1.10, 0.86, 0.94) + vec3(0.06, 0.02, 0.05); c.rgb = mix(c.rgb, mix(blossom, vec3(0.97, 0.72, 0.82) * c.rgb * 1.25, green * 0.8), 0.7); }
	if (palette == 7) { vec3 fall = c.rgb * vec3(1.12, 0.90, 0.70) + vec3(0.05, 0.02, 0.0); c.rgb = mix(c.rgb, mix(fall, vec3(0.95, 0.55, 0.22) * (c.r + c.g + c.b) * 0.55, green * 0.85), 0.75); }
	if (palette == 8) { float l = dot(c.rgb, vec3(0.3, 0.55, 0.15)); vec3 snow = mix(vec3(l), vec3(0.92, 0.96, 1.0), 0.35) * vec3(0.96, 1.0, 1.08) + vec3(0.05); c.rgb = mix(c.rgb, snow, 0.72); }
	if (palette == 9) { vec3 candy = c.rgb * vec3(0.90, 0.86, 1.14) + vec3(0.05, 0.04, 0.10); c.rgb = mix(c.rgb, mix(candy, vec3(0.62, 0.86, 0.95) * c.rgb * 1.3, green * 0.8), 0.75); }
	COLOR = c;
}
