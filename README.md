# mac-invisible-overlay

A ~80-line Swift sample of a **floating macOS window that screen sharing can't see**: the core technique behind AI meeting and interview copilots like Cluely, Parakeet AI and [Calmly](https://calmly-site.pages.dev).

- Hidden from Zoom, Google Meet and Teams screen sharing, screen recorders and `screencapture`
- Floats above other windows, on every Space and over full-screen apps
- Doesn't steal focus from the app you're in (non-activating panel)
- Global **⌥Space** show/hide hotkey without the Accessibility permission (Carbon `RegisterEventHotKey`)
- No Dock icon

## Run it

```bash
swiftc -O -parse-as-library InvisibleOverlay.swift -o InvisibleOverlay
./InvisibleOverlay
```

Then share your screen, or take a screenshot with `screencapture -x shot.png`. The window isn't in it.

## How it works

```swift
window.sharingType = .none
```

`NSWindow.sharingType = .none` tells the window server to leave the window out of every capture: ScreenCaptureKit, `CGWindowListCreateImage`, screenshots and video-call screen sharing. Combine it with:

| Setting | Why |
|---|---|
| `NSPanel` + `.nonactivatingPanel` | Clicking it doesn't take focus from your browser or call app |
| `level = .floating` | Stays on top |
| `collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]` | Follows you across Spaces and full-screen apps |
| `setActivationPolicy(.accessory)` | No Dock icon or ⌘-Tab entry |

**Caveats:** system tooltips, menus and sheets are separate windows and **are** captured, so draw any hint text inside your own panel. And no technique beats every proctoring tool, so check the rules of your meeting or exam.

## Want the finished app?

[Calmly](https://calmly-site.pages.dev) is built on this technique. It listens to your interview, answers the moment the question ends, and solves what's on your screen. The app itself isn't open source; this sample is.

See also: [awesome-ai-interview-copilots](https://github.com/Andrew-2120042/awesome-ai-interview-copilots), a list of open-source and paid interview copilots.

## License

MIT
