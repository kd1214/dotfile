#!/usr/bin/env python3

# SketchyBar timer engine: one-shot timers, a stopwatch, arbitrary
# label:seconds sequences, and named workflows (pomodoro, deep work,
# sit/stand) with per-phase icons, label colors, and done sounds.
#
# Integration points:
# - writes the countdown into the "timer" bar item (icon + label)
# - drives JankyBorders: glow(...) during the last seconds of a countdown
#   and for a few seconds after it finishes, then delegates restoration to
#   ~/.config/borders/sync-border.sh so dark/light color & single-window
#   visibility stay in sync.

import os
import re
import shlex
import signal
import subprocess
import sys
import time
from datetime import datetime

DEFAULT_COLORS = {
    "PURPLE": "0xff987afb",
    "MAGENTA": "0xfffca6ff",
    "GREEN": "0xff37f499",
}
_STATE_FILE = os.path.expanduser("~/.local/state/theme/current")
_COLORS_MTIME = None


def load_palette_colors():
    """Read PURPLE/MAGENTA/GREEN from the active SketchyBar colors-{dark,light}.sh."""
    colors = dict(DEFAULT_COLORS)
    mode = "dark"
    try:
        with open(_STATE_FILE, "r", encoding="utf-8") as f:
            if f.read().strip() == "light":
                mode = "light"
    except OSError:
        pass

    colors_file = os.path.expanduser(f"~/.config/sketchybar/colors-{mode}.sh")
    try:
        with open(colors_file, "r", encoding="utf-8") as f:
            for line in f:
                m = re.match(r"^\s*export\s+(PURPLE|MAGENTA|GREEN)=(0x[0-9a-fA-F]+)", line)
                if m:
                    colors[m.group(1)] = m.group(2)
    except OSError:
        pass
    return colors


def refresh_palette_colors():
    global _COLORS, _COLORS_MTIME, PURPLE, MAGENTA, GREEN, BORDER_GLOW
    try:
        mtime = os.path.getmtime(_STATE_FILE)
    except OSError:
        mtime = None
    if mtime == _COLORS_MTIME and _COLORS:
        return
    _COLORS = load_palette_colors()
    _COLORS_MTIME = mtime
    PURPLE = _COLORS["PURPLE"]
    MAGENTA = _COLORS["MAGENTA"]
    GREEN = _COLORS["GREEN"]
    BORDER_GLOW = f"glow({MAGENTA})"


def resolve_color(color):
    refresh_palette_colors()
    if color in _COLORS:
        return _COLORS[color]
    return color


_COLORS = {}
PURPLE = DEFAULT_COLORS["PURPLE"]
MAGENTA = DEFAULT_COLORS["MAGENTA"]
GREEN = DEFAULT_COLORS["GREEN"]
BORDER_GLOW = f"glow({MAGENTA})"
refresh_palette_colors()

DEFAULT_ICON = "\uf2f2"  # Nerd Font stopwatch, matches items/timer.sh

# JankyBorders integration:
SYNC_BORDER_SCRIPT = os.path.expanduser("~/.config/borders/sync-border.sh")
URGENT_COLOR_SECONDS = 60  # label turns magenta this close to the end
URGENT_BORDER_SECONDS = 10  # border glows and the icon blinks this close
GLOW_HOLD_SECONDS = 4  # the glow lingers this long after time is up

# Workflows: each phase is label / seconds / icon / palette color key / done sound.
TOMATO = "\U0001F345"
COFFEE = "\u2615"
LAPTOP = "\U0001F4BB"
STANDING = "\U0001F9CD"

WORKFLOWS = {
    "pomodoro": [
        {"label": "Focus", "secs": 1500, "icon": TOMATO, "color": "PURPLE", "sound": "Glass"},
        {"label": "Break", "secs": 300, "icon": COFFEE, "color": "GREEN", "sound": "Tink"},
    ],
    "deep": [
        {"label": "Focus", "secs": 3120, "icon": TOMATO, "color": "PURPLE", "sound": "Glass"},
        {"label": "Break", "secs": 1020, "icon": COFFEE, "color": "GREEN", "sound": "Tink"},
    ],
    "sitstand": [
        {"label": "Sit", "secs": 1800, "icon": LAPTOP, "color": "PURPLE", "sound": "Glass"},
        {"label": "Stand", "secs": 600, "icon": STANDING, "color": "GREEN", "sound": "Tink"},
    ],
}

