#!/usr/bin/env bash
# Tests with a fake Steam folder: needs no Steam, no game and no display.
set -uo pipefail
ROK=$(realpath "$(dirname "$0")/../rok"); T=$(mktemp -d); fail=0; bg=()
trap 'kill "${bg[@]}" 2>/dev/null; rm -rf "$T"' EXIT
export HOME="$T/home" XDG_CONFIG_HOME="$T/home/.config" XDG_DATA_HOME="$T/home/.local/share"
unset LD_PRELOAD ROK_CODECS ROK_PREFIX ROK_STEAM ROK_PROTON ROK_RUNTIME ROK_CONFIG ROK_DRY_RUN
LIB="$T/second library"; C="$LIB/steamapps/common"; P="$XDG_DATA_HOME/rok-linux"
mkdir -p "$HOME/.local/share/Steam/steamapps" "$C/Proton - Experimental" "$C/SteamLinuxRuntime_sniper" "$T/old/Rise of Kingdoms"
printf '"libraryfolders"\n{\n\t"0"\n\t{\n\t\t"path"\t\t"%s"\n\t}\n}\n' "$LIB" > "$HOME/.local/share/Steam/steamapps/libraryfolders.vdf"
touch "$T/old/Rise of Kingdoms/launcher.exe" "$T/setup.exe"
mkdir -p "$C/Runtime Four"
for r in SteamLinuxRuntime_sniper "Runtime Four"; do printf '#!/bin/sh\nshift 2; RT="%s" exec "$@"\n' "$r" > "$C/$r/_v2-entry-point"; done
printf '"manifest"\n{\n  "require_tool_appid" "4183110"\n}\n' > "$C/Proton - Experimental/toolmanifest.vdf"
cat > "$C/Proton - Experimental/proton" <<'P'
#!/bin/sh
{ echo "args=$*"; echo "cwd=$PWD"; echo "prefix=$STEAM_COMPAT_DATA_PATH"; echo "hack=$WINE_DISABLE_FULLSCREEN_HACK"; echo "runtime=$RT"; } > "$HOME/called"
case "$2" in */setup.exe) [ -n "$FAKE_CANCEL" ] || { d="$STEAM_COMPAT_DATA_PATH/pfx/drive_c/Program Files (x86)/Rise of Kingdoms"; mkdir -p "$d"; touch "$d/launcher.exe"; } ;; esac
P
chmod +x "$C"/*/proton "$C"/*/_v2-entry-point
check() { if eval "$2"; then echo "ok    $1"; else echo "FAIL  $1"; fail=1; fi; }
has() { grep "$@" >/dev/null; }
called() { grep -qF -- "$1" "$HOME/called"; }

