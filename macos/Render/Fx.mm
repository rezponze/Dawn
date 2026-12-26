#import <AppKit/AppKit.h>
#include "Fx.h"
#include <OpenGL/glext.h>
#include <algorithm>
#include <map>

namespace {

// ---------------------------------------------------------------- shaders

const char *kSpriteVS = R"(
varying vec2 uv; varying float z;
void main() {
	uv = gl_MultiTexCoord0.xy;
	z = (gl_ModelViewMatrix * gl_Vertex).z;
	gl_Position = ftransform();
})";

const char *kSpriteFS = R"(
varying vec2 uv; varying float z;
uniform vec3 color; uniform float alpha; uniform int kind;
void main() {
	float depth = mix(0.35, 1.25, smoothstep(-150.0, 130.0, z));
	float r = length(uv);
	if (kind == 0) {                       // tile
		float d = max(abs(uv.x), abs(uv.y));
		float border = smoothstep(0.66, 0.76, d);
		float core = 1.0 - smoothstep(0.26, 0.36, d);
		gl_FragColor = vec4(color * depth * (0.16 + 1.25 * border + 1.1 * core), 1.0);
	} else if (kind == 1) {                // orb
		if (r > 1.0) discard;
		vec3 n = vec3(uv, sqrt(1.0 - r * r));
		float diffuse = max(dot(n, normalize(vec3(-0.5, 0.65, 0.6))), 0.0);
		float spec = pow(max(dot(n, normalize(vec3(-0.35, 0.45, 0.85))), 0.0), 40.0);
		float rim = pow(1.0 - n.z, 2.2);
		vec3 c = color * (0.07 + 0.75 * diffuse * diffuse + 1.3 * rim) + vec3(0.9) * spec;
		gl_FragColor = vec4(c * depth, 1.0);
	} else if (kind == 2) {                // ring
		float w = max(fwidth(r) * 1.5, 0.03);
		float ring = 1.0 - smoothstep(0.0, w, abs(r - 0.92));
		gl_FragColor = vec4(color * ring * alpha, 0.0);
	} else {                               // soft glow
		float g = max(1.0 - r, 0.0);
		gl_FragColor = vec4(color * g * g * g * alpha, 0.0);
	}
})";

const char *kCubeVS = R"(
varying vec2 uv; varying vec3 n; varying float z;
void main() {
	uv = gl_MultiTexCoord0.xy;
	n = normalize(gl_NormalMatrix * gl_Normal);
	z = (gl_ModelViewMatrix * gl_Vertex).z;
	gl_Position = ftransform();
})";

const char *kCubeFS = R"(
varying vec2 uv; varying vec3 n; varying float z;
uniform vec3 color; uniform float size; uniform float time; uniform int core; uniform float energy;
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
void main() {
	float depth = mix(0.35, 1.2, smoothstep(-150.0, 130.0, z));
	float light = max(dot(normalize(n), normalize(vec3(-0.45, 0.7, 0.55))), 0.0);
	float d = max(abs(uv.x), abs(uv.y));
	float w = clamp(1.6 / size, 0.015, 0.22);
	float edge = smoothstep(1.0 - w * 1.5, 1.0 - w, d);
	vec3 c = color * (0.05 + 0.42 * light);
	if (core == 1) {                       // circuitry that lights up in waves
		vec2 p = (uv * 0.5 + 0.5) * max(floor(size / 7.0), 2.0);
		vec2 cell = floor(p), f = fract(p) - 0.5;
		float h = hash(cell);
		float trace = h < 0.5 ? abs(f.x) : abs(f.y);
		float line = 1.0 - smoothstep(0.05, 0.1, trace);
		float dot_ = 1.0 - smoothstep(0.16, 0.22, length(f));
		float lit = pow(0.5 + 0.5 * sin(time * 2.5 + h * 6.28 - length(uv) * 4.0), 3.0);
		c = color * (0.03 + 0.14 * light) + color * max(line, dot_) * (0.10 + (0.7 + energy) * lit);
	}
	gl_FragColor = vec4((c + color * edge * 1.5) * depth, 1.0);
})";

