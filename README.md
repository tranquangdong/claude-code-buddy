# Claude Code Buddy 🤖

Một "bạn đồng hành" nhỏ cho **Claude Code** trên **macOS** và **Windows**:

1. **Animation khi Claude đang làm việc**: Claude nghĩ quá 20 giây thì một robot pixel hiện ở góc màn hình, ngồi gõ code vất vả. Bạn có thể thay bằng video/GIF của riêng mình.
2. **Animation khi Claude làm xong**: robot nhảy cẫng lên báo *"Anh ơi, em làm xong rồi ạ, anh kiểm tra và feedback lại cho em nhé!"* kèm tiếng ting ting.
3. **Usage trên thanh menu / khay hệ thống**: luôn thấy % đã dùng của phiên 5 giờ và của tuần, kèm giờ reset, lấy từ số liệu chính thức của Claude Code. Không cần cookie, không cần đăng nhập thêm.

<p align="center"><img src="docs/preview.gif" width="240" alt="preview"></p>

Animation có **nền trong suốt thật** (chuỗi ảnh PNG có kênh alpha), luôn nằm trên cùng và **click xuyên qua**, nên không cản bạn làm việc.

> *English: A small companion for Claude Code on macOS & Windows: a transparent overlay animation while Claude works, a "done!" animation when it finishes, and your 5-hour / weekly usage in the menu bar (macOS) or system tray (Windows), read from Claude Code's official status-line data. UI text is in Vietnamese; see `config.json` to customize.*

---

## Cài đặt

### macOS

Cần Xcode Command Line Tools (để biên dịch). Nếu chưa có, chạy `xcode-select --install`.

```bash
git clone https://github.com/tranquangdong/claude-code-buddy.git
cd claude-code-buddy
./macos/install.sh
```

### Windows

Cần Windows 10/11 với PowerShell 5.1 (có sẵn trong Windows).

```powershell
git clone https://github.com/tranquangdong/claude-code-buddy.git
cd claude-code-buddy
powershell -ExecutionPolicy Bypass -File .\windows\install.ps1
```

Trình cài đặt sẽ:
- chép mọi thứ vào `~/.claude-buddy` (Windows: `%USERPROFILE%\.claude-buddy`);
- thêm hook `UserPromptSubmit` và `Stop`, cùng `statusLine`, vào `~/.claude/settings.json`. File cũ được sao lưu thành `settings.json.claude-buddy.bak`, và status line cũ (nếu có) được lưu lại để khôi phục khi gỡ;
- cài app usage tự chạy khi đăng nhập (macOS dùng LaunchAgent, Windows dùng shortcut trong thư mục Startup);
- chạy thử animation "xong việc".

Sau khi cài, **mở lại Claude Code** để hook có hiệu lực.

Tuỳ chọn: `--no-usage-bar` / `--no-statusline` (macOS), `-NoUsageTray` / `-NoStatusLine` (Windows).

---

## Tuỳ chỉnh: `~/.claude-buddy/config.json`

```json
{
  "working_animation": "robot-working",
  "done_animation": "robot-done",
  "working_delay_seconds": 20,
  "done_min_seconds": 20,
  "loop_working": false,
  "size": 360,
  "position": "bottom-right",
  "mute": false
}
```

| Khoá | Ý nghĩa |
|---|---|
| `working_animation` | Animation khi Claude đang làm (tên thư mục trong `animations/`), hoặc `"none"` để tắt |
| `done_animation` | Animation khi Claude làm xong, hoặc `"none"` để tắt |
| `working_delay_seconds` | Claude nghĩ quá bao nhiêu giây thì hiện animation "đang làm" |
| `done_min_seconds` | Việc kéo dài ít nhất bao nhiêu giây thì mới hiện animation "xong" (để câu trả lời nhanh không bị làm phiền) |
| `loop_working` | `true` để animation "đang làm" lặp đến khi Claude xong |
| `size` | Chiều ngang cửa sổ animation (px) |
| `position` | `bottom-right`, `bottom-left`, `top-right`, `top-left` |
| `mute` | `true` để tắt tiếng |

Sửa xong là có hiệu lực ngay, không cần cài lại.

### Animation có sẵn

| Tên | Mô tả |
|---|---|
| `robot-working` | Robot pixel gõ code, mồ hôi nhễ nhại, đồng hồ deadline đếm ngược (7,5 giây) |
| `robot-done` | Robot nhảy cẫng báo xong việc, kèm pháo giấy và tiếng ting ting (6,5 giây) |
| `stickman-typing` | Người que gõ phím chạy deadline, cuối cùng gục xuống ngủ (10 giây) |
| `stickman-crowd` | 9 người que (mẹ, sếp, shipper, bà ngoại…) giục "Mẹ đếm tới ba nha!" (29 giây) |

### Dùng video / GIF của bạn

Cần **ffmpeg**: macOS `brew install ffmpeg`, Windows `winget install Gyan.FFmpeg`.

