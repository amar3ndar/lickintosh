#!/usr/bin/env bash
# Screenshots and screen recordings for lickintosh.
# Adapted from Serpantinum (https://github.com/ilyamiro/serpantinum), AGPL-3.0.
#
#   screenshot.sh            open the overlay (or stop the recording in progress)
#   screenshot.sh --edit     open the overlay, then annotate the capture in satty
#   screenshot.sh --full     capture the whole screen (add --edit to annotate it)
#   screenshot.sh --video    open the overlay on the recording side
#   screenshot.sh --stop     stop the recording in progress, if any
# The other options are used by the overlay itself.

EDIT=false FULL=false VIDEO=false STOP=false RECORD=false QR=false OCR=false QUIET=false
GEOMETRY="" SOURCE="" CROP="" LOGICAL="" COLOR="" MON="" BACKEND=""
DESK_VOL=1 DESK_MUTE=false MIC_VOL=1 MIC_MUTE=false MIC_DEV=""
while [ $# -gt 0 ]; do
    case $1 in
        --edit) EDIT=true ;;
        --full) FULL=true ;;
        --video) VIDEO=true ;;
        --stop) STOP=true ;;
        --record) RECORD=true ;;
        --scan-qr) QR=true ;;
        --ocr) OCR=true ;;
        --quiet) QUIET=true ;;
        --geometry) GEOMETRY=$2; shift ;;
        --source) SOURCE=$2; shift ;;
        --crop) CROP=$2; shift ;;
        --logical-size) LOGICAL=$2; shift ;;
        --copy-color) COLOR=$2; shift ;;
        --color-hex | --color-rgb | --color-hsl) shift ;;
        --monitor) MON=$2; shift ;;
        --backend) BACKEND=$2; shift ;;
        --desk-vol) DESK_VOL=$2; shift ;;
        --desk-mute) DESK_MUTE=$2; shift ;;
        --mic-vol) MIC_VOL=$2; shift ;;
        --mic-mute) MIC_MUTE=$2; shift ;;
        --mic-dev) MIC_DEV=$2; shift ;;
        *) echo "screenshot.sh: unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done

HERE=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
RUN="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/lickintosh-screenshot"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/lickintosh/screenshot"
REC="$RUN/recording" # line 1: pid, line 2: start time, line 3: file
mkdir -p "$STATE" && mkdir -p -m 700 "$RUN" || exit 1

LS_LANG=$(jq -r '.general.language // empty' "${XDG_CONFIG_HOME:-$HOME/.config}/lickintosh/shell-config.json" 2>/dev/null)
case $LS_LANG in en | fr | es) ;; *) LS_LANG=${LC_ALL:-${LC_MESSAGES:-${LANG:-en}}}; LS_LANG=${LS_LANG:0:2} ;; esac
case $LS_LANG in en | fr | es) ;; *) LS_LANG=en ;; esac
t() { jq -r --arg l "$LS_LANG" --arg k "$1" '.[$l][$k]' "$HERE/strings.json"; }

notify() { notify-send -a "$(t app)" "$@"; }

# notify_saved <title> <file> <image>: clicking the notification opens the folder.
# Waits for the notification to close, so it goes in the background.
notify_saved() {
    local answer
    answer=$(timeout 60 notify-send -a "$(t app)" -i "$3" -A "default=$(t open_folder)" -- "$1" "$(basename "$2")")
    [ "$answer" = default ] && xdg-open "$(dirname "$2")"
}

