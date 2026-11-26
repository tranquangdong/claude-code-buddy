// claude-code-buddy — Claude usage trên thanh Menu Bar (macOS).
// Đọc số liệu chính thức mà Claude Code gửi cho status line (rate_limits),
// do statusline.sh ghi ra ~/.claude-buddy/usage-latest.json. Không cần cookie hay đăng nhập.
import Cocoa

let buddyDir = NSString(string: "~/.claude-buddy").expandingTildeInPath
let dataPath = buddyDir + "/usage-latest.json"

// Chỉ cho phép một bản chạy cùng lúc
let lockFd = open(buddyDir + "/.usage-bar.lock", O_CREAT | O_RDWR, 0o644)
if lockFd < 0 || flock(lockFd, LOCK_EX | LOCK_NB) != 0 {
    exit(0)
}

struct Win {
    let pct: Double
    let reset: Date?
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var item: NSStatusItem!
    var timer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 15, repeats: true) { [weak self] _ in
            self?.refresh()
        }
    }

    func window(_ rl: [String: Any], _ key: String) -> Win? {
        guard let d = rl[key] as? [String: Any],
              let p = (d["used_percentage"] as? NSNumber)?.doubleValue else { return nil }
        var reset: Date? = nil
        if let r = (d["resets_at"] as? NSNumber)?.doubleValue {
            reset = Date(timeIntervalSince1970: r)
        }
        if let r = reset, r < Date() {
            return Win(pct: 0, reset: nil)   // cửa sổ đã reset
        }
        return Win(pct: p, reset: reset)
    }

    func countdown(_ date: Date) -> String {
        let s = max(0, Int(date.timeIntervalSinceNow))
        let d = s / 86400, h = (s % 86400) / 3600, m = (s % 3600) / 60
        if d > 0 { return "còn \(d) ngày \(h)g" }
        if h > 0 { return "còn \(h)g\(String(format: "%02d", m))p" }
        return "còn \(m)p"
    }

    func fmt(_ date: Date, weekday: Bool) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "vi_VN")
        f.dateFormat = weekday ? "EEEE HH:mm" : "HH:mm"
        return f.string(from: date)
    }

    func color(_ p: Double) -> NSColor {
        if p >= 80 { return .systemRed }
        if p >= 50 { return .systemOrange }
        return .systemGreen
    }

    func info(_ text: String) -> NSMenuItem {
        let mi = NSMenuItem(title: text, action: nil, keyEquivalent: "")
        mi.isEnabled = false
        return mi
    }

    @objc func refresh() {
        var five: Win? = nil
        var week: Win? = nil
        var updated: Date? = nil
        if let attrs = try? FileManager.default.attributesOfItem(atPath: dataPath) {
            updated = attrs[.modificationDate] as? Date
        }
        if let data = FileManager.default.contents(atPath: dataPath),
           let obj = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
           let rl = obj["rate_limits"] as? [String: Any] {
            five = window(rl, "five_hour")
            week = window(rl, "seven_day")
        }

        // Tiêu đề trên thanh menu
        let font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium)
        let title = NSMutableAttributedString()
        func add(_ s: String, _ c: NSColor) {
            title.append(NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: c]))
        }
        if five == nil && week == nil {
            add("● ", .secondaryLabelColor)
            add("Claude —", .labelColor)
        } else {
            let worst = max(five?.pct ?? 0, week?.pct ?? 0)
            add("● ", color(worst))
            if let f = five { add("5h \(Int(f.pct.rounded()))%", .labelColor) }
            if five != nil && week != nil { add("  ", .labelColor) }
            if let w = week { add("7d \(Int(w.pct.rounded()))%", .labelColor) }
        }
        item.button?.attributedTitle = title

        // Menu chi tiết khi bấm vào
        let menu = NSMenu()
        if let f = five {
            var s = "Phiên 5 giờ: \(Int(f.pct.rounded()))%"
            if let r = f.reset { s += " · reset \(fmt(r, weekday: false)) (\(countdown(r)))" }
            menu.addItem(info(s))
        }
        if let w = week {
            var s = "Tuần (7 ngày): \(Int(w.pct.rounded()))%"
            if let r = w.reset { s += " · reset \(fmt(r, weekday: true)) (\(countdown(r)))" }
            menu.addItem(info(s))
        }
        if five == nil && week == nil {
            menu.addItem(info("Chưa có dữ liệu: mở Claude Code và gửi 1 lệnh"))
        }
        if let u = updated {
            let mins = Int(-u.timeIntervalSinceNow / 60)
            menu.addItem(info("Cập nhật \(fmt(u, weekday: false)) (\(mins) phút trước, từ Claude Code)"))
        }
        menu.addItem(NSMenuItem.separator())
        let web = NSMenuItem(title: "Mở trang Usage trên claude.ai", action: #selector(openWeb), keyEquivalent: "u")
        web.target = self
        menu.addItem(web)
        let rf = NSMenuItem(title: "Làm mới", action: #selector(refresh), keyEquivalent: "r")
        rf.target = self
        menu.addItem(rf)
        let q = NSMenuItem(title: "Thoát", action: #selector(quit), keyEquivalent: "q")
        q.target = self
        menu.addItem(q)
        item.menu = menu
    }

    @objc func openWeb() {
        if let url = URL(string: "https://claude.ai/settings/usage") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc func quit() {
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