// A link is a screen-space ribbon: gl_Vertex is this end, texcoord 1 the other.
const char *kLinkVS = R"(
varying vec2 uv; varying float z;
uniform float aspect; uniform float halfWidth;
void main() {
	uv = gl_MultiTexCoord0.xy;
	z = (gl_ModelViewMatrix * gl_Vertex).z;
	vec4 a = gl_ModelViewProjectionMatrix * gl_Vertex;
	vec4 b = gl_ModelViewProjectionMatrix * vec4(gl_MultiTexCoord1.xyz, 1.0);
	if (a.w < 45.0 || b.w < 45.0) { gl_Position = vec4(2.0, 2.0, 2.0, 1.0); return; }
	vec2 dir = (b.xy / b.w - a.xy / a.w) * vec2(aspect, 1.0);
	dir = length(dir) > 0.00001 ? normalize(dir) : vec2(1.0, 0.0);
	vec2 off = vec2(-dir.y, dir.x) * gl_MultiTexCoord1.w * halfWidth / vec2(aspect, 1.0);
	gl_Position = a + vec4(off * a.w, 0.0, 0.0);
})";

const char *kLinkFS = R"(
varying vec2 uv; varying float z;
uniform vec3 color; uniform float time; uniform float boost;
void main() {
	float depth = mix(0.25, 1.1, smoothstep(-150.0, 130.0, z));
	float s = abs(uv.y);
	float core = 1.0 - smoothstep(0.10, 0.24, s);
	float halo = (1.0 - s) * (1.0 - s) * 0.16;
	float p = fract(uv.x - time * 0.7);
	float pulse = exp(-pow((p - 0.5) * 16.0, 2.0));
	gl_FragColor = vec4(color * depth * boost * (core * 0.42 + halo + pulse * (core * 1.5 + halo * 3.0)), 0.0);
})";

const char *kScreenVS = R"(
varying vec2 uv;
void main() { uv = gl_MultiTexCoord0.xy; gl_Position = vec4(gl_Vertex.xy, 0.0, 1.0); })";

const char *kBackgroundFS = R"(
varying vec2 uv;
uniform vec3 color; uniform vec2 view; uniform float time; uniform float energy;
void main() {
	vec2 p = (uv - 0.5) * view;
	float r = length(p) / 240.0;
	vec3 c = vec3(0.022, 0.022, 0.028);
	c += color * exp(-r * r * 1.8) * (0.035 + 0.06 * energy);
	vec2 g = fract(p / 20.0) - 0.5;
	float dots = 1.0 - smoothstep(0.035, 0.06, length(g));
	float wave = exp(-pow((length(floor(p / 20.0) + 0.5) * 20.0 / 240.0 - fract(time * 0.11) * 2.6) * 5.0, 2.0));
	c += color * dots * (0.05 + 0.30 * wave) + vec3(0.02) * dots;
	gl_FragColor = vec4(c, 1.0);
})";

const char *kDownFS = R"(
varying vec2 uv;
uniform sampler2D image; uniform vec2 texel; uniform float threshold;
void main() {
	vec3 c = texture2D(image, uv + texel * vec2(-1.0, -1.0)).rgb + texture2D(image, uv + texel * vec2(1.0, -1.0)).rgb
	       + texture2D(image, uv + texel * vec2(-1.0, 1.0)).rgb + texture2D(image, uv + texel * vec2(1.0, 1.0)).rgb;
	c *= 0.25;
	float l = max(c.r, max(c.g, c.b));
	c *= max(l - threshold, 0.0) / max(l, 0.0001);
	gl_FragColor = vec4(min(c, vec3(8.0)), 1.0);
})";

const char *kUpFS = R"(
varying vec2 uv;
uniform sampler2D image; uniform vec2 texel;
void main() {
	vec3 c = texture2D(image, uv).rgb * 4.0;
	c += (texture2D(image, uv + texel * vec2(1.0, 0.0)).rgb + texture2D(image, uv - texel * vec2(1.0, 0.0)).rgb
	    + texture2D(image, uv + texel * vec2(0.0, 1.0)).rgb + texture2D(image, uv - texel * vec2(0.0, 1.0)).rgb) * 2.0;
	c += texture2D(image, uv + texel).rgb + texture2D(image, uv - texel).rgb
	   + texture2D(image, uv + texel * vec2(1.0, -1.0)).rgb + texture2D(image, uv + texel * vec2(-1.0, 1.0)).rgb;
	gl_FragColor = vec4(c / 16.0, 1.0);
})";

