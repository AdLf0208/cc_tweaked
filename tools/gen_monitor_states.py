#!/usr/bin/env python3
"""Generate the monitors', disk drive's, printer's and relay's blockstates from the artefact's shape.

The jar's `monitor_normal.json` / `monitor_advanced.json` vary `facing` (4), `orientation` (3)
and an edge-connection `state` (16 values: `none` and every combination of l/r/u/d). This port
has no multi-block panel or `orientation` placement yet, so it declares `facing` and the jar's
16 edge values and renders every one with the same generated single-block model. The declaration
is what lets `/setblock ...[state=lrud]` be accepted and read back; the edge rendering is a
recorded deviation (`notes.md`, "Slice 4").

    python3 tools/gen_monitor_states.py            # write the blockstate JSON files
    python3 tools/gen_monitor_states.py --check    # exit 1 if any differs
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
BLOCKSTATES = ROOT / "assets" / "computercraft" / "blockstates"

FACINGS = {"north": 0, "east": 90, "south": 180, "west": 270}
STATES = [
    "none", "l", "r", "u", "d", "lr", "lu", "ld", "ru", "rd", "ud",
    "lru", "lrd", "lud", "rud", "lrud",
]


def blockstate(name: str) -> bytes:
    variants = {
        f"facing={facing},state={state}": {
            "model": f"computercraft:block/{name}",
            "y": degrees,
        }
        for facing, degrees in FACINGS.items()
        for state in STATES
    }
    return (json.dumps({"variants": variants}, indent=2) + "\n").encode()


def drive_blockstate() -> bytes:
    """The jar's disk drive: `facing` (4) x `state` (empty/full/invalid) = 12 variants."""
    variants = {
        f"facing={facing},state={state}": {
            "model": "computercraft:block/disk_drive_empty",
            "y": degrees,
        }
        for facing, degrees in FACINGS.items()
        for state in ("empty", "full", "invalid")
    }
    return (json.dumps({"variants": variants}, indent=2) + "\n").encode()


def printer_blockstate() -> bytes:
    """The jar's printer: `facing` (4) x `top` x `bottom` = 16 variants.

    Each tray combination gets the artefact's own model name; the four models share the generated
    side/top art and differ only in the paper bands drawn by `gen_textures.py`.
    """
    models = {
        (False, False): "printer_empty",
        (True, False): "printer_top_full",
        (False, True): "printer_bottom_full",
        (True, True): "printer_both_full",
    }
    variants = {
        f"facing={facing},top={str(top).lower()},bottom={str(bottom).lower()}": {
            "model": f"computercraft:block/{models[(top, bottom)]}",
            "y": degrees,
        }
        for facing, degrees in FACINGS.items()
        for top in (False, True)
        for bottom in (False, True)
    }
    return (json.dumps({"variants": variants}, indent=2) + "\n").encode()


def relay_blockstate() -> bytes:
    """The jar's redstone relay: only `facing` (4 variants), over `minecraft:block/orientable`."""
    variants = {
        f"facing={facing}": {
            "model": "computercraft:block/redstone_relay",
            "y": degrees,
        }
        for facing, degrees in FACINGS.items()
    }
    return (json.dumps({"variants": variants}, indent=2) + "\n").encode()


FILES = {
    "monitor_normal.json": blockstate("monitor_normal"),
    "monitor_advanced.json": blockstate("monitor_advanced"),
    "disk_drive.json": drive_blockstate(),
    "printer.json": printer_blockstate(),
    "redstone_relay.json": relay_blockstate(),
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    failed = False
    for name, data in FILES.items():
        path = BLOCKSTATES / name
        if args.check:
            if not path.is_file() or path.read_bytes() != data:
                print(f"{path}: differs from the generator's output", file=sys.stderr)
                failed = True
        else:
            path.write_bytes(data)
    print(
        f"{len(FILES)} blockstates (2 monitors x 4 facings x 16 edge states + "
        f"1 drive x 4 facings x 3 states + 1 printer x 4 facings x 2 trays + "
        f"1 relay x 4 facings): "
        + ("byte-identical" if not failed else "STALE")
        if args.check else f"wrote {len(FILES)} blockstates under {BLOCKSTATES}",
        file=sys.stderr,
    )
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
