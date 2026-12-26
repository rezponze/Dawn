#import <CoreText/CoreText.h>
#include "ofMain.h"
#include <map>

void ofRect(float x, float y, float w, float h) { glRectf(x, y, x + w, y + h); }

void ofEnableAlphaBlending() {
	glEnable(GL_BLEND);
	glBlendFunc(GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);
}

void ofDisableAlphaBlending() { glDisable(GL_BLEND); }

// openFrameworks' default camera: 60 degree perspective where the z = 0 plane
// maps 1:1 to logical pixels, with the origin at the top left.
// A larger view shows more space around the game area at the same scale.
void ofSetupScreen(float viewWidth, float viewHeight) {
	const double w = ofGetWidth(), h = ofGetHeight();
	const double dist = (h / 2) / tan(PI * 60.0 / 360.0);
	const double fov = 2 * atan(viewHeight / 2 / dist) * 180 / PI;

	glMatrixMode(GL_PROJECTION);
	glLoadIdentity();
	gluPerspective(fov, viewWidth / viewHeight, dist / 10.0, dist * 10.0);
	gluLookAt(w / 2, h / 2, dist, w / 2, h / 2, 0, 0, 1, 0);

	glMatrixMode(GL_MODELVIEW);
	glLoadIdentity();
	glScalef(1, -1, 1);
	glTranslatef(0, -h, 0);
}

float ofRandom(float lo, float hi) {
	return lo + (hi - lo) * (arc4random() / (float)UINT32_MAX);
}

string ofToDataPath(const string &path) {
	if (!path.empty() && path[0] == '/') return path;
	return string(NSBundle.mainBundle.resourcePath.UTF8String) + "/" + path;
}

// ---------------------------------------------------------------- fonts

static const int kFirstChar = 33, kLastChar = 126;

struct ofGlyph {
	float left, top, right, bottom; // relative to the pen, y pointing down
	float u0, v0, u1, v1;
	float advance;
};

struct ofGlyphAtlas {
	GLuint texture = 0;
	float lineHeight = 0, spaceWidth = 0;
	ofGlyph glyphs[kLastChar - kFirstChar + 1] = {};
};

// Glyphs are rasterised larger than their logical size so that text stays
// sharp when the window is scaled up or on a Retina display.
static ofGlyphAtlas *ofBuildAtlas(const string &path, int pointSize) {
	CGDataProviderRef provider = CGDataProviderCreateWithFilename(path.c_str());
	CGFontRef cgFont = provider ? CGFontCreateWithDataProvider(provider) : NULL;
	CGDataProviderRelease(provider);
	if (!cgFont) {
		NSLog(@"Could not load font %s", path.c_str());
		return nullptr;
	}

	const float pixelSize = pointSize * 96.0f / 72.0f; // openFrameworks renders at 96 dpi
	const float scale = fmaxf(1.0f, roundf(64.0f / pixelSize));
	const int size = 1024, pad = 4;
	CTFontRef font = CTFontCreateWithGraphicsFont(cgFont, pixelSize * scale, NULL, NULL);
	vector<unsigned char> pixels(size * size, 0);
	CGContextRef ctx = CGBitmapContextCreate(pixels.data(), size, size, 8, size, NULL, (CGBitmapInfo)kCGImageAlphaOnly);

	ofGlyphAtlas *atlas = new ofGlyphAtlas();
	atlas->lineHeight = pointSize * 1.43f;

	int penX = pad, penY = pad, rowHeight = 0;
	for (int c = kFirstChar; c <= kLastChar; c++) {
		UniChar ch = c;
		CGGlyph glyph = 0;
		if (!CTFontGetGlyphsForCharacters(font, &ch, &glyph, 1)) continue;

		CGRect box = CGRectIntegral(CTFontGetBoundingRectsForGlyphs(font, kCTFontOrientationHorizontal, &glyph, NULL, 1));
		const int w = box.size.width, h = box.size.height;
		if (penX + w + pad > size) {
			penX = pad;
			penY += rowHeight + pad;
			rowHeight = 0;
		}
		if (penY + h + pad > size) {
			NSLog(@"Font atlas is full: %s", path.c_str());
			break;
		}

		CGPoint origin = CGPointMake(penX - box.origin.x, size - penY - h - box.origin.y);
		CTFontDrawGlyphs(font, &glyph, &origin, 1, ctx);

		ofGlyph &g = atlas->glyphs[c - kFirstChar];
		g.left = box.origin.x / scale;
		g.right = CGRectGetMaxX(box) / scale;
		g.top = -CGRectGetMaxY(box) / scale;
		g.bottom = -box.origin.y / scale;
		g.u0 = penX / (float)size;
		g.u1 = (penX + w) / (float)size;
		g.v0 = penY / (float)size;
		g.v1 = (penY + h) / (float)size;
		g.advance = roundf(CTFontGetAdvancesForGlyphs(font, kCTFontOrientationHorizontal, &glyph, NULL, 1) / scale);

		penX += w + pad;
		rowHeight = MAX(rowHeight, h);
	}
	// openFrameworks 0.06 uses the width of a "p" for spaces.
	const ofGlyph &p = atlas->glyphs['p' - kFirstChar];
	atlas->spaceWidth = roundf(p.right - p.left);

	glGenTextures(1, &atlas->texture);
	glBindTexture(GL_TEXTURE_2D, atlas->texture);
	glTexParameteri(GL_TEXTURE_2D, GL_GENERATE_MIPMAP, GL_TRUE);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAX_LEVEL, 3);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_LINEAR_MIPMAP_LINEAR);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_LINEAR);
	glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
	glTexImage2D(GL_TEXTURE_2D, 0, GL_ALPHA, size, size, 0, GL_ALPHA, GL_UNSIGNED_BYTE, pixels.data());
	glBindTexture(GL_TEXTURE_2D, 0);

	CGContextRelease(ctx);
	CFRelease(font);
	CGFontRelease(cgFont);
	return atlas;
}

