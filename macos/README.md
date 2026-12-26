# AI Dawn for macOS

Open `AIDawn-macOS.xcodeproj` in Xcode and press Run, or:

    xcodebuild -project macos/AIDawn-macOS.xcodeproj -scheme "AI Dawn" -configuration Release -derivedDataPath macos/build build

Requires macOS 12 or later. No external dependencies.

- `../src`: the game itself (levels, rules, screens)
- `Render`: `Fx` draws the scene (bloom, lighting, particles), `Ui` the text and buttons
- `Compat`: small stand-ins for the openFrameworks calls the game uses
- `App`: window, input, main loop and icon

The scoring files (`keyboardManager`, `button`, `uploadManager`, `ofxiWebUploader`,
`stageFour`) are left as they were in `src` but are not part of this build.

Controls: click the nodes. Return or Space presses the main button, Escape opens the
reset panel, Control-Command-F toggles full screen.
