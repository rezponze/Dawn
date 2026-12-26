#include "Ui.h"
#include "Fx.h"
#include <map>

static float gViewW = 320, gViewH = 480, gMouseX = -1000, gMouseY = -1000;

static ofTrueTypeFont &font(ui::Size size) {
	static map<int, ofTrueTypeFont> fonts;
	auto it = fonts.find(size);
	if (it == fonts.end()) {
		it = fonts.emplace(size, ofTrueTypeFont()).first;
		it->second.loadFont("pf_tempesta_seven.ttf", size);
	}
	return it->second;
}

static void setColor(int hex, float alpha) {
	float c[3];
	fx::rgb(hex, c);
	glColor4f(c[0], c[1], c[2], alpha);
}

void ui::setView(float w, float h) { gViewW = w; gViewH = h; }
float ui::left() { return -(gViewW - ofGetWidth()) / 2; }
float ui::right() { return ofGetWidth() - left(); }
float ui::top() { return -(gViewH - ofGetHeight()) / 2; }
float ui::bottom() { return ofGetHeight() - top(); }
void ui::mouse(float x, float y) { gMouseX = x; gMouseY = y; }

void ui::begin() {
	glUseProgram(0);
	glDisable(GL_DEPTH_TEST);
	ofEnableAlphaBlending();
}

void ui::end() { ofDisableAlphaBlending(); }

float ui::textWidth(const string &s, Size size) { return font(size).stringWidth(s); }

void ui::text(const string &s, float x, float y, Size size, int color, float alpha, Align align) {
	if (align != LEFT) x -= textWidth(s, size) * (align == CENTER ? 0.5f : 1);
	setColor(color, alpha);
	font(size).drawString(s, roundf(x), y);
}

void ui::story(const char *title, const vector<string> &lines, float x, float y, float seconds, int color) {
	float width = textWidth(title, MEDIUM), height = 26;
	for (const string &line : lines) {
		width = fmaxf(width, textWidth(line, SMALL));
		height += line.empty() ? 8 : 13;
	}
	fill({x - 8, y - 20, width + 16, height + 18}, 0x050507, 0.72f); // keeps the network off the text

	int budget = seconds * 75;
	const string head = string(title).substr(0, budget);
	text(head, x, y, MEDIUM, color);
	budget -= strlen(title);
	float cursorX = x + textWidth(head, MEDIUM) + 3, cursorY = y, cursorH = 12;
	y += 26;
	for (const string &line : lines) {
		if (budget <= 0) break;
		const string part = line.substr(0, budget);
		text(part, x, y, SMALL, color, 0.85f);
		if (!line.empty()) { cursorX = x + textWidth(part, SMALL) + 2; cursorY = y; cursorH = 7; }
		budget -= line.size();
		y += line.empty() ? 8 : 13;
	}
	if (fmodf(seconds, 0.8f) < 0.5f) fill({cursorX, cursorY - cursorH, cursorH * 0.6f, cursorH}, color, 1);
}

void ui::fill(const Rect &r, int color, float alpha) {
	setColor(color, alpha);
	ofRect(r.x, r.y, r.w, r.h);
}

static void cutCorners(const ui::Rect &r, float cut) {
	glVertex2f(r.x + cut, r.y);
	glVertex2f(r.x + r.w, r.y);
	glVertex2f(r.x + r.w, r.y + r.h - cut);
	glVertex2f(r.x + r.w - cut, r.y + r.h);
	glVertex2f(r.x, r.y + r.h);
	glVertex2f(r.x, r.y + cut);
}

void ui::frame(const Rect &r, int color, float alpha) {
	setColor(color, alpha);
	glBegin(GL_LINE_LOOP);
	cutCorners(r, 7);
	glEnd();
}

void ui::button(const Rect &r, const string &label, int color, bool primary) {
	const bool hover = r.contains(gMouseX, gMouseY);
	const bool solid = primary != hover || (primary && hover);
	const float pulse = primary ? 0.70f + 0.08f * sinf(fx::time() * 3.5f) : 0.9f;
	setColor(color, solid ? (hover ? 0.9f : pulse) : 0.10f);
	glBegin(GL_POLYGON);
	cutCorners(r, 7);
	glEnd();
	if (hover && primary) frame({r.x - 4, r.y - 4, r.w + 8, r.h + 8}, color, 0.8f);
	if (!solid) frame(r, color, 0.7f);
	const Size size = r.h > 32 ? MEDIUM : SMALL;
	text(label, r.x + r.w / 2, r.y + r.h / 2 + (size == MEDIUM ? 5 : 3), size, solid ? 0x000000 : color, 1, CENTER);
}

ui::Rect ui::mainButton() { return {ofGetWidth() / 2 - 62.0f, 326, 124, 34}; }
ui::Rect ui::resetButton() { return {right() - 66, bottom() - 30, 54, 20}; }
ui::Rect ui::confirmButton() { return {ofGetWidth() / 2 - 104.0f, 250, 96, 30}; }
ui::Rect ui::cancelButton() { return {ofGetWidth() / 2 + 8.0f, 250, 96, 30}; }
