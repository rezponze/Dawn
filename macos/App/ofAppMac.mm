// Native macOS window, input and main loop behind ofSetupOpenGL / ofRunApp.
#import <Cocoa/Cocoa.h>
#include "ofMain.h"
#include "Fx.h"
#include "Ui.h"

static int gWidth = 320, gHeight = 480;
static float gFrameRate = 0;
static ofSimpleApp *gApp = nullptr;

int ofGetWidth() { return gWidth; }
int ofGetHeight() { return gHeight; }
int ofGetScreenWidth() { return gWidth; }
int ofGetScreenHeight() { return gHeight; }
float ofGetFrameRate() { return gFrameRate; }

int ofGetElapsedTimeMillis() {
	static const NSTimeInterval start = NSProcessInfo.processInfo.systemUptime;
	return (NSProcessInfo.processInfo.systemUptime - start) * 1000;
}

@interface GameView : NSOpenGLView
@end

@implementation GameView {
	NSTimer *_timer;
	NSTimeInterval _lastFrame;
}

- (instancetype)initWithFrame:(NSRect)frame {
	const NSOpenGLPixelFormatAttribute attributes[] = {
		NSOpenGLPFAOpenGLProfile, NSOpenGLProfileVersionLegacy, // the game uses fixed-function GL
		NSOpenGLPFAAccelerated, NSOpenGLPFADoubleBuffer,
		NSOpenGLPFAColorSize, 24, // depth and antialiasing live in the renderer's own buffers
		0
	};
	NSOpenGLPixelFormat *format = [[[NSOpenGLPixelFormat alloc] initWithAttributes:attributes] autorelease];
	self = [super initWithFrame:frame pixelFormat:format];
	self.wantsBestResolutionOpenGLSurface = YES;
	return self;
}

- (void)start {
	[self.openGLContext makeCurrentContext];
	gApp->setup();
	// The animation advances once per frame, so the rate is fixed at the
	// iPhone's 60 Hz rather than following the display (120 Hz on ProMotion).
	_timer = [NSTimer timerWithTimeInterval:1.0 / 60.0 target:self selector:@selector(tick) userInfo:nil repeats:YES];
	[NSRunLoop.mainRunLoop addTimer:_timer forMode:NSRunLoopCommonModes];
}

// View points per logical pixel: the 320x480 game area always fits, and any
// extra window space shows more of the scene.
- (CGFloat)gameScale {
	return MAX(MIN(self.bounds.size.width / gWidth, self.bounds.size.height / gHeight), 0.1);
}

- (void)tick {
	const NSTimeInterval now = NSProcessInfo.processInfo.systemUptime;
	if (_lastFrame > 0 && now > _lastFrame) gFrameRate = gFrameRate * 0.9f + 0.1f / (now - _lastFrame);
	_lastFrame = now;

	[self.openGLContext makeCurrentContext];
	const NSSize pixels = [self convertRectToBacking:self.bounds].size;
	const CGFloat scale = self.gameScale;
	const float viewW = self.bounds.size.width / scale, viewH = self.bounds.size.height / scale;
	if (pixels.width < 1 || pixels.height < 1) return;

	ofSetupScreen(viewW, viewH);
	ui::setView(viewW, viewH);
	glLineWidth(MAX(1.0, pixels.height / viewH));
	fx::beginFrame(pixels.width, pixels.height, viewW, viewH);
	gApp->update();
	gApp->draw();
	fx::endFrame();
	[self.openGLContext flushBuffer];
}

- (void)drawRect:(NSRect)dirtyRect {} // drawn by -tick

// Window position in the game's logical pixels
- (NSPoint)gamePoint:(NSEvent *)event {
	const NSPoint p = [self convertPoint:event.locationInWindow fromView:nil];
	const CGFloat scale = self.gameScale;
	return NSMakePoint((p.x - NSMidX(self.bounds)) / scale + gWidth / 2.0,
	                   (NSMidY(self.bounds) - p.y) / scale + gHeight / 2.0);
}

- (void)mouseMoved:(NSEvent *)event {
	const NSPoint p = [self gamePoint:event];
	ui::mouse(p.x, p.y);
	gApp->mouseMoved(p.x, p.y);
}

- (void)mouseDown:(NSEvent *)event {
	const NSPoint p = [self gamePoint:event];
	gApp->mousePressed(p.x, p.y, 0);
}

