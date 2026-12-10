# CC: Tweaked — jar inventory and behaviour findings

Ported from **CC: Tweaked 1.21.1-forge-1.121.0**
(`cc-tweaked/CC-Tweaked` — the source map row gives
`https://github.com/cc-tweaked/CC-Tweaked/`, licence **CCPL-1.0**), Minecraft
Java 1.21.1 NeoForge. Jar as evidence:
`ports/_shared/licence-cache/cc-tweaked-1.21.1-forge-1.121.0.jar`
(SHA-256 `bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`,
3,209,662 B).

This file is the **measured** inventory, not the pack's description. Two of the
brief's numbers disagree with the artefact and the artefact wins (see
"Corrections to the brief").

## 1. Inventory (`unzip -l`)

| Area | Measured |
|---|---|
| Entries | **2,334** (6,909,369 B uncompressed) |
| Java classes | 1,393 under `dan200/computercraft/` |
| `assets/computercraft/` | 398 files |
| `data/computercraft/` | 477 files: 250 under `lua/`, 88 recipe, 86 advancement, 21 tags, 19 loot_table, 12 `data/computercraft/computercraft/` |
| Blockstates | **16** under `assets/computercraft/blockstates/` (one empty directory entry makes `unzip -l` print 17 lines) |
| Bundled Lua | **105** real `.lua` files: `data/computercraft/lua/bios.lua` + 104 under `lua/rom/` (20 `rom/apis`, 23 `rom/modules`, 60 `rom/programs`, `rom/startup.lua`) |
| Other assets | `assets/minecraft/` 10 overrides, `data/minecraft/` 18 overrides, `resourcepacks/turtle_storage/`, `banner.png`, `pack.png` |

The 16 blockstates are: `computer_normal`, `computer_advanced`, `computer_command`,
`disk_drive`, `lectern`, `monitor_normal`, `monitor_advanced`, `printer`,
`redstone_relay`, `speaker`, `turtle_normal`, `turtle_advanced`, `cable`,
`wired_modem_full`, `wireless_modem_normal`, `wireless_modem_advanced`.

### Corrections to the brief (the artefact wins)

- The brief says "**250 bundled Lua files**"; measured: **105** `.lua` files.
  250 is the file count of `data/computercraft/lua/` *including* the non-Lua
  assets stored there (`fun/advanced/levels/*.dat` level files and the
  `rom/apis/colors` data). Recorded so the gap list is honest about what the
  ROM really is.