```bash
# macOS
~/.claude-buddy/tools/make-animation.sh my-cat.gif cat-working --use working
# video phông xanh: xoá nền màu xanh lá
~/.claude-buddy/tools/make-animation.sh greenscreen.mp4 dance --chroma 00FF00 --use done
```
```powershell
# Windows
powershell -ExecutionPolicy Bypass -File $env:USERPROFILE\.claude-buddy\tools\make-animation.ps1 my-cat.gif cat-working -Use working
```

- Video có sẵn kênh trong suốt (ProRes 4444 `.mov`, WebM VP9 alpha, GIF trong suốt) giữ nguyên độ trong suốt.
- Video thường (mp4) sẽ hiện cả nền. Dùng `--chroma` / `-Chroma` để xoá một màu nền.
- Âm thanh trong video (nếu có) được giữ lại.

Một animation chỉ là một thư mục `animations/<tên>/` gồm `frames/0001.png, 0002.png…`, `audio.wav` (không bắt buộc) và `anim.json` (`{"fps": 20}`). Bạn cũng có thể tự tạo thư mục theo cấu trúc này.

### Chạy thử

```bash
~/.claude-buddy/macos/hook.sh test-working      # hoặc test-done
```
```powershell
powershell -ExecutionPolicy Bypass -File $env:USERPROFILE\.claude-buddy\windows\hook.ps1 test-working
```

---

## Usage trên thanh menu / khay hệ thống

- **macOS**: thanh menu hiện `● 5h 23%  7d 41%`. Bấm vào để xem giờ reset, thời gian còn lại, lần cập nhật gần nhất, và nút mở trang Usage trên claude.ai.
- **Windows**: biểu tượng tròn ở khay hệ thống hiện % của phiên 5 giờ. Di chuột vào để xem tooltip, bấm chuột trái để xem chi tiết, bấm chuột phải để mở menu.
- Màu: 🟢 dưới 50%, 🟠 dưới 80%, 🔴 từ 80% trở lên (lấy mức cao nhất giữa 5 giờ và 7 ngày).

**Số liệu lấy từ đâu?** Mỗi câu trả lời của máy chủ Anthropic có kèm thông tin hạn mức, và Claude Code chuyển thông tin đó cho status line (trường `rate_limits`). Script `statusline` của Buddy ghi nó ra `~/.claude-buddy/usage-latest.json`, rồi app usage đọc file này. Không dùng mạng, không dùng cookie, không tốn thêm token.

**Lưu ý:**
- Chỉ có với tài khoản **Claude Pro / Max** đăng nhập trong Claude Code, và chỉ xuất hiện sau câu trả lời đầu tiên trong phiên.
- Số liệu **chỉ làm mới khi bạn dùng Claude Code**. Hạn mức dùng chung với app Claude (web/desktop/điện thoại), nhưng chat trên app không làm mới con số. Dòng "Cập nhật … phút trước" cho biết số liệu cũ bao lâu.

---

## Câu hỏi thường gặp

**Animation không hiện khi chat trong app Claude?** Hook chỉ chạy trong **Claude Code**, tức là lệnh `claude` trong terminal hoặc tab **Code** trong app Claude Desktop. Tab Chat, claude.ai và app điện thoại không có hook.

**Gõ "hi" mà không thấy gì?** Đó là thiết kế: câu trả lời nhanh hơn `working_delay_seconds` / `done_min_seconds` thì không hiện animation. Muốn thử thì dùng `test-working` / `test-done`, hoặc hạ hai số này xuống.

**Hai biểu tượng usage cùng lúc?** Bản mới chỉ cho chạy một bản app. Nếu vẫn thấy hai, có thể bạn còn bản cài tay cũ. Chạy lại trình cài đặt, nó sẽ dọn bản cũ.

**macOS báo không mở được / Windows chặn script?** Trên macOS, app được biên dịch ngay trên máy bạn nên không bị Gatekeeper chặn. Trên Windows, trình cài đặt chạy với `-ExecutionPolicy Bypass` và tự `Unblock-File`.

---

## Gỡ cài đặt

```bash
./macos/uninstall.sh
```
```powershell
powershell -ExecutionPolicy Bypass -File .\windows\uninstall.ps1
```
Trình gỡ sẽ xoá hook, khôi phục status line cũ, tắt app usage, và hỏi bạn có muốn xoá `~/.claude-buddy` không.

---

## Cấu trúc repo

```
animations/        robot-working, robot-done, stickman-typing, stickman-crowd
macos/             buddy-player.swift, usage-bar.swift, hook.sh, statusline.sh, install.sh, uninstall.sh
windows/           player.ps1, usage-tray.ps1, hook.ps1, statusline.ps1, install.ps1, uninstall.ps1
tools/             make-animation.sh / .ps1: biến video/GIF thành animation
config.example.json
```

## Giấy phép

MIT, xem [LICENSE](LICENSE). Nhân vật robot pixel và người que là tranh vẽ gốc của dự án.

Đây là dự án cá nhân, **không liên kết với và không được Anthropic xác nhận**. "Claude" và "Claude Code" là nhãn hiệu của Anthropic.
