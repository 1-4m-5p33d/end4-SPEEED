<div align="center">
    <h1>【 1-4m-5p33d's Hyprland setup 】</h1>
    <p>My personal Hyprland + Quickshell desktop, based on
    <a href="https://github.com/end-4/dots-hyprland">end-4/dots-hyprland</a>.</p>
</div>

<div align="center">
    <img src="/.github/image.png" alt="Current setup" width="720">
</div>

## About this repo

This is **my** day-to-day Arch Linux setup. It is a fork of
[end-4/dots-hyprland](https://github.com/end-4/dots-hyprland), but every change
I make lives in [`personal/`](personal/) instead of the upstream files, so I can
pull upstream updates without merge pain.

It is not meant to be a general-purpose distribution — it is the exact config I
use on my machine, kept here so a fresh install is two commands instead of a
weekend of tweaking.

## What I customized

- **Wallpaper + Material You theme** — the wallpaper above, with colors
  generated from it by matugen.
- **Clock** — digital, vertical, freely placed (position lives in
  `~/.config/illogical-impulse/config.json`), with a clickable calendar.
- **Hyprland user layer** — touchpad scroll factor, the shadow
  `render_power` fix, and a fix so using Super as a modifier
  (`Super+W`, `Super+V`, `Super+.`, …) no longer opens the overview.
- **Lock screen** — 12-hour clock.
- **Bar / shell settings** — panel family, bar layout, weather, sidebar,
  overview, and the rest of the Quickshell config.
- **Synchronized lyrics** — I added lyrics to the media card, showing three
  lines with the current line highlighted. Timed lyrics are looked up through
  LRCLIB.

![Media card showing synchronized lyrics](/personal/screenshots/synced-lyrics.png)

### Clock calendar

Click the bar clock to open an interactive month calendar. Browse months, select
a day to see its events, and open Merkuro to manage them. Event dates are marked
with dots, using the same Akonadi calendars as Merkuro.

![Clock popover showing the calendar and Merkuro events](../personal/screenshots/clock-calendar-merkuro.png)

### AI sidebar

The Intelligence sidebar includes **DeepSeek V4.1 Flash** through Token
Harbor's free API. It can answer questions, read an attached image, and turn
screenshots or documents into paste-ready Markdown. The sidebar also supports
streamed function calls: the model can read shell settings or run commands.
The **Ask / Auto** control in the status strip chooses whether shell commands
need approval or run without prompting across chats. Use `/tool none` to disable
model tools until you enable them again.

![AI sidebar converting a screenshot into Markdown beside the original document and notes](/personal/screenshots/ai-sidebar-image-to-markdown.png)

The sidebar microphone records speech and puts the transcription in the message
box for editing before sending. Transcription uses **Gemini 3.5 Flash-Lite** and
a Gemini API key, independently of the selected chat model.

### Global voice typing

Press **Super+Space** in a focused application to start recording, then press it
again to stop. Gemini transcribes the audio and the text is typed into the active
window. A blue capsule beside the top-left logo shows when recording or
transcription is in progress, and errors appear as desktop notifications. The
capsule collapses when finished.

![Blue Recording capsule beside the top-left bar logo](/personal/screenshots/global-voice-typing.png)

Audio goes to Gemini for transcription. If the active window changes, the text
isn't typed; the shortcut needs `wtype`, `pw-record`, Python, and a Wayland
compositor with virtual-keyboard support.

Fonts are intentionally the upstream defaults: **Google Sans Flex**,
**JetBrains Mono NF**, **Readex Pro**, and **Space Grotesk**. My local
`fontconfig` is not carried over.

## Install (new machine)

```bash
git clone git@github.com:1-4m-5p33d/end4-SPEEED.git
cd end4-SPEEED
./setup install
./personal/apply.sh
```

`./setup install` installs the base dotfiles and dependencies.
`./personal/apply.sh` then applies my overlay (Hyprland custom files, shell
config, wallpaper, lock screen, clock calendar, AI sidebar, and voice typing)
and regenerates the color scheme from the wallpaper. Restart Quickshell after
applying the overlay so its UI integrations load.

API keys are stored in the system keyring, not in this repo. Select the desired
model in the AI sidebar and use `/key` to set its Token Harbor key; select a
Gemini model and set its key for voice transcription.

Monitor layout is machine-specific and is **not** tracked. Set it on the new
machine with `nwg-displays` or `hyprctl`.

## Update from upstream

```bash
git fetch upstream
git merge upstream/main        # or: git rebase upstream/main
./setup install
./personal/apply.sh
```

The `upstream` remote points at `https://github.com/end-4/dots-hyprland.git`.

## Save changes I make later

```bash
./personal/capture.sh
git diff -- personal
git add personal && git commit -m "personal: update config"
```

## How `personal/` is organized

```
personal/
├── apply.sh                 install the overlay on the current machine
├── capture.sh               copy the live config back into this repo
├── files/                   mirrors paths under $HOME
│   └── .config/
│       ├── illogical-impulse/config.json
│       └── hypr/
│           ├── custom/*.lua
│           ├── hyprlock.conf
│           └── hyprlock/colors.conf
└── wallpapers/              current wallpaper
```

See [`personal/README.md`](personal/README.md) for the details, including what
is deliberately not tracked and why.

## Credits

Base dotfiles: [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) by
end-4 and its contributors. This fork keeps the same license; see
[LICENSE](LICENSE).
