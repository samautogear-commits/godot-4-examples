extends Node3D
# A small sea with waves, sparkle, and foam around the rocks.

const WATER := "
shader_type spatial;
render_mode cull_disabled;

uniform vec3 deep : source_color = vec3(0.01, 0.10, 0.20);
uniform vec3 shallow : source_color = vec3(0.05, 0.42, 0.48);
uniform float wave_height = 0.12;
uniform vec3 rocks[8];      // x, z and size of each rock
uniform int rock_count = 0;
varying vec2 place;

float dots(vec2 p) {
	vec3 a = fract(vec3(p.x, p.y, p.x) * 0.1031);
	a += dot(a, a.yzx + 33.33);
	return fract((a.x + a.y) * a.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(dots(i), dots(i + vec2(1.0, 0.0)), f.x),
		mix(dots(i + vec2(0.0, 1.0)), dots(i + vec2(1.0, 1.0)), f.x), f.y);
}

float wave(vec2 p) {
	return sin(p.x * 0.9 + TIME * 1.3) * 0.5 + sin(p.y * 1.3 - TIME + p.x * 0.4) * 0.5
		+ noise(p * 1.7 + TIME * 0.5) * 0.7;
}

void vertex() {
	place = VERTEX.xz;
	VERTEX.y += wave(place) * wave_height;
	float e = 0.1;
	float dx = wave(place + vec2(e, 0.0)) - wave(place - vec2(e, 0.0));
	float dz = wave(place + vec2(0.0, e)) - wave(place - vec2(0.0, e));
	NORMAL = normalize(vec3(-dx * wave_height, 2.0 * e, -dz * wave_height));
}

void fragment() {
	float w = noise(place * 3.0 + TIME * 0.4) * 0.6 + noise(place * 7.0 - TIME * 0.6) * 0.4;
	vec3 color = mix(deep, shallow, w * 0.7);
	for (int i = 0; i < rock_count; i++) {
		float edge = distance(place, rocks[i].xy) - rocks[i].z;
		color = mix(color, shallow * 1.3, smoothstep(1.4, 0.0, edge) * 0.7);
		float foam = smoothstep(0.35, 0.0, edge + 0.3 * noise(place * 6.0 + TIME * 0.7) - 0.1);
		color = mix(color, vec3(0.92, 0.97, 1.0), foam);
	}
	ALBEDO = color;
	ROUGHNESS = 0.12;
	SPECULAR = 0.6;
	EMISSION = vec3(0.35) * smoothstep(0.78, 0.9, w);
}
"

func _ready() -> void:
	var shader := Shader.new()
	shader.code = WATER
	var material := ShaderMaterial.new()
	material.shader = shader

	var plane := PlaneMesh.new()
	plane.size = Vector2(24, 24)
	plane.subdivide_width = 120   # waves need points to move
	plane.subdivide_depth = 120
	var sea := MeshInstance3D.new()
	sea.mesh = plane
	sea.material_override = material
	add_child(sea)

	# x, z and size of each rock. The water gets the same numbers.
	var rocks := PackedVector3Array([Vector3(-2, 0, 1.0), Vector3(1.6, -1.5, 0.7), Vector3(2.4, 1.6, 0.5)])
	for r in rocks:
		var ball := SphereMesh.new()
		ball.radius = r.z
		ball.height = r.z * 2.0
		var stone := StandardMaterial3D.new()
		stone.albedo_color = Color(0.36, 0.33, 0.31)
		var rock := MeshInstance3D.new()
		rock.mesh = ball
		rock.material_override = stone
		rock.position = Vector3(r.x, 0.05, r.y)
		add_child(rock)
	var count := rocks.size()
	rocks.resize(8)
	material.set_shader_parameter("rocks", rocks)
	material.set_shader_parameter("rock_count", count)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 150, 0)
	add_child(sun)
