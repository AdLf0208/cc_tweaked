#!/usr/bin/env python3
"""Generate the four modem blockstates from the artefact's own shapes.

`javap`/`unzip -p` of CC: Tweaked 1.121.0 gives:

* `wireless_modem_normal`/`_advanced`: `facing` (6) x `on` (2) = 12 variants, the jar's
  down/up x-rotations and four horizontal y-rotations over `minecraft:block/orientable`;
* `wired_modem_full`: `modem` x `peripheral` (2 x 2 = 4), four generated face models;
* `cable`: `cable` (2) x the jar's 25-value `modem` enum (`CableModemVariant`, serialized
  names `none` and 6 directions x on/off x peripheral/not) = 50 variants. The jar renders a
  multipart core plus arms; this port declares every state and draws one generated core for
  each — the arm raytrace/rendering is a recorded deviation in `notes.md` §Slice 10, as the
  monitors' 48 edge textures are in §Slice 4.

    python3 tools/gen_modem_states.py            # write the blockstate JSON files
    python3 tools/gen_modem_states.py --check    # exit 1 if any differs
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
BLOCKSTATES = ROOT / "assets" / "computercraft" / "blockstates"

# The jar's blockstate rotations for a six-facing modem.
FACINGS: dict[str, dict[str, int]] = {
    "down": {"x": 90},
    "up": {"x": 270},
    "north": {"y": 0},
    "south": {"y": 180},
    "west": {"y": 270},
    "east": {"y": 90},
}

# `CableModemVariant.getSerializedName()` (javap -c -p), in the enum's own order.
MODEM_STATES = ["none"] + [
    f"{direction}_{on}{peripheral}"
    for direction in ("down", "up", "north", "south", "west", "east")
    for on in ("off", "on")
    for peripheral in ("", "_peripheral")
]


def wireless_blockstate(name: str) -> bytes:
    variants = {
        f"facing={facing},on={str(on).lower()}": {
            "model": f"computercraft:block/{name}_{'on' if on else 'off'}",
            **rotation,
        }
        for facing, rotation in FACINGS.items()
        for on in (False, True)
    }
    return (json.dumps({"variants": variants}, indent=2) + "\n").encode()


def wired_full_blockstate() -> bytes:
    models = {
        (False, False): "wired_modem_full_off",
        (True, False): "wired_modem_full_on",
        (False, True): "wired_modem_full_off_peripheral",
        (True, True): "wired_modem_full_on_peripheral",
    }
    variants = {
        f"modem={str(modem_on).lower()},peripheral={str(peripheral).lower()}": {
            "model": f"computercraft:block/{models[(modem_on, peripheral)]}"
        }
        for modem_on in (False, True)
        for peripheral in (False, True)
    }
    return (json.dumps({"variants": variants}, indent=2) + "\n").encode()


def cable_blockstate() -> bytes:
    variants = {
        f"cable={str(cable).lower()},modem={modem}": {"model": "computercraft:block/cable"}
        for cable in (False, True)
        for modem in MODEM_STATES
    }
    return (json.dumps({"variants": variants}, indent=2) + "\n").encode()


FILES = {
    "wireless_modem_normal.json": wireless_blockstate("wireless_modem_normal"),
    "wireless_modem_advanced.json": wireless_blockstate("wireless_modem_advanced"),
    "wired_modem_full.json": wired_full_blockstate(),
    "cable.json": cable_blockstate(),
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
    detail = (
        "2 wireless x 6 facings x on/off + 1 wired x 4 booleans + 1 cable x 2 x 25 modem states"
    )
    print(
        f"{len(FILES)} blockstates ({detail}): "
        + ("byte-identical" if not failed else "STALE")
        if args.check else f"wrote {len(FILES)} blockstates under {BLOCKSTATES}",
        file=sys.stderr,
    )
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
