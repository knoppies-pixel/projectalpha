shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, world_vertex_coords;

uniform vec4 dust_color : source_color = vec4(0.65, 0.78, 1.0, 1.0);
uniform float brightness : hint_range(0.0, 2.0) = 0.6;
// Edge length of the cloud that travels with the camera, in metres.
uniform float cloud_size : hint_range(20.0, 600.0) = 170.0;
// Streak length as seconds of travel.
uniform float streak_seconds : hint_range(0.0, 0.2) = 0.03;
// Motes nearer than this would appear inside the cockpit.
uniform float near_fade : hint_range(0.0, 20.0) = 5.0;

instance uniform vec3 ship_velocity = vec3(0.0);

varying float fade;

void vertex() {
	vec3 offset = (fract(VERTEX - CAMERA_POSITION_WORLD / cloud_size) - 0.5) * cloud_size;
	float distance_to_camera = length(offset);
	fade = 1.0 - smoothstep(0.25, 0.5, distance_to_camera / cloud_size);
	fade *= smoothstep(near_fade * 0.5, near_fade, distance_to_camera);
	// The constant keeps motes visible as specks when the ship is stopped.
	offset += (ship_velocity * streak_seconds + vec3(0.0, 0.08, 0.0)) * UV.x;
	VERTEX = CAMERA_POSITION_WORLD + offset;
}

void fragment() {
	ALBEDO = dust_color.rgb * brightness * fade;
}
