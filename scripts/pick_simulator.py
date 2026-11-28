#!/usr/bin/env python3
"""Print the UDID of the available simulator matching a name pattern on the NEWEST runtime.

Used by the nightly UI-test steps (Task 17). Reads `xcrun simctl list devices available --json`
from stdin, or runs it when stdin is a terminal. Prints nothing and exits 1 when no device
matches.

Usage: xcrun simctl list devices available --json | python3 scripts/pick_simulator.py --platform iOS --model '^iPad Pro 11'
"""
import argparse
import json
import re
import subprocess
import sys


def runtime_version(key: str, platform: str):
    """`com.apple.CoreSimulator.SimRuntime.iOS-26-2` -> (26, 2); None for another platform."""
    m = re.search(rf"\.{re.escape(platform)}-(\d+(?:-\d+)*)$", key)
    return tuple(int(x) for x in m.group(1).split("-")) if m else None


def pick(devices_json: dict, platform: str, model: str):
    best = None
    for key, devices in devices_json.get("devices", {}).items():
        version = runtime_version(key, platform)
        if version is None:
            continue
        for dev in devices:
            if dev.get("isAvailable", True) and re.search(model, dev.get("name", "")):
                if best is None or version > best[0]:
                    best = (version, dev["udid"])
    return best[1] if best else None


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--platform", required=True, help="iOS, watchOS, tvOS, xrOS")
    parser.add_argument("--model", default=".", help="Python regex searched in the device name")
    args = parser.parse_args(argv)
    if sys.stdin.isatty():
        raw = subprocess.run(["xcrun", "simctl", "list", "devices", "available", "--json"],
                             check=True, capture_output=True, text=True).stdout
    else:
        raw = sys.stdin.read()
    udid = pick(json.loads(raw), args.platform, args.model)
    if udid is None:
        return 1
    print(udid)
    return 0


if __name__ == "__main__":
    sys.exit(main())
