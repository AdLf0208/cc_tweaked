# CC: Tweaked — port notes

Ported from **CC: Tweaked 1.21.1-forge-1.121.0** (`cc-tweaked/CC-Tweaked`),
Minecraft Java 1.21.1 NeoForge, **content / `deep`**, core, priority P0.

**Format: the flat SDK package (mod API `0.2`), version `0.2.12` (the event queue).** The retired
`.hnmod` bundle (0.1.0, submitted as **PR #788**) was closed in the format purge
(Horizon retired `.hnmod`, #17992). The code mod is now one `computercraft.hmod`
carrying `horizon-mod.toml` + `Cargo.toml` + `src/` + `assets/` + `data/`,
compiled by the launcher against **Horizon nightly
`0a875da91dbb0fdcb7ba8c42c11341aa229af51a`** (2026-11-20) and **mixins
`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`**. `runtime.rs` was the old file
byte for byte through 0.2.2; 0.2.3 adds calls-as-expressions and the three
peripheral builtins to it (`sha256 42f0952a…3e21`). Version history: `0.2.0` the migration, `0.2.1` the review fixes,
`0.2.2` slice 2 — the computer block family, `0.2.3` slice 3 — the peripheral
surface, `0.2.4` slice 4 — the two monitor blocks that answer it, `0.2.5` slice 5 —
the disk drive and the floppy disk, `0.2.6` slice 6 — the speaker, and **`0.2.7`
slice 7 — the speaker correction** (§"Slice 7" below): the invented
`getVolume`/`setVolume`/`playSound` surface is removed, leaving only the artefact's
`getType` answer; `playNote`/`playSound`/`playAudio`/`stop` and the DFPWM events are
`blocked(lua-disk-media)`. `runtime.rs` is unchanged in this slice (sha `42f0952a…3e21`).
`0.2.8` is **slice 8 — the printer**: the jar's `computercraft:printer` answers the same key with
only the artefact's type; the help file and `PrinterPeripheral.class` agree on nine ink/paper/page
methods (all `blocked(lua-item-surface)`) and `startPrint`/`getPaper` are not artefact methods at
all. `runtime.rs` is still `42f0952a…3e21`. `0.2.9` is **slice 9 — the redstone relay**: the
artefact's `getType()` literal is `redstone_relay` and is answered only as the type
(`computercraft:re|dstone_relay` on the 16-column terminal); its thirteen inherited redstone
method names are `blocked(no-computer-side-redstone-access)` and its recipe needs the unported
`computercraft:wired_modem`, so neither is carried. `runtime.rs` is still `42f0952a…3e21`.
`0.2.10` is **slice 10 — the modem family** (§"Slice 10" below): the four artefact modem blocks
answer javap's `modem` type and the honest `isWireless` flag; the five channel/network methods are
`blocked(no-modem-network-events)`. Carrying the `wired_modem` item lets the relay's jar recipe ship,
so the 0.2.9 "not carried" row is closed. `runtime.rs` is still `42f0952a…3e21`.
`0.2.11` is **slice 11 — the modem network** (§"Slice 11" below): re-cut at the campaign pin
`11cd443`, and the modem family stops being `blocked(no-modem-network-events)` — `open`, `isOpen`,
`close`, `closeAll` answer from the computer's channel set (mirrored onto its modem), a transmission
travels the pin's typed clientbound payload (`PayloadRegistrar`, `ToClient::send`) and routes by the
artefact's channel/range rule, and a receiver shows the `modem_message` line in game. What remains
blocked is named there. `runtime.rs` is still `42f0952a…3e21`.
`0.2.12` is **slice 12 — the event queue** (§"Slice 12" below): a running program calls
`os.pullEvent('modem_message')`, suspends, and is resumed on a later tick by deterministic
replay when the router has queued the event, so `print(c, m)` shows the channel and the
message. `rednet` stays queued behind it. `runtime.rs` changes in this slice
(sha256 `26640d5d…2822`); the rest of the notes' history is unchanged.

## Licence — CCPL-1.0, rank 1 (copyleft-style), publishable under the same licence

Read in full from the URL the jar's manifest names
(`https://raw.githubusercontent.com/dan200/ComputerCraft/master/LICENSE`,
98 lines, SHA-256 `f72a6699…2935f`), stored verbatim as `LICENSE`; see
`LICENSE-NOTICE.md` for where every notice was read. Both files travel **inside**
the package. Redistribution is allowed provided **(a)** the complete source is
obtainable at no cost and **(b)** every distribution stays under the CCPL. This
port therefore ships its complete source beside the package (`src/` is in the
`.hmod`) and is **not** relicensed; publishing still needs the campaign
maintainer's approval (`ARCHITECTURE.md` §8), and the upstream submission carries
the reviewer note that `MOD-POLICY.md` lists only permissive licences for new
projects. The 2026-11-25 dispatch message called this mod MIT; `ports/ledger.csv`,
the source map and the jar's own licence all say **CCPL-1.0**, which is the
authority per the brief, so nothing was relicensed and the discrepancy is reported.

## Class + tier and the approach

`content` / **`deep`** (`horizon/docs/modpacks.md`): the mod has block entities,
a runtime and peripherals, so the slice must prove **a program runs and its
output is observable**, not that a block exists. Approach: **carry-over** for
the block's assets/data (four upstream textures, the blockstate shape, the
recipe shape) and an **agent port** for behaviour (the runtime and the terminal).

## Decision ladder — landed on rung (B), no Lua dependency

The brief's ladder, worked in order, with the measurements:

| Rung | Outcome | Evidence |
|---|---|---|
| **(A) real Lua** (`piccolo`, pure-Rust VM) | **refused by the retired planner** | `retired-hnmod/…` in `../_shared/evidence/computercraft/`: `E_CRATE_DEPENDENCY: computercraft needs piccolo ^0.3, which isn't in Horizon's Cargo.lock` (exit 1); the old pin's lock had **0** Lua packages in **565**, for the injected module. The VM itself built in a scratch crate (`ladder-a-piccolo-standalone.log`) |
| | **re-openable at the SDK** | the SDK's own `Cargo.toml` comment says *"Any other registry dependency must be pinned with `horizon-launcher native-lock .` before building"* — a launcher tool that did not exist at the old pin. So a real Lua VM is no longer blocked by the lock, only by a dependency decision + a slice; that is a **later slice**, not this migration (see Gaps) |
| **(B) documented Lua subset** | **implemented; unchanged by the migration, extended by slices 1–3** | `src/runtime.rs`: lexer, precedence-climbing parser and evaluator. Byte-identical to the `.hnmod` version at the migration (`sha256 7f9465ab…74d2be`); 0.2.1 added the `MAX_STRING_BYTES` budget (`e11eebb6…a017`); **0.2.3 added calls-as-expressions, the `World` trait and the three peripheral builtins (`42f0952a…3e21`, 43 tests)** |
| **(C) neither** | not reached | the readout below makes the output observable, so a computer that does something could be shipped |

## The slice boundary

One block, one program, one observable:

1. `computercraft:computer_normal` — `facing` (4) × `state` (`off`/`on`/`blinking`)
   = 12 states on the `minecraft:stone` template, upstream's model shape
   (`minecraft:block/orientable` with `computer_normal_front`/`_side`/`_top`;
   the running state uses upstream's lit `computer_on` face), self-drop loot,
   the upstream crafting shape rewritten to 26.3 ingredients, one creative tab.
2. A block entity (`computercraft:computer`, declared in code) keeping
   `Program`, `Buffer`, `Running`, `Powered` in its saved compound; it ticks,
   boots its program once, lights `state=on`, and sends the terminal to clients.
3. A **Lua 5.2 subset** in `runtime.rs`: `print`, numbers (int/float, `e`
   exponent), strings (single/double quotes, `\n \t \r \a \b \f \v \\ \" \'`),
   `..`, `+ - * / % ^`, `< <= > >= == ~=`, `and`/`or`/`not`, `#` (bytes),
   `local`, assignment (nearest scope, else global), `if`/`elseif`/`else`,
   `while`, numeric `for` with step, `do … end`, `return`, `--` and `--[[ ]]`
   comments, blocks and scopes, Lua's precedence table (`..` right-associative,
   `^` right-associative and above unary), `print` tab-separated.
4. The terminal is a 16×10 buffer (the block's screen); clients draw it with the
   font atlas.
5. Four commands, now **registered in the server's command tree** (they complete
   in chat and are permission-checked): `/computercraft load <pos> <program>`,
   `run <pos>` (and, from 0.2.3, `run <pos> <program>`), `screen <pos>`,
   `power <pos> on|off`.

## Migration to the SDK format

### File map

| `.hnmod` (retired) | `.hmod` 0.2 (now) |
|---|---|
| `computercraft.hnmod` (23,130 B) | `computercraft.hmod` (**40,694 B**, sha256 `830d815e…7d5d`, 24 entries) |
| `horizon-native.json` + `compatibility.json` | `[native]` in `horizon-mod.toml` (exact `game`/`horizon`/`mixins`); `compatibility.json` deleted |
| `mixins/computercraft/horizon-mixin.toml` (plan, 9 injections) | **gone**: hooks are methods of one `impl Hooks` / one `impl BlockEntityPart` |
| `mixins/computercraft/{block_entity,block_entity_ticks,…}.rs` (8 helpers) | **gone**: the same bodies are the Part's methods in `src/lib.rs` |
| `mixins/computercraft/support.rs` (13,668 B glue) | `src/lib.rs` (the Part + `Hooks` + the NBT record) — ~15 KB, no per-hook split |
| `mixins/computercraft/runtime.rs` (46,546 B) | **`src/runtime.rs`, byte-identical** at the migration (`sha256 7f9465ab…74d2be`). 0.2.1 made it `e11eebb6…a017` (the review's `MAX_STRING_BYTES` budget). **0.2.3 makes it `42f0952afb24b96f77fd0f12da8a8bab81bf723c1a58385ac815ff878f303e21`**: calls became expressions (a dotted callee, `Expr::Call`), the `World` trait and `run_with` were added, and the three peripheral builtins dispatch through them — the lexer, the precedence table and `print`'s semantics are unchanged |
| `mixins/computercraft/data/computercraft-content.hmod` + `embedded_content.rs` (AE2 pattern) | **gone**: `assets/` and `data/` sit beside `src/` in the one package; no embedding and no `content_root` hook |
| `content/horizon-mod.toml` (id/version 0.1.0) | **one** `horizon-mod.toml` (`api = "0.2"`, `capabilities = ["registries"]`, version **0.2.0**) |
| — | `src/commands.rs` + `src/screen.rs`: the pure logic the migration *added* (below) |
| `rust-toolchain.toml`, per-hook `Cargo.toml` | deleted (the launcher owns the toolchain; `Cargo.toml` is the port's own crate) |

`retired-hnmod/` (the whole old tree, the two old packages and the old tooling)
is kept as evidence at `ports/_shared/evidence/computercraft/retired-hnmod/`,
**outside** the port directory: `cargo horizon-mod build` refuses a tree that
still contains a `horizon-mixin.toml` (`error: unexpected package path: …`), so
the retiree cannot live beside the new package.

### Helper → hook table

| old helper (`.hnmod`) | new `Hooks`/Part method, host call | verdict |
|---|---|---|
| `block_entity.rs` (`block_entity`, API 15) | `BlockEntityPart::block_entity` → `Option<Compound>` | **kept** |
| `block_entity_ticks.rs` (`block_entity_ticks`) | `BlockEntityPart::block_entity_ticks` → `event.ticks = true` | **kept** |
| `block_entity_tick.rs` (`block_entity_tick`) | `BlockEntityPart::block_entity_tick` + `host.set_block_property(pos,"state","on")` + `host.block_entity_sync(pos)` | **kept** |
| `block_entity_update_tag.rs` (`block_entity_update_tag`, 45) | `BlockEntityPart::block_entity_update_tag` → `Option<Compound>` (`Buffer` + `Powered`) | **kept** |
| `block_entity_submit.rs` (`block_entity_submit`, 71) | `BlockEntityPart::block_entity_submit` + `draw.{push,translate,rotate_about,scale,text,pop}` | **kept** |
| `state_for_placement.rs` (`state_for_placement`, 76) | `BlockPart::state_for_placement` + `LevelHost::state_block` / `state_with_property` | **kept** (a block moment: a Part method, not a global hook) |
| `register.rs` (`register_commands`, 8) | `Hooks::register_commands` → `event.commands.push(Command::new(usage))` | **kept** |
| `perform.rs` (`perform_command`, 8) | `Hooks::run_mod_command` → `Flow::Cancel`, args from `CommandInvocation::argument`, replies via `host.commands().feedback` | **kept, and upgraded** to typed arguments |
| `embedded_content.rs` (`content_root` + AE2 pattern) | — | **not needed**: the format has no second file to embed |
| `support.rs`: `game.world.block_entities.get_mut` | `event.entity.nbt` in the Part; `host.block_entity(level,pos)` + `EntityRef::data`/`merge_data` in the commands | **kept** |
| `game.native_feedback` | `host.commands().feedback(Text::literal(…))` | **kept** |
| `game.native_set_block_property` | `host.set_block_property` (`BlockStatesServerHost`) | **kept** |
| `game.native_block_entity_sync` | `host.block_entity_sync` (`BlockEntitiesServerHost`) | **kept** |
| `game.native_draw_text(draw, text, at, colour, shadow, bg)` | `BlockEntityDrawContext::text(&Text, [f32;2], 0xRRGGBB, shadow, Option<u32> outline)` | **kept** (the colour format is `0xRRGGBB`, so `0x00d8d8d8` keeps meaning grey; the old `0u32` background became `None`) |
| `game.native_block_state_property(state, "facing")` | **no equivalent for a `BlockState`**: `LevelRef::block_property(host,pos,key)` reads a *position*, and `BlockState::property` needs a `&dyn BlockMetadata` a hook is not given | **worked around, recorded**: `screen::facing_of` parses `host.block_state_string(state)` (`…[facing=east,state=off]`), unit-tested |
| `game.native_state_block` | `LevelHost::state_block` | **kept** |

**The old `perform_command` question, answered:** the SDK exposes its exact
NeoForge counterpart — `Hooks::player_command` (`CommandEvent`, `contract =
cancel`, `out = canceled`, `replies: &mut Vec<Text>`), the hook a raw typed line
would be answered from. The port does **not** need it: `register_commands` puts
the four usages in the tree (chat completion, permission levels) and
`run_mod_command` (a Horizon addition; NeoForge's counterpart is *"part of the
Brigadier node added in RegisterCommandsEvent"*) hands over `CommandInvocation`
with `BlockPos` and `String` arguments already parsed. The e2e's
`ctl chat "/computercraft screen …"` reaches it on the same player path as
before. The old chat plumbing therefore **survives, and is better typed**; nothing
about it is a gap.

### New pure modules (slice 1), and why `runtime.rs` did not grow *then*

`runtime.rs` had to stay byte-identical for the *migration* (slice 3 is the slice
that changes it, on purpose and test-first), so the two pieces of logic the
migration needed went to their own pure modules, test-first (18 new tests, seen
failing with `todo!()` first):

- `src/commands.rs` — `asked(sub, program, switch) -> Asked` (the command surface,
  its two usage lines) and `screen_json(at, powered, running, lines)` (the one
  JSON line the e2e parses, with the port's own JSON escaping: the port has no
  JSON crate).
- `src/screen.rs` — `pose(facing)` (the corner and quarter-turn per face),
  `facing_of(state_string)` and `line_origin(index)`.

### Manifest mapping

`horizon-mod.toml` is the only manifest: `id = "computercraft"` (also the
resource namespace), `version = "0.2.0"`, `api = "0.2"`,
`capabilities = ["registries"]` (the block + the block entity type),
`side = "both"` (a client needs the screen; the server needs the tick),
`license = "CCPL-1.0"`, `[native] game = "26.3"` + the two exact commits. The
content half's old `content/horizon-mod.toml` is gone; its assets and data are
the root `assets/` and `data/`.

### Build and check commands (all through a lease)

```sh
ports/tools/build-slot.sh run --job sdk-cc --port ports/computercraft --step test -- \
    bash -c 'cd ports/computercraft && cargo fmt --check && cargo clippy --all-targets --offline -- -D warnings && cargo test --offline'
ports/tools/build-slot.sh run --job sdk-cc --port ports/computercraft --step build -- \
    bash -c 'cd ports/computercraft && cargo horizon-mod build'      # -> target/horizon-mod/computercraft.hmod
ports/tools/build-slot.sh run --job sdk-cc --port ports/computercraft --step check -- \
    bash -c 'cd ports/computercraft && cargo horizon-mod check computercraft.hmod && cargo horizon-mod fits computercraft.hmod'
```

### Traps the next migration must know

1. **`cargo horizon-mod build` walks the whole port directory.** Any legacy
   `horizon-mixin.toml` left behind stops it with
   `error: unexpected package path: <path>` — move the retired tree out (this
   port keeps it in `ports/_shared/evidence/<id>/retired-hnmod/`).
2. **The package is built, not the binary.** `cargo horizon-mod check` reports
   *"native source: unsandboxed; not executed by the registry check"*, so the
   check is a format/manifest check only. The compile evidence is `cargo
   clippy --all-targets`/`cargo test` against the same `.horizon/sdk` the
   launcher uses; an in-game run needs `horizon-launcher native-build`
   (not installed on this box — see Verification).
3. **`build-slot.sh run` starts in the caller's directory**, so the command must
   `cd` into the port itself; `--port` labels the lease and links the caches, it
   does not change the working directory.
4. **`build-slot.sh run` forwards `test`/`check`/`build` to the second machine**,
   whose synced copy of a *new* port does not exist yet: it fails with
   `cd: /home/deepseek/atm10/computercraft: No such file or directory`. Run with
   `BUILD_LOCAL=1` (or `remote-slot.sh run`, which syncs first) for a new port.
5. **`Compound` is `BTreeMap<JavaString, Tag>`.** There is no `get(&str)`; use
   `nbt.get(&"Program".into())` / `nbt.insert("Program".into(), …)` and let
   inference name the key type (`JavaString` is not re-exported by `mod_api`).
6. **A block moment on a block entity Part must be written on the `BlockPart`
   impl.** `state_for_placement` is a `BlockPart` method; a block entity Part is
   also registered as a block Part for its blocks, so one struct implements both
   (`#[mod_api::horizon_part]` on each impl).
7. **`state_with_property` returns `Option<BlockState>`, not a nested `Option`.**
   The Part method's own answer is `Option<Option<BlockState>>`: `Some(Some(s))`
   places, `Some(None)` refuses, `None` leaves it to vanilla.
8. **Host area traits need no import for a `dyn ServerHost`/`dyn ClientHost`** —
   calling `host.set_block_property(…)` compiles without `use
   mod_api::prelude::*` (and the glob then trips `-D unused-imports`).
9. **`build-slot.sh` clears `stage/modded` per lease; nothing else is shared.**
   Two builds of the same sources produced byte-identical packages
   (`cmp`-verified, same sha256), timestamps normalised to 1980-01-01 inside the
   zip.
10. **`README.md`, `LICENSE` and `LICENSE-NOTICE.md` are packed**, so any edit to
    them changes the package hash: rebuild and re-record after documentation
    changes (this cost one stale hash here).

## Observability: the route this slice uses, and what is *not* verified

- **Asserted by machines: `/computercraft screen <x> <y> <z>`**, one line of
  JSON (`{"block","pos","powered","running","lines"}`) through
  `Commands::feedback`. `tools/e2e.sh` parses it with `jq` and asserts exact
  lines.
- **Also verified before the migration: the on-screen drawing.**
  `block_entity_submit` draws the buffer with `draw.text` on the block's
  `facing` face (origin and rotation per facing, 6-px glyphs at 1/96 of a block,
  9-px lines). `tools/visual.sh` is the rendering leg; the two screenshots from
  the `.hnmod` build are still the only image evidence
  (`visual-screen-loaded.png`, `visual-screen-off.png` in the evidence folder,
  taken with the identical pose and colour code that `src/screen.rs` now owns).
  The migration **did not re-run** the visual leg: it needs a launcher-built
  game.

### A finding from the visual leg (kept in the code)

A block entity's tag reaches clients only when its chunk is sent or its **block**
changes, so a run that changed only the saved compound never refreshed the
screen. Fixed by calling `block_entity_sync` after every terminal write — in the
tick and in all four commands. The two screenshots are the proof.

## Deviations from upstream (deliberate, recorded)

| Area | This port | Upstream |
|---|---|---|
| Terminal | 16 columns × 10 rows (a one-block screen) | 51 × 19 basic terminal |
| Number formatting | whole numbers print as integers, others as Rust's shortest round-trip form | `%.14g` (so `1e20` prints as `100000000000000000000`, not `1e+20`) |
| Number ↔ string | no coercion: `"10" + 1` is an error | Lua coerces |
| Program sources | loaded by `/computercraft load` (chat cannot carry newlines: separate statements with `;`) | `fs`/`shell`/`edit` from the ROM |
| Runtime limit | a **step budget** (`RUN_STEP_LIMIT` = 100 000) stops a program with `error: … too long running …` | "Too long without yielding" after a configurable wall-clock time, with coroutines to yield |
| Boot program | a port-owned three-line program (`CraftOS 1.9`, `no ROM: see`, `/computercraft`) | `bios.lua` → `shell.lua` prompt |
| Computer power | `/computercraft power … on\|off` is a port diagnostic (also the e2e's broken-computer control) | no such command; a computer needs no fuel |
| Block template numbers | the stone template's hardness/resistance/sounds, for all three computers | upstream's `ComputerBlock` properties (Java, not read) |
| The three computers' terminals | one terminal and one ink for all three: the advanced computer's colour palette and the command computer's `commands.exec` are not modelled | the advanced terminal prints in colour and a command computer runs commands from Lua |
| The command computer's recipe | gold ingots around `minecraft:command_block` (26.3 has no `c:` tags) | the same shape with the `c:ingots/gold` tag |
| Loot | self-drop with `survives_explosion` | the jar's table is gated on `computercraft:block_named` / `has_id` / `player_creative`, three custom conditions 26.3 does not have (recorded gap: a named/ID'd computer keeps its label upstream) |
| Recipe | stone ×7 + `minecraft:redstone` + `minecraft:glass_pane` | the same shape with `c:dusts/redstone` and `c:glass_panes` (26.3 ships no `c:` tags) |
| `state=blinking` | shares the lit model; never set by the code | the server's blink phase when a computer is idle-but-busy |
| Command parsing | the server's own dispatcher (`block_pos`, greedy `text`, `word`), so a bad position is refused by the game with vanilla's message | a Brigadier tree with a `block_pos` argument, the same shape |

## Upstream defects fixed

**None found in this slice.** The two places where the artefact disagrees with
26.3 are an API gap (the loot table's custom conditions) and a tag naming (`c:`
tags absent in 26.3); both are handled by the closest supported form and
recorded above, not by reproducing a broken behaviour.

## Gaps (what a later slice must do)

- **The ROM**: 105 Lua files (`bios.lua`, 20 `rom/apis`, 23 `rom/modules`, 60
  `rom/programs`) and the shell. This needs a real Lua 5.2 VM. Rung (A) is no
  longer refused by the lock at this pin — the SDK documents
  `horizon-launcher native-lock .` for registry dependencies — but that tool is
  not installed here and adding a VM is a slice of its own.
- **Language features**: tables, functions and closures, `break`, `repeat`,
  `in`/generic `for`, multiple returns and multiple assignment, metamethods,
  `pcall`/`error`, string/table/math/os libraries, `require`/`dofile`,
  coroutines (the basis of every CC API), varargs, `#` on tables, integer
  division `//`, `goto`, long strings `[[…]]`, hex literals, `\ddd` escapes.
- **Peripherals and the world — the asking half is DONE (slice 3, 0.2.3); the
  monitor answering half is DONE (slice 4, 0.2.4); the disk drive and floppy are
  DONE (slice 5, 0.2.5); the speaker is DONE (slice 6, 0.2.6).** What is left of
  this bullet:
  every other upstream block that *answers* the key (wired and wireless modems
  and `rednet`, printers, the lectern, the
  cables `cable`/`wired_modem_full`, the redstone relay), pocket computers and
  pocket upgrades, turtles and their upgrades, `gps`, `http`, and `os.pullEvent`
  with an event queue. The key, the trait, the lookup and the three Lua builtins
  are in place; the monitors now answer it with the artefact's one type and its
  exact method list (their colour terminal and `monitor_touch`/`monitor_resize`
  events still need the Lua table/function/event surface), and the drive answers
  the same key with its one type and eleven method names, reading its presence
  from the jar's `state` property. Each remaining block is its own family.
- **A shared peripheral `[api]` crate — `blocked(peripheral-api-crate)`.** The pin
  refuses one capability name answered with two handler types, so a second native
  package (`advancedperipherals` is the one waiting) cannot answer
  `computercraft:peripheral` with its own `Peripheral` trait. The fix is an
  `[api]` crate publishing this trait beside the key, which is a packaging job,
  not a behaviour one. Recorded rather than faked: today the answering half is
  this package's own.
  - **Re-checked 2026-11-24, still blocked — now `blocked(r9-shared-crate)`.** The
    pin's own registrar refuses one capability name answered with two handler
    types (`horizon-mod-api/.../parts/capabilities.rs:5-12,54-64,372-405`;
    `.../capability_registration.rs:18-30`) and a lookup downcasts the provider
    by the asker's Rust type, passing over a type the asker isn't linked with
    (`horizon-mod-vocab/.../parts/capabilities.rs:20-21,126-127`;
    `generated/capability_providers_generated.rs:34-42`). The SDK publishes only
    `ItemResource`/`FluidResource`/`EnergyHandler`/`ItemStorage` handler types —
    **0** `Peripheral` hits in the pin's crates. The shared `[api]` crate is the
    pin's own documented route, but adding it as a dependency is refused by R9
    (`var/autopilot/PLAN.md:403-417`; only the `horizon-mod-api` path dep is
    allowed), and re-declaring the key with a second crate's own trait is
    refused at load. Full grep evidence:
    `../_shared/evidence/computercraft/peripheral-api-crate-gate-2026-11-24.md`.
    No code, no version was made for that gate (it was measured on **0.2.3**
    `0eab52fc…dfe2`, both `fits` green, e2e `--strict` 5/5). Slice 4 adds the
    monitors as answering peripherals **inside this crate**; the shared `[api]`
    route stays `blocked(r9-shared-crate)` and the current package is 0.2.4.
- **Block behaviour — the three computers are DONE (slice 2, 0.2.2), the two
  monitors DONE (slice 4, 0.2.4), the disk drive DONE (slice 5, 0.2.5), the
  speaker DONE (slice 6, 0.2.6).** What is
  left of this bullet: the jar's **other nine block types** (the probe block below
  is port-only) (16 blockstates hold three computers plus two monitors plus one
  drive plus one speaker; the rest are `lectern`,
  `printer`, `redstone_relay`, `turtle_normal|advanced`, `cable`,
  `wired_modem_full`, `wireless_modem_normal|advanced`); the **blinking animation** (the state is
  carried and proven to be accepted/refused, but nothing sets it); the
  computer's **GUI/menu** (the pin does have
  `BlockEntityPart::screen`/`screen_draw`, and a *content menu type* is the
  route — a block entity's own menu opens with zero slots in single player);
  the terminal's cursor, colours and `term.setTextColour`; the computer's real
  loot conditions; `computercraft:*` component types (a computer keeps its ID).
- **A `BlockState`'s property read**: the pin reads a *position's* property and
  asks a `BlockMetadata` for a state's; a hook is given neither for a `BlockState`
  it was handed. `screen::facing_of` parses the state string instead. Issue
  shape: *"Read a `BlockState`'s property in a hook without a world lookup
  (`native_block_state_property`, which the retired API had)."*
- **Placement — DONE in slice 2.** A computer is now placed **by hand**
  (`ctl place`) from two yaws and its facing read back (north at yaw 0, east at
  yaw 90), which is the `state_for_placement` block moment in game.
- **The in-game legs**: `tools/e2e.sh` runs on a launcher-built game and is
  green at 0.2.3 (`../_shared/evidence/computercraft-e2e/`: `PASS` + `EXIT:0`,
  control `EXIT:1`, `SELFTEST=1|2|3` `EXIT:1`, `--strict` 5/5). `tools/visual.sh`
  (the screenshot leg) is still written for the `.hnmod` build and was **not**
  re-run: the two screenshots in the evidence folder are from 0.1.0.

## Review fixes (2026-11-18) — registry review #1166

| Finding | Fix | Test / proof |
|---|---|---|
| `src/lib.rs:252` — the four level-0 usages read, reprogram or power-cycle any loaded computer by coordinates | all four are registered with `Command::op(usage, 2)` through `commands::usages()`, so they are gamemaster tools as `/data` is; the handlers keep their own block guard | `commands::tests::every_usage_acts_on_a_computer_by_coordinates_and_is_operator_only`; the e2e makes its player an operator through the console |
| `src/runtime.rs:1198` — `..` allocates without a byte or memory budget | `MAX_STRING_BYTES` (64 KiB) bounds every built string and the joined `print` line; the interpreter stops with `string is too long …` before the step cap can be reached | `runtime::tests::a_program_cannot_grow_one_string_without_a_byte_budget` (watched failing first) |
| the four carried textures are CCPL, whose section 7 forbids reuse "in other games" | the textures are now **generated** by `tools/gen_textures.py` from its documented palette; `--check` re-renders and compares byte for byte, and `LICENSE-NOTICE.md` records that no upstream pixel is carried | `python3 tools/gen_textures.py --check` exit 0 |
| `authors` credited only the port | the shipped manifest credits Daniel Ratcliffe, Aaron Mills, SquidDev and AdLf0208; the registry entry's authors/description are the orchestrator's (entry-level) | `unzip -p computercraft.hmod horizon-mod.toml` |

The two licence bullets are the reviewer's entry-level items: the **entry** licence
(`CCPL-1.0.0`) and the missing `icons/computercraft.png` are the orchestrator's, and the
package's own `authors` were already upstream-complete. The asset carry was a package
problem and is fixed above.

**Found while proving the leg:** the scratch e2e line that made the harness player an
operator was removed — this pin has no `/op @a` (the command's argument is a game profile
name, and the single-player owner is already level 4 as the level-2 usages prove). **Ladder:**
51 tests, clippy `-D warnings` 0, `fmt --check` clean, two builds byte-identical, `check` and
`fits` exit 0; `launcher-game.sh run computercraft` → `PASS` + `E2E EXIT:0`, the same command
with `GAME=$CONTROL_GAME` → `FAIL: the package did not provide computercraft:computer_normal`
+ `EXIT:1` (`../_shared/evidence/computercraft-e2e/`).

Package 0.2.1: **39,283 B**, SHA-256 `a92fc5ff2338dd3530049360b84b41f68eec37b40fbd3333a29b0058b3ecf4ff`;
a second build is byte-identical (`cmp`), `check` and `fits` exit 0.

## Slice 2 (0.2.2) — the computer block family

**The gap line it comes from** (`## Gaps`, "Block behaviour"): *"`computer_advanced`,
`computer_command`, the other 15 blockstates; the blinking animation; the computer's GUI/menu; …"*.
The jar ships **16 blockstates for 16 blocks**; three of them are computers, and slice 1 registered
one. This slice is the whole computer family: the two missing computers as full members.

**Why it fits the tier and needs no Lua runtime.** The block entity, the tick, the terminal, the
renderer and the four commands already existed; the family asks *which blocks carry them*. The
Lua-VM gaps (the ROM, the language, the peripherals) are untouched, and nothing here invents a
substitute interpreter. `family.rs` is the one new pure module; `commands::screen_json` gained the
block it read (it hardcoded `computer_normal`, which would have answered for a computer that is
not there).

**What it adds** (`data/` and `assets/` per block, all four files of the jar's own shape):

| Area | 0.2.1 | 0.2.2 |
|---|---|---|
| Blocks | `computer_normal` | + `computer_advanced`, `computer_command` (same 12-state blockstate: `facing` × `state`) |
| Block entity | one type over `computer_normal` | one type over `family::PATHS` (all three) |
| Textures | 4, generated | **10**, generated — each computer's own case palette (advanced gold, command purple) |
| Recipes | stone + redstone + pane | + gold + redstone + pane, and gold + **command block** + pane |
| Loot | self-drop | three self-drop tables (same 26.3 shape) |
| Readout | always named `computer_normal` | names the block it read (`commands::screen_json(block, …)`) |
| Commands | guard `block.id == BLOCK` | guard `family::is_computer` — the commands act on any of the three |

**Red first (verbatim, `../_shared/evidence/computercraft/red-0.2.2-family-readout.log`).** The two
new pure rules were written with `todo!()` bodies, then:

```
---- commands::tests::the_readout_names_the_block_it_read stdout ----
thread 'commands::tests::the_readout_names_the_block_it_read' (1868575) panicked at src/commands.rs:111:5:
not yet implemented: the readout names the block it read
---- family::tests::another_block_is_not_a_member stdout ----
thread 'family::tests::another_block_is_not_a_member' (1868577) panicked at src/family.rs:27:5:
not yet implemented: the family predicate
---- family::tests::the_two_spellings_line_up stdout ----
thread 'family::tests::the_two_spellings_line_up' (1868579) panicked at src/family.rs:33:5:
not yet implemented: the family predicate
test result: FAILED. 47 passed; 9 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.01s
```

Green: **56 tests** (31 `runtime` byte-identical, 12 `commands`, 7 `screen`, 6 `family`), clippy
`-D warnings` 0, `fmt --check` clean.

**Trap checked before the content was written (the `constructionstick` class):** a carried recipe
whose 3×3 grid resolves to a **vanilla 26.3** recipe is shadowed and uncraftable. Every shaped
vanilla recipe in the prepared 26.3 `data/` was resolved to its item grid and compared with all
three computer grids — **0 collisions** (3782 recipe files). The legs then craft all three anyway.

**In game** (`../_shared/evidence/computercraft-e2e/e2e-launcher.log`, `--offscreen`, The End arena
at x=200 on a stone floor, one SDK package at `0a875da`):

```
  placed computercraft:computer_normal: computercraft:computer_normal[facing=south,state=on]
  placed computercraft:computer_advanced: computercraft:computer_advanced[facing=south,state=on]
  placed computercraft:computer_command: computercraft:computer_command[facing=south,state=on]
  state=blinking accepted: Changed the block at 209, 101, 0
  state=dancing refused: ...uth,state=dancing]<--[HERE] | Block computercraft:computer_normal does not accept 'dancing' for state property
  normal boot terminal: CraftOS 1.9|no ROM: see|/computercraft
  advanced boot terminal: CraftOS 1.9|no ROM: see|/computercraft
  command boot terminal: CraftOS 1.9|no ROM: see|/computercraft
  advanced after its own program: 4
  normal unchanged by the advanced load: CraftOS 1.9|no ROM: see|/computercraft
  command unchanged by the advanced load: CraftOS 1.9|no ROM: see|/computercraft
  readout at 200,0 names computercraft:computer_normal
  readout at 203,0 names computercraft:computer_advanced
  readout at 206,0 names computercraft:computer_command
  normal -> {"count": 1, "item": "computercraft:computer_normal", "slot": 200}
  advanced -> {"count": 1, "item": "computercraft:computer_advanced", "slot": 200}
  command -> {"count": 1, "item": "computercraft:computer_command", "slot": 200}
  the wrong pattern with stone in place of gold made nothing
  computercraft:computer_normal: broke; 0 on the ground, 1 picked up
  computercraft:computer_advanced: broke; 0 on the ground, 1 picked up
  computercraft:computer_command: broke; 0 on the ground, 1 picked up
  a stone block answers: No computer at 209,101,0. | Changed the block at 209, 101, 0
  an unregistered id is refused
  computercraft:computer_advanced hand-placed facing north
  computercraft:computer_command hand-placed facing east
PASS: … (+ EXIT:0)
```

The last two lines close the old "Placement" gap: `/setblock` never runs a block moment, so the
item was **placed by hand** (`ctl place`) from two different yaws and the facing read back —
north from yaw 0, east from yaw 90, the two rows of `runtime::facing_for_placement`'s own table. That
is also what exercises the changed `state_for_placement` guard (it now accepts all three blocks).
The two negative legs: `GAME=$CONTROL_GAME` → `FAIL: the package did not provide
computercraft:computer_normal` + `EXIT:1`; `SELFTEST=1` → `FAIL: selftest advanced terminal …` +
`EXIT:1`. `check-e2e-logs.py computercraft-e2e --strict` → `logs=3 ok=3`.

**Coverage of the jar's computer family**

| family | state | how |
|---|---|---|
| `computer_normal` block + item + blockstate (12 states) | **tested** | placed, state read back, `blinking` accepted / `dancing` refused, hand-placed facing |
| `computer_advanced` block + item + blockstate | **tested** | same, plus its own terminal and its own recipe |
| `computer_command` block + item + blockstate | **tested** | same, plus power-off/power-on |
| the three recipes | **tested** | crafted in a real table, output id + count, ingredients consumed, a wrong ingredient makes nothing |
| the three loot tables | **tested** | each block mined in survival, exactly one dropped |
| the terminal (boot, `print`, loop, concat) | **tested** | `/computercraft screen` parsed with `jq` |
| the advanced computer's **colour terminal** | **not ported** | needs the Lua `term` palette (the VM gap) |
| the command computer's **command API** (`commands.exec`) | **not ported** | planned; needs the VM and an op-permission bridge |
| the `blinking` **animation** (blink phase) | **not ported** | the state exists (accept/refuse proven) but the code never sets it: upstream blinks when idle-but-busy, which the subset scheduler does not model |
| the other 13 block types (monitor, disk drive, turtle, cable, modem, printer, speaker, lectern, relay) | **not ported** | each is its own family; see `## Gaps` |
| the GUI/menu | **not ported** | `BlockEntityPart::screen` exists at the pin, but a block entity's own menu opens with zero slots in single player (`HANDOVER` §9d.21); a content menu type would be the route |

**Delivered package 0.2.2:** **47,938 B**, SHA-256
`e364023e7be61bcc142f79ea7084aaa7b07f935ebb2c118a9fe517e764304c3d`, 44 entries, no packed
`Cargo.lock`; two builds `cmp`-identical.

## Slice 3 (0.2.3) — the peripheral surface

**The gap line it comes from** (`## Gaps`, "Peripherals and the world"): *"wired/wireless modems and
`rednet`, monitors, disk drives and floppies, printers, speakers, the lectern, cables …, pocket
computers, turtles, `gps`, `http`, `peripheral`/`os.pullEvent`"* — this slice is `peripheral`, the
**asking half**: the trait a neighbour answers, the capability key it is asked through, the
six-neighbour lookup a placed computer performs, and `peripheral.getType|getNames|call` over it.

**Why it matters, measured 2026-11-21.** `ports/advancedperipherals` stopped at
`blocked(no-parent-addon-surface)` with **589** `dan200.computercraft.*` imports across 515 classes
(`IPeripheral` 22, `ITurtleAccess` 39, `ITurtleUpgrade` 20, `IPocketUpgrade` 17) against **0**
peripheral surface here and **0** `computercraft:*` capabilities in the pin. It is the one parent
surface that unblocks a whole mod.

**Why it fits the tier (`deep`).** It is block-entity behaviour (the tick's lookup) plus a language
feature (a call as an expression, and a dotted callee), proved in game; no renderer, no machine, no
invented content. The pin has the **provider** half (`Registrar::block_capability` with an arbitrary
`CapabilityKey`) and `LevelRef::capability` to ask it; what was missing was this package's own key,
trait, lookup and Lua surface.

**What it adds**

| Area | 0.2.2 | 0.2.3 |
|---|---|---|
| The trait | — | `peripheral::Peripheral`: `peripheral_type`, `methods`, `call(host, method, args)`; one handler per lookup, asked through `&self` (the pin hands a capability's handler out read-only) |
| The key | — | `PERIPHERAL: CapabilityKey<dyn Peripheral>` = `computercraft:peripheral`, namespace-owned |
| The geometry | — | `peripheral::neighbour(pos, facing, side)` — six relative sides plus the four horizontals and `up`/`down`, pure and tested |
| The lookup | — | `Lookup` (the runtime's `World`) asks `LevelRef::capability` at `pos + normal`, through the neighbour's face; no level in place ⇒ `NoPeripherals` |
| The language | `print(…)` as a statement only | **calls are expressions** (`local t = peripheral.getType('right')`), dotted callees, `print(print("a"))` → `a`, `nil` |
| The builtins | — | `peripheral.getType` (type or `nil`), `peripheral.getNames` (one tab-separated line), `peripheral.call` (builtins, then the peripheral's own method) |
| The probe | — | `computercraft:peripheral_harness` — a block that answers `computercraft:harness` with `add`/`echo`, so the path is provable; its own generated texture |
| Commands | 4 usages | 5: `/computercraft run <pos> <program>` beside `run <pos>` |

**Deviations recorded in this slice** (all deliberate, all in the `## Deviations` table's spirit):

1. **`getNames` answers one tab-separated string.** The subset has no tables, and multiple returns
   are a gap; `print(peripheral.getNames('right'))` therefore prints `add<TAB>echo` in columns
   instead of printing a table.
2. **`peripheral.call` on a side with no peripheral answers `nil`** rather than raising upstream's
   "No peripheral attached": the subset has no `pcall`, so a program that must probe a side would
   otherwise be unable to continue. A method a peripheral does **not** have is still an error
   (`attempt to call a nil value (method 'explode' of computercraft:harness)`), as in Lua.
3. **The probe block is port-only content.** Upstream has no such block; monitors and modems are the
   upstream peripherals and are later slices, so the in-game leg needs a block whose answer is
   known. It is not craftable and not in the creative tab; the leg places it with `/setblock`.
4. **Sides are the computer's own.** `front` is the face the terminal is drawn on; `left`/`right`
   are that face's left and right seen from the computer looking out of its screen (a north-facing
   computer reaches **west** on its left, east on its right). `peripheral.wrap`'s absolute names are
   accepted too.

**Red first (verbatim, `../_shared/evidence/computercraft/red-0.2.3-peripheral.log`).** The new
rules were written with `todo!()` bodies:

```
---- commands::tests::run_takes_a_program_and_keeps_it stdout ----
thread '…' panicked at src/commands.rs:126:17:
not yet implemented: run with a program
---- peripheral::tests::each_side_reaches_the_neighbour_the_computer_names stdout ----
thread '…' panicked at src/peripheral.rs:83:5:
not yet implemented: the side-to-neighbour geometry
---- runtime::tests::a_peripheral_call_can_be_printed stdout ----
thread '…' panicked at src/runtime.rs:206:5:
not yet implemented: the interpreter's peripheral builtins
test result: FAILED. 57 passed; 17 failed; 0 ignored; 0 measured; 0 filtered out
```

Green: **77 tests** (43 `runtime`, 9 `peripheral`, 14 `commands`, 7 `screen`, 4 `family`), clippy
`-D warnings` 0, `fmt --check` clean.

**In game** (`../_shared/evidence/computercraft-e2e/e2e-launcher.log`, `--offscreen`, The End arena
at x=200 on a stone floor, one SDK package at `0a875da`, computer at 200,101,0 facing north):

```
  neighbours: computercraft:peripheral_harness at right, minecraft:stone at left, air at top
  peripheral.call('right','getType'): computercraft:ha|rness
  peripheral.getNames('right'): add	echo
  echo round-trips a string: hi
  add sums two numbers: 5
  call on a stone neighbour: nil
  getType and getNames on a stone neighbour: nil	nil
  call on the air above the computer: nil
  an unknown method is an error: error: line 1: a|ttempt to call a| nil value (meth|od 'explode' of |computercraft:ha|rness)
PASS: … (+ EXIT:0)
```

The type name wraps because the one-block terminal is 16 columns wide (upstream's basic terminal is
51×19); the assertion is the exact wrapped value, not a substring. The differential is a **stone**
block on the left — asserted present *before* the call — and air above, so a `nil` cannot be an
empty side. `SELFTEST=1` inverts the harness assertion and the run ends
`FAIL: peripheral.call('right','getType'): expected [nil], got [computercraft:ha|rness]` + `EXIT:1`
(`e2e-launcher-selftest.log`); `SELFTEST=2` (recipes) and `SELFTEST=3` (slice 2's terminal) keep their
own counterfactuals, both `EXIT:1`. Control (`GAME=$CONTROL_GAME`) `EXIT:1`;
`check-e2e-logs.py computercraft-e2e --strict` → `logs=5 ok=5`.

### Coverage by family (`check-coverage.py`)

The mechanical table `ports/tools/check-coverage.py` reads (family vocabulary, not prose):

| Family | Status | Evidence |
|---|---|---|
| `block` | tested | phase A/E: all four blocks placed, read back, and mined in survival |
| `block_entity` | tested | phases B/C/H: the terminal in the block entity's saved data, read back through `/computercraft screen`, and the tick's program run |
| `loot_table` | tested | phase E: each block mined in survival drops exactly one of itself |
| `recipe:minecraft:crafting_shaped` | tested | phase D: the computer, monitor, drive, speaker, printer, modem and revisited-relay recipes craft with ingredients consumed; the wrong pattern makes nothing |
| `recipe:minecraft:crafting_shapeless` | tested | phase D (slice 5/10): the floppy and both `computercraft:wired_modem_full_from`/`_to` conversions craft with every ingredient consumed |
| `multiblock` | not ported | the jar has none (the mod's multiblocks are turtles' and monitors' families, later slices) |

**Coverage of the peripheral surface**

| family | state | how |
|---|---|---|
| `peripheral.getType(side)` | **tested** | harness side prints `computercraft:harness`; stone and air print `nil` |
| `peripheral.getNames(side)` | **tested** | `add<TAB>echo` on the harness, `nil` on stone |
| `peripheral.call(side, method, …)` with the two builtins | **tested** | `call('right','getType')` prints the type; `call('left','getType')` prints `nil` |
| a peripheral method with a string argument and a return | **tested** | `echo('hi')` → `hi` |
| a peripheral method with two numbers and a numeric return | **tested** | `add(2,3)` → `5` |
| an unknown method | **tested** | the program stops with a Lua error naming the method |
| the six-relative-side geometry | **tested** | unit tests for all four facings, six distinct neighbours, unknown side/facing refused; in game `right`/`left`/`top` |
| the probe block (block, item, loot) | **tested** | placed, read back, mined in survival, exactly one dropped |
| `computercraft:peripheral` answered by another crate | **blocked(peripheral-api-crate)** | the pin refuses one capability name with two handler types, so an add-on needs a shared `[api]` crate publishing the trait; recorded, not faked |
| modems/rednet, monitors, disk drives, printers, speakers, turtles, pocket upgrades, `os.pullEvent` | **not ported** | later slices; the key is the same, the answering blocks are the work |
| tables/functions/coroutines in Lua | **not ported** | the VM gap; `getNames`' tab-separated line is the visible consequence |

**Delivered package 0.2.3:** **59,985 B**, sha256
`0eab52fc8434915257eb5c74c1a9d853c41d429311f85139c4ac49fb5fcfdfe2`, 51 entries, no packed
`Cargo.lock`; two builds `cmp`-identical.

## Slice 4 (0.2.4) — the two monitor blocks (the answering half)

**The gap line it comes from** (`## Gaps`, "Block behaviour"): *"the rest are `disk_drive`,
`lectern`, `monitor_normal|advanced`, `printer`, `redstone_relay`, `speaker`, `turtle_normal|advanced`,
`cable`, `wired_modem_full`, `wireless_modem_normal|advanced`"* — this slice takes the two
monitors. The orchestrator's dispatch named them explicitly; the generic brief's "Choosing the
slice" section describes the already-shipped asking half of 0.2.3.

**Why it fits the tier (`deep`).** A monitor is block-entity behaviour: the same
`computercraft:peripheral` key this crate owns, answered by a real upstream block instead of the
port-only probe. No new crate, machine category or shared `[api]` crate — that gap stays
**`blocked(r9-shared-crate)`** (re-checked 2026-11-24, evidence
`../_shared/evidence/computercraft/peripheral-api-crate-gate-2026-11-24.md`). It reuses the existing
trait, six-side lookup and 16-column terminal; it does not add a renderer or invent content.

**Artefact rules read first** (`unzip -p` on the jar; no Java decompiled):
- `data/computercraft/lua/rom/help/monitors.txt`: *"When a Monitor is connected,
  `peripheral.getType()` will return `"monitor"`"* for **both** variants, with the method list
  `write, blit, clear, clearLine, getCursorPos, setCursorPos, setCursorBlink, isColor,
  setTextColor, setBackgroundColor, getTextColor, getBackgroundColor, getSize, scroll,
  setPaletteColor, getPaletteColor` and the events `monitor_touch` (advanced) /
  `monitor_resize`.
- `data/computercraft/lua/rom/programs/monitor.lua`: the `peripheral.getType(sName) ~= "monitor"`
  guard, `setTextScale` restricted to `[0.5, 5]`, and `term.redirect(monitor)` to run a program on
  the display.
- The blockstates carry `facing` × `orientation` × a 16-value edge `state`
  (`none`/`l`/`r`/`u`/`d`/…/`lrud`); recipes are `###/#G#/###` over stone (×1) / gold ingots (×4)
  with a pane in the middle, with self-drop loot and a `computercraft:monitor` tag.

**What it adds**

| Area | 0.2.3 | 0.2.4 |
|---|---|---|
| Answering blocks | the port-only `peripheral_harness` | + the jar's `monitor_normal` and `monitor_advanced`, both answering `computercraft:peripheral` |
| The shared type | `computercraft:harness` | `computercraft:monitor` for **both** monitors (upstream's plain `"monitor"`, namespaced like the probe) |
| Method list | `add`, `echo` | the artefact's 16 methods + `setTextScale`, in the help file's order |
| Answerable methods | the probe's two | `isColor` (advanced only), `getSize` (one tab-separated line: no tables), `getTextScale`, `setTextScale` (0.5–5 range validated); the other 13 name the Lua-terminal surface they need |
| Content | the probe's block/model/texture/loot | + 2 block defs (64 variants each: 4 facings × 16 edge states), 2 models, 2 item models, 4 generated textures, 2 recipes, 2 loot tables, lang and creative-tab entries |
| Pure module | `peripheral.rs` | + `monitor.rs`: membership, paths, the shared type, the exact method list, the wrap and the terminal-free answers |

**Deviations recorded (deliberate):** the type is namespaced `computercraft:monitor` (the port
namespaces every id; the artefact's Lua still checks plain `"monitor"`); the one-block terminal's
16-column wrap is unchanged; `orientation` and the 48 per-variant edge textures are collapsed to
one generated panel per monitor; `monitor_touch`/`monitor_resize`, colour text and `term.redirect`
need the Lua table/function/event surface and are later slices.

**Red first (verbatim, `../_shared/evidence/computercraft/red-0.2.4-monitor.log`).** The six new
rules were written with `todo!()` bodies:

```
---- monitor::tests::both_monitors_answer_the_same_type stdout ----
panicked at src/monitor.rs:77:9: not yet implemented: both monitors answer one type
---- monitor::tests::both_upstream_monitors_are_members_and_a_vanilla_block_is_not stdout ----
panicked at src/monitor.rs:51:5: not yet implemented: the monitor family membership
---- monitor::tests::the_method_list_is_the_artefacts stdout ----
panicked at src/monitor.rs:83:9: not yet implemented: the artefact's monitor method list
---- monitor::tests::the_two_spellings_line_up stdout ----
panicked at src/monitor.rs:57:5: not yet implemented: the monitor paths
---- monitor::tests::the_terminal_free_methods_answer_and_the_others_name_their_gap stdout ----
panicked at src/monitor.rs:91:9: not yet implemented: the monitor's terminal-free answers
---- monitor::tests::the_type_wraps_at_the_one_block_terminals_width stdout ----
panicked at src/monitor.rs:98:5: not yet implemented: the sixteen-column wrap of the monitor type
test result: FAILED. 0 passed; 6 failed; 0 ignored; 0 measured; 77 filtered out
```

Green: **83 tests** (43 `runtime`, 9 `peripheral`, 14 `commands`, 7 `screen`, 4 `family`, **6
`monitor`**), clippy `-D warnings` 0, `fmt --check` clean.

**Coverage of the monitor family**

| family | state | how |
|---|---|---|
| `monitor_normal` / `monitor_advanced` block + item + blockstate (64 variants each) | **tested** | placed at the computer's right, `facing=west,state=none` read back, edge `state` enum accepted |
| the two recipes | **tested** | crafted in a real table: 1 normal, **4** advanced, every ingredient consumed |
| the two loot tables | **tested** | each mined in survival, exactly one of itself dropped |
| the shared peripheral type | **tested** | both print the exact `computercraft:mo|nitor` wrap; a stone neighbour prints exactly `nil` |
| the artefact's 17 method names | **tested** | unit test against the help file's list; `getNames` in game (harness path) |
| `isColor` / `getSize` / `getTextScale` / `setTextScale` | **tested** | unit tests (advanced-only colour, tab-separated size, 0.5–5 scale) |
| the 13 terminal-writing methods | **blocked(lua-terminal-surface)** | named and refused with a Lua error; needs tables/functions/`term.redirect` |
| `monitor_touch` / `monitor_resize` events | **not ported** | no event queue in the subset |
| colour terminal / text-scale rendering | **not ported** | the one-block screen has one ink and the subset has no `term` palette |
| the 48 per-variant edge textures and `orientation` | **not ported** | one generated panel per monitor; the edge state is declared and readable, not rendered |

**In game** (`../_shared/evidence/computercraft-e2e/e2e-launcher.log`, `--offscreen`, The End arena
at x=200 on a stone floor, one SDK package at `0a875da`; launcher build logged
`Compiling computercraft (1 of 1)` at 0.2.4, so the binary carries this package):

```
  both monitor items exist; an unregistered jar id is refused
  getType('right') on computercraft:monitor_normal: computercraft:mo|nitor
  computercraft:monitor_normal answers the exact sixteen-column-wrapped type (computercraft:mo|nitor)
  getType('right') on computercraft:monitor_advanced: computercraft:mo|nitor
  computercraft:monitor_advanced answers the exact sixteen-column-wrapped type (computercraft:mo|nitor)
  getType on a stone neighbour beside a monitor: nil
  monitor_normal -> {"count": 1, "item": "computercraft:monitor_normal", "slot": 200}
  monitor_advanced -> {"count": 4, "item": "computercraft:monitor_advanced", "slot": 200}
  computercraft:monitor_normal: broke; 1 on the ground, 0 picked up
  computercraft:monitor_advanced: broke; 1 on the ground, 0 picked up
PASS: … (+ EXIT:0)
```

The assertion is the parsed `lines` field of `/computercraft screen <pos>` — the exact two wrapped
lines `computercraft:mo|nitor`, not a substring. The differential is the **plain stone** neighbour
on `left`, asserted to be there before the call and read back again, printing exactly `nil`.
`SELFTEST=peripheral-api` inverts the monitor assertion and ends
`FAIL: getType('right') on computercraft:monitor_normal: expected [nil], got
[computercraft:mo|nitor]` + `EXIT:1` (`e2e-launcher-selftest-peripheral-api.log`). The four older
counterfactuals keep their own `EXIT:1`: control `GAME=$CONTROL_GAME`, `SELFTEST=1` (harness),
`SELFTEST=2` (recipes), `SELFTEST=3` (slice 2's terminal).
`check-e2e-logs.py computercraft-e2e --strict` → `logs=6 ok=6 missing-exit=0 bad-exit=0`.

**Delivered package 0.2.4:** **69,041 B**, sha256
`283180b343a60a314f911185b1f39c53059a4a37acdcbe18083000a18b6ff0c2`, 68 entries, no packed
`Cargo.lock`; two builds `cmp`-identical. The CCPL art is regenerated
(`tools/gen_textures.py --check`: 15 textures; `tools/gen_monitor_states.py --check`: 2 blockstates).

### Changelog for the update (append to the 0.2.3 record)

> Changes in 0.2.4 — **the two monitor blocks**: `computercraft:monitor_normal` and
> `computercraft:monitor_advanced` now answer this package's `computercraft:peripheral`
> capability with the one type the artefact documents (`peripheral.getType()` returns a monitor,
> never a computer variant), their block defs carry the jar's `facing` × 16 edge-state shape, and
> their recipes (one normal, four advanced), self-drop loot, generated panel art, lang and
> creative-tab entries ship with the package. A new pure `src/monitor.rs` holds the shared type,
> the artefact's exact method list and the 16-column wrap; its six rules were watched failing
> first. `runtime.rs` is unchanged (`42f0952a…3e21`). The shared `[api]` crate for other authors
> stays `blocked(r9-shared-crate)`; the monitors' colour terminal and events are recorded gaps.
> Still pinned to `0a875da` / `e59da90`.

## Slice 5 (0.2.5) — the disk drive and the floppy disk

**The gap line it comes from** (`## Gaps`, "Peripherals and the world"): *"every other upstream block
that *answers* the key (… disk drives and floppies, printers, speakers …)"*. The orchestrator's
dispatch named the disk drive and the floppy explicitly; the generic brief's "Choosing the slice"
section describes the already-shipped asking half of 0.2.3.

**Why it fits the tier (`deep`).** A disk drive is block-entity behaviour: the same
`computercraft:peripheral` key this crate owns, answered by a real upstream block. No new crate,
machine category or shared `[api]` crate — that gap stays **`blocked(r9-shared-crate)`** (the
2026-11-24 gate is unchanged). It reuses the existing trait, six-side lookup and 16-column terminal;
it adds no renderer and invents no content.

**Artefact rules read first** (`unzip -p` on the jar; no Java decompiled):
- `data/computercraft/lua/rom/help/drives.txt`: *"When a Disk Drive is connected,
  `peripheral.getType()` will return `"drive"`"*, with the eleven methods
  `isDiskPresent, getDiskLabel, setDiskLabel, hasData, getMountPath, hasAudio, getAudioTitle,
  playAudio, stopAudio, ejectDisk, getDiskID` in that order and the `disk`/`disk_eject` events.
- `rom/help/disk.txt`: the `disk` API mirrors the same eleven calls.
- `blockstates/disk_drive.json`: `facing` (4) × `state` (`empty`/`full`/`invalid`) = 12 variants,
  with `disk_drive_empty`/`_full`/`_invalid` models over `minecraft:block/orientable`.
- `recipe/disk_drive.json`: shaped `###/#R#/#R#` over stone and `c:dusts/redstone` (26.3 →
  `minecraft:redstone`); `recipe/disk.json` is a custom `computercraft:disk` serializer, and the
  coloured `disk_1`..`disk_16` recipes are shapeless redstone + paper + dye → `computercraft:disk`.
- `loot_table/blocks/disk_drive.json`: self-drop; `tags/item/disks.json`: `computercraft:disk`
  plus the not-ported `treasure_disk`.

**What it adds**

| Area | 0.2.4 | 0.2.5 |
|---|---|---|
| Answering blocks | the probe + the two monitors | + the jar's `computercraft:disk_drive`, answering `computercraft:peripheral` |
| The shared type | `computercraft:harness` / `computercraft:monitor` | `computercraft:drive` (upstream's plain `"drive"`, namespaced like the probe) |
| Method list | the probe's two / the monitor's 17 | the artefact's 11, in `rom/help/drives.txt` order |
| Answerable methods | — | `isDiskPresent` (from the jar's `state=empty\|full\|invalid`), `getDiskLabel` (nil, unlabelled), `ejectDisk` (nil); the other eight name the disk-media surface they need |
| Content | the monitor blocks' defs/models/art/recipes/loot | + 1 block def (12 variants), 3 models, 2 item models/defs, 5 generated textures, 2 recipes (drive + one floppy), self-drop loot, the `disks` item tag, lang and creative-tab entries |
| Pure module | `peripheral.rs` + `monitor.rs` | + `drive.rs`: membership, path, the shared type, the exact method list, the presence answers and the 16-column wrap |

**Deviations recorded (deliberate):** the type is namespaced `computercraft:drive`; `isDiskPresent`
reads the jar's own `state` property (the presence signal the artefact itself carries) rather than a
GUI inventory, so "inserting a floppy" is `/setblock …[state=full]` — the physical menu eject and
the media/audio methods are later gaps (`blocked(lua-disk-media)`), as the monitors' colour terminal
is; the floppy is one `computercraft:disk` item (the 16 dyed colour variants and the custom
`computercraft:disk` recipe serializer are collapsed to the artefact's first shapeless recipe, with
one generated label colour); the one-block terminal's 16-column wrap and the three identical drive
models (one generated slot-face) are unchanged.

**Red first (verbatim, `../_shared/evidence/computercraft/red-0.2.5-disk-drive.log`).** The six new
rules were written with `todo!()` bodies:

```
---- drive::tests::the_disk_drive_is_a_member_and_a_vanilla_block_is_not stdout ----
thread '…' panicked at src/drive.rs:43:5:
not yet implemented: the disk drive family membership
---- drive::tests::the_drive_answers_the_jar_type stdout ----
thread '…' panicked at src/drive.rs:64:9:
not yet implemented: a disk drive's presence flag
---- drive::tests::the_jar_type_and_path_line_up stdout ----
thread '…' panicked at src/drive.rs:49:5:
not yet implemented: the disk drive path
---- drive::tests::the_method_list_is_the_artefacts stdout ----
thread '…' panicked at src/drive.rs:64:9:
not yet implemented: a disk drive's presence flag
---- drive::tests::the_presence_methods_answer_and_the_media_methods_name_their_gap stdout ----
thread '…' panicked at src/drive.rs:64:9:
not yet implemented: a disk drive's presence flag
---- drive::tests::the_type_wraps_at_the_one_block_terminals_width stdout ----
thread '…' panicked at src/drive.rs:91:5:
not yet implemented: the sixteen-column wrap of the drive type
test result: FAILED. 83 passed; 6 failed; 0 ignored; 0 measured; 0 filtered out
```

Green: **89 tests** (43 `runtime`, 9 `peripheral`, 14 `commands`, 7 `screen`, 4 `family`, 6
`monitor`, **6 `drive`**), clippy `-D warnings` 0, `fmt --check` clean.

**Coverage of the disk-drive family**

| family | state | how |
|---|---|---|
| `disk_drive` block + item + blockstate (12 variants) | **tested** | placed at the computer's right with `state=empty`, read back, `state=full` accepted; mined in survival, dropped itself |
| the floppy `disk` item | **tested** | given in game, and crafted from redstone + paper + black dye with every ingredient consumed |
| the drive recipe | **tested** | crafted in a real table: one `computercraft:disk_drive`, ingredients consumed |
| the self-drop loot | **tested** | the drive mined in survival dropped exactly one of itself |
| `computercraft:disks` | **tested** | `data/computercraft/tags/item/disks.json` declares the tag; e2e gives the `computercraft:disk` member, the `treasure_disk` member is not ported |
| the shared peripheral type | **tested** | prints the exact `computercraft:dr\|ive` wrap; a stone neighbour prints exactly `nil` |
| the artefact's 11 method names | **tested** | unit test against `rom/help/drives.txt`'s list |
| `isDiskPresent` | **tested** | in game: `false` at `state=empty`, `true` at `state=full` (floppy inserted) |
| `getDiskLabel` / `ejectDisk` | **tested** | unit tests: nil answers (unlabelled disk / no returned value) |
| the 8 media/audio methods | **blocked(lua-disk-media)** | named and refused with a Lua error; need the disk-media, fs and audio surface |
| `disk` / `disk_eject` events | **not ported** | no event queue in the subset |
| the 16 dyed disk variants and the custom recipe serializer | **not ported** | one item and the artefact's first shapeless recipe; one generated label colour |

**In game** (`../_shared/evidence/computercraft-e2e/e2e-launcher.log`, `--offscreen`, The End arena
at x=200 on a stone floor, one SDK package at `0a875da`; the launcher build logged
`Compiling computercraft (1 of 1)` at 0.2.5, so the binary carries this package):

```
   both monitors, the drive and the floppy exist; an unregistered jar id is refused
   disk_drive -> {"count": 1, "item": "computercraft:disk_drive", "slot": 200}
   disk -> {"count": 1, "item": "computercraft:disk", "slot": 200}
   computercraft:disk_drive: broke; 0 on the ground, 1 picked up
   getType('right') on computercraft:disk_drive: computercraft:dr|ive
   computercraft:disk_drive answers the exact sixteen-column-wrapped type (computercraft:dr|ive)
   getType on a stone neighbour beside a drive: nil
   isDiskPresent with no floppy: false
   isDiskPresent after a floppy is inserted: true
   computercraft:disk_drive: isDiskPresent false empty, true at state=full
PASS: … (+ EXIT:0)
```

The assertion is the parsed `lines` field of `/computercraft screen <pos>` — the exact two wrapped
lines `computercraft:dr|ive`, not a substring. The differential is the **plain stone** neighbour on
`left`, asserted to be there before the call and read back again, printing exactly `nil`.
`SELFTEST=disk-drive` inverts the drive assertion and ends
`FAIL: getType('right') on computercraft:disk_drive: expected [nil], got [computercraft:dr|ive]`
+ `EXIT:1` (`e2e-launcher-selftest-disk-drive.log`). The six older counterfactuals keep their own
`EXIT:1`: control `GAME=$CONTROL_GAME`, `SELFTEST=1`, `2`, `3`, `peripheral-api`.
`check-e2e-logs.py computercraft-e2e --strict` → `logs=7 ok=7 missing-exit=0 bad-exit=0`.

**Delivered package 0.2.5:** **77,661 B**, sha256
`f5774e6de6de3b4f491202d5b713fc077dc646a4e8c7aee338a68b7ac92a16ef`, 88 entries, no packed
`Cargo.lock`; two builds `cmp`-identical. The CCPL art is regenerated (`tools/gen_textures.py
--check`: 20 textures; `tools/gen_monitor_states.py --check`: 3 blockstates).

### Changelog for the update (append to the 0.2.4 record)

> Changes in 0.2.5 — **the disk drive and the floppy disk**: `computercraft:disk_drive` now answers
> this package's `computercraft:peripheral` capability with the one type the artefact documents
> (`peripheral.getType()` returns a drive, never a computer or monitor variant) and its exact eleven
> method names from `rom/help/drives.txt`; `isDiskPresent` reads the jar's own `state=empty|full`
> signal, so a floppy inserted makes it answer true. The `computercraft:disk` item, the drive's
> shaped recipe and the floppy's shapeless recipe, self-drop loot, the `disks` tag and generated
> slot-face/label art ship with the package. A new pure `src/drive.rs` holds the type, the exact
> method list, the presence answers and the 16-column wrap; its six rules were watched failing first.
> `runtime.rs` is unchanged (`42f0952a…3e21`). The shared `[api]` crate stays `blocked(r9-shared-crate)`;
> the drive's media/audio methods and events and the monitors' colour terminal are recorded gaps.
> Still pinned to `0a875da` / `e59da90`.

## Slice 6 (0.2.6) — the speaker

**The gap line it comes from** (`## Gaps`, "Peripherals and the world"): *"every other upstream block
that *answers* the key (… printers, speakers, the lectern, the cables …)"*. The orchestrator's
dispatch named the speaker from 0.2.5's `## Slice 12 (0.2.12) — the event queue (`os.pullEvent`)

**The gap line it comes from** (§"Slice 11", "the modem network" coverage row): *"`modem_message`
**as an event** into a running program — **blocked(no-event-queue)**: the subset has no
`os.pullEvent`; the line is written by the router, not delivered to a program."* The prior gate
(`../_shared/evidence/computercraft/repin-11cd443/event-queue-gate-2026-12-09.md`) refused three
shapes — poll-then-continue, re-run-from-the-top with duplicated side effects, and a cooperative
budget loop — and named deterministic replay as its third honest route minus the VM rewrite.
This slice takes that route, with the gate answered in the design:

| Prior objection | This slice |
|---|---|
| Poll-then-continue fakes upstream's blocking | **Not done.** `pullEvent` with no matching queued event suspends the run (`runtime::Outcome::Awaiting`); it does not return and does not run on |
| Re-run-from-the-top duplicates side effects | Each resume rebuilds the terminal from scratch (the tick already created a fresh `Terminal`), so the deterministic prefix reproduces exactly; output is a projection of the run, not an append log |
| No serialisable continuation | The continuation is deterministic replay: the event queue is the program's only stateful input and the interpreter is deterministic (no time, no randomness), so re-running the chunk with the same event prefix reaches the same suspended call with the same scopes |

**Bounding (the brief's stop condition, stated): a per-tick resume plus the per-run step
budget.** A waiting program whose queue has gained no matching event does not run at all
(`events::ready_to_run`); a run that happens is bounded by `RUN_STEP_LIMIT` as every other run
is. A `pullEvent` that never receives therefore cannot wedge the server tick. Recorded
deviation: a program whose pre-pull behaviour depended on world state changing between ticks
could diverge on replay; the subset cannot express one (world access is a pure capability read,
there is no time/random), so the observable is equivalent for every program this runtime accepts.

**What it adds**

| Area | 0.2.11 | 0.2.12 |
|---|---|---|
| Pure module | — | `src/events.rs`: `Event`, `modem_message` (channel, reply channel, message, distance), `pull` (first match at/after a cursor; non-matching events stay queued), `ready_to_run`, `enqueue` bounded at `MAX_EVENTS` = 64 (oldest dropped past the bound); 4 tests |
| The interpreter | one value per call | `os.pullEvent([filter])` as a multiple return (`local t,c,r,m = …` binds name + arguments; a single-value context takes the name), `runtime::Outcome::Done` / `Awaiting{filter,cursor}`, `run_events_with`; an internal `Abort::Suspend` carries the suspension out of nested evaluation; 4 tests |
| The computer | program/buffer/running/powered | + the queue (`Events`), the suspension (`Waiting` 0/1/2, `WaitFilter`, `WaitCursor`) in its saved compound; the tick runs only when powered and (not waiting, or `ready_to_run`); load/run/power-on clear the queue and the suspension |
| The router | writes the `modem_message` line | always enqueues the event; writes the 0.2.11 line only when no program is waiting, so a hearing program shows exactly what it printed |
| The e2e | phases A–U, G | + phase V (below) and `SELFTEST=event` |

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.12-events.log`).**
The four `events` rules were written with `todo!()` bodies and the four `runtime` tests against
`run_events_with`/`Outcome`, which did not exist; the run failed at compile time (`EXIT:101`):

```
error[E0425]: cannot find type `Outcome` in this scope
error[E0425]: cannot find function `run_events_with` in this scope
error: could not compile `computercraft` (lib test) due to 7 previous errors
```

Green: **136 tests** (128 before + 4 `events` + 4 `runtime`), clippy `-D warnings` 0,
`fmt --check` clean (`sdk-fmt-test-clippy.log`: FMT/CLIPPY/TEST exits all 0).

**Coverage of the event queue**

| family | state | how |
|---|---|---|
| `modem_message` **as an event** into a running program | **tested** | phase V: receiver loaded with `local t,c,r,m = os.pullEvent('modem_message') print(c, m)`, suspended with an empty terminal, resumed after `modemsend` printing exactly `65536<TAB>hello`; the third computer kept its boot lines |
| suspension does not wedge the tick / run on | **tested** | unit: no matching event ⇒ `Awaiting`, no further prints; in game: the suspended receiver's screen stays empty across ticks until the send |
| replay reproduces the prefix once | **tested** | unit: `print("before")` before the pull appears exactly once on the resumed run; a second pull with no second event suspends again at cursor 1 |
| a filterless pull takes the next event | **tested** | unit: `local e = os.pullEvent() print(e)` → `modem_message` |
| the queue bound | **tested** | unit: 66 enqueues keep the newest 64 |
| `rednet` | **not ported** | queued behind this slice; it needs the event queue (now present) and tables/coroutines |
| other event kinds (`timer`, `char`, `key`, monitor/turtle events) | **not ported** | no source produces them at this pin; `pullEvent('timer')` simply suspends |
| events queued while no program waits | **tested** (0.2.11 behaviour kept) | the router still writes the `modem_message` line when nothing is waiting (phase T) |

**In game** (`../_shared/evidence/computercraft/e2e-default.log` and
`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`, `--offscreen`, The End arena,
one SDK package at `11cd443`; launcher build `Compiling computercraft (1 of 1)`, `0.2.12`):

```
== V: the event queue — a suspended program hears the modem network ==
  receiver reopened 65536: Modem channel 65536 opened; open: [65536].
  the suspended receiver prints nothing yet: 
  receiver suspended at os.pullEvent('modem_message') with an empty terminal
  modemsend: Packet sent on channel 65536: 1 receiver(s): 213,101,-6 at 3.00 blocks. (receiver screen after the send: 65536<TAB>hello)
  the resumed receiver's pullEvent print: 65536<TAB>hello
  the third computer heard no event (still boot lines): CraftOS 1.9|no ROM: see|/computercraft
PASS: … (+ EXIT:0)
```

Phase V polls the receiver's **screen**, not the chat: the router's reply lags the send (it
scans the wireless radius), and the first phase-V run failed on a stale phase-U
`no receivers` chat line while the receiver had in fact resumed — the screen assertion is the
same one either way, and it is the brief's. `SELFTEST=event` inverts the resumed print and ends
`FAIL: the resumed receiver's pullEvent print: expected [65536<TAB>goodbye], got [65536<TAB>hello] …`
+ `EXIT:1` (`e2e-selftest-event.log`). The default leg re-proves every earlier phase (A–U, G);
the eleven older `SELFTEST` legs were **not** re-run at 0.2.12 — their logs in the evidence
folder are the 0.2.11 ones and are not claimed as 0.2.12 runs. No screenshot leg was run (the
claim has no rendered output to inspect: `--offscreen` chat/screen readouts only), so no visual
check is claimed.

**Delivered package 0.2.12:** **140,918 B**, sha256
`c98a50194e864e2fe4f0159a2fdeab8a66a9e27593f04575f3eb54ddbe4e4aa6`, 183 entries, no packed
`Cargo.lock`; two builds `cmp`-identical. `check` exit 0
(`computercraft 0.2.12 (native-mod, format native-1/11cd443…/e59da909…, for 26.3)`) and
`fits --build 11cd443…` exit 0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin's
channel — the 0.2.11 key-mismatch note no longer applies to this run).

### Changelog for the update (append to the 0.2.11 record)

> Changes in 0.2.12 — **the event queue**. A running program can now call
> `os.pullEvent('modem_message')`: it suspends, the router queues the packet's event instead of
> writing the terminal line, and the next tick resumes the program by deterministic replay so
> `local t,c,r,m = os.pullEvent('modem_message') print(c, m)` prints the channel and message.
> The queue (bounded at 64 events) and the suspension live in the computer's saved compound; a
> waiting program whose queue has not grown does not run, so an unanswered pull cannot wedge
> the tick. A program that is not waiting keeps 0.2.11's router-written line. Still not ported:
> `rednet`, other event kinds, tables/coroutines. Complete CCPL source inside the package.

## Next slice

**Family:** **`rednet`** — named groups of computers exchanging messages over the modem
network. **Gap line:** verbatim from this slice's table, §"Slice 12": *"`rednet` | **not ported**
| queued behind this slice; it needs the event queue (now present) and tables/coroutines."*

**Why it fits the tier (`deep`):** it is further runtime and block-entity behaviour behind the
existing computer and modem network — a `rednet.open(side)`/`send`/`receive` surface over the
queue this slice delivered, not new content. The gate to run first is the tables gap:
`rednet.receive()` upstream answers `senderId, message, distance` (all capturable by the
multiple-return this slice added) and `rednet.lookup` answers a table, which the subset cannot
hold; either scope the slice to open/send/receive with the tab-separated deviation the
peripheral builtins already use, or stop `blocked(no-tables)` naming it.

**In-game assertion:** load on the receiver
`local s,m = rednet.receive() print(s, m)` (behind whatever open call the gate settles),
`modemsend`/`rednet.send` from the sender, and require the receiver's `/computercraft screen`
`lines` to be exactly `<senderId><TAB>hello` after the next tick — with `SELFTEST=rednet`
inverting it to `EXIT:1`. Keep cable-graph wired routing queued behind it.

## Verification (evidence in `../_shared/evidence/computercraft/`)

**Current — 0.2.12, 140,918 B, sha256 `c98a50194e864e2fe4f0159a2fdeab8a66a9e27593f04575f3eb54ddbe4e4aa6`, 183 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Gate logs and the two verdict logs
are in `../_shared/evidence/computercraft/repin-11cd443/`: `sdk-fmt-test-clippy.log` (fmt 0,
**136 passed, 0 failed**, clippy `-D warnings` 0), `sdk-check.log`/`sdk-fits.log` (`computercraft
0.2.12 (native-mod, format native-1/11cd4438f…/e59da909…, for 26.3)`, 140 918 bytes, check exit 0,
`fits` exit 0 `11cd443  made for` with `HORIZON_SDK_BASE` at the pin channel), `sdk-build.log`
(two builds `cmp`-identical), `launcher-build.log` (`Compiling computercraft (1 of 1)`),
`red-0.2.12-events.log` (the red run), and `e2e-default.log` / `e2e-selftest-event.log`; the
default leg re-proves phases A-U/V/G. The eleven older `SELFTEST` legs in the evidence folder
are the 0.2.11 runs (not re-run at 0.2.12); `check-e2e-logs.py computercraft --strict` ->
`logs=17 ok=17` (both evidence copies counted).

**Previous — 0.2.10, 118,329 B, sha256 `66a9babd4c424…5d698`, 181 entries.** All at the pin
`0a875da91dbb0fdcb7ba8c42c11341aa229af51a` / mixins `e59da909…`; every current log is stamped with
that sha and size. `fmt --check` exit 0; clippy `-D warnings` exit 0, 0 warnings; `cargo test
--offline` **113 passed; 0 failed** (`sdk-test.log`, regenerated after the final build), the seven
new modem rules seen failing first (`red-0.2.10-modem.log`); two `rm -f Cargo.lock` builds
`cmp`-identical; `check` exit 0 (`computercraft 0.2.10 (native-mod, format
native-1/0a875da91…/e59da909…, for 26.3)`, 118 329 bytes);
`fits --build 0a875da91dbb0fdcb7ba8c42c11341aa229af51a` → `0a875da  made for` exit 0 and
`--build 0b14f8acfd97fa2c750e42795249dcc981178ca4` → `0b14f8a  fits` exit 0 (both full 40-hex shas);
`verify-sdk-package.py computercraft` **1/1** (`package matches the tree`, R9, no lock, 113 tests,
clippy, fmt, check, both fits, skills gate — `verify-sdk-package.log`); game `Compiling computercraft
(1 of 1)` and eleven e2e legs, `--strict` `logs=11 ok=11`. A content defect was caught in game: the
two shapeless conversion recipes first used the jar's object-ingredient dialect, which 26.3 rejects;
they were rewritten with plain id strings and both conversions craft in the final leg. Tool trap
worked around again: `remote-slot.sh pull_port` blanks local in-port `*.log` files after every
forwarded run, so all ladder logs were captured under `~/.cache/cc-0.2.10-logs/` (outside the port)
and installed into evidence after the last remote call; the cwd-agnostic wrapper
`d=$(pwd); [ -f Cargo.toml ] || d=ports/computercraft` kept the forwarded runs working without
`BUILD_LOCAL=1`, and Rust forwarded to `AdLf-PC` throughout.

**Previous — 0.2.9, 97,118 B, sha256 `9d966482…3864`, 125 entries.** All at the pin
`0a875da91dbb0fdcb7ba8c42c11341aa229af51a` / mixins `e59da909…`; every current log is stamped with
that sha and size. `fmt --check` exit 0; clippy `-D warnings` exit 0, 0 warnings; `cargo test
--offline` **106 passed; 0 failed** (`sdk-test.log`, regenerated after the final build), the new
type rule seen failing first (`red-0.2.9-relay.log`); two `rm -f Cargo.lock` builds `cmp`-identical;
`check` exit 0 (`computercraft 0.2.9 (native-mod, format native-1/0a875da91…/e59da909…, for 26.3)`,
97 118 bytes); `fits --build 0a875da91dbb0fdcb7ba8c42c11341aa229af51a` → `0a875da  made for` exit 0
and `--build 0b14f8acfd97fa2c750e42795249dcc981178ca4` → `0b14f8a  fits` exit 0 (the short shas
answer 404 from the releases API, so both runs use the full 40-hex sha);
`verify-sdk-package.py computercraft` **1/1** (`package matches the tree`, R9, no lock, 106 tests,
clippy, check, both fits, skills gate — `verify-sdk-package.log`); game `Compiling computercraft (1
of 1)` and ten e2e legs, `--strict` `logs=10 ok=10`. The 0.2.8 logs were superseded in place; the
0.2.5 logs remain in `retired-0.2.5/` and the 0.2.5 game legs in `computercraft-e2e/retired-0.2.5/`.
Tool trap worked around this slice: `remote-slot.sh pull_port` overwrites local evidence `*.log`
files with the far box's copies after every forwarded run, so each ladder log was captured under
`ports/computercraft/.relay-logs/` (synced back, not the evidence directory) and every game log
outside the port, then installed into evidence *after* the last remote call. The first forwarded
test attempt used `cd ports/computercraft` and failed with `cd: …: No such file or directory` —
the forwarder already `cd`s into the port on the far box; the cwd-agnostic wrapper
`d=$(pwd); [ -f Cargo.toml ] || d=ports/computercraft` fixed it without `BUILD_LOCAL=1`.

The table below is the **0.2.3 record** (59,985 B, `0eab52fc…dfe2`, 51 entries, 77 tests), kept as
written; `VALIDATION.md` §0 / §0.5 / §0.7 / §0.8 / §0.9 are the historical 0.2.3 / 0.2.4 / 0.2.6 /
0.2.7 / 0.2.8 ladders and **§0.10 is the current 0.2.9 one**.

| Step | Command | Result |
|---|---|---|
| Format | `cargo fmt --check` | **exit 0** (`sdk-fmt.log`) |
| Lints | `cargo clippy --all-targets --offline -- -D warnings` | **exit 0**, 0 warnings (`sdk-clippy.log`) |
| Unit tests | `cargo test --offline` | **77 passed; 0 failed** (`sdk-test.log`): 43 `runtime` (`sha256 42f0952a…3e21`) + 9 `peripheral` + 14 `commands` + 7 `screen` + 4 `family`; TDD: 17 of them failed with `not yet implemented` first (`red-0.2.3-peripheral.log`) |
| Package | `cargo horizon-mod build` | **exit 0**, `SDK 0a875da … Built ./target/horizon-mod/computercraft.hmod`; **two builds `cmp`-identical** |
| Registry check | `cargo horizon-mod check computercraft.hmod` | **exit 0**: `computercraft 0.2.3 (native-mod, format native-1/0a875da91…/e59da909…, for 26.3)`, 59 985 bytes, sha256 `0eab52fc…dfe2`, unsigned (`sdk-check.log`) |
| Fits (pin) | `cargo horizon-mod fits computercraft.hmod --build 0a875da` | **exit 0**: `CC: Tweaked: 0a875da  made for` (`sdk-fits.log`) — a tautology, kept as the record |
| Fits (other build) | `cargo horizon-mod fits computercraft.hmod --build 0b14f8a` | **exit 0**: `CC: Tweaked: 0b14f8a  fits` (`sdk-fits-other.log`) — the real gate |
| Package verifier | `python3 ports/tools/verify-sdk-package.py computercraft` | **1/1**: package, `runtime.rs` byte-identical in the archive, no packed `Cargo.lock` (51 entries), 77 tests, clippy 0, check, fits, skills gate (`verify-sdk-package.log`) |
| In game | `ports/tools/launcher-game.sh build computercraft` (`Compiling computercraft (1 of 1)`) + a leased `tools/e2e.sh` | **PASS + EXIT:0** (`computercraft-e2e/e2e-launcher.log`); control `GAME=$CONTROL_GAME` **FAIL + EXIT:1**; `SELFTEST=1` (the peripheral assertion inverted) **FAIL + EXIT:1**; `SELFTEST=2` (recipes) and `SELFTEST=3` (slice 2's terminal) **FAIL + EXIT:1**; `check-e2e-logs.py computercraft-e2e --strict` → **logs=5 ok=5** |

Retired-format evidence (kept, still valid for the `.hnmod` build it describes;
the old crate's own `unit-tests.log` was replaced by this migration's run):
`ladder-check.log`, `ladder-test.log`, `e2e-default.log`, `e2e-embedded.log`,
`e2e-selftest.log`, `visual.log` and the two screenshots, plus the whole old
tree in `retired-hnmod/` (see `../_shared/evidence/computercraft/README.md`).
The 0.2.2 logs are in `retired-0.2.3/` and the 0.2.2 game legs in
`../_shared/evidence/computercraft-e2e/retired-0.2.2/`.

Deliverable: **`computercraft.hmod`** (59,985 B, 51 entries, SHA-256
`0eab52fc8434915257eb5c74c1a9d853c41d429311f85139c4ac49fb5fcfdfe2`) holding
`horizon-mod.toml`, `Cargo.toml`, `LICENSE`, `LICENSE-NOTICE.md`, `README.md`,
`uses.json`, `assets/computercraft/**` (27 files, 11 of them generated textures),
`data/computercraft/**` (12 files) and
`src/{lib,family,peripheral,runtime,commands,screen}.rs`. No `Cargo.lock` is
packed.

### Changelog for the resubmission (supersedes #788 and the 0.2.2 update)

> Supersedes #788, closed because Horizon retired `.hnmod` (#17992), and the
> 0.2.2 update (PR #1166). Changes in 0.2.3 — **the peripheral surface**: a
> `Peripheral` trait and this package's own `computercraft:peripheral`
> capability key, the six-side neighbour lookup a placed computer performs
> against its neighbours (`LevelRef::capability`), and
> `peripheral.getType`/`getNames`/`call` in the Lua subset — which now accepts a
> call as an expression and a dotted callee, so `print(peripheral.call('right',
> 'getType'))` runs. A probe block (`computercraft:peripheral_harness`, its own
> generated texture, not craftable) answers the key so the path is proved in
> game; `/computercraft run <pos> <program>` joins the four usages. `runtime.rs`
> gained calls-as-expressions and the three builtins (new sha
> `42f0952a…3e21`); the lexer, precedence and `print` are unchanged. Still
> pinned to `0a875da` / `e59da90`.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices
