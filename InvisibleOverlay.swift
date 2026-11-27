// mac-invisible-overlay — a floating macOS window that screen sharing and recordings can't see.
// MIT License. Build: swiftc -O -parse-as-library InvisibleOverlay.swift -o InvisibleOverlay
//
// The trick is one line: `window.sharingType = .none`. macOS then leaves the window out of
// ScreenCaptureKit, screencapture, Zoom/Meet/Teams screen sharing and screen recorders.
import AppKit
import SwiftUI
import Carbon

final class OverlayPanel: NSPanel {
    init() {
        super.init(contentRect: NSRect(x: 0, y: 0, width: 360, height: 220),
                   styleMask: [.borderless, .nonactivatingPanel, .resizable],
                   backing: .buffered, defer: false)
        sharingType = .none                       // ← invisible to screen capture
        level = .floating                          // stays above normal windows
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        isMovableByWindowBackground = true
        backgroundColor = .clear
        isOpaque = false
        hasShadow = true
        contentView = NSHostingView(rootView: OverlayView())
        center()
    }
    override var canBecomeKey: Bool { true }       // allow typing; .nonactivatingPanel keeps the other app active
}

struct OverlayView: View {
    @State private var note = ""
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Only you can see this window").font(.headline)
            Text("Share your screen or run `screencapture -x shot.png` — it won't be in the picture.")
                .font(.callout).foregroundStyle(.secondary)
            TextField("Private notes…", text: $note).textFieldStyle(.roundedBorder)
            Text("⌥Space to show / hide").font(.caption).foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }
}

/// Global ⌥Space hotkey via Carbon (no Accessibility permission needed).
enum HotKey {
    static var handler: () -> Void = {}
    static func register() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            DispatchQueue.main.async { HotKey.handler() }; return noErr
        }, 1, &spec, nil, nil)
        var ref: EventHotKeyRef?
        RegisterEventHotKey(UInt32(kVK_Space), UInt32(optionKey), EventHotKeyID(signature: OSType(0x494E5653), id: 1),
                            GetApplicationEventTarget(), 0, &ref)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    let panel = OverlayPanel()
    func applicationDidFinishLaunching(_ n: Notification) {
        NSApp.setActivationPolicy(.accessory)      // no Dock icon
        panel.orderFrontRegardless()
        HotKey.handler = { [weak self] in
            guard let p = self?.panel else { return }
            p.isVisible ? p.orderOut(nil) : p.orderFrontRegardless()
        }
        HotKey.register()
    }
}

@main
struct Main {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }
}
