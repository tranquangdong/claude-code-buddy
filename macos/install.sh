#!/bin/bash
# claude-code-buddy — cài đặt cho macOS.
# Chạy từ thư mục repo:  ./macos/install.sh
#   --no-usage-bar     không cài app usage trên thanh menu
#   --no-statusline    không thay status line của Claude Code
set -e
SRC="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$HOME/.claude-buddy"
SETTINGS="$HOME/.claude/settings.json"
PLIST="$HOME/Library/LaunchAgents/com.claudebuddy.usagebar.plist"
USAGE_BAR=1; STATUSLINE=1
for a in "$@"; do
  case "$a" in
    --no-usage-bar) USAGE_BAR=0 ;;
    --no-statusline) STATUSLINE=0 ;;
  esac
done

say() { printf '\033[1;33m▸ %s\033[0m\n' "$1"; }

command -v swiftc >/dev/null || { echo "Thiếu swiftc. Chạy: xcode-select --install  rồi chạy lại."; exit 1; }
[ -x /usr/bin/python3 ] || { echo "Thiếu /usr/bin/python3. Chạy: xcode-select --install  rồi chạy lại."; exit 1; }

say "Dọn bản cũ đang chạy"
pkill -f buddy-player 2>/dev/null || true
pkill -f nguoique-overlay 2>/dev/null || true
launchctl unload "$PLIST" 2>/dev/null || true
pkill -f "\.claude-buddy/bin/usage-bar" 2>/dev/null || true
# bản cài tay trước đây (nếu có)
if [ -f "$HOME/Library/LaunchAgents/com.claude.usagebar.plist" ]; then
  launchctl unload "$HOME/Library/LaunchAgents/com.claude.usagebar.plist" 2>/dev/null || true
  rm -f "$HOME/Library/LaunchAgents/com.claude.usagebar.plist"
fi
pkill -f "claude-usage-bar" 2>/dev/null || true

say "Chép file vào $DEST"
mkdir -p "$DEST/bin" "$DEST/macos" "$DEST/animations" "$HOME/.claude"
if [ "$SRC" != "$DEST" ]; then
  cp -R "$SRC/animations/." "$DEST/animations/"
  cp "$SRC"/macos/*.sh "$SRC"/macos/*.swift "$DEST/macos/"
  mkdir -p "$DEST/tools" && cp "$SRC"/tools/* "$DEST/tools/" 2>/dev/null || true
fi
[ -f "$DEST/config.json" ] || cp "$SRC/config.example.json" "$DEST/config.json"
chmod +x "$DEST"/macos/*.sh "$DEST"/tools/*.sh 2>/dev/null || true

say "Biên dịch trình phát animation"
swiftc -O "$DEST/macos/buddy-player.swift" -o "$DEST/bin/buddy-player"
if [ "$USAGE_BAR" = 1 ]; then
  say "Biên dịch app usage trên thanh menu"
  swiftc -O "$DEST/macos/usage-bar.swift" -o "$DEST/bin/usage-bar"
fi

say "Cấu hình Claude Code (~/.claude/settings.json)"
DEST="$DEST" STATUSLINE="$STATUSLINE" /usr/bin/python3 - "$SETTINGS" <<'EOF'
import json, os, shutil, sys
p = sys.argv[1]
dest = os.environ["DEST"]
d = {}
if os.path.exists(p):
    shutil.copy(p, p + ".claude-buddy.bak")
    with open(p) as f:
        d = json.load(f)
hooks = d.setdefault("hooks", {})
def ours(entry):
    s = json.dumps(entry)
    return "claude-buddy" in s or "nguoique.sh" in s
for ev, arg in (("UserPromptSubmit", "start"), ("Stop", "stop")):
    lst = [e for e in hooks.get(ev, []) if not ours(e)]
    lst.append({"hooks": [{"type": "command", "command": '"%s/macos/hook.sh" %s' % (dest, arg)}]})
    hooks[ev] = lst
if os.environ.get("STATUSLINE") == "1":
    old = d.get("statusLine")
    if old and "claude-buddy" not in json.dumps(old) and "usage-statusline" not in json.dumps(old):
        with open(os.path.join(dest, "previous-statusline.json"), "w") as f:
            json.dump(old, f, indent=2)
        print("   (status line cũ được lưu ở ~/.claude-buddy/previous-statusline.json)")
    d["statusLine"] = {"type": "command", "command": '"%s/macos/statusline.sh"' % dest, "padding": 0}
with open(p, "w") as f:
    json.dump(d, f, indent=2, ensure_ascii=False)
print("   OK (bản sao lưu: settings.json.claude-buddy.bak)")
EOF

if [ "$USAGE_BAR" = 1 ]; then
  say "Cho app usage tự chạy khi đăng nhập"
  mkdir -p "$HOME/Library/LaunchAgents"
  cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>com.claudebuddy.usagebar</string>
  <key>ProgramArguments</key><array><string>$DEST/bin/usage-bar</string></array>
  <key>RunAtLoad</key><true/>
</dict></plist>
EOF
  launchctl load "$PLIST"
fi

say "Chạy thử animation 'xong việc'"
"$DEST/macos/hook.sh" test-done

cat <<EOF

✅ Cài xong!
  • Cấu hình:     $DEST/config.json
  • Animation:    $DEST/animations/
  • Thử lại:      ~/.claude-buddy/macos/hook.sh test-working   (hoặc test-done)
  • Gỡ cài đặt:   ./macos/uninstall.sh
Mở lại Claude Code (tab Code trong app Claude hoặc lệnh 'claude') để hook có hiệu lực.
EOF