PID_FILE = "/tmp/sketchybar_timer.pid"
READY_FILE = "/tmp/sketchybar_timer.ready"
STANDING_SEQUENCE_STOP_HOUR = 20


# main function:
def main(argv):
    if len(argv) < 2:
        print_usage()
        sys.exit(1)

    command = argv[1]

    if command == "stop":
        stop_running(clear_label=True)
        return

    seconds = None
    phases = None

    if command == "timer" and len(argv) == 3:
        try:
            seconds = int(argv[2])
        except ValueError:
            print_usage()
            sys.exit(1)
        if seconds <= 0:
            print("Duration must be > 0 seconds", file=sys.stderr)
            print_usage()
            sys.exit(1)
    elif command == "sequence" and len(argv) == 3:
        try:
            phases = parse_sequence(argv[2])
        except ValueError as error:
            print(error, file=sys.stderr)
            print_usage()
            sys.exit(1)
    elif command == "workflow" and len(argv) == 3:
        if argv[2] not in WORKFLOWS:
            print("Unknown workflow: " + argv[2], file=sys.stderr)
            print_usage()
            sys.exit(1)
        phases = [dict(phase) for phase in WORKFLOWS[argv[2]]]
    elif command != "stopwatch" or len(argv) != 2:
        print_usage()
        sys.exit(1)

    stop_running(clear_label=False)
    set_timer_item(label="", icon=DEFAULT_ICON, icon_color="PURPLE", icon_drawing=True)
    write_pid()
    setup_signal_handlers()

    # set start time:
    start_time = int(time.time())

    if command == "stopwatch":
        stopwatch(start_time)
        return

    if command == "timer":
        # set end time:
        end_time = start_time + seconds

        # start countdown:
        count_down(start_time, end_time, "Timer")

        # finish message, sound, and glow hold:
        if is_current_process():
            remove_pid_file()
            finish_one_shot()
        return

    if phases:
        run_sequence(phases)
        return


def print_usage():
    print(
        "Usage: timer.py stopwatch|timer <seconds>"
        "|sequence <label:seconds,...>|workflow <%s>|stop"
        % "|".join(WORKFLOWS),
        file=sys.stderr,
    )


def parse_sequence(sequence):
    phases = []

    for phase in sequence.split(","):
        label, separator, seconds = phase.partition(":")

        if not separator or not label.strip():
            raise ValueError("Invalid sequence phase: " + phase)

        try:
            duration = int(seconds)
        except ValueError as error:
            raise ValueError("Invalid sequence duration: " + phase) from error

        if duration <= 0:
            raise ValueError("Sequence duration must be greater than zero: " + phase)

        phases.append(
            {
                "label": label.strip(),
                "secs": duration,
                "icon": None,
                "color": "PURPLE",
                "sound": "Blow",
            }
        )

    if not phases:
        raise ValueError("Sequence must include at least one phase")

    return phases


def setup_signal_handlers():
    signal.signal(signal.SIGTERM, handle_exit)
    signal.signal(signal.SIGINT, handle_exit)


def handle_exit(signum, frame):
    # A newer timer instance (or an explicit kill) took over: never leave
    # the border stuck in glow mode.
    restore_border()
    remove_pid_file()
    sys.exit(0)


def write_pid():
    try:
        os.remove(READY_FILE)
    except FileNotFoundError:
        pass
    with open(PID_FILE, "w", encoding="utf-8") as pid_file:
        pid_file.write(str(os.getpid()))


def read_pid():
    try:
        with open(PID_FILE, "r", encoding="utf-8") as pid_file:
            return int(pid_file.read().strip())
    except (FileNotFoundError, ValueError):
        return None


