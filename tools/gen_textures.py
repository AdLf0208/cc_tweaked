#!/usr/bin/env python3
"""Generate the port's block and item textures — its own art, from a named palette.

CC: Tweaked's textures are ComputerCraft Public License 1.0.0, and section 7 of
that licence forbids using the mod's assets "in other games", which is the
reviewer's finding on the 0.2.0 package. Not one upstream pixel is read or
copied here: only the block's **shape** (a 16x16 front, side and top of a case
with a screen) and its **ids** (`computer_normal_front`, `_side`, `_top`,
`computer_on`) are followed, and every pixel comes from the palette below. The
precedent is MineColonies' regenerated art (`ARCHITECTURE.md` §8).

The output is deterministic: the PNGs use stored (uncompressed) deflate blocks,
so the same palette always gives the same bytes, and `--check` re-renders into
memory and compares byte for byte.

    python3 tools/gen_textures.py            # write assets/computercraft/textures/block/
    python3 tools/gen_textures.py --check    # exit 1 if a file differs from what it would write

Palette (one named colour per part; every texture below is composed from these only):

    CASE_LIGHT  #c6c6c6   the case's lit top edge
    CASE        #9a9a9a   the case itself
    CASE_DARK   #6f6f6f   its shadowed edge and the vents
    ADVANCED_*  gold      the advanced computer's case (its own palette, not upstream's)
    COMMAND_*   purple    the command computer's case (its own palette, not upstream's)
    BEZEL       #3a3f44   the screen's bezel
    SCREEN_OFF  #101416   the powered-off screen
    SCREEN_ON   #2e6f5e   the lit screen
    SCREEN_GLOW #58c39a   the lit screen's scanlines
    MONITOR_*   blue-grey the normal monitor's case; ADVANCED_* the advanced monitor's

The case colour is the only thing that tells the three computers apart in the jar's own art, so it
is the one thing each palette changes: the family is drawn from the same shapes with three cases.
"""

from __future__ import annotations

import argparse
from pathlib import Path
import struct
import sys
import zlib

ROOT = Path(__file__).resolve().parents[1]
TEXTURES = ROOT / "assets" / "computercraft" / "textures" / "block"
ITEM_TEXTURES = ROOT / "assets" / "computercraft" / "textures" / "item"

PALETTE = {
    "case_light": (0xC6, 0xC6, 0xC6),
    "case": (0x9A, 0x9A, 0x9A),
    "case_dark": (0x6F, 0x6F, 0x6F),
    "advanced_light": (0xF0, 0xDE, 0xA6),
    "advanced": (0xD6, 0xB4, 0x5C),
    "advanced_dark": (0x9A, 0x7B, 0x2C),
    "command_light": (0xC0, 0xB0, 0xDC),
    "command": (0x8A, 0x76, 0xAD),
    "command_dark": (0x59, 0x48, 0x78),
    "bench_light": (0xA8, 0xD8, 0xD0),
    "bench": (0x6F, 0xA9, 0xA0),
    "bench_dark": (0x47, 0x72, 0x6C),
    "monitor_light": (0xC8, 0xD2, 0xD6),
    "monitor": (0x8F, 0xA3, 0xAB),
    "monitor_dark": (0x5E, 0x70, 0x78),
    "drive_light": (0xB9, 0xC2, 0xC9),
    "drive": (0x8A, 0x99, 0xA4),
    "drive_dark": (0x5C, 0x6A, 0x73),
    "speaker_light": (0xE8, 0xC8, 0x9A),
    "speaker": (0xC8, 0x8A, 0x4A),
    "speaker_dark": (0x7A, 0x4C, 0x24),
    "printer_light": (0xC8, 0xD6, 0xCC),
    "printer": (0x86, 0xA6, 0x95),
    "printer_dark": (0x50, 0x6B, 0x5C),
    "printer_paper": (0xEE, 0xE6, 0xD0),
    "relay_light": (0xE8, 0xB4, 0xA6),
    "relay": (0xC0, 0x6A, 0x54),
    "relay_dark": (0x7A, 0x38, 0x2C),
    "modem_light": (0x9A, 0xD2, 0xC8),
    "modem": (0x4C, 0x8C, 0x82),
    "modem_dark": (0x2C, 0x56, 0x50),
    "ender_light": (0xC8, 0xB4, 0xE0),
    "ender": (0x7C, 0x62, 0xA8),
    "ender_dark": (0x48, 0x34, 0x70),
    "wired_light": (0xB6, 0xC4, 0xCE),
    "wired": (0x74, 0x88, 0x98),
    "wired_dark": (0x42, 0x52, 0x60),
    "cable_light": (0xCE, 0xD2, 0xD4),
    "cable": (0x86, 0x92, 0x96),
    "cable_dark": (0x50, 0x5A, 0x5E),
    "bezel": (0x3A, 0x3F, 0x44),
    "screen_off": (0x10, 0x14, 0x16),
    "screen_on": (0x2E, 0x6F, 0x5E),
    "screen_glow": (0x58, 0xC3, 0x9A),
}


