#pragma once
#include "ofMain.h"
#include "ofxVectorMath.h"

// Scene renderer: HDR scene with bloom, lit nodes, animated links, particles
// and a post-processing pass. Everything between beginFrame and endFrame,
// including the UI, goes through the glow.
namespace fx {

// Frame
void beginFrame(int pixelWidth, int pixelHeight, float viewWidth, float viewHeight);
void endFrame();
float time(); // seconds, advances one 60th per frame

// Mood: colours glide towards these instead of snapping
void theme(int nodeColor, int linkColor);
void energy(float level);  // music level 0..1, drives the background glow
void danger(float amount); // red edges when time runs out
void rgb(int hex, float out[3]);

// Stage: the network space, with its origin in the middle of the screen
void beginStage(float zoom);
void endStage();
bool screenPosition(const ofxVec3f &p, float *x, float *y, float *scale);
void spawned(); // a new node just appeared: animate it in
void tile(const ofxVec3f &centre, float size, bool newest);
void orb(const ofxVec3f &centre, float size, bool newest);
void cube(const ofxVec3f &centre, float size, bool core, bool newest);
void link(const ofxVec3f &from, const ofxVec3f &to, bool newest);
void ambientNetwork(int nodes, float brightness); // decoration behind the menus

// Moments
void burst(const ofxVec3f &p, bool big);
void glitch(float amount);
void flash(float amount);

}
