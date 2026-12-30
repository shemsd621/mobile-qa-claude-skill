#!/usr/bin/env python3
"""List the on-screen elements in an Android UI dump with their tap coordinates.

Usage:
    python3 ui.py <dump.xml>

The dump comes from the bridge's ``ui <name>`` command (``uiautomator dump``).
Each output line is:

    <*|space> [x,y] <width>x<height> <class> '<label>' <resource-id>

``*`` marks clickable elements, and ``[x,y]`` is the element's centre to pass to
``tap x y``. Elements with no label that are not clickable are skipped.
"""
import re
import sys
import xml.etree.ElementTree as ET

BOUNDS = re.compile(r"\d+")
MAX_LABEL = 70


def describe(node):
    """Return one display line for a node, or None if it isn't worth listing."""
    label = (node.get("text") or node.get("content-desc") or "").strip()
    clickable = node.get("clickable") == "true"
    if not label and not clickable:
        return None
    coords = [int(v) for v in BOUNDS.findall(node.get("bounds", ""))]
    if len(coords) != 4:
        return None
    x1, y1, x2, y2 = coords
    widget = node.get("class", "").split(".")[-1]
    res_id = node.get("resource-id", "").split("/")[-1]
    mark = "*" if clickable else " "
    return (f"{mark} [{(x1 + x2) // 2},{(y1 + y2) // 2}] {x2 - x1}x{y2 - y1} "
            f"{widget} {label[:MAX_LABEL]!r} {res_id}")


def main(argv):
    if len(argv) != 2:
        print(__doc__.strip(), file=sys.stderr)
        return 2
    try:
        root = ET.parse(argv[1]).getroot()
    except (OSError, ET.ParseError) as err:
        print(f"Cannot read UI dump {argv[1]}: {err}", file=sys.stderr)
        return 1
    for node in root.iter("node"):
        line = describe(node)
        if line:
            print(line)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
