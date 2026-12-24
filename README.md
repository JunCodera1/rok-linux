# rok-linux

Run the **PC version of Rise of Kingdoms** on Linux with Proton Experimental, without adding the game to Steam.

[Tiếng Việt](README.vi.md)

> Personal project, not affiliated with Lilith Games. **No game files are included**: get the installer from the official site.

> [!WARNING]
> **Your account could be banned by mistake.** The game ships NetEase anti-cheat (`NEP2.dll`), and how it treats Proton is unknown.
> No Rise of Kingdoms case was found, but NetEase has [wrongly banned, then unbanned](https://www.gamingonlinux.com/2025/01/marvel-rivals-team-issue-a-statement-on-recent-bans-for-steam-deck-and-macos-players/page=1/) Linux players of Marvel Rivals.
> Ask the publisher first, and do not use an account you cannot afford to lose. Use at your own risk.
>
> These scripts do not modify game files, automate play or hide Proton from the anti-cheat, and contributions that do will not be accepted.

## Requirements

- Steam (native package, not Flatpak) and a working Vulkan driver
- Proton Experimental: `steam steam://install/1493710`
- The Steam Linux Runtime that Proton asks for, currently 4.0: `steam steam://install/4183110` (`rok doctor` names the right one)

## Install and play

```bash
git clone https://github.com/JunCodera1/rok-linux.git
cd rok-linux
./rok doctor                     # see what is missing
./rok install ~/Downloads/setup.exe
./build-codecs.sh                # optional: shows the intro videos; needs curl, gcc and make
./rok run
./rok shortcut                   # add it to the application menu
```

Keep the default folder in the installer. If you already have the game folder, use `./rok link "/path/to/Rise of Kingdoms"` instead of `install`.

| Command | What it does |
|---|---|
| `rok run` | Starts the game, cleaning up first if it crashed last time |
| `rok stop` | Closes the game and everything it started, leaving other Wine programs alone |
| `rok doctor` | Checks Steam, Proton, the runtime, Vulkan and the game |
| `rok shortcut [remove]` | Adds or removes the menu entry |

To change folders or the mouse cursor, see [config.example](config.example).

## Troubleshooting

| Symptom | Cause and fix |
|---|---|
| Terms or sign-in page is black or white, loading stuck at 6% | Needs `WINE_DISABLE_FULLSCREEN_HACK=1`, which the script already sets |
| Intro video is black or shows colour bars | Needs both the right Steam Linux Runtime (see `rok doctor`) and an H.264 decoder (`./build-codecs.sh`), because the FFmpeg that Steam lends to Proton does not offer one |
| The window freezes when you close the game | A Wine bug: `wineserver` crashes as the game closes. `rok run` cleans up after about 2 seconds; if it is still stuck, run `rok stop` |

## Tested on

Arch Linux, NVIDIA RTX 2050, Proton Experimental, KDE Plasma and Hyprland. No other machine has been tried.

## Tests

`tests/run.sh`

## License

[MIT](LICENSE). Covers the scripts here, not the game.
