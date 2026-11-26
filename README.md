<div align="center">

# Claude Code Buddy 🤖

**Robot bạn đồng hành cho Claude Code: animation khi Claude đang làm việc, báo khi làm xong, và hiện Usage (giới hạn 5 giờ / 7 ngày) trên thanh menu. Chạy trên macOS và Windows.**

[![License: MIT](https://img.shields.io/badge/License-MIT-orange.svg)](LICENSE)
![macOS](https://img.shields.io/badge/macOS-12%2B-black?logo=apple)
![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D6?logo=windows)
![Claude Code](https://img.shields.io/badge/Claude%20Code-hooks%20%2B%20statusline-D97757)

<img src="docs/demo.gif" width="760" alt="Claude Code Buddy demo: robot gõ code khi Claude đang làm, báo xong việc và usage trên menu bar">

🎬 **[Xem video giới thiệu đầy đủ (32 giây, có tiếng)](docs/promo.mp4)** · 🇬🇧 **[English README](README.en.md)**

</div>

> **Claude Code Buddy** is a free, open-source companion for **Claude Code** (Anthropic's AI coding CLI): a transparent desktop overlay animation while Claude is thinking, a "done!" notification animation when the task finishes, and a **Claude usage meter** (5-hour session & weekly limits) in the **macOS menu bar** or **Windows system tray**, read from Claude Code's official status-line data. No cookies, no API keys. [Read in English →](README.en.md)

---

## Mục lục

- [Tính năng](#tính-năng)
- [Cài đặt](#cài-đặt) ([macOS](#macos) · [Windows](#windows))
- [Tuỳ chỉnh](#tuỳ-chỉnh-configjson)
- [Thay bằng video của bạn](#thay-bằng-video--gif-của-bạn)
- [Hướng dẫn làm video nền trong suốt](#hướng-dẫn-làm-video-nền-trong-suốt)
- [Usage trên thanh menu](#usage-trên-thanh-menu--khay-hệ-thống)
- [Câu hỏi thường gặp](#câu-hỏi-thường-gặp)
- [Gỡ cài đặt](#gỡ-cài-đặt)

---

## Tính năng

| | Tính năng | Chi tiết |
|---|---|---|
| ⏳ | **Animation khi Claude đang làm** | Claude nghĩ quá 20 giây thì một robot pixel hiện ở góc màn hình, ngồi gõ code vất vả: mồ hôi nhễ nhại, cà phê chất đống, đồng hồ deadline đếm ngược. |
| ✅ | **Animation khi Claude làm xong** | Robot nhảy cẫng lên: *"Anh ơi, em làm xong rồi ạ, anh kiểm tra và feedback lại cho em nhé!"*, kèm tiếng ting ting. Bạn đang làm việc khác cũng biết ngay. |
| 📊 | **Usage trên menu bar / khay hệ thống** | Luôn thấy `● 5h 23%  7d 41%`. Bấm vào để xem giờ reset và thời gian còn lại. Số liệu chính thức từ Claude Code, không cần đăng nhập hay cookie. |
| 🎨 | **Tuỳ biến tự do** | 4 animation có sẵn, hoặc biến **video / GIF của bạn** thành animation bằng một lệnh. Hỗ trợ video trong suốt, phông xanh và **AI tách nền**. |
| 🪟 | **Không cản trở** | Nền **trong suốt thật**, luôn nằm trên cùng, **click xuyên qua**, không giành focus, không hiện trên Dock hay taskbar. |
| 🔇 | **Không làm phiền** | Câu trả lời nhanh thì không hiện gì. Ngưỡng thời gian, vị trí, kích thước và âm thanh đều chỉnh được. |

---

## Cài đặt

### macOS

Cần **Xcode Command Line Tools** (để biên dịch app nhỏ ngay trên máy). Nếu chưa có, chạy `xcode-select --install`.

```bash
git clone https://github.com/tranquangdong/claude-code-buddy.git
cd claude-code-buddy
./macos/install.sh
```

### Windows

Cần Windows 10/11, dùng **PowerShell 5.1** có sẵn trong Windows.

```powershell
git clone https://github.com/tranquangdong/claude-code-buddy.git
cd claude-code-buddy
powershell -ExecutionPolicy Bypass -File .\windows\install.ps1
```

Trình cài đặt sẽ:
1. chép mọi thứ vào `~/.claude-buddy` (Windows: `%USERPROFILE%\.claude-buddy`);
2. thêm hook `UserPromptSubmit` / `Stop` và `statusLine` vào `~/.claude/settings.json`. File cũ được sao lưu thành `settings.json.claude-buddy.bak`, các hook khác của bạn giữ nguyên;
3. cài app Usage tự chạy khi đăng nhập;
4. chạy thử animation "xong việc".

Sau khi cài, **mở lại Claude Code**, bằng lệnh `claude` trong terminal hoặc tab **Code** trong app Claude Desktop.

> Tuỳ chọn: `--no-usage-bar`, `--no-statusline` (macOS) · `-NoUsageTray`, `-NoStatusLine` (Windows)

---

## Tuỳ chỉnh (`config.json`)

File: `~/.claude-buddy/config.json`. Sửa xong là có hiệu lực ngay, không cần cài lại.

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
| `done_min_seconds` | Việc kéo dài ít nhất bao nhiêu giây thì mới báo "xong" |
| `loop_working` | `true` để animation "đang làm" lặp đến khi Claude xong |
| `size` | Chiều ngang cửa sổ animation (px) |
| `position` | `bottom-right` · `bottom-left` · `top-right` · `top-left` |
| `mute` | `true` để tắt tiếng |

### Animation có sẵn

| Tên | Mô tả | Độ dài |
|---|---|---|
| `robot-working` | Robot pixel gõ code, mồ hôi nhễ nhại, đồng hồ deadline đếm ngược | 7,5 giây |
| `robot-done` | Robot nhảy cẫng báo xong việc, pháo giấy, tiếng ting ting | 6,5 giây |
| `stickman-typing` | Người que gõ phím chạy deadline, cuối cùng gục xuống ngủ | 10 giây |
| `stickman-crowd` | 9 người que (mẹ, sếp, shipper, bà ngoại…) giục *"Mẹ đếm tới ba nha!"* | 29 giây |

Thử ngay:

```bash
~/.claude-buddy/macos/hook.sh test-working       # hoặc test-done
```
```powershell
powershell -ExecutionPolicy Bypass -File $env:USERPROFILE\.claude-buddy\windows\hook.ps1 test-working
```

---

## Thay bằng video / GIF của bạn

Một lệnh là xong. Cần **ffmpeg**: macOS `brew install ffmpeg` · Windows `winget install Gyan.FFmpeg`.

**macOS**
```bash
# GIF hoặc video bất kỳ → animation "đang làm"
~/.claude-buddy/tools/make-animation.sh meo-go-phim.gif meo --use working

# Video quay trên phông xanh → xoá nền xanh → animation "xong việc"
~/.claude-buddy/tools/make-animation.sh nhay-mua.mp4 nhay --chroma 00FF00 --use done

# Video thường, không có phông xanh → AI tự tách nền
~/.claude-buddy/tools/make-animation.sh quay-ban-than.mp4 toi --rembg --use done
```

**Windows**
```powershell
$mk = "$env:USERPROFILE\.claude-buddy\tools\make-animation.ps1"
powershell -ExecutionPolicy Bypass -File $mk meo-go-phim.gif meo -Use working
powershell -ExecutionPolicy Bypass -File $mk nhay-mua.mp4 nhay -Chroma 00FF00 -Use done
powershell -ExecutionPolicy Bypass -File $mk quay-ban-than.mp4 toi -Rembg -Use done
```

| Tuỳ chọn | Ý nghĩa |
|---|---|
| `--fps 20` | Số khung hình mỗi giây. Thấp hơn thì file nhẹ hơn. |
| `--width 360` | Chiều ngang khung hình |
| `--chroma 00FF00` | Xoá một màu nền (phông xanh lá `00FF00`, xanh dương `0000FF`…) |
| `--similarity 0.25` | Độ "rộng" khi xoá màu nền. Còn viền xanh thì tăng lên, mất chi tiết thì giảm xuống. |
| `--rembg` | Tách nền tự động bằng AI ([rembg](https://github.com/danielgatis/rembg), cài bằng `pip install "rembg[cpu,cli]"`) |
| `--use working` / `--use done` | Đặt luôn làm animation "đang làm" hoặc "xong việc" |

Âm thanh trong video (nếu có) được giữ lại thành `audio.wav`. Muốn tắt tiếng thì xoá file đó, hoặc đặt `"mute": true`.

### Cấu trúc một animation

Bạn cũng có thể tự tạo bằng tay, ví dụ xuất chuỗi PNG từ Aseprite, Blender hay After Effects:

```
~/.claude-buddy/animations/ten-cua-ban/
├── frames/
│   ├── 0001.png      ← PNG có kênh trong suốt (RGBA), đặt tên theo thứ tự
│   ├── 0002.png
│   └── …
├── audio.wav         ← (không bắt buộc) âm thanh phát cùng
└── anim.json         ← {"fps": 20}
```

Sau đó đặt `"working_animation": "ten-cua-ban"` trong `config.json`.

---

## Hướng dẫn làm video nền trong suốt

Animation hiện **đè lên màn hình**, nên phần nền phải **trong suốt** (có kênh alpha). Nếu không, bạn sẽ thấy một khung chữ nhật màu đen hoặc trắng che màn hình. Có 4 cách, từ dễ đến chuyên nghiệp:

### Cách 1: Quay hoặc dựng trên phông xanh rồi xoá màu (dễ nhất)

1. Đặt nhân vật hoặc đối tượng trước **một màu nền đồng nhất**. Xanh lá `#00FF00` là phổ biến nhất. Nền càng phẳng màu, đều sáng càng tốt.
   - Dựng bằng **CapCut** hoặc Canva: tạo nền màu xanh lá đặc, đặt nhân vật lên trên. CapCut có tính năng *Xoá nền* (Remove background), bạn có thể xoá nền gốc rồi đặt nhân vật lên nền xanh.
2. Xuất ra **MP4** như bình thường.
3. Chạy: `make-animation.sh video.mp4 ten --chroma 00FF00`
4. Còn viền xanh thì tăng `--similarity` lên `0.3`–`0.4`. Bị mất chi tiết thì giảm xuống `0.15`.

> Mẹo: tránh để nhân vật có màu giống màu nền. Nhân vật màu xanh lá thì dùng nền xanh dương `0000FF` hoặc hồng `FF00FF`.

### Cách 2: Để AI tự tách nền (không cần phông xanh)

Hợp với video quay người, thú cưng hoặc đồ vật trên nền bất kỳ:

```bash
pip install "rembg[cpu,cli]"
make-animation.sh video.mp4 ten --rembg
```

Công cụ tách từng khung hình rồi để [rembg](https://github.com/danielgatis/rembg) xoá nền. Lần đầu nó tải model AI nên hơi lâu. Video càng ngắn càng nhanh, nên dùng video 3–10 giây.

### Cách 3: Xuất video có kênh alpha từ phần mềm dựng phim (chuyên nghiệp)

Định dạng **MP4 không chứa được kênh trong suốt**. Hãy xuất ra một trong các định dạng sau, `make-animation` sẽ giữ nguyên độ trong suốt:

| Phần mềm | Cách xuất |
|---|---|
| **DaVinci Resolve** (miễn phí) | Trang *Deliver*: Format **QuickTime**, Codec **Apple ProRes 4444** (hoặc GoPro CineForm RGB 16-bit), tick **Export Alpha**. Ô này chỉ hiện khi codec hỗ trợ alpha. |
| **Final Cut Pro** | *Share › Export File*: Video codec **Apple ProRes 4444** (dự án phải có nền trong suốt, không có lớp nền màu) |
| **Premiere Pro** | Format **QuickTime**, Codec **Apple ProRes 4444**, tick **Include Alpha Channel** |
| **After Effects** | Render Queue: Format **QuickTime** › **Apple ProRes 4444**, Channels **RGB + Alpha**. Hoặc xuất **PNG Sequence**, Channels **RGB + Alpha**. |
| **Blender** | *Render › Film › Transparent*, Output **PNG**, **RGBA**: ra luôn chuỗi PNG, chép vào thư mục `frames/` |
| **Aseprite / Piskel** (pixel art) | *Export Sprite Sheet* hoặc *Export as PNG sequence* |
| **GIF trong suốt** | Dùng thẳng: `make-animation.sh nhan-vat.gif ten` |
| **WebM VP9 có alpha** | Dùng thẳng, công cụ tự giải mã đúng kênh alpha |

> ⚠️ Xuất với alpha nhưng vẫn thấy nền đen? Kiểm tra lại timeline: không được có lớp nền màu (solid, background) nào nằm dưới nhân vật.

### Cách 4: Tự vẽ chuỗi PNG

Vẽ từng khung hình PNG nền trong suốt (Procreate, Photoshop, Aseprite…), đặt tên `0001.png`, `0002.png`…, rồi để vào `animations/<tên>/frames/` kèm `anim.json`.

### Kiểm tra kết quả

```bash
~/.claude-buddy/macos/hook.sh test-working
```
Nếu animation hiện trên màn hình mà **không có khung nền**, nghĩa là đã trong suốt. Nhớ thử trên cả nền sáng lẫn nền tối.

---

## Usage trên thanh menu / khay hệ thống

- **macOS**: thanh menu hiện `● 5h 23%  7d 41%`. Bấm vào để xem giờ reset, thời gian còn lại, lần cập nhật gần nhất, và nút mở trang Usage trên claude.ai.
- **Windows**: biểu tượng tròn ở khay hệ thống hiện % của phiên 5 giờ. Di chuột vào để xem tooltip, bấm chuột trái để xem chi tiết, bấm chuột phải để mở menu.
- **Màu**: 🟢 dưới 50% · 🟠 dưới 80% · 🔴 từ 80% trở lên (lấy mức cao nhất giữa 5 giờ và 7 ngày).

**Số liệu lấy từ đâu?** Claude Code nhận thông tin hạn mức từ máy chủ Anthropic sau mỗi câu trả lời, rồi chuyển cho status line qua trường `rate_limits`. Script của Buddy ghi số liệu đó ra `~/.claude-buddy/usage-latest.json`, và app trên thanh menu đọc file này. **Không dùng mạng, không cookie, không tốn thêm token.**

**Lưu ý:**
- Chỉ có với tài khoản **Claude Pro / Max** đăng nhập trong Claude Code, và chỉ có sau câu trả lời đầu tiên trong phiên.
- Số liệu **chỉ cập nhật khi bạn dùng Claude Code**. Hạn mức dùng chung với app Claude (web, desktop, điện thoại), nhưng chat trên app không làm mới con số. Dòng "Cập nhật … phút trước" cho biết số liệu cũ bao lâu.

---

## Câu hỏi thường gặp

<details>
<summary><b>Animation không hiện khi chat trong app Claude?</b></summary>

Hook chỉ chạy trong **Claude Code**, tức là lệnh `claude` trong terminal hoặc tab **Code** trong app Claude Desktop. Tab Chat, claude.ai và app điện thoại không có hook.
</details>

<details>
<summary><b>Gõ "hi" mà không thấy gì?</b></summary>

Đó là thiết kế: câu trả lời nhanh hơn `working_delay_seconds` / `done_min_seconds` thì không hiện animation. Muốn thử thì dùng `test-working` / `test-done`, hoặc hạ hai ngưỡng đó xuống, ví dụ `3`.
</details>

<details>
<summary><b>Animation có nền đen hoặc trắng?</b></summary>

Video gốc của bạn không có kênh trong suốt. Xem [Hướng dẫn làm video nền trong suốt](#hướng-dẫn-làm-video-nền-trong-suốt). Các animation có sẵn đều là PNG có alpha nên luôn trong suốt.
</details>

<details>
<summary><b>Có tốn token hay ảnh hưởng tốc độ Claude không?</b></summary>

Không. Hook và status line chạy cục bộ trên máy, mất vài mili-giây. Số liệu usage là dữ liệu kèm theo câu trả lời, không tính token.
</details>

<details>
<summary><b>Hai biểu tượng usage cùng lúc?</b></summary>

Bản hiện tại chỉ cho chạy một bản app. Nếu vẫn thấy hai, có thể bạn còn bản cài tay cũ. Chạy lại trình cài đặt, nó sẽ tự dọn.
</details>

<details>
<summary><b>Dùng cùng status line khác (ccusage, …) được không?</b></summary>

Trình cài đặt thay status line hiện tại và lưu bản cũ vào `~/.claude-buddy/previous-statusline.json`. Gỡ cài đặt sẽ khôi phục lại. Không muốn đổi status line thì cài với `--no-statusline`, nhưng khi đó app Usage sẽ không có số liệu.
</details>

---

## Gỡ cài đặt

```bash
./macos/uninstall.sh
```
```powershell
powershell -ExecutionPolicy Bypass -File .\windows\uninstall.ps1
```
Trình gỡ xoá hook, khôi phục status line cũ, tắt app Usage, và hỏi bạn có muốn xoá `~/.claude-buddy` không.

---

## Cấu trúc repo

```
animations/   robot-working · robot-done · stickman-typing · stickman-crowd (PNG + audio)
macos/        buddy-player.swift · usage-bar.swift · hook.sh · statusline.sh · install.sh · uninstall.sh
windows/      player.ps1 · usage-tray.ps1 · hook.ps1 · statusline.ps1 · install.ps1 · uninstall.ps1
tools/        make-animation.sh / .ps1: biến video/GIF thành animation (chroma key, AI tách nền)
docs/         demo.gif · promo.mp4 · social-preview.png
```

## Đóng góp

Rất hoan nghênh animation mới, bản dịch và bản sửa lỗi! Muốn đóng góp animation, hãy mở Pull Request thêm thư mục vào `animations/`, gồm PNG có alpha, `anim.json` và `audio.wav` nếu có. Nhớ chỉ dùng hình và âm thanh do bạn tự làm hoặc có quyền sử dụng.

Nếu thấy dự án vui, hãy cho một ⭐ để nhiều người biết hơn!

## Giấy phép

[MIT](LICENSE). Nhân vật robot pixel và người que là tranh vẽ gốc của dự án.

Đây là dự án cá nhân, **không liên kết với và không được Anthropic xác nhận**. "Claude" và "Claude Code" là nhãn hiệu của Anthropic.

<sub>Từ khoá: Claude Code hooks, Claude Code statusline, Claude usage menu bar, Claude usage limit tracker, Claude Code notification, Claude Code desktop pet, AI coding assistant companion, macOS menu bar app, Windows system tray, transparent overlay animation.</sub>