const char *kFinalFS = R"(
varying vec2 uv;
uniform sampler2D scene; uniform sampler2D bloom;
uniform vec2 view; uniform vec3 color; uniform float time;
uniform float glitch; uniform float flash; uniform float danger; uniform float warp;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
vec3 image(vec2 p) { return texture2D(scene, p).rgb + texture2D(bloom, p).rgb * 0.34; }
void main() {
	vec2 p = uv, q = uv - 0.5;
	float tick = floor(time * 24.0), band = floor(uv.y * 30.0);
	if (hash(vec2(band, tick)) < glitch * 0.45) p.x += (hash(vec2(tick, band)) - 0.5) * 0.10 * glitch;
	vec2 ab = q * (0.0012 + 0.016 * glitch + 0.02 * warp);
	vec3 c = vec3(image(p + ab).r, image(p).g, image(p - ab).b);
	if (warp > 0.0) {                      // streak towards the centre when diving in
		vec3 streak = vec3(0.0);
		for (int i = 1; i <= 8; i++) streak += image(0.5 + (p - 0.5) * (1.0 - warp * 0.045 * float(i)));
		c = mix(c, streak / 8.0, min(warp, 0.8));
	}
	float r2 = dot(q, q);
	c *= 1.0 - 0.75 * r2;
	c += vec3(1.0, 0.05, 0.02) * danger * r2 * 1.1;
	c += (color * 0.6 + 0.4) * flash;
	c *= 0.975 + 0.025 * cos(uv.y * view.y * 6.28318);
	c += (hash(uv + fract(time)) - 0.5) * 0.014;
	// roll off highlights by brightness, not per channel, so hues survive the glow
	float m = max(max(c.r, max(c.g, c.b)), 0.0001);
	float soft = m < 0.8 ? m : 1.0 - 0.2 * exp(-(m - 0.8) / 0.2);
	c = mix(c * soft / m, vec3(soft), clamp((m - 1.1) * 0.22, 0.0, 0.7));
	gl_FragColor = vec4(c, 1.0);
})";

struct Program {
	GLuint id = 0;
	map<string, GLint> locations;

	void build(const char *name, const char *vs, const char *fs) {
		id = glCreateProgram();
		for (auto &s : {make_pair(GL_VERTEX_SHADER, vs), make_pair(GL_FRAGMENT_SHADER, fs)}) {
			GLuint shader = glCreateShader(s.first);
			const char *source[] = {"#version 120\n", s.second};
			glShaderSource(shader, 2, source, NULL);
			glCompileShader(shader);
			check(name, shader, false);
			glAttachShader(id, shader);
			glDeleteShader(shader);
		}
		glLinkProgram(id);
		check(name, id, true);
	}
	static void check(const char *name, GLuint object, bool linked) {
		GLint ok = 0;
		char log[2048] = "";
		if (linked) { glGetProgramiv(object, GL_LINK_STATUS, &ok); if (!ok) glGetProgramInfoLog(object, sizeof log, NULL, log); }
		else { glGetShaderiv(object, GL_COMPILE_STATUS, &ok); if (!ok) glGetShaderInfoLog(object, sizeof log, NULL, log); }
		if (!ok) NSLog(@"Shader %s failed: %s", name, log);
	}
	GLint at(const char *n) {
		auto it = locations.find(n);
		return it != locations.end() ? it->second : (locations[n] = glGetUniformLocation(id, n));
	}
	void use() { glUseProgram(id); }
	void set(const char *n, float a) { glUniform1f(at(n), a); }
	void set(const char *n, float a, float b) { glUniform2f(at(n), a, b); }
	void set(const char *n, const float c[3]) { glUniform3fv(at(n), 1, c); }
	void seti(const char *n, int a) { glUniform1i(at(n), a); }
};