bool ofTrueTypeFont::loadFont(const string &file, int pointSize) {
	static map<pair<string, int>, ofGlyphAtlas *> cache;
	const pair<string, int> key(ofToDataPath(file), pointSize);
	auto it = cache.find(key);
	if (it == cache.end()) it = cache.emplace(key, ofBuildAtlas(key.first, pointSize)).first;
	atlas = it->second;
	return atlas != nullptr;
}

float ofTrueTypeFont::stringWidth(const string &text) const {
	float width = 0, widest = 0;
	for (unsigned char c : text) {
		if (c == '\n') width = 0;
		else if (c == ' ') width += atlas ? atlas->spaceWidth : 0;
		else if (atlas && c >= kFirstChar && c <= kLastChar) width += atlas->glyphs[c - kFirstChar].advance;
		widest = fmaxf(widest, width);
	}
	return widest;
}

void ofTrueTypeFont::drawString(const string &text, float x, float y) {
	if (!atlas) return;

	glPushAttrib(GL_ENABLE_BIT | GL_COLOR_BUFFER_BIT | GL_TEXTURE_BIT);
	glEnable(GL_TEXTURE_2D);
	glBindTexture(GL_TEXTURE_2D, atlas->texture);
	ofEnableAlphaBlending();
	glBegin(GL_QUADS);
	float penX = x, penY = y;
	for (unsigned char c : text) {
		if (c == '\n') {
			penX = x;
			penY += atlas->lineHeight;
		} else if (c == ' ') {
			penX += atlas->spaceWidth;
		} else if (c >= kFirstChar && c <= kLastChar) {
			const ofGlyph &g = atlas->glyphs[c - kFirstChar];
			glTexCoord2f(g.u0, g.v0); glVertex2f(penX + g.left, penY + g.top);
			glTexCoord2f(g.u1, g.v0); glVertex2f(penX + g.right, penY + g.top);
			glTexCoord2f(g.u1, g.v1); glVertex2f(penX + g.right, penY + g.bottom);
			glTexCoord2f(g.u0, g.v1); glVertex2f(penX + g.left, penY + g.bottom);
			penX += g.advance;
		}
	}
	glEnd();
	glPopAttrib();
}
