// claude-code-buddy — trình phát animation nền trong suốt cho macOS.
// Phát chuỗi ảnh PNG (frames/0001.png…) + audio.wav trong một thư mục animation,
// ở góc màn hình, luôn nằm trên cùng, không chặn chuột, không hiện icon trên Dock.
//
// Dùng: buddy-player <thư-mục-animation> [--size 360] [--position bottom-right] [--mute] [--loop]
//       position: bottom-right | bottom-left | top-right | top-left
import Cocoa
import AVFoundation

let args = CommandLine.arguments
func opt(_ name: String) -> String? {
    if let i = args.firstIndex(of: name), i + 1 < args.count { return args[i + 1] }
    return nil
}
guard args.count > 1, !args[1].hasPrefix("--") else {
    FileHandle.standardError.write("Dùng: buddy-player <thư-mục-animation> [--size N] [--position P] [--mute] [--loop]\n".data(using: .utf8)!)
    exit(2)
}

let animDir = URL(fileURLWithPath: NSString(string: args[1]).expandingTildeInPath)
let framesDir = animDir.appendingPathComponent("frames")
let width = CGFloat(Double(opt("--size") ?? "") ?? 360)
let position = opt("--position") ?? "bottom-right"
let mute = args.contains("--mute")
let loop = args.contains("--loop")

var fps: Double = 20
if let data = try? Data(contentsOf: animDir.appendingPathComponent("anim.json")),
   let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
   let f = (obj["fps"] as? NSNumber)?.doubleValue, f > 0 {
    fps = f
}

let frames: [URL] = ((try? FileManager.default.contentsOfDirectory(atPath: framesDir.path)) ?? [])
    .filter { $0.lowercased().hasSuffix(".png") }
    .sorted()
    .map { framesDir.appendingPathComponent($0) }
guard !frames.isEmpty, let firstImage = NSImage(contentsOf: frames[0]) else {
    FileHandle.standardError.write("Không tìm thấy khung hình trong \(framesDir.path)\n".data(using: .utf8)!)
    exit(1)
}

func cg(_ url: URL) -> CGImage? {
    guard let img = NSImage(contentsOf: url) else { return nil }
    return img.cgImage(forProposedRect: nil, context: nil, hints: nil)
}

let height = width * firstImage.size.height / max(1, firstImage.size.width)

let app = NSApplication.shared
app.setActivationPolicy(.accessory)

let screen = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame
let margin: CGFloat = 16
var origin = NSPoint(x: screen.maxX - width - margin, y: screen.minY + margin)
switch position {
case "bottom-left": origin = NSPoint(x: screen.minX + margin, y: screen.minY + margin)
case "top-right":   origin = NSPoint(x: screen.maxX - width - margin, y: screen.maxY - height - margin)
case "top-left":    origin = NSPoint(x: screen.minX + margin, y: screen.maxY - height - margin)
default: break
}
let frameRect = NSRect(origin: origin, size: NSSize(width: width, height: height))

let win = NSWindow(contentRect: frameRect, styleMask: .borderless, backing: .buffered, defer: false)
win.isOpaque = false
win.backgroundColor = .clear
win.hasShadow = false
win.level = .floating
win.ignoresMouseEvents = true
win.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]

let view = NSView(frame: NSRect(origin: .zero, size: frameRect.size))
view.wantsLayer = true
view.layer?.backgroundColor = NSColor.clear.cgColor
let layer = CALayer()
layer.frame = view.bounds
layer.contentsGravity = .resizeAspect
layer.backgroundColor = NSColor.clear.cgColor
layer.actions = ["contents": NSNull()]   // không làm mờ chuyển cảnh giữa các khung
layer.contents = cg(frames[0])
view.layer?.addSublayer(layer)
win.contentView = view

var audio: AVAudioPlayer? = nil
if !mute {
    let wav = animDir.appendingPathComponent("audio.wav")
    if FileManager.default.fileExists(atPath: wav.path) {
        audio = try? AVAudioPlayer(contentsOf: wav)
        audio?.prepareToPlay()
    }
}

var start = CACurrentMediaTime()
var last = 0
win.orderFrontRegardless()
audio?.play()

let timer = Timer(timeInterval: 1.0 / (fps * 2), repeats: true) { _ in
    var idx = Int((CACurrentMediaTime() - start) * fps)
    if idx >= frames.count {
        if loop {
            start = CACurrentMediaTime()
            idx = 0
            audio?.currentTime = 0
            audio?.play()
        } else {
            NSApp.terminate(nil)
            return
        }
    }
    if idx != last {
        last = idx
        layer.contents = cg(frames[idx])
    }
}
RunLoop.main.add(timer, forMode: .common)
app.run()
