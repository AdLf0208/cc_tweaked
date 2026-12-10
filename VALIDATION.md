# computercraft — validation ladder evidence

All commands ran through `ports/tools/build-slot.sh` (one lease per line unless
noted), `CARGO_INCREMENTAL=0`, no `--target-dir`, at the campaign pin:
nightly **`0a875da91dbb0fdcb7ba8c42c11341aa229af51a`** / mixins
**`e59da9094f0c2fdda6c627fe9eff22dec6a906f0`**. Raw logs:
`../_shared/evidence/computercraft/`, game legs
`../_shared/evidence/computercraft-e2e/`. Every log line is stamped with the
package sha256 and size it ran against.

**Current package: 0.2.9 — 97,118 B, sha256
`9d96648230bdd431ef0d1be5c8d3de0c65ff0cbe19545cbc6f2510f82ff43864`.**
Sections 0, 0.5, 0.6, 0.7, 0.8 and 0.9 and 1–4 below are **historical records** (0.2.3 / 0.2.4 /
0.2.5 / 0.2.6 / 0.2.7 / 0.2.8 / 0.2.2), kept as written; section **0.10** is the current slice
(0.2.9, 106 tests, 125 entries).

## 0. Slice 3 (0.2.3) — the peripheral surface

```
$ cargo fmt --check                                              # sdk-fmt.log
fmt_exit=0

$ cargo clippy --all-targets --offline -- -D warnings             # sdk-clippy.log
clippy_exit=0

$ cargo test --offline                                            # sdk-test.log
test result: ok. 77 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out
test_exit=0
```

77 tests = 43 `runtime` (31 before + 12 for calls-as-expressions and the three
peripheral builtins) + 9 `peripheral` (the side geometry, the key, the probe) +
14 `commands` (13 + `run <pos> <program>`) + 7 `screen` + 4 `family`. **Red
first** — the new tests were written against `todo!()` bodies and the run showed
`test result: FAILED. 57 passed; 17 failed`, each with
`not yet implemented: …` (`../_shared/evidence/computercraft/red-0.2.3-peripheral.log`).

```
$ cargo horizon-mod build                                         # two runs, cmp
SDK 0a875da (build 0a875da91dbb0fdcb7ba8c42c11341aa229af51a) in ./.horizon/sdk
Built ./target/horizon-mod/computercraft.hmod
0eab52fc8434915257eb5c74c1a9d853c41d429311f85139c4ac49fb5fcfdfe2  (both builds, cmp identical)

$ cargo horizon-mod check computercraft.hmod                      # sdk-check.log
computercraft 0.2.3 (native-mod, format native-1/0a875da91…/e59da909…, for 26.3)
  59985 bytes, SHA-256 0eab52fc8434915257eb5c74c1a9d853c41d429311f85139c4ac49fb5fcfdfe2, unsigned
check_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0a875da       # sdk-fits.log
CC: Tweaked:
0a875da  made for
fits_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0b14f8a       # sdk-fits-other.log
CC: Tweaked:
0b14f8a  fits
fits_exit=0
```

51 entries, **no packed `Cargo.lock`**. The game legs (launcher build logged
`Compiling computercraft (1 of 1)` at 0.2.3, so the binary carries this package):

