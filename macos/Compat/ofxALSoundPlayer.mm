#import <AVFAudio/AVFAudio.h>
#import <AppKit/AppKit.h>
#include "ofxALSoundPlayer.h"

static AVAudioPlayer *P(void *p) { return (AVAudioPlayer *)p; }

ofxALSoundPlayer::~ofxALSoundPlayer() { [P(player) release]; }

void ofxALSoundPlayer::load(const string &path, bool loops) {
	NSError *error = nil;
	NSURL *url = [NSURL fileURLWithPath:@(path.c_str())];
	[P(player) release];
	player = [[AVAudioPlayer alloc] initWithContentsOfURL:url error:&error];
	if (!player) NSLog(@"Could not load sound %@: %@", url.path, error);
	P(player).numberOfLoops = loops ? -1 : 0;
	P(player).meteringEnabled = YES;
	[P(player) prepareToPlay];
}

void ofxALSoundPlayer::setVolume(float volume) { P(player).volume = volume; }

void ofxALSoundPlayer::play() {
	P(player).currentTime = 0;
	[P(player) play];
}

void ofxALSoundPlayer::stop() {
	[P(player) stop];
	P(player).currentTime = 0;
}

float ofxALSoundPlayer::level() {
	if (!P(player).playing) return 0;
	[P(player) updateMeters];
	return fminf(powf(10, [P(player) averagePowerForChannel:0] / 20) * 2.5f, 1);
}

void ofxALSoundPlayer::vibrate() {
	[NSHapticFeedbackManager.defaultPerformer performFeedbackPattern:NSHapticFeedbackPatternGeneric
	                                                 performanceTime:NSHapticFeedbackPerformanceTimeNow];
}