def rgba(name: str) -> tuple[int, int, int, int]:
    r, g, b = PALETTE[name]
    return (r, g, b, 255)


def png(width: int, height: int, pixels: list[tuple[int, int, int, int]]) -> bytes:
    """An RGBA PNG with stored deflate blocks: same input, same bytes, on any Python."""
    raw = bytearray()
    for y in range(height):
        raw.append(0)  # filter: none
        for x in range(width):
            raw.extend(pixels[y * width + x])

    def chunk(kind: bytes, payload: bytes) -> bytes:
        return (
            struct.pack(">I", len(payload))
            + kind
            + payload
            + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF)
        )

    deflate = bytearray(b"\x78\x01")
    data = bytes(raw)
    for start in range(0, len(data), 0xFFFF):
        block = data[start : start + 0xFFFF]
        final = 1 if start + 0xFFFF >= len(data) else 0
        deflate.append(final)
        deflate.extend(struct.pack("<HH", len(block), len(block) ^ 0xFFFF))
        deflate.extend(block)
    deflate.extend(struct.pack(">I", zlib.adler32(data) & 0xFFFFFFFF))
    header = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header) + chunk(b"IDAT", bytes(deflate)) + chunk(b"IEND", b"")


Case = tuple[str, str, str]

#: The ordinary computer's case: light, body, dark.
CASE: Case = ("case_light", "case", "case_dark")


def case_pixel(x: int, y: int, case: Case = CASE) -> tuple[int, int, int, int]:
    """The case: light along the top and left, dark along the bottom and right."""
    light, body, dark = case
    if x == 0 or y == 0:
        return rgba(light)
    if x == 15 or y == 15:
        return rgba(dark)
    return rgba(body)


def front_texture(lit: bool, case: Case = CASE) -> bytes:
    """A case with a bevelled screen: 2 px of bezel, 11x10 of screen, 1 px of case."""
    pixels = []
    for y in range(16):
        for x in range(16):
            inside_screen = 3 <= x <= 13 and 3 <= y <= 12
            bezel = 2 <= x <= 14 and 2 <= y <= 13
            if inside_screen:
                # Two scanlines on the lit screen, one on the dark one, so the two
                # states read differently at a glance without any upstream pixel.
                if lit and y in (5, 9):
                    pixels.append(rgba("screen_glow"))
                elif not lit and y == 12:
                    pixels.append(rgba("bezel"))
                else:
                    pixels.append(rgba("screen_on" if lit else "screen_off"))
            elif bezel:
                pixels.append(rgba("bezel"))
            else:
                pixels.append(case_pixel(x, y, case))
    return png(16, 16, pixels)


def side_texture(case: Case = CASE) -> bytes:
    """The case with two pairs of vents down the middle."""
    pixels = []
    for y in range(16):
        for x in range(16):
            if 5 <= x <= 10 and (y in (6, 7, 9, 10)):
                pixels.append(rgba("case_dark"))
            else:
                pixels.append(case_pixel(x, y, case))
    return png(16, 16, pixels)


def top_texture(case: Case = CASE) -> bytes:
    """The case with one seam across it and a small drive bay."""
    pixels = []
    for y in range(16):
        for x in range(16):
            if y == 8:
                pixels.append(rgba("case_dark"))
            elif 3 <= x <= 12 and 3 <= y <= 5:
                pixels.append(rgba("bezel"))
            else:
                pixels.append(case_pixel(x, y, case))
    return png(16, 16, pixels)


