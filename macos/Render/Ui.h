#pragma once
#include "ofMain.h"

// UI toolkit in logical pixels. The game area is 320x480; on wider or taller
// windows left/right/top/bottom reach out to the window's edges.
namespace ui {

struct Rect {
	float x, y, w, h;
	bool contains(float px, float py) const { return px >= x && px <= x + w && py >= y && py <= y + h; }
};
enum Align { LEFT, CENTER, RIGHT };
enum Size { SMALL = 6, MEDIUM = 12, LARGE = 18, HUGE_ = 30 }; // points, multiples keep the pixel font crisp

void setView(float width, float height);
float left();
float right();
float top();
float bottom();

void begin(); // draw flat on the screen, whatever the stage camera is doing
void end();
void mouse(float x, float y);

void text(const string &s, float x, float y, Size size, int color, float alpha = 1, Align align = LEFT);
float textWidth(const string &s, Size size);
// Types the lines out one character at a time; `title` is larger
void story(const char *title, const vector<string> &lines, float x, float y, float seconds, int color);
void fill(const Rect &r, int color, float alpha);
void frame(const Rect &r, int color, float alpha); // cut corners
void button(const Rect &r, const string &label, int color, bool primary);

// Shared layout, used both to draw and to detect clicks
Rect mainButton();   // BEGIN / OK / RESTART
Rect resetButton();  // in-game, bottom right
Rect confirmButton();
Rect cancelButton();

}
