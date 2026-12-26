#pragma once
#include "ofMain.h"

class ofxALSoundPlayer {
public:
	ofxALSoundPlayer() {}
	~ofxALSoundPlayer();
	ofxALSoundPlayer(const ofxALSoundPlayer &) = delete;
	ofxALSoundPlayer &operator=(const ofxALSoundPlayer &) = delete;

	void loadSound(const string &path) { load(path, false); }
	void loadLoopingSound(const string &path) { load(path, true); }
	void setVolume(float volume);
	void play(); // from the start
	void stop();
	float level(); // current loudness, 0..1
	void vibrate(); // taps the trackpad on Macs that support it

private:
	void load(const string &path, bool loops);
	void *player = nullptr; // AVAudioPlayer, retained
};