struct Target {
	GLuint fbo = 0, texture = 0;
	int w = 0, h = 0;

	void create(int width, int height) {
		w = MAX(width, 1);
		h = MAX(height, 1);
		if (!fbo) { glGenFramebuffers(1, &fbo); glGenTextures(1, &texture); }
		glBindTexture(GL_TEXTURE_2D, texture);
		glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA16F_ARB, w, h, 0, GL_RGBA, GL_HALF_FLOAT_ARB, NULL);
		glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR);
		glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
		glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE);
		glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
		glBindFramebuffer(GL_FRAMEBUFFER, fbo);
		glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, texture, 0);
		if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE) NSLog(@"Incomplete render target %dx%d", w, h);
		glBindTexture(GL_TEXTURE_2D, 0);
	}
	void bind() { glBindFramebuffer(GL_FRAMEBUFFER, fbo); glViewport(0, 0, w, h); }
};

struct Particle { ofxVec3f p, v; float life, decay, size; };
struct Shock { ofxVec3f p; float age, size; };

const int kBloomLevels = 6;
Program sprite, cubes, links, background, down, up, final_;
Target scene, bloom[kBloomLevels];
GLuint msaa = 0, msaaColor = 0, msaaDepth = 0;
float viewW = 320, viewH = 480;

float nodeColor[3] = {1, 0.87f, 0}, linkColor[3] = {0.6f, 0.55f, 0.2f};
float nodeTarget[3] = {1, 0.87f, 0}, linkTarget[3] = {0.6f, 0.55f, 0.2f};
float now = 0, energyLevel = 0, dangerLevel = 0, dangerTarget = 0, glitchLevel = 0, flashLevel = 0, warpLevel = 0, spawnTime = -10;
bool calm = false; // Reduce Motion is on

GLdouble stageMatrix[16], stageProjection[16];
bool stageValid = false;
vector<Particle> particles, dust;
vector<Shock> shocks;

float clamp01(float v) { return fminf(fmaxf(v, 0), 1); }
float spawnScale(bool newest) { // pops in with a small overshoot
	if (!newest) return 1;
	const float t = clamp01((now - spawnTime) / 0.35f) - 1;
	return fmaxf(1 + 2.7f * t * t * t + 1.7f * t * t, 0.01f);
}

void init() {
	sprite.build("sprite", kSpriteVS, kSpriteFS);
	cubes.build("cube", kCubeVS, kCubeFS);
	links.build("link", kLinkVS, kLinkFS);
	background.build("background", kScreenVS, kBackgroundFS);
	down.build("down", kScreenVS, kDownFS);
	up.build("up", kScreenVS, kUpFS);
	final_.build("final", kScreenVS, kFinalFS);
	for (int i = 0; i < 130; i++)
		dust.push_back({ofxVec3f(ofRandom(-420, 420), ofRandom(-300, 300), ofRandom(-300, 200)),
		                ofxVec3f(ofRandom(-6, 6), ofRandom(-9, -2), 0), ofRandom(0, 6.28f), 0, ofRandom(1.2f, 3.0f)});
	calm = NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion;
}

void resize(int w, int h) {
	if (scene.w == w && scene.h == h) return;
	scene.create(w, h);
	for (int i = 0; i < kBloomLevels; i++) bloom[i].create(w >> (i + 1), h >> (i + 1));

	if (!msaa) { glGenFramebuffers(1, &msaa); glGenRenderbuffers(1, &msaaColor); glGenRenderbuffers(1, &msaaDepth); }
	GLint samples = 0;
	glGetIntegerv(GL_MAX_SAMPLES_EXT, &samples);
	samples = MIN(samples, 4);
	glBindFramebuffer(GL_FRAMEBUFFER, msaa);
	glBindRenderbuffer(GL_RENDERBUFFER, msaaColor);
	glRenderbufferStorageMultisample(GL_RENDERBUFFER, samples, GL_RGBA16F_ARB, w, h);
	glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, msaaColor);
	glBindRenderbuffer(GL_RENDERBUFFER, msaaDepth);
	glRenderbufferStorageMultisample(GL_RENDERBUFFER, samples, GL_DEPTH_COMPONENT24, w, h);
	glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_RENDERBUFFER, msaaDepth);
	if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE) NSLog(@"Incomplete scene buffer %dx%d", w, h);
}

