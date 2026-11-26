#!/bin/bash
# claude-code-buddy — gỡ cài đặt trên macOS.
DEST="$HOME/.claude-buddy"
SETTINGS="$HOME/.claude/settings.json"
PLIST="$HOME/Library/LaunchAgents/com.claudebuddy.usagebar.plist"

launchctl unload "$PLIST" 2>/dev/null; rm -f "$PLIST"
pkill -f "\.claude-buddy/bin/" 2>/dev/null

if [ -f "$SETTINGS" ]; then
  DEST="$DEST" /usr/bin/python3 - "$SETTINGS" <<'EOF'
import json, os, sys
p = sys.argv[1]; dest = os.environ["DEST"]
d = json.load(open(p))
hooks = d.get("hooks", {})
for ev in list(hooks):
    hooks[ev] = [e for e in hooks[ev] if "claude-buddy" not in json.dumps(e)]
    if not hooks[ev]:
        del hooks[ev]
if not hooks:
    d.pop("hooks", None)
if "claude-buddy" in json.dumps(d.get("statusLine", "")):
    prev = os.path.join(dest, "previous-statusline.json")
    if os.path.exists(prev):
        d["statusLine"] = json.load(open(prev))
    else:
        d.pop("statusLine", None)
json.dump(d, open(p, "w"), indent=2, ensure_ascii=False)
print("Đã gỡ hook và status line khỏi settings.json")
EOF
fi

read -r -p "Xoá luôn thư mục $DEST (gồm config và animation tự tạo)? [y/N] " yn
[ "$yn" = "y" ] || [ "$yn" = "Y" ] && rm -rf "$DEST" && echo "Đã xoá $DEST"
echo "Gỡ xong."