- (void)mouseDragged:(NSEvent *)event {
	const NSPoint p = [self gamePoint:event];
	ui::mouse(p.x, p.y);
	gApp->mouseDragged(p.x, p.y, 0);
}

- (void)mouseUp:(NSEvent *)event {
	const NSPoint p = [self gamePoint:event];
	gApp->mouseReleased(p.x, p.y, 0);
}

- (BOOL)acceptsFirstResponder { return YES; }

- (void)keyDown:(NSEvent *)event {
	if (event.characters.length && !event.isARepeat) gApp->keyPressed([event.characters characterAtIndex:0]);
}

- (void)keyUp:(NSEvent *)event {
	if (event.characters.length) gApp->keyReleased([event.characters characterAtIndex:0]);
}
@end

@interface AppDelegate : NSObject <NSApplicationDelegate>
@end

@implementation AppDelegate {
	NSWindow *_window;
}

- (void)buildMenu {
	NSString *name = NSRunningApplication.currentApplication.localizedName;
	NSMenu *bar = [[[NSMenu alloc] init] autorelease];

	NSMenu *app = [[[NSMenu alloc] init] autorelease];
	[app addItemWithTitle:[@"About " stringByAppendingString:name] action:@selector(orderFrontStandardAboutPanel:) keyEquivalent:@""];
	[app addItem:NSMenuItem.separatorItem];
	[app addItemWithTitle:[@"Hide " stringByAppendingString:name] action:@selector(hide:) keyEquivalent:@"h"];
	[app addItem:NSMenuItem.separatorItem];
	[app addItemWithTitle:[@"Quit " stringByAppendingString:name] action:@selector(terminate:) keyEquivalent:@"q"];
	[bar addItemWithTitle:@"" action:nil keyEquivalent:@""].submenu = app;

	NSMenu *window = [[[NSMenu alloc] initWithTitle:@"Window"] autorelease];
	[window addItemWithTitle:@"Close" action:@selector(performClose:) keyEquivalent:@"w"];
	[window addItemWithTitle:@"Minimize" action:@selector(performMiniaturize:) keyEquivalent:@"m"];
	NSMenuItem *full = [window addItemWithTitle:@"Toggle Full Screen" action:@selector(toggleFullScreen:) keyEquivalent:@"f"];
	full.keyEquivalentModifierMask = NSEventModifierFlagCommand | NSEventModifierFlagControl;
	[bar addItemWithTitle:@"" action:nil keyEquivalent:@""].submenu = window;

	NSApp.mainMenu = bar;
	NSApp.windowsMenu = window;
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
	[self buildMenu];

	const NSRect frame = NSMakeRect(0, 0, 1080, 720);
	_window = [[NSWindow alloc] initWithContentRect:frame
	                                      styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
	                                                NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable
	                                        backing:NSBackingStoreBuffered
	                                          defer:NO];
	_window.releasedWhenClosed = NO;
	_window.title = @"AI Dawn";
	_window.backgroundColor = [NSColor colorWithSRGBRed:0.03 green:0.03 blue:0.037 alpha:1];
	_window.colorSpace = NSColorSpace.sRGBColorSpace;
	_window.acceptsMouseMovedEvents = YES;
	_window.titlebarAppearsTransparent = YES;
	_window.appearance = [NSAppearance appearanceNamed:NSAppearanceNameDarkAqua];
	_window.contentMinSize = NSMakeSize(gWidth, gHeight);
	_window.collectionBehavior = NSWindowCollectionBehaviorFullScreenPrimary;

	GameView *view = [[[GameView alloc] initWithFrame:frame] autorelease];
	_window.contentView = view;
	[_window center];
	[_window setFrameAutosaveName:@"Main"];
	[_window makeFirstResponder:view];
	[_window makeKeyAndOrderFront:nil];
	[NSApp activateIgnoringOtherApps:YES];
	[view start];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender { return YES; }
- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)app { return YES; }
@end

void ofSetupOpenGL(int w, int h, int) {
	gWidth = w;
	gHeight = h;
}

void ofRunApp(ofSimpleApp *app) {
	gApp = app;
	ofGetElapsedTimeMillis(); // start the clock
	@autoreleasepool {
		[NSApplication sharedApplication];
		NSApp.activationPolicy = NSApplicationActivationPolicyRegular;
		static AppDelegate *delegate = [[AppDelegate alloc] init];
		NSApp.delegate = delegate;
		[NSApp run];
	}
}