void screenQuad() {
	glBegin(GL_QUADS);
	glTexCoord2f(0, 0); glVertex2f(-1, -1);
	glTexCoord2f(1, 0); glVertex2f(1, -1);
	glTexCoord2f(1, 1); glVertex2f(1, 1);
	glTexCoord2f(0, 1); glVertex2f(-1, 1);
	glEnd();
}

// uv has y pointing up, the stage has y pointing down
void spriteQuad(const ofxVec3f &p, float r) {
	glBegin(GL_QUADS);
	glTexCoord2f(-1, 1); glVertex3f(p.x - r, p.y - r, p.z);
	glTexCoord2f(1, 1); glVertex3f(p.x + r, p.y - r, p.z);
	glTexCoord2f(1, -1); glVertex3f(p.x + r, p.y + r, p.z);
	glTexCoord2f(-1, -1); glVertex3f(p.x - r, p.y + r, p.z);
	glEnd();
}

void additive(bool on) {
	if (on) { glEnable(GL_BLEND); glBlendFunc(GL_ONE, GL_ONE); }
	else glDisable(GL_BLEND);
	glDepthMask(!on);
}

void glowSprite(int kind, const ofxVec3f &p, float r, float alpha, const float color[3]) {
	sprite.seti("kind", kind);
	sprite.set("alpha", alpha);
	sprite.set("color", color);
	spriteQuad(p, r);
}

// Beacon around the node the player has to hit next
void beacon(const ofxVec3f &c, float size) {
	const float t = fmodf(now * 0.9f, 1.0f);
	sprite.use();
	additive(true);
	glowSprite(3, c, size * 2.6f, 0.45f + 0.2f * sinf(now * 6), nodeColor);
	glowSprite(2, c, size * (0.9f + 1.5f * t), (1 - t) * 0.9f, nodeColor);
	additive(false);
}

void solidSprite(int kind, const ofxVec3f &c, float size, bool newest) {
	const float s = size * spawnScale(newest);
	sprite.use();
	additive(true);
	glowSprite(3, c, s * 1.7f, 0.16f, nodeColor);
	additive(false);
	sprite.seti("kind", kind);
	spriteQuad(c, s / 2);
	if (newest) beacon(c, size);
}

void updateEffects() {
	const float dt = 1 / 60.0f;
	now += dt;
	for (int i = 0; i < 3; i++) {
		nodeColor[i] += (nodeTarget[i] - nodeColor[i]) * 0.09f;
		linkColor[i] += (linkTarget[i] - linkColor[i]) * 0.09f;
	}
	dangerLevel += (dangerTarget - dangerLevel) * 0.1f;
	glitchLevel = fmaxf(glitchLevel * 0.90f - 0.002f, 0);
	flashLevel = fmaxf(flashLevel * 0.88f - 0.001f, 0);
	for (Particle &p : particles) {
		p.p = ofxVec3f(p.p.x + p.v.x * dt, p.p.y + p.v.y * dt, p.p.z + p.v.z * dt);
		p.v = ofxVec3f(p.v.x * 0.94f, p.v.y * 0.94f, p.v.z * 0.94f);
		p.life -= p.decay * dt;
	}
	particles.erase(remove_if(particles.begin(), particles.end(), [](const Particle &p) { return p.life <= 0; }), particles.end());
	for (Shock &s : shocks) s.age += dt / 0.6f;
	shocks.erase(remove_if(shocks.begin(), shocks.end(), [](const Shock &s) { return s.age >= 1; }), shocks.end());
	for (Particle &d : dust) {
		d.p.x += d.v.x * dt;
		d.p.y += d.v.y * dt;
		if (d.p.y < -320) d.p.y = 320;
		if (fabsf(d.p.x) > 440) d.v.x = -d.v.x;
	}
}

