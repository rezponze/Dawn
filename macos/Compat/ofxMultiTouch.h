#pragma once
#include "ofMain.h"

// The game declares touch handlers but plays through the mouse callbacks.
class ofxMultiTouchCustomData {};
class ofxMultiTouchListener {
public:
	virtual ~ofxMultiTouchListener() {}
};
