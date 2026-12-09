#!/usr/bin/python3
import html
import json
import subprocess
import sys
import time

WHITE = "#ffffff"
GRAY = "#6e6e6e"


def get_workspaces_markup() -> str:
    try:
        ws_out = subprocess.check_output(
            ["niri", "msg", "-j", "workspaces"],
            stderr=subprocess.DEVNULL,
            text=True,
        )
        workspaces = json.loads(ws_out)

        win_ws_ids: set[int] = set()
        try:
            win_out = subprocess.check_output(
                ["niri", "msg", "-j", "windows"],
                stderr=subprocess.DEVNULL,
                text=True,
            )
            for w in json.loads(win_out):
                wid = w.get("workspace_id")
                if wid is not None:
                    win_ws_ids.add(wid)
        except Exception:
            pass

        workspaces.sort(key=lambda ws: (str(ws.get("output", "")), int(ws.get("idx", 0))))

        parts: list[str] = []
        for ws in workspaces:
            is_active = bool(ws.get("is_focused") or ws.get("is_active"))
            has_windows = (ws.get("id") in win_ws_ids) or (ws.get("active_window_id") is not None)
            if not is_active and not has_windows:
                continue

            label = str(ws.get("name") or ws.get("idx", ""))
            if not label:
                continue
            safe = html.escape(label)
            if is_active:
                parts.append(f'<span foreground="{WHITE}" font_weight="bold">{safe}</span>')
            else:
                parts.append(f'<span foreground="{GRAY}">{safe}</span>')

        return " ".join(parts)
    except Exception:
        return ""


def emit(markup: str) -> None:
    sys.stdout.write(markup + "\n")
    sys.stdout.flush()


def main() -> None:
    last = None
    cur = get_workspaces_markup()
    emit(cur)
    last = cur

    while True:
        try:
            proc = subprocess.Popen(
                ["niri", "msg", "-j", "event-stream"],
                stdout=subprocess.PIPE,
                stderr=subprocess.DEVNULL,
                text=True,
            )
            assert proc.stdout is not None
            for line in proc.stdout:
                if "Workspace" in line or "Window" in line:
                    cur = get_workspaces_markup()
                    if cur != last:
                        emit(cur)
                        last = cur
            proc.wait()
        except Exception:
            pass
        time.sleep(1)


if __name__ == "__main__":
    main()

