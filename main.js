const video = document.getElementById("video");

const canvas = document.getElementById("gl-canvas");
canvas.width = innerWidth;
canvas.height = innerHeight;
const gl = canvas.getContext("webgl");

let initialized = false;

if (!gl) {
	// TODO: handle no webgl support
}

// ==============================
// WebGL helper functions
// ==============================

const QUAD_VERTS = new Float32Array([
	0.0, 0.0,
	1.0, 0.0,
	0.0, 1.0,

	1.0, 0.0,
	1.0, 1.0,
	0.0, 1.0,
]);

function loadShader(type, source) {
	const shader = gl.createShader(type);

	gl.shaderSource(shader, source);
	gl.compileShader(shader);

	if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) {
		let info = gl.getShaderInfoLog(shader);
		console.error("Compile shader error:", info);

		gl.deleteShader(shader);
		return null;
	}

	return shader;
}
function setupShaderProgram(vertSource, fragSource) {
	const program = gl.createProgram();

	const vertShader = loadShader(gl.VERTEX_SHADER, vertSource);
	const fragShader = loadShader(gl.FRAGMENT_SHADER, fragSource);

	gl.attachShader(program, vertShader);
	gl.attachShader(program, fragShader);
	gl.linkProgram(program);

	if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
		let info = gl.getProgramInfoLog(program);
		console.error("Shader program link error:", info);

		gl.deleteShader(vertShader);
		gl.deleteShader(fragShader);
		gl.deleteProgram(program);
		return null;
	}

	gl.useProgram(program);

	return program;
}

function setupTextureParams() {
	gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
	gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
	gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
	gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
}

// ==============================
// Other helper functions
// ==============================

function waitImageLoad(image) {
	return new Promise(resolve => {
		image.onload = resolve;
	});
}

// ==============================
// Actual fun
// ==============================

async function main(width, height) {
	if (initialized) return;
	initialized = true;

	document.getElementById("message").remove();

	// Doulbe the number of characters
	let x2 = true;

	canvas.width = width;
	canvas.height = height;

	const vertSource = await (await fetch("./vert.glsl")).text();
	const fragSource = await (await fetch("./frag.glsl")).text();

	const fontImage = new Image();
	fontImage.src = "./ibm-font.png";
	await waitImageLoad(fontImage);

	const data = [];
	for (let i = 0; i < width * height * 4; i ++) {
		data.push(0);
	}
	const emptyRgbaData = new Uint8Array(data);

	const pixelateProgram = setupShaderProgram(vertSource, fragSource);
	let loc = gl.getUniformLocation(pixelateProgram, "u_resolution");
	gl.uniform2f(loc, width, height);
	loc = gl.getUniformLocation(pixelateProgram, "u_chars");
	gl.uniform1f(loc, x2 ? 60 : 30);

	addEventListener("keydown", e => {
		if (e.code == "Digit1") {
			x2 = !x2;
			loc = gl.getUniformLocation(pixelateProgram, "u_chars");
			gl.uniform1f(loc, x2 ? 60 : 30);
		}
	})

	// Create vertex buffer object
	const buffer = gl.createBuffer();
	gl.bindBuffer(gl.ARRAY_BUFFER, buffer);
	gl.bufferData(gl.ARRAY_BUFFER, QUAD_VERTS, gl.STATIC_DRAW);

	// Set vertex position attribs
	gl.vertexAttribPointer(0, 2, gl.FLOAT, false, 0, 0);
	gl.enableVertexAttribArray(0);

	// Create textures
	const fontTexture = gl.createTexture();
	gl.bindTexture(gl.TEXTURE_2D, fontTexture);
	gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, fontImage);
	setupTextureParams();

	const videoTexture = gl.createTexture();
	gl.bindTexture(gl.TEXTURE_2D, videoTexture);
	gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, width, height, 0, gl.RGBA, gl.UNSIGNED_BYTE, emptyRgbaData);
	setupTextureParams();

	gl.viewport(0.0, 0.0, width, height);

	draw();

	function draw() {
		// Clear background
		gl.clearColor(1.0, 0.0, 0.0, 1.0);
		gl.clear(gl.COLOR_BUFFER_BIT);

		gl.useProgram(pixelateProgram);

		// Bind video texture
		loc = gl.getUniformLocation(pixelateProgram, "u_texture");
		gl.uniform1i(loc, 0);
		gl.activeTexture(gl.TEXTURE0);
		gl.bindTexture(gl.TEXTURE_2D, videoTexture);
		// Update video texture
		gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, video);

		// Bind font texture
		loc = gl.getUniformLocation(pixelateProgram, "u_font_texture");
		gl.uniform1i(loc, 1);
		gl.activeTexture(gl.TEXTURE1);
		gl.bindTexture(gl.TEXTURE_2D, fontTexture);

		// Draw pixelated quad
		gl.drawArrays(gl.TRIANGLES, 0, 6);

		requestAnimationFrame(draw);
	}
}

// TODO: add "allow" button
addEventListener("click", () => {
	if (initialized) return;

	navigator.mediaDevices
		.getUserMedia({ video: true, audio: false })
		.then(stream => {
			video.srcObject = stream;
			video.play();
		})
		.catch(err => {
			console.error("WebCam request error:", err);
		})
});

video.addEventListener("canplay", () => {
	main(video.videoWidth, video.videoHeight);
});