def remove_pid_file():
    if is_current_process():
        try:
            os.remove(READY_FILE)
        except FileNotFoundError:
            pass
        try:
            os.remove(PID_FILE)
        except FileNotFoundError:
            pass


def is_process_running(pid):
    try:
        os.kill(pid, 0)
        return True
    except OSError:
        return False


def is_current_process():
    return read_pid() == os.getpid()


def _ancestor_pids():
    """All ancestor pids of this process — never kill these, because a
    wrapper shell that merely mentions "timer.py" in its own command line
    would otherwise match the scan below."""
    pids = set()
    pid = os.getpid()
    for _ in range(20):
        result = subprocess.run(
            ["ps", "-o", "ppid=", "-p", str(pid)],
            capture_output=True,
            check=False,
            text=True,
        )
        try:
            pid = int(result.stdout.strip())
        except ValueError:
            break
        if pid <= 1:
            break
        pids.add(pid)
    return pids


def stop_running(clear_label):
    # Kill every other timer.py process instead of trusting the pid file:
    # the file can go stale when instances race each other, and any orphan
    # would keep overwriting the bar label.
    me = os.getpid()
    protected = _ancestor_pids() | {me}
    script_real = os.path.realpath(__file__)
    victims = []
    result = subprocess.run(
        ["ps", "-axo", "pid=,command="],
        capture_output=True,
        check=False,
        text=True,
    )
    for line in result.stdout.splitlines():
        parts = line.strip().split(None, 1)
        if len(parts) < 2:
            continue
        try:
            pid = int(parts[0])
        except ValueError:
            continue
        if pid in protected:
            continue
        try:
            tokens = shlex.split(parts[1])
        except ValueError:
            tokens = parts[1].split()
        if len(tokens) < 2 or "python" not in os.path.basename(tokens[0]).lower():
            continue
        # Match only direct `python ... <path/to/timer.py> ...`, never `-m py_compile` etc.
        script_arg = next((t for t in tokens[1:] if not t.startswith("-")), None)
        if not script_arg or "-m" in tokens[1 : tokens.index(script_arg)]:
            continue
        if os.path.realpath(script_arg) == script_real or script_arg.endswith("/sketchybar/plugins/timer.py"):
            victims.append(pid)

    for pid in victims:
        try:
            os.kill(pid, signal.SIGTERM)
        except ProcessLookupError:
            pass

    for _ in range(10):
        if not any(is_process_running(pid) for pid in victims):
            break
        time.sleep(0.1)

    for pid in victims:
        if is_process_running(pid):
            try:
                os.kill(pid, signal.SIGKILL)
            except ProcessLookupError:
                pass

    try:
        os.remove(PID_FILE)
    except FileNotFoundError:
        pass
    try:
        os.remove(READY_FILE)
    except FileNotFoundError:
        pass

    if clear_label:
        restore_border()
        reset_item()


def stopwatch(start_time):
    while True:
        current_time = int(time.time())
        delta = max(0, current_time - start_time)

        set_timer_item(
            label="Timer: " + format_seconds(delta),
            color="PURPLE",
            icon=DEFAULT_ICON,
            icon_color="PURPLE",
            icon_drawing=True,
        )

        time.sleep(1)


def run_sequence(phases):
    standing = is_standing_sequence(phases)

    while is_current_process():
        for index, phase in enumerate(phases):
            start_time = int(time.time())
            end_time = start_time + phase["secs"]

            count_down(
                start_time,
                end_time,
                phase["label"],
                color_normal=phase["color"],
                icon=phase["icon"],
                icon_color=phase["color"],
            )

            if not is_current_process():
                return

            next_label = phases[(index + 1) % len(phases)]["label"]
            finish_phase(phase["sound"], next_label)

            if standing and is_after_standing_sequence_cutoff():
                restore_border()
                reset_item()
                remove_pid_file()
                return


