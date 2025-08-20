precision lowp float;

#define TRANSPARENT vec4(0.0)
#define BLACK vec4(0.0, 0.0, 0.0, 1.0)
#define WHITE vec4(1.0)

varying vec2 uv;

uniform vec2 u_resolution;
uniform sampler2D u_texture;
uniform sampler2D u_font_texture;
uniform float u_chars;

float render_char(float idx, vec2 pos) {
	float ratio = u_resolution.x / u_resolution.y;
	vec2 frame = vec2(
		(uv.x * ratio * u_chars + idx) / 256.0,
		(1.0 - uv.y) * u_chars
	);
	vec2 offst = vec2(pos.x / 256.0, pos.y);
	vec2 text_uv = frame - offst;

	float color = texture2D(u_font_texture, text_uv).r;

	// Clip character
	if (text_uv.x < idx / 256.0) return 0.0;
	if (text_uv.x > (idx + 1.0) / 256.0) return 0.0;
	if (text_uv.y < 0.0) return 0.0;
	if (text_uv.y > 1.0) return 0.0;

	return color;
}

// Thanks to https://gist.github.com/Hebali/6ebfc66106459aacee6a9fac029d0115
float detect_edge(vec2 coord) {
	vec4 n[9];
	float w = 1.0 / u_resolution.x;
	float h = 1.0 / u_resolution.y;

	n[0] = texture2D(u_texture, coord + vec2( -w, -h));
	n[1] = texture2D(u_texture, coord + vec2(0.0, -h));
	n[2] = texture2D(u_texture, coord + vec2(  w, -h));
	n[3] = texture2D(u_texture, coord + vec2( -w, 0.0));
	n[4] = texture2D(u_texture, coord);
	n[5] = texture2D(u_texture, coord + vec2(  w, 0.0));
	n[6] = texture2D(u_texture, coord + vec2( -w, h));
	n[7] = texture2D(u_texture, coord + vec2(0.0, h));
	n[8] = texture2D(u_texture, coord + vec2(  w, h));

	vec4 sobel_edge_h = n[2] + (2.0*n[5]) + n[8] - (n[0] + (2.0*n[3]) + n[6]);
	vec4 sobel_edge_v = n[0] + (2.0*n[1]) + n[2] - (n[6] + (2.0*n[7]) + n[8]);
	vec4 sobel = sqrt((sobel_edge_h * sobel_edge_h) + (sobel_edge_v * sobel_edge_v));
	float l = (sobel.r + sobel.g + sobel.b) / 3.0;

	return l;
}

