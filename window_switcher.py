#!/usr/bin/env python3
import subprocess
import sys

def get_windows_x11():
    try:
        out = subprocess.check_output(["wmctrl", "-l"], universal_newlines=True)
        windows = []
        for line in out.splitlines():
            parts = line.split(None, 3)
            if len(parts) == 4:
                win_id, desktop, pid, title = parts
                if int(desktop) != -1:
                    windows.append((win_id, title))
        return windows
    except FileNotFoundError:
        print("Error: 'wmctrl' is not installed.")
        sys.exit(1)

def main():
    windows = get_windows_x11()
    if not windows:
        print("No windows found.")
        return
    options = "\n".join([title for wid, title in windows])
    try:
        rofi_cmd = ["rofi", "-dmenu", "-p", "Switch Window", "-i"]
        proc = subprocess.Popen(rofi_cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, universal_newlines=True)
        stdout, _ = proc.communicate(input=options)
        selected_title = stdout.strip()
        if not selected_title:
            return
        for wid, title in windows:
            if title == selected_title:
                subprocess.run(["wmctrl", "-ia", wid])
                break
    except FileNotFoundError:
        print("Error: 'rofi' is not installed.")
        sys.exit(1)

if __name__ == "__main__":
    main()