ADVANCED: Case = ("advanced_light", "advanced", "advanced_dark")
COMMAND: Case = ("command_light", "command", "command_dark")
#: The peripheral probe's case: a colour none of the computers uses, so a screenshot tells which
#: block answered.
BENCH: Case = ("bench_light", "bench", "bench_dark")
#: The two monitors' cases: a neutral panel and the advanced monitor's gold, drawn from the
#: named palette below, never from the jar's CCPL pixels.
MONITOR: Case = ("monitor_light", "monitor", "monitor_dark")


def monitor_front_texture(case: Case) -> bytes:
    """A screen panel: 1 px of case, 2 px of bezel, 10x11 of lit screen with scanlines."""
    pixels = []
    for y in range(16):
        for x in range(16):
            inside = 3 <= x <= 12 and 2 <= y <= 13
            bezel = 2 <= x <= 13 and 1 <= y <= 14
            if inside:
                pixels.append(
                    rgba("screen_glow") if y in (5, 9) else rgba("screen_on")
                )
            elif bezel:
                pixels.append(rgba("bezel"))
            else:
                pixels.append(case_pixel(x, y, case))
    return png(16, 16, pixels)


def monitor_side_texture(case: Case) -> bytes:
    """The monitor's case: a plain backed panel with one seam, unlike the computer's vented side."""
    pixels = []
    for y in range(16):
        for x in range(16):
            pixels.append(rgba("case_dark") if y in (4, 11) else case_pixel(x, y, case))
    return png(16, 16, pixels)


#: The disk drive's case: a slate blue none of the other families use.
DRIVE: Case = ("drive_light", "drive", "drive_dark")


def drive_front_texture() -> bytes:
    """A drive face: the case with a horizontal disk slot (no screen, unlike a computer)."""
    pixels = []
    for y in range(16):
        for x in range(16):
            slot = 3 <= x <= 12 and 6 <= y <= 10
            if slot:
                pixels.append(rgba("bezel") if y in (6, 10) else rgba("screen_off"))
            else:
                pixels.append(case_pixel(x, y, DRIVE))
    return png(16, 16, pixels)


def drive_side_texture() -> bytes:
    """The drive's side: its case with a single vent row, not the computer's four vents."""
    pixels = []
    for y in range(16):
        for x in range(16):
            pixels.append(rgba("drive_dark") if 5 <= x <= 10 and y == 8 else case_pixel(x, y, DRIVE))
    return png(16, 16, pixels)


def disk_frame_texture() -> bytes:
    """The floppy's frame: an opaque dark square with a light rim and a shutter band."""
    pixels = []
    for y in range(16):
        for x in range(16):
            if x == 0 or y == 0 or x == 15 or y == 15:
                pixels.append(rgba("drive_light"))
            elif 2 <= y <= 5 and 2 <= x <= 13:
                pixels.append(rgba("case_dark"))
            else:
                pixels.append(rgba("bezel"))
    return png(16, 16, pixels)


def disk_colour_texture() -> bytes:
    """The floppy's label: a transparent overlay with one coloured band (the disk's colour)."""
    pixels = []
    for y in range(16):
        for x in range(16):
            if 7 <= y <= 12 and 2 <= x <= 13:
                pixels.append(rgba("screen_glow"))
            else:
                pixels.append((0, 0, 0, 0))
    return png(16, 16, pixels)


#: The speaker's case: a warm terracotta none of the other families use.
SPEAKER: Case = ("speaker_light", "speaker", "speaker_dark")


def speaker_front_texture() -> bytes:
    """A speaker face: concentric bezel rings around a perforated grille (no screen)."""
    pixels = []
    for y in range(16):
        for x in range(16):
            ring = (x in (2, 13) and 2 <= y <= 13) or (y in (2, 13) and 2 <= x <= 13)
            inner = 4 <= x <= 11 and 4 <= y <= 11
            hole = inner and (x % 2 == 0 or y % 2 == 0)
            if ring:
                pixels.append(rgba("bezel"))
            elif hole:
                pixels.append(rgba("screen_off"))
            elif inner:
                pixels.append(rgba("speaker_dark"))
            else:
                pixels.append(case_pixel(x, y, SPEAKER))
    return png(16, 16, pixels)


def speaker_side_texture() -> bytes:
    """The speaker's side: its case with two vent rows, unlike the computer's four vents."""
    pixels = []
    for y in range(16):
        for x in range(16):
            pixels.append(
                rgba("speaker_dark")
                if 5 <= x <= 10 and y in (6, 9)
                else case_pixel(x, y, SPEAKER)
            )
    return png(16, 16, pixels)


