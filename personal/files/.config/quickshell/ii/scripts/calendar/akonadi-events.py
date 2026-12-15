#!/usr/bin/env python3
"""Read the visible calendar dates from Akonadi via KonsoleKalendar."""

import csv
from datetime import date
import json
import subprocess
import sys


def main():
    result = {"events": [], "error": ""}
    try:
        start = date.fromisoformat(sys.argv[1])
        end = date.fromisoformat(sys.argv[2])
        if end < start or (end - start).days > 62:
            raise ValueError("Invalid calendar range")

        command = [
            "konsolekalendar", "--view", "--allow-gui",
            "--date", start.isoformat(), "--end-date", end.isoformat(),
            "--time", "00:00", "--end-time", "23:59",
            "--export-type", "CSV",
        ]
        completed = subprocess.run(command, capture_output=True, text=True, timeout=30, check=True)
        seen = set()
        for row in csv.reader(completed.stdout.splitlines()):
            if len(row) != 8:
                continue
            day, start_time, _, _, title, _, _, uid = row
            if not title or not start.isoformat() <= day <= end.isoformat():
                continue
            key = (day, start_time, title, uid)
            if key in seen:
                continue
            seen.add(key)
            result["events"].append({"date": day, "time": start_time[:5], "title": title})
        result["events"].sort(key=lambda event: (event["date"], event["time"], event["title"]))
    except FileNotFoundError:
        result["error"] = "Install akonadi-calendar-tools to show Merkuro events"
    except subprocess.TimeoutExpired:
        result["error"] = "Calendar request timed out"
    except subprocess.CalledProcessError:
        result["error"] = "Could not read Akonadi calendars"
    except (IndexError, ValueError):
        result["error"] = "Invalid calendar range"

    print(json.dumps(result, ensure_ascii=False))


if __name__ == "__main__":
    main()
