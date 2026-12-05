# Talktomyhand

Voice dictation for Mac and Windows. Hold **fn** (Mac) or **Right Ctrl** (Windows), speak, and clean, formatted text appears at your cursor in any app.

**[Download for Mac](https://github.com/pranavsaji/talktomyhand-releases/releases/latest)** · **[Install on Windows](#windows)**

## Install on Mac

Requires an Apple Silicon Mac on macOS 14 or later. With [Homebrew](https://brew.sh): `brew install pranavsaji/tap/talktomyhand`. Or:

1. Download the latest `.dmg` from [Releases](https://github.com/pranavsaji/talktomyhand-releases/releases/latest) and open it.
2. Drag **Talktomyhand** onto the Applications folder, then open it from Applications. The app is signed and notarized by Apple, so it opens like any other app.
3. Follow the setup window: allow Microphone and Accessibility, and set the 🌐 fn key to "Do Nothing" in Keyboard settings.
4. Create a free account on the **Account** page (2,000 words a week, no API key needed), or paste your own [Groq API key](https://console.groq.com/keys) in Settings for unlimited use.

Updating from 1.1.0 or earlier: macOS will ask you to allow Microphone and Accessibility once more, because the app is now signed with an Apple Developer ID.

## Windows

Windows 10 or 11 (x64 or ARM). Open **PowerShell** (press the Windows key, type `PowerShell`, press Enter), paste this and press Enter:

```powershell
irm https://raw.githubusercontent.com/pranavsaji/talktomyhand-releases/main/install.ps1 | iex
```

It downloads the right build for your PC, checks its SHA-256, installs it for your user (no admin needed) and starts it. Run the same command again to update; uninstall from Settings › Apps. The script is [install.ps1](install.ps1) in this repo.

Then sign in (same account as on the Mac) or add your own Groq key in the Settings window, and:

- Hold **Right Ctrl**, speak, let go: your words are typed at the cursor
- **Right Ctrl + Shift**: Command Mode · **Right Ctrl + Alt**: turn what you say into an AI prompt
- Double-tap **Right Ctrl** for hands-free; **Esc** cancels; the key can be changed in Settings

Prefer a plain download? Get `Talktomyhand-Windows-x64.exe` (or `-arm64.exe`) from the newest **windows-v…** release and run it; if SmartScreen warns, click **More info → Run anyway** (the Windows app isn't code-signed yet).

## What it does

- Hold fn to dictate; double-tap fn for hands-free
- AI cleanup: removes fillers, applies self-corrections, fixes punctuation, formats lists, numbers and emails
- Personal dictionary and searchable history
- On-device mode, where nothing leaves your Mac
- Pro: Command Mode (edit selected text by voice), Polish, snippets, voice notes, per-app writing styles, translation

## How your audio is handled

You choose the mode in Settings:

| Mode | Where audio and text go |
| --- | --- |
| Talktomyhand Cloud (signed in) | Through our server to Groq for transcription, then back. Not stored by us; we keep only word counts. |
| Your own Groq key | Straight from your computer to Groq. We receive nothing. |
| On-device | Stays on your Mac. |

History, dictionary, notes and saved audio are stored only on your Mac. The Windows app keeps its settings in `%APPDATA%\Talktomyhand`.