def speaker_top_texture() -> bytes:
    """The speaker's top: its case with a small grille patch, not the computer's drive bay."""
    pixels = []
    for y in range(16):
        for x in range(16):
            if 4 <= x <= 11 and 4 <= y <= 11 and (x % 2 == 0 or y % 2 == 0):
                pixels.append(rgba("speaker_dark"))
            else:
                pixels.append(case_pixel(x, y, SPEAKER))
    return png(16, 16, pixels)


#: The printer's case: a pale green none of the other families use.
PRINTER: Case = ("printer_light", "printer", "printer_dark")


def printer_front_texture(top: bool, bottom: bool) -> bytes:
    """A printer face: a print window and a paper band in each fitted tray.

    `top`/`bottom` are the artefact's two block-state booleans; a filled tray shows a
    paper-coloured band drawn from this palette, so the four blockstate models read differently
    without a single upstream pixel.
    """
    pixels = []
    for y in range(16):
        for x in range(16):
            window = 4 <= x <= 11 and 6 <= y <= 9
            top_band = top and 2 <= x <= 13 and 3 <= y <= 4
            bottom_band = bottom and 2 <= x <= 13 and 11 <= y <= 12
            if window:
                pixels.append(rgba("bezel") if y in (6, 9) else rgba("screen_off"))
            elif top_band or bottom_band:
                pixels.append(rgba("printer_paper"))
            elif 2 <= x <= 13 and (y == 5 or y == 10):
                pixels.append(rgba("printer_dark"))
            else:
                pixels.append(case_pixel(x, y, PRINTER))
    return png(16, 16, pixels)


def printer_side_texture() -> bytes:
    """The printer's side: its case with one vent row, unlike the speaker's two."""
    pixels = []
    for y in range(16):
        for x in range(16):
            pixels.append(
                rgba("printer_dark") if 5 <= x <= 10 and y == 8 else case_pixel(x, y, PRINTER)
            )
    return png(16, 16, pixels)


def printer_top_texture() -> bytes:
    """The printer's top: a sheet slot where the upper tray feeds, not a drive bay."""
    pixels = []
    for y in range(16):
        for x in range(16):
            if 4 <= x <= 11 and 3 <= y <= 6:
                pixels.append(rgba("printer_paper") if y in (4, 5) else rgba("bezel"))
            else:
                pixels.append(case_pixel(x, y, PRINTER))
    return png(16, 16, pixels)


#: The redstone relay's case: a copper red none of the other families use.
RELAY: Case = ("relay_light", "relay", "relay_dark")


def relay_front_texture() -> bytes:
    """A relay face: two cable ports and a centre link lamp, from this palette alone."""
    pixels = []
    for y in range(16):
        for x in range(16):
            port = (2 <= x <= 5 or 10 <= x <= 13) and 5 <= y <= 10
            lamp = 6 <= x <= 9 and 6 <= y <= 9
            if port:
                pixels.append(rgba("bezel") if y in (5, 10) else rgba("screen_off"))
            elif lamp:
                pixels.append(rgba("screen_glow") if (x + y) % 3 == 0 else rgba("screen_on"))
            else:
                pixels.append(case_pixel(x, y, RELAY))
    return png(16, 16, pixels)


def relay_side_texture() -> bytes:
    """The relay's side: its case with a single conduit seam, like the drive's one vent row."""
    pixels = []
    for y in range(16):
        for x in range(16):
            pixels.append(rgba("relay_dark") if y == 8 and 2 <= x <= 13 else case_pixel(x, y, RELAY))
    return png(16, 16, pixels)


def relay_top_texture() -> bytes:
    """The relay's top: its case with a small junction patch, not the computer's drive bay."""
    pixels = []
    for y in range(16):
        for x in range(16):
            if 5 <= x <= 10 and 5 <= y <= 10:
                pixels.append(rgba("bezel") if x in (5, 10) or y in (5, 10) else rgba("relay_dark"))
            else:
                pixels.append(case_pixel(x, y, RELAY))
    return png(16, 16, pixels)