// Generated using ./chars.py
float lookup_char(float lightness) {
	float idx = lightness * 68.0;
	if (idx >= 69.0) {
		return 36.0; // $
	} else if (idx >= 68.0) {
		return 64.0; // @
	} else if (idx >= 67.0) {
		return 66.0; // B
	} else if (idx >= 66.0) {
		return 37.0; // %
	} else if (idx >= 65.0) {
		return 56.0; // 8
	} else if (idx >= 64.0) {
		return 38.0; // &
	} else if (idx >= 63.0) {
		return 87.0; // W
	} else if (idx >= 62.0) {
		return 77.0; // M
	} else if (idx >= 61.0) {
		return 35.0; // #
	} else if (idx >= 60.0) {
		return 42.0; // *
	} else if (idx >= 59.0) {
		return 111.0; // o
	} else if (idx >= 58.0) {
		return 97.0; // a
	} else if (idx >= 57.0) {
		return 104.0; // h
	} else if (idx >= 56.0) {
		return 107.0; // k
	} else if (idx >= 55.0) {
		return 98.0; // b
	} else if (idx >= 54.0) {
		return 100.0; // d
	} else if (idx >= 53.0) {
		return 112.0; // p
	} else if (idx >= 52.0) {
		return 113.0; // q
	} else if (idx >= 51.0) {
		return 119.0; // w
	} else if (idx >= 50.0) {
		return 109.0; // m
	} else if (idx >= 49.0) {
		return 90.0; // Z
	} else if (idx >= 48.0) {
		return 79.0; // O
	} else if (idx >= 47.0) {
		return 48.0; // 0
	} else if (idx >= 46.0) {
		return 81.0; // Q
	} else if (idx >= 45.0) {
		return 76.0; // L
	} else if (idx >= 44.0) {
		return 67.0; // C
	} else if (idx >= 43.0) {
		return 74.0; // J
	} else if (idx >= 42.0) {
		return 85.0; // U
	} else if (idx >= 41.0) {
		return 89.0; // Y
	} else if (idx >= 40.0) {
		return 88.0; // X
	} else if (idx >= 39.0) {
		return 122.0; // z
	} else if (idx >= 38.0) {
		return 99.0; // c
	} else if (idx >= 37.0) {
		return 118.0; // v
	} else if (idx >= 36.0) {
		return 117.0; // u
	} else if (idx >= 35.0) {
		return 110.0; // n
	} else if (idx >= 34.0) {
		return 120.0; // x
	} else if (idx >= 33.0) {
		return 114.0; // r
	} else if (idx >= 32.0) {
		return 106.0; // j
	} else if (idx >= 31.0) {
		return 102.0; // f
	} else if (idx >= 30.0) {
		return 116.0; // t
	} else if (idx >= 29.0) {
		return 47.0; // /
	} else if (idx >= 28.0) {
		return 92.0; // \
	} else if (idx >= 27.0) {
		return 124.0; // |
	} else if (idx >= 26.0) {
		return 40.0; // (
	} else if (idx >= 25.0) {
		return 41.0; // )
	} else if (idx >= 24.0) {
		return 49.0; // 1
	} else if (idx >= 23.0) {
		return 123.0; // {
	} else if (idx >= 22.0) {
		return 125.0; // }
	} else if (idx >= 21.0) {
		return 91.0; // [
	} else if (idx >= 20.0) {
		return 93.0; // ]
	} else if (idx >= 19.0) {
		return 63.0; // ?
	} else if (idx >= 18.0) {
		return 45.0; // -
	} else if (idx >= 17.0) {
		return 95.0; // _
	} else if (idx >= 16.0) {
		return 43.0; // +
	} else if (idx >= 15.0) {
		return 126.0; // ~
	} else if (idx >= 14.0) {
		return 60.0; // <
	} else if (idx >= 13.0) {
		return 62.0; // >
	} else if (idx >= 12.0) {
		return 105.0; // i
	} else if (idx >= 11.0) {
		return 33.0; // !
	} else if (idx >= 10.0) {
		return 108.0; // l
	} else if (idx >= 9.0) {
		return 73.0; // I
	} else if (idx >= 8.0) {
		return 59.0; // ;
	} else if (idx >= 7.0) {
		return 58.0; // :
	} else if (idx >= 6.0) {
		return 44.0; // ,
	} else if (idx >= 5.0) {
		return 34.0; // "
	} else if (idx >= 4.0) {
		return 94.0; // ^
	} else if (idx >= 3.0) {
		return 96.0; // `
	} else if (idx >= 2.0) {
		return 39.0; // '
	} else if (idx >= 1.0) {
		return 46.0; // .
	}
	return 0.0;
}

// Thanks to https://stackoverflow.com/a/596243
float luminance(vec3 rgb) {
	return (0.2126*rgb.r + 0.7152*rgb.g + 0.0722*rgb.b);
}

void main() {
	// Video
	float ratio = u_resolution.x / u_resolution.y;
	vec2 cells = u_chars * vec2(ratio, 1.0);
	vec2 video_uv = vec2(1.0 - uv.x, 1.0 - uv.y);
	video_uv = floor(video_uv * cells) / cells;

	vec4 video_color = texture2D(u_texture, video_uv);
	float lum = luminance(video_color.rgb);

	float edge = detect_edge(video_uv);

	if (lum < 0.3) {
		lum = 0.0;
	}

	// Text
	float char = 0.0;
	if (edge > 0.3) char = lookup_char(lum * 0.1);
	else char = lookup_char((lum - 0.3) / 0.7);

	vec2 char_pos = floor(vec2(uv.x, 1.0 - uv.y) * cells);
	float char_a = render_char(char, char_pos);

	// Compose
	gl_FragColor = mix(BLACK, WHITE, char_a);
}
