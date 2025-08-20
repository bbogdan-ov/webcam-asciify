precision lowp float;

attribute vec2 in_pos;

varying vec2 uv;

void main() {
	uv = in_pos;
	gl_Position = vec4(in_pos * 2.0 - 1.0, 0.0, 1.0);
}