// Brings a game colour up to something that reads on a dark background
void vivid(int hex, float out[3]) {
	fx::rgb(hex, out);
	const float peak = fmaxf(out[0], fmaxf(out[1], out[2]));
	if (peak < 0.12f) { out[0] = out[1] = out[2] = -1; return; }
	for (int i = 0; i < 3; i++) out[i] = out[i] / peak * 0.96f + 0.04f;
}

} // namespace

// ---------------------------------------------------------------- frame

float fx::time() { return now; }

void fx::rgb(int hex, float out[3]) {
	out[0] = ((hex >> 16) & 0xff) / 255.0f;
	out[1] = ((hex >> 8) & 0xff) / 255.0f;
	out[2] = (hex & 0xff) / 255.0f;
}

void fx::beginFrame(int pixelWidth, int pixelHeight, float viewWidth, float viewHeight) {
	if (!sprite.id) init();
	resize(pixelWidth, pixelHeight);
	viewW = viewWidth;
	viewH = viewHeight;
	warpLevel = 0;
	dangerTarget = 0;
	updateEffects();

	glBindFramebuffer(GL_FRAMEBUFFER, msaa);
	glViewport(0, 0, pixelWidth, pixelHeight);
	glClearColor(0, 0, 0, 1);
	glDepthMask(GL_TRUE);
	glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
	glDisable(GL_DEPTH_TEST);
	glDisable(GL_BLEND);

	background.use();
	background.set("color", nodeColor);
	background.set("view", viewW, viewH);
	background.set("time", now);
	background.set("energy", energyLevel);
	screenQuad();

	glPushMatrix();
	glTranslatef(ofGetWidth() / 2, ofGetHeight() / 2, 0);
	sprite.use();
	additive(true);
	for (const Particle &d : dust) glowSprite(3, d.p, d.size, 0.16f + 0.12f * sinf(now * 1.3f + d.life), nodeColor);
	additive(false);
	glPopMatrix();
	glUseProgram(0);
}

void fx::endFrame() {
	glDisable(GL_DEPTH_TEST);
	glDisable(GL_BLEND);
	glDepthMask(GL_TRUE);

	glBindFramebuffer(GL_READ_FRAMEBUFFER_EXT, msaa);
	glBindFramebuffer(GL_DRAW_FRAMEBUFFER_EXT, scene.fbo);
	glBlitFramebuffer(0, 0, scene.w, scene.h, 0, 0, scene.w, scene.h, GL_COLOR_BUFFER_BIT, GL_NEAREST);

	down.use();
	down.seti("image", 0);
	for (int i = 0; i < kBloomLevels; i++) {
		const Target &from = i ? bloom[i - 1] : scene;
		bloom[i].bind();
		glBindTexture(GL_TEXTURE_2D, from.texture);
		down.set("texel", 1.0f / from.w, 1.0f / from.h);
		down.set("threshold", i ? 0 : 0.30f);
		screenQuad();
	}
	up.use();
	up.seti("image", 0);
	glEnable(GL_BLEND);
	glBlendFunc(GL_ONE, GL_ONE);
	for (int i = kBloomLevels - 1; i > 0; i--) {
		bloom[i - 1].bind();
		glBindTexture(GL_TEXTURE_2D, bloom[i].texture);
		up.set("texel", 1.0f / bloom[i].w, 1.0f / bloom[i].h);
		screenQuad();
	}
	glDisable(GL_BLEND);

	glBindFramebuffer(GL_FRAMEBUFFER, 0);
	glViewport(0, 0, scene.w, scene.h);
	final_.use();
	glActiveTexture(GL_TEXTURE1);
	glBindTexture(GL_TEXTURE_2D, bloom[0].texture);
	glActiveTexture(GL_TEXTURE0);
	glBindTexture(GL_TEXTURE_2D, scene.texture);
	final_.seti("scene", 0);
	final_.seti("bloom", 1);
	final_.set("view", viewW, viewH);
	final_.set("color", nodeColor);
	final_.set("time", now);
	final_.set("glitch", glitchLevel);
	final_.set("flash", flashLevel);
	final_.set("danger", dangerLevel);
	final_.set("warp", calm ? 0 : warpLevel);
	screenQuad();
	glActiveTexture(GL_TEXTURE1);
	glBindTexture(GL_TEXTURE_2D, 0);
	glActiveTexture(GL_TEXTURE0);
	glBindTexture(GL_TEXTURE_2D, 0);
	glUseProgram(0);
}

