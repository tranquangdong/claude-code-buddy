<div align="center">

# Claude Code Buddy 🤖

**A desktop companion for Claude Code: a robot animation while Claude is working, a "done!" notification when it finishes, and your Claude usage limits (5-hour session & weekly) in the menu bar. For macOS and Windows.**

[![License: MIT](https://img.shields.io/badge/License-MIT-orange.svg)](LICENSE)
![macOS](https://img.shields.io/badge/macOS-12%2B-black?logo=apple)
![Windows](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D6?logo=windows)
![Claude Code](https://img.shields.io/badge/Claude%20Code-hooks%20%2B%20statusline-D97757)

<img src="docs/demo.gif" width="760" alt="Claude Code Buddy demo: a robot codes while Claude works, celebrates when done, usage in the menu bar">

🎬 **[Watch the full promo video (32 s, with sound)](docs/promo.mp4)** · 🇻🇳 **[Tiếng Việt](README.md)**

</div>

> The built-in animations speak Vietnamese (*"Anh ơi, em làm xong rồi ạ…"* = "Hey, I'm done, please review and give me feedback!"). You can swap them for your own video or GIF in one command.

## Features

| | Feature | Details |
|---|---|---|
| ⏳ | **Working animation** | When Claude thinks for more than 20 s, a pixel robot appears in the corner of your screen and types frantically: sweat, coffee cups, a deadline countdown. |
| ✅ | **Done notification** | The robot jumps for joy and tells you the task is finished, with a chime. You notice even if you're in another app. |
| 📊 | **Usage meter** | `● 5h 23%  7d 41%` always visible in the **macOS menu bar** or **Windows system tray**. Click for reset times and countdowns. Official numbers from Claude Code: no login, no cookies. |
| 🎨 | **Fully customizable** | 4 built-in animations, or turn **your own video / GIF** into one with a single command. Supports alpha video, green screen and **AI background removal**. |
| 🪟 | **Out of your way** | **Truly transparent**, always on top, **click-through**, never steals focus, not on the Dock or taskbar. |
| 🔇 | **Not annoying** | Quick replies show nothing. Delays, position, size and sound are all configurable. |

## Install

**macOS** (needs Xcode Command Line Tools: `xcode-select --install`)
```bash
git clone https://github.com/tranquangdong/claude-code-buddy.git
cd claude-code-buddy
./macos/install.sh
```

**Windows 10/11** (built-in PowerShell 5.1)
```powershell
git clone https://github.com/tranquangdong/claude-code-buddy.git
cd claude-code-buddy
powershell -ExecutionPolicy Bypass -File .\windows\install.ps1
```

The installer:
- copies everything to `~/.claude-buddy`;
- adds `UserPromptSubmit` / `Stop` hooks and a `statusLine` to `~/.claude/settings.json`, keeping a backup and leaving your other hooks untouched;
- sets up the usage app to start at login;
- plays the "done" animation as a test.

Restart Claude Code afterwards. Options: `--no-usage-bar`, `--no-statusline` (macOS) · `-NoUsageTray`, `-NoStatusLine` (Windows).

## Configuration: `~/.claude-buddy/config.json`

| Key | Meaning |
|---|---|
| `working_animation` | Animation while Claude works (folder name in `animations/`), or `"none"` |
| `done_animation` | Animation when Claude finishes, or `"none"` |
| `working_delay_seconds` | Show the working animation after this many seconds (default 20) |
| `done_min_seconds` | Only show "done" if the task took at least this long (default 20) |
| `loop_working` | Loop the working animation until Claude finishes |
| `size` | Overlay width in px (default 360) |
| `position` | `bottom-right` · `bottom-left` · `top-right` · `top-left` |
| `mute` | Disable sound |

Built-in animations: `robot-working`, `robot-done`, `stickman-typing`, `stickman-crowd`.
Try one: `~/.claude-buddy/macos/hook.sh test-working` (Windows: `…\windows\hook.ps1 test-working`).

## Use your own video / GIF

Requires **ffmpeg** (`brew install ffmpeg` / `winget install Gyan.FFmpeg`).

```bash
~/.claude-buddy/tools/make-animation.sh cat.gif cat --use working                 # any GIF / video
~/.claude-buddy/tools/make-animation.sh dance.mp4 dance --chroma 00FF00 --use done # remove green screen
~/.claude-buddy/tools/make-animation.sh me.mp4 me --rembg --use done               # AI background removal
```
On Windows use `tools\make-animation.ps1` with `-Use`, `-Chroma`, `-Rembg`.

An animation is just a folder: `frames/0001.png…` (RGBA PNGs), optional `audio.wav`, and `anim.json` (`{"fps": 20}`).

## Making a video with a transparent background

The overlay sits on top of your screen, so the background must be **transparent (alpha channel)**. Otherwise you'll see a black or white box.

1. **Green screen + chroma key (easiest):** put your subject on a flat `#00FF00` background, for example in CapCut or Canva, export MP4, then use `--chroma 00FF00`. Tune `--similarity` (0.15–0.4).
2. **AI background removal:** `pip install "rembg[cpu,cli]"`, then `--rembg`. Works on any footage. Short clips (3–10 s) process fastest.
3. **Export with alpha from an editor.** MP4 cannot carry alpha. Use one of these instead:
   - **DaVinci Resolve** (free): Deliver › QuickTime › Apple ProRes 4444 or GoPro CineForm RGB 16-bit › tick **Export Alpha**.
   - **Final Cut Pro**: Export File › Apple ProRes 4444.
   - **Premiere Pro**: QuickTime › Apple ProRes 4444 › **Include Alpha Channel**.
   - **After Effects**: QuickTime › ProRes 4444 or PNG Sequence, Channels **RGB + Alpha**.
   - **Blender**: Film › Transparent, PNG RGBA.
   - **Transparent GIFs** and **WebM VP9 with alpha** work as-is.
4. **Draw it yourself:** a sequence of transparent PNGs from Aseprite, Procreate, Photoshop…

If you still get a black background after exporting with alpha, make sure there's no solid or background layer under your subject in the timeline.

## How the usage meter works

After every response, Claude Code receives your rate-limit info from Anthropic's servers and passes it to the status line script (`rate_limits` field). Buddy saves it to `~/.claude-buddy/usage-latest.json`, and the menu bar / tray app reads that file. **No network calls, no cookies, no extra tokens.** It requires a Claude **Pro / Max** login in Claude Code. The numbers refresh only when you use Claude Code; chats in the Claude app count toward the same limits but don't refresh the display.

## FAQ

- **Nothing shows in the Claude chat app?** Hooks only run in **Claude Code** (the `claude` CLI or the **Code** tab in Claude Desktop).
- **Typed "hi" and nothing happened?** By design: fast replies don't trigger animations. Use `test-working` / `test-done`, or lower the delays.
- **Black or white box around my animation?** Your source has no alpha channel. See the transparency guide above.

## Uninstall

`./macos/uninstall.sh` · `powershell -ExecutionPolicy Bypass -File .\windows\uninstall.ps1`

## License

[MIT](LICENSE). The pixel robot and stick-figure characters are original artwork.

Independent personal project, **not affiliated with or endorsed by Anthropic**. "Claude" and "Claude Code" are trademarks of Anthropic.