#: The modems' cases: a teal normal, a purple ender and a steel wired case, plus the cable's
#: grey. None of these pixels come from the jar's CCPL art (slice 10).
MODEM: Case = ("modem_light", "modem", "modem_dark")
ENDER: Case = ("ender_light", "ender", "ender_dark")
WIRED: Case = ("wired_light", "wired", "wired_dark")
CABLE: Case = ("cable_light", "cable", "cable_dark")


def modem_front_texture(case: Case, lit: bool) -> bytes:
    """A modem face: a jack band and one status lamp (lit is the jar's `on` property)."""
    pixels = []
    for y in range(16):
        for x in range(16):
            jack = 3 <= x <= 12 and 9 <= y <= 12
            lamp = x in (7, 8) and y in (4, 5)
            if jack:
                pixels.append(rgba("bezel") if y in (9, 12) else rgba("screen_off"))
            elif lamp:
                pixels.append(rgba("screen_glow") if lit else rgba("modem_dark"))
            else:
                pixels.append(case_pixel(x, y, case))
    return png(16, 16, pixels)


def modem_side_texture(case: Case) -> bytes:
    """A modem's side: its case with one seam, like the relay's conduit."""
    pixels = []
    for y in range(16):
        for x in range(16):
            pixels.append(rgba(case[2]) if y == 8 else case_pixel(x, y, case))
    return png(16, 16, pixels)


def modem_top_texture(case: Case) -> bytes:
    """A modem's top: a short antenna stub, not a computer's drive bay."""
    pixels = []
    for y in range(16):
        for x in range(16):
            antenna = x in (7, 8) and 3 <= y <= 9
            pixels.append(rgba("bezel") if antenna else case_pixel(x, y, case))
    return png(16, 16, pixels)


def wired_full_front_texture(modem_on: bool, peripheral_on: bool) -> bytes:
    """A wired modem's face: two ports and a lamp for each of the jar's two booleans."""
    pixels = []
    for y in range(16):
        for x in range(16):
            left_port = 2 <= x <= 5 and 6 <= y <= 9
            right_port = 10 <= x <= 13 and 6 <= y <= 9
            left_lamp = x == 3 and y == 12
            right_lamp = x == 12 and y == 12
            if left_port or right_port:
                pixels.append(rgba("bezel") if y in (6, 9) else rgba("screen_off"))
            elif left_lamp:
                pixels.append(rgba("screen_glow") if modem_on else rgba("wired_dark"))
            elif right_lamp:
                pixels.append(rgba("screen_glow") if peripheral_on else rgba("wired_dark"))
            else:
                pixels.append(case_pixel(x, y, WIRED))
    return png(16, 16, pixels)


def cable_texture() -> bytes:
    """A networking cable's core: a plus of conduit arms on this palette alone."""
    pixels = []
    for y in range(16):
        for x in range(16):
            arm = (6 <= x <= 9) or (6 <= y <= 9)
            pixels.append(rgba("cable") if arm else rgba("cable_dark"))
    return png(16, 16, pixels)


def wired_modem_item_texture() -> bytes:
    """The wired-modem item: a small jack case with one lamp, from the wired palette."""
    pixels = []
    for y in range(16):
        for x in range(16):
            jack = 4 <= x <= 11 and 4 <= y <= 8
            lamp = x in (7, 8) and y in (11, 12)
            if jack:
                pixels.append(rgba("bezel") if y in (4, 8) else rgba("screen_off"))
            elif lamp:
                pixels.append(rgba("screen_glow"))
            else:
                pixels.append(case_pixel(x, y, WIRED))
    return png(16, 16, pixels)