check "help"                               '"$ROK" | has "rok <command>"'
check "unknown command fails"              '! "$ROK" nope 2>/dev/null'
check "run before install explains itself" '! "$ROK" run 2>"$T/err" && grep -q "not installed yet" "$T/err"'
check "doctor fails without the game"      '! "$ROK" doctor >/dev/null'
check "cancelled install is reported"      '! FAKE_CANCEL=1 "$ROK" install "$T/setup.exe" >/dev/null 2>&1'
check "link refuses a wrong folder"        '! "$ROK" link "$T" 2>/dev/null'
check "link"                               '"$ROK" link "$T/old/Rise of Kingdoms" >/dev/null && [ -f "$P/pfx/drive_c/Program Files (x86)/Rise of Kingdoms/launcher.exe" ]'
check "link twice is harmless"             '"$ROK" link "$T/old/Rise of Kingdoms" | has Already'
check "run finds a second Steam library"   '"$ROK" run && called "Rise of Kingdoms/launcher.exe"'
check "missing runtime: warns, uses sniper" '"$ROK" run 2>&1 | has install/4183110 && called runtime=SteamLinuxRuntime_sniper'
printf '"AppState"\n{\n\t"appid"\t\t"4183110"\n\t"installdir"\t\t"Runtime Four"\n}\n' > "$LIB/steamapps/appmanifest_4183110.acf"
check "uses the runtime Proton asks for"   '[ -z "$("$ROK" run 2>&1)" ] && called "runtime=Runtime Four"'
mkdir -p "$T/codecs"; touch "$T/codecs/libavcodec.so.58"
check "codecs are passed on"               'ROK_CODECS="$T/codecs" ROK_DRY_RUN=1 "$ROK" run 2>/dev/null | has "^LD_PRELOAD=$T/codecs/libavutil"'
check "run sets the sign-in page fix"      'called hack=1'
check "run works in the real game folder"  'called "cwd=$T/old/Rise of Kingdoms"'
check "dry run starts nothing"             'rm "$HOME/called"; ROK_DRY_RUN=1 "$ROK" run | has waitforexitandrun && [ ! -e "$HOME/called" ]'
check "install"                            'ROK_PREFIX="$T/p2" "$ROK" install "$T/setup.exe" | has "Installed" && called "prefix=$T/p2"'
mkdir -p "$XDG_CONFIG_HOME/rok-linux"; echo "ROK_PREFIX=\"$T/p2\"" > "$XDG_CONFIG_HOME/rok-linux/config"
check "config file is used"                '"$ROK" run && called "prefix=$T/p2"'
rm "$XDG_CONFIG_HOME/rok-linux/config"
check "shortcut"                           '"$ROK" shortcut >/dev/null && grep -qF "Exec=\"$ROK\" run" "$XDG_DATA_HOME/applications/rok-linux.desktop"'
check "shortcut remove"                    '"$ROK" shortcut remove >/dev/null && [ ! -e "$XDG_DATA_HOME/applications/rok-linux.desktop" ]'

# Process handling, with a waiting bash under the game's process names
mkdir "$T/bin"; cp "$BASH" "$T/bin/MASS.exe"; cp "$BASH" "$T/bin/wineserver"; mkfifo "$T/wait"
start() { STEAM_COMPAT_DATA_PATH="$1" "$T/bin/$2" -c 'exec 3<>"$0"; read -r -t 60 -u 3' "$T/wait" & bg+=($!); last=$!; sleep 0.2; }
alive() { kill -0 "$1" 2>/dev/null; }
start "$T/other-game" MASS.exe; other=$last
start "$P" MASS.exe; game=$last; start "$P" wineserver; server=$last
check "a running game is not started twice" '"$ROK" run | has "already running" && alive $game'
kill "$server"; wait "$server" 2>/dev/null
check "a crashed game is cleared"           '"$ROK" run | has "crashed"; wait $game 2>/dev/null; ! alive $game'
start "$P" MASS.exe; game=$last
check "stop"                                '"$ROK" stop | has Stopped; wait $game 2>/dev/null; ! alive $game'
check "stop with nothing running"           '"$ROK" stop | has "not running"'
check "other Wine games are left alone"     'alive $other'
cat > "$C/Proton - Experimental/proton" <<'P'
#!/bin/sh
"$BIN/wineserver" -c 'exec 3<>"$0"; read -r -t 3 -u 3' "$BIN/../wait" &
exec "$BIN/MASS.exe" -c 'exec 3<>"$0"; read -r -t 40 -u 3' "$BIN/../wait"
P
check "a Wine crash is cleaned up by itself" 'export BIN="$T/bin"; SECONDS=0; "$ROK" run >/dev/null 2>&1; [ $SECONDS -ge 3 ] && [ $SECONDS -lt 15 ]'
printf '#!/bin/sh\n"$BIN/MASS.exe" -c "exec 3<>\\"\\$0\\"; read -r -t 40 -u 3" "$BIN/../wait" &\nexit 1\n' > "$C/Proton - Experimental/proton"
check "nothing stays when Proton ends first" '"$ROK" run >/dev/null 2>&1; "$ROK" stop | has "not running"'
exit $fail
