#!/bin/bash
# claude-code-buddy — status line cho Claude Code (macOS).
# Lưu số liệu usage chính thức (rate_limits) ra ~/.claude-buddy/usage-latest.json
# để app trên thanh menu đọc, đồng thời in một dòng trạng thái ngắn.
input=$(cat)
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
F="$ROOT/usage-latest.json"
case "$input" in
  *rate_limits*) printf '%s' "$input" > "$F.tmp" && mv "$F.tmp" "$F" ;;
esac
printf '%s' "$input" | /usr/bin/python3 -c '
import json, sys
d = json.load(sys.stdin)
m = (d.get("model") or {}).get("display_name", "Claude")
r = d.get("rate_limits") or {}
p = []
for k, l in (("five_hour", "5h"), ("seven_day", "7d")):
    v = (r.get(k) or {}).get("used_percentage")
    if v is not None:
        p.append("%s %d%%" % (l, round(v)))
c = (d.get("context_window") or {}).get("used_percentage")
if c is not None:
    p.append("ctx %d%%" % round(c))
print("[%s] %s" % (m, " · ".join(p)))
' 2>/dev/null || echo "Claude"