TEXTURES_TO_WRITE = {
    "computer_normal_front.png": front_texture(lit=False),
    "computer_on.png": front_texture(lit=True),
    "computer_normal_side.png": side_texture(),
    "computer_normal_top.png": top_texture(),
    "computer_advanced_front.png": front_texture(lit=False, case=ADVANCED),
    "computer_advanced_side.png": side_texture(case=ADVANCED),
    "computer_advanced_top.png": top_texture(case=ADVANCED),
    "computer_command_front.png": front_texture(lit=False, case=COMMAND),
    "computer_command_side.png": side_texture(case=COMMAND),
    "computer_command_top.png": top_texture(case=COMMAND),
    # The peripheral probe (slice 3): a case with vents, in its own colour.
    "peripheral_harness.png": side_texture(case=BENCH),
    # The two monitors (slice 4): each a front panel and a plain case, from this palette alone.
    "monitor_normal.png": monitor_front_texture(MONITOR),
    "monitor_normal_side.png": monitor_side_texture(MONITOR),
    "monitor_advanced.png": monitor_front_texture(ADVANCED),
    "monitor_advanced_side.png": monitor_side_texture(ADVANCED),
    # The disk drive (slice 5): a slot-faced case, from this palette alone.
    "disk_drive_front.png": drive_front_texture(),
    "disk_drive_side.png": drive_side_texture(),
    "disk_drive_top.png": top_texture(case=DRIVE),
    # The speaker (slice 6): a grille-faced case, from this palette alone.
    "speaker_front.png": speaker_front_texture(),
    "speaker_side.png": speaker_side_texture(),
    "speaker_top.png": speaker_top_texture(),
    # The printer (slice 8): four tray faces, a side and a top, from this palette alone.
    "printer_front_empty.png": printer_front_texture(top=False, bottom=False),
    "printer_front_top_tray.png": printer_front_texture(top=True, bottom=False),
    "printer_front_bottom_tray.png": printer_front_texture(top=False, bottom=True),
    "printer_front_both_trays.png": printer_front_texture(top=True, bottom=True),
    "printer_side.png": printer_side_texture(),
    "printer_top.png": printer_top_texture(),
    # The redstone relay (slice 9): two cable ports and a link lamp, from this palette alone.
    "redstone_relay_front.png": relay_front_texture(),
    "redstone_relay_side.png": relay_side_texture(),
    "redstone_relay_top.png": relay_top_texture(),
    # The modems (slice 10): two wireless cases, two booleans on the wired modem and one cable
    # core, every pixel from the palette above (not one upstream byte).
    "wireless_modem_normal_front.png": modem_front_texture(MODEM, lit=False),
    "wireless_modem_normal_front_on.png": modem_front_texture(MODEM, lit=True),
    "wireless_modem_normal_side.png": modem_side_texture(MODEM),
    "wireless_modem_normal_top.png": modem_top_texture(MODEM),
    "wireless_modem_advanced_front.png": modem_front_texture(ENDER, lit=False),
    "wireless_modem_advanced_front_on.png": modem_front_texture(ENDER, lit=True),
    "wireless_modem_advanced_side.png": modem_side_texture(ENDER),
    "wireless_modem_advanced_top.png": modem_top_texture(ENDER),
    "wired_modem_full_off.png": wired_full_front_texture(modem_on=False, peripheral_on=False),
    "wired_modem_full_on.png": wired_full_front_texture(modem_on=True, peripheral_on=False),
    "wired_modem_full_off_peripheral.png": wired_full_front_texture(
        modem_on=False, peripheral_on=True
    ),
    "wired_modem_full_on_peripheral.png": wired_full_front_texture(
        modem_on=True, peripheral_on=True
    ),
    "wired_modem_full_side.png": modem_side_texture(WIRED),
    "wired_modem_full_top.png": modem_top_texture(WIRED),
    "cable.png": cable_texture(),
}

#: The floppy disk's two layers (slice 5), under `textures/item/`, not `textures/block/`.
ITEM_TEXTURES_TO_WRITE = {
    "disk_frame.png": disk_frame_texture(),
    "disk_colour.png": disk_colour_texture(),
    # The wired-modem item (slice 10), the centre of the relay's revisited recipe.
    "wired_modem.png": wired_modem_item_texture(),
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="compare instead of writing")
    args = parser.parse_args()
    failed = False
    for directory, textures in (
        (TEXTURES, TEXTURES_TO_WRITE),
        (ITEM_TEXTURES, ITEM_TEXTURES_TO_WRITE),
    ):
        directory.mkdir(parents=True, exist_ok=True)
        for name, data in textures.items():
            path = directory / name
            if args.check:
                current = path.read_bytes() if path.exists() else b""
                if current != data:
                    print(f"{path}: differs from the palette's output", file=sys.stderr)
                    failed = True
            else:
                path.write_bytes(data)
    total = len(TEXTURES_TO_WRITE) + len(ITEM_TEXTURES_TO_WRITE)
    if args.check:
        print(
            f"{total} textures: "
            + ("byte-identical to the palette's output" if not failed else "STALE"),
            file=sys.stderr,
        )
        return 1 if failed else 0
    print(f"wrote {total} textures (block + item) under {ROOT}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