// ---------------------------------------------------------------- mood

void fx::theme(int node, int line) {
	vivid(node, nodeTarget);
	if (nodeTarget[0] < 0) rgb(0xFFDE00, nodeTarget);
	vivid(line, linkTarget);
	if (linkTarget[0] < 0) memcpy(linkTarget, nodeTarget, sizeof linkTarget); // black lines take the node colour
	for (int i = 0; i < 3; i++) linkTarget[i] = 0.55f * linkTarget[i] + 0.45f * nodeTarget[i];
}

void fx::energy(float level) { energyLevel += (clamp01(level) - energyLevel) * 0.25f; }
void fx::danger(float amount) { dangerTarget = clamp01(amount); }
void fx::glitch(float amount) { if (!calm) glitchLevel = fmaxf(glitchLevel, amount); }
void fx::flash(float amount) { if (!calm) flashLevel = fmaxf(flashLevel, amount); }

// ---------------------------------------------------------------- stage

void fx::beginStage(float zoom) {
	glPushMatrix();
	glTranslatef(ofGetWidth() / 2, ofGetHeight() / 2, zoom);
	glGetDoublev(GL_MODELVIEW_MATRIX, stageMatrix);
	glGetDoublev(GL_PROJECTION_MATRIX, stageProjection);
	stageValid = true;
	warpLevel = clamp01(zoom / 900);
	glEnable(GL_DEPTH_TEST);
	glDepthFunc(GL_LEQUAL);
	sprite.use();
	sprite.set("color", nodeColor);
}

void fx::endStage() {
	sprite.use();
	additive(true);
	for (const Particle &p : particles) glowSprite(3, p.p, p.size * (0.4f + 0.6f * p.life), p.life * 2.2f, nodeColor);
	for (const Shock &s : shocks) {
		const float e = 1 - (1 - s.age) * (1 - s.age);
		glowSprite(2, s.p, 8 + s.size * e, (1 - s.age) * 1.2f, nodeColor);
	}
	additive(false);
	glDisable(GL_DEPTH_TEST);
	glUseProgram(0);
	glPopMatrix();
}

bool fx::screenPosition(const ofxVec3f &p, float *x, float *y, float *scale) {
	if (!stageValid) return false;
	const GLint view[4] = {0, 0, 10000, 10000}; // resolution independent
	GLdouble sx, sy, sz;
	if (!gluProject((GLdouble)p.x, (GLdouble)p.y, (GLdouble)p.z, stageMatrix, stageProjection, view, &sx, &sy, &sz)) return false;
	*x = sx / 10000 * viewW - (viewW - ofGetWidth()) / 2;
	*y = (1 - sy / 10000) * viewH - (viewH - ofGetHeight()) / 2;
	const float distance = (ofGetHeight() / 2) / tanf(PI / 6);
	*scale = distance / fmaxf(distance - p.z, 1);
	return true;
}

void fx::spawned() { spawnTime = now; }

void fx::tile(const ofxVec3f &c, float size, bool newest) { solidSprite(0, c, size, newest); }
void fx::orb(const ofxVec3f &c, float size, bool newest) { solidSprite(1, c, size, newest); }

