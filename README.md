# PixelTrackerDemo

A minimal iOS demo application for the [PixelTracker SDK](../PixelTracker/README.md).

## What it demonstrates

| Feature | How |
|---|---|
| SDK initialization | `AppDelegate` initialises the SDK with a real endpoint URL |
| Pixel attachment | A 40×40 pt red pixel is placed at 2.4× screen height (off-screen on launch) |
| Appearance / disappearance events | Toast notifications + status label update in real time |
| Refresh events | Configurable from the control panel (0 = off, 1–N seconds) |
| Live stats | Appearance counter and next-refresh countdown |
| Lifecycle correctness | `start()` / `stop()` tied to `viewDidAppear` / `viewWillDisappear` |

## Setup

### Option A – XcodeGen (recommended)

```bash
# Install XcodeGen if not already installed
brew install xcodegen

cd PixelTrackerDemo
xcodegen generate
open PixelTrackerDemo.xcodeproj
```

### Option B – Manual Xcode project

1. Create a new **iOS App** project in Xcode 15+ (Storyboard or no storyboard, Swift).
2. Delete the auto-generated `ContentView.swift` / `SceneDelegate.swift` if present.
3. Add the two source files (`AppDelegate.swift`, `ViewController.swift`) to the target.
4. **File › Add Package Dependencies… › Add Local…** and select the `../PixelTracker` folder.
5. Link `PixelTracker` to the app target.
6. Build and run.

## Screen layout

```
┌─────────────────────────┐
│  Zone 1 – blue tint     │  ← visible on launch
│                         │
│  (scroll down)          │
├─────────────────────────┤
│  Zone 2 – middle        │
├─────────────────────────┤
│  Zone 3 – orange tint   │  ← red pixel lives here
│     [RED PIXEL]         │
└─────────────────────────┘
│ Control panel (pinned)  │
│  Status / counter       │
│  − Refresh: 5s +        │
└─────────────────────────┘
```
