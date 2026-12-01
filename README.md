# dotfiles

My Arch Linux + Hyprland setup, built on the [Caelestia](https://github.com/caelestia-dots/shell) shell.
Monochrome theme, translucent bars, a local GitHub dashboard, and a few quality-of-life scripts.

## What's inside

| Path | What it is |
|---|---|
| `.config/hypr` | Hyprland config (Lua), from Caelestia's dots |
| `.config/caelestia` | Caelestia shell settings (`shell.json`), CLI settings, and **`hypr-user.lua`**: my Hyprland overrides (display scale, VRR, power button → lock, power automation) |
| `.config/foot` | Terminal: black/white palette, real ANSI colours, blue selection |
| `.config/fish` | Shell config; `gitb` + Enter + Enter opens GitHub |
| `.config/fastfetch` | Arch logo |
| `.config/mpv` | Hardware decoding (VA-API), YouTube up to 1440p, resume playback |
| `.config/btop` | btop config |
| `.config/starship.toml` | Starship prompt (single line, git/container info only when present) |
| `.local/bin/yt` | YouTube in the terminal: search, thumbnails (sixel), play/audio/download. See [`docs/ytcommands.md`](docs/ytcommands.md) |
| `.local/bin/power-mode-watch` | Charger → power profile (performance/balanced); Power Saver → 60 Hz |
| `.local/share/caelestia-github-tab` | Caelestia add-ons: **GitHub dashboard tab** (profile, contributions, repos, notifications) and **night-light bar pill** (hyprsunset) and **bar pin pill** (pin the bar or let it auto-hide; also Super+Shift+B, `caelestia-bar-pin`). Re-applied automatically after Caelestia updates by a pacman hook |
| `surfetch/` | **surfetch**: my own fetch tool in Go (~3× faster than fastfetch). Random original anime ASCII art, info block matched to the art's height, add your own art from text or images (`surfetch --add pic.png`), pick one with `surfetch --change`. `surfetch NAME` shows a random art from your own private collection folder `~/.local/share/surfetch/arts/NAME/` (add with `--add pic.png --to NAME`). Built by `install.sh` |
| `.config/quickshell/wallfx`, `.local/bin/wallfx`, `.local/bin/wallset` | **Wallpaper transitions + picker**, adapted from [pocket-dots](https://github.com/diegoMalagrida/pocket-dots) by diegoMalagrida (**GPL-3.0**, see the folder's LICENSE). A wallpaper with a character: a thin line draws its outline, then the world grows out of it; without one: pixel colonies eat the old one. Characters are cut out once with BiRefNet (rembg; Intel GPU via OpenVINO, needs `intel-compute-runtime`, else CPU), double-checked with a person model and an anime/manga person detector ([deepghs](https://huggingface.co/deepghs/anime_person_detection), MIT) so roads and landscapes get colonies, and cached. Picker: **Super+Shift+W** (skewed coverflow, opens on the current wallpaper, badges show each one's effect). A systemd path unit prepares new files dropped in `~/Pictures/Wallpapers`; the Caelestia patcher routes the launcher's wallpaper switcher through it too. Force a choice in `~/.config/wallfx/outline` or `no-outline`. Setup: `wallfx install`, `systemctl --user enable --now wallfx-watch.path` |
| `.config/quickshell/widgets` | **Desktop widgets + gallery** (Quickshell): **Super+Shift+D** opens a gallery with live previews; click to add/remove clock, calendar, system monitor, now playing (MPRIS) and a sticky note. Widgets sit behind windows, follow Caelestia's colour scheme, can be dragged; layout and note saved in `~/.local/state/quickshell-widgets/` |
| `.config/quickshell/mascot` | **Desktop mascots** (Quickshell): chibi Shimeji-style girls (Miku, Cirno, Marisa) arrive by parachute, walk along the bottom of the screen and on top of windows (fall off their edges, ride along when they move), sit, nap, dangle their legs over edges, climb the screen edges, and can be dragged and thrown. Hover one to pet her (hearts); two that bump into each other stop and chat; after midnight, once you're idle, all three cuddle up and sleep (Zzz) until you move. Speech bubbles for greetings, battery, music and late nights; **double-click one to chat** in her personality (local Ollama). **Super+Shift+P** shows/hides them. Image sets (`shime1..46.png`) live in `~/.local/share/mascot/sets/<Name>/` (not in this repo); only Miku by default; bring the others along with `qs -c mascot ipc call mascot characters "Miku Cirno Marisa"` |
| `.local/share/easyeffects/output` | **Laptop speaker sound** (EasyEffects, replaces Windows DTS): "Laptop Speakers" profile = EQ (low cut for tiny drivers, less boxiness, more presence/air), bass enhancer (psychoacoustic harmonics), loudness compensation, auto-gain, upward compressor, stereo widening, limiter at -1 dB. Started at login by `.local/bin/easyeffects-start`, which also loads the profile (EasyEffects 8 doesn't restore it by itself). `easyeffects -b 1/2` = effects off/on; `easyeffects -l Flat` for untouched sound |
| `sddm/` | SDDM login screen: **`default.sh`** sets the default Breeze theme without profile pictures (scaled 1.5x for the 2880x1800 panel) |
| `system/` | One-off system scripts from setting up this laptop (hardware tuning, EndeavourOS → Arch branding, GRUB rename, locale fix). **Machine-specific; read before running** |
| `packages/` | `pacman.txt` (official repos) and `aur.txt` |

## Install on a new machine

```fish
git clone https://github.com/anand-esc/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh --packages   # or ./install.sh to only link configs
```

`install.sh` symlinks each config into place and moves anything already there to `~/.dotfiles-backup/<timestamp>/`.
Because the configs are symlinks, edits you make are already in the repo. Just commit and push.

Optional (sudo):

```fish
sudo bash ~/dotfiles/.local/share/caelestia-github-tab/install.sh   # GitHub tab, night light, wallfx in launcher
sudo bash ~/dotfiles/sddm/default.sh                                # login screen (next boot)
```

Extras:
- GitHub tab: `gh auth login` once.
- Night light: `sudo pacman -S hyprsunset`.
- Local LLM: `ollama` + `ollama-vulkan`; set `OLLAMA_VULKAN=1` and `OLLAMA_IGPU_ENABLE=1` for Intel iGPUs.

## Machine-specific bits

Built on an Acer Swift Go 14 (i5-13500H, Iris Xe, 2880×1800 OLED). On other hardware, check:
- `.config/caelestia/hypr-user.lua`: monitor name `eDP-1`, mode, `scale = 1.25`
- `.local/bin/power-mode-watch`: charger path `ACAD`, monitor and mode

## Keeping it updated

```fish
cd ~/dotfiles
git add -A; and git commit -m "update"; and git push
```

## Credits

[Caelestia](https://github.com/caelestia-dots) · [pocket-dots](https://github.com/diegoMalagrida/pocket-dots) (GPL-3.0) · [Hyprland](https://hyprland.org)
