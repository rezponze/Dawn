// Minimal native macOS stand-in for the parts of openFrameworks 0.06 (iPhone)
// that AI Dawn uses. The game code in ../src is written against this API.
#pragma once

// System headers come first: the game defines very short enum names and macros
// (A, B, X, Y, OK, WIDTH...) that must not leak into them.
#ifdef __OBJC__
#import <Foundation/Foundation.h>
#endif
#include <CoreGraphics/CoreGraphics.h>
#include <OpenGL/gl.h>
#include <OpenGL/glu.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <iostream>
#include <string>
#include <vector>

using namespace std;

#ifndef PI
#define PI 3.14159265358979323846
#endif

enum { OF_WINDOW = 0, OF_FULLSCREEN = 1 };

class ofSimpleApp {
public:
	virtual ~ofSimpleApp() {}
	virtual void setup() {}
	virtual void update() {}
	virtual void draw() {}
	virtual void keyPressed(int) {}
	virtual void keyReleased(int) {}
	virtual void mouseMoved(int, int) {}
	virtual void mouseDragged(int, int, int) {}
	virtual void mousePressed(int, int, int) {}
	virtual void mouseReleased(int, int, int) {}
	virtual void windowResized(int, int) {}
};

// App lifecycle (App/ofAppMac.mm)
void ofSetupOpenGL(int w, int h, int mode);
void ofRunApp(ofSimpleApp *app);
int ofGetWidth();   // logical size (320x480), whatever the window size
int ofGetHeight();
int ofGetScreenWidth();
int ofGetScreenHeight();
float ofGetFrameRate();
int ofGetElapsedTimeMillis();

// Drawing
void ofRect(float x, float y, float w, float h);
void ofEnableAlphaBlending();
void ofDisableAlphaBlending();
void ofSetupScreen(float viewWidth, float viewHeight);

// Utilities
float ofRandom(float lo, float hi);
string ofToDataPath(const string &path);

struct ofGlyphAtlas;

class ofTrueTypeFont {
public:
	bool loadFont(const string &file, int pointSize);
	void drawString(const string &text, float x, float y);
	float stringWidth(const string &text) const; // widest line

private:
	ofGlyphAtlas *atlas = nullptr; // shared, cached for the app's lifetime
};
