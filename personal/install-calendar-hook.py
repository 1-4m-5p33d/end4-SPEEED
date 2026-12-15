#!/usr/bin/env python3
"""Make the installed ii clock open the personal calendar popover."""

import argparse
from pathlib import Path
import sys


OLD_CLOCK = """    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: !Config.options.bar.tooltips.clickToShow

        ClockWidgetPopup {
            hoverTarget: mouseArea
        }
    }
"""
NEW_CLOCK = """    MouseArea {
        id: mouseArea
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: calendarPopup.visible = !calendarPopup.visible
    }

    ClockWidgetPopup {
        id: calendarPopup
        anchorItem: mouseArea
    }
"""

OLD_VERTICAL = OLD_CLOCK.replace("ClockWidgetPopup {", "Bar.ClockWidgetPopup {")
NEW_VERTICAL = NEW_CLOCK.replace("ClockWidgetPopup {", "Bar.ClockWidgetPopup {")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("shell_dir", type=Path)
    args = parser.parse_args()

    targets = (
        ("horizontal clock", args.shell_dir / "modules/ii/bar/ClockWidget.qml", OLD_CLOCK, NEW_CLOCK),
        ("vertical clock", args.shell_dir / "modules/ii/verticalBar/VerticalClockWidget.qml", OLD_VERTICAL, NEW_VERTICAL),
    )
    changes = []
    for label, path, old, new in targets:
        content = path.read_text(encoding="utf-8")
        if content.count(new) == 1:
            print(f"Calendar {label} already installed")
            continue
        if content.count(old) != 1:
            raise ValueError(f"{label} differs from the expected upstream layout: {path}")
        changes.append((label, path, content.replace(old, new, 1)))

    for label, path, content in changes:
        if not args.dry_run:
            path.write_text(content, encoding="utf-8")
        print(f"{'Would install' if args.dry_run else 'Installed'} calendar {label}")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as error:
        print(f"Calendar: {error}", file=sys.stderr)
        sys.exit(1)