void fx::cube(const ofxVec3f &c, float size, bool core, bool newest) {
	static const float faces[6][3][3] = { // normal, u axis, v axis
		{{0, 0, 1}, {1, 0, 0}, {0, 1, 0}}, {{0, 0, -1}, {-1, 0, 0}, {0, 1, 0}},
		{{1, 0, 0}, {0, 0, -1}, {0, 1, 0}}, {{-1, 0, 0}, {0, 0, 1}, {0, 1, 0}},
		{{0, 1, 0}, {1, 0, 0}, {0, 0, -1}}, {{0, -1, 0}, {1, 0, 0}, {0, 0, 1}},
	};
	const float r = size / 2 * spawnScale(newest && !core);
	cubes.use();
	cubes.set("color", nodeColor);
	cubes.set("size", size);
	cubes.set("time", now);
	cubes.set("energy", energyLevel);
	cubes.seti("core", core);
	glBegin(GL_QUADS);
	for (auto &f : faces) {
		glNormal3fv(f[0]);
		static const float corners[4][2] = {{-1, -1}, {1, -1}, {1, 1}, {-1, 1}};
		for (auto &k : corners) {
			glTexCoord2fv(k);
			glVertex3f(c.x + r * (f[0][0] + k[0] * f[1][0] + k[1] * f[2][0]),
			           c.y + r * (f[0][1] + k[0] * f[1][1] + k[1] * f[2][1]),
			           c.z + r * (f[0][2] + k[0] * f[1][2] + k[1] * f[2][2]));
		}
	}
	glEnd();
}

void fx::link(const ofxVec3f &a, const ofxVec3f &end, bool newest) {
	// the newest link grows out towards its node
	const float t = newest ? clamp01((now - spawnTime) / 0.22f) : 1;
	const ofxVec3f b(a.x + (end.x - a.x) * t, a.y + (end.y - a.y) * t, a.z + (end.z - a.z) * t);
	links.use();
	links.set("color", linkColor);
	links.set("aspect", viewW / viewH);
	links.set("halfWidth", 2 * 3.2f / viewH);
	links.set("time", now);
	links.set("boost", newest ? 1.9f : 1.0f);
	additive(true);
	glBegin(GL_QUADS);
	const struct { const ofxVec3f &p, &q; float u, v, side; } corners[4] = {{a, b, 0, -1, -1}, {b, a, 1, -1, 1}, {b, a, 1, 1, -1}, {a, b, 0, 1, 1}};
	for (auto &k : corners) {
		glMultiTexCoord2f(GL_TEXTURE0, k.u, k.v);
		glMultiTexCoord4f(GL_TEXTURE1, k.q.x, k.q.y, k.q.z, k.side);
		glVertex3f(k.p.x, k.p.y, k.p.z);
	}
	glEnd();
	additive(false);
}

void fx::ambientNetwork(int nodes, float brightness) {
	static vector<ofxVec3f> points;
	while (points.size() < 100) {
		const float a = ofRandom(0, 6.28f), y = ofRandom(-1, 1), r = sqrtf(1 - y * y), d = ofRandom(120, 175);
		points.push_back(ofxVec3f(cosf(a) * r * d, y * d, sinf(a) * r * d));
	}
	float savedNode[3], savedLink[3];
	memcpy(savedNode, nodeColor, sizeof savedNode);
	memcpy(savedLink, linkColor, sizeof savedLink);
	for (int i = 0; i < 3; i++) { nodeColor[i] *= brightness; linkColor[i] *= brightness; }

	beginStage(0);
	warpLevel = 0;
	stageValid = false; // decoration only, never clickable
	const ofxVec3f axis(0.25f, 1, 0.1f);
	ofxVec3f previous;
	for (int i = 0; i < MIN(nodes, 100); i++) {
		const ofxVec3f p = points[i].rotated(now * 9, axis);
		solidSprite(1, p, 8, false);
		if (i) link(previous, p, false);
		previous = p;
	}
	memcpy(nodeColor, savedNode, sizeof savedNode);
	memcpy(linkColor, savedLink, sizeof savedLink);
	endStage();
}

// ---------------------------------------------------------------- moments

void fx::burst(const ofxVec3f &p, bool big) {
	const int count = big ? 110 : 34;
	for (int i = 0; i < count; i++) {
		const float a = ofRandom(0, 6.28f), y = ofRandom(-1, 1), r = sqrtf(1 - y * y), v = ofRandom(40, big ? 420 : 210);
		particles.push_back({p, ofxVec3f(cosf(a) * r * v, y * v, sinf(a) * r * v), 1, ofRandom(1.1f, 2.6f), ofRandom(2, big ? 7 : 5)});
	}
	shocks.push_back({p, 0, big ? 130.0f : 38.0f});
	if (big) { glitch(0.35f); flash(0.10f); }
}