def is_standing_sequence(phases):
    labels = {phase["label"].strip().lower() for phase in phases}
    return "sit" in labels or "stand" in labels


def is_after_standing_sequence_cutoff():
    return datetime.now().hour >= STANDING_SEQUENCE_STOP_HOUR


def next_action_message(label):
    normalized_label = label.strip().lower()

    if normalized_label == "stand":
        return "Standup!!"

    if normalized_label == "sit":
        return "Sit Down!!"

    if normalized_label == "break":
        return "Break!!"

    if normalized_label == "focus":
        return "Focus!!"

    return "Time Up!"


def count_down(start_time, end_time, label, color_normal="PURPLE", icon=None, icon_color=None):
    glowed = False
    delta = max(0, end_time - start_time)

    while delta > 1:
        current_time = int(time.time())
        delta = max(0, end_time - current_time)
        if delta == 0:
            break

        refresh_palette_colors()
        # magenta when the end is close:
        color = "MAGENTA" if delta <= URGENT_COLOR_SECONDS else color_normal

        kwargs = {"icon_drawing": (delta % 2 == 0) if (icon and delta <= URGENT_BORDER_SECONDS) else True}
        if icon:
            kwargs["icon"] = icon
            kwargs["icon_color"] = icon_color

        if delta <= URGENT_BORDER_SECONDS and not glowed:
            set_border(BORDER_GLOW)
            glowed = True

        set_timer_item(label + ": " + format_seconds(delta), color, **kwargs)

        time.sleep(1)


def set_border(style):
    subprocess.run(["borders", "active_color=" + style], check=False)


def restore_border():
    if os.path.isfile(SYNC_BORDER_SCRIPT):
        subprocess.run(["/bin/bash", SYNC_BORDER_SCRIPT], check=False)


def set_timer_item(label=None, color=None, icon=None, icon_color=None, icon_drawing=None):
    args = ["sketchybar", "--set", "timer"]

    if label is not None:
        args.append("label=" + label)

    if color:
        args.append("label.color=" + resolve_color(color))

    if icon:
        args.append("icon=" + icon)

    if icon_color:
        args.append("icon.color=" + resolve_color(icon_color))

    if icon_drawing is not None:
        args.append("icon.drawing=" + ("on" if icon_drawing else "off"))

    subprocess.run(args, check=True)
    if is_current_process() and not os.path.exists(READY_FILE):
        with open(READY_FILE, "w", encoding="utf-8") as ready_file:
            ready_file.write(str(os.getpid()))


def reset_item():
    set_timer_item(label="", color="PURPLE", icon=DEFAULT_ICON, icon_color="PURPLE", icon_drawing=True)


def play(sound, repeats):
    for _ in range(repeats):
        subprocess.run(
            ["afplay", f"/System/Library/Sounds/{sound}.aiff"], check=False
        )


def finish_one_shot():
    set_timer_item(label="Time Up!", color="MAGENTA", icon_drawing=True)
    play("Blow", 2)
    time.sleep(GLOW_HOLD_SECONDS)
    restore_border()
    reset_item()


def finish_phase(sound, next_label):
    set_timer_item(label=next_action_message(next_label), color="MAGENTA", icon_drawing=True)
    play(sound, 1)
    # let the glow linger, then restore without blocking the next phase:
    subprocess.Popen(
        ["/bin/bash", "-c", f'sleep {GLOW_HOLD_SECONDS}; /bin/bash "$1"', "_", SYNC_BORDER_SCRIPT],
        start_new_session=True,
    )


def format_seconds(seconds):
    output = ""

    # 3600sec -> 01:00:00
    if seconds >= 3600:
        for duration in (3600, 60, 1):
            output += str(seconds // duration).zfill(2) + ":"
            seconds = seconds % duration

    # 3599sec -> 59:59
    else:
        for duration in (60, 1):
            output += str(seconds // duration).zfill(2) + ":"
            seconds = seconds % duration

    return output.rstrip(":")


if __name__ == "__main__":
    try:
        main(sys.argv)
    finally:
        remove_pid_file()