need() {
    local cmd missing=()
    for cmd in "$@"; do command -v "$cmd" >/dev/null || missing+=("$cmd"); done
    [ ${#missing[@]} -eq 0 ] && return
    notify -u critical -- "$(t missing)" "${missing[*]}"
    [ -n "$SOURCE" ] && rm -f "$SOURCE"
    exit 1
}

# The top bar shows a timer while a recording runs
refresh_bar() { qs -c lickintosh ipc call recording refresh >/dev/null 2>&1; }

unload_audio() {
    local id
    [ -f "$RUN/modules" ] || return
    while read -r id; do pactl unload-module "$id" 2>/dev/null; done <"$RUN/modules"
    rm -f "$RUN/modules"
}

stop_recording() {
    local pid file i
    [ -f "$REC" ] || return 1
    { read -r pid; read -r; read -r file; } <"$REC"
    # Another press is already stopping it
    mkdir "$RUN/stopping" 2>/dev/null || return 0
    if kill -INT "$pid" 2>/dev/null; then
        # The file is only readable once the recorder has written its end: up to 10 s
        for ((i = 0; i < 100; i++)); do kill -0 "$pid" 2>/dev/null || break; sleep 0.1; done
        kill -9 "$pid" 2>/dev/null
    else
        pid=""
    fi
    unload_audio
    rm -f "$REC"
    rmdir "$RUN/stopping"
    refresh_bar
    # It had died on its own: this key press is a new request
    [ -n "$pid" ] || return 1
    if [ -s "$file" ]; then
        rm -f "$RUN"/thumb-*.png
        local thumb="$RUN/thumb-$$.png"
        ffmpeg -v error -i "$file" -vframes 1 -vf scale=640:-1 "$thumb" -y 2>/dev/null || thumb=""
        notify_saved "$(t rec_saved)" "$file" "$thumb" &
    else
        notify -u critical -- "$(t rec_failed)"
    fi
}

crop() {
    local im iw ih x y w h lw lh rect
    [ -s "$SOURCE" ] && [ -n "$CROP" ] && [ -n "$LOGICAL" ] || return 1
    im=$(command -v magick || command -v convert) || return 1
    iw=$("$im" "$SOURCE" -format '%w %h' info: 2>/dev/null) || return 1
    ih=${iw#* } iw=${iw% *}
    IFS=', x' read -r x y w h <<<"$CROP"
    IFS=x read -r lw lh <<<"$LOGICAL"
    rect=$(awk -v x="$x" -v y="$y" -v w="$w" -v h="$h" -v lw="$lw" -v lh="$lh" -v iw="$iw" -v ih="$ih" 'BEGIN {
        if (lw <= 0 || lh <= 0) exit 1
        sx = iw / lw; sy = ih / lh
        x0 = int(x * sx + 0.5); y0 = int(y * sy + 0.5)
        x1 = int((x + w) * sx + 0.5); y1 = int((y + h) * sy + 0.5)
        if (x1 > iw) x1 = iw; if (y1 > ih) y1 = ih
        if (x1 <= x0 || y1 <= y0) exit 1
        printf "%dx%d+%d+%d", x1 - x0, y1 - y0, x0, y0
    }') || return 1
    "$im" "$SOURCE" -crop "$rect" +repage "$1" 2>/dev/null && [ -s "$1" ]
}

# From the frozen image when there is one, else from the live screen
capture() {
    if [ -n "$GEOMETRY" ]; then crop "$1" || grim -g "$GEOMETRY" "$1"
    else grim ${MON:+-o "$MON"} "$1"; fi
}

focused_monitor() { hyprctl monitors -j | jq -r '.[] | select(.focused) | .name'; }

if [ "$STOP" = true ]; then
    stop_recording
    exit 0
fi

if [ -n "$COLOR" ]; then
    need wl-copy
    printf %s "$COLOR" | wl-copy
    [ "$QUIET" = true ] || notify -- "$(t color_copied)" "$COLOR"
    exit 0
fi

if [ "$QR" = true ]; then
    need zbarimg
    img="$RUN/qr-$$.png"
    rm -f "$RUN/qr_result"
    capture "$img"
    # One line per code: "x,y,w,h|||text"
    XML=$(zbarimg --xml -q "$img" 2>/dev/null) python3 -I - >"$RUN/qr_result.tmp" <<'EOF'
import os, re
import xml.etree.ElementTree as ET
found = False
xml = re.sub(r"\sxmlns=(\"[^\"]*\"|'[^']*')", "", os.environ["XML"])
for symbol in ET.fromstring(xml).iter("symbol") if xml.strip() else []:
    found = True
    text = symbol.findtext("data") or ""
    polygon = symbol.find("polygon")
    points = re.findall(r"([+-]?\d+),([+-]?\d+)", polygon.get("points", "") if polygon is not None else "")
    xs, ys = [int(p[0]) for p in points] or [0], [int(p[1]) for p in points] or [0]
    text = text.replace("\\", "\\\\").replace("\n", "\\n").replace("\r", "")
    print(f"{min(xs)},{min(ys)},{max(xs) - min(xs)},{max(ys) - min(ys)}|||{text}")
if not found:
    print("0,0,0,0|||NOT_FOUND")
EOF
    mv "$RUN/qr_result.tmp" "$RUN/qr_result"
    rm -f "$img"
    exit 0
fi

if [ "$OCR" = true ]; then
    need tesseract wl-copy
    img="$RUN/ocr-$$.png"
    capture "$img"
    rm -f "$SOURCE"
    langs=$(tesseract --list-langs 2>/dev/null | tail -n +2 | grep -vxE 'osd|equ' | paste -sd+)
    text=$(tesseract "$img" - -l "${langs:-eng}" 2>/dev/null)
    rm -f "$img"
    if [ -n "${text//[[:space:]]/}" ]; then
        printf %s "$text" | wl-copy
        preview=${text:0:200} preview=${preview//&/&amp;}
        notify -- "$(t text_copied)" "${preview//</&lt;}"
    else
        notify -- "$(t text_none)"
    fi
    exit 0
fi

if [ "$RECORD" = true ]; then
    need "$BACKEND" pactl
    dir=$(xdg-user-dir VIDEOS 2>/dev/null)
    [ -z "$dir" ] || [ "${dir%/}" = "$HOME" ] && dir="$HOME/Videos"
    mkdir -p "$dir/Recordings"
    file="$dir/Recordings/Recording_$(date +%F_%H-%M-%S).mp4"

    desk="" mic=""
    [ "$DESK_MUTE" = true ] || desk="$(pactl get-default-sink).monitor"
    [ "$MIC_MUTE" = true ] || mic="${MIC_DEV:-$(pactl get-default-source)}"

    if [ "$BACKEND" = wf-recorder ]; then
        args=(-f "$file" -g "$GEOMETRY")
        if [ -n "$desk" ] && [ -n "$mic" ]; then
            # wf-recorder takes one source: mix both in a temporary one
            mix="lickintosh_rec_$$"
            vol() { awk -v v="$1" 'BEGIN { printf "%d", v * 65536 }'; }
            {
                pactl load-module module-null-sink sink_name="$mix"
                pactl load-module module-loopback source="$desk" sink="$mix" volume="$(vol "$DESK_VOL")"
                pactl load-module module-loopback source="$mic" sink="$mix" volume="$(vol "$MIC_VOL")"
            } >"$RUN/modules" 2>/dev/null
            args+=(--audio="$mix.monitor")
        elif [ -n "$desk$mic" ]; then
            args+=(--audio="$desk$mic")
        fi
        setsid wf-recorder "${args[@]}" >"$RUN/recorder.log" 2>&1 &
    else
        args=(-w "${MON:-screen}" -c mp4 -f 60 -ac aac -o "$file")
        # "a|b" records both sources in one track
        if [ -n "$desk$mic" ]; then args+=(-a "$desk${desk:+${mic:+|}}$mic"); fi
        setsid gpu-screen-recorder "${args[@]}" >"$RUN/recorder.log" 2>&1 &
    fi
    pid=$!
    printf '%s\n' "$pid" "$(date +%s)" "$file" >"$REC"
    sleep 0.7
    if ! kill -0 "$pid" 2>/dev/null; then
        rm -f "$REC"
        unload_audio
        notify -u critical -- "$(t rec_failed)" "$(tail -n 2 "$RUN/recorder.log")"
        exit 1
    fi
    refresh_bar
    notify -- "$(t rec_started)" "$(t rec_stop_hint)"
    exit 0
fi

if [ "$FULL" = true ] || [ -n "$GEOMETRY" ]; then
    need grim wl-copy
    [ "$EDIT" = true ] && need satty
    [ "$FULL" = true ] && [ -z "$MON" ] && MON=$(focused_monitor)
    dir=$(xdg-user-dir PICTURES 2>/dev/null)
    [ -z "$dir" ] || [ "${dir%/}" = "$HOME" ] && dir="$HOME/Pictures"
    mkdir -p "$dir/Screenshots"
    file="$dir/Screenshots/Screenshot_$(date +%F_%H-%M-%S).png"
    if [ "$EDIT" = true ]; then
        img="$RUN/edit-$$.png"
        capture "$img"
        rm -f "$SOURCE"
        satty --filename "$img" --output-filename "$file" --init-tool brush --copy-command "wl-copy --type image/png"
        rm -f "$img"
        [ -s "$file" ] || exit 0 # closed without saving
    else
        capture "$file"
        rm -f "$SOURCE"
    fi
    if [ ! -s "$file" ]; then
        notify -u critical -- "$(t shot_failed)"
        exit 1
    fi
    wl-copy --type image/png <"$file"
    notify_saved "$(t shot_saved)" "$file" "$file"
    exit 0
fi

# No capture asked: stop the recording, else close the overlay if it is open, else open it
stop_recording && exit 0
if qs -p "$HERE" kill >/dev/null 2>&1; then rm -f "$RUN"/freeze_*.png; exit 0; fi
need grim wl-copy

saved() { cat "$STATE/$1" 2>/dev/null || echo "$2"; }
export LS_LANG LS_RUN="$RUN" LS_STATE="$STATE" LS_EDIT="$EDIT"
LS_MONITOR=$(focused_monitor)
LS_AUDIO=$(saved audio_prefs "1,false,1,true,") # the microphone is off until it is asked for
LS_GEOM=$(saved geometry "")
LS_GEOM_VIDEO=$(saved geometry_video "")
LS_VIDEO=$(saved video_mode false)
[ "$VIDEO" = true ] && LS_VIDEO=true
[ "$EDIT" = true ] && LS_VIDEO=false
LS_BACKEND=$(saved video_backend gpu-screen-recorder)
command -v "$LS_BACKEND" >/dev/null || LS_BACKEND=wf-recorder
LS_FREEZE=""
if [ "$LS_VIDEO" != true ]; then
    rm -f "$RUN"/freeze_*.png
    LS_FREEZE="$RUN/freeze_$$.png"
    grim -l 0 -o "$LS_MONITOR" "$LS_FREEZE"
fi
export LS_MONITOR LS_AUDIO LS_GEOM LS_GEOM_VIDEO LS_VIDEO LS_BACKEND LS_FREEZE
exec qs -p "$HERE" >/dev/null 2>&1