- The brief says "**17 blockstates**"; measured **16** (the 17th line is the
  directory's own entry).
- The brief's Step 0 item 5 names the source-map row for `tiab` and
  `ports/_shared/licence-cache/tiab-neoforge-6.5.4.jar`. That is a copy-paste
  error from another brief: this job is `computercraft`, its row and its jar are
  `cc-tweaked-1.21.1-forge-1.121.0.jar` (both read), and the `tiab` files were
  not touched.
- The brief says the jar carries `LICENSES/LicenseRef-CCPL.txt`; the jar
  carries **no** licence file at all. Its `META-INF/neoforge.mods.toml` says
  `license="ComputerCraft Public License
  (https://raw.githubusercontent.com/dan200/ComputerCraft/master/LICENSE)"`,
  its build files are `SPDX-License-Identifier: MPL-2.0` and every bundled Lua
  file is `SPDX-License-Identifier: LicenseRef-CCPL`. The CCPL text in this port
  (`LICENSE`) was fetched from that URL the manifest names (98 lines,
  SHA-256 `f72a6699caccf1c4dc6098b50e647dba5c9d2b9f7e8fd237fd7d79e03be2935f`).

## 2. What a computer actually is (from the mod's own shipped data)

Read: `data/computercraft/lua/bios.lua`, `.../rom/startup.lua`,
`.../rom/apis/term.lua`, `.../rom/apis/fs.lua`, `.../rom/apis/os.lua` (via
`bios.lua`'s definitions), `assets/computercraft/blockstates/computer_normal.json`,
`assets/computercraft/models/block/computer_normal_{on,off,blinking}.json`,
`data/computercraft/recipe/computer_normal.json`,
`data/computercraft/loot_table/blocks/computer_normal.json`,
`assets/computercraft/lang/en_us.json`.

- **The ROM is data, shipped in the jar.** `bios.lua` opens
  `rom/modules/main/cc/expect.lua`, `loadstring`s it and starts the shell. The
  ROM is a Lua **5.2** program: `bit32` is present and aliased into a legacy
  `bit` table (`bios.lua:25-34`), `loadstring` exists, coroutines are the basis
  of every API (`os.pullEventRaw` is `coroutine.yield`), and
  `os.version()` returns `"CraftOS 1.9"` (`bios.lua:38-40`). So a faithful
  computer needs a **Lua 5.2 VM plus coroutines**, not a small expression
  evaluator; this slice records that as the central gap.
- **A computer is a block entity with a terminal.** The block state is
  `facing` × `state` (`off`/`on`/`blinking`) — 12 states — and the model is
  `minecraft:block/orientable` with `front`/`side`/`top` textures; the `on`
  model adds an emissive `cursor` overlay (`computer_on.json`,
  `computercraft:emissive_texture`). The terminal itself is **not** a model:
  upstream draws it as text into the block entity renderer.
- **Drops**: the loot table copies the block entity's components and is gated
  on `computercraft:block_named` / `computercraft:has_id` /
  `computercraft:player_creative` — three custom loot conditions 26.3 does not
  have, so the port drops the block itself (recorded gap: a named/ID'd
  computer keeps its label upstream).
- **Recipe**: shaped `###`/`#R#`/`#G#` with `#` stone, `R` the
  `c:dusts/redstone` tag and `G` the `c:glass_panes` tag. 26.3 ships no `c:`
  tags (campaign finding, `dyenamics`/`farmersdelight`), so the port writes the
  same shape with `minecraft:redstone` and `minecraft:glass_pane`.
- **Language**: `block.computercraft.computer_normal` = "Computer".

## 3. Upstream source analysis

No clone was made. The behaviour this slice needs is in the mod's **shipped
data** (the ROM and the blockstate above), which the jar carries verbatim; the
Java side (a `ComputerBlockEntity` with a `Computer` holding a Lua machine, a
`ServerTerminal`, and packet/frame plumbing) is not something a clean-room
subset can copy anyway, and the campaign forbids reading it. The repo URL is
recorded above for the next slice (turtles/peripherals will need the Java
behaviour: `ServerComputer`, `TurtleAPI`, `WiredModemPeripheral`).

## 4. Measured platform constraint (the ladder's rung A)

`grep -ci lua ports/_shared/pins/horizon-1d63e0a/Cargo.lock` → **0** across
**565** locked packages. A pure-Rust Lua VM (`piccolo`) therefore cannot be
linked: see `notes.md` §"Decision ladder" for the two measurements
(`E_CRATE_DEPENDENCY` from the mixin planner, and the fact that the injected
module compiles inside `horizon-client`, whose manifest the port cannot edit).

## 5. The disk drive (slice 5, read 2026-11-24)

`unzip -p` on the same jar, no Java decompiled:
- `data/computercraft/lua/rom/help/drives.txt`: the drive answers `peripheral.getType() == "drive"`
  and lists eleven methods in order (`isDiskPresent`, `getDiskLabel`, `setDiskLabel`, `hasData`,
  `getMountPath`, `hasAudio`, `getAudioTitle`, `playAudio`, `stopAudio`, `ejectDisk`, `getDiskID`)
  plus `disk`/`disk_eject` events; `rom/help/disk.txt` mirrors them.
- `assets/computercraft/blockstates/disk_drive.json`: `facing` (4) × `state`
  (`empty`/`full`/`invalid`) = 12 variants. The `state` property is upstream's disk-present signal.
- `data/computercraft/recipe/disk_drive.json`: shaped `###/#R#/#R#`, stone + `c:dusts/redstone`;
  `recipe/disk.json` is a custom `computercraft:disk` serializer, and `disk_1`..`disk_16` are
  shapeless redstone + paper + dye → `computercraft:disk` with a dyed-colour component.
- `loot_table/blocks/disk_drive.json`: self-drop with `copy_name`; `tags/item/disks.json` names
  `computercraft:disk` and `computercraft:treasure_disk`.

The port uses the state property as the insertion signal (no GUI menu), one floppy item and the
first coloured recipe; the custom serializer, 16 colour variants, media/audio methods and events
are recorded gaps in `notes.md` §Slice 5.

## 6. Commands used

```sh
unzip -l  ports/_shared/licence-cache/cc-tweaked-1.21.1-forge-1.121.0.jar | tail -2
unzip -l  … | awk '{print $4}' | grep -c '\.lua$'                    # 105
unzip -l  … | awk '{print $4}' | grep '^assets/computercraft/blockstates/'   # 16 + dir
unzip -p  … data/computercraft/lua/bios.lua | head -40
unzip -p  … assets/computercraft/blockstates/computer_normal.json
unzip -p  … data/computercraft/recipe/computer_normal.json
unzip -p  … data/computercraft/loot_table/blocks/computer_normal.json
unzip -p  … META-INF/neoforge.mods.toml | head -40
sha256sum ports/_shared/licence-cache/cc-tweaked-1.21.1-forge-1.121.0.jar
```

## 7. The speaker (slice 6, read 2026-11-25)

`unzip -p` of the installed jar plus `javap` on its class (no Java decompiled into the port):

- `data/computercraft/lua/rom/help/speakers.txt`: *"When a Speaker is connected,
  `peripheral.getType()` will return `"speaker"`"*, with exactly two documented methods,
  `playSound( sResourceName, nVolume, nPitch )` and `playNote( sInstrumentName, nVolume, nPitch )`.
  A resource name is the id `/playsound` takes ("minecraft:entity.cow.ambient"); instruments are
  harp/bass/snare/hat/basedrum plus flute/bell/chime/guitar, and ticks are the note-block tuning
  count.
- `javap -p …/shared/peripheral/speaker/SpeakerPeripheral.class`: the public Lua methods are
  `getType`, `playNote`, `playSound`, `playAudio` and `stop`. `javap -c` of `playNote` shows both
  optional arguments default to `dconst_1` (volume **1.0**, pitch **1.0**) and `clampVolume` is
  `Math.clamp(v, 0.0, 3.0)`. The malformed-name errors are "bad argument #1 (sound name is too
  long)" and "bad argument #1 (malformed sound name)".
- `assets/computercraft/blockstates/speaker.json`: only `facing` (north/east/south/west) over
  `minecraft:block/orientable` with `speaker_front`/`_side`/`_top`; `models/item/speaker.json`
  parents the block model.
- `data/computercraft/recipe/speaker.json`: shaped `###/#N#/#R#` over stone, `minecraft:note_block`
  and `c:dusts/redstone` (26.3 → `minecraft:redstone`), result `computercraft:speaker` ×1.
- `loot_table/blocks/speaker.json`: self-drop with the `survives_explosion` condition.
- `sounds.json` carries only the fake DFPWM placeholder (`computercraft:empty`), confirming that
  real audio playback is an event/media surface, not a block-state fact.

### Correction (2026-11-25, 0.2.7)

Slice 6 carried the dispatch's `getVolume`/`setVolume`/`playSound` surface with artefact-derived
defaults. That breaks the campaign's artefact-wins rule: javap shows `SpeakerPeripheral` exposes
**only** `getType`, `playNote`, `playSound`, `playAudio`, `stop` — there is **no** `getVolume` or
`setVolume`, and volume (1.0, clamped 0–3 by `clampVolume`) is an internal default to the artefact's
sound methods, not an exposed Lua method. Slice 7 (0.2.7) therefore removes the invented surface:
the speaker answers only `getType` (`computercraft:speaker`, wrapped to `computercraft:sp|eaker`),
`getVolume` is the program's real unknown-method error, and `playNote`/`playSound`/`playAudio`/
`stop` plus the DFPWM events are recorded `blocked(lua-disk-media)` with the javap evidence above.
No replacement method was invented under another name. `notes.md` §"Slice 7" holds the red proof,
the fail-capable in-game assertion and the coverage table.

## 8. The printer (slice 8, read 2026-11-25)

`unzip -p` of the installed jar plus `javap -p` on its class (no Java decompiled into the port):

- `data/computercraft/lua/rom/help/printers.txt`: *"When a Printer is connected,
  `peripheral.getType()` will return `"printer"`"*, with exactly nine documented methods, in this
  order: `getInkLevel()`, `getPaperLevel()`, `newPage()`, `setPageTitle( title )`,
  `getPageSize()`, `setCursorPos( x, y )`, `getCursorPos()`, `write( text )`, `endPage()`.
- `dan200/computercraft/shared/peripheral/printer/PrinterPeripheral.class` (`javap -p`): the public
  Lua methods are exactly **`getType`, `write`, `getCursorPos`, `setCursorPos`, `getPageSize`,
  `newPage`, `endPage`, `setPageTitle`, `getInkLevel`, `getPaperLevel`**. The help file and the
  class agree. **`startPrint` and `getPaper` are not artefact methods** — neither the help file nor
  the class names them, so they must not be carried under any name.
- The methods that return arrays (`getCursorPos`, `getPageSize`) need Lua tables; the ink/paper
  methods need the inventory item and terminal/page layer. The Lua subset has no tables, multiple
  returns or an item/table surface, so ink/paper handling is recorded **`blocked(lua-item-surface)`**,
  exactly as the speaker's sound methods are `blocked(lua-disk-media)`. The port answers only
  `getType` (`computercraft:printer`, wrapped to `computercraft:pr|inter`).
- `assets/computercraft/blockstates/printer.json`: `facing` (north/east/south/west) × `top` ×
  `bottom` = 16 variants, with four tray models over `minecraft:block/orientable`
  (`printer_empty`, `printer_top_full`, `printer_bottom_full`, `printer_both_full`).
- `data/computercraft/recipe/printer.json`: shaped `###/#R#/#D#` over stone, `c:dusts/redstone`
  and `c:dyes` (26.3 has no `c:` tags → `minecraft:redstone` and `minecraft:black_dye`), result
  `computercraft:printer` ×1.
- `loot_table/blocks/printer.json`: self-drop with `survives_explosion` and `copy_name`; the
  `copy_name` condition is carried as the port's self-drop, as in every other block family.

### Commands used

```sh
JAR=ports/_shared/licence-cache/cc-tweaked-1.21.1-forge-1.121.0.jar
unzip -l "$JAR" | grep -i printer
unzip -p "$JAR" data/computercraft/lua/rom/help/printers.txt
unzip -p "$JAR" assets/computercraft/blockstates/printer.json
unzip -p "$JAR" data/computercraft/recipe/printer.json
unzip -p "$JAR" data/computercraft/loot_table/blocks/printer.json
javap -p <extracted>/PrinterPeripheral.class
```

## 9. The lectern gate (2026-11-25) — `blocked(no-lectern-peripheral-surface)`

The dispatch's `## Next slice` asserted that `computercraft:lectern` answers
`peripheral.getType` with `computercraft:lectern`. The artefact disagrees, and the
gate stopped the slice before any code (full evidence:
`../_shared/evidence/computercraft/lectern-peripheral-gate-2026-11-25.md`):

- **No `LecternPeripheral.class` anywhere in the jar** (0 hits for that name), and
  **no lectern help file** (`rom/help/` lists drives/modems/monitors/printers only).
- `javap -p CustomLecternBlockEntity.class`: the class is
  `extends BlockEntity`, **does not implement `IPeripheral`**, and has **no
  `getType()`** or Lua method list. Its `ComponentAccess<IPeripheral>` is created
  with `PlatformHelper.createPeripheralAccess` and, in the tick path, delegates to
  `PocketComputerItem.getOrCreateBrain(...).computer().setPeripheral(...)` — i.e.
  the peripheral belongs to a **pocket computer placed on the lectern**, not to the
  lectern. The `lectern` string literal in `PocketHolder$LecternHolder` is the
  *side name*, and `LECTERN`/`pocket_computer_lectern` in `ModRegistry`/`ClientRegistry`
  are block/menu ids; no class constant is a `lectern` peripheral type.
- Therefore `peripheral.getType('right')` on a lectern could only ever answer the
  **pocket computer's** type, which needs the pocket-computer item and the Lua
  item/table surface (`blocked(lua-item-surface)` / the VM gap). Printing
  `computercraft:le|ctern` would require inventing a family the artefact does not
  have. No version was made; 0.2.8 stays delivered. Next artefact-gated candidate:
  the redstone relay (`RedstoneRelayPeripheral.class` exists), then modems
  (`ModemPeripheral` + `rom/help/modems.txt`, getType `"modem"`).

## 10. The redstone relay (slice 9, gate read 2026-11-25)

`unzip -p` of the installed jar plus `javap` on its classes (no Java decompiled into the port).
Full gate evidence: `../_shared/evidence/computercraft/redstone-relay-gate-2026-11-25.md`.

- **There is a real peripheral class.** `dan200/computercraft/shared/peripheral/redstone/
  RedstoneRelayPeripheral.class` is `final`, `extends RedstoneMethods`, `implements IPeripheral`.
  It declares no Lua methods of its own: `getType`, `equals`, `attach`, `detach`, `queueRedstoneEvent`.
- **`getType()`'s own constant** (`javap -c -p`): `ldc #18 // String redstone_relay` then `areturn`.
  The artefact type is therefore **`redstone_relay`**, which the port namespaces as
  `computercraft:redstone_relay` and the 16-column terminal wraps to `computercraft:re|dstone_relay`.
  This passes the gate: unlike the lectern (§9) the artefact really answers a peripheral type.
- **No relay help file exists.** `rom/help/` has `redstone.txt`, `redstoneapi.txt`, `rs.txt` and
  `bundled.txt`, but no relay topic; the three redstone help files document the *global* `redstone`
  API, not the peripheral's method list. The method list comes from the superclass.
- **Artefact method list** (`javap -p RedstoneMethods.class`, plus `@LuaFunction` values from
  `javap -v`): `setOutput`, `getOutput`, `getInput`, `setAnalogOutput`/`setAnalogueOutput`,
  `getAnalogOutput`/`getAnalogueOutput`, `getAnalogInput`/`getAnalogueInput`, `setBundledOutput`,
  `getBundledOutput`, `getBundledInput`, `testBundledInput` — **thirteen Lua names**, ten Java
  methods. `getSides` is a global API function, not an inherited peripheral method.
- **Every method takes a `ComputerSide`** (the computer's `front`/`back`/`left`/`right`/`top`/
  `bottom`). `RedstoneMethods` reads and writes through a `RedstoneAccess` bound to that side when
  the peripheral is attached to a particular computer; this port's capability handler is built per
  lookup but is handed neither the asking computer's facing nor a side, so no method can be
  answered honestly. All thirteen are recorded **`blocked(no-computer-side-redstone-access)`** —
  the artefact-wins rule of the 0.2.7 speaker correction and the 0.2.8 `startPrint`/`getPaper`
  gate. No replacement name was invented.
- `assets/computercraft/blockstates/redstone_relay.json`: only `facing` (4 variants) over
  `minecraft:block/orientable`; four generated textures follow that shape.
- `data/computercraft/recipe/redstone_relay.json`: shaped `SRS/RCR/SRS` over stone,
  `c:dusts/redstone` and **`computercraft:wired_modem`**. The modem family is a later slice and
  the port does not carry that item, so the recipe is **not carried** (parity rule: drop it and say
  why) rather than being rewritten with an invented substitute. 26.3 has no `c:` tags either.
- `data/computercraft/loot_table/blocks/redstone_relay.json`: self-drop with
  `survives_explosion`, carried in the 26.3 dialect as in every other block family.


## 11. The modem family (slice 10, gate read 2026-11-25)

`unzip -p` of the installed jar plus `javap` on its classes (no Java decompiled into the port).
Full gate evidence is in this section; the artefact-wins rule of 0.2.7 (speaker) and 0.2.8
(`startPrint`/`getPaper`) is binding.

- **The type is real.** `javap -p -c dan200/computercraft/shared/peripheral/modem/ModemPeripheral.class`
  shows `getType()` returning the literal `modem` (`ldc #100 // String modem`, `areturn`). Neither
  `WiredModemPeripheral` nor `WirelessModemPeripheral` declares `getType()`, so all four modem
  blocks answer one type. The port namespaces it `computercraft:modem` and the 16-column terminal
  wraps it to `computercraft:mo|dem`.
- **Artefact method list.** `rom/help/modems.txt` documents exactly six methods, in this order:
  `open( channel )`, `isOpen( channel )`, `close( channel )`, `closeAll()`, `transmit( channel,
  replyChannel, message )`, `isWireless()`. `javap -p ModemPeripheral.class` agrees, and `javap -v`
  shows every `@LuaFunction` is bare (no alias string). The help file also documents the
  `modem_message` event (name, channel, replyChannel, message, distance). `getType` is the
  wrapper's built-in, not one of the six.
- **Honest surface.** `isWireless()` reads `getNetwork().isWireless()` (javap `-c`): true for
  `WirelessModemPeripheral`, false for the wired network. That is a fact of which block the
  computer sees, so the port answers it. The five remaining methods need a `PacketNetwork`,
  per-computer open-channel state (`ModemState`) and the `modem_message` event queue; the Lua
  subset has no events, tables or coroutines, so they are `blocked(no-modem-network-events)`,
  named and refused with a Lua error. No replacement method was invented.
- **The dispatch's ids are wrong; the artefact wins.** There are no `modem_normal`,
  `modem_advanced` or `wireless_modem` ids in the jar. The four blockstates are `cable.json`
  (multipart), `wired_modem_full.json` (`modem` × `peripheral`), `wireless_modem_normal.json` and
  `wireless_modem_advanced.json` (both `facing`(6) × `on`(2)); `computercraft:wired_modem` is an
  **item** (`CableBlockItem$WiredModem`), not a block.
- **Cable attachment.** `javap -p CableBlockEntity.class` shows `getPeripheral(Direction)` and a
  `WiredModemPeripheral modem` field; `CableModemVariant` (`javap -c -p`) has 25 serialized values
  (`none` plus six directions × on/off × peripheral/not). A cable answers only with a modem
  attached (`modem != none`), which the port's capability provider reads from the block state.
- **Recipes.** `cable.json` = ` # /#R#/ # ` over stone + `c:dusts/redstone`, result ×6;
  `wired_modem.json` = `###/#R#/###`, result ×1; `wireless_modem_normal.json` =
  `###/#E#/###` over stone + `c:ender_pearls`; `wireless_modem_advanced.json` = the same shape over
  `c:ingots/gold` + `minecraft:ender_eye`; `wired_modem_full_from.json` and `_to.json` are shapeless
  one-item conversions. `redstone_relay.json` is `SRS/RCR/SRS` with `computercraft:wired_modem` in
  the centre — the recipe 0.2.9 dropped, now carried and crafted in game. 26.3 has no `c:` tags
  (redstone/ender-pearl/gold become concrete ids). The four loot tables self-drop.
- **Format defect caught while proving the leg.** The two shapeless conversions were first written
  with `"ingredients": [{"item": "computercraft:wired_modem"}]` (the jar/NeoForge dialect). 26.3's
  own `crafting_shapeless` recipes use **plain id strings** (0 of the prepared 26.3 vanilla recipes
  use object ingredients; the port's working `disk.json` already uses strings), so the game
  refused to load them and the first e2e leg stopped with "the table made nothing". Rewriting both
  with plain strings made the conversions and the revisited relay recipe craft in game. This is a
  target-format correction in the port, not an upstream defect in the artefact.