| leg | log | verdict |
|---|---|---|
| modded | `computercraft-e2e/e2e-launcher.log` | `PASS` + `EXIT:0` |
| control (`GAME=$CONTROL_GAME`) | `e2e-launcher-control.log` | `FAIL: the package did not provide computercraft:computer_normal` + `EXIT:1` |
| `SELFTEST=1` (the slice's pair) | `e2e-launcher-selftest.log` | `FAIL: peripheral.call('right','getType'): expected [nil], got [computercraft:ha\|rness]` + `EXIT:1` |
| `SELFTEST=2` (recipes) | `e2e-launcher-selftest2.log` | `FAIL: selftest: the correct pattern made a result…` + `EXIT:1` |
| `SELFTEST=3` (slice 2's terminal) | `e2e-launcher-selftest3.log` | `FAIL: selftest advanced terminal…` + `EXIT:1` |

`python3 ports/tools/check-e2e-logs.py computercraft-e2e --strict` →
`logs=5 ok=5 missing-exit=0 bad-exit=0`. `verify-sdk-package.py computercraft` →
**1/1** (`verify-sdk-package.log`: package, `runtime.rs` byte-identical, no lock,
77 tests, clippy 0, check, fits, skills gate).

One harness change is recorded: the leg's scratch home now honours `E2E_TMP`
(`~/.cache/...`) instead of `/tmp/opencode`, because the 7.5 GB `/tmp` tmpfs hit
100 % mid-run on 2026-11-21 and the game exited **3** with `No space left on
device` before opening its socket (two legs lost; the log shows `EXIT:3`).

## 0.5. Slice 4 (0.2.4) — the two monitor blocks

```
$ cargo fmt --check                                              # sdk-fmt.log
fmt_exit=0

$ cargo clippy --all-targets --offline -- -D warnings             # sdk-clippy.log
clippy_exit=0

$ cargo test --offline                                            # sdk-test.log
test result: ok. 83 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out
test_exit=0
```

83 tests = 77 from 0.2.3 + **6 new `monitor`** rules. Red first: the six bodies were `todo!()` and
the run showed `test result: FAILED. 0 passed; 6 failed; 77 filtered out`, each with
`not yet implemented: …` (`red-0.2.4-monitor.log`). The artefact's monitor rules were read from the
jar's `rom/help/monitors.txt` and `rom/programs/monitor.lua` before any edit; the CCPL art is
**regenerated** (`tools/gen_textures.py --check`, 15 textures, 0 upstream bytes).

```
$ cargo horizon-mod build                                         # two runs, cmp
SDK 0a875da (build 0a875da91dbb0fdcb7ba8c42c11341aa229af51a) in ./.horizon/sdk
Built ./target/horizon-mod/computercraft.hmod
  (both builds cmp-identical; sha and size in notes.md §Slice 4)

$ cargo horizon-mod check computercraft.hmod                      # sdk-check.log
computercraft 0.2.4 (native-mod, format native-1/0a875da91…/e59da909…, for 26.3)
check_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0a875da       # sdk-fits.log
CC: Tweaked:
0a875da  made for
fits_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0b14f8a       # sdk-fits-other.log
CC: Tweaked:
0b14f8a  fits
fits_exit=0
```

Both `fits` legs were run with `HORIZON_SDK_BASE=ports/_shared/sdk` and the **full 40-hex sha**
(`--build 0a875da91dbb0fdcb7ba8c42c11341aa229af51a` and `0b14f8acfd97fa2c750e42795249dcc981178ca4`):
the short form resolves through `api.github.com`, which currently answers **404** here; the signed
SDK assets are cached in `ports/_shared/sdk/sdk-<sha>/`, so both results are computed from real
assets, not guessed. `verify-sdk-package.py computercraft` → **1/1** (`package matches the tree`,
R9 tables/SDK-only dep/no lock, 83 tests, clippy, check, fits, skills gate).

| leg | log | verdict |
|---|---|---|
| modded | `computercraft-e2e/e2e-launcher.log` | `PASS` + `EXIT:0` |
| control (`GAME=$CONTROL_GAME`) | `e2e-launcher-control.log` | `FAIL: the package did not provide computercraft:computer_normal` + `EXIT:1` |
| `SELFTEST=1` (harness, 0.2.3's pair) | `e2e-launcher-selftest.log` | `FAIL: peripheral.call('right','getType'): expected [nil]…` + `EXIT:1` |
| `SELFTEST=2` (recipes) | `e2e-launcher-selftest2.log` | `FAIL: the recipe phase failed` + `EXIT:1` |
| `SELFTEST=3` (slice 2's terminal) | `e2e-launcher-selftest3.log` | `FAIL: selftest advanced terminal…` + `EXIT:1` |
| `SELFTEST=peripheral-api` (the monitor pair) | `e2e-launcher-selftest-peripheral-api.log` | `FAIL: getType('right') on computercraft:monitor_normal: expected [nil], got [computercraft:mo|nitor]` + `EXIT:1` |

`python3 ports/tools/check-e2e-logs.py computercraft-e2e --strict` →
`logs=6 ok=6 missing-exit=0 bad-exit=0`. The launcher build logged
`Compiling computercraft (1 of 1)` at 0.2.4, so the binary carries this package. The harness still
honours `E2E_TMP` under `~/.cache`, never `/tmp`. `tools/gen_textures.py --check` (15 textures) and
`tools/gen_monitor_states.py --check` (2 blockstates) both exit 0: **zero jar-derived asset bytes**.

## 0.6. Slice 5 (0.2.5) — the disk drive and the floppy disk

```
$ cargo fmt --check                                              # sdk-fmt.log
fmt_exit=0

$ cargo clippy --all-targets --offline -- -D warnings             # sdk-clippy.log
clippy_exit=0

$ cargo test --offline                                            # sdk-test.log
test result: ok. 89 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out
test_exit=0
```

89 tests = 83 from 0.2.4 + **6 new `drive`** rules. Red first: the six bodies were `todo!()` and
the run showed `test result: FAILED. 83 passed; 6 failed`, each with `not yet implemented: …`
(`red-0.2.5-disk-drive.log`). The artefact's drive rules were read from the jar's
`rom/help/drives.txt` and the disk-drive blockstate/recipes before any edit; the CCPL art is
**regenerated** (`tools/gen_textures.py --check`, 20 textures; `tools/gen_monitor_states.py
--check`, 3 blockstates; zero upstream bytes).

```
$ cargo horizon-mod build                                         # two runs, cmp
SDK 0a875da ... Built ./target/horizon-mod/computercraft.hmod
  77661 bytes, SHA-256 f5774e6de6de3b4f491202d5b713fc077dc646a4e8c7aee338a68b7ac92a16ef
  (both builds cmp-identical, rm -f Cargo.lock before each)

$ cargo horizon-mod check computercraft.hmod                      # sdk-check.log
computercraft 0.2.5 (native-mod, format native-1/0a875da91…/e59da909…, for 26.3)
  77661 bytes, SHA-256 f5774e6de6de3b4f491202d5b713fc077dc646a4e8c7aee338a68b7ac92a16ef
check_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0a875da       # sdk-fits.log
CC: Tweaked:
0a875da  made for
fits_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0b14f8a       # sdk-fits-other.log
CC: Tweaked:
0b14f8a  fits
fits_exit=0
```

Both `fits` legs used the cached SDK and the full 40-hex sha; the releases API answers 404 here.
`verify-sdk-package.py computercraft` → **1/1** (`package matches the tree`, R9 SDK-only dep/no
lock/88 entries, 89 tests, clippy, check, fits, skills gate).

| leg | log | verdict |
|---|---|---|
| modded | `computercraft-e2e/e2e-launcher.log` | `PASS` + `EXIT:0` |
| control (`GAME=$CONTROL_GAME`) | `e2e-launcher-control.log` | `FAIL: the package did not provide computercraft:computer_normal` + `EXIT:1` |
| `SELFTEST=1` (harness, 0.2.3's pair) | `e2e-launcher-selftest.log` | `FAIL: peripheral.call('right','getType')…` + `EXIT:1` |
| `SELFTEST=2` (recipes) | `e2e-launcher-selftest2.log` | `FAIL: the recipe phase failed` + `EXIT:1` |
| `SELFTEST=3` (slice 2's terminal) | `e2e-launcher-selftest3.log` | `FAIL: selftest advanced terminal…` + `EXIT:1` |
| `SELFTEST=peripheral-api` (monitor pair) | `e2e-launcher-selftest-peripheral-api.log` | `FAIL: getType('right') on computercraft:monitor_normal…` + `EXIT:1` |
| `SELFTEST=disk-drive` (the drive pair) | `e2e-launcher-selftest-disk-drive.log` | `FAIL: getType('right') on computercraft:disk_drive: expected [nil], got [computercraft:dr|ive]` + `EXIT:1` |

`python3 ports/tools/check-e2e-logs.py computercraft-e2e --strict` →
`logs=7 ok=7 missing-exit=0 bad-exit=0`. The launcher build logged `Compiling computercraft (1 of
1)` at 0.2.5, so the binary carries this package. The harness honours `E2E_TMP` under `~/.cache`,
never `/tmp`.

## 0.7. Slice 6 (0.2.6) — the speaker

```
$ cargo fmt --check                                              # sdk-fmt.log
fmt_exit=0

$ cargo clippy --all-targets --offline -- -D warnings             # sdk-clippy.log
clippy_exit=0

$ cargo test --offline                                            # sdk-test.log
test result: ok. 95 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out
tests_exit=0
```

95 tests = 89 from 0.2.5 + **6 new `speaker`** rules. Red first: the six bodies were `todo!()` and
the run showed `test result: FAILED. 0 passed; 6 failed; 89 filtered out`, each with
`not yet implemented: …` (`red-0.2.6-speaker.log`). The artefact's speaker rules were read from
`rom/help/speakers.txt`, the `SpeakerPeripheral` class (`javap`: volume default 1.0, clamp 0–3) and
the blockstate/recipe/loot tables before any edit; the CCPL art is **regenerated**
(`tools/gen_textures.py --check`, 23 textures; `tools/gen_monitor_states.py --check`, 3 blockstates;
zero upstream bytes).

```
$ cargo horizon-mod build                                         # two runs, cmp
SDK 0a875da ... Built ./target/horizon-mod/computercraft.hmod
  84300 bytes, SHA-256 ad371a3ec0b1444635f557268afbd5d8ff2e1b53d6014cc4efb013eaaea409ba
  (both builds cmp-identical, rm -f Cargo.lock before each)

$ cargo horizon-mod check computercraft.hmod                      # sdk-check.log
computercraft 0.2.6 (native-mod, format native-1/0a875da91…/e59da909…, for 26.3)
  84300 bytes, SHA-256 ad371a3ec0b1444635f557268afbd5d8ff2e1b53d6014cc4efb013eaaea409ba
check_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0a875da91dbb0fdcb7ba8c42c11341aa229af51a
CC: Tweaked: 0a875da  made for
fits_exit=0                                                       # sdk-fits.log

$ cargo horizon-mod fits computercraft.hmod --build 0b14f8acfd97fa2c750e42795249dcc981178ca4
CC: Tweaked: 0b14f8a  fits
fits_exit=0                                                       # sdk-fits-other.log
```

Both `fits` legs use the full 40-hex sha because the short ids answer 404 from the releases API.
`verify-sdk-package.py computercraft` → **1/1** (`package matches the tree`, R9 SDK-only dep/no
lock/99 entries, 95 tests, clippy, check, fits, skills gate).

| leg | log | verdict |
|---|---|---|
| modded | `computercraft-e2e/e2e-launcher.log` | `PASS` + `EXIT:0` |
| control (`GAME=$CONTROL_GAME`) | `e2e-launcher-control.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=1` (harness, 0.2.3's pair) | `e2e-launcher-selftest.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=2` (recipes) | `e2e-launcher-selftest2.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=3` (slice 2's terminal) | `e2e-launcher-selftest3.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=peripheral-api` (monitor pair) | `e2e-launcher-selftest-peripheral-api.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=disk-drive` (the drive pair) | `e2e-launcher-selftest-disk-drive.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=speaker` (the speaker pair) | `e2e-launcher-selftest-speaker.log` | `FAIL: getType('right') on computercraft:speaker: expected [nil], got [computercraft:sp|eaker]` + `EXIT:1` |

`python3 ports/tools/check-e2e-logs.py computercraft-e2e --strict` →
`logs=8 ok=8 missing-exit=0 bad-exit=0`. The launcher build logged `Compiling computercraft (1 of
1)` at 0.2.6, so the binary carries this package. The harness honours `E2E_TMP` under `~/.cache`,
never `/tmp`.

## 0.8. Slice 7 (0.2.7) — the speaker correction

```
$ cargo fmt --check                                              # sdk-fmt.log
fmt_exit=0

$ cargo clippy --all-targets --offline -- -D warnings             # sdk-clippy.log
clippy_exit=0

$ cargo test --offline                                            # sdk-test.log
test result: ok. 94 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out
tests_exit=0
```

94 tests = 89 from 0.2.5 + **5 `speaker`** rules (the two rules asserting the invented volume
surface were removed). Red first: the new artefact-surface rule was written against the still-0.2.6
implementation and failed with
`the artefact's speaker answers no methods at this pin` (`red-0.2.7-speaker-correction.log`,
`6 passed; 1 failed`). The artefact method list was re-read from `rom/help/speakers.txt` and
`javap -p SpeakerPeripheral.class`: `getType`, `playNote`, `playSound`, `playAudio`, `stop` — no
`getVolume`/`setVolume`.

```
$ cargo horizon-mod build        # two runs, cmp; rm -f Cargo.lock before each
  83562 bytes, SHA-256 a94653a554ecc4b732771f83b9856756ce06988ce48648e9133d130ed02020c3
  (both builds cmp-identical)

$ cargo horizon-mod check computercraft.hmod                      # sdk-check.log
computercraft 0.2.7 (native-mod, format native-1/0a875da91…/e59da909…, for 26.3)
  83562 bytes, SHA-256 a94653a554ecc4b732771f83b9856756ce06988ce48648e9133d130ed02020c3
check_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0a875da91dbb0fdcb7ba8c42c11341aa229af51a
CC: Tweaked: 0a875da  made for                                    # sdk-fits.log, fits_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0b14f8acfd97fa2c750e42795249dcc981178ca4
CC: Tweaked: 0b14f8a  fits                                        # sdk-fits-other.log, fits_exit=0
```

Both `fits` legs use the full 40-hex sha (the short ids answer 404 from the releases API).
`verify-sdk-package.py computercraft` → **1/1** (`package matches the tree`, R9 SDK-only dep/no
lock/99 entries, 94 tests, clippy, check, fits, skills gate).

| leg | log | verdict |
|---|---|---|
| modded | `computercraft-e2e/e2e-launcher.log` | `PASS` + `EXIT:0` |
| control (`GAME=$CONTROL_GAME`) | `e2e-launcher-control.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=1` | `e2e-launcher-selftest.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=2` | `e2e-launcher-selftest2.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=3` | `e2e-launcher-selftest3.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=peripheral-api` | `e2e-launcher-selftest-peripheral-api.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=disk-drive` | `e2e-launcher-selftest-disk-drive.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=speaker` | `e2e-launcher-selftest-speaker.log` | `FAIL: getType('right') … expected [nil], got [computercraft:sp\|eaker]` + `EXIT:1` |

`python3 ports/tools/check-e2e-logs.py computercraft-e2e --strict` →
`logs=8 ok=8 missing-exit=0 bad-exit=0`. The launcher build logged `Compiling computercraft (1 of
1)` at 0.2.7, so the binary carries this package. The modded leg's parsed speaker lines are
`computercraft:sp|eaker` (type), `nil` (stone neighbour) and the exact unknown-method wrap
`error: line 1: a|ttempt to call a| nil value (meth|od 'getVolume' o|f computercraft:|speaker)` —
not the superseded `1`. The harness honours `E2E_TMP` under `~/.cache`, never `/tmp`.

Log-capture trap found this slice: `remote-slot.sh pull_port` overwrites local evidence `*.log`
with the far box's stale copies after every forwarded run, so every ladder/game log was captured
outside the pulled evidence directory and installed there after the last remote call.

## 0.9. Slice 8 (0.2.8) — the printer

```
$ cargo fmt --check                                              # sdk-fmt.log
fmt_exit=0

$ cargo clippy --all-targets --offline -- -D warnings             # sdk-clippy.log
clippy_exit=0

$ cargo test --offline                                            # sdk-test.log
test result: ok. 100 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out
tests_exit=0
```

100 tests = 94 from 0.2.7 + **6 new `printer`** rules. Red first: the six bodies were `todo!()` and
the run showed `test result: FAILED. 97 passed; 3 failed`, including
`the_printer_answers_the_jar_type` → `not yet implemented: the printer answers the jar's type`
(`red-0.2.8-printer.log`). The artefact method list was re-read first from `rom/help/printers.txt`
and `javap -p PrinterPeripheral.class`: only `getType` is answerable here; the nine ink/paper/page
methods are `blocked(lua-item-surface)`, and `startPrint`/`getPaper` are absent from the artefact.
The CCPL art is regenerated (`tools/gen_textures.py --check`, 29 textures;
`tools/gen_monitor_states.py --check`, 4 blockstates; zero upstream bytes).

```
$ cargo horizon-mod build        # two runs, cmp; rm -f Cargo.lock before each
   91652 bytes, SHA-256 c98590f9f82208385e75cade9c3813e383ac753df95fb7517b2beeff4e44ee20
   (both builds cmp-identical)

$ cargo horizon-mod check computercraft.hmod                      # sdk-check.log
computercraft 0.2.8 (native-mod, format native-1/0a875da91…/e59da909…, for 26.3)
  91652 bytes, SHA-256 c98590f9f82208385e75cade9c3813e383ac753df95fb7517b2beeff4e44ee20
check_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0a875da91dbb0fdcb7ba8c42c11341aa229af51a
CC: Tweaked: 0a875da  made for                                    # sdk-fits.log, fits_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0b14f8acfd97fa2c750e42795249dcc981178ca4
CC: Tweaked: 0b14f8a  fits                                        # sdk-fits-other.log, fits_exit=0
```

Both `fits` legs use the full 40-hex sha (the short ids answer 404 from the releases API).
`verify-sdk-package.py computercraft` → **1/1** (`package matches the tree`, R9 SDK-only dep/no
lock/116 entries, 100 tests, clippy, check, fits, skills gate).

| leg | log | verdict |
|---|---|---|
| modded | `computercraft-e2e/e2e-launcher.log` | `PASS` + `EXIT:0` |
| control (`GAME=$CONTROL_GAME`) | `e2e-launcher-control.log` | `FAIL: the package did not provide computercraft:computer_normal` + `EXIT:1` |
| `SELFTEST=1` | `e2e-launcher-selftest.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=2` (recipes) | `e2e-launcher-selftest2.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=3` (slice 2's terminal) | `e2e-launcher-selftest3.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=peripheral-api` | `e2e-launcher-selftest-peripheral-api.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=disk-drive` | `e2e-launcher-selftest-disk-drive.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=speaker` | `e2e-launcher-selftest-speaker.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=printer` | `e2e-launcher-selftest-printer.log` | `FAIL: getType('right') on computercraft:printer: expected [nil], got [computercraft:pr\|inter]` + `EXIT:1` |

`python3 ports/tools/check-e2e-logs.py computercraft-e2e --strict` →
`logs=9 ok=9 missing-exit=0 bad-exit=0`. The launcher build logged `Compiling computercraft (1 of
1)` at 0.2.8, so the binary carries this package. The modded leg's parsed printer lines are
`computercraft:pr|inter` (type) and `nil` (stone neighbour), with both tray booleans accepted and
read back; the harness honours `E2E_TMP` under `~/.cache`, never `/tmp`.

Two tool traps were handled: the shared launcher `.build.lock` was held by another port's
native-build, so this job blocked on that process and retried in the same turn; and the
`remote-slot.sh pull_port` overwrite was avoided by capturing every ladder/game log outside the
pulled evidence directory and installing it after the last remote call. A harness defect was also
fixed (no package change): `ctl block` orders state properties alphabetically, so the printer's
expected read-back strings are `[bottom=…,facing=…,top=…]`.

## 0.10. Slice 9 (0.2.9) — the redstone relay

```
$ cargo fmt --check                                              # sdk-fmt.log
fmt_exit=0

$ cargo clippy --all-targets --offline -- -D warnings             # sdk-clippy.log
clippy_exit=0

$ cargo test --offline                                            # sdk-test.log (regenerated after the final build)
test result: ok. 106 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out
tests_exit=0
```

106 tests = 100 from 0.2.8 + **6 new `relay`** rules. Red first: the six bodies were `todo!()` and
the run showed `test result: FAILED. 101 passed; 5 failed`, including
`relay::tests::the_relay_answers_the_jar_type` → `not yet implemented: the relay answers the jar's type`
(`red-0.2.9-relay.log`). The artefact gate was read first (`javap -p -c RedstoneRelayPeripheral.class`
and `javap -p -v RedstoneMethods.class`, no Java decompiled into the port): `getType()` returns the
literal `redstone_relay`, and the thirteen inherited redstone method names all take a `ComputerSide`
the shared handler is never told, so all are `blocked(no-computer-side-redstone-access)`. Full gate
evidence: `../_shared/evidence/computercraft/redstone-relay-gate-2026-11-25.md`. The CCPL art is
**regenerated** (`tools/gen_textures.py --check`, 32 textures; `tools/gen_monitor_states.py --check`,
5 blockstates; zero upstream bytes).

```
$ cargo horizon-mod build        # two runs, cmp; rm -f Cargo.lock before each
   97118 bytes, SHA-256 9d96648230bdd431ef0d1be5c8d3de0c65ff0cbe19545cbc6f2510f82ff43864
   (both builds cmp-identical)

$ cargo horizon-mod check computercraft.hmod                      # sdk-check.log
computercraft 0.2.9 (native-mod, format native-1/0a875da91…/e59da909…, for 26.3)
  97118 bytes, SHA-256 9d96648230bdd431ef0d1be5c8d3de0c65ff0cbe19545cbc6f2510f82ff43864
check_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0a875da91dbb0fdcb7ba8c42c11341aa229af51a
CC: Tweaked: 0a875da  made for                                    # sdk-fits.log, fits_pin_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0b14f8acfd97fa2c750e42795249dcc981178ca4
CC: Tweaked: 0b14f8a  fits                                        # sdk-fits-other.log, fits_other_exit=0
```

Both `fits` legs use the full 40-hex sha (the short ids answer 404 from the releases API).
`verify-sdk-package.py computercraft` → **1/1** (`package matches the tree`, R9 SDK-only dep/no
lock/125 entries, 106 tests, clippy, check, both fits, skills gate).

| leg | log | verdict |
|---|---|---|
| modded | `computercraft-e2e/e2e-launcher.log` | `PASS` + `EXIT:0` |
| control (`GAME=$CONTROL_GAME`) | `e2e-launcher-control.log` | `FAIL: the package did not provide computercraft:computer_normal` + `EXIT:1` |
| `SELFTEST=1` | `e2e-launcher-selftest.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=2` (recipes) | `e2e-launcher-selftest2.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=3` (slice 2's terminal) | `e2e-launcher-selftest3.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=peripheral-api` (monitor pair) | `e2e-launcher-selftest-peripheral-api.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=disk-drive` | `e2e-launcher-selftest-disk-drive.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=speaker` | `e2e-launcher-selftest-speaker.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=printer` | `e2e-launcher-selftest-printer.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=relay` (the relay pair) | `e2e-launcher-selftest-relay.log` | `FAIL: getType('right') on computercraft:redstone_relay: expected [nil], got [computercraft:re\|dstone_relay]` + `EXIT:1` |

`python3 ports/tools/check-e2e-logs.py computercraft-e2e --strict` →
`logs=10 ok=10 missing-exit=0 bad-exit=0`. The launcher build logged `Compiling computercraft (1 of
1)` at 0.2.9, so the binary carries this package. The modded leg's parsed relay lines are
`computercraft:re|dstone_relay` (type), `nil` (stone neighbour) and a one-of-itself survival drop;
the harness honours `E2E_TMP` under `~/.cache`, never `/tmp`. The relay's jar recipe is dropped, not
carried: its centre is `computercraft:wired_modem`, a later family this port does not have.

## 0.11. Slice 10 (0.2.10) — the modem family

```
$ cargo fmt --check                                              # sdk-clippy.log
FMT_CHECK_EXIT:0

$ cargo clippy --all-targets --offline -- -D warnings             # sdk-clippy.log
CLIPPY_EXIT:0

$ cargo test --offline                                            # sdk-test.log (regenerated after the final build)
test result: ok. 113 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:0
```

113 tests = 106 from 0.2.9 + **7 new `modem`** rules. Red first: the seven bodies were `todo!()`
and the run showed `test result: FAILED. 0 passed; 7 failed; 106 filtered out`, including
`modem::tests::the_modem_answers_the_jar_type` → `not yet implemented: a modem handler`
(`red-0.2.10-modem.log`). The artefact gate was read first (`javap -p -c ModemPeripheral.class`,
`javap -p/-v` on the wired/wireless subclasses and `CableModemVariant`, plus `rom/help/modems.txt`,
the four blockstates and the seven recipes, no Java decompiled into the port): `getType()` returns
the literal `modem`; `isWireless` is the one honest answer; the five channel/network methods need a
`PacketNetwork`, per-computer channel state and the `modem_message` event queue, so all are
`blocked(no-modem-network-events)`. Full gate evidence: `FINDINGS.md` §11. The CCPL art is
**regenerated** (`tools/gen_textures.py --check`, 48 textures; `tools/gen_modem_states.py --check`,
14 blockstates; zero upstream bytes).

```
$ cargo horizon-mod build        # two runs, cmp; rm -f Cargo.lock before each
   118329 bytes, SHA-256 66a9babd4c424e2fe3348d30821601e78c9821eb3b73a9bdbfe0611b01d5d698
   (both builds cmp-identical)

$ cargo horizon-mod check computercraft.hmod                      # sdk-check.log
computercraft 0.2.10 (native-mod, format native-1/0a875da91…/e59da909…, for 26.3)
  118329 bytes, SHA-256 66a9babd4c424e2fe3348d30821601e78c9821eb3b73a9bdbfe0611b01d5d698
CHECK_EXIT:0

$ cargo horizon-mod fits computercraft.hmod --build 0a875da91dbb0fdcb7ba8c42c11341aa229af51a
CC: Tweaked: 0a875da  made for                                    # sdk-fits.log, FITS_PIN_EXIT:0

$ cargo horizon-mod fits computercraft.hmod --build 0b14f8acfd97fa2c750e42795249dcc981178ca4
CC: Tweaked: 0b14f8a  fits                                        # sdk-fits-other.log, FITS_OTHER_EXIT:0
```

Both `fits` legs use the full 40-hex sha (the short ids answer 404 from the releases API).
`verify-sdk-package.py computercraft` → **1/1** (`package matches the tree`, R9 SDK-only dep/no
lock/181 entries, 113 tests, clippy, check, both fits, skills gate — `verify-sdk-package.log`).
Rust steps forwarded to `AdLf-PC` for every ladder leg; no `BUILD_LOCAL=1` was used.

| leg | log | verdict |
|---|---|---|
| modded | `computercraft-e2e/e2e-launcher.log` | `PASS` + `EXIT:0` |
| control (`GAME=$CONTROL_GAME`) | `e2e-launcher-control.log` | `FAIL: the package did not provide computercraft:computer_normal` + `EXIT:1` |
| `SELFTEST=1` | `e2e-launcher-selftest.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=2` (recipes) | `e2e-launcher-selftest2.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=3` (slice 2's terminal) | `e2e-launcher-selftest3.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=peripheral-api` | `e2e-launcher-selftest-peripheral-api.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=disk-drive` | `e2e-launcher-selftest-disk-drive.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=speaker` | `e2e-launcher-selftest-speaker.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=printer` | `e2e-launcher-selftest-printer.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=relay` | `e2e-launcher-selftest-relay.log` | `FAIL` + `EXIT:1` |
| `SELFTEST=modem` (the modem pair) | `e2e-launcher-selftest-modem.log` | `FAIL: getType('right') on computercraft:wireless_modem_normal: expected [nil], got [computercraft:mo\|dem]` + `EXIT:1` |

`python3 ports/tools/check-e2e-logs.py computercraft-e2e --strict` →
`logs=11 ok=11 missing-exit=0 bad-exit=0`. The launcher build logged `Compiling computercraft (1 of
1)` at 0.2.10, so the binary carries this package. The modded leg's parsed modem lines are
`computercraft:mo|dem` (type), `true`/`false` (`isWireless`), `nil` (an idle cable and the stone
neighbour); all sixteen recipes craft with their ingredients consumed, including the revisited
relay recipe. `E2E_TMP` stays under `~/.cache`, never `/tmp`. Ladder logs were captured outside the
port (`~/.cache/cc-0.2.10-logs/`) because `remote-slot.sh pull_port` blanks in-port `*.log` files on
every forwarded run, then installed into evidence after the last remote call.

## 1. The port's own crate (`cargo`) — the 0.2.2 record

```
$ cargo fmt --check                                              # sdk-fmt.log
fmt_exit=0

$ cargo clippy --all-targets --offline -- -D warnings             # sdk-clippy.log
Finished `dev` profile [unoptimized + debuginfo] target(s)
clippy_exit=0

$ cargo test --offline                                            # sdk-test.log
running 56 tests
test result: ok. 56 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out
```

- **31 of the 56 are `runtime`'s**, on `src/runtime.rs`
  (`sha256 e11eebb6af48ba51b118ee23c638a8b837f96cccafc2a348b4d135d7e160a017`, the
  same file in the tree and in the archive: `verify-sdk-package` compares them).
  It is the retired `.hnmod` file (`7f9465ab…`) plus 0.2.1's `MAX_STRING_BYTES`
  budget and its test.
- **6 new (`family`) + 1 new `commands`** in slice 2, plus the four `commands`
  tests the `screen_json(block, …)` signature touched. TDD: the bodies were
  `todo!()` first and the run showed
  `test result: FAILED. 47 passed; 9 failed`, each with
  `not yet implemented: …` — quoted verbatim in
  `../_shared/evidence/computercraft/red-0.2.2-family-readout.log`; the run
  above is the green one.

## 2. The package

```
$ cargo horizon-mod build                                         # two runs, cmp
SDK 0a875da (build 0a875da91dbb0fdcb7ba8c42c11341aa229af51a) in ./.horizon/sdk
Built ./target/horizon-mod/computercraft.hmod
e364023e7be61bcc142f79ea7084aaa7b07f935ebb2c118a9fe517e764304c3d  (both builds)

$ cargo horizon-mod check computercraft.hmod                      # sdk-check.log
computercraft 0.2.2 (native-mod, format native-1/0a875da91dbb0fdcb7ba8c42c11341aa229af51a/e59da9094f0c2fdda6c627fe9eff22dec6a906f0, for 26.3)
  47938 bytes, SHA-256 e364023e7be61bcc142f79ea7084aaa7b07f935ebb2c118a9fe517e764304c3d, unsigned
  native source: unsandboxed; not executed by the registry check. …
check_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0a875da       # sdk-fits.log
CC: Tweaked:
0a875da  made for
fits_exit=0

$ cargo horizon-mod fits computercraft.hmod --build 0b14f8a       # sdk-fits-other.log
CC: Tweaked:
0b14f8a  fits
fits_exit=0
```

The first `fits` line is the **tautology** (`--build` equals the package's own
pin, so the comparison is skipped); the second is the real gate. 44 entries:
`horizon-mod.toml`, `Cargo.toml`, `LICENSE`, `LICENSE-NOTICE.md`, `README.md`,
`uses.json`, `assets/computercraft/**` (23), `data/computercraft/**` (10),
`src/{lib,family,runtime,commands,screen}.rs` — and **no `Cargo.lock`**
(`rm -f Cargo.lock` before each build).

Reproducibility: two builds `cmp` → identical bytes; the zip's entry timestamps
are normalised to 1980-01-01. The documentation travels **inside** the package
(`README.md`, `LICENSE`, `LICENSE-NOTICE.md`), so editing any of them changes the
hash and needs a repackage — the 0.2.2 hash above is after the final README and
licence-notice edits.

## 3. Game runs (launcher-built game, leased)

```
$ ports/tools/launcher-game.sh build computercraft     # Compiling computercraft (1 of 1)
$ eval "$(ports/tools/launcher-game.sh env computercraft)"
$ build-slot.sh run --job W1-computercraft --port ports/computercraft --step e2e -- \
      bash ports/computercraft/tools/e2e.sh
PASS: all three computers (normal, advanced, command) … 
EXIT:0
```

- **modded leg**: `computercraft-e2e/e2e-launcher.log` → `PASS` + `EXIT:0`;
  every phase asserts a parsed `ctl` value (see `notes.md` §"Slice 2" for the
  transcript). `--offscreen`, because the recipe phase opens a crafting-table
  menu.
- **control leg**: the same command with `GAME=$CONTROL_GAME` (the same Nightly
  without the package) → `FAIL: the package did not provide
  computercraft:computer_normal` + `EXIT:1` — the differential that the ids and
  the behaviour come from this package.
- **selftest**: `SELFTEST=1` inverts the advanced computer's terminal assertion →
  `FAIL: selftest advanced terminal: expected [selftest], got [CraftOS 1.9|no
  ROM: see|/computercraft]` + `EXIT:1` — the counterfactual that the assertion
  can fail.
- `python3 ports/tools/check-e2e-logs.py computercraft-e2e --strict` →
  `logs=3 ok=3 … exit 0`.

`tools/visual.sh` (the screenshot leg) still targets the retired `.hnmod` build
and was not re-run; the two screenshots in `../_shared/evidence/computercraft/`
are from 0.1.0 and are labelled as such.

## 4. Gates

```
$ python3 ports/tools/verify-sdk-package.py computercraft      # 1/1
  ok   package  47938 B sha256 e364023e…
  ok   runtime byte-identical  (tree == archive)
  ok   no packed Cargo.lock  44 entries
  ok   tests  56 passed, 0 failed  (sdk-test.log)
  ok   clippy  0 warning(s)  (sdk-clippy.log)
  ok   check  sdk-check.log
  ok   fits  sdk-fits.log
  ok   skills gate  PASS

$ python3 ports/tools/check-skills.py --notes ports/computercraft
```

`python3 ports/tools/upstream_ready.py computercraft --copyleft` is **not**
expected to pass from this job: `NEEDS_GRANT` in `ports/tools/upstream_ready.py`
lists `LGPL/GPL/AGPL/MPL/EUPL` but not `CCPL` (a one-line tool fix in an
orchestrator-owned file), and the ledger row is the orchestrator's to record.
Both are reported in the hand-back.
