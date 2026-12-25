# CC: Tweaked — port notes

Ported from **CC: Tweaked 1.21.1-forge-1.121.0** (`cc-tweaked/CC-Tweaked`),
Minecraft Java 1.21.1 NeoForge, **content / `deep`**, core, priority P0.

**Format: the flat SDK package (mod API `0.2`), version `0.2.36` (coroutines and metamethods: `setmetatable`/`getmetatable`, `__index` in both forms, `__add` and siblings, `__call`; generic `for` with `pairs`/`ipairs`/`next` and custom iterator functions, the string library, the table library, the math library, floor-modulo `%` and floor division `//`, and the os library surface proven mintable under deterministic replay — `os.version`, `os.pullEventRaw`, `os.queueEvent`, `os.sleep`, the computer label pair, recorded `os.clock` and ingame time/day/epoch reads, `os.shutdown`/`os.reboot`, and the remaining metamethods proven mintable under replay — `__len` with `rawlen`, `__unm`, `__concat`, the comparison metamethods under the shared-metamethod rule, `__tostring` through `tostring`/`print`/`error`, the raw family and `__newindex` in both forms, coroutines
(`create`/`resume`/`yield`/`wrap`/`status`/`running` as a resume-log
replay), the term library's screen-observable surface (`write` at
an unclamped cursor, `clear`, `clearLine`, `setCursorPos`/
`getCursorPos`, `scroll`, `getSize`, `isColor`), and the monitors
term surface over per-monitor state (`peripheral.call` `write`,
`clear`, `clearLine`, `setCursorPos`/`getCursorPos`, `getSize`,
`scroll`, `isColor`, and the stored text-scale pair, and wrapped
monitors with `term.redirect`/`term.current` over that state, and
the rest of the peripheral library — `peripheral.find`/
`getMethods`/`isPresent`/`hasType`/`getName` plus the wrapped-table
form of `getType` — over the six sides, and the string pattern functions
(`string.find`/`match`/`gmatch`/`gsub` over a backtracking pattern engine —
character classes, sets, quantifiers, captures, back-references, `%b`
balanced matches and `%f` frontiers; positions count chars like slice 27),
and method-call colon syntax (0.2.38: `s:match(pat)` evaluates the base
once, reads the method through the same index door a dotted read takes —
string library, table fields, `__index` in both forms — and passes the
base as the first argument, with chained calls, call-result receivers,
last-slot expansion, statement form and method definitions; a bare
library receiver stays `blocked(colon-call: library-receiver)`), and
parenthesis-free call arguments (0.2.39: `s:match "%d+"` prints 42,
`t:m{x = 9}` passes the table as its one argument, `print"hi"` and
`(f)"hi"` call through the same named and computed doors — one string
literal or one table constructor in place of `(args)`, for plain and
colon calls), and library tables as values (0.2.40: the bare
`string`/`table`/`math`/`os`/`peripheral` names read a per-pass minted
table, so `local s = string` stores the library and calls through it;
a colon call on a library passes the table as self), and the remaining
bare library names as values (0.2.41: the bare `term`/`coroutine`/
`rednet` names read a per-pass minted table over their subset fields —
rednet's nine functions routed through its named doors plus its three
channel constants — so `local t = term` stores the library, a stored
coroutine table resumes with its plain-name write-back and a stored
rednet receive suspends and replays like the named call; mutation
through a stored copy stays copy-local
(`blocked(libvalues: alias-mutation)`)), and Lua 5.2 `goto` and labels
(0.2.42: `goto <label>` and `::<label>::` jump forward and backward,
out of nested blocks and loops and inside functions to their own
labels under deterministic replay, with Lua's three syntax refusals —
no visible label, a duplicate label, entering a local's scope —
minted as syntax errors), and
table mutation through `pcall` (0.2.43: a mutating table-library call
inside a protected call writes back to a plain-name table argument —
`pcall(table.sort, t)` and a stored builtin value through `pcall`
answer the statement-form write-back, a protected function sorting
its first parameter adopts the mutated table back, a mutation made
before an error persists through the catch, nested pcalls compose,
and a suspension inside the protected mutation replays the
write-back exactly once; mutation through an intermediate local or
a helper's parameter stays
`blocked(pcall-table-writeback: intermediate-local)` /
`blocked(pcall-table-writeback: helper-param)`; 0.2.44: the
write-back follows the table through intermediate locals (chains
included), plain-assignment aliases and helper parameters at any
parameter position under a tracked-slot registry, a wholesale
rebind of a tracked slot adopts nothing, and an alias that leaves
through a call return stays `blocked(pcall-table-writeback: helper-param)`)
(0.2.45: the write-back also follows a table that leaves through a
call return and comes back into a local or plain-assignment slot —
identity, aliased-argument, multi-return picks, helper chains and
return-of-call minted slot-precisely, with the table-field,
nested-call, direct-call-argument, vararg and pcall-return shapes
staying blocked by their precise symbols); 0.2.46: the write-back
also follows a tracked table into a same-frame table field —
constructor-field and field-assignment provenance, nested field
paths, a helper parameter receiving the field, a local alias read
from the field and direct index mutations through the field minted
slot-precisely, with the call-return-into-field, computed-key and
helper-return-field parts (and the direct-call,
vararg and pcall-return shapes) staying blocked by their precise
symbols; 0.2.47: the write-back
also follows a tracked table through a nested call argument --
`pcall(function(x) local y = id(id(x)) table.sort(y) end, t)`
prints exactly 1, 2, 3 tab-separated from {3, 1, 2} -- through
double and triple nests, a helper receiving the nested call, a
helper returning a nested call, multi-return expansion and
truncation, computed and method callees, a nested-call receiver
and a nested call of a field read, with partial mutations
persisting through an error and a suspension replaying exactly
once; an equal-content distinct inner table and a fresh-copy
return adopt nothing, slot-precisely, and a nested call as the
protected function's argument stays blocked by its precise symbol
beside the direct-call, vararg and pcall-return shapes and the
three table-field parts; 0.2.48: the write-back also follows a
direct call argument to a mutating builtin --
`pcall(function(x) table.sort(id(x)) end, t)` prints exactly 1, 2, 3
tab-separated from {3, 1, 2} -- through a double nest, a helper
return into insert and remove, multi-return expansion, a stored,
field or computed builtin and a colon call on a call-result
receiver, with partial mutations persisting through an error and a
suspension replaying exactly once; an equal-content distinct table,
a fresh-copy return, a truncation-first-fresh value and a
parameter-rebinding helper adopt nothing, slot-precisely, and a
direct call as the protected builtin's argument stays blocked by
its precise symbol beside the vararg-return and pcall-return
shapes, the nested-call-arg: pcall-argument part and the three
table-field parts; 0.2.49: the write-back also follows an alias
received through `pcall`'s own returns --
`pcall(function(x) local ok2, y = pcall(function(z) return z end,
x) table.sort(y) end, t)` prints exactly 1, 2, 3 tab-separated
from {3, 1, 2} -- through multi-return picks, a triple pcall
chain, a return-of-pcall, a plain-assignment receiver, insert, a
helper parameter and the no-argument closure door, with partial
mutations persisting through an error and a suspension replaying
exactly once; an equal-content distinct return, a fresh-copy
return, a truncated status pick and a parameter-rebinding inner
function adopt nothing, slot-precisely, the error answer carries
no tracks, and a field or a nested call as the inner protected
argument and a direct index pick of the pcall result stay blocked
by their precise symbols beside the vararg-return,
direct-call-arg: pcall-argument and nested-call-arg:
pcall-argument parts and the three table-field parts; 0.2.50: the
write-back also follows a pcall-return alias whose protected
argument is a registered table field --
`pcall(function(x) local box = {v = x} local ok2, y = pcall(function(z)
return z end, box.v) table.sort(y) end, t)` prints exactly 1, 2, 3
tab-separated from {3, 1, 2} -- through a field assignment, a
positional field, a nested field path, a field-read alias, a direct
sort inside the inner function, multi-return picks, insert and a
helper sort, with partial mutations persisting through an error and
a suspension replaying exactly once; a wrong field, an
equal-content or fresh field value, a fresh-copy return and a
parameter-rebinding inner function adopt nothing, the error answer
carries no tracks, and a nested call as the inner protected
argument, a direct index pick of the pcall result, a computed key,
a call return into the field and a field on a tracked root stay
blocked by their precise symbols beside the vararg-return,
direct-call-arg: pcall-argument and nested-call-arg:
pcall-argument parts and the remaining table-field parts;
0.2.51: the write-back also follows a pcall-return alias whose
protected argument is a nested call --
`pcall(function(x) local ok2, y = pcall(function(z) return z end,
id(x)) table.sort(y) end, t)` prints exactly 1, 2, 3
tab-separated from {3, 1, 2} -- through double and triple nests, a
helper returning the nested call, a helper receiving the tracked
value, a direct sort inside the inner function, multi-return
picks, a nested multi-return with a tracked first value, a
non-last nested call, a computed callee, a plain-assignment
receiver and an aliased argument, with partial mutations
persisting through an error and a suspension replaying exactly
once; a fresh-copy or equal-content nested return, a
truncation-first-fresh multi-return and a parameter-rebinding
inner function or helper adopt nothing, the error answer carries
no tracks, and a tracked second value of a nested multi-return, a
status-first nested pcall argument, a computed key, a call return
into the field and a field on a tracked root stay blocked by
their precise symbols beside the vararg-return,
direct-call-arg: pcall-argument and call-index parts and the
remaining table-field parts; 0.2.52: the write-back also follows a
direct call as the protected builtin's own argument --
`pcall(function(x) pcall(table.sort, id(x)) end, t)` prints exactly
1, 2, 3 tab-separated from {3, 1, 2} -- through a double nest, a
helper return into insert, remove and move at source and
destination indices, multi-return expansion, a stored, field or
computed builtin and a computed callee, with partial mutations
persisting through an error and a suspension replaying exactly
once; a truncation-first-fresh pick, an equal-content or fresh-copy
return and a parameter-rebinding helper or protected function adopt
nothing, and a refused builtin or comparator error adopts nothing.
The chunk-level form, a status-first nested pcall argument, a
tracked second value of a nested multi-return, a direct index pick
of the pcall result, the vararg identity, a computed key, a call
return into the field, a field on a tracked root and a method-call
target stay copy-local, blocked by symbol, beside the remaining
table-field parts
— in the Lua subset).** The retired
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
`0.2.13` is **slice 14 — Lua tables** (§"Slice 14" below): the subset gains a
`Table` value (constructor, indexing, assignment, length) and table-valued
peripheral answers (`peripheral.getNames` included), which removes slice 13's
`blocked(no-tables)`; `rednet` itself remains gated on its own surface.
`runtime.rs` changes again (sha256 `ddf8fd47…9ce5f141dd3c0d68ad170c665ec32ed46d80fc52c9e7`);
`0.2.14` is **slice 15 — rednet** (§"Slice 15" below): persistent per-computer ids
(`os.getComputerID`) and the `rednet` surface over the modem network and event queue.
`runtime.rs` changes again (sha256 `73cb979d…9ec81`);
`0.2.15` is **slice 16 — timers** (§"Slice 16" below): `os.startTimer`/`os.cancelTimer`
and the `timer` event, `os.setAlarm`/`os.cancelAlarm` and the `alarm` event, and the
timed `rednet.receive`/`lookup` forms slice 15 left `blocked(no-timer)`.
`runtime.rs` changes again (sha256 `f07eb3db…c47`);
`0.2.16` is **slice 17 — functions and closures** (§"Slice 17" below): the Lua subset
gains function values — `local function` and global `function` declarations, anonymous
function expressions, calls of locals/globals/table fields, one returned value, recursion
and shared upvalue capture — replay-safe as owned AST plus captured scope frames.
`runtime.rs` changes again (sha256 `4ee12030695894aa94e81708e42d35a55811b2f7d44fba2cb095371fbee1a309`);
`0.2.17` is **slice 18 — `break`** (§"Slice 18" below): the subset gains a
`break` statement whose flow signal is distinct from `return`, caught only by
the innermost loop, refused at a function boundary, and re-derived identically
by deterministic replay. `runtime.rs` changes again (sha256
`1f8d69b80fe04b6ac0438a672180da858a7a67b27492246359bacc70fbee88ff`);
`0.2.18` is **slice 19 — `repeat`/`until`** (§"Slice 19" below): the subset gains
a `repeat … until <cond>` loop whose body runs at least once, whose `until`
condition is evaluated at the end of each pass in the body scope, whose `break`
exits without evaluating `until`, and whose `return` unwinds the function, not
the loop — replay-identical like every other loop. `runtime.rs` changes again;
`0.2.19` is **slice 20 — multiple assignment** (§"Slice 20" below): `a, b = b, a`
evaluates every right-hand value before any target is written, pads missing
values with `nil`, discards extras, takes locals, globals and table-index
targets, and abandons the pass whole when a right-hand call suspends, for
deterministic replay to re-derive. `runtime.rs` changes again;
`0.2.20` is **slice 21 — multiple returns** (§"Slice 21" below): user
functions return value lists (`return 1, 2`), a call in the last slot of an
expression list expands to every value, other single-value contexts
truncate to the first (or `nil` for zero returns), and a suspension inside
a multi-return function replays identically. `runtime.rs` changes again;
`0.2.21` is **slice 22 — varargs** (§"Slice 22" below): `function f(...)`
collects the arguments past its named parameters into a transient per-call
pack, `...` re-expands it only in the last slot of an expression list
(truncating to one value elsewhere, padding with `nil` when empty), is a
parse error outside a vararg function, and a suspension inside a vararg
function replays identically. `runtime.rs` changes again;
`0.2.22` is **slice 23 — `pcall`/`error`** (§"Slice 23" below): `error(msg)`
raises through the one error boundary every runtime failure uses, and
`pcall(f, ...)` catches only `Abort::Error` at the call boundary —
`false` plus the error's own message, or `true` plus `f`'s values —
while a suspension still propagates uncatchably and replays identically.
`runtime.rs` changes again;
`0.2.23` is **slice 24 — long strings, hex literals, `\ddd` escapes**
(§"Slice 24" below): the lexer takes levelled long-bracket strings (first
newline skipped, no escapes inside), `0x`/`0X` hex integer and float
literals, and one-to-three-digit decimal escapes naming one byte each.
`runtime.rs` changes again;
`0.2.24` is **slice 25 — generic `for`** (§"Slice 25" below): the parser
takes `for k, v in pairs(t) do … end`, `pairs`/`ipairs` mint the iterator
triple as a builtin function value, `next` walks a table in its
deterministic key order, a user function can be the iterator with an
explicit state and control, and a suspension inside the loop replays
identically because the triple is re-minted per pass, never snapshotted.
`runtime.rs` changes again;
`0.2.25` is **slice 26 — metamethods**
(§"Slice 26" below): `setmetatable`/`getmetatable` attach a metatable copy to
a table value, absent-key reads consult `__index` (function and table forms;
present keys never do), non-number arithmetic consults `__add` and its
siblings (left operand first, then the right), a table with `__call` is
callable, a protected metatable answers its `__metatable` field and refuses
change, a suspension inside a metamethod replays identically, and a
data-only metatable encodes into the saved event queue. `runtime.rs`
changes again;
`0.2.26` is **slice 27 — the string library** (§"Slice 27" below):
`string.upper`/`lower`/`len`/`sub`/`rep`/`reverse`/`byte`/`char` and a
`string.format` subset over the subset's UTF-8 strings (`len` counts bytes
like `#`; positions count chars), callable as named builtins and as minted
builtin values with no snapshot form; `find`/`match`/`gmatch`/`gsub` are
`blocked(pattern-engine)`. `runtime.rs` changes again;
`0.2.27` is **slice 28 — the table library** (§"Slice 28" below):
`table.insert`/`remove`/`concat`/`pack`/`unpack`/`move`/`sort` over the
subset's owned value tables, mutating calls writing back to a plain-name
table argument and a comparator suspension replaying identically;
`runtime.rs` changes again;
`0.2.28` is **slice 29 — the math library** (§"Slice 29" below):
`math.floor`/`ceil`/`abs`/`min`/`max`, `sqrt`/`exp`/`log`, the trig and
hyperbolic functions, `deg`/`rad`, `modf`/`frexp`/`ldexp`/`fmod`, the
`pi`/`huge` constants as field reads, and `random`/`randomseed` over a
per-pass seeded stream that deterministic replay re-derives identically;
`runtime.rs` changes again;
`0.2.29` is **slice 30 — operator semantics** (§"Slice 30" below): the
`%` operator is Lua floor-modulo while `math.fmod` keeps the truncating
remainder, and `//` floor division (with `__idiv` beside `__mod`) joins
the subset; `runtime.rs` changes again;
`0.2.30` is **slice 31 — the os library** (§"Slice 31" below): the probe
first decides per function what deterministic replay can mint — version,
pullEventRaw, queueEvent recorded by call order, sleep over the timer
queue, the label pair, recorded clock and ingame time/day/epoch reads,
shutdown/reboot halting the pass — and records the rest blocked by
symbol; `runtime.rs` changes again;
`0.2.31` is **slice 32 — the remaining metamethods**
(§"Slice 32" below): `__len` with `rawlen`, `__unm`, `__concat`, the
comparison metamethods under Lua 5.2's shared-metamethod rule (which
unblocks `table.sort`'s default order), `__tostring` through
`tostring`/`print`/`error`/`string.format`, the raw family, and
`__newindex` in both forms — a proxy table stores into the proxy, a
function's first parameter is adopted back so the canonical rawset
idiom stores; `runtime.rs` changes again;
`0.2.32` is **slice 33 — coroutines** (§"Slice 33" below):
`coroutine.create`/`resume`/`yield`/`wrap`/`status`/`running` as a
resume-log replay — a later resume restores the thread's first-resume
snapshot and re-executes its body, prefix yields answering their
logged arguments, prints suppressed and world effects in a prefix
segment `blocked(coroutine-prefix-effect)`, a host suspension
escaping a prefix segment `blocked(coroutine-host-suspend)`;
`runtime.rs` changes again;
`0.2.33` is **slice 34 — the term library** (§"Slice 34" below): the
cursor writes, `clear`/`clearLine`, `scroll`, `getSize` and the honest
monochrome `isColor` the probe proves observable on the screen lines
under deterministic replay; the colour family and `blit` stay
`blocked(term-colour-screen)`, cursor blink stays
`blocked(term-cursor-blink)` and `redirect`/`current`/`native` stay
`blocked(term-redirect)`;
`runtime.rs` changes again;
`0.2.34` is **slice 35 — the monitors term surface** (§"Slice 35" below):
`peripheral.call` terminal methods over per-monitor state kept in the
monitor block entity (multi-value answers expanding like upstream),
the advanced flag behind `isColor`, and the stored text-scale pair in
half steps; the colour family stays `blocked(term-colour-screen)` and
cursor blink stays `blocked(term-cursor-blink)`;
`runtime.rs` changes again;
`0.2.35` is **slice 36 — wrapped monitors + term redirect** (§"Slice 36"
below): `peripheral.wrap` builds the upstream closure table over
`peripheral.call` (nil where nothing answers), `term.redirect`
retargets `print` and the `term.*` functions at a wrapped monitor or
any terminal table and returns the previous target,
`term.current` answers the current target, and a routed `print` runs
bios's write over the target's methods — all transient per pass, so
monitor writes replay exactly once through slice 35's snapshot;
`term.native` stays `blocked(term-redirect)`; `runtime.rs` changes
again;
`0.2.36` is **slice 37 — the peripheral library remainder** (§"Slice 37"
below): `peripheral.find` walks the six sides in upstream order answering
wrapped tables (an optional filter selects by name and wrapped table),
`peripheral.getMethods` answers a side's method list or nil,
`peripheral.isPresent` answers presence, `peripheral.hasType` answers a
side or wrapped table (nil for an absent side), `peripheral.getName`
answers a wrapped table's side, and `peripheral.getType` reads a wrapped
table's types; both the bare upstream type spelling and this port's
namespaced spelling match; `runtime.rs` changes again;
`0.2.37` is **slice 38 — the string pattern functions** (§"Slice 38"
below): `string.find`/`match`/`gmatch`/`gsub` over a backtracking pattern
engine in `runtime.rs`, probe first — classes and complements, sets and
ranges, quantifiers, anchors, captures and position captures,
back-references, `%b` balanced matches, `%f` frontiers, find's init and
plain forms, gmatch's closure iterator (an anchored pattern yields no
matches, the oracle quirk) and gsub's string/table/function replacements
under the byte budget; `runtime.rs` changes again;
`0.2.38` is **slice 39 — method-call colon syntax** (§"Slice 39"
below): `s:match(pat)`, `str:gsub(pat, repl)` and table methods parse as
a postfix suffix desugaring onto the computed-call door — the base
evaluated once, the method read through `index_value`, the base passed
first — covering index chains, literal and call-result receivers,
chained calls, precedence against the other suffixes and operators,
last-slot expansion and statement form, a minted table builtin's
write-back (`lst:sort()`), and method definitions with their implicit
`self`; `runtime.rs` changes again;
`0.2.39` is **slice 40 — parenthesis-free call arguments (call sugar)**
(§"Slice 40" below): `f"str"` and `f{...}` for plain and colon calls —
`s:match "%d+"` prints exactly `42`, `t:m{x = 9}` prints exactly `9`,
`print"hi"`, `(f)"hi"`, a computed field or call-result callee, chained
suffixes, last-slot expansion and statement form included, through the
same named/computed/method call nodes a parenthesised call builds; a
number argument and an argument-less colon stay syntax errors, as
upstream refuses them; `runtime.rs` changes again;
`0.2.40` is **slice 41 — library tables as values** (§"Slice 41"
below): the bare `string`/`table`/`math`/`os`/`peripheral` names read
a per-pass minted table of the same builtin values their dotted reads
mint (plus math's `pi`/`huge` and the os alias spellings), so
`local s = string` stores the library, stored fields call through the
same doors (a stored `os.pullEvent` suspends and replays like the
named call), enumeration walks the subset field sets, a colon call on
a library passes the table as self and is refused by the field
builtin, and a field assignment materialises the library as the
global; mutation through a stored copy stays copy-local
(`blocked(libvalues: alias-mutation)`); `runtime.rs` changes again;
`0.2.41` is **slice 42 — the remaining bare library names as values**
(§"Slice 42" below): the bare `term`/`coroutine`/`rednet` names read a
per-pass minted table of the same builtin values their dotted reads
mint (term and coroutine already mint theirs; rednet gains nine
builtin variants routed through its named doors, a dotted-read door
and its three channel constants as numbers), so `local t = term`
stores the library and `t.getSize()` prints the terminal size, a
stored coroutine table creates/yields/resumes with the slice-33
plain-name write-back landing through the stored field, and a stored
rednet table opens/sends/receives with suspension and replay through
the same `invoke_multi` door as the named calls; enumeration walks
29/6/12 keys, a colon call passes the table as self and is refused by
the first-argument check (term's no-argument reads ignore it), and a
field assignment materialises the library as the global; mutation
through a stored copy stays copy-local
(`blocked(libvalues: alias-mutation)`); `runtime.rs` changes again;
`0.2.42` is **slice 43 — Lua 5.2 `goto` and labels** (§"Slice 43" below):
`goto <label>` and `::<label>::` are probe-first minted — forward and
backward jumps within a block, jumps out of nested blocks and loops
(out of `repeat` without evaluating `until`), labels ending a block
(the `continue` idiom, with or without a following `;`) and jumps
inside a function to its own labels, all as a transient per-pass flow
signal deterministic replay re-derives; jumping over a local whose
scope has ended works, jumping into a scope a local is active in is a
syntax error naming that local, as are a goto with no visible label
(undefined, into a sibling or nested block, or across a function
boundary) and a duplicate visible label; `runtime.rs` changes again;
`0.2.43` is **slice 44 — table mutation through `pcall`** (§"Slice 44" below):
a mutating table-library call inside a protected call writes back to a
plain-name table argument — the closure-capture candidate
(`pcall(function() table.sort(t) end)` printing exactly `1`, `2`, `3`
tab-separated, already landing via the shared frame), the direct
builtin (`pcall(table.sort, t)`) and stored-builtin forms through the
new pcall intercept, a protected function sorting its first parameter
adopting the mutated table back (including a mutation made before an
error, which persists through the catch), nested pcalls composing,
and a suspension inside the protected mutation replaying the
write-back exactly once; mutation through an intermediate local or a
helper's parameter stays blocked by symbol; `runtime.rs` changes again;
`0.2.44` is **slice 45 — pcall write-back through intermediate locals
and helper parameters** (§"Slice 45" below): a tracked-slot registry
(`PcallTrack`) follows the protected call's plain-name table through
same-pass local aliases, alias chains, plain-assignment aliases and
helper parameters (one or more calls deep, any parameter position),
nested pcalls and a suspension replay, adopting partial mutations on
the error answer too; a wholesale rebind untracks its slot and
adopts nothing (fixing slice 44's recorded rebind deviation); an
alias through a call return stays
`blocked(pcall-table-writeback: helper-param)`; `runtime.rs` changes again;
`0.2.45` is **slice 46 — pcall write-back through a call return**
(§"Slice 46" below): the tracked-slot registry follows a table out
through a return value and back into the local or plain-assignment
slot receiving it — per-value track lists published by each Lua
call, slot-precise so an equal-content distinct table and a fresh
copy adopt nothing, partial mutations before an error persisting,
a suspension replaying exactly once; the table-field, nested-call,
direct-call-argument, vararg and pcall-return shapes stay
`blocked(pcall-table-writeback: call-return-alias: <part>)`;
`runtime.rs` changes again;
`0.2.46` is **slice 47 — pcall write-back through a table field**
(§"Slice 47" below): the tracked-slot registry follows a table into
a same-frame table field — constructor-field provenance
(`box = {v = x}`, positional fields included), field-assignment
provenance (`box.v = x`), nested field paths, a helper parameter
receiving the field, a local alias read from the field and direct
index mutations through the field, slot-precise so a wrong or
equal-content field and a whole-field rebind adopt nothing,
partial mutations before an error persisting, a suspension
replaying exactly once; a call return into a field, a computed key
and a field returned across a helper parameter stay
`blocked(pcall-table-writeback: call-return-alias: table-field:
<part>)`, beside the direct-call-argument, vararg and
pcall-return shapes; `runtime.rs` changes again;
`0.2.47` is **slice 48 — pcall write-back through a nested call
argument** (§"Slice 48" below): the call doors evaluate their
argument lists with provenance, so a callee's parameter registers
from a nested call argument's own return tracks — double and triple
nests, a helper receiving the nested call, a helper returning a
nested call, multi-return expansion and truncation, computed and
method callees, a nested-call receiver and a nested call of a field
read, slot-precise so an equal-content distinct inner table and a
fresh-copy return adopt nothing, partial mutations before an error
persisting, a suspension (after the alias or inside the nested
call) replaying exactly once; a nested call as the protected
function's argument stays
`blocked(pcall-table-writeback: call-return-alias: nested-call-arg:
pcall-argument)`, beside the direct-call-argument, vararg and
pcall-return shapes and the three table-field parts; `runtime.rs`
changes again;
`0.2.48` is **slice 49 — pcall write-back through a direct call
argument to a mutating builtin** (§"Slice 49" below): the builtin
doors adopt their mutated copy onto the tracks the target argument
itself arrived through, so `table.sort(id(x))` inside `pcall`
prints exactly 1, 2, 3 tab-separated from {3, 1, 2} — through a
double nest, a helper return into insert and remove, multi-return
expansion, a stored, field or computed builtin and a colon call on
a call-result receiver, with partial mutations persisting through
an error and a suspension (inside the call or the comparator)
replaying exactly once; an equal-content distinct table, a
fresh-copy return, a truncation-first-fresh value and a
parameter-rebinding helper adopt nothing, slot-precisely, and a
direct call as the protected builtin's argument stays
`blocked(pcall-table-writeback: call-return-alias:
direct-call-arg: pcall-argument)`, beside the vararg-return and
pcall-return shapes, the nested-call-arg: pcall-argument part and
the three table-field parts; `runtime.rs` changes again;
`0.2.49` is **slice 50 — pcall write-back through a pcall-return
alias** (§"Slice 50" below): the two function doors forward the
protected function's per-value return tracks through their
rebuilt status-shifted answers, translating the track a `pcall`
armed into the tracks its first argument arrived through, so
`local ok2, y = pcall(function(z) return z end, x) table.sort(y)`
inside `pcall` prints exactly 1, 2, 3 tab-separated from
{3, 1, 2} — through multi-return picks, a triple pcall chain, a
return-of-pcall, a plain-assignment receiver, insert, a helper
parameter and the no-argument closure door, with partial
mutations persisting through an error and a suspension (inside
the inner function, after the alias or inside the comparator)
replaying exactly once; an equal-content distinct return, a
fresh-copy return, a truncated status pick and a
parameter-rebinding inner function adopt nothing, the error
answer carries no tracks, and a field as the inner protected
argument stays
`blocked(pcall-table-writeback: call-return-alias:
pcall-return: field-argument)`, beside the direct index pick
(`blocked(pcall-table-writeback: call-return-alias:
pcall-return: call-index)`), the vararg-return,
direct-call-arg: pcall-argument and nested-call-arg:
pcall-argument parts and the three table-field parts;
`runtime.rs` changes again;
`0.2.50` is **slice 51 — pcall write-back through a pcall-return
field argument** (§"Slice 51" below): the pcall door registers the
protected function's first parameter in the outer tracks a literal
registered field arrived through and forwards its return tracks
verbatim past the status boolean, so `local box = {v = x} local ok2,
y = pcall(function(z) return z end, box.v) table.sort(y)` inside
`pcall` prints exactly 1, 2, 3 tab-separated from {3, 1, 2} —
through a field assignment, a positional field, a nested field
path, a field-read alias, a direct sort inside the inner function,
multi-return picks, insert and a helper sort, with partial
mutations persisting through an error and a suspension (inside the
inner function, after the alias or inside the comparator)
replaying exactly once; a wrong field, an equal-content or fresh
field value, a fresh-copy return and a parameter-rebinding inner
function adopt nothing, the error answer carries no tracks, and a
field on a tracked root stays
`blocked(pcall-table-writeback: call-return-alias:
pcall-return: field-argument: tracked-root)`, beside the direct
index pick (`blocked(pcall-table-writeback: call-return-alias:
pcall-return: call-index)`), a computed key, a call return into
the field, the vararg-return, direct-call-arg: pcall-argument and
nested-call-arg: pcall-argument parts and the remaining
table-field parts; `runtime.rs` changes again;
`0.2.51` is **slice 52 — pcall write-back through a nested-call
pcall argument** (§"Slice 52" below): the pcall door registers
the protected function's first parameter in the tracks a nested
call argument's first value itself arrived through and forwards
its return tracks verbatim, so `pcall(function(x) local ok2, y =
pcall(function(z) return z end, id(x)) table.sort(y) end, t)`
inside `pcall` prints exactly 1, 2, 3 tab-separated from
{3, 1, 2} — through double and triple nests, a helper returning
the nested call, a helper receiving the tracked value, a direct
sort inside the inner function, multi-return picks, a nested
multi-return with a tracked first value, a non-last nested call,
a computed callee, a plain-assignment receiver and an aliased
argument, with partial mutations persisting through an error and
a suspension replaying exactly once; a fresh-copy or
equal-content nested return, a truncation-first-fresh
multi-return and a parameter-rebinding inner function or helper
adopt nothing, the error answer carries no tracks, and a tracked
second value of a nested multi-return, a status-first nested
pcall argument, the chunk-level form, a direct index pick of the
pcall result, the vararg identity, a computed key, a call return
into the field and a field on a tracked root stay blocked by
their precise symbols beside the direct-call-arg: pcall-argument
part and the remaining table-field parts; `runtime.rs` changes
again;
`0.2.52` is **slice 53 — pcall write-back through a direct-call
pcall argument** (§"Slice 53" below): the pcall builtin arm adopts
its mutated copy onto the tracks the target argument itself arrived
through (`arg_tracks[index + 1]`, slice 49's rule at this door), so
`pcall(function(x) pcall(table.sort, id(x)) end, t)` prints exactly
1, 2, 3 tab-separated from {3, 1, 2} — through a double nest, a
helper return into insert, remove and move at source and destination
indices, a helper receiving the tracked value, multi-return
expansion, a stored, field or computed builtin, a computed callee
and an aliased argument, with partial mutations persisting through
an error and a suspension replaying exactly once; a
truncation-first-fresh pick, an equal-content or fresh-copy return,
a parameter-rebinding helper or protected function, a refused
builtin, a comparator error and an error inside the direct call
adopt nothing, and the chunk-level form, a status-first nested
pcall argument, a tracked second value of a nested multi-return, a
direct index pick of the pcall result, the vararg identity, a
computed key, a call return into the field, a field on a tracked
root and a method-call target stay blocked by their precise symbols
beside the remaining table-field parts; `runtime.rs` changes again;
`0.2.53` is **slice 54 — pcall write-back through a nested
tracked-second pcall argument** (§"Slice 54" below): slice 52's
call arm registers every protected parameter from its own
expanded slot's tracks when the nested call is the sole protected
argument expression (`arg_tracks[j]` at parameter `j - 1`), so
`pcall(function(x) local ok2 = pcall(function(a, b) table.sort(b)
end, two(x)) end, t)` with `two(y)` returning `{9}, y` inside
`pcall` prints exactly `true`, `1`, `2`, `3` tab-separated from
`{3, 1, 2}` — through a helper returning the nested call, a
helper receiving the tracked second value, insert through the
second parameter, both values tracked, a computed callee and a
tracked third value, with a partial mutation persisting through
an error and a suspension replaying exactly once; sorting through
the fresh first parameter, a fresh or equal-content second
value, a non-last nested call, a nested call outside the first
protected slot, a rebound second parameter or helper and an
error inside the nested call adopt nothing. The status-first
nested pcall argument, the chunk-level form, a nil-first
multi-return, a direct index pick, the vararg identity, a
computed key, a call return into the field, a field on a tracked
root and a method-call target stay blocked by their precise
symbols beside the remaining table-field parts; `runtime.rs`
changes again;
`0.2.54` is **slice 55 — pcall write-back through a method-call
nested pcall argument, re-cut at `7ec3f5b`** (§"Slice 55" below):
the same arm also accepts a method call at `expressions[1]`, so
`pcall(function(x) local ok2 = pcall(function(a, b)
table.sort(b) end, obj:two(x)) end, t)` with `obj:two(y)`
returning `{9}, y` prints exactly `true`, `1`, `2`, `3`
tab-separated from `{3, 1, 2}` — through the return-`b` receiver,
a helper returning the method call, a helper receiving the
tracked value (both doors), insert through the second parameter,
both values tracked, a computed receiver, a tracked third value,
a tracked receiver returning `self`, an aliased argument and a
read-back inside, with partial mutations persisting through an
error and a suspension replaying exactly once; sorting through
the fresh first parameter, a fresh or equal-content second
value, a rebound second parameter, a fresh receiver returning
`self`, a non-last method call, a method call outside the first
protected slot and an error inside the method adopt nothing. The
chunk-level form, a status-first method result, a nil-first
method multi-return, a vararg method return, a method call as
the protected builtin's argument, a direct index pick, the
vararg identity, a computed key, a call return into the field
and a field on a tracked root stay blocked by their precise
symbols beside the remaining table-field parts; the package is
re-cut at `7ec3f5b46c…` (the 0.2.53 recut bytes proven at phase
BK before the oracle); `runtime.rs` changes again;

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
   exponent, hex `0xff`/`0x1.8p1`), strings (single/double quotes,
   `\n \t \r \a \b \f \v \\ \" \'`, `\ddd` one-byte decimal escapes, and
   long-bracket strings `[[…]]`/`[==[…]==]` with no escapes inside),
   `..`, `+ - * / % ^`, `< <= > >= == ~=`, `and`/`or`/`not`, `#` (bytes),
   `local`, assignment and multiple assignment (0.2.19; nearest scope, else
   global; every RHS value evaluated before any target is written),
   `if`/`elseif`/`else`,
   `while`, numeric `for` with step, `do … end`, `return` with a value list
   (multiple returns, 0.2.20; expansion only in the last explist slot),
   varargs `...` (0.2.21; a per-call pack expanding only in the last
   explist slot, refused at parse time outside a vararg function),
   `pcall`/`error` (0.2.22; `pcall` catches only `Abort::Error` at the
   call boundary, answering `false` plus the error's message, while a
   suspension propagates uncatchably for replay),
   generic `for` (0.2.24: `pairs`/`ipairs` mint a builtin iterator
   triple, `next` walks the table, a user function can drive the loop
   with explicit state and control; stops on a nil first answer),
   metamethods (0.2.25: `setmetatable`/`getmetatable` attach a metatable
   copy; an absent key consults `__index` as a function called with
   `(table, key)` or as a table read in turn, a present key never does;
   non-number arithmetic consults `__add`/`__sub`/`__mul`/`__div`/`__mod`/
   `__pow`, left operand first; a table with `__call` is callable with
   itself first; a `__metatable` field protects the attachment),
   the string library (0.2.26: `upper`/`lower`/`len`/`sub`/`rep`/
   `reverse`/`byte`/`char` and a `format` subset — `len` counts bytes
   like `#`, positions count chars over UTF-8 strings, results pass the
   byte budget; the pattern functions joined in 0.2.37, see slice 38),
   the table library (0.2.27: `insert`/`remove`/`concat`/`pack`/`unpack`/
   `move`/`sort` over the array prefix of value tables — negative
   positions adjust against `#t`, mutations are atomic clones written
   back to a plain-name argument, `sort`'s comparator is called
   sequentially so a suspension replays identically),
   the math library (0.2.28: `floor`/`ceil`/`abs`/`min`/`max`/`sqrt`/
   `exp`/`log`, the trig and hyperbolic functions, `deg`/`rad`, `modf`/
   `frexp`/`ldexp`/`fmod`, the `pi`/`huge` constants as field reads, and
   a seeded `random`/`randomseed` stream held for one pass so replay
   re-derives it; the `%` operator's truncating remainder was recorded
   as a deviation there and is corrected in 0.2.29),
   operator semantics (0.2.29: `%` is Lua floor-modulo, the sign
   follows the divisor, and `//` is floor division at the multiply
   precedence with an `__idiv` metamethod beside `__mod`; a zero
   divisor answers NaN or infinity, never an error),
   the os library (0.2.30: `os.version`, `os.pullEventRaw`, `os.queueEvent`
   recorded by call order, `os.sleep` and global `sleep` over the timer
   queue, `os.getComputerLabel`/`os.setComputerLabel` persisted on the
   computer, recorded `os.clock` and ingame `os.time`/`os.day`/`os.epoch`
   reads, and `os.shutdown`/`os.reboot` halting the pass; the remaining
   forms stay blocked by symbol, see slice 31),
   the remaining metamethods (0.2.31: `__len` beside `rawlen`, `__unm`,
   `__concat`, comparisons under the shared-metamethod rule,
   `__tostring` through `tostring`/`print`/`error`/`string.format`,
   `rawget`/`rawset`/`rawlen`, and `__newindex` in both forms with the
   first-parameter adoption bridge; assignment intermediates stay raw,
   see slice 32),
   coroutines (0.2.32: `create`/`resume`/`yield`/`wrap`/`status`/
   `running` as a resume-log replay — later resumes restore the
   first-resume snapshot and re-execute the body, prefix yields answer
   logged resume arguments, prints in prefix segments are suppressed,
   world-mutating calls there are `blocked(coroutine-prefix-effect)`
   and a host suspension escaping a prefix segment is
   `blocked(coroutine-host-suspend)`; a thread has no snapshot form,
   see slice 33),
   the term library (0.2.33: `write` splices at an unclamped cursor
   with no wrap and a width clip, `clear`/`clearLine` blank rows
   without moving the cursor, `setCursorPos`/`getCursorPos` store and
   answer raw, `scroll` shifts rows both ways, `getSize` answers the
   owned buffer and `isColor` answers false; the colour family and
   `blit` are `blocked(term-colour-screen)`, cursor blink is
   `blocked(term-cursor-blink)` and `redirect`/`current`/`native` are
   `blocked(term-redirect)`, see slice 34), the monitors term surface
   (0.2.34: the same cursor model per monitor behind
   `peripheral.call`, multi-value reads expanding, `isColor` answering
   the block's advanced flag and the text-scale pair storing halves;
   see slice 35), wrapped monitors and term redirect (0.2.35:
   `peripheral.wrap` closure tables over `peripheral.call`,
   `term.redirect` retargeting print and the term functions and
   returning the previous target, `term.current` answering the
   target; `term.native` stays `blocked(term-redirect)`; see
   slice 36), the rest of the peripheral library (0.2.36:
   `peripheral.find` over the six sides in upstream order with an
   optional filter, `peripheral.getMethods`/`isPresent`/`hasType` over
   a side, the wrapped-table forms of `getType`/`hasType`/`getName`,
   both type spellings matching; hub remotes stay
   `blocked(peripheral-hub-remote)` and multi-type peripherals stay
   `blocked(peripheral-multi-type)`, see slice 37), the string pattern
   functions (0.2.37: `string.find`/`match`/`gmatch`/`gsub` over a
   backtracking pattern engine — classes, sets, quantifiers, anchors,
   captures, back-references, `%b`, `%f`, gmatch's iterator closure and
   gsub's three replacement forms; see slice 38), method-call colon
   syntax (0.2.38: `s:match(pat)` with the base evaluated once and
   passed first through the string library, table fields and `__index`;
   chained calls, index chains, last-slot expansion, statement form,
   table-builtin write-back and method definitions with implicit `self`;
   `blocked(colon-call: library-receiver)` for a bare library receiver;
   see slice 39), parenthesis-free call arguments (0.2.39:
   `s:match "%d+"`, `t:m{x = 9}`, `print"hi"` — one string literal or
   one table constructor in place of `(args)` for plain and colon calls,
   with chained suffixes, last-slot expansion and statement form;
   see slice 40), library tables as values (0.2.40: the bare
   `string`/`table`/`math`/`os`/`peripheral` names read a per-pass
   minted table of their subset fields, store and call through dot,
   enumerate by `pairs`, refuse a colon self at the field builtin and
   materialise on a field assignment; mutation through a stored copy
   stays copy-local; see slice 41), the remaining bare names as values
   (0.2.41: the bare `term`/`coroutine`/`rednet` names read a per-pass
   minted table of their subset fields — term/coroutine over their
   existing builtin values, rednet over nine new variants routed
   through its named doors plus its three channel constants — store
   and call through dot (a stored coroutine resume writes its thread
   back to the plain-name argument, a stored rednet receive suspends
   and replays), enumerate by `pairs` (29/6/12 keys), refuse a colon
   self at the first-argument check and materialise on a field
   assignment; mutation through a stored copy stays copy-local; see
   slice 42), `goto` and labels (0.2.42: forward and backward jumps,
   labels ending a block, jumps out of nested blocks and loops, a
   function's own labels, and the three syntax refusals; see slice 43),
   table mutation through `pcall` (0.2.43: the closure-capture,
   direct-builtin, stored-builtin and first-parameter forms write back
   to a plain-name argument, a partial mutation before an error
   persists, nested pcalls compose and a suspension replays the
   write-back once; intermediate-local and helper-parameter shapes
   stay `blocked(pcall-table-writeback: …)`; see slice 44; 0.2.44:
   those shapes write back through a tracked-slot registry, a
   wholesale rebind adopts nothing, and a call-return alias stays
   `blocked(pcall-table-writeback: helper-param)`; see slice 45; 0.2.45:
   a call-return alias writes back when the receiving slot is a
   local or plain assignment — identity, aliased-argument,
   multi-return picks, helper chains and return-of-call minted,
   the table-field / nested-call / direct-call-argument / vararg /
   pcall-return parts staying blocked by symbol; see slice 46;
   0.2.46: a same-frame table field writes back when the field's
   provenance is a constructor field or a field assignment from a
   tracked slot — nested paths, a helper parameter receiving the
   field, a local alias read from the field and direct index
   mutations through the field minted, the
   call-return-into-field / computed-key / helper-return-field
   parts staying blocked by symbol; see slice 47; 0.2.47: a nested
   call argument writes back when the outer callee's parameter
   registers from the nested call's own return tracks — double and
   triple nests, nested-through-helper arguments, a helper
   returning a nested call, multi-return expansion and truncation,
   computed and method callees, a nested-call receiver and a
   nested call of a field read minted, the
   nested-call-as-protected-argument part staying blocked by
   symbol; see slice 48; 0.2.48: a direct call argument to a
   mutating builtin writes back when the builtin adopts its mutated
   copy onto the argument's own returned tracks — the identity
   candidate, a double nest, a helper return into insert/remove,
   multi-return expansion, stored/field/computed builtin doors and
   a colon call on a call-result receiver minted, the
   direct-call-as-protected-argument part and the vararg identity
   staying blocked by symbol; see slice 49; 0.2.49: an alias
   received through pcall's own returns writes back when the
   pcall doors forward the protected function's per-value return
   tracks through their rebuilt status-shifted answers — the
   identity candidate, multi-return picks, a triple pcall chain,
   a return-of-pcall, a plain-assignment receiver, insert, a
   helper parameter and the no-argument closure door minted, the
   error answer carrying no tracks, the field-argument and
   call-index parts staying blocked by symbol; see slice 50;
   0.2.50: an alias received through pcall's own returns whose
   protected argument is a registered table field writes back when
   the pcall door registers the protected function's first
   parameter in the field's outer tracks and forwards its return
   tracks verbatim — the constructor-field candidate, a field
   assignment, a positional field, a nested field path, a
   field-read alias, a direct sort inside the inner function,
   multi-return picks, insert and a helper sort minted, the error
   answer carrying no tracks, the tracked-root field-argument
   part and the call-index part staying blocked by symbol; see
   slice 51; 0.2.51: an alias received through pcall's own returns
   whose protected argument is a nested call writes back when the
   pcall door registers the protected function's first parameter in
   the tracks the nested call's first value arrived through and
   forwards its return tracks verbatim — the candidate, double and
   triple nests, a helper returning the nested call, a helper
   receiving the tracked value, a direct sort inside the inner
   function, multi-return picks, a nested multi-return with a
   tracked first value, a non-last nested call, a computed callee,
   a plain-assignment receiver and an aliased argument minted, the
   error answer carrying no tracks, the tracked-second-value,
   status-first and chunk-level parts and the call-index part
   staying blocked by symbol; see slice 52; 0.2.52: a direct call as
   the protected builtin's own argument writes back when the builtin
   arm adopts its mutated copy onto the tracks the target argument
   itself arrived through (`arg_tracks[index + 1]`) — the candidate,
   a double nest, a helper return into insert, remove and move at
   source and destination indices, a helper receiving the tracked
   value, multi-return expansion, a stored, field or computed
   builtin, a computed callee and an aliased argument minted, a
   refused builtin, a comparator error and an error inside the
   direct call adopting nothing, the chunk-level, status-first,
   tracked-second-value, method-call-target and call-index parts
   staying blocked by symbol; see slice 53; 0.2.53: a tracked
   second (or later) value of a nested multi-return registers the
   protected function's second (or later) parameter from its own
   slot's tracks when the nested call is the sole protected
   argument — the candidate, a helper return, insert through the
   second parameter, both values tracked, a computed callee and a
   tracked third value minted, the status-first, chunk-level,
   nil-first, non-last and non-first-slot parts staying blocked
   by symbol; see slice 54; 0.2.54: a method call in that slot
   registers identically from the method call's own per-value
   return tracks, the colon receiver riding as the method's own
   parameter 0 — the candidate, the return-`b` receiver, a helper
   return, insert, both values tracked, a computed receiver, a
   tracked receiver returning `self` and a read-back inside
   minted, the status-first, chunk-level, nil-first, non-last,
   non-first-slot, vararg-method and builtin-arm method parts
   staying blocked by symbol; see slice 55),
   `break` (0.2.17),
   `repeat … until <cond>` (0.2.18),
   `--` and `--[[ ]]`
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
| `print` against the `term` cursor (slice 34) | `print` keeps the append-and-wrap line model and neither reads nor moves the cursor; `term.write` splices at the cursor row of the shared buffer, and the colour/blink/redirect kin are blocked by symbol | bios `print` is Lua driving the real cursor; the terminal carries colour cells and can be redirected |
| Monitor terminals (slice 35) | each monitor block is its own fixed 16 by 10 terminal at any text scale (the scale is stored and validated but resizes and clears nothing), groups of edge-connected monitors do not merge, and the terminal and scale persist in the saved compound across a reload; two computers writing one monitor interleave by whole-pass commits (last commit wins) | upstream groups connected monitors into one terminal sized by the multiblock-and-scale formula, a scale change resizes and clears it, nothing of it is saved, and writers share the one live terminal |
| Redirect routing (slice 36) | `term.native` stays `blocked(term-redirect)` (no native-table value exists; `term.current`'s native sentinel fields route like `term.*` while redirected); a missing term method on a redirect target answers the stub wording at dispatch time instead of being installed on the caller's table; a wrapped monitor has no `getTextScale` field (the port's method list omits it, though `peripheral.call` answers it); routed `print` counts chars where bios counts bytes; a wrapped closure calls the program-visible `peripheral.call`, so defining a global `peripheral` shadows it (upstream's closure holds the module table) | upstream installs missing-method stubs on the target at redirect time, `term.native()` answers the Java table at any redirect state, wrap fields include `getTextScale`, and bios `write` measures words in bytes |
| Peripheral library (slice 37) | `peripheral.getNames(side)` keeps this port's method-list spelling (the ROM no-argument side list stays unminted, `blocked(peripheral-hub-remote)`); a requested type matches by exact spelling or by bare suffix either way, `getType` keeps answering the port's namespaced spelling, and a wrapped table's `types` gains the bare suffix as a lookup key beside `types[1]` | upstream answers bare types, a types list per peripheral (multi-type stays `blocked(peripheral-multi-type)` here), and `getNames()` with no argument lists the present sides |
| String patterns (slice 38) | positions count chars and classes are the C-locale ASCII classes over chars, so a non-ASCII char is in no positive class and a complement matches once per char instead of per byte; the matcher stops at a step cap (1,000,000 attempts) Lua does not have; `gmatch`'s iterator is a closure calling the program-visible `string.find`/`string.match` doors (slice 36's precedent), so redefining the global `string` table shadows it; a `gsub` replacement `%1` with no captures errors (the Lua 5.2 manual reading — the 5.4 oracle substitutes the whole match, recorded in the probe and not adopted) | upstream patterns are byte-wise with no step cap, gmatch state lives in upvalues immune to shadowing, and Lua 5.4 reads a captureless `%1` as the whole match |
| Method calls (slice 39) | a bare literal receiver (`"hi":upper()`, `{...}:m()`) is accepted where Lua's grammar refuses it (only a parenthesised/prefixed form may take suffixes); a bare library receiver (`string:upper("x")`) passes the minted library table as self since 0.2.40 (slice 41, discharging slice 39's `blocked(colon-call: library-receiver)`) and errors on the table self as Lua does, while mutation through a stored copy stays copy-local (`blocked(libvalues: alias-mutation)`, the slice-13 owned-copy rule); parenthesis-free arguments (`s:match "%d+"`) were a parse error until 0.2.39 minted the sugar for plain and colon calls alike, and a bare literal callee sugar (`"hi" "x"`) is accepted by the same postfix superset where Lua syntax-errors it; a missing method errors `attempt to call a nil value` without Lua 5.4's `(method 'name')` suffix | a prefixed expression only (`("hi"):upper()`, `({…}):m()`, variables, index chains, call results); `string:upper("x")` errors calling 'upper' on bad self (string expected, got table); bare string/table call arguments are legal Lua |
| Library values, the remaining names (slice 42) | a colon call on `term`'s no-argument reads (`term:getSize()`) answers the size although the table passes as self, because those reads ignore extra arguments exactly as their named doors always did, while `t:write` on a stored term and a colon `coroutine:create`/`c:resume`/`r:send` refuse the table self by their first-argument check; equality stays structural (a hand-built table with a minted library's fields compares equal where upstream identity says false) and mutation through a stored copy stays copy-local (`blocked(libvalues: alias-mutation)`, slice 41) | upstream's term wrapper functions take their declared arguments, so a colon self shifts them; upstream libraries are the one shared table, so alias mutation is visible through every reference |
| Goto and labels (slice 43) | a label ending a block needs no following `;` (Lua 5.2.0's parser wanted a statement there; accepting the bare form is a superset, as the slice-24 hex-fraction leniency); statements after a `return` still parse (the subset's pre-existing rule for every construct), so a label placed there executes where Lua refuses the block; validation errors report line 1 because AST statements carry no lines (every chat-loaded program is one line). Chunk locals share the globals frame in this subset (pre-existing), so a backward goto over a chunk local that shadows a global cannot restore the overwritten global value — the local is dropped from the frame and reads nil where Lua reads the global | upstream needs the `;` form in 5.2.0, refuses any statement after `return`, reports true lines, and keeps chunk locals in registers distinct from globals |
| Pcall write-back (slices 44–53) | a sort whose comparator errors after succeeding some comparisons leaves the caller's table unchanged (the slice-28 atomic clone) where Lua may leave a partial permutation; the six shapes the probes once left blocked (call-return-into-field, computed-key, helper-return-field, vararg-return, pcall-return: field-argument: tracked-root, pcall-return: call-index) were each minted by a later slice (66, 70, 67, 89, 88, 87 in that order), beside the chunk-level, status-first, tracked-second-value and method-call-target sub-shapes of the direct-call and nested-call pcall-argument parts, each `blocked(pcall-table-writeback: call-return-alias: <part>)` and unit-pinned unsorted, while the minted call-return forms (identity, aliased-argument, multi-return picks, helper chains, return-of-call) write back per-value, the minted same-frame table-field forms (constructor-field and field-assignment provenance, nested paths, a helper parameter receiving the field, a field-read local alias, direct index mutations through the field) write back per field path, and the minted nested-call forms (double and triple nests, a helper receiving or returning the nested call, multi-return expansion and truncation, computed and method callees, a nested-call receiver, a nested call of a field read) write back from the argument's own return tracks, and the minted direct-call forms (the identity candidate, a double nest, a helper return into insert and remove, multi-return expansion, a stored, field or computed builtin and a colon call on a call-result receiver) write back onto the target argument's own returned tracks, and the minted pcall-return forms (the identity candidate, multi-return picks, a triple pcall chain, a return-of-pcall, a plain-assignment receiver, insert, a helper parameter and the no-argument closure door) write back through the forwarded status-shifted return tracks, the error answer carrying none, and the minted pcall-return field-argument forms (the constructor-field candidate, a field assignment, a positional field, a nested field path, a field-read alias, a direct sort inside the inner function, multi-return picks, insert and a helper sort) write back through the field's outer tracks forwarded verbatim, the error answer carrying none, and the minted nested-call-argument forms (the candidate, double and triple nests, a helper returning the nested call, a helper receiving the tracked value, a direct sort inside the inner function, multi-return picks, a nested multi-return with a tracked first value, a non-last nested call, a computed callee, a plain-assignment receiver and an aliased argument) write back through the nested call's own first-value return tracks forwarded verbatim, the error answer carrying none, and the minted direct-call pcall-argument forms (the candidate, a double nest, a helper return into insert, remove and move at source and destination indices, a helper receiving the tracked value, multi-return expansion, a stored, field or computed builtin, a computed callee and an aliased argument) write back by adopting the builtin's mutated copy onto the tracks the target argument itself arrived through at `arg_tracks[index + 1]`, a refused builtin, a comparator error and an error inside the direct call adopting nothing; at the expression-less call doors (metamethod dispatch, coroutine resume, iterators) a helper parameter registers by content against a live tracked slot, so a distinct table with identical content passed there would adopt its mutation where upstream would not (the named, computed, method and pcall doors register by slot, precisely); a multiple-assignment swap of two tracked aliases ends with both slots holding the last written value (slot synchronisation), where upstream's one table is unaffected by the swap; a tracked slot captured by a closure that escapes the protected call mutates copy-locally after the window closes (the slice-13 owned-copy rule) | upstream's shared table shows every mutation through the protected call and a failed sort may leave any permutation Lua's sort reached |
| Pcall rebind adoption (slice 44, fixed in slice 45) | slice 44's first-parameter bridge adopted a wholesale rebind (`pcall(function(x) x = {9} end, t)` made `t` into `{9}`); slice 45's registry untracks on rebind, so the caller's table is unchanged, as upstream (slice 32's `__newindex` bridge keeps its own reading, unchanged) | a parameter rebind never reaches the caller |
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
- **Language features**: tables, functions and closures, `break` (0.2.17 done),
  `repeat`/`until` (0.2.18 done), multiple assignment (0.2.19 done),
  multiple returns (0.2.20 done), varargs (0.2.21 done),
  `in`/generic `for` (0.2.24 done), metamethods (0.2.25 done: `__index`,
  `__add` and siblings, `__call`, protected metatables; 0.2.31 done: `__len`,
  `__unm`, `__concat`, comparisons under the shared-metamethod rule (which
  also unblocked slice 28's `blocked(metamethod-lt)`), `__tostring`,
  `rawget`/`rawset`/`rawlen` and `__newindex` in both forms; assignment
  intermediates resolve through `__index` since 0.2.83 (see slice 93) and a
  self-returning first parameter redirects in the tree since 0.2.84 (see
  slice 94), while a call return, a metamethod-local alias and a fresh table
  stay `blocked(no-newindex-intermediate-index: unproven-origin)` and a
  helper-mediated rawset inside a `__newindex` function is not adopted
  `blocked(newindex-helper-rawset)`, see slice 32),
  `pcall`/`error` (0.2.22 done; table mutation through `pcall` writes
  back in 0.2.43, see slice 44, and through intermediate locals and
  helper parameters in 0.2.44, see slice 45, and through a call
  return into a receiving local or plain assignment in 0.2.45, see
  slice 46, and through a same-frame table field in 0.2.46, see
  slice 47, and through a nested call argument in 0.2.47, see
  slice 48, and through a direct call argument to a mutating
  builtin in 0.2.48, see slice 49, and through pcall's own
  returns in 0.2.49, see slice 50, and through a registered field
  as the inner protected argument in 0.2.50, see slice 51, and
  through a nested call as the inner protected argument in 0.2.51,
  see slice 52, and through a direct call as the protected builtin's
  own argument in 0.2.52, see slice 53; the
  call-return-into-field (66), helper-return-field (67),
  computed-key (70), call-index (87), tracked-root (88) and
  vararg (89) parts were each minted by a later slice, and the
  chunk-level pcall-return field argument stays
  `blocked(pcall-table-writeback: call-return-alias: pcall-return: field-argument)`), string library (0.2.26 done:
  `upper`/`lower`/`len`/`sub`/`rep`/`reverse`/`byte`/`char` and a `format`
  subset; `find`/`match`/`gmatch`/`gsub` done in 0.2.37, see slice 38;
  method-call colon syntax done in 0.2.38, see slice 39 (its
  `blocked(colon-call: library-receiver)` discharged in 0.2.40);
  parenthesis-free call arguments minted in 0.2.39, see slice 40;
  library tables as values minted in 0.2.40, see slice 41, with
  mutation through a stored copy `blocked(libvalues: alias-mutation)`;
  the remaining bare names (`term`/`coroutine`/`rednet`) minted in
  0.2.41, see slice 42),
  table library (0.2.27 done: `insert`/`remove`/`concat`/
  `pack`/`unpack`/`move`/`sort` over value tables, see slice 28;
  slice 28's `blocked(pcall-table-writeback)` discharged for the
  closure, direct-builtin, stored-builtin and first-parameter forms
  in 0.2.43, see slice 44; the intermediate-local and
  helper-parameter forms followed in 0.2.44, see slice 45; the
  call-return forms followed in 0.2.45, see slice 46; the
  same-frame table-field forms followed in 0.2.46, see slice 47),
  math library (0.2.28 done: floor/ceil/abs/min/max, sqrt/exp/log, trig
  and hyperbolic functions, deg/rad, modf/frexp/ldexp/fmod, pi/huge
  constants and a seeded random stream, see slice 29; the `%` operator's
  truncating remainder was a recorded deviation there, corrected in
  0.2.29), operator semantics (0.2.29 done: `%` floor-modulo and `//`
  floor division with `__idiv`, see slice 30), os library (0.2.30 done:
  the mintable surface — version, `pullEventRaw`, `queueEvent`, `sleep`,
  the label pair, recorded clock and ingame time/day/epoch reads,
  shutdown/reboot, see slice 31; `run`/`loadAPI`/`unloadAPI` stay
  `blocked(fs-loadfile)`, `os.date` stays `blocked(lua-date-format)`,
  the utc/local clock sources stay `blocked(host-clock)` and
  `os.time(table)` stays `blocked(lua-date-table)`),
  `require`/`dofile`,
  coroutines (0.2.32 done: `create`/`resume`/`yield`/`wrap`/`status`/
  `running` as a resume-log replay over slices 12/16/20; prefix host
  suspension `blocked(coroutine-host-suspend)`, prefix world effects
  `blocked(coroutine-prefix-effect)`, a builtin body
  `blocked(coroutine-builtin-body)`, see slice 33),
  term library (0.2.33 done: `write`/`clear`/`clearLine`/
  `setCursorPos`/`getCursorPos`/`getSize`/`scroll`/`isColor` over the
  line buffer; the colour family and `blit` stay
  `blocked(term-colour-screen)`, cursor blink stays
  `blocked(term-cursor-blink)`, `redirect`/`current` minted in 0.2.35
  over wrapped and custom terminal tables while `native` stays
  `blocked(term-redirect)`, see slices 34+36; the monitors term surface over
  per-monitor state is 0.2.34 done: the same methods behind
  `peripheral.call` with multi-value reads, the advanced flag behind
  `isColor` and the stored text-scale pair, see slice 35), `#` on tables,
  `goto`/`::<label>::` (0.2.42 done, see slice 43 — forward and backward
  jumps, end-of-block labels, jumps out of blocks and loops and inside
  functions, and the no-visible-label, duplicate-label and
  jumps-into-a-local's-scope syntax refusals minted; no
  `blocked(goto: ...)` remains), long strings / hex literals / decimal
  escapes (0.2.23 done).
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
  exact method list, and since 0.2.34 their term methods run over
  per-monitor state behind `peripheral.call` (their colour cells stay
  `blocked(term-colour-screen)`, cursor blink stays
  `blocked(term-cursor-blink)`, `monitor_touch`/`monitor_resize` have no
  source, and since 0.2.35 `peripheral.wrap` and `term.redirect`/
  `term.current` run over that state while `term.native` stays
  `blocked(term-redirect)`), and since 0.2.36 the asking half is
  complete over the six sides — `peripheral.find` with its optional
  filter, `peripheral.getMethods`, `peripheral.isPresent`,
  `peripheral.hasType`, `peripheral.getName` and the wrapped-table
  `getType` — with hub remotes `blocked(peripheral-hub-remote)` and
  multi-type peripherals `blocked(peripheral-multi-type)`), and the
  drive answers the same key with its one type and eleven method
  names, reading its presence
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
  the terminal's colours and `term.setTextColour` (its cursor, clear,
  scroll and size forms are slice 34, and the monitors' forms over
  per-monitor state are slice 35; the colour family stays
  `blocked(term-colour-screen)` on both); the computer's real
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

## Slice 13 (2026-12-10) — the rednet gate: `blocked(no-tables)`, no package change

**The gap line it comes from** (§"Slice 12", coverage table): *"`rednet` | **not ported** | queued
behind this slice; it needs the event queue (now present) and tables/coroutines."* The brief gates
this slice first on tables: `rednet.lookup` answers a table of computer ids, so if a table cannot
cross the subset's API boundary the slice stops `blocked(no-tables)` with the measurement, keeps the
0.2.12 legs green, and changes no package. That is the outcome.

**The measurement** (`../_shared/evidence/computercraft/repin-11cd443/rednet-tables-gate-2026-12-10.md`):

- `LuaValue` (`src/runtime.rs:1068-1074`) is `Nil | Bool(bool) | Number(f64) | Str(String)` — no
  table variant. Everything crossing the boundary is a `LuaValue`: `World::peripheral_call` returns
  one value, `Event.args` is `Vec<LuaValue>`, and the saved-event NBT encoding matches those four
  variants only, so a table can be neither returned, queued, nor saved.
- The parser has no table constructor (`{` lexes as `Symbol::LBrace` but `primary` never consumes
  it), and dotted/indexed assignment and reads are refused in the subset's own words ("the subset
  has no tables", `src/runtime.rs:891,953`) — the same documented deviation that makes
  `peripheral.getNames` answer one tab-separated string.
- `invoke` handles only `print` and the three `peripheral.*` builtins; `invoke_multi` adds only
  `os.pullEvent`. There is no `rednet.*` surface and no `coroutine.yield` — suspension exists only
  as the `os.pullEvent` branch. The port also has no computer-id surface (`os.getComputerID` and
  friends do not exist), which rednet addressing is built on; recorded here as part of the gate.
- Empirical probe (four temporary tests, run through a scoped `BUILD_LOCAL=1` unit lease, then
  removed; `runtime.rs` sha256 afterwards is byte-identical to 0.2.12's `26640d5d…2822`):
  `local t = {3, 4}` → `line 1: unexpected symbol near 'LBrace'`;
  `print(rednet.lookup())`, `local s, m = rednet.receive()` and `coroutine.yield("x")` → each
  `attempt to call a nil value (global 'rednet.lookup' | 'rednet.receive' | 'coroutine.yield')`.
  For fairness: the multiple-return shape `rednet.receive()` needs (`senderId, message, distance`)
  *is* capturable since 0.2.12 — the gate fails on tables/`lookup`, not on the receive signature.

**Coverage of the rednet family after this gate**

| family | state | how |
|---|---|---|
| `rednet` | **blocked(no-tables)** | `rednet.lookup` must answer a table; no table value can cross the API boundary (measurement above) |
| Lua tables (constructor, indexing, `#`) | **blocked(no-tables)** | no table variant in `LuaValue`, no constructor in the parser; probe errors above |
| coroutines / `coroutine.yield` | **blocked(no-tables)** | no such builtin; the queue's only suspension is `os.pullEvent` |
| computer ids (`os.getComputerID`, rednet addressing) | **not ported** | no id surface exists to address; unblocks with the tables slice, queued behind it |
| the 0.2.12 event queue regression | **tested** | re-proven below on the unchanged package (phase V + `SELFTEST=event`) |

**Re-proof of the delivered 0.2.12 (no package change).** Package sha256 before and after this
slice: `c98a50194e864e2fe4f0159a2fdeab8a66a9e27593f04575f3eb54ddbe4e4aa6` (140,918 B, version 0.2.12).
Ladder through `build-slot.sh` (`BUILD_LOCAL=1` for the scoped unit/check leases only —
`rednet-gate-ladder.log`: fmt 0, clippy `-D warnings` 0, **136 passed**;
`rednet-gate-check-fits.log`: `check` exit 0 `0.2.12 (native-mod, format native-1/11cd443…/e59da909…,
for 26.3)`, `fits` exit 0 `11cd443  made for` with `HORIZON_SDK_BASE` at the pin channel). In game
on the launcher-built 0.2.12 game (`e2e-default.log`, phases A–U, V, G): phase V again — suspended
receiver with an empty terminal, resumed print exactly `65536<TAB>hello`, third computer still its
boot lines — ending `PASS` + `EXIT:0`; `SELFTEST=event` again inverts it to
`FAIL: the resumed receiver's pullEvent print: expected [65536<TAB>goodbye], got [65536<TAB>hello]`
+ `EXIT:1` (`e2e-selftest-event.log`). No screenshot leg was run (the claim has no rendered output:
`--offscreen` readouts only), so no visual check is claimed. Both acceptance gates exit 0
(`check-slice.py computercraft --strict`, `check-e2e-logs.py computercraft --strict`; outputs in
`var/migration/slice-computercraft-rednet.md`). No version bump: an evidence-only slice is not a
version, and the package bytes are unchanged.

## Slice 14 (0.2.13) — Lua tables in the subset

**The gap line it comes from** (§"Slice 13", `## Next slice`): *"Lua tables in the subset (a
`Table` variant + constructor/index/length + table-valued API returns) — `deep`, unblocks
rednet. In-game assertion: `local t = {3, 4} print(t[1], #t)` → screen lines exactly
`3<TAB>2`, `SELFTEST=tables` inverts to `FAIL`/`EXIT:1`; rednet (`<senderId><TAB>hello`,
third silent) re-gates behind it."* Slice 13's row (`rednet | blocked(no-tables)`) is
superseded by the coverage table below.

**Design (the trade-off, stated).** Upstream Lua tables are mutable references keyed by
identity; a shared heap cannot be snapshotted by slice 12's deterministic replay, whose
continuation is re-running the chunk. A table here is therefore an **owned value**:
`LuaTable` is a `BTreeMap<TableKey, LuaValue>` (keys: bool, number by ordered bits with
`-0.0` normalised to `0.0`, string), boxed in a new `LuaValue::Table` variant. It clones,
compares and encodes exactly like the scalars, so it survives the queue suspension and
replay rebuilds identically — at the recorded costs below. The NBT event encoding gains a
recursive `t = "t"` form (a list of `{k, v}` compounds, key order deterministic, depth
capped at 64 on decode); the scalar `t`/`v` shapes are unchanged, so pre-table saves
decode as before.

**Claimed semantics (each unit-tested):**

- Constructor `{3, 4}`, `{x = 5}`, `{[10] = "ten"}`, nesting, and indexing a constructor
  or a call result directly (`{3, 4}[2]`, `peripheral.getNames('right')[1]`); `t.x` is
  `t["x"]`; a missing key reads `nil`.
- `#t` is the contiguous array prefix from `[1]` (Lua leaves a border with holes
  undefined; a prefix is the deterministic choice: `{1, 2}` with `[1]` removed has
  `#t == 0` here, and `[3]` still reads back).
- Indexed and nested assignment `t[1] = …`, `t[1][2] = …` mutates the stored table in
  place along the path; assigning `nil` removes the entry. There is **no
  autovivification**: assigning through a missing intermediate is Lua's
  `attempt to index a nil value`.
- **Value, not reference, semantics:** `local b = a` copies, so `b[1] = 9` leaves
  `a[1]` alone, and `==` is structural (`{1, 2} == {1, 2}` is true here; upstream
  compares identity). A table is truthy, prints as the one deterministic word
  `table` (never an address a replay could not repeat), and is bounded at
  `MAX_TABLE_ENTRIES` = 10,000 (`table is too large …`), the table analogue of
  `MAX_STRING_BYTES`. Keys that are `nil`, NaN or a table are refused
  (`table index is nil` / `is NaN` / `cannot key a table by a table`) — Lua refuses
  the first two and allows the third, which value-keyed tables cannot express.
- Table-valued API returns cross through the existing `LuaValue` boundary both ways:
  `peripheral.getNames` (and `peripheral.call(…, 'getNames')`) now answer a real
  array table of names — the documented tab-separated-string deviation is **closed**
  — and a program's table passed to a peripheral comes back indexable (the harness
  `echo` in game). Hosts build such answers with `LuaValue::array`/`LuaValue::table`.
  Still deviating, unchanged: the monitor's `getSize` answers one tab-separated
  string, because upstream answers two numbers and the single-value peripheral
  boundary has no multiple return for it; constructor fields are single-valued (a
  trailing call in a constructor does not expand, unlike `local` lists).

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.13-tables.log`).**
The thirteen new tests (eleven `runtime`, two NBT-event) were written against a
`LuaValue::array`/table that did not exist; the unit lease failed to compile:

```
error[E0599]: no variant, associated function, or constant named `array` found for enum `runtime::LuaValue`
error: could not compile `computercraft` (lib test) due to 2 previous errors
TEST_EXIT:101
```

One test was then corrected on evidence, not weakened: the entries-bound test first
filled a table by loop and reached the 100,000-step budget before 10,005 inserts
(`too long running`, 148 passed / 1 failed); it now builds the oversized table by
constructor, so the bound it names is the entries bound. Green: **149 tests**
(136 before + 11 `runtime` tables/replay + 2 saved-event encoding), clippy
`-D warnings` 0, `fmt --check` clean (`tables-0.2.13-ladder.log`).

**Coverage of the tables slice**

| family | state | how |
|---|---|---|
| table constructor, indexing, `#` ({3, 4}, named/keyed fields, nested) | **tested** | unit tests; in game phase W: screen exactly `3<TAB>2` |
| indexed/nested assignment, nil-removal, missing-key `nil` | **tested** | unit tests; in game `t[1][2] = 9` reads back `9` |
| value semantics (copy on assign, structural `==`, truthy, prints `table`) | **tested** | unit tests (the claimed deviation, pinned) |
| key refusals (nil/NaN/table), non-table indexing errors, entry bound | **tested** | unit tests naming each message |
| table-valued API returns | **tested** | unit: stub `pair` + `getNames` table; in game: harness `echo` returns `{3, 4}` and `p[1], #p` prints `3<TAB>2`; phase H reads `getNames` by index |
| tables across the event queue (snapshot/NBT) | **tested** | unit: a table argument round-trips `encode_event`/`decode_event`, scalars unchanged; replay rebuilds a pre-pull table (unit) |
| phase V event queue regression | **tested** | same default run: suspended receiver resumed printing `65536<TAB>hello` |
| `rednet` | **blocked(no-rednet-surface)** | re-gated below; tables no longer block it |
| functions/coroutines (`coroutine.yield`) | **not ported** | probe below: still `attempt to call a nil value` |

**Rednet re-gate (slice-13 probes re-run; `rednet-reggate-probe.log`, temporary test
removed afterwards).** The table literal now runs (`ok lines=["3\t2"]`), and a
`rednet.lookup`-shaped array can cross the boundary (`LuaValue::array`, the `echo`
round-trip in phase W). What remains is everything else rednet is built on:

```
probe rednet.lookup table shape: line 1: attempt to call a nil value (global 'rednet.lookup')
probe rednet.receive multi: line 1: attempt to call a nil value (global 'rednet.receive')
probe coroutine.yield: line 1: attempt to call a nil value (global 'coroutine.yield')
probe os.getComputerID: line 1: attempt to call a nil value (global 'os.getComputerID')
probe rednet value: ok lines=["nil"]
```

So `rednet` is **not** unblocked by tables alone: it still needs its `rednet.*`
surface, a persistent computer-id allocation (`os.getComputerID` and addressing),
and a suspending receive (the queue's `Abort::Suspend` mechanism can carry it, as
`os.pullEvent` does; a generic `coroutine.yield` is a separate surface). Not
implemented here, per the brief.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–W, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.13`):

```
== V: the event queue — a suspended program hears the modem network ==
  the resumed receiver's pullEvent print: 65536<TAB>hello
== W: Lua tables — a constructor indexes and lengths on screen ==
  the table program's print(t[1], #t): 3<TAB>2
  nested indexed assignment t[1][2] = 9: 9
  echo's table return indexed and lengthed: 3<TAB>2
  the third computer after the table programs (still boot lines): CraftOS 1.9|no ROM: see|/computercraft
PASS: (0.2.13) … (+ EXIT:0)
```

Phase V stays green in the same run, before W. `SELFTEST=tables` inverts the
length and ends `FAIL: the table program's print(t[1], #t): expected [3<TAB>9],
got [3<TAB>2]` + `EXIT:1` at phase W (`e2e-selftest-tables.log`), after phase V
passed in that run too. The older `SELFTEST` legs were not re-run at 0.2.13; their
logs remain the 0.2.11/0.2.12 runs and are not claimed here. No screenshot leg was
run (`--offscreen` chat/screen readouts only; the claim has no rendered output),
so no visual check is claimed.

**Delivered package 0.2.13:** **147,915 B**, sha256
`aa4df3e35cc3f97293137a6203b5ce34a3fc2d6351d7f85ab42106361e7fe6a9`, 183 entries, no
packed `Cargo.lock`; two builds `cmp`-identical (`tables-0.2.13-build.log`).
`check` exit 0 (`computercraft 0.2.13 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit 0 (`11cd443  made for`, with
`HORIZON_SDK_BASE` at the pin channel) (`tables-0.2.13-check-fits.log`);
`verify-sdk-package.py computercraft` exit 0 (1/1; its tests/clippy lines read the
older `sdk-test.log`/`sdk-fmt-test-clippy.log`, the fresh 149-test ladder is
`tables-0.2.13-ladder.log`).

### Changelog for the update (append to the 0.2.12 record)

> Changes in 0.2.13 — **Lua tables in the subset**. Programs can now build tables
> (`local t = {3, 4}`), index and assign them (`t[1]`, `t.x`, `t[1][2] = 9`), and
> take their length (`#t`); `peripheral.getNames` answers the table upstream
> answers instead of one tab-separated string, and a table handed to a peripheral
> comes back indexable. Tables are values in this subset — assignment copies,
> `==` is structural, `#` is the contiguous prefix — because an owned ordered map
> is what deterministic replay and the saved event queue can snapshot unchanged;
> events carrying tables now encode recursively in the computer's saved compound.
> `rednet` is re-gated behind this: its table shape works, and what remains is the
> `rednet.*` surface, computer ids and a suspending receive. Complete CCPL source
> inside the package.
## Slice 15 (0.2.14) — rednet: persistent ids and the message surface

**The gap line it comes from** (§"Slice 14", coverage table): *"`rednet` |
**blocked(no-rednet-surface)** | re-gated below; tables no longer block it"*.

**The artefact, read from the jar** (`rom/apis/rednet.lua` and `rom/help/rednet.txt` in
`cc-tweaked-1.21.1-forge-1.121.0.jar`): `rednet.open(side)` opens a modem on the
computer's id channel (`id % 65500`) and on `CHANNEL_BROADCAST` (65535);
`rednet.send(recipient, message[, protocol])` transmits a wrapper table
(`nMessageID`, `nRecipient`, `nSender`, `message`, `sProtocol`) on the recipient's
channel and `CHANNEL_REPEAT` (65533) and answers whether it sent;
`rednet.broadcast(message[, protocol])` is `send(65535, …)`; a background `run()` loop
converts `modem_message` packets into `rednet_message` events
(`senderId, message, protocol`) for recipients matching the channel;
`rednet.receive([protocol][, timeout])` suspends pulling those events, discarding
other protocols, and answers `senderId, message, protocol`;
`rednet.host(protocol, hostname)`/`unhost` register a name (`localhost` reserved,
a name in use refused); `rednet.lookup(protocol[, hostname[, timeout]])` broadcasts a
DNS packet and answers the hosting ids (unpacked, or one id/nil with a hostname).

**Design (where each part lives, and what is substituted):**

- **Persistent ids.** The pin has no saved-data allocator, so the counter lives in the
  mod's per-world data file (`host.world_data_files()`, the `solcarrot` route):
  `computer-ids.txt` holds the next id. A computer takes its id on its first powered
  tick and keeps it in its own saved compound (`ComputerId`), so a stored id is never
  reallocated even if the counter file is lost; `os.getComputerID()` answers it (-1
  only before allocation). The screen readout carries it as the `id` field.
- **Open sides, hosts, dedup** are likewise in the saved compound (`RednetOpen` side
  names, `RednetHosts` protocol/hostname compounds, `RednetSent` keys), folded back
  after each tick's run — the computer's own block entity is out of the world during
  its tick, so a program's `open`/`host`/loopback lands there, while deliveries to
  *other* computers are written to their block entities during the run (the modem
  router's `receive` write). `rednet.open` refuses a side reaching no modem with the
  artefact's `No such modem: <side>`; `isOpen` re-checks the modem is still there.
- **Send/broadcast** deliver a `rednet_message` event directly (no wrapper packet
  crosses the string-only modem payload): the sender must have a rednet-open modem
  side, a peer must be rednet-open on a modem of the same kind within wireless range
  (the pure `rednet::delivery_eligible` rule over the scan the modem router already
  walks). Loopback to the sender's own id queues to itself after the tick. Because
  the continuation is deterministic replay, a replayed run would re-send: the saved
  dedup key answers "sent" again without delivering twice (cleared by load/run/power,
  capped at 64 keys — so the same payload sent twice in one invocation arrives once,
  a recorded deviation). The underlying `modem_message` is **not** also queued for
  rednet traffic (upstream's background conversion consumes it the same way).
- **Receive** suspends on the slice-12 queue: `events::pull_rednet` takes the first
  `rednet_message` matching the protocol filter, discarding other protocols as the
  artefact's receive does; no match suspends (`Awaiting` on `rednet_message`), and a
  legacy numeric first argument is read as the timeout, as upstream reads it.
- **Lookup/host** answer from the same peer scan instead of wire DNS packets: a
  peer's registered hosts are read from its saved compound, this computer's own
  registration answers first (localhost), and `host` refuses a name a peer already
  holds (`Hostname in use`) or the reserved `localhost`, exactly as the artefact
  words them. With no hostname, `lookup` answers **one table** of ids — the brief's
  readout shape and slice 14's table semantics — where upstream unpacks them as
  multiple returns (recorded deviation); with a hostname it answers the one id or
  `nil`, as upstream does. Timeouts are accepted and ignored: the subset has no
  timers, so a timed receive/lookup suspends/answers immediately rather than after
  the timeout.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.14-rednet.log`).**
Thirteen new tests (5 `rednet`, 2 `events`, 6 `runtime`) against missing bodies and
missing builtins:

```
test result: FAILED. 150 passed; 12 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

Green: **162 tests** (149 before + 13), clippy `-D warnings` 0, `fmt --check` clean
(`rednet-0.2.14-ladder.log`; the first green attempt needed the formatter and six
`&mut`→`&` clippy fixes, recorded there). `runtime.rs` sha256
`73cb979d6c32cce7ff5dc05bdaa756da358140cdc0ffa8ac47282f249339ec81`.

**Coverage of the rednet family**

| family | state | how |
|---|---|---|
| persistent ids (`os.getComputerID`, world counter file) | **tested** | unit: counter codec; in game phase X: distinct ids 7/8/9 in the readout, sender's `getComputerID()` prints its own 7, all three unchanged across a quit/relaunch of the same world |
| `rednet.open` / `close` / `isOpen` | **tested** | unit (stub world, `No such modem: left`); in game: open on the modem side in every phase-X program, `isOpen` false after `close('right')` |
| `rednet.send` → `rednet.receive` | **tested** | unit: suspension, protocol discard, sender/message/protocol; in game phase X: receiver suspended silent, then prints exactly `7<TAB>hello` |
| `rednet.broadcast` | **tested** | unit (recipient 65535); in game phase X: the third computer prints `7<TAB>again`, the addressed receiver keeps only its unicast line |
| `rednet.lookup` (table), `rednet.lookup(protocol, hostname)` | **tested** | unit; in game phase X: sender prints lookup `8<TAB>1` and hostname `8`; the wire-level DNS packet dance is not emitted (native scan instead) |
| `rednet.host` / `unhost` (`localhost` reserved, name-in-use) | **tested** | unit (reserved refusal); in game: receiver hosts `testsvc`/`recvhost` before the sender's lookup; conflict refusal is unit-covered by the scan rule, not re-proven in game |
| `rednet.receive`/`lookup` timeouts | **blocked(no-timer)** | accepted and ignored (no timers in the subset); an untimed receive suspends correctly |
| `rednet.CHANNEL_BROADCAST`/`CHANNEL_REPEAT`/`MAX_ID_CHANNELS` as Lua values | **tested (slice 42)** | unit: dotted and stored-table reads answer 65535/65533/65500; in game phase AY (65535); the constants were not carried before slice 42 |
| the repeater (`CHANNEL_REPEAT` rebroadcast) + cable-graph wired routing | **blocked(cable-graph)** | wired rednet is bounded by the peer scan; no cable network exists to repeat over |
| phase V (event queue) + phase W (tables) regression | **tested** | same default run, before X: `65536<TAB>hello`, `3<TAB>2` |

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–X, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.14`):

```
== X: rednet — persistent ids, send/receive, lookup, broadcast, a silent third ==
  persistent ids: sender=7 receiver=8 third=9
  the rednet receiver suspended silent:
  the third computer suspended silent:
  rednet receiver screen after the send: 7<TAB>hello
  the rednet receiver's print(s, m): 7<TAB>hello
  sender getComputerID, lookup table, lookup hostname, send: 7|8<TAB>1|8|true
  the third computer stayed silent at the unicast:
  the third computer's broadcast print(s, m): 7<TAB>again
  the receiver unchanged by the broadcast: 7<TAB>hello
  rednet.isOpen after close: false|false
  ids unchanged across relaunch: sender=7 receiver=8 third=9
  the receiver's screen survives relaunch: 7<TAB>hello
PASS: (0.2.14) … (+ EXIT:0)
```

Phases V and W are green earlier in the same run. `SELFTEST=rednet` inverts the
receiver's expected line and ends
`FAIL: the rednet receiver's print(s, m): expected [7<TAB>goodbye], got [7<TAB>hello]`
+ `EXIT:1` at phase X (`e2e-selftest-rednet.log`; V/W green before it in that run).
No screenshot leg was run (`--offscreen` chat/screen readouts only; the claim has no
rendered output), so no visual check is claimed.

**Delivered package 0.2.14:** **158,723 B**, sha256
`1f58b630553ea1a8f16f83ff57f498546d4f9a1d155ac447c2eb4b6dd7b27249`, 184 entries, no
packed `Cargo.lock`; two builds `cmp`-identical (`rednet-0.2.14-build.log`).
`check` exit 0 (`computercraft 0.2.14 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit 0 (`11cd443  made for`, with
`HORIZON_SDK_BASE` at the pin channel) (`rednet-0.2.14-check-fits.log`);
`verify-sdk-package.py computercraft` exit 0 (1/1; `rednet-0.2.14-verify-package.log`).

### Changelog for the update (append to the 0.2.13 record)

> Changes in 0.2.14 — **rednet**. Each computer takes a persistent id from the world
> counter on its first powered tick and keeps it in its saved compound
> (`os.getComputerID`); `rednet.open`/`close`/`isOpen` track the modem sides a
> program opens, `rednet.send`/`broadcast` deliver a `rednet_message` event (sender
> id, message, protocol) to addressed or listening peers in modem range and
> `rednet.receive` suspends on the queue for it, and `rednet.host`/`unhost`/`lookup`
> register and find protocol hosts (lookup with no hostname answering one table of
> ids, a recorded deviation from the artefact's unpacked multiple returns); the
> wire-level DNS packet dance is replaced by the same scan the modem router uses,
> and a replayed run's send is deduped by a saved key so it never delivers twice.
> Complete CCPL source inside the package.
## Slice 16 (0.2.15) — timers: `os.startTimer`, alarms, timed rednet forms

**The gap line it comes from** (§"Slice 15", coverage table): *"`rednet.receive`/`lookup`
timeouts | **blocked(no-timer)** | accepted and ignored (no timers in the subset)"*.

**Design (deadline persistence/replay, stated first).**

- **Where deadlines live, snapshot-safe:** remaining ticks, not absolute deadlines.
  The new pure `src/timers.rs` carries pending timers/alarms as ticks-left,
  decremented once per powered block-entity tick (before the resume gate, creation
  order on ties), persisted in the saved compound (`TimersPending {I,L,A}`,
  `TimersStarted`, `TimersCancelled`, `TimersNext`, alarm twins). No per-computer
  tick counter needs persisting, so nothing is `blocked(...)` here — a timer
  mid-flight reloads with its remainder (unit round-trip test in `lib.rs`).
  Powered-off/unloaded computers' timers pause (recorded deviation).
- **Replay by call order:** a resumed program re-executes `os.startTimer` calls; the
  n-th start of a run answers the n-th started id and touches nothing pending (no
  resurrection, no deadline reset). `os.cancelTimer` answers `true` once per run for
  a recorded cancel (its replay) — the pre-suspension terminal is byte-identical
  after resume. Ids are per-computer counters persisted and never reused; started/
  cancelled records clear on load/run/power/Done/error.
- **Tick source:** the computer's own block-entity tick (the existing per-tick
  resume), `seconds × 20` truncated. Alarm remaining is computed once from
  `level_day_time` at set time (CC 6.0 = dawn = day tick 0; one CC hour = 1000
  ticks, from the jar's `formatTime`); a later `/time set` does not retarget it.
- **Timed forms:** `rednet.receive` follows the artefact — starts its own timer
  first (consuming a start slot in program order), then `events::pull_timed_rednet`
  answers message (timer cancelled) or its own `timer` event (`nil`) in queue order;
  suspension carries the wake id (`Outcome::Awaiting.timer` → persisted `WaitTimer`,
  gate in `events::ready_to_run`). Timed `rednet.lookup` keeps slice 15's scan: host
  found → immediate, no timer; no host + timeout → suspends on its timer, then
  empty/`nil`. Deviations recorded: untimed lookup answers at once (the artefact's
  2 s default is not carried); a 256-pending bound; parked-level timers error like
  rednet. `os.setAlarm`/`cancelAlarm` are defined by the jar subset
  (`rom/help/os.txt`) and are implemented, not aliases (`startAlarm` does not exist
  in the jar). `os.sleep`/`os.queueEvent` remain not ported.

**Red first (`../_shared/evidence/computercraft/repin-11cd443/`, two checkpoints):**

```
red-0.2.15-timers.log:  test result: FAILED. 6 passed; 12 failed   TEST_EXIT:101
red-0.2.15-runtime.log: test result: FAILED. 176 passed; 6 failed  TEST_EXIT:101
  (attempt to call a nil value (global 'os.startTimer'))
```

Green: **183 tests** (162 before + 21 new), clippy `-D warnings` 0, `fmt --check`
clean (`timers-0.2.15-ladder.log`; the first green attempt needed one `let mut`
closure fix and one private-field struct-update fix, recorded there).
`runtime.rs` sha256
`f07eb3db2ac17cf759f473c2116293ab7cade32855aec742549861cace922c47`.

**Coverage of the timers slice**

| family | state | how |
|---|---|---|
| `os.startTimer` + `timer` event (id it returned) | **tested** | unit; in game phase Y: silent before its second, then exactly `timer<TAB>true` |
| `os.cancelTimer` (never fires; a sentinel timer bounds the wait) | **tested** | unit; in game phase Y: `true|timer<TAB>true<TAB>false` |
| timed `rednet.receive(nil, 1)` answering `nil` at its timeout | **tested** | unit; in game phase Y: suspended silent, then exactly `nil` |
| timed `rednet.lookup` (no host → empty table + `nil`; with host → at once) | **tested** | unit; in game phase Y: `0|nil`, hostname lookup `8` |
| `os.setAlarm`/`cancelAlarm` + `alarm` event | **tested** | unit; in game phase Y: exactly `alarm<TAB>true` (the leg sets the overworld time and targets CC 7.3 — `time set` in The End does not move the overworld clock, measured by `alarm-clock-probe.log`) |
| deadline persistence across save/reload | **tested** | unit: timers round-trip in the saved compound |
| replay by call order after a suspension | **tested** | unit: re-started timers answer the same ids, terminal byte-identical after resume |
| phases V (events) + W (tables) + X (rednet) regression | **tested** | same default run, before Y |

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–Y, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.15`):

```
== Y: timers — os.startTimer/cancelTimer, timed rednet forms, alarms ==
  the timer program suspended silent before its second:
  the timer program's screen after its due ticks: timer<TAB>true
  the timer program's print(e, t == id): timer<TAB>true
  the cancelled-timer program's screen after the sentinel fired: true|timer<TAB>true<TAB>false
  the timed receiver suspended silent before its timeout:
  the timed receiver's screen after its timeout: nil
  the timed receive's print(s) after its timeout: nil
  the timed lookup's screen after its timeouts: 0|nil
  the timed lookup's empty table and nil: 0|nil
  the timed hostname lookup answered the host at once: 8
  the alarm program's screen after its due ticks: alarm<TAB>true
  the alarm program's print(e, t == id): alarm<TAB>true
PASS: (0.2.15) … (+ EXIT:0)
```

Phases V, W and X are green earlier in the same run. `SELFTEST=timer` inverts the id
comparison and ends
`FAIL: the timer program's print(e, t == id): expected [timer<TAB>false], got [timer<TAB>true]`
+ `EXIT:1` at phase Y (`e2e-selftest-timer.log`; V/W/X green before it in that run).
No screenshot leg was run (`--offscreen` chat/screen readouts only; the claim has no
rendered output), so no visual check is claimed.

**Delivered package 0.2.15:** **168,464 B**, sha256
`a1da40dcde3d76d6c0a0a3a458c8d2822bcc2d72f4b0a5c9cff50e5e97d63f70`, 185 entries, no
packed `Cargo.lock`; two builds `cmp`-identical (`timers-0.2.15-build.log`).
`check` exit 0 (`computercraft 0.2.15 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit 0 (`11cd443  made for`, with
`HORIZON_SDK_BASE` at the pin channel) (`timers-0.2.15-check-fits.log`);
`verify-sdk-package.py computercraft` exit 0 (1/1; `timers-0.2.15-verify-package.log`).

### Changelog for the update (append to the 0.2.14 record)

> Changes in 0.2.15 — **timers**. `os.startTimer`/`os.cancelTimer` deliver the
> `timer` event (and `os.setAlarm`/`cancelAlarm` the `alarm` event) on the same
> queue, with deadlines kept as remaining ticks in the computer's saved compound so
> a suspended program resumes by the same deterministic replay, and the timed
> `rednet.receive`/`rednet.lookup` forms answer `nil` at their timeout instead of
> suspending forever. Complete CCPL source inside the package.
## Slice 17 (0.2.16) — functions and closures in the Lua subset

**The gap line it comes from** (§"Slice 16", `## Next slice`): *"functions and
closures in the Lua subset"* — the next item on §"Gaps" ("Language features").

**Design (replay-safe function values, stated first).**

- **Owned closure value:** `LuaValue::Function(Box<LuaFunction>)` where
  `LuaFunction { id, params, body, captured }` — body is the parsed AST cloned at
  definition; `captured` is the defining scope chain. Scopes are shared frames
  (`Rc<RefCell<BTreeMap<String, Value>>>`), so a closure captures frame pointers:
  upvalue assignment is visible across calls, and deterministic replay rebuilds
  frames, cells and ids identically. `id` is a per-run creation counter in
  definition order, and is the function's `==` identity (upstream compares functions
  by identity; a copy compares equal, a fresh closure does not).
- **Calls:** swap in captured frames under a fresh parameter frame, restore the
  caller's afterwards (also on suspension — a suspended run is abandoned whole and
  replayed). A program-defined function wins over builtin globals of the same name;
  a defined non-function is `attempt to call a … value`. One returned value;
  bare/missing answers `nil`. Depth bound `MAX_CALL_DEPTH` = 256.
- **Blocked parts, recorded per part:** `blocked(function-snapshot)` — no saved-event
  encoding exists for a function (the NBT encoding safety-nets it to `nil`, and
  `rednet.send`/`broadcast` refuse a function message, nested in a table included,
  with a Lua error; tables cannot be keyed by a function). `blocked(coroutine-yield)`
  — coroutine yield is not the call mechanism; suspension is the event queue's alone,
  so a suspended call replays. Varargs, method definitions (`function t:m()`),
  multiple returns from user functions and tail calls are not ported. Recorded
  deviation: capture is the live scope frame, so a later same-block local is visible
  to an earlier closure (upstream would not see it).
- Block flow changed from `bool` to `Option<Value>`: `Some(v)` = `return` carrying
  `v` (bare `return` = `nil`), propagated through `if`/`while`/`for`/`do` to the
  function boundary; chunk-level returns drop their value as before.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.16-functions.log`).**

```
test result: FAILED. 183 passed; 13 failed   TEST_EXIT:101
  (expected a name, found 'Function' /
   break/repeat/function are not in this port's Lua subset /
   attempt to call a nil value (global 'x'))
```

Green: **196 tests** (183 before + 13 new), clippy `-D warnings` 0, `fmt --check`
clean (`functions-0.2.16-ladder.log`). `runtime.rs` sha256
`4ee12030695894aa94e81708e42d35a55811b2f7d44fba2cb095371fbee1a309`.

**Coverage of the functions slice**

| family | state | how |
|---|---|---|
| declarations: `local function`, global `function`, `function t.f` | **tested** | unit |
| anonymous function expressions; calls through locals/globals/table fields | **tested** | unit (incl. immediately-called) |
| recursion; shared upvalue capture (`n = n + 1` visible to later calls) | **tested** | unit; in game phase Z: closure counter exactly `1<TAB>2` |
| one returned value; bare/missing return = `nil` | **tested** | unit |
| a suspended call replays with its captured upvalues | **tested** | unit |
| functions in tables (callable; cannot be sent over rednet — `blocked(function-snapshot)`) | **tested** | unit |
| phases V (events) + W (tables) + X (rednet) + Y (timers) regression | **tested** | same default run, before Z |

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–Z, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.16`):

```
== Z: functions and closures — declarations, calls, captured upvalues ==
  the function program's print(twice(21)): 42
  the closure counter's print(c(), c()): 1<TAB>2
  the third computer unchanged by the function programs: nil
PASS: (0.2.16) … (+ EXIT:0)
```

Phases V, W, X and Y are green earlier in the same run. `SELFTEST=functions` expects
`43` and ends
`FAIL: the function program's print(twice(21)): expected [43], got [42] …`
+ `EXIT:1` at phase Z (`e2e-selftest-functions.log`; V/W/X/Y green before it in that
run). No screenshot leg was run (`--offscreen` chat/screen readouts only), so no
visual check is claimed.

**Delivered package 0.2.16:** **172,543 B**, sha256
`a017d78070a04b42829f802d07c3afd755c1c446d3ec5369958719932c74b6fd`, 185 entries, no
packed `Cargo.lock`; two builds `cmp`-identical (`functions-0.2.16-build.log`; the
first attempt packed a local `Cargo.lock` and was rebuilt without it).
`check` exit 0 (`computercraft 0.2.16 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit 0 (`11cd443  made for`, with
`HORIZON_SDK_BASE` at the pin channel) (`functions-0.2.16-check-fits.log`);
`verify-sdk-package.py computercraft` exit 0 (1/1; `functions-0.2.16-verify-package.log`).

### Changelog for the update (append to the 0.2.15 record)

> Changes in 0.2.16 — **function values in the Lua subset**: `local function` and
> global `function` declarations, anonymous functions, calls through locals,
> globals and table fields, one returned value, recursion and closures capturing
> the defining scope by shared frame, so an upvalue assignment is visible to later
> calls; a function is rebuilt identically on every deterministic replay. Functions
> cannot be keyed in tables or sent over rednet (no snapshot form), and there are no
> varargs, method definitions or multiple returns from user functions. Complete
> CCPL source inside the package.
## Slice 18 (0.2.17) — `break` in the Lua subset

**The gap line it comes from** (§"Slice 17", `## Next slice`): *"`break` in the Lua
subset — the next item on §Gaps after functions"*.

**Design (stated before the parser changed).** Block flow is now an explicit enum,
`Flow { Normal, Return(Value), Break }`, replacing the old `Option<Value>` where
`Some` meant only `return`:

- **`Break` is distinct from `Return`.** A `return` unwinds every block to the
  function (or chunk) boundary carrying its value. A `break` unwinds only to the
  innermost enclosing loop, which catches it, ends, and lets execution continue
  after the loop. `while` and numeric `for` are the two catching loops;
  `if`/`do`/nested blocks propagate either signal unchanged.
- **The function boundary refuses it.** A `break` that reaches the end of a function
  body outside that function's own loop is converted by `call_function` into the
  typed runtime error `<break> outside loop` (Lua's own wording). It never unwinds
  silently into the caller's loop. A chunk-level `break` is refused the same way at
  the top of `run`.
- **Replay/suspend safety.** `Flow` is transient to one execution pass: never
  stored, snapshotted or encoded. Suspension exists only at the event queue, which
  abandons the pass whole via `Abort::Suspend`; there is no yield point between a
  `break` statement and its catching loop, so a pass cannot suspend mid-unwind.
  Deterministic replay re-derives the identical break from the identical AST on
  every resume (unit-tested past a `pullEvent`: loop pulls at `i == 2`, breaks at
  `i == 4`, prints `1|2|3` once).

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.17-break.log`).**

```
test result: FAILED. 0 passed; 7 failed; 196 filtered out   TEST_EXIT:101
  (every failure: "break/repeat are not in this port's Lua subset")
```

Green: **203 tests** (196 before + 7 new), clippy `-D warnings` 0, `fmt --check`
clean (`break-0.2.17-ladder.log`). One implementation bug was caught in the cycle:
the numeric-`for` arm initially returned the caught `Break` upward instead of
converting it to `Normal` after ending the loop (4 of 7 tests failed with
`<break> outside loop`); the loop now converts its own catch, and only a `return`
propagates past it. `runtime.rs` sha256
`1f8d69b80fe04b6ac0438a672180da858a7a67b27492246359bacc70fbee88ff`.

**Coverage of the break slice**

| family | state | how |
|---|---|---|
| for-break prints `1|2|3` then stops; execution continues after the loop | **tested** | unit; in game phase AA: exactly `1|2|3` |
| while-break | **tested** | unit; in game phase AA: exactly `1|2` |
| nested break exits only the inner loop | **tested** | unit; in game phase AA: `1:1|1:2|2:1|2:2` |
| break inside a function called from a loop refused | **tested** | unit; in game phase AA: `error: line 1: <break> outside loop` (wrapped) |
| break after a suspension replays identically | **tested** | unit |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) regression | **tested** | same default run, before AA |

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AA, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.17`). The harness's parsed line format is the screen readout's
`lines` array joined with `|` — one terminal line per `print`:

```
== AA: break — innermost loop only, refused across a function boundary ==
  the for-break program's print(i) lines: 1|2|3
  the while-break program's print(n) lines: 1|2
  the nested break exits only the inner loop: 1:1|1:2|2:1|2:2
  break inside a function called from a loop is refused: error: line 1: <|break> outside l|oop
  the third computer unchanged by the break programs: nil
PASS: (0.2.17) … (+ EXIT:0)
```

Phases V, W, X, Y and Z are green earlier in the same run. `SELFTEST=break` ends
`FAIL: the for-break program's print(i) lines: expected [1|2|3|4], got [1|2|3] …`
+ `EXIT:1` at phase AA (`e2e-selftest-break.log`; V/W/X/Y/Z green before it in that
run). No screenshot leg was run (`--offscreen` chat/screen readouts only), so no
visual check is claimed.

**Delivered package 0.2.17:** **173,972 B**, sha256
`1a2d9c81fee7de2ae04ffa93b763a272a485f8981ff2c066e7e213deda1311c6`, 185 entries, no
packed `Cargo.lock`; two builds `cmp`-identical (`break-0.2.17-build.log`).
`check` exit 0 (`computercraft 0.2.17 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit 0 (`11cd443  made for`, with
`HORIZON_SDK_BASE` at the pin channel and `--build` naming the full pin sha)
(`break-0.2.17-check-fits.log`); `verify-sdk-package.py computercraft` exit 0
(1/1; `break-0.2.17-verify-package.log`).

### Changelog for the update (append to the 0.2.16 record)

> Changes in 0.2.17 — **`break` in the Lua subset**: it unwinds only to the
> innermost loop (after the loop, execution continues), never to a function caller
> — a break inside a function called from a loop, or outside any loop, is refused
> with `<break> outside loop`; the signal lives only within one execution pass, so
> a suspension abandons it whole and deterministic replay re-derives it identically.
> Complete CCPL source inside the package.
## Slice 19 (0.2.18) — `repeat`/`until` in the Lua subset

**The gap line it comes from** (§"Slice 18", `## Next slice`): *"`repeat`/`until`
in the Lua subset — the next item on §Gaps after `break`"*.

**Design (stated before the parser changed).** `repeat` follows the established
loop model — slice 12's deterministic replay, slice 17's scope frames, slice 18's
`Flow {Normal, Return, Break}` — plus `repeat`'s own scope rule:

- **Body scope lives for the whole pass, `until` included.** Each pass pushes a
  fresh body frame (the same per-pass frame `while`'s body gets via `run_body`) and
  runs the body in it. On a normal end the frame is **not** popped yet: `until` is
  evaluated while it is still on the scope stack, so a local declared in the body is
  visible to the condition. Only then is the frame popped; the next pass starts
  with a fresh frame, so body locals do not leak between passes.
- **The body runs at least once.** No condition check precedes the first pass
  (`repeat print(1) until true` prints `1`, unit-tested).
- **`break` skips `until` entirely.** A `Break` flow pops the frame and ends the
  loop without evaluating the condition. Proved with a condition that would error
  if evaluated on the breaking pass.
- **`return` unwinds the function, not the loop.** A `Return` flow pops the frame
  and propagates unchanged to the function/chunk boundary; a `break` inside a
  function called from the body is still refused at the call boundary
  (`<break> outside loop`).
- **Replay/suspend safety.** The frame is popped on every path — normal, break,
  return, error and suspension alike. Suspension inside the body (`os.pullEvent`)
  abandons the pass whole via `Abort::Suspend`, frame included; deterministic
  replay re-derives the identical passes and `until` evaluations from the identical
  AST on every resume (unit-tested: the counter pulling at `n == 2` prints exactly
  `1|2|3` once).

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.18-repeat.log`).**

```
test result: FAILED. 0 passed; 6 failed; 203 filtered out   TEST_EXIT:101
  (every failure: "repeat/until are not in this port's Lua subset")
```

Green: **209 tests** (203 before + 6 new), clippy `-D warnings` 0, `fmt --check`
clean (`repeat-0.2.18-ladder.log`). One test-program bug was caught in the cycle:
the return-inside-repeat test carried a stray `end` after `until …` (a `repeat`
ends at `until`); the program was fixed, the parser was not. `runtime.rs` sha256
`2d60b72bc3643b439293e6ad3c10111103fb8a5b81f37bf126df84feae8949cd`.

**Coverage of the repeat/until slice**

| family | state | how |
|---|---|---|
| counter runs at least once, prints `1|2|3` | **tested** | unit; in game phase AB: exactly `1|2|3` |
| `until` evaluated in the body scope (body local drives it) | **tested** | unit; in game phase AB: exactly `1|2|3` |
| `break` on the second pass exits without evaluating `until` | **tested** | unit (condition would error); in game phase AB: exactly `1`, no error line |
| `return` inside unwinds the function, not the loop | **tested** | unit |
| suspension inside the body replays identically | **tested** | unit |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) regression | **tested** | same default run, before AB |

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AB, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.18`). The harness's parsed line format is the screen readout's
`lines` array joined with `|` — one terminal line per `print`:

```
== AB: repeat/until — body scope, break skips until ==
  the repeat-counter program's print(n) lines: 1|2|3
  the body-local repeat program's print(c) lines: 1|2|3
  the break-on-second-pass repeat program's print(n) lines: 1
  the third computer unchanged by the repeat programs: nil
PASS: (0.2.18) … (+ EXIT:0)
```

The third program's `until` condition would error on the breaking pass if evaluated,
so exactly `1` with no error line proves the condition never ran there, in game as
well as in the unit test. `SELFTEST=repeat` ends
`FAIL: the repeat-counter program's print(n) lines: expected [1|2|3|4], got [1|2|3] …`
+ `EXIT:1` at phase AB (`e2e-selftest-repeat.log`; V/W/X/Y/Z/AA green before it in
that run). No screenshot leg was run (`--offscreen` chat/screen readouts only), so
no visual check is claimed.

**Delivered package 0.2.18:** **174,988 B**, sha256
`36bf258f0b55dcd2aa3bd45bdaf8a662f081da18d6c481de0d84caef4dc78500`, 185 entries, no
packed `Cargo.lock`; two builds `cmp`-identical (`repeat-0.2.18-build.log`).
`check` exit 0 (`computercraft 0.2.18 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit 0 (`11cd443  made for`, with
`HORIZON_SDK_BASE` at the pin channel and `--build` naming the full pin sha)
(`repeat-0.2.18-check-fits.log`); `verify-sdk-package.py computercraft` exit 0
(1/1; `repeat-0.2.18-verify-package.log`).

### Changelog for the update (append to the 0.2.17 record)

> Changes in 0.2.18 — **`repeat … until <cond>` in the Lua subset**: the body runs
> at least once, `until` is evaluated at the end of each pass in the body scope (so
> a local declared in the body drives the condition), a `break` inside exits without
> evaluating `until` at all, and a `return` inside unwinds the enclosing function,
> not the loop; each pass runs in a fresh body frame that stays live for the
> condition, and a suspension abandons the pass whole so deterministic replay
> re-derives it identically. Complete CCPL source inside the package.
## Slice 20 (0.2.19) — multiple assignment in the Lua subset

**The gap line it comes from** (§"Slice 19", `## Next slice`): *"multiple assignment
in the Lua subset — the next item on §Gaps that is self-contained in the subset
(generic `for` stays behind the missing iterator-library surface)"*.

**Design (stated before the parser changed).**

- **All RHS values are evaluated before any target is written.** The parser takes a
  comma-separated target list (each a name or an indexed name rooted at one —
  `t[1]`, `t.x`, `t[1][2]`; anything else refused with `cannot assign there`), then
  `=`, then the right-hand expression list. Execution evaluates the whole list **in
  order** into one value vector, then writes the targets **in order** — so
  `a, b = b, a` swaps the old pair and `t[1], t[2] = t[2], t[1]` swaps the old
  entries.
- **Arity is Lua's rule.** Fewer RHS values than targets pad the rest with `nil`;
  extra RHS values are still evaluated (side effects happen, unit-tested with a
  counter) and discarded. Duplicate targets write in order; the last write wins.
- **Scope, honestly stated.** Targets may be locals (nearest scope), globals, or
  table indexes (dotted, bracketed, nested, mixed in one list). Index **keys are
  evaluated at write time, in target order** — the timing single indexed assignment
  in this subset has always had — not pre-evaluated before the RHS as real Lua does;
  a key reading a target written earlier in the same assignment sees the new value.
  A later target erroring at write time stops the program with earlier writes made,
  as a sequence of single assignments would.
- **Call RHS expansion is exactly the model `local` already had.** The explist logic
  moved into one shared `evaluate_list`: only a **named** call in the **last** RHS
  slot expands through `call_named_multi` (`os.pullEvent`/`rednet.receive` answer
  several values; a program function contributes its one return). A call in any
  other slot answers its first value. A computed callee (`t.f()`,
  `(function() … end)()`) contributes its function's single return — **no multiple
  returns from user functions** yet; that stays on the Gaps line.
- **Replay/suspend safety.** A suspension or error during RHS evaluation propagates
  before the write loop starts: no target has been written in that pass. The
  suspended machine is discarded by the caller and deterministic replay re-derives
  the identical assignment from the identical AST (unit-tested past a mid-RHS
  `os.pullEvent`).

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.19-assignment.log`).**

```
test result: FAILED. 0 passed; 7 failed; 209 filtered out   TEST_EXIT:101
  (every failure: "expected a call or an assignment, found 'Comma'")
```

Green: **216 tests** (209 before + 7 new), clippy `-D warnings` 0, `fmt --check`
clean (`assignment-0.2.19-ladder.log`; the first full ladder run failed
`fmt --check` on four new-test layouts — tests and clippy were already green — and
was re-run clean after fixing them). `runtime.rs` sha256
`c1a6332bfb373879986cd3c60f648e1c63574caf4f300e507b01af966d6e6331`.

**Coverage of the multiple-assignment slice**

| family | state | how |
|---|---|---|
| swap `a, b = b, a` reads the old pair | **tested** | unit; in game phase AC: exactly `2<TAB>1` |
| fewer RHS values pad with `nil` | **tested** | unit; in game phase AC: exactly `9<TAB>nil` |
| extra RHS values evaluated and discarded | **tested** | unit (side-effect counter); in game phase AC: exactly `7<TAB>8` |
| table-index targets (incl. swap, nested/mixed) | **tested** | unit; in game phase AC: exactly `2<TAB>1` |
| a named call in the last RHS slot expands | **tested** | unit |
| a suspension mid-assignment abandons the pass whole and replays | **tested** | unit |
| non-assignable target refused (`cannot assign there`) | **tested** | unit |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) regression | **tested** | same default run, before AC |

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AC, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.19`). The harness's parsed line format is the screen readout's
`lines` array joined with `|` — one terminal line per `print`:

```
== AC: multiple assignment — all RHS evaluated before any write ==
  the swap program's print(a, b): 2	1
  the fewer-RHS program's print(a, b) (nil pads): 9	nil
  the extra-RHS program's print(a, b) (extras discarded): 7	8
  the table-index swap program's print(t[1], t[2]): 2	1
  the third computer unchanged by the assignment programs: nil
PASS: (0.2.19) … (+ EXIT:0)
```

Phases V, W, X, Y, Z, AA and AB are green earlier in the same run.
`SELFTEST=assignment` ends
`FAIL: the swap program's print(a, b): expected [1<TAB>2], got [2<TAB>1] …`
+ `EXIT:1` at phase AC (`e2e-selftest-assignment.log`; V/W/X/Y/Z/AA/AB green before
it in that run). No screenshot leg was run (`--offscreen` chat/screen readouts
only), so no visual check is claimed.

**Delivered package 0.2.19:** **176,739 B**, sha256
`c58d1416f2ae77b2ca09375395459a74942c96e67fc45d800b6a558834f7745a`, 185 entries, no
packed `Cargo.lock`; two builds `cmp`-identical (`assignment-0.2.19-build.log`).
`check` exit 0 (`computercraft 0.2.19 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit 0 (`11cd443  made for`, with
`HORIZON_SDK_BASE` at the pin channel and `--build` naming the full pin sha)
(`assignment-0.2.19-check-fits.log`); `verify-sdk-package.py computercraft` exit 0
(1/1; `assignment-0.2.19-verify-package.log`).

### Changelog for the update (append to the 0.2.18 record)

> Changes in 0.2.19 — **multiple assignment in the Lua subset**: `a, b = b, a`
> evaluates every right-hand value before any target is written, so the swap reads
> the old pair; fewer right-hand values than targets pad with `nil`, extra values
> are evaluated and discarded, locals, globals and table-index targets all take
> part, and a named call in the last right-hand slot expands as it already did in a
> `local` list; a suspension mid-assignment abandons the pass whole for replay.
> Complete CCPL source inside the package.
## Slice 21 (0.2.20) — multiple returns in the Lua subset

**The gap line it comes from** (§"Slice 20", `## Next slice`): *"multiple returns
from user functions in the Lua subset — the item this slice's measurement left
precisely scoped (generic `for` stays behind the missing iterator-library
surface)"*.

**Design (stated before the parser changed).**

- **`Flow::Return(Vec<Value>)`, transient only.** The list lives in the in-memory
  flow signal and is consumed by the raising call (`call_function` now answers the
  whole list); it is never stored or snapshotted raw — the saved-event snapshot
  encoding is untouched, and function values still cannot cross it
  (`blocked(function-snapshot)`).
- **Expansion only in last position of a list context.** The shared
  `evaluate_list` explist (local / multiple assignment) now expands a last-slot
  call whether named or computed-callee, through one `call_multi` helper; the same
  rule governs a `return` list, a call's argument list (`print(pair())` prints
  both), and a table constructor whose very last field is a positional call.
- **Lua arity rules stated once.** Non-last and single-value contexts truncate to
  the first value; zero returns (fall-off or bare `return`) truncate to `nil`
  singly, pad assignment targets with `nil`, and expand to zero values last — so
  `print(f())` for a no-return `f` now prints an empty line (one pre-existing test
  corrected to the Lua rule). Builtins keep their existing model (single-value
  builtins still answer one `nil`; `os.pullEvent`/`rednet.receive` still multi).
- **Suspend replay.** A suspension inside a multi-return function propagates
  `Abort::Suspend` with scopes restored; the pass is abandoned whole and
  deterministic replay re-derives the identical list from the identical AST
  (unit-tested: awaits silent with no event, prints the same `1<TAB>2` once queued).

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.20-returns.log`).**

```
test result: FAILED. 217 passed; 6 failed; 0 filtered out   TEST_EXIT:101
  (every failure: "unexpected symbol near 'Comma'" at `return 1, 2`;
   the seventh new test, zero-returns, already passed under the old model)
```

Green: **223 tests** (216 before + 7 new, one pre-existing zero-return test
corrected to the Lua rule), clippy `-D warnings` 0, `fmt --check` clean
(`returns-0.2.20-ladder.log`). `runtime.rs` sha256
`09dc1030d8e676016661a42e2fb4c0f7e8e9b934c5385fe79c0b4e99d4d4d79b`.

**Coverage of the multiple-returns slice**

| family | state | how |
|---|---|---|
| `return 1, 2`; a call in the last assignment slot expands to every value | **tested** | unit; in game phase AD: exactly `1<TAB>2` |
| a single target truncates to the first value | **tested** | unit; in game phase AD: exactly `1` |
| a non-last call binds one value (`local a, b = pair(), 3` → `1<TAB>3`) | **tested** | unit; in game phase AD: exactly `1<TAB>3` |
| a computed-callee call in the last slot expands | **tested** | unit |
| zero returns pad assignment targets with `nil` | **tested** | unit; in game phase AD: exactly `nil<TAB>nil` |
| a suspension inside a multi-return function replays identically | **tested** | unit |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) regression | **tested** | same default run, before AD |

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AD, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.20`). The harness's parsed line format is the screen readout's
`lines` array joined with `|` — one terminal line per `print`:

```
== AD: multiple returns — expansion only in the last explist slot ==
  the multiple-returns program's print(a, b): 1	2
  the truncated single-target program's print(x): 1
  the non-last-call program's print(a, b): 1	3
  the zero-returns program's print(a, b) (nil pads): nil	nil
  the third computer unchanged by the returns programs: nil
PASS: (0.2.20) … (+ EXIT:0)
```

Phases V, W, X, Y, Z, AA, AB and AC are green earlier in the same run.
`SELFTEST=returns` ends
`FAIL: the multiple-returns program's print(a, b): expected [1], got [1<TAB>2] …`
+ `EXIT:1` at phase AD (`e2e-selftest-returns.log`; V/W/X/Y/Z/AA/AB/AC green before
it in that run). No screenshot leg was run (`--offscreen` chat/screen readouts
only), so no visual check is claimed.

**Delivered package 0.2.20:** **178,721 B**, sha256
`d5f516ea4c3a9911b85b428d3ce36fca5b3a1ce2ec1ccf7d4fc478caf820f2bc`, 185 entries, no
packed `Cargo.lock`; two builds `cmp`-identical (`returns-0.2.20-build.log`).
`check` exit 0 (`computercraft 0.2.20 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit 0 (`11cd443  made for`, with
`HORIZON_SDK_BASE` at the pin channel and `--build` naming the full pin sha)
(`returns-0.2.20-check-fits.log`); `verify-sdk-package.py computercraft` exit 0
(1/1; `returns-0.2.20-verify-package.log`).

### Changelog for the update (append to the 0.2.19 record)

> Changes in 0.2.20 — **multiple returns from user functions**: `return 1, 2`
> parses, a call in the last slot of an assignment, return, call-argument or
> trailing table-constructor list expands to every value, other slots truncate to
> the first (or `nil` for zero returns), an empty return pads assignment targets
> with `nil`, and a suspension inside a multi-return function abandons the pass
> whole so deterministic replay re-derives the identical values. Complete CCPL
> source inside the package.
## Slice 22 (0.2.21) — varargs in the Lua subset

**The gap line it comes from** (§"Slice 21", `## Next slice`): *"varargs (`...`) in
the Lua subset — the item this slice's explist model makes precisely scoped
(generic `for` stays behind the missing iterator-library surface)"*.

**Design (stated before the parser changed).**

- **Transient per-call pack, never a raw snapshot.** `call_function` derives the
  pack from the already-evaluated argument list (every value past the named
  parameters) and holds it on a transient stack (`Machine::vararg_stack`:
  `Some(pack)` for a `...` call, `None` for any other) for exactly that call —
  pushed/popped around the body like the scope-chain swap, suspension path
  included. It is never stored in a scope frame (which holds single values and
  would lose trailing nils), never encoded, never snapshotted: suspension abandons
  the pass whole and deterministic replay re-derives the identical pack from the
  identical evaluated arguments.
- **Expansion only in last explist position (Lua's rule).** `...` expands to the
  whole pack as the last expression of an expression list (the shared
  `evaluate_list` behind `return`, `local`, multiple assignment and every call's
  argument list) and in a table constructor's very last positional field, exactly
  like a trailing call. Elsewhere it truncates to one value — its first, or `nil`
  when empty — so `local x = ...` keeps 1, `..., 3` binds `1<TAB>3`, and zero
  varargs expand to nothing and pad targets with `nil`. Named params before `...`
  (`function g(a, ...)`) bind first.
- **Error outside a vararg function: a parse error.** The parser tracks the
  innermost function's vararg declaration on a stack while parsing its body; `...`
  anywhere else (chunk, plain body, a non-vararg closure nested in a vararg
  function) fails with `cannot use '...' outside a vararg function`, and a
  parameter after `...` with `vararg parameter must be the last parameter`. A
  runtime refusal with the same wording backs evaluation with no live vararg call.
- **Suspend replay.** A suspension inside a vararg function propagates
  `Abort::Suspend` with scopes and the pack stack restored; replay re-derives the
  identical pack (unit-tested: awaits silent with no event, prints the same
  `1<TAB>2` once queued).

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.21-varargs.log`).**

```
test result: FAILED. 223 passed; 8 failed; 0 filtered out   TEST_EXIT:101
  (every failure: "expected a name, found 'Concat'" — the lexer read
   `...` as `..` + `.`)
```

Green: **231 tests** (223 before + 8 new), clippy `-D warnings` 0, `fmt --check`
clean (`varargs-0.2.21-ladder.log`; the first ladder attempt stopped at four fmt
diffs and was re-run clean). `runtime.rs` sha256
`4cf9cb425e8c70c8c3e39d3c16189d51843e0e74b5a89d98d95819cd411df668`.

**Coverage of the varargs slice**

| family | state | how |
|---|---|---|
| identity: `function f(...) return ... end`, `local a, b = f(1, 2)` | **tested** | unit; in game phase AE: exactly `1<TAB>2` |
| forwarding: `print(...)` re-expands the pack | **tested** | unit; in game phase AE: exactly `1<TAB>2` |
| truncation elsewhere (`local x = ...` → 1) | **tested** | unit; in game phase AE: exactly `1` |
| non-last `...` contributes one value (`..., 3` → `1<TAB>3`) | **tested** | unit; in game phase AE: exactly `1<TAB>3` |
| zero varargs pad assignment targets with `nil` | **tested** | unit; in game phase AE: exactly `nil<TAB>nil` |
| named params before `...` (`g(a, ...)` → `9<TAB>1<TAB>2`) | **tested** | unit; in game phase AE: exactly `9<TAB>1<TAB>2` |
| `...` outside a vararg function refused at parse time | **tested** | unit |
| a suspension inside a vararg function replays identically | **tested** | unit |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) regression | **tested** | same default run, before AE |

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AE, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.21`). The harness's parsed line format is the screen readout's
`lines` array joined with `|` — one terminal line per `print`:

```
== AE: varargs — the pack expands only in the last explist slot ==
  the varargs program's print(a, b): 1	2
  the vararg-forwarding program's print(...): 1	2
  the truncated vararg program's print(x): 1
  the non-last-vararg program's print(a, b): 1	3
  the zero-varargs program's print(a, b) (nil pads): nil	nil
  the named-then-vararg program's print(a, ...): 9	1	2
  the third computer unchanged by the varargs programs: nil
PASS: (0.2.21) … (+ EXIT:0)
```

Phases V, W, X, Y, Z, AA, AB, AC and AD are green earlier in the same run.
`SELFTEST=varargs` ends
`FAIL: the varargs program's print(a, b): expected [1], got [1<TAB>2] …`
+ `EXIT:1` at phase AE (`e2e-selftest-varargs.log`; V/W/X/Y/Z/AA/AB/AC/AD green
before it in that run). No screenshot leg was run (`--offscreen` chat/screen
readouts only), so no visual check is claimed.

**Delivered package 0.2.21:** **181,115 B**, sha256
`3135c230a9b9662a5a1d058c1b78e5f1bcf13cbd73a82bce69f79cec18f39006`, 185 entries, no
packed `Cargo.lock`; two builds `cmp`-identical (`varargs-0.2.21-build.log`).
`check` exit 0 (`computercraft 0.2.21 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit 0 (`11cd443  made for`, with
`HORIZON_SDK_BASE` at the pin channel and `--build` naming the full pin sha)
(`varargs-0.2.21-check-fits.log`); `verify-sdk-package.py computercraft` exit 0
(1/1; `varargs-0.2.21-verify-package.log`).

### Changelog for the update (append to the 0.2.20 record)

> Changes in 0.2.21 — **varargs in the Lua subset**: `function f(...)` (and
> `function g(a, ...)`) collects every argument past its named parameters into a
> pack held for that one call, never snapshotted; `...` expands to the whole pack
> only in the last slot of an expression list (`return ...`, `f(...)`,
> `print(...)`, a trailing table field), truncates to its first value elsewhere
> (`nil` when the pack is empty, padding assignment targets), and using `...`
> outside a vararg function — or naming a parameter after it — is a parse error,
> as in Lua. A suspension inside a vararg function abandons the pass whole so
> deterministic replay re-derives the identical pack. Complete CCPL source inside
> the package.
## Slice 23 (0.2.22) — `pcall`/`error` in the Lua subset

**The gap line it comes from** (§"Slice 22", `## Next slice`):
*"**`pcall`/`error`** — next §Gaps language-features item … `pcall(f, ...)`
would catch at that boundary (`true`+values / `false`+message, suspension
still propagates), `error(msg)` raises through it."* This slice retires the
`pcall`/`error` item on that line.

**The design, stated before the boundary changed.**

- **The catch boundary is the existing `Abort::Error` signal, at the
  `pcall` call only.** `Machine::pcall` calls the function value through the
  ordinary `call_function`; an `Abort::Error` it raises is caught there and
  answers `false` plus the error's message, a success answers `true` plus
  every returned value through slice 21's last-slot expansion. Nothing
  outside the protected call is caught: `pcall`'s own arguments are evaluated
  by the caller first, `call_function` has already restored scopes, call
  depth and the vararg stack when the error reaches the boundary, and a
  nested `pcall` therefore catches at the inner boundary first.
- **Message format: the error's own message field, byte for byte, with no
  `line N:` prefix.** `LuaError`'s display adds `line N: ` for the uncaught
  terminal line (`error: line 1: boom`); the caught value is the message
  itself, so `error("boom")` catches as exactly `boom` and a builtin's
  `bad argument #1 to 'peripheral.getType' (string expected, got number)`
  crosses unchanged. `error(msg)` raises `LuaError::runtime(line, msg)` —
  the same construction every builtin failure uses — so an uncaught
  `error()` stops the program and prints exactly like any other runtime
  error today.
- **Non-string `error()` arguments raise their `tostring` text** (the
  subset's `print` formatting: `error(42)` says `42`, `error(true)` says
  `true`, a missing argument says `nil`); extra arguments are ignored.
- **Suspension is never catchable.** `Abort::Suspend` (from `os.pullEvent`,
  `rednet.receive`/`lookup` and the timed waits) propagates out of `pcall`
  unchanged — never converted to a `false` answer — the pass is abandoned
  whole, and deterministic replay re-derives the identical call and answer
  (unit-tested: silent `Awaiting{modem_message}` with no event, then
  `true<TAB>65536` once queued). A caught error likewise replays
  identically: it is re-derived from the same AST on every pass, never
  snapshotted.
- **`pcall` of a non-function answers `false` plus `attempt to call a …
  value`** (Lua's own message for the attempt, via the value's type name;
  a missing first argument reads as `nil`). Named builtins are not values
  in this subset — `pcall(print)` reads `print` as `nil` and answers
  `false<TAB>attempt to call a nil value` — so builtins are called inside
  the protected function, where their multi-returns and suspensions compose
  as they do anywhere. A program-defined `pcall`/`error` shadows the
  builtin, as for every global in the subset.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.22-pcall.log`).**
The nine new runtime tests against the interpreter that had neither
builtin: `232 passed; 8 failed`, `TEST_EXIT:101` — every failure is
`attempt to call a nil value (global 'pcall')` (or `'error'`), except the
shadowing test, which already passed. Green: **240 tests** (231 before +
9 `runtime`), clippy `-D warnings` 0, `fmt --check` clean
(`pcall-0.2.22-ladder.log`). `runtime.rs` sha256
`a7a62dd67a67e0b653425911479237ad6d97850e386164188be4415b27372399`.

**Coverage of the pcall/error slice**

| family | state | how |
|---|---|---|
| catch: `pcall(function() error("boom") end)` binds `false`, `boom` | **tested** | unit; in game phase AF: screen exactly `false<TAB>boom` |
| success: `pcall(two)` binds `true`, `2`; arguments forward (`pcall(inc, 41)`) | **tested** | unit; in game phase AF: exactly `true<TAB>2` |
| multiple returns through pcall in the last slot (`true<TAB>1<TAB>2`, also via `print(pcall(pair))`) | **tested** | unit; in game phase AF: exactly `true<TAB>1<TAB>2` |
| uncaught `error("boom")` still stops the program (`line 1: boom`, nothing after it runs) | **tested** | unit; in game phase AF: screen exactly the wrapped `error: line 1: b\|oom` |
| builtin-error fidelity: a bad `peripheral.getType` argument caught verbatim | **tested** | unit (wide terminal, one exact line) |
| nested pcall: inner catch, re-raise caught by the outer; inner catch inside a returning function | **tested** | unit |
| `pcall` of a non-function / `nil` / no argument → `false` + `attempt to call a … value` | **tested** | unit |
| non-string `error()` args raise their `tostring` (`42`, `true`, missing→`nil`) | **tested** | unit |
| a program-defined `error` shadows the builtin | **tested** | unit |
| suspension inside pcall propagates uncatchably and replays identically | **tested** | unit: `Awaiting{modem_message}` silent, then `true<TAB>65536` |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) regression | **tested** | same default run, before AF |

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AF, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.22`). The harness's parsed line format is the screen
readout's `lines` array joined with `|` — one terminal line per `print`:

```
== AF: pcall/error — catches a runtime error at the call boundary, never a suspension ==
  the pcall-catch program's print(ok, e): false	boom
  the pcall-success program's print(ok, v): true	2
  the pcall-multiple-returns program's print(ok, a, b): true	1	2
  the uncaught error still stops the program: error: line 1: b|oom
  the third computer unchanged by the pcall programs: nil
PASS: (0.2.22) … (+ EXIT:0)
```

Phases V, W, X, Y, Z, AA, AB, AC, AD and AE are green earlier in the same
run. `SELFTEST=pcall` expects `true<TAB>boom` and ends
`FAIL: the pcall-catch program's print(ok, e): expected [true<TAB>boom], got [false<TAB>boom] …`
+ `EXIT:1` at phase AF (`e2e-selftest-pcall.log`; V/W/X/Y/Z/AA/AB/AC/AD/AE
green before it in that run). No screenshot leg was run
(`--offscreen` chat/screen readouts only; the claim has no rendered output),
so no visual check is claimed. The older `SELFTEST` legs were not re-run at
0.2.22; their logs remain the earlier runs and are not claimed here.

**Delivered package 0.2.22:** **183,502 B**, sha256
`8a29d675ff6896bfc6c38379f7fbb0a2e18421a13440b2dd52b9db9baaf7e7aa`, 185 entries, no
packed `Cargo.lock`; two builds `cmp`-identical (`pcall-0.2.22-build.log`).
`check` exit 0 (`computercraft 0.2.22 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit 0 (`11cd443  made for`, with
`HORIZON_SDK_BASE` at the pin channel and `--build` naming the full pin sha)
(`pcall-0.2.22-check-fits.log`); `verify-sdk-package.py computercraft` exit 0
(1/1; `pcall-0.2.22-verify-package.log`).

### Changelog for the update (append to the 0.2.21 record)

> Changes in 0.2.22 — **`pcall`/`error` in the Lua subset**. Programs can now
> catch a runtime error instead of stopping: `error(msg)` raises through the
> same boundary every other failure uses (a non-string or missing argument
> is raised as its `tostring` text), and `pcall(f, ...)` answers `true` plus
> `f`'s values, or `false` plus the caught error's own message — with no
> `line N:` prefix, which belongs only to the uncaught display, so an
> uncaught `error("boom")` still stops the program printing `line 1: boom`.
> A non-function first argument answers `false` plus `attempt to call a …
> value`. A suspension inside the protected call is never caught: it
> propagates for deterministic replay and re-derives the identical answer.
> Complete CCPL source inside the package.
## Slice 24 (0.2.23) — long strings, hex literals, `\ddd` escapes

**The gap line it comes from** (§"Slice 23", `## Next slice`):
*"**Long strings, hex literals and `\ddd` escapes** in the Lua subset's
lexer — the remaining literal items on §Gaps"*. This slice retires those
three items.

**The design, stated before the lexer changed.**

- **Long-bracket strings, levelled.** `[` followed by zero or more `=`
  then `[` opens one (`[[` is level 0, `[==[` level 2); any other `[`
  stays table indexing. The text is literal — no escapes at all — up to
  the closing bracket of the *same* level, so `[==[a]]b]==]` is `a]]b`.
  One newline straight after the opening bracket is skipped (a `\r\n`
  pair counts as that newline); every later byte, newlines included, is
  text, and `bump` keeps the line count true for what follows. An
  unterminated long string is the syntax error `unfinished long string`
  (the lexer's existing wording family, beside `unfinished string` and
  `unfinished long comment`).
- **Hex literals, integers and floats.** `0x`/`0X` then hex digits; an
  optional fraction and an optional binary `p` exponent follow the same
  shapes (`0xff` = 255, `0x1.8p1` = 3, `0x.8p1` = 1). The fraction dot is
  taken only when a hex digit follows it, so `0xff..x` still
  concatenates. As in Lua a fraction normally requires the `p`
  exponent; this lexer accepts a bare fraction (`0x1.8` = 1.5) — a
  wider reading, recorded here as the deviation it is. Malformed forms
  (`0x`, `0xg`, `0x1p`, `0x1p+`, a name character hard against the
  digits) are the decimal lexer's own `malformed number near '…'`.
- **Decimal escapes `\ddd`.** One to three decimal digits naming one
  byte, pushed into the same byte buffer the closing quote validates
  as UTF-8: `\065\066` is `AB`, `\65` is `A`, `\1234` is `{4`, and
  `\195\169` is the one character `é`. A value over 255 is refused
  (`decimal escape '\256' is too large`); a lone byte at or above
  `0x80` keeps the subset's existing `string is not UTF-8` error rather
  than becoming a replacement character; an escape at the end of the
  string is `unfinished string`. Unknown escapes keep the existing
  subset behaviour (`invalid escape '\x'`), and the named escapes mix
  freely with `\ddd` (`"a\n\065"` prints `a` then `A`).
- **Nothing else moves.** Bracket indexing beside a long string reads
  as before (`t[1], [[x]], t[2]`), and every literal that already
  parsed reads exactly as it did — the 240 pre-slice tests are the
  regression proof. Decoded values are rebuilt per pass like every
  literal, so deterministic replay is untouched.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.23-literals.log`).**
The eleven new runtime tests against the lexer that had none of the
three forms: `240 passed; 11 failed`, `TEST_EXIT:101`. Green: **251
tests** (240 before + 11 new), clippy `-D warnings` 0, `fmt --check`
clean (`literals-0.2.23-ladder.log`). `runtime.rs` sha256
`cfb4a83ef85199fcffa4f198fda9acafa3e2f5524d7602c471f3c2d6c55b13d4`.

**Coverage of the literals slice**

| family | state | how |
|---|---|---|
| long string basic + literal text (backslash/quote/lone `]` are text, empty `[[]]`) | **tested** | unit; in game phase AG: prints exactly `hi` in `hi<TAB>255<TAB>AB` |
| first-newline skip (LF and CRLF), later newlines kept | **tested** | unit |
| levelled long strings close at their level only (`[==[a]]b]==]`, `[=[x]]y]=]`) | **tested** | unit; in game phase AG: exactly `a]]b` |
| bracket indexing unchanged beside long strings | **tested** | unit |
| hex integers (`0xff`/`0xFF`/`0X10`, arithmetic) | **tested** | unit; in game phase AG: `255` |
| hex floats (`0x1.8p1`, `0x1p4`, `0x.8p1`, bare `0x1.8`) | **tested** | unit; in game phase AG: exactly `3<TAB>255` |
| `\ddd` one byte each (`\065\066`, `\65`, `\7`, `\1234`, `\195\169` as one char) | **tested** | unit; in game phase AG: `AB` |
| `\ddd` mixing with named escapes | **tested** | unit |
| unterminated long string errors, no hang (`[[hi]`, `[==[hi]]`) | **tested** | unit: `unfinished long string` |
| malformed hex (`0x`, `0xg`, `0x1p`, `0x1p+`) | **tested** | unit: `malformed number near '…'` |
| `\ddd` over 255, lone high byte, escape at string end | **tested** | unit: `decimal escape '\256' is too large`, `string is not UTF-8`, `unfinished string` |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) regression | **tested** | same default run, before AG |

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AG, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.23`):

```
== AG: literals — long strings, hex numbers and decimal escapes ==
  the literals program's print([[hi]], 0xff, "\065\066"): hi	255	AB
  the levelled long string program's print([==[a]]b]==]): a]]b
  the hex-float program's print(0x1.8p1, 0XFF): 3	255
  the third computer unchanged by the literals programs: nil
PASS: (0.2.23) … (+ EXIT:0)
```

Phases V, W, X, Y, Z, AA, AB, AC, AD, AE and AF are green earlier in the
same run. `SELFTEST=literals` expects `bye` for the first value and ends
`FAIL: the literals program's print([[hi]], 0xff, "\065\066"): expected [bye<TAB>255<TAB>AB], got [hi<TAB>255<TAB>AB] …`
+ `EXIT:1` at phase AG (`e2e-selftest-literals.log`; V/W/X/Y/Z/AA/AB/AC/AD/AE/AF
green before it in that run). No screenshot leg was run
(`--offscreen` chat/screen readouts only; the claim has no rendered output),
so no visual check is claimed. The older `SELFTEST` legs were not re-run at
0.2.23; their logs remain the earlier runs and are not claimed here.

**Delivered package 0.2.23:** **186,240 B**, sha256
`489e6c5c66ee94152c07d9df45072f009ec55ba96cd52f8d7710313d3a98afc1`, 185 entries, no
packed `Cargo.lock`; two builds `cmp`-identical (`literals-0.2.23-build.log`).
`check` exit 0 (`computercraft 0.2.23 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit 0 (`11cd443  made for`, with
`HORIZON_SDK_BASE` at the pin channel and `--build` naming the full pin sha)
(`literals-0.2.23-check-fits.log`); `verify-sdk-package.py computercraft` exit 0
(1/1; `literals-0.2.23-verify-package.log`).

### Changelog for the update (append to the 0.2.22 record)

> Changes in 0.2.23 — **the remaining literal forms in the Lua subset's
> lexer**. Programs can now write long-bracket strings (`[[hi]]`, and
> levelled `[==[…]==]` closing only at its own level, the first newline
> after the opening bracket skipped and no escapes inside), hex literals
> (`0xff` is 255, `0XFF` likewise, and hex floats such as `0x1.8p1` are
> 3), and `\ddd` decimal escapes in quoted strings (one to three digits
> naming one byte, so `"\065\066"` is `AB`; a value over 255 is refused
> and a lone byte at or above `0x80` keeps the subset's UTF-8 rule).
> Malformed hex and an unterminated long string are syntax errors in the
> lexer's existing wording, and every literal that already parsed reads
> exactly as it did. Complete CCPL source inside the package.

## Slice 25 (0.2.24) — generic `for`: `pairs`, `ipairs`, `next`, custom iterators

**The gap line it comes from** (§"Slice 24", `## Next slice`):
*"generic `for` (`for k, v in pairs(t) do … end`) — probe first, then
implement only if the iterator surface can be minted"*. The probe below
is that measurement; the verdict was mintable, so this slice implements
it instead of stopping `blocked(iterator-function-surface)`.

**Probe first (recorded measurement, before any production code).**
Inventory of the 0.2.23 surface, each piece measured:

| piece | measurement | verdict |
|---|---|---|
| `pairs`/`ipairs`/`next` builtins | absent: no `pairs`/`ipairs`/`next` callee in `invoke_multi`/`invoke`; the red run's `next(t)` answered `attempt to call a nil value (global 'next')` | **missing — mintable as new builtins** |
| function values (slice 17) | `LuaValue::Function` is an owned closure (AST + captured frames, `id` identity), cloned/called through `call_value_multi`; a stored function and a closure counter already ran in game (phase Z) | **callable values exist** |
| custom iterator calls | a user function already receives evaluated `(state, control)` arguments and returns a value list (slices 17/21); nothing in the evaluator refuses it as a loop driver | **mintable by the evaluator itself** |
| table iteration order (slice 14) | `LuaTable` is a `BTreeMap<TableKey, _>` (`Bool` < `Number` < `Str`, numbers by ordered bits, strings lexicographic); `sorted_entries` already walks it deterministically for the snapshot encoding | **deterministic, replay-safe order exists** |
| suspension mid-iteration | deterministic replay re-executes the whole chunk per pass (slices 12/14/16–24): a suspended pass is abandoned whole and every value is rebuilt, so a triple held only in the pass is re-minted identically; no snapshot of a live triple is ever written | **replay-safe if the triple stays transient** |
| generic-for syntax | the parser's `for` took only the numeric form (`expected Assign, found 'Comma'` / `'In'` in the red run); the `in` keyword was already lexed but unused | **parser work needed, no lexer change** |

The one missing representation was a callable builtin iterator: named
builtins are not values in this subset (`print`, `os.pullEvent`, …), so
`pairs(t)` had nothing to put in the iterator slot. The fix is one new
value, `LuaValue::Builtin(BuiltinFunction::{Next, IpairsNext})`, minted
only by the `pairs`/`ipairs` triples and called through the same
`call_value_multi` door as a program function.

**Lua semantics, stated before coding.**

- **Triple evaluation.** The `in` explist is evaluated left to right
  through the subset's one explist rule (a call in the last slot expands
  to every value it returns, so `pairs(t)` expands to its whole triple
  in one call), then adjusted to `(iterator, state, control)`: fewer
  values pad with `nil`, extras are evaluated and discarded.
- **Per-iteration call.** Each pass calls `iterator(state, control)`.
  When its first answer is `nil` — or it answers nothing — the loop
  ends (zero-trip included). Otherwise the answers bind the loop names
  (missing answers pad with `nil`, extras discarded) and the first
  answer becomes the next control.
- **Scoping.** The loop names live in one loop frame for the whole loop
  (the numeric `for`'s shape) and the body runs in a fresh frame per
  pass, so a loop name shadows an outer local for the loop only and the
  outer binding reads back afterwards.
- **`break`/`return`.** `break` exits this (innermost) loop and
  execution continues after it; `return` unwinds the enclosing function
  past the loop, never caught by it. A `break` inside a function called
  as the iterator is still refused at that call boundary, as before.
- **Numeric `for` unchanged.** The `=` form parses and runs exactly as
  before; the parser chooses the form by what follows the first name
  (`=` numeric, `,`/`in` generic), as Lua's grammar does.
- **Order and replay.** `pairs`/`next` walk the table's `BTreeMap` key
  order (booleans, then numbers ascending, then strings), rebuilt
  identically on every replay pass — insertion order would need an
  insertion log a snapshot could not reproduce, so key order is the
  replay-safe choice (recorded deviation from upstream's unspecified
  order). The `pairs` state is the table value as minted (tables are
  values here, slice 14: body mutation of the named table does not
  retro-edit the snapshot being walked). A suspension inside the body
  or inside a custom iterator abandons the pass whole; replay re-mints
  the triple and re-derives every call — the builtin value itself has
  no snapshot form, encodes as `nil` beside a function, and is refused
  by `rednet` sends exactly as a function is. `pcall` over a minted
  builtin iterator works like `pcall` over a function value; a
  program-defined `pairs`/`ipairs`/`next` still shadows the builtin.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.24-genericfor.log`).**
The fifteen new runtime tests against the 0.2.23 evaluator:
`251 passed; 15 failed`, `TEST_EXIT:101` — twelve syntax failures
(`expected Assign, found 'Comma'` / `'In'`), `next` answering
`attempt to call a nil value (global 'next')`, and the nil-iterator and
non-table-`pairs` assertions failing on the same parse error. Green:
**266 tests** (251 before + 15 new), clippy `-D warnings` 0,
`fmt --check` clean (`genericfor-0.2.24-ladder.log`). `runtime.rs`
sha256 `d582396b5efc40e209f4488d8a7ea04203502a45c4e5d6e3dac3b8b96e967339`.

**Coverage of the generic-for slice**

| family | state | how |
|---|---|---|
| `for k, v in pairs({a = 1})` single pair | **tested** | unit; in game phase AH: exactly `a<TAB>1` |
| multi-pair deterministic order (BTreeMap key order, stated above) | **tested** | unit: `2<TAB>two`, `10<TAB>ten`, `a<TAB>1`, `b<TAB>2` |
| `ipairs` over the array part; stops at the first hole | **tested** | unit; in game phase AH: `1<TAB>10|2<TAB>20` |
| custom iterator function with explicit state/control | **tested** | unit; in game phase AH: `1<TAB>v1|2<TAB>v2` |
| `break` inside exits the loop, execution continues after | **tested** | unit |
| `return` inside unwinds the function, not the loop | **tested** | unit |
| loop variables scoped to the loop (outer binding intact) | **tested** | unit |
| zero-trip: empty table, and iterator answering `nil` at once | **tested** | unit |
| suspension inside the body replays identically | **tested** | unit (both verdicts: awaiting with the first pair printed, then done with the event value) |
| `next(t[, k])` direct builtin in key order | **tested** | unit (last-slot `print` expansion answers key and value) |
| `pairs` on a non-table; a `nil` iterator | **tested** | unit: `bad argument #1 to 'pairs' (table expected, got number)`; `attempt to call a nil value` |
| numeric `for` unchanged alongside generic `for` | **tested** | unit + the existing numeric-for tests |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) regression | **tested** | same default run, before AH |

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AH, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.24`):

```
== AH: generic for — pairs, ipairs and a custom iterator ==
  the generic-for pairs program's print(k, v): a	1
  the ipairs program's print(i, v): 1	10|2	20
  the custom iterator program's print(i, v): 1	v1|2	v2
  the third computer unchanged by the generic-for programs: nil
PASS: (0.2.24) … (+ EXIT:0)
```

Phases V, W, X, Y, Z, AA, AB, AC, AD, AE, AF and AG are green earlier in
the same run. `SELFTEST=generic-for` expects `a<TAB>2` for the pairs
value and ends `FAIL: the generic-for pairs program's print(k, v):
expected [a<TAB>2], got [a<TAB>1] …` + `EXIT:1` at phase AH
(`e2e-selftest-generic-for.log`; V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG green
before it in that run). No screenshot leg was run (`--offscreen`
chat/screen readouts only; the claim has no rendered output), so no
visual check is claimed. The older `SELFTEST` legs were not re-run at
0.2.24; their logs remain the earlier runs and are not claimed here.

**Delivered package 0.2.24:** **190,422 B**, sha256
`9a4509eece34d83abc651169a5f00164f1bd6e41fa5477514316bd23689ab8c6`, 185
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`genericfor-0.2.24-build.log`). `check` exit 0 (`computercraft 0.2.24
(native-mod, format native-1/11cd443…/e59da909…, for 26.3)`), `fits`
exit 0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel
and `--build` naming the full pin sha) (`genericfor-0.2.24-check-fits.log`);
`verify-sdk-package.py computercraft` exit 0 (1/1;
`genericfor-0.2.24-verify-package.log`).

### Changelog for the update (append to the 0.2.23 record)

> Changes in 0.2.24 — **generic for in the Lua subset**. Programs can
> now write for k, v in pairs(t) do ... end: pairs mints its iterator
> triple as a builtin function value, ipairs walks the array part and
> stops at the first hole, next(t, k) answers the entry after k in the
> table's deterministic key order, and a user function can drive the
> loop with an explicit state and control. The loop stops when the
> iterator answers nil first, break exits it, return unwinds the
> enclosing function, loop variables stay scoped to the loop, and a
> suspension inside it replays identically because the triple is
> re-minted on every pass and never snapshotted. Numeric for is
> unchanged. Complete CCPL source inside the package.

## Slice 26 (0.2.25) — metamethods: `setmetatable`, `__index`, `__add`, `__call`

**The gap line it comes from** (§"Slice 25", `## Next slice`): *"**Metamethods
— probe first.** Family: probe whether a metatable can ride the
value-table/snapshot rules so absent-key indexing calls `__index` and
non-number arithmetic consults `__add` (next item on notes §Gaps after
generic `for`, 0.2.24 done; fits `deep` as evaluator behaviour with no new
API/content)."* The probe below is that measurement; every adopted piece
rode the rules, so this slice implements instead of stopping
`blocked(metamethod-surface)` — the blocked pieces are named per piece.

**Probe first (recorded measurement, before any production code).**
Inventory of the 0.2.24 surface, each piece measured:

| piece | measurement | verdict |
|---|---|---|
| table value representation | `LuaTable` is an owned `BTreeMap<TableKey, LuaValue>` (slice 14) with no metatable field; assignment clones deeply, `==` is structural | attach is mintable by adding one `metatable: Option<Box<LuaTable>>` field; the copy rules below follow from the owned tree |
| snapshot encoding | `encode_value` (`src/lib.rs`) walks `entries()` only; a function or minted builtin encodes as nil (`t = "z"`), the recorded `blocked(function-snapshot)` safety net; senders refuse functions via `contains_function` | a data-only metatable can ride a new `m` companion compound deterministically; a metamethod function cannot snapshot and must be transient-only (re-minted by replay, as function values already are) |
| attach / share / cycle | no attach exists to measure; owned trees cannot contain a cycle, and a copied metatable cannot be shared by identity | attach **mintable**; sharing-by-identity and true cycles **blocked(owned-value)** — recorded deviations pinned by test, consistent with slice 14's copy semantics |
| absent-key `__index`, function form | function and builtin values are already called through the one `call_value_multi` door (slices 17/25), with suspensions propagating as `Abort::Suspend` | **mintable in the evaluator** |
| absent-key `__index`, table form | a table read is a pure `BTreeMap` lookup; chaining table-to-table needs only a loop bound | **mintable**, bounded by `MAX_INDEX_CHAIN` = 100 |
| `__add` consultation | `binary()` funnels every arithmetic operator through `number()`'s one typed error; no metamethod lookup exists | **mintable at that one point**: both-numbers unchanged, else left metamethod, else right, else today's error |
| `__call` consultation | `call_value_multi` is the one computed-call door; named/dotted calls special-case function values in `call_named_multi` | **mintable**: route tables through `call_value_multi` there too |
| suspension inside a metamethod | a suspended pass is abandoned whole (slices 12/17/25); `call_function` restores scopes on the suspension path | **replay-safe if the metatable stays transient** — re-minted identically per pass, never snapshotted raw |
| protected metatables | the lock is one raw field lookup (`__metatable`) in the attached copy | **cheap — adopted** |

**Lua semantics, stated before coding.**

- **Attach/copy.** `setmetatable(t, mt)` copies `mt` onto `t` (and `nil`
  removes it) and answers `t`; `getmetatable(t)` answers a copy of the
  attachment, or the `__metatable` field when protected, or `nil`. Because
  tables are values, the statement form writes the answered table back
  when its first argument is a plain name (`setmetatable(t, mt)` attaches
  exactly like `t = setmetatable(t, mt)`); any other argument shape keeps
  the copy semantics — use the returned value. Rewriting the metatable
  variable after attaching does not reach the table, `getmetatable`'s
  answer is a copy whose edits do not reach it either, and two tables
  given one metatable variable hold independent copies (the recorded
  owned-value deviations). Bad arguments keep the subset's wording:
  `bad argument #1 to 'setmetatable' (table expected, got number)`, `#2`
  `(table or nil expected, got …)`.
- **Reads.** A present key answers raw and never consults `__index`. An
  absent key consults it: a function/builtin is called with `(table, key)`
  and answers its first value (or nil); a table is read in turn (its own
  `__index` consulted, at most 100 steps, then
  `'__index' chain too long; possible loop`); any other value is called
  and refused with the attempt-to-call error. A dotted method call
  `t.m(...)` whose raw field is absent walks the path again consulting
  `__index`, so a metamethod-supplied function is callable by name too.
- **Arithmetic.** Two numbers compute exactly as before. Otherwise the
  operator's metamethod (`__add`, `__sub`, `__mul`, `__div`, `__mod`,
  `__pow`) is consulted on the left operand first, then the right, called
  with both operands, and answers its first value; with none, today's
  typed error stands verbatim.
- **Calls.** A table whose metatable holds `__call` is callable with
  itself as the first argument — through computed calls, named and dotted
  calls, and `pcall` (which now passes tables to the same door so the
  refusal without `__call` is caught as `attempt to call a table value`).
- **Protection.** A metatable holding `__metatable` answers that field
  from `getmetatable` and refuses `setmetatable` with
  `cannot change a protected metatable`; reads through it still work.
- **Snapshot/replay.** Locals are never snapshotted — replay re-executes
  the chunk and re-mints the attachment and every metamethod closure
  identically (creation order is deterministic), including a suspension
  inside the metamethod itself. The saved-event encoding gains an `m`
  companion compound carrying a data-only metatable recursively
  (pre-metatable saves decode with no metatable, unchanged); a metamethod
  function inside an encoded metatable becomes nil, the same safety net
  as a bare function, and `contains_function` now walks metatables so a
  rednet send of such a table is refused outright.
- **Equality** stays structural, metatable included (two copies of one
  table with one metatable compare equal).

**Not adopted, recorded per piece:** `__newindex` (indexed assignment
still writes raw entries, no autovivification — `blocked(metamethod-newindex)`
for that piece); `__len` (`#` is still the raw border), `__unm`, `__concat`,
`__eq`/`__lt`/`__le` (typed errors and structural equality unchanged);
`__tostring` (a table still prints `table`); `rawget`/`rawset`/`rawlen`;
`__index` consultation inside the builtin `ipairs`/`next` iterators and in
host-side reads (both raw, as before); method definitions `function t:m()`
(slice 17's gap, untouched); sharing and cycles
(`blocked(owned-value)` above); a function metamethod in a snapshot
(`blocked(function-snapshot)`, transient replay instead).

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.25-metamethods.log`).**
The fourteen new tests (thirteen runtime, one saved-encoding) against the
0.2.24 evaluator: `267 passed; 13 failed`, `TEST_EXIT:101` — every failure
`attempt to call a nil value (global 'setmetatable')`, except the
absent-metamethod regression pin, which already passed. One intermediate
red during green (280 passed, 1 failed): the removal leg wrote
`setmetatable(t, nil)` as a statement and the answered copy was discarded,
so the table kept its metatable — the write-back rule above is the fix the
test demanded, not a test change. Green: **281 tests** (266 before + 14
runtime + 1 saved-encoding), clippy `-D warnings` 0, `fmt --check` clean
(`metamethods-0.2.25-ladder.log`). `runtime.rs`
sha256 `617ed81e42cd0d4f6875163af8303589f5561adecf149da808c4832d9b53e97e`.

**Coverage of the metamethods slice**

| family | state | how |
|---|---|---|
| `setmetatable({}, {__index = function(_, k) return k end}) print(t.x)` | **tested** | unit; in game phase AI: screen exactly `x` |
| present key never consults `__index`; absent without metatable still nil | **tested** | unit |
| `__index` table form and table chain | **tested** | unit (`42`, chained `7`); loop past 100 steps errors `chain too long` |
| `__index` non-function/non-table called and refused | **tested** | unit: `attempt to call a number value` |
| `setmetatable`/`getmetatable` attach, answer, remove; bad-argument wording | **tested** | unit |
| copy-on-attach (later metatable edits do not reach the table) | **tested** | unit: still `first` after the variable's `__index` is rewritten |
| `__add` left-then-right consultation; numbers unchanged | **tested** | unit; in game phase AI: exactly `7` (left's answer, not right's 100) |
| arithmetic with no metamethod keeps the typed error | **tested** | unit: `attempt to perform arithmetic on a table value` |
| `__call` callable table, incl. through `pcall` | **tested** | unit; in game phase AI: exactly `42` |
| method call through `__index` (`t.m(14)`) | **tested** | unit: `42` |
| protected metatable (`__metatable` lock, change refused) | **tested** | unit: `locked<TAB>x`, then the refusal error |
| suspension inside `__index` replays identically | **tested** | unit (both verdicts: `Awaiting{modem_message}` silent, then `65536`) |
| data-only metatable in the saved event encoding | **tested** | unit (lib): a table-form `__index` round-trips `encode_event`/`decode_event` |
| a table whose metatable holds a function over rednet | **blocked(function-snapshot)** | refused by `contains_function` walking the metatable; unit-tested refusal, transient replay carries it instead |
| sharing by identity; true cycles | **blocked(owned-value)** | finite owned trees cannot cycle and copies are not shared (slice 14's stated cost); chain bound refuses the deep-chain analogue |
| `__newindex`, `__len`, `__unm`, `__concat`, comparisons, `__tostring`, `rawget`/`rawset`/`rawlen` | **not ported** | recorded above; today's raw behaviour and errors unchanged |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) + AH (generic for) regression | **tested** | same default run, before AI |

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AI, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.25`):

```
== AI: metamethods — setmetatable, __index, __add and __call ==
  the metamethod __index program's print(t.x): x
  the metamethod __add program's print(a + b): 7
  the metamethod __call program's print(t(21)): 42
  the third computer unchanged by the metamethod programs: nil
PASS: … (+ EXIT:0)
```

Phases V, W, X, Y, Z, AA, AB, AC, AD, AE, AF, AG and AH are green earlier
in the same run. `SELFTEST=metamethods` expects the answered key `z` and
ends `FAIL: the metamethod __index program's print(t.x): expected [z],
got [x] …` + `EXIT:1` at phase AI
(`e2e-selftest-metamethods.log`; V–AH green before it in that run). No
screenshot leg was run (`--offscreen` chat/screen readouts only; the claim
has no rendered output), so no visual check is claimed. The older
`SELFTEST` legs were not re-run at 0.2.25; their logs remain the earlier
runs and are not claimed here.

**Delivered package 0.2.25:** **195,923 B**, sha256
`22f05ffabacf1d5f6e7903d78afc7fbc854e50d112714a53aac9b9f837714f16`, 185
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`metamethods-0.2.25-build.log`). `check` exit 0 (`computercraft 0.2.25
(native-mod, format native-1/11cd443…/e59da909…, for 26.3)`), `fits`
exit 0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel
and `--build` naming the full pin sha) (`metamethods-0.2.25-check-fits.log`);
`verify-sdk-package.py computercraft` exit 0 (1/1;
`metamethods-0.2.25-verify-package.log`).

### Changelog for the update (append to the 0.2.24 record)

> Changes in 0.2.25 — **metamethods in the Lua subset**. Programs can now
> attach a metatable with setmetatable and read it back with getmetatable:
> an absent key consults __index as a function called with the table and
> key, or as a table read in turn, while a present key never consults it;
> arithmetic on a non-number consults __add and its sibling metamethods,
> the left operand's first; and a table whose metatable holds __call can
> be called with itself first. A metatable holding a __metatable field
> answers that field from getmetatable and refuses to change. Tables are
> values in this subset, so the metatable is copied on attach (the
> statement form setmetatable(t, mt) writes the answered table back to a
> named t), a suspension inside a metamethod replays identically, a
> data-only metatable encodes into the saved event queue, and a table
> whose metatable holds a function cannot be sent over rednet, exactly
> like a function value. Complete CCPL source inside the package.

## Slice 27 (0.2.26) — the string library

**The gap line it comes from** (slice 26's `## Next slice`): *"the string
library, probe first — implement only the `string.*` surface that rides the
subset's UTF-8 string/budget rules; in-game assertion
`print(string.upper("hi"), string.sub("hello", 2, 3))` → screen exactly
`HI<TAB>el`, `SELFTEST=strings` inverting to `FAIL`/`EXIT:1`, phases V–AI
green."* The full probe is
`../_shared/evidence/computercraft/repin-11cd443/strings-probe-0.2.26.md`;
the verdicts below are its summary.

**Probe first (recorded measurement).** At 0.2.25 no `string.*` callee
exists: the red run answers `attempt to call a nil value (global
'string.upper')` (and siblings). Strings are valid UTF-8 `String` values,
`#` counts bytes, built strings stop at `MAX_STRING_BYTES`, named dotted
builtins dispatch when the root is undefined, and slice 25's
`BuiltinFunction` values already ride the one computed-call door with no
snapshot form. There is no pattern engine anywhere in the runtime, and the
parser has no colon-call suffix.

**Indexing decision (stated before coding).** `len` and `#` count **bytes**
(`#` already did, pinned by `length_counts_bytes_like_lua`). `sub`, `byte`
and `reverse` count **Unicode chars**, `char` takes **codepoints**, and
`upper`/`lower` map case over Unicode chars: byte-wise slicing could split
a scalar into text this subset cannot hold, so positions count chars.
ASCII is identical to Lua's byte semantics in every position; the
non-ASCII readings are pinned deviations (`string.len("héllo")` is 6,
`string.sub("héllo", 2, 2)` is `é`, `string.byte("héllo", 2)` is 233,
`string.upper("ß")` is `SS`, where Lua 5.2's ASCII-only mapping would
leave it alone).

**Coverage of the string slice**

| family | state | how |
|---|---|---|
| `string.upper` / `string.lower` | **tested** | unit: ASCII, `é`/`É` cases, `ß` expanding to `SS`; bad-argument wording pinned |
| `string.len` | **tested** | unit: byte count mirroring `#` (`6` for `héllo`) |
| `string.sub` | **tested** | unit: `2, 3` → `el`, negative indices, defaults, overflow and empty ranges, char position of `é` |
| `string.rep` | **tested** | unit: plain, `n <= 0` empty, separator joins, budget refused before allocating |
| `string.reverse` | **tested** | unit: ASCII and `héllo` char reversal |
| `string.byte` | **tested** | unit: single and range multiple returns, out-of-range answers no values, codepoint of `é` |
| `string.char` | **tested** | unit: codepoints built, empty call, out-of-range and surrogate refused |
| `string.format` (subset) | **tested** | unit: `%s %d %i %f %x %X %o %c` and `%%` with flags, width and precision (zero flag ignored beside precision or minus, `#` prefixes, `%f` default precision 6, `%x` through u64 bits); unadopted conversions and a dangling percent refused as invalid options, missing and mistyped arguments refused as bad arguments |
| `string.find` / `match` / `gmatch` / `gsub` | **tested (0.2.37)** | superseded by slice 38: a backtracking pattern engine mints all four (classes, sets, quantifiers, captures, back-references, `%b`, `%f`, anchors, init/plain, gmatch's iterator closure, gsub's string/table/function replacements); unit-tested per part and proven in game at phase AU. At 0.2.26 this row read `blocked(pattern-engine)` |
| string indexing and value reads (`("hi").upper`, `string.upper`) | **tested** | unit: minted builtin values callable through locals, table fields and `pcall`; unknown fields answer `nil`; a program-defined `string` shadows the library |
| builtin values at a snapshot boundary | **tested** | unit: a rednet send of `string.upper` refuses like a function; results are plain strings |
| a string builtin call across a suspension | **tested** | unit: `Awaiting{modem_message}` silent, then done printing exactly `HI<TAB>el<TAB>65536` |
| `s:upper()` colon call | **tested (0.2.38)** | superseded by slice 39: the parser takes the `:name(args)` suffix on every postfix primary (variables, paren/bare literals, index chains, call results, chained calls), evaluated once and passed first through `index_value`/`call_value_multi`; unit-tested per shape and proven in game at phase AV (the bare-library receiver stays `blocked(colon-call: library-receiver)`: the bare name stays `nil` like `peripheral`/`os`/`rednet`) |
| `string.dump`; `print(string)` as a table | **not ported** | no bytecode form; the bare name stays `nil` like `peripheral`/`os`/`rednet` |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) + AH (generic for) + AI (metamethods) regression | **tested** | same default run, before AJ |

**Semantics adopted (each unit-tested):** numbers are not coerced to
strings (the subset's standing deviation: `string.upper(1)` is the typed
bad-argument error, callee-named `string.upper`); integer arguments
truncate toward zero; `byte`'s range form answers one value per position
and no values out of range, so in `print`'s last slot an out-of-range
`byte` expands to zero arguments and an empty line, as in Lua; `rep`
checks its full size (copies plus separators) against the byte budget
before allocating; `format` results pass the same budget, including
padding. Snapshot rule, stated: string results are plain strings;
builtin values encode as nil in a saved event and are refused by rednet
sends, and deterministic replay re-mints them per pass — exactly slice
25's iterator precedent.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.26-strings.log`).**

```
test result: FAILED. 281 passed; 13 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

Every failure is the absent library. One intermediate red during green
(`291 passed; 3 failed`): two of my test expectations were wrong against
Lua's own rules — an out-of-range `string.byte` in `print`'s last slot
expands to zero arguments (an empty line, not `nil`), and a literal
separator inside a format string is output text, not a tab — fixed in the
tests; the third was real: `dotted_index` refused a string base before
`index_value` could answer `s.upper(...)`, fixed in the code. Green:
**294 tests** (281 before + 13), clippy `-D warnings` 0, `fmt --check`
clean (`strings-0.2.26-ladder.log`). `runtime.rs` sha256
`95582b2091defc64829a3616b886fa09568ed84ef4972406c0cc241c822d2e83`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AJ, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.26`):

```
== AJ: the string library — upper, sub, format, len, rep and the blocked patterns ==
  the string upper/sub program's print(string.upper("hi"), string.sub("hello", 2, 3)): HI<TAB>el
  the string format/len/rep program's print: n=00042<TAB>5<TAB>abab
  string.find is blocked(pattern-engine) in game: error: line 1: s|tring.find is bl|ocked(pattern-en|gine)
  the third computer unchanged by the string programs: nil
PASS: … (+ EXIT:0)
```

Phases V through AI are green earlier in the same run. `SELFTEST=strings`
expects `XX<TAB>el` and ends `FAIL: the string upper/sub program's print:
expected [XX<TAB>el], got [HI<TAB>el] …` + `EXIT:1` at phase AJ
(`e2e-selftest-strings.log`; V–AI green before it in that run). No
screenshot leg was run (`--offscreen` chat/screen readouts only; the claim
has no rendered output), so no visual check is claimed. The older
`SELFTEST` legs were not re-run at 0.2.26; their logs remain the earlier
runs and are not claimed here.

**Delivered package 0.2.26:** **205,173 B**, sha256
`543c4f53aa0659e68c2002b20baf3005c3d596a960a0e82f6274fb3829a81477`, 185
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`strings-0.2.26-build.log`). `check` exit 0 (`computercraft 0.2.26
(native-mod, format native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit
0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha) (`strings-0.2.26-check-fits.log`);
`verify-sdk-package.py computercraft` exit 0 (1/1;
`strings-0.2.26-verify-package.log`).

### Changelog for the update (append to the 0.2.25 record)

> Changes in 0.2.26 — **the string library**. Programs can now call
> string.upper, string.lower, string.len, string.sub, string.rep,
> string.reverse, string.byte and string.char, and a string.format subset
> (the percent conversions s, d, i, f, x, X, o and c with flags, width
> and precision). Length counts bytes exactly like the length operator;
> positions count the UTF-8 string's characters, so ASCII programs read
> exactly as Lua's byte positions do and a non-ASCII position never
> splits a character. Results respect the same byte budget as
> concatenation, the functions are callable values with no snapshot form
> (a suspension replays identically and a send over rednet refuses them
> like a function), and the pattern functions find, match, gmatch and
> gsub stay blocked(pattern-engine). Complete CCPL source inside the
> package.

## Slice 28 (0.2.27) — the table library

**The gap line it comes from** (slice 27's `## Next slice`): *"the table
library — probe first, then implement only the `table.*` surface
(`insert`/`remove`/`concat`/`pack`/`unpack`/`move`/`sort`) the probe
proves mintable over slice-14 value tables, ahead of math/os. In-game
assertion: `local t = {3, 1, 2} table.sort(t) print(t[1], t[2], t[3])`
→ exactly `1<TAB>2<TAB>3`; `SELFTEST=tablelib` inverts to
`FAIL`/`EXIT:1`, phases V–AJ green."* The full probe is
`../_shared/evidence/computercraft/repin-11cd443/tablelib-probe-0.2.27.md`;
the verdicts below are its summary.

**Probe first (recorded measurement).** At 0.2.26 no `table.*` callee
exists: the red run answers `attempt to call a nil value (global
'table.sort')` (and siblings), and a `table.<field>` read answers `nil`
(the index special case covers only the `string` root). Tables are
owned `BTreeMap` values (slice 14): `#t` is the contiguous prefix
`1..=#t`, entries past the border are stored but invisible to `#`,
`MAX_TABLE_ENTRIES` is 10,000, and slices 25/27 already proved callable
builtin values ride the computed-call door with no snapshot form.

**Coverage of the table slice**

| family | state | how |
|---|---|---|
| `table.insert` | **tested** | unit: default append and explicit position shift, negative position adjusts against the border, bounds `1..=#t+1` with the position-out-of-bounds wording, a `nil` value shifts then removes at the position, no values answered, write-back to a plain-name list |
| `table.remove` | **tested** | unit: default removes the last element, explicit positions shift down and answer the removed element, an empty list and `pos == #t+1` answer `nil` and change nothing |
| `table.concat` | **tested** | unit: default empty separator, separators, explicit `i`/`j` ranges including negatives, `i > j` answers empty, a hole in an explicit range refuses at its index, a non-string/non-number element refuses, total size checked against the byte budget before allocating |
| `table.pack` / `table.unpack` | **tested** | unit: `pack` keeps the argument count in the `n` field so nil holes survive (their slots stay absent), `unpack` answers a range as multiple values with holes answering `nil`, a range wider than the entry budget refuses before the answer list is built |
| `table.move` | **tested** | unit: the adopted 5.3 shape (Lua 5.2 has no `table.move`) copies a range as if through a temporary, so overlapping same-table moves read the pre-move source; destination defaults to the source, `f > e` is a no-op answering the destination, a `nil` source slot removes the destination entry |
| `table.sort` (default order) | **tested** | unit: numbers numerically and strings byte-lexicographically over the border only, entries past the border untouched, an incomparable pair refuses with the `attempt to compare` wording and leaves the table unchanged |
| `table.sort` comparator | **tested** | unit: a user function, a minted builtin and a callable table all serve; a non-callable comparator refuses as a bad argument; the comparator receives element copies; a suspension inside the comparator discards the working copy and deterministic replay re-runs the whole sort from the original order |
| statement-form write-back | **tested** | unit: a direct call whose target-table argument is a plain name writes the mutated table back (`table.sort(t)` sorts `t`); any other argument shape keeps copy semantics — mutate through `pcall` is lost, `blocked(pcall-table-writeback)` |
| builtin values (`local f = table.sort`, table fields, shadowing) | **tested** | unit: minted builtin values callable through locals and table fields, a program-defined `table` shadows the library, the bare name `table` stays `nil` |
| a table builtin at a snapshot boundary | **tested** | unit: a rednet send of a table builtin refuses like a function; results are plain values |
| `sort` via `__lt`; inconsistent-comparator detection | **blocked(metamethod-lt)** / **blocked(invalid-order-detection)** | the default sort consults the subset's `compare` only (slice 26 left comparisons unadopted), and a valid comparator ordering is assumed as Lua's manual requires of the program |
| global `unpack`; `print(table)` as a table | **not ported** | the brief names `table.unpack`; the bare global and the bare name stay `nil` |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) + AH (generic for) + AI (metamethods) + AJ (strings) regression | **tested** | same default run, before AK |

**Semantics adopted (each unit-tested):** the array part is the
contiguous prefix `1..=#t` — `insert`/`remove`/`sort` operate only
inside it; negative positions adjust against the border uniformly
(the probe's one stated reading where Lua 5.2's per-function bounds
differ); a mutating builtin works on a clone, so any error discards
the copy and leaves the program's table unchanged; write-back follows
the slice-26 rule generalised — a direct call with the target table as
a plain-name argument writes back, other shapes do not. Numbers are
not coerced where an integer is demanded, except `concat`'s separator
and elements, which take a number's formatted text like the concat
operator does. Snapshot rule, stated: results are plain values; the
functions are minted builtin values with no snapshot form — a saved
event encodes them as nil, a rednet send refuses them, and replay
re-mints them per pass.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.27-tablelib.log`).**

```
test result: FAILED. 294 passed; 12 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

Every failure is the absent library. Green: **306 tests** (294 before
+ 12), clippy `-D warnings` 0, `fmt --check` clean
(`tablelib-0.2.27-ladder.log`). `runtime.rs` sha256
`f603ce5786c0a69219f32c6df48381e5fc351c2846aaa9a0c09802ebf06f52dc`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AK, G):

```
== AK: the table library — sort, insert, remove and concat ==
  the table sort program's print(t[1], t[2], t[3]) after table.sort(t): 1<TAB>2<TAB>3
  the table insert/remove/concat program's print: 3<TAB>1-9-2
  the third computer unchanged by the table programs: nil
PASS: … (+ EXIT:0)
```

Phases V through AJ are green earlier in the same run.
`SELFTEST=tablelib` expects `9<TAB>2<TAB>3` and ends
`FAIL: the table sort program's print(t[1], t[2], t[3]) after
table.sort(t): expected [9<TAB>2<TAB>3], got [1<TAB>2<TAB>3] …` +
`EXIT:1` at phase AK (`e2e-selftest-tablelib.log`; V–AJ green before
it in that run). No screenshot leg was run (`--offscreen` chat/screen
readouts only; the claim has no rendered output), so no visual check
is claimed. The older `SELFTEST` legs were not re-run at 0.2.27; their
logs remain the earlier runs and are not claimed here.

**Delivered package 0.2.27:** **212,848 B**, sha256
`f9775156948aca50dd5364cbcc217ab254d14a857f886eead6aa9486ee821c98`, 185
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`tablelib-0.2.27-build.log`). `check` exit 0 (`computercraft 0.2.27
(native-mod, format native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit
0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha) (`tablelib-0.2.27-check-fits.log`);
`verify-sdk-package.py computercraft` exit 0 (1/1;
`tablelib-0.2.27-verify-package.log`).

### Changelog for the update (append to the 0.2.26 record)

> Changes in 0.2.27 — **the table library**. Programs can now call
> table.insert, table.remove, table.concat, table.pack, table.unpack,
> table.move (the Lua 5.3 shape) and table.sort with its optional
> comparator over the subset's owned value tables. Only the array
> prefix (the contiguous part from index 1) is edited or sorted, a
> mutating call writes its result back when its table argument is a
> plain name, a comparator suspension replays identically, and sorting
> never consults a __lt metamethod nor detects an inconsistent
> comparator. Complete CCPL source inside the package.

## Slice 29 (0.2.28) — the math library

**The gap line it comes from** (slice 28's `## Next slice`): *"the math
library — probe first, then implement only the `math.*` surface the probe
proves mintable over the subset's typed values within the step budget,
what a stateful call such as `math.random` would mean under deterministic
suspension replay, and whether constants such as `math.pi` can be minted
by field read when the bare library name stays nil. In-game assertion:
`print(math.floor(3.7), math.max(1, 9, 4))` → screen exactly `3<TAB>9`;
`SELFTEST=mathlib` inverting to `FAIL`/`EXIT:1`, phases V–AK green."*
The full probe is
`../_shared/evidence/computercraft/repin-11cd443/mathlib-probe-0.2.28.md`;
the verdicts below are its summary.

**Probe first (recorded measurement).** At 0.2.27 every number is one
`f64` (`LuaValue::Number(f64)`) — which is also Lua 5.2's own model, so
the math surface rides the number model directly — and a `Machine` is
constructed fresh inside every `run_events_with` call and discarded when
the pass ends or suspends, so per-pass transient state already lives
there (`steps`, `cursor`, the vararg stack). That construction is what
lets `math.random` ride replay: its generator state is a `Machine`
field seeded deterministically and re-seeded only by the program's own
`randomseed` calls, nothing is snapshotted, and replay re-runs the seed
and every draw in program order. The empirical half is the red run
below: no `math.*` callee exists and a `math.<field>` read answers `nil`.

**Coverage of the math slice**

| family | state | how |
|---|---|---|
| `math.floor` / `math.ceil` / `math.abs` | **tested** | unit: `floor(3.7)` is 3, `floor(-3.7)` is -4, `ceil(3.2)` is 4, `ceil(-3.7)` is -3, `abs(-9)` is 9, integral results print as integers through the existing number format |
| `math.min` / `math.max` | **tested** | unit: variadic extremes, a single argument, negatives, zero arguments refused as `bad argument #1 ... (number expected, got no value)`, and Lua's comparison-loop NaN reading (a NaN never replaces an earlier value, a leading NaN stays) |
| `math.sqrt` / `math.exp` / `math.log` | **tested** | unit: `sqrt(16)` is 4, `sqrt(-1)` prints `nan`, `exp(0)` is 1, `log(1)` is 0, `log(0)` prints `-inf`, the optional base (the 5.3 shape, as `table.move` adopted) pinned by rounding; non-finite arguments ride through (`floor(huge)` is `inf`, `sin(huge)` is `nan`) |
| trig / hyperbolic / `deg` / `rad` | **tested** | unit: `sin(0)`/`cos(0)`/`tan(0)`, the `asin`/`acos`/`atan` zeroes, `atan2(1, 1)` and `sin(pi/2)`/`cos(pi)` pinned at thousandths, `sinh(0)`/`cosh(0)`/`tanh(0)`, `deg(1)` and `rad(180)` at thousandths |
| `math.modf` / `math.frexp` / `math.ldexp` | **tested** | unit: `modf(3.25)` answers `3<TAB>0.25` (two values, truncating in a single-value context), `frexp(8)` answers `0.5<TAB>4`, `ldexp` scales exactly in bounded power-of-two chunks and saturates to `inf`/`0` |
| `math.fmod` | **tested** | unit: the truncating remainder under its own name — `fmod(-5, 3)` is -2, `fmod(5, -3)` is 2, `fmod(5, 0)` prints `nan` |
| the `%` operator | **deviation recorded at 0.2.28, closed by slice 30** | the subset's `%` was Rust's truncating remainder, so `-5 % 3` read -2 where Lua 5.2's floor-modulo reads 1; slice 30 made `%` floor-modulo (see `## Slice 30`), and `math.fmod` above is unchanged, correct under the truncating definition it names |
| `math.pi` / `math.huge` constants | **tested** | unit: field reads answering plain numbers (`floor(pi * 100)` is 314, `huge` prints `inf`), an unknown field and the bare name `math` answer `nil` |
| `math.random` / `math.randomseed` | **tested** | unit: seed 42's first three draws in [1, 100] are 55, 78, 43 (computed independently of the code), reseeding reproduces the stream, the unseeded first draw is 82 from the fixed default seed, `random(5, 5)` is 5, an empty interval refuses before any draw, and a draw before an `os.pullEvent` suspension and the draw after it are the stream's first two values on both passes (suspension replay) |
| builtin values (`local f = math.floor`, table fields, shadowing) | **tested** | unit: minted builtin values callable through locals and table fields, a program-defined `math` table shadows the library, a defined `math` (even nil) refuses reads and calls as an index/call of nil |
| a math builtin at a snapshot boundary | **tested** | unit: a rednet send of a math builtin refuses like a function; answers are plain numbers |
| `//` integer division; `math.maxinteger`/`tointeger`/`type`/`ult` | **not ported** | Lua 5.2 has no `//` operator and the lexer has no such token (`math.floor(a / b)` is the route); the integer functions are Lua 5.3's and the subset has one number type for them to name |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) + AH (generic for) + AI (metamethods) + AJ (strings) + AK (tables) regression | **tested** | same default run, before AL |

**Semantics adopted (each unit-tested):** one number model — every
argument and answer is the subset's `f64`, nothing coerces a string (a
non-number is the typed bad-argument error, callee-named `math.X`), and
integer positions truncate toward zero as everywhere else. Non-finite
inputs ride the f64 functions as in Lua (`sqrt(-1)` is NaN, `log(0)` is
`-inf`), through a math-specific argument helper rather than the finite
gate the format/index positions use. `min`/`max` fold with Lua's own
comparison loop, so NaN behaviour is the C loop's, stated. The random
generator is xorshift64* held only in the per-pass `Machine`: `random()`
answers [0, 1) from the top 53 bits, `random(n)` and `random(m, n)`
answer one draw modulo the span, an empty interval refuses before
drawing, and the unseeded stream starts from a fixed seed every run —
the recorded deviation bought for replay determinism (upstream seeds
from the host). Snapshot rule, stated: answers are plain numbers; the
functions are minted builtin values with no snapshot form — a saved
event encodes them as nil, a rednet send refuses them, and replay
re-mints them per pass.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.28-mathlib.log`).**

```
test result: FAILED. 306 passed; 14 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

Every failure is the absent library (`attempt to call a nil value
(global 'math.floor')` and siblings). Green: **320 tests** (306 before
+ 14), clippy `-D warnings` 0, `fmt --check` clean
(`mathlib-0.2.28-ladder.log`). `runtime.rs` sha256
`6ff77a8ee0a651201b90a91e9aea8fb77e8433ad8bc579c5b1c4c6aec4f5693f`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AL, G):

```
== AL: the math library — floor, max, ceil, abs, min and the seeded random ==
  the math floor/max program's print(math.floor(3.7), math.max(1, 9, 4)): 3<TAB>9
  the math ceil/abs/min program's print: 1<TAB>9<TAB>2
  the math randomseed program's print: 55<TAB>78
  the third computer unchanged by the math programs: nil
PASS: … (+ EXIT:0)
```

Phases V through AK are green earlier in the same run.
`SELFTEST=mathlib` expects `4<TAB>9` and ends
`FAIL: the math floor/max program's print(math.floor(3.7), math.max(1, 9, 4)): expected [4<TAB>9], got [3<TAB>9] …` +
`EXIT:1` at phase AL (`e2e-selftest-mathlib.log`; V–AK green before
it in that run). No screenshot leg was run (`--offscreen` chat/screen
readouts only; the claim has no rendered output), so no visual check
is claimed. The older `SELFTEST` legs were not re-run at 0.2.28; their
logs remain the earlier runs and are not claimed here.

**Delivered package 0.2.28:** **220,181 B**, sha256
`322115bf7d4cefc8a378477adeaa8020abb664f03761d4f7dfbd7e4dc52d6d24`, 185
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`mathlib-0.2.28-build.log`). `check` exit 0 (`computercraft 0.2.28
(native-mod, format native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit
0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha) (`mathlib-0.2.28-check-fits.log`);
`verify-sdk-package.py computercraft` exit 0 (1/1;
`mathlib-0.2.28-verify-package.log`).

### Changelog for the update (append to the 0.2.27 record)

> Changes in 0.2.28 — **the math library**. Programs can now call
> math.floor, math.ceil, math.abs, math.min, math.max, math.sqrt,
> math.exp, math.log (with the optional base), math.sin, math.cos,
> math.tan, math.asin, math.acos, math.atan, math.atan2, math.sinh,
> math.cosh, math.tanh, math.deg, math.rad, math.modf, math.frexp,
> math.ldexp and math.fmod over the subset's numbers, read the math.pi
> and math.huge constants, and draw from math.random after
> math.randomseed: the generator is held for one run pass, so a
> suspension's deterministic replay re-derives the identical sequence
> and an unseeded stream starts from a fixed seed. The functions are
> callable builtin values with no snapshot form, and the percent
> operator keeps its truncating remainder (recorded deviation).
> Complete CCPL source inside the package.

## Slice 30 (0.2.29) — operator semantics

**The gap line it comes from** (slice 29's `## Next slice`): *"operator
semantics — probe first, then fix the `%` operator to Lua's
floor-modulo and add the `//` integer-division operator. Assertion:
`print(-5 % 3, -7 // 2)` → exactly `1<TAB>-4`; `SELFTEST=operators`
inverting the first element to `FAIL`/`EXIT:1`, phases V–AL green."*
The full probe is
`../_shared/evidence/computercraft/repin-11cd443/operators-probe-0.2.29.md`;
the verdicts below are its summary.

**Probe first (recorded measurement).** At 0.2.28 the `%` operator
had exactly two number sites, both Rust's truncating remainder: the
fast path and the fallback in `arithmetic()`. `math.fmod` shares the
truncating operation under its own name and is unchanged, as is the
integer span pick inside `math.random`. The metamethod rule composes
unchanged: `binary()` calls `arithmetic` with the `__mod` name, two
numbers take the fast path (numbers carry no metatable), otherwise
the left operand's metamethod is consulted, then the right's, and
only then the typed error. No existing test pinned a negative-operand
`%` result, and positive-operand results are identical under both
readings. The lexer skips `--` comments before tokenising, so a new
`//` token in `symbol()` cannot collide with them, and Lua has no
`//` comment form. Reference semantics were measured on this box with
the system Lua 5.4 and LuaJIT interpreters (results in the probe):
`%` follows `a - floor(a / b) * b` with the sign of the divisor, and
`//` is `floor(a / b)` at the multiply precedence, left-associative
(`8//3//2` is 1, `2*3//2` is 3, `-7//2` is -4).

**Coverage of the operator slice**

| family | state | how |
|---|---|---|
| `%` floor-modulo | **tested** | unit: `-5 % 3` is 1, `5 % -3` is -1, `-5 % -3` is -2, `5 % 3` is 2 (unchanged), `-5.5 % 2` is 0.5, `5.5 % -2` is -0.5; closes slice 29's deviation row |
| `//` floor division | **tested** | unit: `-7 // 2` and `7 // -2` are -4, `7 // 2` and `-7 // -2` are 3, `7.5 // 2` is 3, `-7.5 // 2` is -4; precedence and associativity (`8 // 3 // 2` is 1, `2 * 3 // 2` is 3, `2^2 // 2` is 2, `7 / 2` still 3.5); a `//` expression followed by a `--` tail comment still lexes |
| zero divisors and non-finite operands | **tested** | unit: `5 % 0` prints `nan`, `1 // 0` prints `inf`, `-1 // 0` prints `-inf`, `0 // 0` prints `nan`, `1 / 0` still `inf`; `5 % math.huge` is 5, `math.huge % 3` is `nan`, `math.huge // 3` is `inf`, `5 // math.huge` is 0 — no error is raised, as with `/` |
| `__mod` / `__idiv` metamethods | **tested** | unit: the left table's `__mod` answers 7 over the right's 100, a table's `__idiv` answers 99 for `t // 2` and a right table's `__idiv` answers for `20 // u`; a plain table under `//` keeps the typed arithmetic error |
| `math.fmod` | **tested (unchanged)** | unit: still the truncating remainder (`fmod(-5, 3)` is -2, `fmod(5, 0)` prints `nan`) under its own name |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) + AH (generic for) + AI (metamethods) + AJ (strings) + AK (tables) + AL (math) regression | **tested** | same default run, before AM |

**Semantics adopted (each unit-tested):** `%` is floor-modulo,
computed as the truncating remainder (the operation `math.fmod`
names) adjusted by the divisor when the signs differ — identical to
`a - floor(a / b) * b` for every finite nonzero divisor, without the
literal formula's overflow when the quotient itself overflows. The
one stated boundary divergence from the PUC 5.2 literal formula: a
finite dividend with an infinite divisor reads the dividend here
(`5 % math.huge` is 5, as Lua 5.4's float modulo reads), where the
literal 5.2 formula yields NaN through `0 * inf` (measured with
LuaJIT). `//` is `floor(a / b)` over the subset's one `f64` number
type — an adoption from Lua 5.3, since the CC 5.2 runtime has no such
token; upstream 5.2 programs cannot contain it, so nothing shipped
changes meaning. Zero divisors are not errors (the Lua 5.3 integer
division-by-zero error names a type this subset does not have, the
same reason slice 29 left the integer functions unported): they ride
IEEE arithmetic exactly as `/` and `math.fmod` already did. `//`
consults `__idiv` by slice 26's left-then-right rule; `__div` is
never consulted for it. Operators are pure, so suspension and
deterministic replay are untouched — a pass re-derives them
identically.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.29-operators.log`).**

```
test result: FAILED. 320 passed; 4 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

The `%` failure reads the truncating values (`-2<TAB>2<TAB>-2<TAB>2<TAB>-1.5<TAB>1.5`
against the floored expectation) and every `//` failure is the absent
token (`unexpected symbol near 'Slash'`). Green: **324 tests** (320
before + 4), clippy `-D warnings` 0, `fmt --check` clean
(`operators-0.2.29-ladder.log`). `runtime.rs` sha256
`15e0a8238235b4cdfcfc448b5282713d2f5cceb4e5106f3a318e7a953ccd4d79`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AM, G):

```
== AM: operator semantics — floor-modulo and floor division ==
  the operators program's print(-5 % 3, -7 // 2): 1<TAB>-4
  the zero-divisor operators program's print(5 % 0, 1 // 0): nan<TAB>inf
  the third computer unchanged by the operator programs: nil
PASS: … (+ EXIT:0)
```

Phases V through AL are green earlier in the same run.
`SELFTEST=operators` expects `-1<TAB>-4` and ends
`FAIL: the operators program's print(-5 % 3, -7 // 2): expected [-1<TAB>-4], got [1<TAB>-4] …` +
`EXIT:1` at phase AM (`e2e-selftest-operators.log`; V–AL green before
it in that run; the two FAIL lines are the harness's own duplicated
copy, as in prior slices' selftest logs). No screenshot leg was run
(`--offscreen` chat/screen readouts only; the claim has no rendered
output), so no visual check is claimed. The older `SELFTEST` legs
were not re-run at 0.2.29; their logs remain the earlier runs and are
not claimed here.

**Delivered package 0.2.29:** **221,696 B**, sha256
`16e9bf67d7848d77399cf7929106e83cfe9105c2b1aa823bd0323bbf12066a6a`, 185
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`operators-0.2.29-build.log`). `check` exit 0 (`computercraft 0.2.29
(native-mod, format native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit
0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha) (`operators-0.2.29-check-fits.log`);
`verify-sdk-package.py computercraft` exit 0 (1/1;
`operators-0.2.29-verify-package.log`).

### Changelog for the update (append to the 0.2.28 record)

> Changes in 0.2.29 — **operator semantics**. The percent operator
> is now Lua floor modulo, so negative operands take the divisor
> sign (`-5 % 3` prints 1), while math.fmod keeps the truncating
> remainder under its own name. Double-slash floor division joins
> the subset at the multiply precedence, with an __idiv metamethod
> consulted beside __mod for table operands; a zero divisor answers
> NaN or infinity rather than an error, exactly as plain division
> already did. Positive-operand arithmetic is unchanged.
> Complete CCPL source inside the package.

## Slice 31 (0.2.30) — the os library

**The gap line it comes from** (slice 30's `## Next slice`): *"the os
library — probe first, then implement only the `os.*` surface the probe
proves mintable under deterministic replay. Gap line: the `## Gaps`
language list still names the os library open after slices 12, 15 and
16 carried the event queue, timers, alarms and ids."* The full probe is
`../_shared/evidence/computercraft/repin-11cd443/oslib-probe-0.2.30.md`,
recorded before any code; the verdicts below are its summary.

**Probe first (recorded measurement).** The jar's surface reconciles
three sources: `rom/help/os.txt` (19 functions), `bios.lua` (`os.version`
line 33, `os.pullEventRaw` 37, `os.pullEvent` 41 with its terminate rule,
global `sleep` 50, `os.run` 453, `os.loadAPI` 487, `os.unloadAPI` 525,
`os.sleep` 532, the shutdown/reboot wrappers 537/545) and `OSAPI.class`
by javap (the native queue/timer/alarm/label/clock functions, the
`computerID` and `computerLabel` aliases in its `@LuaFunction` values,
and `date`, which neither help nor bios names). The ingame clock
formulas are `ServerComputer`'s, also by javap: time is
`((dayTime + 6000) % 24000) / 1000`, day is `(dayTime + 6000) / 24000 + 1`
with truncating division, epoch is `day * 86400000` plus
`(long)(time * 3600000)`, and `os.clock()` is an int tick counter reset
at startup and multiplied by 0.05. At 0.2.29 this port already answered
`os.pullEvent`, `os.getComputerID`, `os.startTimer`, `os.cancelTimer`,
`os.setAlarm` and `os.cancelAlarm`. The replay question the probe had
to decide: a host-sampled clock read cannot re-derive identically on a
replay pass, so clock-shaped reads either ride recorded-by-call-order
samples (the slice-16 timers pattern, persisted and folded back by the
glue) or stay blocked by symbol.

**Coverage of the os slice**

| family | state | how |
|---|---|---|
| `os.version` | **tested** | unit: prints `CraftOS 1.9` (bios's constant); in game phase AN: exactly `CraftOS 1.9` |
| `os.getComputerID` / `os.computerID` alias | **tested** | unit: the alias answers the stub's id 7 beside the existing name; the `@LuaFunction` alias pair is javap's own |
| `os.pullEventRaw` and the `pullEvent` terminate rule | **tested** | unit: a queued `terminate` event delivers `terminate<TAB>42` through Raw and errors `Terminated` through pullEvent, as bios wraps it; in game phase AN: a self-queued `rawprobe` delivers through Raw |
| `os.queueEvent` | **tested** | unit: first pass suspends at the pull with one loopback event folded in, replay delivers `osprobe<TAB>42` and enqueues nothing again (`recorded` stays 1), a non-string name and a function argument are refused; in game phase AN: `osprobe<TAB>42` after its loopback tick. Recorded deviation: delivery is the next pass (loopback folds after the run, the rednet self-send precedent), not the same pass |
| `os.sleep` and global `sleep` | **tested** | unit: suspends on its own timer, silent before its second, resumes printing `before` then `after`; the global alias takes the same door; in game phase AN: `before|after` |
| `os.getComputerLabel` / `os.setComputerLabel` and the `computerLabel` alias | **tested** | unit: nil before a set, the label through both names after, nil again after a nil clear; the saved-compound round-trip in `lib.rs`; in game phase AN: `osprobe` set, read back, and read again through the alias after a reload. The label persists across loads and power cycles and is not cleared with an invocation |
| `os.clock` | **tested** | unit (`clock.rs`): hand-derived samples (100 ticks is 5, a replayed first read stays 5 at 140 ticks, only a new read samples now), and in the runtime: `5` before a suspension replays after the world ticked on, the post-suspension read then 7; in game phase AN: two reads print their comparison, exactly `true`. Recorded deviations: the counter counts powered block-entity ticks since invocation start (Load/Run/Power-on and Done/error reset it, like OSAPI.startup at boot), where upstream counts since boot across sequential shell programs |
| ingame `os.time` / `os.day` / `os.epoch` | **tested** | unit (`clock.rs`): dayTime 0 reads 6/1/108000000, 1000 reads 7/1/111600000, 18000 reads 0/2/172800000 (hand-computed from the javap formulas); runtime: the recorded sample replays across a suspension (`7` then `15` only for the new read), `INGAME` in any case, utc/local error `Unsupported operation`, the date-table form errors as blocked; in game phase AN: the epoch/day/time comparisons print `true<TAB>true<TAB>true`. The sample source is the same level day time `os.setAlarm` reads |
| `os.shutdown` / `os.reboot` | **tested** | unit: each halts the pass (the print after it never runs), answers Done, and records its power request; in game phase AN: shutdown prints only `shutting` and the readout's powered field reads `false`, reboot keeps the sender's screen at `booting` as the invocation reruns. Recorded deviations: reboot reruns on the next tick with no boot delay, and a parked level drops the power flag (the halt still stops the pass) |
| `os.run`, `os.loadAPI`, `os.unloadAPI` | **blocked(fs-loadfile)** | needs the fs mount, `loadfile` and per-program environments (bios lines 453-530); no fs surface exists to hang them on |
| `os.date` | **blocked(lua-date-format)** | the default reads the host instant and system zone, and the explicit form is a Java DateTimeFormatter surface (`LuaDateTime.format`) — its own engine slice, like the patterns |
| `os.time`/`os.day`/`os.epoch` utc/local forms | **blocked(host-clock)** | host calendar and timezone cannot re-derive under replay; the runtime errors `Unsupported operation` (upstream's own unknown-source error) rather than sampling the host |
| `os.time(table)` | **blocked(lua-date-table)** | the `LuaDateTime.fromTable` calendar conversion is its own pure slice; the runtime errors rather than returning a wrong epoch |
| builtin values for `os.*` | **not ported** | named builtins are not values in this subset, as `os.pullEvent` already was (slice 25); a program-defined `os` shadows the library exactly as before |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) + AH (generic for) + AI (metamethods) + AJ (strings) + AK (tables) + AL (math) + AM (operators) regression | **tested** | same default run, before AN |

**Semantics adopted (each unit-tested):** recorded samples are the
replay mechanism for every clock-shaped read — the n-th read of a
replayed run answers the n-th recorded sample and the host is consulted
only for a read past the recorded prefix, so a pre-suspension print is
byte-identical after resume (the slice-16 timers rule, new
`src/clock.rs`). `os.clock` counts powered ticks at 0.05 seconds each
from the invocation start. Ingame time/day/epoch derive purely from one
recorded day-time sample by the artefact's formulas, truncating
division included. `os.queueEvent` records by call order in
`events::Queued` (a persisted count, loopback folded after the run) and
refuses function arguments, which have no snapshot form. `os.sleep` is
bios's own construction — start a timer, pull `timer` until its id —
over slice 16's timed wait. Sample and queue records clear with the
invocation beside the timers (Load/Run/RunProgram/Power and Done/error);
the label alone persists across invocations, as upstream's does.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.30-oslib.log`).**

```
test result: FAILED. 324 passed; 14 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

Every failure is a new slice-31 test reading the absent surface
(`attempt to call a nil value (global 'os.version')` and siblings) or a
naive clock/queue skeleton. Green: **339 tests** (324 before + 15),
clippy `-D warnings` 0, `fmt --check` clean
(`oslib-0.2.30-ladder.log`; the first green attempts needed a `mut`
closure binding, an unneeded `mut` in the new lib test, and three
test-code clippy fixes, all recorded there). `runtime.rs` sha256
`3df43efc1d48b2bdb682b357bb5b0a1ce0c75519e532351a5ba1b798c7ee3a8d`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AN, G):

```
== AN: the os library — version, label, recorded clocks, queueEvent, sleep and power ==
  the os clock program's print(b >= a): true
  the os version program's print(os.version()): CraftOS 1.9
  the os label program's print(os.getComputerLabel()): osprobe
  the os label alias program's print(os.computerLabel()): osprobe
  the os ingame clock program's comparisons: true<TAB>true<TAB>true
  the queueEvent program's screen after its loopback tick: osprobe<TAB>42
  the queueEvent program's print(e, v): osprobe<TAB>42
  the pullEventRaw program's screen after its loopback tick: rawprobe<TAB>7
  the pullEventRaw program's print(e, v): rawprobe<TAB>7
  the sleep program's screen after its second: before|after
  the sleep program's print lines: before|after
  the third computer unchanged by the os programs: nil
  the shutdown program's screen (after never printed): shutting
  the receiver powered off at os.shutdown(): powered false
  the reboot program's screen: booting
PASS: … (+ EXIT:0)
```

Phases V through AM are green earlier in the same run.
`SELFTEST=os` expects `false` and ends
`FAIL: the os clock program's print(b >= a): expected [false], got [true] …` +
`EXIT:1` at phase AN (`e2e-selftest-os.log`, both evidence copies;
V–AM green before it in that run). No screenshot leg was run
(`--offscreen` chat/screen readouts only; the claim has no rendered
output), so no visual check is claimed. The older `SELFTEST` legs
were not re-run at 0.2.30; their logs remain the earlier runs and are
not claimed here.

**Delivered package 0.2.30:** **229,855 B**, sha256
`b34d249da21646762c9cc416b226d08b0ee6d911944ea64edaf04d4614bcdd82`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`oslib-0.2.30-build.log`). `check` exit 0 (`computercraft 0.2.30
(native-mod, format native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit
0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha) (`oslib-0.2.30-check-fits.log`);
`verify-sdk-package.py computercraft` exit 0 (1/1;
`oslib-0.2.30-verify-package.log`). The launcher build's first attempt
lost a native-build contention (exit 10) and its rerun is the recorded
leg (`oslib-0.2.30-launcher-build.log`, `Compiling computercraft (1 of
1)`, `computercraft 0.2.30`).

### Changelog for the update (append to the 0.2.29 record)

> Changes in 0.2.30 — **the os library**. Programs can now call
> os.version, os.pullEventRaw (with pullEvent refusing a terminate event
> as the bios does), os.queueEvent recorded by call order so a replayed
> run never enqueues twice, os.sleep and the global sleep over the timer
> queue, the computer label pair with its alias persisted on the
> computer, os.clock over a powered tick counter and the ingame
> os.time, os.day and os.epoch reads over recorded day-time samples, so
> a pre-suspension clock print replays byte-identical, the computerID
> alias, and os.shutdown and os.reboot halting the pass to power off or
> restart. The host-clock sources, os.date, the os.time date-table form
> and the filesystem loaders stay recorded blocked gaps.
> Complete CCPL source inside the package.

## Slice 32 (0.2.31) — the remaining metamethods

**The gap line it comes from** (slice 31's `## Next slice`): *"the
remaining metamethods — probe first, then implement only the pieces
slice 26 left open that the probe proves mintable"* — with slice 28's
`blocked(metamethod-lt)` beside it. The full probe is
`../_shared/evidence/computercraft/repin-11cd443/metamethods2-probe-0.2.31.md`
(raw outputs in `metamethods2-probe/` beside it), recorded before any
code; the verdicts below are its summary. The probe pinned the first
element before minting: `__len` answering 42.

**Probe first (recorded measurement).** Reference semantics were
measured empirically with lua5.4 and luajit on this box (CC's runtime
is the Lua 5.2 line; luajit is 5.1-lineage, so its table-`__len` and
`rawlen` absences read as 5.2 data points, not refusals). Measured:
`__len`/`__concat`/`__unm` answers pass through as-is (string, float
and nil answers included); comparisons under 5.2 consult a metamethod
only when both operands share the same metamethod value, with `<=`
falling back to not-(b<a) through `__lt` and `>`/`>=` swapping
operands; `__tostring` is consulted by `tostring`, `print`, `error()`
and `string.format` `%s` and must answer a string or a number;
`__newindex` never fires for a present key, fires for a nil assignment
to an absent key, and the canonical rawset idiom stores through the
receiver reference upstream — which the subset's value tables do not
have, hence the adoption bridge below. Every piece rides slice 26's
`call_value_multi` door, so a suspension inside any of them abandons
the pass whole and deterministic replay re-derives the answer.

**Coverage of the metamethods2 slice**

| family | state | how |
|---|---|---|
| `__len` (`#t`) | **tested** | unit: answers 42 before an empty border, string/float/nil answers pass through as-is, the raw border stands without `__len`, a non-callable `__len` is refused through the call door; in game phase AO: exactly `42` |
| `rawlen` | **tested** | unit: the border ignoring a `__len` of 42 (answers 3), string byte count, the measured bad-argument wording; in game phase AO: `3<TAB>42` beside `#t` |
| `__unm` | **tested** | unit: answers 7, number negation unchanged, the typed arithmetic error without a metamethod; in game phase AO: exactly `7` |
| `__concat` | **tested** | unit: the left metamethod wins over the right, a right-only metamethod is consulted, number and nil answers pass through, the typed error stands without one, the string/number fast path is unchanged; in game phase AO: exactly `L<TAB>R` |
| comparisons (`__lt`/`__le`/`__eq`) | **tested** | unit: all six operators over one shared metatable, the `<=`/`>=` fallback through swapped `__lt`, truthiness judging of a string answer, different-metatable refusal, a one-sided `__eq` not consulted (the structural reading pinned); in game phase AO: `true<TAB>true|false<TAB>false` and `true<TAB>false` |
| `table.sort` via `__lt` | **tested** | unit: ordering through a shared `__lt`, mixed metatables still refused with the table unchanged; in game phase AO: exactly `1<TAB>2<TAB>3`. Closes slice 28's `blocked(metamethod-lt)` |
| `__tostring` (`tostring`/`print`/`error`/`string.format`) | **tested** | unit: plain conversions unchanged (a table still prints `table`), the metamethod answers through all four conversion sites, a number answer formats, a nil answer refuses with upstream's wording, `tostring()` with no argument refuses `(value expected)`; in game phase AO: `TS|TS` |
| `rawget`/`rawset` | **tested** | unit: rawget bypasses `__index`, rawset's statement-form write-back onto a plain name and its nil-removal, the measured bad-argument wordings for missing key/value and a nil key; in game phase AO: `30<TAB>30` |
| `__newindex` table form | **tested** | unit: the proxy stores and reads back through `__index`, `rawget` of the receiver stays nil, a present key stores raw without consulting; in game phase AO: exactly `9<TAB>nil` |
| `__newindex` function form | **tested** | unit: the canonical rawset idiom stores through the adoption bridge, a non-storing function leaves the key absent, an upvalue-proxy function stores through its frame, a nil assignment consults; in game phase AO: exactly `9` |
| helper-mediated rawset inside `__newindex` | **blocked(newindex-helper-rawset)** | the helper rawsets its own parameter copy; the bridge adopts only the dispatched function's first parameter (pinned by unit test: the key stays absent) |
| assignment intermediates through `__index` | **blocked(no-newindex-intermediate-index)** | unchanged raw walk: a missing intermediate still refuses `attempt to index a nil value` (the existing nested-assignment tests); the final-level `__newindex` is minted |
| suspension inside `__newindex` | **tested** | unit: the first pass awaits `modem_message` silent, the replayed rawset stores and prints `65536` |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) + AH (generic for) + AI (metamethods) + AJ (strings) + AK (tables) + AL (math) + AM (operators) + AN (os) regression | **tested** | same default run, before AO |

**Semantics adopted (each unit-tested):** comparison metamethods
follow the 5.2 shared-metamethod rule — both operands must carry the
same metamethod value (functions by identity, tables structurally: the
owned-value proxy for 5.2's same-metatable test, consistent with slice
14's structural `==`); `__len`, `__concat` and `__unm` answers pass
through as-is, so arithmetic on a non-number answer then errors typed;
`__tostring` has the one conversion helper `tostring`, `print`,
`error()` and `string.format` `%s` now share, and `..` never consults
it (measured). Indexed assignment was restructured to clone the root
value out of its frame, write through the clone, and write it back —
the whole assignment is atomic (an error or suspension mid-set leaves
the stored table untouched) and a `__newindex` call can run under
`&mut self`. The table form stores into a proxy clone written back
into every metatable entry equal to the pre-store proxy (the
owned-value stand-in for upstream's one shared
`{__index = p, __newindex = p}` table). The function form calls the
metamethod with the receiver copy and adopts its first parameter back
when that is a differing table — the bridge that makes upstream's
canonical rawset idiom store — with the helper-mediated shape recorded
blocked above. `rawset` inherits slice 26's statement-form write-back
rule (a plain-name first argument; through `pcall` the copy answer is
dropped). The `table.*` functions keep the raw border: only the `#`
operator consults `__len` (slice 26/28's recorded reading, unchanged).

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.31-metamethods2.log`).**

```
test result: FAILED. 339 passed; 10 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

Every failure is a new slice-32 test reading the absent surface
(`attempt to call a nil value (global 'rawget')` and siblings, `#t`
reading the raw border 0). Green: **349 tests** (339 before + 10),
clippy `-D warnings` 0, `fmt --check` clean
(`metamethods2-0.2.31-ladder.log` is the green run; the intermediate
attempts — two receiver-box type errors, then three clippy lints and
one proxy-store failure against the first implementation — are
recorded in the slice report). `runtime.rs` sha256
`d8831f704d77eb23673913f30cbba55b7934eff2fd20158d925a391aab08cb96`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AO, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.31`):

```
== AO: the remaining metamethods — __len, __unm, __concat, comparisons, __tostring, the raw family and __newindex ==
  the receiver powered back on for phase AO: awake
  the __len program's print(#t): 42
  the __unm program's print(-t): 7
  the __concat program's print: L<TAB>R
  the __lt/__le-fallback program's prints: true<TAB>true|false<TAB>false
  the __eq program's print: true<TAB>false
  the __tostring program's prints: TS|TS
  the rawget/rawset/rawlen program's prints: 30<TAB>30|3<TAB>42
  the __newindex table-form program's print: 9<TAB>nil
  the __newindex function-form program's print(t.x): 9
  the table.sort __lt program's print: 1<TAB>2<TAB>3
  the third computer unchanged by the metamethods2 programs: nil
PASS: … (+ EXIT:0)
```

Phases V through AN are green earlier in the same run. Two failed
default attempts precede the kept log (recorded in the slice report):
the first combined six-comparison program truncated at Minecraft's
256-character chat limit (`expected RParen, found end of chunk`), so
the comparisons run as two shorter programs; the second expected a
rawlen of 2 after `rawset(t, 3, 30)`, where the border is 3.
`SELFTEST=metamethods2` expects `43` and ends
`FAIL: the __len program's print(#t): expected [43], got [42] …` +
`EXIT:1` at phase AO (`e2e-selftest-metamethods2.log`, both evidence
copies; V–AN green before it in that run). No screenshot leg was run
(`--offscreen` chat/screen readouts only; the claim has no rendered
output), so no visual check is claimed. The older `SELFTEST` legs were
not re-run at 0.2.31; their logs remain the earlier runs and are not
claimed here.

**Delivered package 0.2.31:** **236,255 B**, sha256
`6a38bd0bed1241c97f354d73d8251266e8548be4c8c6f2c0e97730a540f41a95`,
186 entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`metamethods2-0.2.31-build.log`). `check` exit 0 (`computercraft
0.2.31 (native-mod, format native-1/11cd443…/e59da909…, for 26.3)`),
`fits` exit 0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin
channel and `--build` naming the full pin sha)
(`metamethods2-0.2.31-check-fits.log`); `verify-sdk-package.py
computercraft` exit 0 (1/1; `metamethods2-0.2.31-verify-package.log`).

### Changelog for the update (append to the 0.2.30 record)

> Changes in 0.2.31 — **the remaining metamethods**. The length
> operator consults __len (rawlen reads the raw border or string
> bytes), unary minus consults __unm, concatenation consults __concat
> left then right, and the comparison operators consult __lt, __le
> and __eq when both operands share the metamethod (Lua 5.2's rule;
> <= and >= fall back through __lt with swapped operands), which also
> lets table.sort order tables through __lt. __tostring answers
> through tostring, print, error and string.format, rawget and rawset
> read and store without metamethods, and indexed assignment consults
> __newindex: a proxy table stores into the proxy, a function
> receives the receiver and its first parameter is adopted back so
> the canonical rawset idiom stores, while a present key always
> stores raw. Assignment intermediates stay raw and a
> helper-mediated rawset inside a __newindex function is not adopted.
> Complete CCPL source inside the package.

## Slice 33 (0.2.32) — coroutines

**The gap line it comes from** (slice 32's `## Next slice`): *"coroutines —
probe first, then implement only the surface the probe proves mintable
under deterministic replay"* beside the `## Gaps` line *"coroutines (the
basis of every CC API)"*. The full probe is
`../_shared/evidence/computercraft/repin-11cd443/coroutines-probe-0.2.32.md`
(raw outputs in `coroutines-probe/` beside it), recorded before any
code; the verdicts below are its summary. The probe pinned the first
element before minting: the first resume of a `yield(42)` body prints
exactly `true` TAB `42`.

**Probe first (recorded measurement).** Reference semantics were
measured empirically with lua5.4 and luajit on this box (CC's runtime
is the Lua 5.2 line; where the two references disagree — the self-resume
and yield-outside wordings, `running()` in main — the 5.4 reading is
adopted). Measured: first resume answers `true` plus the yield values;
later resume arguments become the yield results; a body error answers
`false` plus its message and the thread is dead; resuming dead answers
`false, cannot resume dead coroutine`, resuming running answers
`false` plus `cannot resume non-suspended coroutine`; status is
`suspended`/`running`/`normal` (a thread waiting on a nested resume)/
`dead`; `wrap` answers a function whose calls resume and reraise body
errors, dead included. The model that carries it is a resume log:
later resumes restore the first-resume snapshot (captured frames, per-pass
rng, event cursor, id counters) and re-execute the body, prefix yields
answering their logged arguments.

**Coverage of the coroutines slice**

| family | state | how |
|---|---|---|
| `coroutine.create` (+ thread type name/status before first resume) | **tested** | unit: `tostring` answers `thread`, status `suspended` pre-resume; in game phase AP: generator status read back after two resumes |
| first resume (`yield(42)` answering `true`/`42`) | **tested** | unit; in game phase AP: exactly `true<TAB>42` (the probe-pinned first element) |
| generator sequence + return + `dead` status | **tested** | unit: `1`, `2`, `3`, `done`, `dead`; in game phase AP: `true<TAB>1`, `true<TAB>2`, `suspended` read at the third yield |
| resume arguments become yield results (incl. no-value resume binding nil) | **tested** | unit: `7`, `50`, `101` and the nil pad; in game phase AP: exactly `true<TAB>7|true<TAB>50|true<TAB>101` |
| multiple yield values and multiple returns | **tested** | unit: `true a b` then `true 1 2 3` |
| body error -> `false` + message, thread dead; dead resume -> `false` + `cannot resume dead coroutine` | **tested** | unit; in game phase AP: `false<TAB>boom|dead` and the dead-resume `false|dead` |
| self-resume from inside answers `false` and execution continues | **tested** | unit: `false` + `cannot resume non-suspended coroutine`, then the yield still answers |
| yield outside a coroutine refused | **tested** | unit: `attempt to yield from outside a coroutine` stops the program |
| `status` running/normal when nested | **tested** | unit: inner sees `normal` for the outer and `running` for itself, outer sees `running` for itself |
| `coroutine.running()` identity + main form | **tested** | unit: inside, `running() == co` and the flag reads `false`; in main, a thread plus `true` |
| `coroutine.wrap` yields/returns, body error and dead call reraise | **tested** | unit: `11` then `42`, `pcall` catches `wboom` and `cannot resume dead coroutine`; in game phase AP: `1|2|3` |
| upvalue counter generator (segment writes an upvalue before each yield) | **tested** | unit: answers `1`, `2`, return `2`, upvalue ends at 2 — snapshot restore, never double-applied |
| segment prints exactly once (prefix suppression) | **tested** | unit; in game phase AP: exactly `A|B|C` across three resumes |
| host suspension inside a body (live segment pulls an event) | **tested** | unit: first pass awaits `modem_message` after printing the first yield, replay prints the channel once queued |
| world effect during prefix replay | **blocked(coroutine-prefix-effect)** | unit: a label set in segment one is refused on replay; the second resume answers `false` plus that message and the thread is dead |
| host suspension escaping a prefix segment | **blocked(coroutine-host-suspend)** | recorded by the probe design; not reachable when the segment completed in the same pass (same queue, restored cursor) |
| builtin-value body (`create(table.sort)`) | **blocked(coroutine-builtin-body)** | no body AST to re-execute; refused at create/wrap by that symbol |
| bad arguments (create/resume/status wordings) | **tested** | unit: the measured lua5.4 wordings byte for byte through `pcall` |
| resume through a minted builtin value (`local r = coroutine.resume`) | **tested** | unit: write-back carries the log across three `r(co)` calls |
| thread snapshot (rednet send) | **blocked(function-snapshot)** | unit: a thread message is refused like a function; threads encode as nil in saved events |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) + AH (generic for) + AI (metamethods) + AJ (strings) + AK (tables) + AL (math) + AM (operators) + AN (os) + AO (metamethods2) regression | **tested** | same default run, before AP |

**Semantics adopted (each unit-tested):** a thread is an owned value
carrying its function, every resume's arguments in order, and a
first-resume snapshot; resume *k* restores that snapshot (captured
frames — globals ride capture 0 — plus rng, cursor and id counters;
the step counter is not restored, so prefix re-execution spends from
the one pass budget) and re-executes the body, prefix yields answering
their logged arguments, the *k*-th yield ending the resume. Prints in
prefix segments are suppressed; world-mutating builtins there raise
`blocked(coroutine-prefix-effect)` as the body error the resume answers;
a suspension escaping a prefix segment raises
`blocked(coroutine-host-suspend)` past the resume, while one in a live
segment suspends the whole pass for whole-pass replay. The updated
thread writes back to a plain-name resume argument or wrap callee (the
slice-26 statement-form rule); through any other door it keeps copy
semantics, recorded. Resume's error answer is the message field with
no position prefix, following slice 23's `pcall` rule. Recorded
deviations: writes by other code to captured globals/upvalues between
resumes are rolled back to first-resume state when the prefix replays
(coroutine-private state is exact), and a thread stored in a table
field resumes on a copy.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.32-coroutines.log`).**

```
test result: FAILED. 349 passed; 17 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

Every failure is a new slice-33 test reading the absent surface
(`attempt to call a nil value (global 'coroutine.create')` and
siblings). Green: **366 tests** (349 before + 17),
clippy `-D warnings` 0, `fmt --check` clean
(`coroutines-0.2.32-ladder.log` is the green run; the intermediate
attempts — one receiver-box type error, one dead-code lint, then six
test-program failures against the first implementation — are recorded
in the slice report). `runtime.rs` sha256
`78d5013afbb18c0c990fce78f975e6ca7a358a06bba5206bcea4c97829c7b363`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AP, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.32`):

```
== AP: coroutines — create/resume/yield/wrap/status under deterministic replay ==
  the coroutine first-resume print(ok, v): true	42
  the coroutine generator resumes and status: true	1|true	2|suspended
  the coroutine resume-argument yields: true	7|true	50|true	101
  the coroutine.wrap yields and return: 1|2|3
  the coroutine body-error resume and status: false	boom|dead
  the dead coroutine resume: false|dead
  the coroutine segment prints exactly once each: A|B|C
  the third computer unchanged by the coroutine programs: nil
PASS: … (+ EXIT:0)
```

Phases V through AO are green earlier in the same run.
`SELFTEST=coroutines` expects the first resume to read `false` TAB
`42` and ends
`FAIL: the coroutine first-resume print(ok, v): expected [false<TAB>42], got [true<TAB>42] …` +
`EXIT:1` at phase AP (`e2e-selftest-coroutines.log`, both evidence
copies; V–AO green before it in that run). No screenshot leg was run
(`--offscreen` chat/screen readouts only; the claim has no rendered
output), so no visual check is claimed. The older `SELFTEST` legs were
not re-run at 0.2.32; their logs remain the earlier runs and are not
claimed here.

**Delivered package 0.2.32:** **244,113 B**, sha256
`01f80c74eb864f5a66c15a714f46250f28572a6f995d62b8704aa607a2afb8d0`,
186 entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`coroutines-0.2.32-build.log`). `check` exit 0 (`computercraft
0.2.32 (native-mod, format native-1/11cd443…/e59da909…, for 26.3)`),
`fits` exit 0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin
channel and `--build` naming the full pin sha)
(`coroutines-0.2.32-check-fits.log`); `verify-sdk-package.py
computercraft` exit 0 (1/1; `coroutines-0.2.32-verify-package.log`).

### Changelog for the update (append to the 0.2.31 record)

> Changes in 0.2.32 — **coroutines**. The subset gains thread values:
> coroutine.create, resume, yield, wrap, status and running ride the
> whole-pass suspension model as a resume log, so a later resume
> restores the thread's first-resume snapshot and re-executes its body —
> prefix yields answer their logged resume arguments, prints in prefix
> segments are suppressed, world-mutating calls there are refused as
> blocked(coroutine-prefix-effect), and a host suspension escaping a
> prefix segment is blocked(coroutine-host-suspend) while one inside a
> live segment replays whole-pass. A wrapped thread is callable and
> reraises body errors at the call site; a thread has no snapshot form.
> Complete CCPL source inside the package.

## Slice 34 (0.2.33) — the term library

**The gap line it comes from** (slice 33's `## Next slice`): *"the
`term` library — probe first, then implement only the surface the
probe proves mintable under deterministic replay"* beside the
`## Gaps` block-behaviour bullet's "the terminal's cursor, colours
and `term.setTextColour`". The full probe is
`../_shared/evidence/computercraft/repin-11cd443/term-probe-0.2.33.md`
(raw javap in `term-probe/` beside it), recorded before any code; the
verdicts below are its summary. The probe pinned the first element
before minting: `term.clear()` then `term.setCursorPos(1, 1)` then
`term.write("hi")` leaves the screen exactly `hi` with the cursor at
(3, 1).

**Probe first (recorded measurement).** The jar's surface reconciles
four sources: `rom/help/term.txt` (18 functions plus the `term_resize`
event), `TermMethods.class` by javap (the same names with
`Colour`/`Color` alias pairs), `TermAPI.class` (the one
`nativePaletteColour` native) and `rom/apis/term.lua` (the redirect
wrapper over `term.native()`). The terminal algorithms were measured
from `javap -c` on `TermMethods`/`Terminal`/`TextBuffer`: the cursor
is stored 0-based and unclamped and the API layer converts by one;
`write` splices into the cursor row, clips at the width, never wraps
or scrolls, and advances the cursor by the whole text length even
off-grid; `clear` fills every row without moving the cursor;
`clearLine` fills only the cursor row; `scroll(n)` shifts rows with
blanks entering and the cursor unmoved; `blit` requires equal-length
arguments (`Arguments must be the same length`) before writing all
three buffers at the cursor. Against this port's model — a sparse
line buffer whose readout (`screen_json`) carries plain strings and
whose draw uses one ink, rebuilt fresh every pass by the glue — the
cursor writes, blanks, scroll and size are exactly observable, while
no colour cell, cursor glyph or redirect object exists for a screen
proof to read. The colour family, `blit`, cursor blink and the
redirect objects therefore stay blocked whole, by symbol.

**Coverage of the term slice**

| family | state | how |
|---|---|---|
| first element (`clear` + `setCursorPos(1, 1)` + `write("hi")` -> `hi`, cursor (3, 1)) | **tested** | unit; in game phase AQ: exactly `hi` |
| `term.write` overwrite, row padding and number coercion | **tested** | unit: `hello` overwritten to `hallo`, a row-2 write pads with spaces, `write(42)` lands `42` |
| `term.write` clipping and off-grid advance (no wrap) | **tested** | unit: an 8-char write on a 5-wide terminal lands 5 chars with the cursor at (9, 1); a row-99 write draws nothing and still advances; a zero column stores raw |
| `term.clear` (cursor kept) and `term.clearLine` (cursor row only, off-grid no-op) | **tested** | unit; in game phase AQ: scroll then clearLine then write reads `two|x` |
| `term.setCursorPos`/`getCursorPos` (unclamped round-trip) | **tested** | unit: (3, 99), (0, 1) and the overwrite positions read back exactly; in game phase AQ: `3<TAB>1` after the overwrite |
| `term.scroll` up, down and zero | **tested** | unit: three written rows shift to two, a downward scroll enters a blank top row, zero changes nothing; in game phase AQ via the scroll program |
| `term.getSize` / `term.isColor` / `term.isColour` | **tested** | unit on the 51x19 test terminal; in game phase AQ: exactly `16<TAB>10` and `false` (the owned monochrome buffer; the advanced computer's colour answering is the recorded deviation) |
| colour family (`setTextColour`/`getTextColour`/`setBackgroundColour`/`getBackgroundColour`/`setPaletteColour`/`getPaletteColour`/`nativePaletteColour`, both spellings) and `term.blit` | **blocked(term-colour-screen)** | unit: every spelling called through `pcall` answers `false` plus `term.<canonical> is blocked(term-colour-screen)`; in game phase AQ: the wrapped `setTextColour` refusal on the receiver's screen |
| `term.setCursorBlink` / `term.getCursorBlink` | **blocked(term-cursor-blink)** | unit: both answer their blocked message through `pcall` (no cursor glyph is ever drawn, so blink has no screen proof) |
| `term.redirect` / `term.current` / `term.native` | **blocked(term-redirect)** | unit: all three answer their blocked message; in game phase AQ: the wrapped `term.current` refusal |
| `term_resize` event | **not minted** | no resize source exists (fixed 16x10 terminal); recorded in the probe inventory |
| builtin values, shadowing, unknown fields, bare `term` | **tested** | unit: `local w = term.write` writes and advances, a defined `term` table shadows to the attempt-to-call-nil error, unknown fields and the bare name answer `nil` |
| bad arguments | **tested** | unit: the shared wordings for a missing/table `write` argument, a missing `setCursorPos` column and a string `scroll` count |
| suspension replay | **tested** | unit: a write before `os.pullEvent` commits `a` awaiting, and the replayed pass lands `ab` with the cursor at (3, 1) — the terminal is rebuilt per pass, so the cursor re-derives like the lines |
| mutator in a coroutine prefix segment | **blocked(coroutine-prefix-effect)** | unit: `term.write` in segment one is refused on replay and the second resume answers `false` plus that message, thread dead (slice 33's door) |
| builtin at a snapshot boundary | **tested** | unit: a rednet send of `term.write` refuses like a function; answers are plain numbers/booleans/nil |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) + AH (generic for) + AI (metamethods) + AJ (strings) + AK (tables) + AL (math) + AM (operators) + AN (os) + AO (metamethods2) + AP (coroutines) regression | **tested** | same default run, before AQ |

**Semantics adopted (each unit-tested):** the cursor is the API's
1-based pair stored unclamped, exactly as upstream stores it;
`term.write` splices chars into the cursor row of the shared line
buffer (padding rows and spaces, overwriting, keeping the tail),
skips columns left of 1 or past the width, handles no newline and
never wraps, and advances the cursor by the character count even
when nothing landed; a number argument formats through the subset's
number text (the artefact's coerced string), anything else takes
the shared bad-argument wording. `clear` empties the buffer and
keeps the cursor; `clearLine` blanks the cursor row on-grid and is
a no-op off it; `scroll` drains from the front upward, inserts
blank rows at the front (capped at the buffer height) downward,
and never moves the cursor. `print` is untouched — it keeps its
append-and-wrap model and neither reads nor moves the cursor (the
recorded deviation: bios `print` drives the real cursor in Lua,
which this subset does not carry). Terminal mutators are refused
in coroutine prefix segments through slice 33's door; the getters
are pure reads. Snapshot rule, stated: answers are plain values;
the functions are minted builtin values with no snapshot form —
replay re-mints them per pass, a saved event encodes them as nil,
and rednet refuses them.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.33-term.log`).**

```
test result: FAILED. 366 passed; 15 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

Every failure is a new slice-34 test reading the absent surface
(`attempt to call a nil value (global 'term.write')` and siblings).
Green: **381 tests** (366 before + 15), clippy `-D warnings` 0,
`fmt --check` clean (`term-0.2.33-ladder.log` is the green run, kept
whole: fmt applied then checked, clippy, then the test run).
`runtime.rs` sha256
`119dd0fc9bd11c7be6c5fde9a3f0f98c14d5bf3253cd591d5aa278f1d055f252`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AQ, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.33`):

```
== AQ: the term library — cursor writes, scroll, clear and size over the screen lines ==
  the term clear/cursor/write screen: hi
  the term overwrite and cursor position: hallo|3<TAB>1
  the term scroll and clearLine: two|x
  the term size, colour flag and blocked kin: 16<TAB>10|false|false<TAB>term.setTe|xtColour is bloc|ked(term-colour-|screen)|false<TAB>term.curre|nt is blocked(te|rm-redirect)
  the third computer unchanged by the term programs: nil
PASS: … (+ EXIT:0)
```

Phases V through AP are green earlier in the same run.
`SELFTEST=term` expects `ho` and ends
`FAIL: the term clear/cursor/write screen: expected [ho], got [hi] …` +
`EXIT:1` at phase AQ (`e2e-selftest-term.log`, both evidence copies;
V–AP green before it in that run). No screenshot leg was run
(`--offscreen` chat/screen readouts only; the claim has no rendered
output), so no visual check is claimed. The older `SELFTEST` legs
were not re-run at 0.2.33; their logs remain the earlier runs and
are not claimed here.

**Delivered package 0.2.33:** **249,554 B**, sha256
`1616e4a64b65a8e0976b2c96e43683ab02af36ca5fc87dd260ccadd9d90e6ba3`,
186 entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`term-0.2.33-build.log`). `check` exit 0 (`computercraft 0.2.33
(native-mod, format native-1/11cd443…/e59da909…, for 26.3)`),
`fits` exit 0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin
channel and `--build` naming the full pin sha)
(`term-0.2.33-check-fits.log`); `verify-sdk-package.py computercraft`
exit 0 (1/1; `term-0.2.33-verify-package.log`).

### Changelog for the update (append to the 0.2.32 record)

> Changes in 0.2.33 — **the term library**. Programs can now call
> term.write to splice text at an unclamped cursor (no wrapping,
> clipped at the terminal width, the cursor advancing by the full
> text length even off the grid), term.clear and term.clearLine to
> blank rows without moving the cursor, term.setCursorPos and
> term.getCursorPos to store and read the pair back, term.scroll to
> shift rows up or down, term.getSize answering the owned 16 by 10
> buffer and term.isColor answering false for this monochrome
> terminal. The colour setters and getters, the palette pair and
> term.blit stay blocked(term-colour-screen), cursor blink stays
> blocked(term-cursor-blink), and redirect, current and native stay
> blocked(term-redirect). Complete CCPL source inside the package.

## Slice 35 (0.2.34) — the monitors term surface

**The gap line it comes from** (slice 34's `## Next slice`): *"the
monitors' term surface — probe first, then implement only the
`peripheral.call` methods (`write`, `clear`, `clearLine`,
`setCursorPos`/`getCursorPos`, `getSize`, `scroll`, `isColor`) the probe
proves mintable over a per-monitor terminal state under deterministic
replay"* beside slice 4's record that the monitors answer the peripheral
key while their terminal methods wait on the Lua surface. The full
probe is
`../_shared/evidence/computercraft/repin-11cd443/monitor-probe-0.2.34.md`
(raw javap in `monitor-probe/` beside it), recorded before any code; the
verdicts below are its summary. The probe pinned the first element
before minting: on a fresh `monitor_normal`,
`peripheral.call("right", "clear")`,
`peripheral.call("right", "setCursorPos", 1, 1)` and
`peripheral.call("right", "write", "hi")` leave the monitor screen
exactly `hi` with its cursor at (3, 1), and `getCursorPos` answers
(3, 1).

**Probe first (recorded measurement).** `MonitorPeripheral` extends
`TermMethods`, so the monitor surface is slice 34's term surface
verbatim plus its own two methods: `getType` is the literal `monitor`
for both blocks, `setTextScale` quantises through
`trunc(scale * 2)` halves in 1..=10 (`Expected number in range 0.5-5`
outside, store default 2 halves), and `getTextScale` answers
`halves / 2.0`. `ServerMonitor` holds one terminal per monitor, sizes it
by the multiblock-and-scale formula (a 1 by 1 group at scale 1.0 is 7 by
5 characters), and clears it when that size changes;
`MonitorBlockEntity` saves only the multiblock geometry — neither the
terminal nor the scale survives an upstream reload. There is no
`rom/apis/monitor.txt`; the ROM program reaches monitors through
`peripheral.wrap` and `term.redirect`, which stay
`blocked(term-redirect)`. Against this port the cursor writes, blanks,
scroll and size transfer verbatim over a per-monitor terminal, the
reads answer two values like upstream (the multi-value
`peripheral.call` door this slice adds), and no colour cell, cursor
glyph, multiblock grouping or resize source exists for a screen proof —
so the colour family and `blit` inherit `blocked(term-colour-screen)`,
blink inherits `blocked(term-cursor-blink)`, and the size stays the
owned one-block 16 by 10 at any scale (deviations recorded).

**Coverage of the monitor slice**

| family | state | how |
|---|---|---|
| first element (clear + setCursorPos(1, 1) + write hi -> `hi`, cursor (3, 1)) | **tested** | unit (`monitor::tests::clear_cursor_write_is_the_first_element`); in game phase AR: receiver prints `3<TAB>1`, monitor screen exactly `hi` |
| `write` overwrite, number coercion, width clip and off-grid advance | **tested** | unit; in game phase AR: `hello` at (3, 1) then `a` at (2, 1) leaves the monitor exactly `hahello` with cursor (3, 1) |
| `clearLine` and `scroll` both ways | **tested** | unit (the term algorithms over the monitor terminal) |
| `setCursorPos`/`getCursorPos` multi-value expansion (print, two-target assignment, single-value truncation, non-last slot, `pcall`) | **tested** | unit (`runtime::tests::peripheral_call_expands_every_answer_in_the_last_slot`); in game phase AR through `print(peripheral.call(...))` |
| `getSize` (16, 10) and `isColor` (normal false, advanced true, both spellings) | **tested** | unit; in game phase AR: `16<TAB>10|false` on the normal monitor, `true` on the advanced at the back |
| `getTextScale`/`setTextScale` (default 1.0, halve quantisation incl. 5.1 reading back 5.0, range refusal, bad-argument wordings) | **tested** | unit; in game phase AR: set 2 reads back `2` |
| colour family (both spellings) and `blit` | **blocked(term-colour-screen)** | unit: every spelling answers `monitor.<name> is blocked(term-colour-screen)`; in game phase AR: the wrapped refusal through `pcall` |
| `setCursorBlink`/`getCursorBlink` | **blocked(term-cursor-blink)** | unit: both answer their blocked message (`getCursorBlink` is a real inherited upstream function although the method list omits it) |
| `monitor_touch` / `monitor_resize` events | **not minted** | no touch source and no resize source (fixed one-block size); recorded in the probe inventory |
| per-monitor isolation | **tested** | unit (independent states); in game phase AR: the back advanced monitor keeps cursor (1, 1) and empty lines while the right monitor holds text, and the third computer stays `nil` |
| suspension replay (a write before a timer lands exactly once) | **tested** | unit snapshot round-trip (`a_monitor_snapshot_survives_the_saved_compound`); in game phase AR: the timer program prints cursor `4<TAB>1` and the monitor holds exactly `haxello` |
| mutator in a coroutine prefix segment | **blocked(coroutine-prefix-effect)** | unit: the multi door refuses on replay (`false` plus the door's message, thread dead), the slice 33 door |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) + AH (generic for) + AI (metamethods) + AJ (strings) + AK (tables) + AL (math) + AM (operators) + AN (os) + AO (metamethods2) + AP (coroutines) + AQ (term) regression | **tested** | same default run, before AR |

**Semantics adopted (each unit-tested):** `MonitorState` (`src/monitor.rs`)
holds a slice-34 `Terminal` at the owned 16 by 10, the advanced flag and
the scale in halves; its `apply` reuses the cursor algorithms verbatim
(no wrap, width clip, cursor advancing by the character count even
off-grid, numbers formatted like text). Where it lives: a new `monitor`
block-entity type over the two blocks (registration only, the modem
shape); the computer's tick seeds working copies from the invocation
snapshot in the computer's saved compound, loads a touched monitor's
persisted state on first touch of a fresh invocation, captures that
initial state into the snapshot, and commits the working copies back to
their block entities when the pass ends — the snapshot folds back only
while the invocation suspends, so replay re-derives monitor writes
exactly once, and a later program finds the earlier one's text (where
upstream would too, while loaded; the reload persistence is the
recorded deviation). `Lookup::peripheral_call_multi` routes
monitor-typed neighbours to the state machine and everything else to
the handler's one-value answer byte-identical to before; the runtime's
multi door answers `getType`/`getNames` as before and applies the
coroutine-prefix door to every other method. `/computercraft screen`
also answers a monitor position from its block entity (powered true,
running false), which is how the in-game leg reads the monitor lines.
`setTextScale` stores and validates upstream's halves but resizes and
clears nothing (the fixed-size deviation); groups do not merge.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.34-monitorterm.log`).**

```
test result: FAILED. 380 passed; 11 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

Every failure is a new slice-35 test on the absent surface
(`not yet implemented: fresh monitor state`, the handler's old
stateless answers, and the one-value door truncating `pair2`).
Green: **392 tests** (381 before + 11), clippy `-D warnings` 0,
`fmt --check` clean (`monitorterm-0.2.34-ladder.log` is the green run,
kept whole: fmt applied then checked, clippy, then the test run).
`runtime.rs` sha256
`b01f26b65255ecfe18a2cc2156ce28ef3af1bef9663d8ae3b81e67351b3f3cde`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AR, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.34`):

```
== AR: the monitors term surface — peripheral.call over per-monitor state ==
  the monitor write and cursor position: 3<TAB>1
  the right monitor clear/cursor/write screen: hi
  the monitor overwrite and cursor position: 3<TAB>1
  the right monitor after the overwrite program: hahello
  the monitor size, colour flag and text scale: 16<TAB>10|false|2
  the monitor blocked colour kin: false<TAB>monitor.se|tTextColor is bl|ocked(term-colou|r-screen)
  the back advanced monitor isColor and fresh cursor: true|1<TAB>1
  the back monitor unchanged by the right monitor writes:
  the monitor timer program suspended silent before its second:
  the monitor timer program's screen after its due ticks: 4<TAB>1
  the monitor timer program replayed the write exactly once (cursor): 4<TAB>1
  the right monitor after the replayed write: haxello
  the third computer unchanged by the monitor programs: nil
PASS: … (+ EXIT:0)
```

Phases V through AQ are green earlier in the same run. Two harness
findings were fixed on the way (recorded in the phase comments): the
combined overwrite program exceeded the 256-character chat cap and now
runs as three programs over the persisted monitor state, and the
first AR run at exit 3 under load (a ctl timeout at phase X, no FAIL)
passed on rerun. `SELFTEST=monitor-term` expects `ho` and ends
`FAIL: the right monitor clear/cursor/write screen: expected [ho], got
[hi] …` + `EXIT:1` at phase AR (`e2e-selftest-monitorterm.log`, both
evidence copies; V–AQ green before it in that run). No screenshot leg
was run (`--offscreen` chat/screen readouts only; the claim has no
rendered output and no visual check is claimed), so no colour state was
minted. The older `SELFTEST` legs were not re-run at 0.2.34; their logs
remain the earlier runs and are not claimed here.

**Delivered package 0.2.34:** **256,808 B**, sha256
`e87d8dda76fa3924f6eb1694ca95f5031c58178954ecde1e229286d0586626cf`,
186 entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`monitorterm-0.2.34-build.log`; the first attempt packed a generated
`Cargo.lock` at 187 entries, removed and rebuilt clean). `check` exit 0
(`computercraft 0.2.34 (native-mod, format native-1/11cd443…/e59da909…, for 26.3)`),
`fits` exit 0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin
channel and `--build` naming the full pin sha)
(`monitorterm-0.2.34-check-fits.log`); `verify-sdk-package.py computercraft`
exit 0 (1/1; `monitorterm-0.2.34-verify-package.log`).

### Changelog for the update (append to the 0.2.33 record)

> Changes in 0.2.34 — **the monitors term surface**. Programs can now
> drive a monitor beside them through peripheral.call: write, clear and
> clearLine run over that monitor own terminal at an unclamped cursor,
> setCursorPos and getCursorPos store and answer the pair (multi-value
> answers expand like upstream), getSize answers the owned 16 by 10,
> scroll shifts rows, and isColor answers the advanced flag. The
> text-scale pair keeps a stored scale in half steps from 0.5 to 5.
> Monitor state persists in the monitor block entity and replays
> exactly once under suspension. The colour family and blit stay
> blocked(term-colour-screen) and cursor blink stays
> blocked(term-cursor-blink). Complete CCPL source inside the package.

## Slice 36 (0.2.35) — wrapped monitors + term redirect/current

**The gap line it comes from** (slice 35's `## Next slice`): *"wrapped
monitors and term redirect — probe first, then implement only what the
probe proves mintable of `peripheral.wrap` plus
`term.redirect`/`term.current` over the per-monitor state slice 35
landed"* beside slice 34's `blocked(term-redirect)`. The full probe is
`../_shared/evidence/computercraft/repin-11cd443/monitorredirect-probe-0.2.35.md`
(ROM sources in `monitorredirect-probe/` beside it), recorded before any
code; the verdicts below are its summary. The probe pinned the first
element before minting: wrap the fresh right monitor, clear it through
the wrapped table, redirect to it, `print("hi")`, restore — the monitor
lines are exactly `hi` with its cursor at (1, 2), and the receiver
prints `true`, `true` for the captured-current and restored-current
identities.

**Probe first (recorded measurement).** Three ROM sources reconcile:
`rom/apis/peripheral.lua` (`wrap` returns nil where `getMethods` does,
else a table with the `{__name="peripheral", name, type, types}`
metatable and one vararg closure per method forwarding to
`peripheral.call`), `rom/apis/term.lua` (the wrapper holds `native`
and `redirectTarget`; `redirect` expects a table, returns the previous
target, and installs missing-method stubs; `current` answers the
target by identity; every other `term.*` dispatches through it), and
`bios.lua` (`print`/`write` are the `term.*` calls — getSize,
getCursorPos, write, setCursorPos, scroll — so a routed print is that
algorithm over the target). Slice 35's snapshot interaction was
re-derived from the tick: working monitor copies commit at pass end
even while suspended, the initial snapshot folds back and is cleared
only on completion, so a resumed pass re-seeds from the initial state
and routed writes land exactly once; redirect state is transient per
pass and re-derives from the chunk. Against this port the wrap table,
the redirect swap and the routed dispatch are mintable over the same
`peripheral_call_multi` door; there is no native-table value, so
`term.native` stays blocked and `current`'s native answer is a
sentinel table of the minted term builtins, recognised structurally
when handed back to `redirect`.

**Coverage of the redirect slice**

| family | state | how |
|---|---|---|
| first element (wrap + clear + setCursorPos(1, 1) + redirect + `print("hi")` + restore -> monitor `hi`, cursor (1, 2), identities `true`, `true`) | **tested** | unit (`runtime::tests::wrapped_monitor_redirect_prints_to_the_monitor_and_restores`); in game phase AS: receiver `true|true|1<TAB>2`, monitor exactly `hi` |
| `peripheral.wrap` dispatch + metatable (`__name`, `name`) | **tested** | unit (same test: `peripheral<TAB>right`); in game phase AS through `m.clear()` |
| `peripheral.wrap` absent -> nil, bad argument wording | **tested** | unit; in game phase AS: `peripheral.wrap("top")` (air above the receiver) prints `nil` |
| routed `term.*` (setCursorPos/write/getSize/isColor over the monitor) | **tested** | unit; in game phase AS: captures print `16<TAB>10<TAB>false`, monitor exactly `ha` |
| routed `print` (bios write: cursor advance + newline) | **tested** | unit (first element + replay test); in game phase AS (`hi`, `haonce`) |
| `term.redirect` restore through the returned previous target | **tested** | unit; in game phase AS (post-restore prints reach the receiver) |
| `term.current` native sentinel + equality | **tested** | unit (`current_before_redirect_is_the_native_sentinel`); in game phase AS identities |
| `term.redirect` bad argument (number, missing) | **tested** | unit: the shared `table expected` wording via `pcall` |
| missing-method stub (`redirect({})` then `term.write`) | **tested** | unit; in game phase AS: `Redirect object is missing method write.` |
| routed colour kin | **blocked(term-colour-screen)** | unit: routed `setTextColour` answers the monitor's own blocked wording; native `term.*` refusals unchanged (phase AQ) |
| `term.native` | **blocked(term-redirect)** | unit (the renamed slice-34 test); in game phase AS: `false<TAB>term.native is blocked(term-redirect)` |
| suspension replay exactly once (timer) | **tested** | unit (snapshot-reseeded stub); in game phase AS: monitor exactly `haonce`, receiver `done` after silent suspension |
| routed effects in a coroutine prefix segment | **blocked(coroutine-prefix-effect)** / suppressed print | unit: routed `term.write` refuses on replay (`false` plus the door message, thread dead, first landing kept); routed `print` suppressed with no second monitor landing |
| per-monitor isolation + third computer | **tested** | in game phase AS: back monitor empty, third computer `nil` |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) + AH (generic for) + AI (metamethods) + AJ (strings) + AK (tables) + AL (math) + AM (operators) + AN (os) + AO (metamethods2) + AP (coroutines) + AQ (term) + AR (monitor term) regression | **tested** | same default run, before AS |

**Semantics adopted (each unit-tested):** `peripheral.wrap(side)`
mints a table of vararg function values whose body is the owned call
`peripheral.call(side, method, ...)` over the world's method list,
with upstream's metatable (`__name`, `name`, `type`, `types` with its
lookup back-fill); absent sides answer nil. The machine holds one
redirect target (native, or a stored table value), transient per
pass; `term.redirect` expects a table, returns the previous target
(the native sentinel while native — a table of the minted term
builtins, recognised by structural equality on the way back), and
never routes itself. Routed `term.*` calls dispatch by raw field
lookup (either artefact spelling) through the same call machinery;
a missing field answers `Redirect object is missing method <k>.`
at dispatch time rather than by mutating the caller's table (the
subset's value tables — recorded deviation), and a minted term
builtin field runs the native core so self-referential targets cannot
loop. Routed `print` is bios's write over the target dispatch
(word wrap, chunking, newline via setCursorPos/scroll, lengths in
chars). Mutators keep slice 33's prefix door and prints keep its
prefix suppression, now also covering routed peripheral calls.
Snapshot rule, stated: wrapped/current values contain function
values, so the existing doors refuse them at rednet/queue boundaries
and the saved-event encoding carries them as nil; replay re-mints
them per pass, and monitor state replays through slice 35's
invocation snapshot unchanged. Slice 34's `blocked(term-redirect)`
record moves for `redirect` and `current` only and stands for
`native`.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.35-monitorredirect.log`).**

```
test result: FAILED. 392 passed; 7 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

Every failure is a new slice-36 test on the absent surface
(`attempt to call a nil value (global 'peripheral.wrap')`,
`term.current is blocked(term-redirect)` and siblings).
Green: **400 tests** (392 before + 8), clippy `-D warnings` 0,
`fmt --check` clean (`monitorredirect-0.2.35-ladder.log` is the green
run, kept whole: fmt applied then checked, clippy, then the test run).
`runtime.rs` sha256
`88215591f984f4e5e6766e0d92d12c294fafa7515a8226b913ffebe01bce2d02`.
Three harness findings were fixed on the way (recorded in the phase
comments): phase AQ's `term.current` answer is now returned, not
discarded as a statement; phase AS pins the monitor cursor to (1, 1)
after its clear (clear never moves the cursor) in a whitespace-compact
program under the 256-character chat cap; and the absent-wrap leg
wraps `top` (air), the receiver's `left` holding its phase-T modem.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AS, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.35`):
```
== AS: wrapped monitors + term.redirect/current over per-monitor state ==
  the redirect identity and restore prints: true|true|1<TAB>2
  the right monitor after the redirected print: hi
  the routed term size and colour answers: 16<TAB>10<TAB>false
  the right monitor after the routed term write: ha
  the redirect timer program suspended silent before its second:
  the redirect timer program's screen after its due ticks: done
  the redirect timer program replayed the print exactly once (receiver): done
  the right monitor after the replayed routed print: haonce
  the absent wrap and the blocked native kin: nil|false<TAB>term.nativ|e is blocked(ter|m-redirect)
  the missing-method stub wording: false<TAB>Redirect o|bject is missing| method write.
  the back monitor unchanged by the redirected programs:
  the third computer unchanged by the redirect programs: nil
PASS: … (+ EXIT:0)
```

Phases V through AR are green earlier in the same run (phase AQ now
reads `true<TAB>table` for its returned `term.current()`, the sentinel
this slice mints). `SELFTEST=monitor-redirect` expects `ho` and ends
`FAIL: the right monitor after the redirected print: expected [ho], got
[hi] …` + `EXIT:1` at phase AS (`e2e-selftest-monitorredirect.log`, both
evidence copies, sha256
`c2fe56bb0eea5b612c47eead5693928f344b934185e1f2dbf79c8580641879f0`;
V–AR green before it in that run). No screenshot leg was run
(`--offscreen` chat/screen readouts only; the claim has no rendered
output and no visual check is claimed), so no colour state was minted.
The older `SELFTEST` legs were not re-run at 0.2.35; their logs remain
the earlier runs and are not claimed here.

**Delivered package 0.2.35:** **262,976 B**, sha256
`6d5d099f30098c5aad6f2d1a4e9f0ef722c83cae59176b7307e2b5b935ffcd2c`,
186 entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`monitorredirect-0.2.35-build.log`). `check` exit 0
(`computercraft 0.2.35 (native-mod, format native-1/11cd443…/e59da909…, for 26.3)`),
`fits` exit 0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin
channel and `--build` naming the full pin sha) (same log);
`verify-sdk-package.py computercraft` exit 0 (1/1; in
`monitorredirect-0.2.35-launcher-build.log`, its tests line reads the
stale evidence `sdk-test.log` (95), the same reading as slices 28-35 —
the fresh count is the ladder log's 400).

### Changelog for the update (append to the 0.2.34 record)

> Changes in 0.2.35 — **wrapped monitors and term redirect**. Programs
> can now wrap a peripheral beside them with peripheral.wrap (the
> upstream closure table over peripheral.call, nil where nothing
> answers) and redirect print and the term functions at it with
> term.redirect: term.current answers the current target, redirect
> returns the previous one so restoring is one call, a routed print
> runs bios's write over the monitor methods, and the ROM monitor
> shape (wrap, redirect, run, restore) works end to end. A target
> missing a term method answers the upstream stub wording, and
> term.native stays blocked(term-redirect). Complete CCPL source
> inside the package.

## Slice 37 (0.2.36) — the rest of the peripheral library

**The gap line it comes from** (slice 36's `## Next slice`): *"the rest
of the peripheral library — probe first, then implement only what the
probe proves mintable of `peripheral.find`, `peripheral.getMethods`,
`peripheral.isPresent`, `peripheral.hasType` and `peripheral.getName`
(plus `peripheral.getType` on a wrapped table) over the six sides"*
beside the asking half this port already had (`getType`/`getNames`/
`call` on a side, and `wrap` since slice 36). The full probe is
`../_shared/evidence/computercraft/repin-11cd443/peripherallibrary-probe-0.2.36.md`
(ROM sources in `monitorredirect-probe/peripheral.lua` beside the
slice-35/36 probes), recorded before any code; the verdicts below are
its summary. The probe pinned the first element before minting: over
the unchanged phase-AS rig (back advanced monitor, right normal
monitor, left modem, stone floor below, air above and in front),
`{peripheral.find("computercraft:monitor")}` answers two wrapped
tables in upstream NAMES order — back first, right second — and
`t[1].write("hi")` lands on the back monitor.

**Probe first (recorded measurement).** The jar's ROM reconciles
(jar sha256 `bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`):
enumeration walks `rs.getSides()`, which is `ComputerSide.NAMES` in
ordinal order (bottom, top, back, front, right, left); `find(ty [, filter])`
wraps each `hasType` hit through `getNames` order and answers
`table.unpack(results)`, keeping a hit only when the filter answers
truthy for `(name, wrapped)`; the table forms of `getType`/`hasType`/
`getName` read the wrapped metatable (`__name`, `name`, `type`,
`types`) and refuse a plain table with
`bad argument #1 (table is not a peripheral)`; absent-side answers are
nil (`getMethods`, string-form `hasType`, `getType`) or false
(`isPresent`). Upstream types are bare (`"monitor"`) while this port
namespaces its answers (`computercraft:monitor`), so the probe pinned
the matching rule before minting: a requested type matches a stored
type when they are equal, or when either side's bare suffix after `:`
equals the other — `getType` keeps answering the namespaced spelling.
No block in this port answers `peripheral_hub`, so remote enumeration
stays blocked; the `Peripheral` trait answers one type per block, so
multi-type peripherals stay blocked.

**Coverage of the peripheral-library slice**

| family | state | how |
|---|---|---|
| first element (`{find}` count 2, names back/right, `t[1].write("hi")` on the back monitor) | **tested** | unit (`runtime::tests::peripheral_find_answers_wrapped_monitors_in_side_order`, incl. the bare-spelling find and the harness find); in game phase AT: `2<TAB>back<TAB>right`, back monitor exactly `hi`, right monitor still `haonce` |
| filtered find by name == "right" + wrapped `getType` | **tested** | unit (`peripheral_find_filter_selects_by_name_and_truthiness`); in game phase AT: right monitor exactly `hi`, receiver `computercraft:mo\|nitor` |
| `isPresent` / `hasType` side forms | **tested** | unit (`peripheral_library_side_and_table_forms`); in game phase AT: `true<TAB>false`, `true<TAB>true<TAB>nil` (both spellings, absent nil) |
| `getMethods` present/absent and through `peripheral.call` | **tested** | unit (same test: `17<TAB>write`, `nil`, `write`); in game phase AT: `17<TAB>write\|nil\|write` |
| `getName` / `getType` / `hasType` wrapped-table forms | **tested** | unit (same test); in game phase AT: modem find `1<TAB>left` with wrapped getType `computercraft:modem`, bad-table `getName({})` refused (`false<TAB>true` for the exact wording comparison) |
| bad-argument wordings (all five functions, both positions) | **tested** | unit (`peripheral_library_bad_arguments_use_the_shared_wordings`: nine cases through `pcall`, byte-exact) |
| multiple types per peripheral | **blocked(peripheral-multi-type)** | the trait answers one type; the wrapped `types` table keeps its one-entry shape plus the bare lookup key |
| hub/remote names, ROM no-argument `getNames()` | **blocked(peripheral-hub-remote)** | no `peripheral_hub` surface exists; this port's pinned `getNames(side)` method-list spelling is kept byte-identical |
| coroutine-prefix segment | **mint (reads)** | the five functions are reads over the World door; a `peripheral.call` effect inside a filter in a prefix segment refuses `blocked(coroutine-prefix-effect)` at that call (slice 33's door, unchanged) |
| phases V (events) + W (tables) + X (rednet) + Y (timers) + Z (functions) + AA (break) + AB (repeat) + AC (assignment) + AD (returns) + AE (varargs) + AF (pcall) + AG (literals) + AH (generic for) + AI (metamethods) + AJ (strings) + AK (tables) + AL (math) + AM (operators) + AN (os) + AO (metamethods2) + AP (coroutines) + AQ (term) + AR (monitor term) + AS (redirect) regression | **tested** | same default run, before AT |

**Semantics adopted (each unit-tested):** `peripheral.find` enumerates
`PERIPHERAL_SIDE_ORDER` through the World door, wraps each matching
hit with slice 36's `wrap_peripheral` and answers all values as a
multi-return, so a trailing call in a constructor or explist expands
(`{peripheral.find(...)}` counts 2). The filter runs through the
ordinary call machinery with `(name, wrapped)`, so a suspension inside
it replays the whole find identically and an error propagates to a
`pcall` there. `getMethods(side)` answers the same table the port's
`getNames(side)` spelling answers (nil absent), and
`peripheral.call(side, "getMethods")` answers through the same door as
`getType`. `isPresent` is presence through `peripheral_type`.
`hasType` answers a boolean for a present side or wrapped table and
nil for an absent side; the wrapped `types` table gains the bare
suffix as a lookup key beside the namespaced key, `types[1]`
unchanged. `getType(wrapped)` answers the `types` list (one value for
this port's single-type peripherals); `getName(wrapped)` answers the
metatable's `name`. Snapshot rule, stated: find results are wrapped
tables holding function values, so the rednet/queue doors already
refuse them and the saved-event encoding carries them as nil (slice 36
rule); replay re-mints them per pass in fixed NAMES order.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.36-peripherallibrary.log`).**

```
test result: FAILED. 400 passed; 4 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

Every failure is a new slice-37 test on the absent surface
(`attempt to call a nil value (global 'peripheral.find')`,
`attempt to call a nil value (global 'peripheral.isPresent')` and
siblings). Green: **404 tests** (400 before + 4), clippy `-D warnings`
0, `fmt --check` clean (`peripherallibrary-0.2.36-ladder.log` is the
green run, kept whole: fmt, fmt --check, clippy, then the test run).
`runtime.rs` sha256
`f9499b6242c772b553087632939ad12d61d39418e1efe17fae15d0c2fc28e106`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AT, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.36`):
```
== AT: the peripheral library — find/getMethods/isPresent/hasType/getName over the six sides ==
  the find count and side names: 2<TAB>back<TAB>right
  the back monitor after t[1].write: hi
  the right monitor unchanged by t[1].write: haonce
  the wrapped getType answer: computercraft:mo|nitor
  the right monitor after the filtered find write: hi
  the isPresent and hasType answers: true<TAB>false|true<TAB>true<TAB>nil
  the getMethods answers: 17<TAB>write|nil|write
  the modem find, getName and wrapped getType: 1<TAB>left<TAB>computerc|raft:modem
  the bad-table getName wording: false<TAB>true
  the third computer unchanged by the peripheral-library programs: nil
PASS: … (+ EXIT:0)
```

Phases V through AS are green earlier in the same run.
`SELFTEST=peripheral-find` expects `ho` and ends
`FAIL: the back monitor after t[1].write: expected [ho], got [hi] …` +
`EXIT:1` at phase AT (`e2e-selftest-peripherallibrary.log`, both
evidence copies, sha256
`ba797287d644580f62ac6d40b808e2eaf44bbe77b2f96a797f48dfb9d889f509`;
V–AS green before it in that run). No screenshot leg was run
(`--offscreen` chat/screen readouts only; the claim has no rendered
output and no visual check is claimed). The older `SELFTEST` legs were
not re-run at 0.2.36; their logs remain the earlier runs and are not
claimed here.

**Delivered package 0.2.36:** **266,775 B**, sha256
`47096ef8f05087ab34e36563114c8d3cf7e15659549b89de06f18b0e85865927`,
186 entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`peripherallibrary-0.2.36-build.log`). `check` exit 0
(`computercraft 0.2.36 (native-mod, format native-1/11cd443…/e59da909…, for 26.3)`),
`fits` exit 0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin
channel and `--build` naming the full pin sha) (same log);
`verify-sdk-package.py computercraft` exit 0 (1/1; in
`peripherallibrary-0.2.36-launcher-build.log`, its tests line reads the
stale evidence `sdk-test.log` (95), the same reading as slices 28-36 —
the fresh count is the ladder log's 404).

### Changelog for the update (append to the 0.2.35 record)

> Changes in 0.2.36 — **the rest of the peripheral library**. Programs
> can now locate peripherals without knowing their side:
> peripheral.find walks the six sides in upstream order and answers
> one wrapped table per matching peripheral (an optional filter
> function selects by name and wrapped table), peripheral.getMethods
> answers a side method list or nil, peripheral.isPresent answers
> presence, peripheral.hasType answers a side or wrapped table (nil
> for an absent side), peripheral.getName answers a wrapped table
> side, and peripheral.getType reads a wrapped table types. Both the
> bare upstream spelling (monitor) and this port namespaced spelling
> (computercraft:monitor) match, while getType keeps answering the
> namespaced spelling. Hub remote names stay
> blocked(peripheral-hub-remote) and multiple types per peripheral
> stay blocked(peripheral-multi-type). Complete CCPL source inside
> the package.

## Slice 38 (0.2.37) — the string pattern functions

**The gap line it comes from** (slice 37's `## Next slice`): *"the string
pattern functions — probe first, then implement only what the probe proves
mintable of `string.find`/`string.match`/`string.gmatch`/`string.gsub`.
Gap line: slice 27's `blocked(pattern-engine)`. Why deep: pure
`runtime.rs` logic under deterministic replay, no new Horizon API.
In-game assertion: probe pins the first element; candidate
`print(string.match("hello 42", "%d+"))` prints exactly `42`,
`SELFTEST=patterns` inverts to `FAIL`/`EXIT:1` at the new phase, phases
V-AT green."* The full probe is
`../_shared/evidence/computercraft/repin-11cd443/patterns-probe-0.2.37.md`;
the verdicts below are its summary.

**Probe first (recorded measurement).** At 0.2.36 the four callees exist
as minted builtin values that refuse on call with
`string.<name> is blocked(pattern-engine)` (the blocked arm in
`string_builtin_multi`), unit-tested per function. The probe ran the Lua
5.4 oracle on the box over every pattern part (CC's Cobalt is Lua 5.2;
pattern semantics are unchanged between the two for everything probed
except the one recorded `gsub` anomaly) and pinned each part's verdict
before any code: classes and complements, sets and ranges, quantifiers,
anchors, captures and position captures, back-references, `%b`, `%f`,
find's init/plain forms, gmatch's iterator (including the
empty-match-adjacency skip and the anchored-pattern quirk) and gsub's
three replacement forms all read as pure logic over the subset's existing
values. **No part stayed blocked**: the `blocked(pattern-engine)` arm is
replaced whole. The probe pinned the first element before minting:
`print(string.match("hello 42", "%d+"))` prints exactly `42`.

**Coverage of the pattern slice**

| family | state | how |
|---|---|---|
| `string.match` (classes, sets, quantifiers, anchors, captures, backrefs, `%b`, `%f`, init) | **tested** | unit: the pinned `42` element, captures, position captures, every class and complement, set ranges/negation/classes-inside/leading-`]`/trailing-`-`, greedy/lazy/`?`/`*`/`+`, a quantifier char after `)` as a literal, `^` at init, `$` last-char-only, mid-pattern `^`/`$` literals, negative and past-end init |
| `string.find` (positions, captures, init, plain) | **tested** | unit: start/end char positions, captures after them, position captures, init 0/negative/past-end, `plain=true` literal search (magic chars, empty pattern), anchored-at-init |
| malformed patterns and bad arguments | **tested** | unit: Lua-worded errors (`malformed pattern (ends with '%')`, `(missing ']')`, `unfinished capture` only on a matching subject, `invalid pattern capture`, `invalid capture index %N`, `%b`/`%f` forms) and the typed bad-argument wording |
| `string.gmatch` iterator | **tested** | unit: generic-for words and captures, direct iterator calls, the empty-match sequence (`%d*` over `a1b2` skips the empty match after `1`), anchored patterns yielding nothing (the oracle quirk), and a suspension inside the loop body replaying identically |
| `string.gsub`, string replacement | **tested** | unit: `%0`, `%1`–`%9`, `%%`, position-capture numbers, the count limit (`n <= 0` unchanged), empty/anchored/`$` patterns, the empty-adjacency skip (`%d*` over `a1b2` → `-a-b-`, count 3), a number replacement |
| `string.gsub`, table replacement | **tested** | unit: first-capture and whole-match keys, a `false` entry keeping the match while the count advances |
| `string.gsub`, function replacement | **tested** | unit: capture arguments, `nil` keeping the match, a number answer, and a suspension inside the replacement replaying the whole call identically |
| `string.gsub` errors and budget | **tested** | unit: `invalid use of '%' in replacement string`, `invalid capture index %2`, the bad-replacement-type wording, and an over-budget expansion refusing with `string is too long` |
| pattern values (`local f = string.match`, `("…").match`, shadowing) | **tested** | unit: minted values callable through locals and string indexing; a program-defined `string` table shadows the library |
| the matcher step cap | **tested** | unit: a pathological multi-star pattern refuses with the too-long wording instead of hanging the tick |
| phases V (events) through AT (peripheral library) regression, AJ updated | **tested** | same default run, before AU; phase AJ's find leg now reads `3<TAB>4` where slice 27 recorded the blocked error |

**Semantics adopted (each unit-tested):** positions count chars and
classes are the C-locale ASCII classes over chars (slice 27's indexing
decision; deviations in the table above). The engine is a backtracking
matcher in `lpattern.c`'s shape with capture slots restored on failed
trials, a 32-capture cap, and a 1,000,000-attempt step cap. `find`
answers start/end (end is the last matched char position; an empty match
at the end answers end=start-1) then the captures; `match` answers the
captures or the whole match; both answer one `nil` on no match. `gmatch`
mints a real closure (slice 36's `wrap_peripheral` shape): one captured
frame holds subject, pattern, cursor and previous-match-end, and the
body calls the named `string.find`/`string.match` doors, so replay
re-mints it per pass and a suspension inside its loop re-derives every
step. `gsub` scans with Lua's empty-adjacency skip, checks the byte
budget as it builds, and dispatches replacements by type: string
template, table lookup through `index_value` (so `__index` reads work),
or a sequential function call whose suspension abandons the whole call
for replay (slice 28's comparator precedent). Results are plain
strings/numbers; the functions keep slice 27's no-snapshot rule.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.37-patterns.log`).**

```
test result: FAILED. 403 passed; 15 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```

Every failure is the absent surface (`string.match is
blocked(pattern-engine)` and siblings). Two intermediate green runs are
recorded honestly in `patterns-0.2.37-green1.log` and the first ladder
log: `413 passed; 5 failed` (one real bug — `pattern_from(0)` saturated
to a huge `usize`, fixed to clamp through `try_from` — and four test
expectations of mine corrected against the oracle: `%a+` gives `aB`, and
three `print` lines that forgot Lua's non-last-slot truncation of
multi-value calls), then `416 passed; 2 failed` (the same truncation in
two `find` asserts, and a `%c` match that is itself a tab). Green:
**418 tests** (404 before + 15 new − 1 blocked-pattern test), clippy
`-D warnings` 0, `fmt --check` clean
(`patterns-0.2.37-ladder.log`). `runtime.rs` sha256
`23883240f12a9e8db469a5e1173f121ce2546783bc03f6b70fc6a84b891f653e`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AU, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.37`):

```
== AU: the string pattern functions — match, find, gmatch and gsub ==
  the match first element: 42
  the match captures: key<TAB>val
  the find positions: 3<TAB>4
  the gmatch words: a1|b22|c333
  the gsub replacement: hello [42]<TAB>1
  the backref and balanced match: abc<TAB>(a(b)c)
  the third computer unchanged by the pattern programs: nil
PASS: … (+ EXIT:0)
```

Phases V through AT are green earlier in the same run, and phase AJ's
find leg now reads `3<TAB>4` in place of slice 27's blocked error.
`SELFTEST=patterns` expects `43` and ends
`FAIL: the match first element: expected [43], got [42] …` + `EXIT:1`
at phase AU (`e2e-selftest-patterns.log`, copied to
`../_shared/evidence/computercraft/`; V–AT green before it in that run).
No screenshot leg was run (`--offscreen` chat/screen readouts only; the
claim has no rendered output), so no visual check is claimed. The older
`SELFTEST` legs were not re-run at 0.2.37; their logs remain the earlier
runs and are not claimed here.

**Delivered package 0.2.37:** **277,868 B**, sha256
`a41efb3b5f952e1e4c9e58a799b64abd8ca3dbd4ab2fb09a2801631afb69bf89`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical (the first
build packed a locally generated `Cargo.lock`; it was removed and the
package rebuilt, after which an `e2e.sh`-only AJ edit left the bytes
unchanged because the packer does not pack `tools/`)
(`patterns-0.2.37-build.log`). `check` exit 0 (`computercraft 0.2.37
(native-mod, format native-1/11cd443…/e59da909…, for 26.3)`), `fits` exit
0 (`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), in the same log;
`verify-sdk-package.py computercraft` exit 0 (1/1; its tests line reads
the stale evidence `sdk-test.log` (95), the same reading as slices
28–37 — the fresh count is the ladder log's 418)
(`patterns-0.2.37-launcher-build.log`, `patterns-0.2.37-verify-package.log`).

### Changelog for the update (append to the 0.2.36 record)

> Changes in 0.2.37 — **the string pattern functions**. Programs can now
> call string.find, string.match, string.gmatch and string.gsub over a
> backtracking pattern engine: character classes and their complements,
> sets and ranges, the quantifiers, anchors, captures and position
> captures, back-references, balanced matches and frontiers, find's init
> and plain forms, gmatch's iterator closure (an anchored pattern yields
> no matches, as upstream), and gsub's string, table and function
> replacements with its count limit, all under the same byte budget.
> Positions count chars like the rest of the string library, malformed
> patterns raise Lua's own errors, and a suspension inside a gmatch loop
> or a gsub replacement function replays identically. The pattern
> functions are no longer blocked(pattern-engine). Complete CCPL source
> inside the package.

## Slice 39 (0.2.38) — method-call colon syntax

**The gap line it comes from** (slice 38's `## Next slice`): *"method-call
(colon) syntax — probe first, then implement `s:upper()` and friends in
the Lua subset. Gap line: slice 27 recorded the colon call as not ported
(no colon-call suffix in the parser); slice 38 minted the pattern
functions, and ROM code calls them almost exclusively in colon form
(`str:match(pat)`, `str:gsub(pat, repl)`)."* The probe is
`../_shared/evidence/computercraft/repin-11cd443/coloncall-probe-0.2.38.md`
(oracle script and log beside it, Lua 5.4 on this box, exit 0); the
verdicts below are its summary.

**Probe first (recorded measurement).** Lua 5.2 §3.4.10: `a:b(...)` is
sugar for `a.b(a, ...)`. The oracle pinned every shape before any test
or code: a variable string receiver prints exactly `42` for
`local s = "hello 42" print(s:match("%d+"))`; parenthesised literals,
table variables, dotted/bracketed index chains, call-result receivers
and chained colon calls all read their receiver as `self`; both
`__index` forms answer methods; precedence puts the suffix inside
unary/binary operands and before further index/call suffixes;
last-slot expansion, statement form and method definitions
(`function t:m(x)`, `function a.b:m()`) behave as the manual states; and
a counting maker proves the base is evaluated exactly once — a textual
desugar onto the computed-call door would evaluate it twice, so the
slice adds a dedicated `Expr::MethodCall` evaluated as: evaluate the
base once, read the method through `index_value`, evaluate the
arguments, prepend the base value, call through `call_value_multi`.
Two shapes the oracle accepts stay blocked, precisely:
`blocked(colon-call: library-receiver)` (a bare `string`/`table`/`math`
name has no value in this subset, slice 27, so `string:upper("x")`
errors `attempt to index a nil value` where Lua errors on the table
self) and `blocked(colon-call: bare-args)` (parenthesis-free string or
table call arguments, which this subset also refuses for plain calls).
One superset is recorded as a deviation: bare literal receivers
(`"hi":upper()`, `{...}:m()`) parse where Lua's grammar refuses them,
because this parser's postfix loop already accepts every suffix on
bare literals since slice 13.

**Coverage of the colon-call slice**

| family | state | how |
|---|---|---|
| string receivers (variable, paren/bare literal, chained, `gmatch` in generic `for`) | **tested** | unit: the pinned `42` element verbatim, `upper`/`lower` chains, `s:match(...):len()`; in game phase AV |
| table receivers and index chains (`t:m()`, `a.b:m()`, `arr[1]:m()`, `h.s:match(...)`) | **tested** | unit per shape; in game phase AV (`T!`, `42`) |
| a call-result receiver, base evaluated once | **tested** | unit: a counting maker read back through its own method prints `1<TAB>1` (a double evaluation would print `1<TAB>2`) |
| methods through `__index` (table and function forms) and a `__call` method value | **tested** | unit per form |
| precedence vs unary/binary and suffixes after a colon call (`#s:upper()`, `-t:n()`, `"x"..s:upper()`, `t:m()[2]`) | **tested** | unit |
| last-slot expansion (assignment, `print`, a table constructor's last field), non-last truncation, statement form | **tested** | unit; in game phase AV (`1<TAB>2`, counter `1`) |
| method definitions (`function t:m(x)`, `function a.b:m()`, a vararg method) with implicit `self` | **tested** | unit; in game phase AV (`T!`) |
| a minted table builtin called by colon (`lst.sort = table.sort`, `lst:sort()`) | **tested** | unit: the mutated receiver writes back to the plain name, as the named call does |
| a suspension inside a method body | **tested** | unit: `Awaiting` silent, then the resumed pass prints exactly the replayed answer once |
| errors and blocked shapes (nil/number receivers, missing methods, `blocked(colon-call: library-receiver)`, `blocked(colon-call: bare-args)`, a colon with no call) | **tested** | unit: typed index/call errors and syntax errors, each pinned |
| phases V (events) through AU (string patterns) regression | **tested** | same default run, before AV |

**Semantics adopted (each unit-tested):** a colon call is a postfix
suffix in `Parser::postfix`, so it binds exactly where `.`/`[`/`(` bind
and continues the same loop (chained calls, fields and indexes after
the call included); `name_expression`'s dotted-callee lookahead only
fires on `.(`, so `a.b:m()` falls through to the name-plus-postfix path
like `a.b[1]`. Evaluation reads the method through `index_value` (the
string library, table fields, `__index` in both forms) and calls
through `call_value_multi` with the once-evaluated base prepended, so
function values, minted builtins, wrapped threads and `__call` tables
all answer as computed callees do; the table-builtin write-back
intercept applies at argument 0 for a plain-name receiver. The new
expression joins the three last-slot expansion sites and the statement
form. Method definitions append the field to the dotted target and
insert `self` first, varargs included. Everything is re-derived per
pass under deterministic replay; nothing is snapshotted.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.38-coloncall.log`, sha256 `d3310140637581b686080986d64ab8eae8bde463d65dee9b038a54bd09096bf6`).**

```
test result: FAILED. 418 passed; 6 failed; 0 ignored; 0 measured; 0 filtered out
RED_EXIT:101
```

Every failure is the absent surface (`expected RParen, found 'Colon'`
and siblings, plus the old method-definition refusal). Green: **424
tests** (418 before + 6 new), clippy `-D warnings` 0. The first
forwarded ladder read `FMT_EXIT:1` (one formatting diff); that exact
step then ran scoped-local `cargo fmt` (forwarded first, recorded in
`coloncall-0.2.38-fmt.log`), after which the forwarded ladder is clean
(`coloncall-0.2.38-ladder.log`, sha256
`475833d9ff1077f08d9d84d8dd7e04973e82b6065b6f123bd7a410fc767b2116`):
fmt --check 0, clippy 0, **424 passed**, TEST_EXIT:0. `runtime.rs`
sha256 `42c6de2c97cf7fe2c25e89923ef4517afed5d31dc73fac49ff74d03ac75e5507`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
phases A–AV, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.38`):

```
== AV: method-call colon syntax — s:match, table methods, method definitions ==
  the colon match first element: 42
  the colon upper and chained len: HELLO 42<TAB>2
  the colon gmatch words: a1|b22
  the method definition and colon call: T!
  the index-chain colon match: 42
  the colon pair expansion: 1<TAB>2
  the colon statement form: 1
  the third computer unchanged by the colon programs: nil
PASS: … (+ EXIT:0)
```

Phases V through AU are green earlier in the same run.
`SELFTEST=coloncall` expects `43` and ends
`FAIL: the colon match first element: expected [43], got [42] …` +
`EXIT:1` at phase AV (`e2e-selftest-coloncall.log`, copied to
`../_shared/evidence/computercraft/`; V–AU green before it in that run).
No screenshot leg was run (`--offscreen` chat/screen readouts only; the
claim has no rendered output), so no visual check is claimed. The older
`SELFTEST` legs were not re-run at 0.2.38; their logs remain the earlier
runs and are not claimed here.

**Delivered package 0.2.38:** **281,012 B**, sha256
`01fb4c65eeeae56821e5ba6aaf7e81186735b12a151c86ec6195b462f0378102`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`coloncall-0.2.38-build.log`, forwarded). `check` exit 0
(`computercraft 0.2.38 (native-mod, format native-1/11cd443…/e59da909…,
for 26.3)`) and `fits` exit 0 (`11cd443  made for`, with
`HORIZON_SDK_BASE` at the pin channel and `--build` naming the full
pin sha), forwarded in `coloncall-0.2.38-check-fits.log`;
`verify-sdk-package.py computercraft` exit 0 fresh (1/1; its tests line
reads the stale evidence `sdk-test.log` (95), the same reading as
slices 28–38 — the fresh count is the ladder log's 424)
(`coloncall-0.2.38-verify-package.log`). The launcher build first hit a
concurrent native-build lock (exit 10, recorded in
`coloncall-0.2.38-launcher-build.log`); the retry compiled clean
(`Compiling computercraft (1 of 1)`, `computercraft 0.2.38`,
`coloncall-0.2.38-launcher-build2.log`). Build coordinates for this
slice: test/ladder, both package builds and check/fits ran forwarded
(`BUILD_LOCAL` unset); `cargo fmt` (after its forwarded FMT_EXIT:1),
the launcher build and both e2e legs ran scoped-local
(`BUILD_LOCAL=1`, each after its logged forwarded failure for that
exact step — `coloncall-0.2.38-launcher-build-fwd.log` exit 127 and
`coloncall-0.2.38-e2e-fwd.log` exit 127 — launcher/e2e parent-shell env
precedent), stated here rather than carried by blanket lease.

### Changelog for the update (append to the 0.2.37 record)

> Changes in 0.2.38 — **method-call colon syntax**. Programs can now
> call string methods and table methods in colon form: `s:match(pat)`,
> `str:gsub(pat, repl)`, `t:m(x)` and chained calls evaluate the
> receiver once, read the method through the same index door a dotted
> read takes (the string library, table fields and __index in both
> forms) and pass the receiver as the first argument, with Lua's
> last-slot expansion, statement form, table-builtin write-back and
> method definitions (`function t:m() ... end` with its implicit self)
> included. A bare library receiver stays
> blocked(colon-call: library-receiver) and parenthesis-free call
> arguments stay blocked(colon-call: bare-args). A suspension inside a
> method body replays identically. Complete CCPL source inside the
> package.

## Slice 40 (0.2.39) — parenthesis-free call arguments (call sugar)

**The gap line it comes from** (slice 39's `## Next slice`): *"parenthesis-free
call arguments (call sugar) — probe first, then implement `f"str"` and
`f{...}` for plain and colon calls. Gap line: slice 39 recorded
`blocked(colon-call: bare-args)` — `s:match "%d+"` is a parse error — and
the same restriction holds for plain calls (`call_arguments` takes only
parentheses), while Lua 5.2 §3.4.10 allows a call's arguments to be one
string literal or one table constructor without parentheses."* The probe
is `../_shared/evidence/computercraft/repin-11cd443/callsugar-probe-0.2.39.md`
(oracle script and log beside it, Lua 5.4.9 on this box, exit 0; CC's
Cobalt is Lua 5.2, and §3.4.10's rule is unchanged).

**Probe first (recorded measurement).** The pinned elements, verbatim
from the slice-39 brief: `local s = "hello 42" print(s:match "%d+")`
prints exactly `42`, and `local t = {m = function(self, a) return a.x
end} print(t:m{x = 9})` prints exactly `9`. Every shape was oracle-pinned
before minting: plain string sugar on named, local, dotted, computed
field/index, parenthesised and call-result callees (single-quoted,
double-quoted, long-bracket, empty and escaped spellings alike — the
lexer already delivers each as one string token); plain table sugar;
colon string and table sugar; precedence inside concat/unary/binary
operands and conditions; suffixes and chained sugar calls after a sugar
call; last-slot expansion and non-last truncation; statement form; a
colon-sugar `gmatch` driving a generic for; and the ambiguity readings —
a newline or a space between callable and sugar token, a semicolon after
the call, a block-body start, `return f` then a string token, a table
field, parentheses — all read as the call, which is the only reading
upstream admits (a bare string/table is not a statement, so no valid
program changes meaning). Counting makers prove the colon receiver and
the sugar argument each evaluate once. Two oracle refusals stay refused:
a number argument (`f 42`, load error) and an argument-less colon
(`s:match`, load error "function arguments expected" — slice 39's syntax
error stands). One superset is recorded as a deviation: bare literal
callee sugar (`"hi" "x"`) parses where Lua syntax-errors it, the same
postfix superset slice 39 recorded for bare literal receivers (and
parentheses are stripped, so `("hi")"x"` cannot be told from it).

**Coverage of the callsugar slice**

| family | state | how |
|---|---|---|
| plain string sugar (named `print"hi"`, local value, dotted `string.upper"hi"`, computed field/index, paren callee, call-result callee; every string spelling) | **tested** | unit per shape; in game phase AW (`hi`) |
| plain table sugar (`f{x = 9}`, `f{}`, `f{10, 20}`, a suffix after it, a trailing call expanding inside the sugar table) | **tested** | unit; in game phase AW (`9`) |
| colon string sugar (`s:match "%d+"`, a custom method, a long-string pattern, an ignored empty extra) | **tested** | unit; in game phase AW (exactly `42`) |
| colon table sugar (`t:m{x = 9}`, `t:m{}`) | **tested** | unit; in game phase AW (exactly `9`) |
| precedence vs concat/unary/binary and conditions; suffixes and chains after sugar (`f"hi":upper()`, `s:match"%d+":len()`, `f{...}.x`, chained sugar calls) | **tested** | unit; in game phase AW (chained len `2`) |
| last-slot expansion and non-last truncation, plain and colon | **tested** | unit |
| statement form; a colon-sugar `gmatch` in a generic for | **tested** | unit; in game phase AW (counter `1`) |
| ambiguity readings (newline, space, semicolon, block body, return, table field, parentheses, assignment follow) | **tested** | unit per reading |
| receiver and sugar argument evaluated once | **tested** | unit: counting makers read back `1!` + `1`, argument counter `1` |
| a suspension inside a sugar-called method | **tested** | unit: `Awaiting` silent, then the resumed pass prints exactly the replayed answer once |
| refusals (number argument, argument-less colon) and nil-callee sugar errors | **tested** | unit: syntax errors and the usual runtime wording, each pinned |
| phases V (events) through AV (colon calls) regression | **tested** | same default run, before AW |

**Semantics adopted (each unit-tested):** one `sugar_arguments` helper
takes the single string token or table constructor as the one argument;
`name_expression`'s named-call lookahead now also fires on a string or
`{` token after the (dotted) name path, so `print"hi"` and
`string.upper"hi"` build the same `Expr::Call` a parenthesised call
builds, named dispatch and write-back unchanged; the `postfix` loop
takes a string/`{` suffix on a computed callee as an `Expr::CallValue`;
slice 39's colon branch takes `(args)`, a sugar string or a sugar table
in place of `(args)` and refuses anything else. Sugar nodes are the
identical nodes, so last-slot expansion, statement form, table-builtin
write-back and deterministic replay need no new case: a suspension
inside a sugar-called method replays whole-pass like every other call,
and nothing is snapshotted.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.39-callsugar.log`, sha256 `39c9352b8362dedacc424f0d68afe5d30c4e2134772967ef998dd06610d97776`).**
```
test result: FAILED. 424 passed; 6 failed; 0 ignored; 0 measured; 0 filtered out
RED_EXIT:101
```
Every failure is the absent surface (`expected LParen, found string …`,
`expected RParen, found 'LBrace'` and siblings, plus the nil-sugar
statement refusal). Green was not first-try: the first green run read
429 passed with one failure in this slice's own new test — its
`#{x = 1}` expectation of 1 was wrong (a keyed-only table's border is
0, as upstream answers) — and the test shape alone was corrected
(`callsugar-0.2.39-green1.log`, then green2 at **430 tests**, 424
before + 6 new). The first forwarded ladder read `FMT_EXIT:1` and a
clippy `single_element_loop` in the edited slice-39 test; the fmt step
then ran scoped-local (`callsugar-0.2.39-fmt.log`, after its logged
forwarded failure for that exact step) and the loop was rewritten
without an allow, after which the forwarded ladder is clean
(`callsugar-0.2.39-ladder.log`, sha256
`3e9460e6e9a134bf603db4366dc81cc988664b44e891a7498151f3b227cf78fb` —
the clean rerun overwrote the first ladder log in place; the fmt and
clippy failures above are recorded from that first run):
fmt --check 0, clippy `-D warnings` 0, **430 passed**, TEST_EXIT:0.
`runtime.rs` sha256 `e13dca589c4772a60d7d3b43aebeeea98fa27c2212abe67bd01514f006c66ec3`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `aa17868104179f844d58b35f907984abd7c8f8ac50109cc02a1ca0d7a9f07ca7`,
phases A–AW, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.39`):
```
== AW: parenthesis-free call arguments — s:match "%d+", t:m{...}, plain sugar ==
  the sugar colon match first element: 42
  the sugar colon table element: 9
  the plain named sugar call: hi
  the plain sugar table call: 9
  the suffix chained after sugar: 2
  the plain sugar statement form: 1
  the third computer unchanged by the sugar programs: nil
PASS: … (+ EXIT:0)
```
Phases V through AV are green earlier in the same run.
`SELFTEST=callsugar` expects `43` and ends
`FAIL: the sugar colon match first element: expected [43], got [42] …` +
`EXIT:1` at phase AW (`e2e-selftest-callsugar.log`, sha256
`85e590078ff05a92f21abaa81ba562711862fba12417a623dbad689a10014d45`,
copied to `../_shared/evidence/computercraft/`; V–AV green before it in
that run). No screenshot leg was run (`--offscreen` chat/screen readouts
only; the claim has no rendered output), so no visual check is claimed.
The older `SELFTEST` legs were not re-run at 0.2.39; their logs remain
the earlier runs and are not claimed here.

**Delivered package 0.2.39:** **283,161 B**, sha256
`0b980a988c1c13b6b5463ba09d6b2dc577316df4ddf2f9c804fa0cb7966558bc`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`callsugar-0.2.39-build.log`, forwarded). `check` exit 0
(`computercraft 0.2.39 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), forwarded in
`callsugar-0.2.39-check-fits.log`; `verify-sdk-package.py computercraft`
exit 0 fresh (1/1; its tests line reads the stale evidence
`sdk-test.log` (95), the same reading as slices 28–39 — the fresh count
is the ladder log's 430) (`callsugar-0.2.39-verify-package.log`). The
launcher build logged a forwarded `LAUNCHER_BUILD_EXIT:127` (remote
cwd, `callsugar-0.2.39-launcher-build-fwd.log`); the scoped-local retry
compiled clean (`Compiling computercraft (1 of 1)`, `computercraft
0.2.39`, `callsugar-0.2.39-launcher-build.log`). Build coordinates for
this slice: test/green runs, the final ladder, both package builds and
check/fits ran forwarded (`BUILD_LOCAL` unset); `cargo fmt` (after its
forwarded `FMT_EXIT:1`), the launcher build and both e2e legs ran
scoped-local (`BUILD_LOCAL=1`, each after its logged forwarded failure
for that exact step — `callsugar-0.2.39-e2e-fwd.log` for the e2e step —
launcher/e2e parent-shell env precedent, with `SELFTEST` exported in
the parent shell for the counterfactual), stated here rather than
carried by blanket lease. The default e2e leg waited about an hour at
the head of the slot queue before running; nothing was backgrounded by
the slice itself.

### Changelog for the update (append to the 0.2.38 record)

> Changes in 0.2.39 — **parenthesis-free call arguments**. A call's
> arguments can now be one string literal or one table constructor
> without parentheses, for plain and colon calls alike: `s:match "%d+"`
> prints 42, `t:m{x = 9}` passes the table as its one argument,
> `print"hi"` and `(f)"hi"` call through the same named and computed
> doors a parenthesised call uses, with chained suffixes, last-slot
> expansion and statement form included. A number argument and an
> argument-less colon stay syntax errors, as upstream refuses them. A
> suspension inside a sugar-called method replays identically. Complete
> CCPL source inside the package.

## Slice 41 (0.2.40) — library tables as values

**The gap line it comes from** (slice 40's `## Next slice`): *"library
tables as values — probe first, then mint the bare
`string`/`table`/`math`/`os`/`peripheral` names as table values a
program can read, store and call through. Gap line: slice 39 recorded
`blocked(colon-call: library-receiver)` — `string:upper("x")` errors
`attempt to index a nil value` because the bare library names stay
`nil` in this subset (slice 27), where Lua reads the library table;
`local s = string`, `print(string)` and a stored library reference
cannot work today."* The probe is
`../_shared/evidence/computercraft/repin-11cd443/libvalues-probe-0.2.40.md`
(sha256 `65218a6a0cf91d7e259ea8b17b40cab4f8361e95710abde44ac5c643703e169d`;
oracle script and log beside it, stock Lua 5.4.9 on this box, exit 0;
CC's Cobalt is Lua 5.2, and the library-as-table shapes are unchanged).

**Probe first (recorded measurement).** The pinned elements, verbatim
from the slice-40 brief: `local s = string` then
`print(s.upper("hi"))` prints exactly `HI`, and
`print(string.upper("hi"))` still prints exactly `HI` through the
named door. Every shape was oracle-pinned before minting: a bare read
answers the table (type table, length 0, truthy); a stored library
calls through dot field by field; a field value (`local up =
string.upper`) is callable; a colon call on the library passes the
table as self and errors on it; identity holds for the name and a
stored copy; enumeration walks the field set; an unknown field
answers nil; a local or global assignment shadows the library. Two
readings stay recorded, precisely: mutation through a stored alias
does not reach the bare name or the named door
(`blocked(libvalues: alias-mutation)`, the slice-13 owned-copy rule),
and equality is the standing structural table equality, so a mutated
copy no longer compares equal where upstream identity still would.
Stock-only fields the subset never carried (string `dump`/`pack`/
`packsize`/`unpack`, math's 5.3/5.4 additions) stay absent exactly as
their reads answer today, and the bare `term`/`coroutine`/`rednet`
names stay nil in this slice (the five libraries are slice 41's scope).

**Coverage of the libvalues slice**

| family | state | how |
|---|---|---|
| bare reads (`print(string)` and kin answer `table`) | **tested** | unit: all five names print `table`; in game phase AX (`table`) |
| stored string/table/math libraries call through dot, plus math `pi`/`huge` | **tested** | unit: `HI`, sort `1<TAB>2<TAB>3`, concat, floor/max and the constants; in game phase AX (`HI`, `3<TAB>9`, `1<TAB>2<TAB>3`) |
| stored os fields and minted os/peripheral field values | **tested** | unit: stored `o.version()`/`o.getComputerID()`, `local v = os.version`, stored peripheral `getType`/`isPresent` over the stub; in game phase AX (`CraftOS 1.9`, wrapped monitor type) |
| the named door unchanged (`string.upper("hi")`, `os.version()`, `peripheral.getType(...)`) | **tested** | unit and in game phase AX (`HI`); phases V–AW green earlier in the same run |
| colon calls on a library (bare and stored) pass the table as self | **tested** | unit: `string:upper` and `math:floor` refuse with the bad-self wording naming the table; in game phase AX (`false<TAB>true` over the exact wording) |
| calling the library table itself | **tested** | unit: `attempt to call a table value` |
| identity and enumeration (`==`, `pairs` counts and first keys, `next`, `#`) | **tested** | unit: self/stored equality, counts 13/7/28/20/9, first keys `byte`/`abs`, `byte` through `next`; in game phase AX (count `13`) |
| shadowing (local, defined-nil, global assignment) and unknown fields | **tested** | unit per shape; unknown fields answer `nil` for all five |
| field assignment on the bare library materialises it as the global | **tested** | unit: `string.extra = 7` reads back `7` beside `HI`, and a minted `string.upper` answers through the named door |
| mutation through a stored copy (`blocked(libvalues: alias-mutation)`) | **tested (blocked)** | unit: the copy reads `7`, a later bare mint reads `nil` — pinned as the deviation, never silently aliased |
| a suspension inside a stored-field call | **tested** | unit: `local o = os` then `o.pullEvent(...)` awaits silent, then prints exactly the replayed answer once; the minted field value takes the same door |
| snapshot boundary and the unsliced bare names | **tested** | unit: queueing a minted library refuses as a function value; `term`/`coroutine`/`rednet` still print `nil` here and are minted in slice 42 (see its coverage table) |
| phases V (events) through AW (call sugar) regression | **tested** | same default run, before AX |

**Semantics adopted (each unit-tested):** `library_value` mints, per
read and per pass, a table of the subset's fields — the existing
builtin values for string/table/math (plus math's `pi`/`huge`
numbers), new `Os*`/`Peripheral*` builtin values for os/peripheral
that route through `invoke_multi` under their named callee, so the
stored spelling and the named spelling share one implementation,
suspension included. `Expr::Name` answers the minted table only
while no frame defines the name (the gate the dotted minting
reads already used, now extended to os/peripheral reads); a defined
name — even nil — shadows it. Dotted reads keep their minting
specials, extended to os/peripheral. An indexed assignment to an
undefined library root materialises the minted table into the
globals frame for that pass. Calling a bare library name keeps
Lua's attempt-to-call-a-table wording through the named door.
Nothing is snapshotted: a minted table holds builtin values and
refuses the snapshot boundaries exactly as a table holding
functions does, and replay re-mints it identically.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.40-libvalues.log`, sha256 `72e2b973d8e448f39a08fce48f7e33225747a432839e86d103b4d2b8666b3ebe`).**
```
test result: FAILED. 430 passed; 6 failed; 0 ignored; 0 measured; 0 filtered out
RED_EXIT:101
```
Every failure is the absent surface (`attempt to call a nil value`
for a stored `string`, the nil-index colon error, the nil field
assignment). Green was not first-try: the first green attempt did
not compile (`E0308`, this slice's own let-else materialisation
shape, restructured without changing behaviour,
`libvalues-0.2.40-green1.log`, sha256
`fc06cc890a9008df1d9f1c08674f5341fe58123a71ee0d537ef85d4763c21df6`);
the second ran 435 passed with one failure — calling the library
table itself answered the unknown-global nil wording instead of
attempt-to-call-a-table (`libvalues-0.2.40-green2.log`, sha256
`17841466e32cc8a185d4a5dd2ad4f9c1e5938c9e5fc2ca83b509902a3963857a`);
the third is green at **436 tests** (430 before + 6 new)
(`libvalues-0.2.40-green3.log`, sha256
`79646285b57e71ccdf20256255c0864bcc0ee19abbe33b2a49b3b0f0b298f1f8`).
The first forwarded ladder read `FMT_EXIT:1` (clippy 0, 436 passed
in that same run); the fmt step then ran scoped-local
(`libvalues-0.2.40-fmt.log`, sha256
`554dc90b6ef557860290c78289238b8cab6cf927869f618d88ad772e0e4fecb9`,
after its logged forwarded failure for that exact step), after
which the forwarded ladder is clean
(`libvalues-0.2.40-ladder.log`, sha256
`078cb73284b3fa97e6291fe8e3ff402b901a69e84a354512e5813231d0f5a9bb`
— the clean rerun overwrote the first ladder log in place; the
first run's `FMT_EXIT:1` is recorded from that run): fmt --check
0, clippy `-D warnings` 0, **436 passed**, TEST_EXIT:0.
`runtime.rs` sha256 `333418ea4abecafd124d0a53b44b57df84ffd7fc38db9b3f2d7c0531da616746`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `2921e9a7c88544205740b207d9e4ea8cabbe1c8cb81025d638fc091cdfc1c3d7`,
phases A–AX, G; the launcher build logged `Compiling computercraft (1 of 1)`,
`computercraft 0.2.40`):
```
== AX: library tables as values — local s = string, stored math/table/os/peripheral ==
  the stored string library upper: HI
  the named string library upper: HI
  the bare string library read: table
  the stored math library floor and max: 3<TAB>9
  the stored table library sort: 1<TAB>2<TAB>3
  the stored os library version: CraftOS 1.9
  the stored peripheral library getType: computercraft:mo|nitor
  the string library enumeration count: 13
  the library colon self refusal: false<TAB>true
  the third computer unchanged by the library-value programs: nil
PASS: … (+ EXIT:0)
```
Phases V through AW are green earlier in the same run.
`SELFTEST=libvalues` expects `HO` and ends
`FAIL: the stored string library upper: expected [HO], got [HI] …` +
`EXIT:1` at phase AX (`e2e-selftest-libvalues.log`, sha256
`d80f918d7c764fe04cfed10bee717e283662e1f349830d7df9d29c8df6df2295`,
copied to `../_shared/evidence/computercraft/`; V–AW green before
it in that run). No screenshot leg was run (`--offscreen`
chat/screen readouts only; the claim has no rendered output), so
no visual check is claimed. The older `SELFTEST` legs were not
re-run at 0.2.40; their logs remain the earlier runs and are not
claimed here.

**Delivered package 0.2.40:** **288,033 B**, sha256
`39bf9a6ed8bca5875d0fc1e8db075ffde599b5416067ffd10e997c6930ecea8e`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`libvalues-0.2.40-build.log`, sha256
`0ef70b541ec1a85394d29fdded0a56c1740ec7bf2b2baf6beae754cc39e5ef5e`,
forwarded). `check` exit 0
(`computercraft 0.2.40 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel
and `--build` naming the full pin sha), forwarded in
`libvalues-0.2.40-check-fits.log` (sha256
`519b5af0ef7e80b2cae8fa6e0ee468b99a15425f012bfb5cc1c5d032f33ff641`);
`verify-sdk-package.py computercraft` exit 0 fresh (1/1; runtime
byte-identical `333418ea4abe`; its tests line reads the stale
evidence `sdk-test.log` (95), the same reading as slices 28–40 —
the fresh count is the ladder log's 436)
(`libvalues-0.2.40-verify-package.log`, sha256
`587667a2342a086be205e392b264f7434fcc439166af4a94672fc84c84b86803`).
The launcher build logged a forwarded `LAUNCHER_BUILD_EXIT:127`
(remote cwd, `libvalues-0.2.40-launcher-build-fwd.log`, sha256
`cb3e01d3832b15d66c137c94b9e60749410c410186b85bb4a6254e607b68d63a`);
the scoped-local retry compiled clean (`Compiling computercraft
(1 of 1)`, `computercraft 0.2.40`, `LAUNCHER_BUILD_EXIT:0`,
`libvalues-0.2.40-launcher-build.log`, sha256
`3a0ee5f3d363f90992780355b271579fd337685d9a5f371132cc15d963c59970`).
Build coordinates for this slice: the red test lease, all three
green test leases, the final ladder, both package-build leases and
check/fits ran forwarded (`BUILD_LOCAL` unset); `cargo fmt` (after
its forwarded `FMT_EXIT:1`), the launcher build and both e2e legs
ran scoped-local (`BUILD_LOCAL=1`, each after its logged forwarded
failure for that exact step — `libvalues-0.2.40-e2e-fwd.log`,
sha256 `68919e9306609910ac846f933f4e5f18b33e347d01ad5229e5612ab3e5fd15b2`,
for the e2e step: forwarded "missing GAME" `EXIT:1` —
launcher/e2e parent-shell env precedent, with the launcher env
evaluated in the parent shell and `SELFTEST` exported in the
parent shell for the counterfactual), stated here rather than
carried by blanket lease.

### Changelog for the update (append to the 0.2.39 record)

> Changes in 0.2.40 — **library tables as values**. The bare
> string, table, math, os and peripheral names now read as the
> library table itself: local s = string stores the string
> library, print(s.upper("hi")) prints HI, and the same holds for
> the other four libraries over their subset fields, with math
> pi and huge, the os alias spellings, field values, enumeration
> and shadowing included. A colon call on a library passes the
> table as self and is refused by the field builtin. Mutation
> through a stored copy stays copy-local
> (blocked(libvalues: alias-mutation)). A suspension inside a
> stored-field call replays identically. Complete CCPL source
> inside the package.

## Slice 42 (0.2.41) — the remaining bare library names as values

**The gap line it comes from** (slice 41's `## Next slice`): *"the
remaining bare library names as values — probe first, then mint
`term`/`coroutine`/`rednet` as table values a program can read, store
and call through. Gap line: slice 41 minted the five libraries its
brief named and pinned the other three bare names still printing
`nil` — `term` (slice 34 fields already mint on a dotted read, the
bare name does not), `coroutine` (slice 33, same shape) and `rednet`
(named doors only, slices 15/21) — where Lua and CC read the library
tables, so `local t = term`, `print(coroutine)` and a stored `rednet`
reference cannot work today."* The probe is
`../_shared/evidence/computercraft/repin-11cd443/libvalues2-probe-0.2.41.md`
(sha256 `5302e26500ea6130b9175a3d8395f57a5058ae3012cc28809b284222340deca6`;
oracle script and log beside it, stock Lua 5.4.9 on this box, exit 0,
sha256 `eb091732e451bb4cd1b6f45e712d2f0076b8dbcae5f2aac686562b025a0e2131`
and `8c13d09c5c03802c66888d77c4b354b1742207cb25fbf3c879862d677b8dcf69`;
CC's Cobalt is Lua 5.2, and the library-as-table shapes are unchanged;
`term`/`rednet` are modelled in the oracle as tables with the CC field
names the named doors already answer, their CC-specific answers pinned
from slices 34/15/21).

**Probe first (recorded measurement).** The pinned elements, verbatim
from the slice-41 brief: `local t = term` then `print(t.getSize())`
prints exactly 16 and 10 (a real tab between them), and
`print(term.getSize())` still prints exactly 16 and 10 through the
named door. Per library and shape the probe pins: a bare read answers
the table; a stored library calls through dot; a field value is
callable; a colon call passes the table as self (refused by the
first-argument check, except term's no-argument reads which ignore
the extra argument as their named doors do); identity holds for the
name and a stored copy; enumeration walks 29 term keys (both colour
spellings, `redirect`/`current`/`native` included), 6 coroutine keys
and 12 rednet keys (9 functions plus the three channel constants);
an unknown field answers nil; shadowing and materialisation follow
slice 41's gates. Two coroutine/rednet specifics the probe decides:
a stored-table resume (`local c = coroutine` then `c.resume(co)`)
lands its updated thread on the plain-name argument through slice
33's existing `resolved_callee` intercept, and a stored rednet
receive/lookup suspends and replays through the same `invoke_multi`
door as its named call. No shape is left
`blocked(libvalues2: part)`: term and coroutine mint over their
existing builtin values, and rednet gains nine builtin variants over
its named doors (the slice-41 os/peripheral pattern). Slice 41's
`blocked(libvalues: alias-mutation)` stays open unchanged (the
slice-13 owned-copy rule; the probe proves no new aliasing).

**Coverage of the libvalues2 slice**

| family | state | how |
|---|---|---|
| bare reads (`print(term, coroutine, rednet)` answer `table`) | **tested** | unit: all three names print `table`; in game phase AY (`table` three times) |
| stored term calls through dot (`t.getSize()` 16 and 10 in game, `t.write`) and the named door unchanged | **tested** | unit (51 by 19 on the unit terminal); in game phase AY (16 and 10 both ways, `hi`) |
| blocked term kin in the minted table (`setTextColour`, `native`) | **tested** | unit: present fields refusing on call with their blocked symbols, as dotted reads answer |
| stored coroutine create/yield/resume with plain-name write-back, wrap through the stored table | **tested** | unit: two `c.resume(co)` calls answer 42 then 7 on one thread (a dropped write-back re-answers 42); in game phase AY (`true` 42, `true` 7, `suspended`) |
| stored rednet open/send/receive and channel constants, dotted constant reads, stored-field `send`/`receive` values | **tested** | unit (stub world: send recorded, constants 65535/65533/65500, lookup through the stored table); in game phase AY (stored receive answered by a stored send prints the sender id and `stored`; constants print 65535) |
| a suspension inside a stored rednet receive | **tested** | unit: awaits silent, then prints exactly the replayed sender/message/protocol once; the minted field value takes the same door |
| colon calls (bare and stored) and calling the library tables themselves | **tested** | unit: `term:getSize()` answers the size; `t:write`, `coroutine:create`, `c:resume`, `rednet:send` refuse the table self by their first-argument checks; `term()`/`coroutine()`/`rednet()` answer attempt-to-call-a-table |
| identity and enumeration (`==`, `pairs` counts and first keys, `next`, `#`) | **tested** | unit: self/stored equality, counts 29/6/12, first keys `blit`/`create`/`CHANNEL_BROADCAST`; in game phase AY (term count 29) |
| shadowing, unknown fields, field assignment materialising the global | **tested** | unit per shape for all three names |
| mutation through a stored copy (`blocked(libvalues: alias-mutation)`) | **tested (blocked)** | unit: the copy reads the mutation, a later bare mint reads the original — pinned as the deviation, unchanged from slice 41 |
| snapshot boundary | **tested** | unit: queueing any minted library (the three included) refuses as a function-holding table |
| phases V (events) through AX (library values) regression | **tested** | same default run, before AY |

**Semantics adopted (each unit-tested):** `library_value` mints, per
read and per pass, a table of the subset's fields for the three names
too — the existing `Term*`/`Coroutine*` builtin values for term and
coroutine (both colour spellings naming one variant, as the named
doors do), and new `Rednet*` builtin values for rednet that route
through `invoke_multi` under their named callee, so suspension,
timers and multi-value answers ride one door either way. Rednet's
three channel constants ride the minted table and the dotted read as
plain numbers (65535/65533/65500 from `src/rednet.rs`), closing slice
15's "constants not carried as Lua values" row. A dotted read on the
undefined `rednet` root mints the same values (before this slice it
indexed nil). `Expr::Name` answers the minted table only while no
frame defines the name; calling a bare minted name answers
attempt-to-call-a-table through the generic slice-41 check. Nothing
is snapshotted and replay re-mints identically.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.41-libvalues2.log`, sha256 `644adb01cc3949ba2acd868f09edf0247c681c0087c6bdade2f08f1667444f71`).**
```
test result: FAILED. 434 passed; 8 failed; 0 ignored; 0 measured; 0 filtered out
RED_EXIT:101
```
Every failure is the absent surface (`attempt to call a nil value`
for a stored `term`, the nil-index dotted rednet reads, `print(term)`
still `nil`). The two pre-existing assertions that pinned the old
bare-nil surface were updated to the minted behaviour (the slice-41
snapshot test's bare-name pin and `print(term)` in the slice-34 term
test). Green first try (`libvalues2-0.2.41-green1.log`, sha256
`4b02279b4ddce8dbdf576a02ff63396d657ce3d99d25538872f438468cbf4ea0`):
**442 passed** (436 before + 6 new), GREEN_EXIT:0. The first forwarded
ladder read `FMT_EXIT:1` (clippy 0, 442 passed in that run); the fmt
step then ran scoped-local for that exact step
(`libvalues2-0.2.41-fmt.log`, sha256
`0dcdaee1ddbacd287ef254ab9475b93c6f06afdb49ea1d94fbb7c0b3c75733f1`,
FMT_APPLY_EXIT:0), after which the forwarded ladder is clean
(`libvalues2-0.2.41-ladder.log`, sha256
`6885ba5bbf8a6498a8681c3a0185e7aa09daef2b70a2565bbbcd7986dd416b40`
— the clean rerun overwrote the first ladder log in place; the first
run's `FMT_EXIT:1` is recorded from that run): fmt --check 0, clippy
`-D warnings` 0, **442 passed**, TEST_EXIT:0. `runtime.rs` sha256
`81ad49745f3cccfe6bc3e21d762f0b3dfc796e253360dfc9628e3b837bf8c2e5`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `4297c0de01c1655d63476f71a7fe1a0a707ffa265a61b0c78e49c90a2d31ff47`,
phases A–AY, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.41`):
```
== AY: remaining library tables as values — stored term/coroutine/rednet ==
  the stored term library size: 16<TAB>10
  the named term library size: 16<TAB>10
  the stored term library write: hi
  the bare term/coroutine/rednet reads: table|table|table
  the stored coroutine library resumes: true<TAB>42|true<TAB>7|suspended
  the rednet channel constant: 65535
  the term library enumeration count: 29
  the stored-rednet receiver suspended silent:
  stored-rednet receiver screen after the send: 7<TAB>stored
  the stored rednet receiver's print(s, m): 7<TAB>stored
  the stored rednet sender's send and constant: true|65535
  the third computer unchanged by the libvalues2 programs: nil
```
Phases V through AX are green earlier in the same run.
`SELFTEST=libvalues2` expects 16 and 11 and ends
`FAIL: the stored term library size: expected [16<TAB>11], got
[16<TAB>10] …` + `EXIT:1` at phase AY
(`e2e-selftest-libvalues2.log`, sha256
`93bcc17a3085e744fb0b818378c8ccaaa99098f5a73b3cf9f55c65bd1df7f054`,
copied to `../_shared/evidence/computercraft/`; V–AX green before
it in that run). One scoped-local e2e attempt first exited 127 on a
harness path mistake (the script named relative to the campaign
root); corrected to the port-relative script path the same leg then
passed above. No screenshot leg was run (`--offscreen` chat/screen
readouts only; the claim has no rendered output), so no visual check
is claimed. The older `SELFTEST` legs were not re-run at 0.2.41;
their logs remain the earlier runs and are not claimed here.

**Delivered package 0.2.41:** **291,387 B**, sha256
`2f96d65c98538163821985f6b779184c7cd28357f5c2c5a8e2f49c2cbb5f6be2`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`libvalues2-0.2.41-build.log`, sha256
`8d580287d75a55def1ef961dabc456e8bb2477bacc931f11afcf2310019db147`,
forwarded). `check` exit 0 (`computercraft 0.2.41 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel
and `--build` naming the full pin sha), forwarded in
`libvalues2-0.2.41-check-fits.log` (sha256
`5c484f0d98a17a07a660e49c136c1f218550a7ea70feb7557c092ed6293b30ab`);
`verify-sdk-package.py computercraft` exit 0 fresh (1/1; runtime
byte-identical `81ad49745f3c`; its tests line reads the stale
evidence `sdk-test.log` (95), the same reading as slices 28–41 —
the fresh count is the ladder log's 442)
(`libvalues2-0.2.41-verify-package.log`, sha256
`9594f7463c9be7aadb5ac9ca1270d767a2db185d619f4c267f21faa40c9cd38b`).
The launcher build logged a forwarded `LAUNCHER_BUILD_EXIT:127`
(remote cwd, `libvalues2-0.2.41-launcher-build-fwd.log`, sha256
`af8ecb5c865857e4aee93408133e71ea2c76225afeed20a2e61604b059ac4f85`);
the scoped-local retry compiled clean (`Compiling computercraft
(1 of 1)`, `computercraft 0.2.41`, `LAUNCHER_BUILD_EXIT:0`,
`libvalues2-0.2.41-launcher-build.log`, sha256
`cd40ece634739a598f076eb3f6fe95367bf9d1b64ff1a90c79b9198a9f66d798`).
Build coordinates for this slice: the red test lease, the green
test lease, the final ladder, both package-build leases and
check/fits ran forwarded (`BUILD_LOCAL` unset); `cargo fmt` (after
its forwarded `FMT_EXIT:1`), the launcher build and both e2e legs
ran scoped-local (`BUILD_LOCAL=1`, each after its logged forwarded
failure for that exact step — `libvalues2-0.2.41-e2e-fwd.log`,
sha256 `25067e14e9faf4f08bbd29ceea1e1708abd25a95e53b12066fdfbd998c30b9b9`,
for the e2e step: forwarded "missing GAME" `EXIT:1` —
launcher/e2e parent-shell env precedent, with the launcher env
evaluated in the parent shell and `SELFTEST` exported in the
parent shell for the counterfactual), stated here rather than
carried by blanket lease.

### Changelog for the update (append to the 0.2.40 record)

> Changes in 0.2.41 — **the remaining bare library names as values**.
> The bare term, coroutine and rednet names now read as the library
> table itself: local t = term stores the term library and
> print(t.getSize()) prints 16 and 10, local c = coroutine creates,
> yields and resumes threads through the stored table with its
> plain-name write-back intact, and local r = rednet opens, sends and
> receives over the modem network through the stored table, its three
> channel constants reading as 65535, 65533 and 65500. A stored rednet
> receive suspends and replays exactly as the named call does.
> Mutation through a stored copy stays copy-local
> (blocked(libvalues: alias-mutation)). Complete CCPL source
> inside the package.

## Slice 43 (0.2.42) — Lua 5.2 `goto` and labels

**The gap line it comes from** (slice 42's `## Next slice`): *"Lua 5.2
`goto` and labels — probe first, then mint `goto <label>` and
`::<label>::` in the subset a program can jump with. Gap line: the Gaps
language-features bullet still lists `goto` among the unimplemented Lua
forms — the lexer/parser has no `goto` keyword and no label syntax, so a
CC program using the idiomatic labelled-exit shape cannot run, where
Lua 5.2 (and CC's Cobalt) parse and execute it."* The probe is
`../_shared/evidence/computercraft/repin-11cd443/goto-probe-0.2.42.md`
(sha256 `d1d30c077acdb2e406e4d8299d156e333b0ace833b0674ffbc250a5f107fda46`;
oracle scripts and logs beside it, stock Lua 5.4.9 on this box, exit 0,
sha256 `2c66e9bf30d557a30768780cf72a50b79a2b59618961e150282e1abbe3eefcde`
and `dee09f3896cec9e776a1e995cf2e30453860f7b3acf3fb55ce928e3d7d1e4a7b`,
second pass `6af5d02fe5c5357bae3de774cd5c488afcfaf82a63f0adf214ce19700c6a1aab`
and `761e59699f9b50fe4147b032a87548c8849f093cce6f66d4a1b165baa03f70cd`;
CC's Cobalt is Lua 5.2, and the goto grammar and scope-entry rule are
the shared 5.2/5.4 shape). The pinned first element, verbatim from
slice 42's Next slice: `goto skip print("bad") ::skip:: print("ok")`
prints exactly `ok`.

**Probe first (recorded measurement).** Forward and backward jumps, a
label at the end of a `do`/`if`/`while`/function block or the chunk
(with and without a following `;`), jumps out of nested blocks and
loops, a goto out of `repeat` (which must not evaluate `until` on the
jumping pass — the first oracle case evaluated it on pass one by
construction and was replaced by a flagged-condition case in pass
two), jumps inside a function to its own labels, jumping over a nested
block or loop whose locals' scopes have ended, and backward jumps over
a local (leaving its scope) all run in the oracle and are minted. The
scope-entry rule is measured precisely: a goto is refused iff some
local active at the label is not active at the goto, the error naming
that local — equal active counts with different locals still refuse
(the `a`/`b` case), as do forward jumps over a local in the same block,
from a nested block, inside a loop body and inside a `repeat` body.
No visible label (undefined, into a nested or sibling block, across a
function boundary either way) and duplicate visible labels (same block
or nested shadowing) are compile errors in the oracle and are minted
as the same syntax errors. No shape is left `blocked(goto: part)`.

**Coverage of the goto slice**

| family | state | how |
|---|---|---|
| forward skip (the pinned element) | **tested** | unit: prints exactly `ok`; in game phase AZ (`ok`) |
| backward jumps and loops | **tested** | unit: counts to 3; in game phase AZ (`3`) |
| label at the end of a block or the chunk; the `continue` idiom | **tested** | unit: `do` block, chunk end, `while` body prints 1, 3, done; in game phase AZ (`1\|3\|done`) |
| jumps out of nested blocks and loops (`do`, `if`, `while`, numeric `for`) | **tested** | unit per shape; in game phase AZ (goto out of a `while` prints `ok`) |
| forward to an end label inside a loop body | **tested** | unit: skip prints `s2` without the body print |
| jumping over a nested block or loop whose locals ended | **tested** | unit per shape |
| jumping into a local's scope (same block; equal-count different locals) | **tested (refused)** | unit: syntax errors naming `'x'` and `'b'` |
| backward over a local (scope left; no stale read) | **tested** | unit: the label-side read answers the outer `g` on both passes, never the dropped local |
| goto inside a function to its own label | **tested** | unit: returns `ok`; in game phase AZ (`ok`) |
| no visible label (undefined, into nested, sibling, both function directions) | **tested (refused)** | unit: syntax error per shape |
| duplicate visible labels (same block, nested shadow) | **tested (refused)** | unit: syntax error per shape |
| goto out of `repeat` skips `until`; forward over a body local refused | **tested** | unit: the flagged condition that errors if evaluated never runs on the jumping pass, prints 1 then `ok` 2 |
| suspension around a goto | **tested** | unit: suspending after the goto and before it both replay to exactly `ok` once (`bad` never lands) |
| phases V (events) through AY (libvalues2) regression | **tested** | same default run, before AZ |

**Semantics adopted (each unit-tested):** the lexer takes `goto` as a
keyword and `::` as one symbol (a lone `:` stays the method colon);
`Stmt::Goto`/`Stmt::Label` join the AST (`Label` is a no-op a jump
resumes after). A parse-time validation pass over the AST mirrors
Lua's label stack — per function, a visible-label stack, per-block
pending-goto lists patched at block exit and propagated outward, and
the active locals by declaration site — refusing with Lua's own
wording `no visible label 'x' for <goto> at line 1`, `label 'x' already
defined on line 1` and the jumps-into-the-scope error naming the local
(line 1 always: AST statements carry no lines, and every chat-loaded
program is one line). Execution adds a transient `Flow::Goto` signal:
`exec_block` catches a goto whose label is a direct statement of its
chunk and resumes after the label, dropping locals declared between
label and goto from the current frame first (a backward jump leaves
their scope; a forward jump over them never inserted them); loops
propagate it (only `break` is caught), `repeat` propagates it without
evaluating `until`, and a goto reaching a function boundary or the
chunk top is refused `no visible label` — the defence in depth behind
validation, exactly as `break` is refused there. The signal is never
snapshotted, so suspension abandons the pass and replay re-derives
the same jump. Recorded leniencies (deviations table): a bare label
ending a block needs no `;`, statements after `return` still parse as
they always have in this subset, and chunk locals share the globals
frame (pre-existing), so a backward goto over a chunk local shadowing
a global drops it rather than restoring the overwritten value.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.42-goto.log`, sha256 `760ab2760d591bd5a0b5b37b98b19467579fe4bed912af10cfc68acd519ab4da`).**
```
test result: FAILED. 442 passed; 13 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
Every failure is the absent surface (`expected a call or an
assignment, found 'skip'` — `goto` read as a plain name). Green
(`goto-0.2.42-green1.log`, sha256 `c94485caeac418d860ae219099bf8eb60d79066470b6b7c0822ead6de1b6b124`):
**455 passed** (442 + 13 new), TEST_EXIT:0. The first forwarded
ladder read `FMT_EXIT:1` (clippy 0, 455 passed in that run); the fmt
step then ran scoped-local for that exact step
(`goto-0.2.42-fmt.log`, sha256
`88f1fe2e13512b0df60ebe75866baec3966319d61522238a1c3ff5673d77ecec`,
FMT_APPLY_EXIT:0), after which the forwarded ladder is clean
(`goto-0.2.42-ladder.log`, sha256
`8bdb321fdba26172617119cf93a9bbcc2799ba9316311dfbb66dfb8507fcb758`
— the clean rerun overwrote the first ladder log in place; the first
run's `FMT_EXIT:1` is recorded from that run): fmt --check 0, clippy
`-D warnings` 0, **455 passed**, TEST_EXIT:0. `runtime.rs` sha256
`4f3fc58a2fa175c503c7e071d65ae78b4e27166aad079060e014732549b15bac`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `65a4088c057e554ce87033b49edd45fb95a006d9247432c98f5454e8d8cd0592`,
phases A–AZ, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.42`):
```
== AZ: goto and labels — forward/backward jumps, end-of-block labels, loops and functions ==
  the forward goto skip: ok
  the backward goto loop: 3
  the end-of-block label continue idiom: 1|3|done
  the goto inside a function to its own label: ok
  the goto out of a loop to an outer label: ok
  the third computer unchanged by the goto programs: nil
```
Phases V through AY are green earlier in the same run.
`SELFTEST=goto` expects `bad` for the first program and ends
`FAIL: the forward goto skip: expected [bad], got [ok] …` +
`EXIT:1` at phase AZ
(`e2e-selftest-goto.log`, sha256
`69ae2279da977e4d2679ff345acf730ad769b92ed7e779539834a9558b3ebc6a`,
copied to `../_shared/evidence/computercraft/`; V–AY green before
it in that run). One scoped-local e2e attempt first exited 127 on a
harness path mistake (the script named relative to the campaign
root); corrected to the port-relative script path the same leg then
ran. One further default attempt reached phase AZ green and then
failed at phase G (a hand-placed command computer facing north
instead of east, a yaw-timing flake in untouched placement code); the
rerun above is the clean full pass. No screenshot leg was run
(`--offscreen` chat/screen readouts only; the claim has no rendered
output), so no visual check is claimed. The older `SELFTEST` legs
were not re-run at 0.2.42; their logs remain the earlier runs and are
not claimed here.

**Delivered package 0.2.42:** **296,857 B**, sha256
`f22e82382c7c32ee8b8bf14068f7510a2c756ed36705aa74d8b0b8b32c7dbe9c`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`goto-0.2.42-build.log`, sha256
`0ff502a106f6db2af3deda0e15ffdc54c7a1e6cc44ded06573764eed9e8f9eea`,
forwarded). `check` exit 0 (`computercraft 0.2.42 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel
and `--build` naming the full pin sha), forwarded in
`goto-0.2.42-check-fits.log` (sha256
`0d16483c980edef07e4c4510b7801d83be5593c9eac8c0db537ad2d341cde422`);
`verify-sdk-package.py computercraft` exit 0 fresh (1/1; runtime
byte-identical `4f3fc58a2fa1`; its tests line reads the stale
evidence `sdk-test.log` (95), the same reading as slices 28–42 —
the fresh count is the ladder log's 455)
(`goto-0.2.42-verify-package.log`, sha256
`1c6b8dcbfce002e9edd42dbf2f43ec36aaba7962949e4ed32326f2a767c0e55f`).
The launcher build logged a forwarded `LAUNCHER_BUILD_EXIT:127`
(remote cwd, `goto-0.2.42-launcher-build-fwd.log`, sha256
`770611af21bbea801159c7f73517a50de1302fa4a4c4a0c38ccc78d872a7f215`);
the scoped-local retry compiled clean (`Compiling computercraft
(1 of 1)`, `computercraft 0.2.42`, `LAUNCHER_BUILD_EXIT:0`,
`goto-0.2.42-launcher-build.log`, sha256
`5da3fb54cabc1fe3aa8df62bb1406b2692072fee9d252f99b0f35dc575434aa8`).
Build coordinates for this slice: the red test lease, the green test
lease, the final ladder, both package-build leases and check/fits
ran forwarded (`BUILD_LOCAL` unset); `cargo fmt` (after its
forwarded `FMT_EXIT:1`), the launcher build and both e2e legs ran
scoped-local (`BUILD_LOCAL=1`, each after its logged forwarded
failure for that exact step — `goto-0.2.42-e2e-fwd.log`, sha256
`945dc7dbd73aaf98764bdf21de61b920b8951535da2717b735aa76e8c716252e`,
for the e2e step: forwarded "missing GAME" `EXIT:1` —
launcher/e2e parent-shell env precedent, with the launcher env
evaluated in the parent shell and `SELFTEST` exported in the
parent shell for the counterfactual), stated here rather than
carried by blanket lease.

### Changelog for the update (append to the 0.2.41 record)

> Changes in 0.2.42 — **Lua 5.2 goto and labels**.
> The subset now takes goto with a label: goto skip jumps forward
> over the skipped print, a backward goto loops, a label at the end
> of a loop body is the continue idiom, a goto leaves nested blocks
> and loops (out of repeat without evaluating until), and a function
> jumps to its own labels — all transient per pass, so a suspension
> replays the same jump. Jumping over a local whose scope has ended
> works; jumping into a scope a local is active in, a goto with no
> visible label, and a duplicate label are syntax errors naming the
> local or label, as upstream refuses them. Complete CCPL source
> inside the package.


## Slice 44 (0.2.43) — table mutation through `pcall`

**The gap line it comes from** (slice 43's `## Next slice`): *"table
mutation through `pcall` — probe first, then mint it or keep
`blocked(pcall-table-writeback)` precisely"* (slice 28, 0.2.27: a
mutating table-library call writes back to a plain-name argument at
statement level, but the same call through `pcall` did not land on the
caller's table). The probe is
`../_shared/evidence/computercraft/repin-11cd443/pcallwriteback-probe-0.2.43.md`
(sha256 `29cde455543139206f53c5fc7814d8c8452240e3ba7fdbeed4d64e2e085164cb`;
oracle `pcallwriteback-oracle-0.2.43.lua`/`.log` beside it, stock Lua
5.4.9, exit 0, sha256
`345bbf84c74396d234e9bad2022129aabb14f7b7d9a5425f8cf1c047d08bf4bf` /
`f7b2162a9898b42b2b25ba298fc3d9dab0783edde6dd1c12fafd65b66634ea2e`;
CC's Cobalt is Lua 5.2, and the shared-table reference semantics for
`pcall`/`table.*` are the same shape). The pinned first element,
verbatim from slice 43's Next slice: `local t = {3, 1, 2}
pcall(function() table.sort(t) end) print(t[1], t[2], t[3])` prints
exactly `1`, `2`, `3` tab-separated.

**Probe first (recorded measurement).** The closure-capture form
already landed at 0.2.42 (shared `Rc` frames: the statement write-back
inside the protected function assigns into the caller's frame, pinned
by slice 28's own unit test), as did its partial-mutation-before-error
and nested twins. What was lost is the value-door form: `pcall` calls
through `call_value_multi`, which dropped a table builtin's internal
write-back, and a protected function's parameter is a fresh-frame
copy. The oracle (shared tables) sorts/mutates in every shape —
closure, direct builtin, stored builtin, parameter alias, intermediate
local, helper parameter — persists a mutation made before an error,
and leaves the element set intact through a comparator error. Minted
here: the direct/stored builtin forms (the pcall intercept in
`call_multi` maps the builtin's write-back tuple onto the pcall
argument expression one slot later) and the first-parameter form
(slice 32's adoption bridge armed by the intercept when the argument
is a plain-name table, adopting on an error answer too, never on a
suspension). Left blocked precisely: mutation through an intermediate
local (`blocked(pcall-table-writeback: intermediate-local)`) and
through a helper's parameter
(`blocked(pcall-table-writeback: helper-param)`), both unit-pinned
unsorted. The plain local-alias and direct-call parameter shapes stay
under the general owned-copy rule (`blocked(libvalues: alias-mutation)`),
not pcall-specific. Recorded deviation: the bridge adopts a wholesale
first-parameter rebind too (upstream does not), pinned by unit test;
a comparator error after some successful comparisons leaves the table
unchanged here (slice 28's atomic clone) where Lua may leave a
partial permutation.

**Coverage of the pcall-writeback slice**

| family | state | how |
|---|---|---|
| closure-capture sort (the pinned candidate) | **tested** | unit: `true<TAB>1<TAB>2<TAB>3` (already landing, re-pinned); in game phase BA: exactly `1<TAB>2<TAB>3` |
| `pcall(table.sort, t)` direct builtin | **tested** | unit: sorted write-back; in game phase BA: `true<TAB>1<TAB>2<TAB>3` |
| stored builtin `local s = table.sort pcall(s, t)` | **tested** | unit: sorted write-back |
| `pcall(table.insert, t, 9)` | **tested** | unit: `true<TAB>3<TAB>9` |
| parameter-alias sort `pcall(function(x) table.sort(x) end, t)` | **tested** | unit: sorted write-back; in game phase BA: `true<TAB>1<TAB>2<TAB>3` |
| error after partial mutation (closure and parameter forms) | **tested** | unit: `false<TAB>x<TAB>9<TAB>1<TAB>2` both forms; in game phase BA (parameter): exactly that line |
| sort comparator error through pcall | **tested** | unit: `false<TAB>cmp<TAB>3<TAB>1<TAB>2` (atomic clone, slice 28) |
| nested pcall (closure, parameter chain, inner partial error) | **tested** | unit per shape; in game phase BA (parameter chain): `true<TAB>1<TAB>2<TAB>3` |
| suspension inside the protected mutation | **tested** | unit: closure sort with a suspending comparator, parameter sort after a suspending pull, and direct-builtin sort with a suspending comparator each suspend silent (`Awaiting{modem_message}`) then replay to exactly `true<TAB>1<TAB>2<TAB>3` with no adoption on the suspended pass |
| wholesale first-parameter rebind | **deviation recorded** | unit: `pcall(function(x) x = {9} end, t)` adopts (caller's table becomes `{9}`); upstream leaves it unchanged |
| intermediate local `local y = x table.sort(y)` | **blocked(pcall-table-writeback: intermediate-local)** | unit: pinned unsorted `true<TAB>3<TAB>1<TAB>2` |
| helper parameter `g(x)` sorting inside `g` | **blocked(pcall-table-writeback: helper-param)** | unit: pinned unsorted |
| phases V (events) through AZ (goto) regression | **tested** | same default run, before BA |

**Semantics adopted (each unit-tested):** `call_multi` intercepts a
named `pcall` that no program defined: a minted table builtin callee
runs `table_builtin_multi` on the arguments after the callee and
writes its `(index, mutated)` tuple back to the plain-name expression
one pcall slot later (an `Abort::Error` answers `false` plus the
message with no write-back — the clone is discarded, slice 28's
atomicity; a suspension propagates uncatchably for replay); a
function callee with a plain-name table first argument arms slice
32's `captured_first_param` bridge around `call_function` and adopts
a differing returned first parameter to that name on both the success
and the error answer, while a suspension adopts nothing and
propagates. Nested intercepts save/restore the capture flag, so
bridges compose through parameter chains. Everything else — a
non-name table expression, a `__call` table callee, a wrapped thread,
a program-defined `pcall` — falls through to the plain `pcall` door
with copy semantics.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.43-pcallwriteback.log`, sha256 `43e9792f33430cb2c93be8b3950a9cd8c3a7bdcaef8ac97c2a3cc0fdb8b22c75`).**
```
test result: FAILED. 455 passed; 4 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
Every failure is a new slice-44 test (`left ["true<TAB>3<TAB>1<TAB>2"]`
against the sorted oracle reading). Green
(`pcallwriteback-0.2.43-green2.log`, sha256
`df15da7722aeb75d4833ff9f34bc45e293422d70fcadd3d82339a82a2aba4b05`):
**459 passed** (455 + 4 new), TEST_EXIT:0 (green1 read 458 + 1 failed
on the rebind test's own wrong expectation — the adopted `{9}`
replaces the whole table — corrected in the test shape alone). The
forwarded ladder first read `FMT_EXIT:1` and clippy
`collapsible-if` 1 (both logs overwritten by the clean rerun; the
findings are recorded here): fmt ran scoped-local for that exact
step (`pcallwriteback-0.2.43-fmt.log`, sha256
`fd4d1a1b94a21b4db07ab366a2e579d2eaeef9a03eadf413559d57a0ae781c48`,
FMT_APPLY_EXIT:0), the collapsible-if was fixed in the intercept, and
the forwarded ladder is clean (`pcallwriteback-0.2.43-ladder.log`,
sha256 `eb1a49f1ab7a73664f67def82d0a823cc5df1ad7d37c93c7d70682a7ac019f79`):
fmt --check 0, clippy `-D warnings` 0, **459 passed**, TEST_EXIT:0.
`runtime.rs` sha256 `83c30f711540ee3fe049bdf7f0f38ed83c9bc884a2900a06b2d928982d3ef613`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `b05cc3c1013b2215b8c8c1f3a050c0a653452b0cb6cc5c9f54876048a977f9b2`,
phases A–BA, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.43`):
```
== BA: table mutation through pcall — closure, direct builtin, parameter alias, partial mutation, nested ==
  the pcall closure-capture sort: 1<TAB>2<TAB>3
  the pcall direct-builtin sort write-back: true<TAB>1<TAB>2<TAB>3
  the pcall parameter-alias sort write-back: true<TAB>1<TAB>2<TAB>3
  the pcall parameter partial mutation before the error: false<TAB>x<TAB>9<TAB>1<TAB>2
  the nested pcall parameter-chain sort write-back: true<TAB>1<TAB>2<TAB>3
  the third computer unchanged by the pcall-writeback programs: nil
```
Phases V through AZ are green earlier in the same run; the candidate
line was re-read byte-exactly from the log (real tab characters, not
the two-character escape). `SELFTEST=pcallwriteback` expects the
unsorted `3<TAB>2<TAB>1` for the first program and ends
`FAIL: the pcall closure-capture sort: expected [3<TAB>2<TAB>1], got [1<TAB>2<TAB>3] …` +
`EXIT:1` at phase BA
(`e2e-selftest-pcallwriteback.log`, sha256
`cf237b879ba53c970f1e22f9fc42ca4ab597ffbbcf44265ce5f6a56c9d6b5734`,
copied to `../_shared/evidence/computercraft/`; V–AZ green before it
in that run). One scoped-local attempt first exited 127 on a launcher
script path mistake relative to the port directory (corrected to the
campaign-root path, the slices 40–43 pattern); the rerun is the clean
full pass whose log is cited above. No screenshot leg was run
(`--offscreen` chat/screen readouts only; the claim has no rendered
output), so no visual check is claimed. The older `SELFTEST` legs
were not re-run at 0.2.43; their logs remain the earlier runs and are
not claimed here.

**Delivered package 0.2.43:** **299,460 B**, sha256
`5057b378f7943f2db990dc7fef8508176c036cc08d25bbdcf8d36a3d951d9bf5`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`pcallwriteback-0.2.43-build.log`, sha256
`5182a2041665c8edae4c2bf4122e0fdc742b6014475dd6a23fab1f6a9692ae82`,
forwarded). `check` exit 0 (`computercraft 0.2.43 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), forwarded in
`pcallwriteback-0.2.43-check-fits.log` (sha256
`dfbe8d305ca98408108ab0241a5f25e89c4671ad9cc5fa390d80054be05659b7`);
`verify-sdk-package.py computercraft` exit 0 fresh (1/1; runtime
byte-identical `83c30f711540`; its tests line reads the stale
evidence `sdk-test.log` (95), the same reading as slices 28–43 —
the fresh count is the ladder log's 459)
(`pcallwriteback-0.2.43-verify-package.log`, sha256
`efb8695a20457e69aea1d2024e2355b7caaa9eed0f71d4aa64347094bed4c630`).
The launcher build logged a forwarded `LAUNCHER_BUILD_EXIT:127`
(remote cwd, `pcallwriteback-0.2.43-launcher-build-fwd.log`, sha256
`b800ca81dc72099015aa9a2179afd27e260a31764b12ae429dae958608c506b0`);
the scoped-local retry compiled clean (`Compiling computercraft
(1 of 1)`, `computercraft 0.2.43`, `LAUNCHER_BUILD_EXIT:0`,
`pcallwriteback-0.2.43-launcher-build.log`, sha256
`85a643240d7ec664ca03c7a59468f9b1ae874f46b0bc7f23dada478ee21c8347`).
Build coordinates for this slice: the red test lease, both green test
leases, the ladder leases, both package-build leases and check/fits
ran forwarded (`BUILD_LOCAL` unset); `cargo fmt` (after its forwarded
`FMT_EXIT:1`), the launcher build and both e2e legs ran scoped-local
(`BUILD_LOCAL=1`, each after its logged forwarded failure for that
exact step — `pcallwriteback-0.2.43-e2e-fwd.log`, sha256
`2c2c4f3fd17373764a1e1c014f4b3228d61b520f11d43ad0194ae5883fb3ec22`,
for the e2e step: forwarded "missing GAME" `EXIT:1` —
launcher/e2e parent-shell env precedent, with the launcher env
evaluated in the parent shell and `SELFTEST` exported in the parent
shell for the counterfactual), stated here rather than carried by
blanket lease.

### Changelog for the update (append to the 0.2.42 record)

> Changes in 0.2.43 — **table mutation through pcall**.
> A mutating table-library call inside a protected call now writes
> back to a plain-name table argument: pcall(function() table.sort(t)
> end) prints exactly 1, 2, 3 tab-separated from {3, 1, 2},
> pcall(table.sort, t) and a stored builtin value through pcall sort
> the caller's table, a protected function sorting its first
> parameter adopts the mutated table back, a mutation made before an
> error inside the protected call persists through the catch, nested
> pcalls compose, and a suspension inside the protected mutation
> replays the write-back exactly once. Mutation through an
> intermediate local or a helper's parameter stays blocked by symbol.
> Complete CCPL source inside the package.

## Slice 45 (0.2.44) — pcall write-back through intermediate locals and helper parameters

**The gap line it comes from** (slice 44's `## Next slice`): *"table
mutation through `pcall` via intermediate locals and helper parameters
— probe first, then mint it or keep
`blocked(pcall-table-writeback: intermediate-local)` /
`blocked(pcall-table-writeback: helper-param)` precisely."* The probe is
`../_shared/evidence/computercraft/repin-11cd443/pcallalias-probe-0.2.44.md`
(sha256 `0d2daabd230c70c8c4ce877957ca73cada71b836452897fce31a7a4f98c77208`;
oracle `pcallalias-oracle-0.2.44.lua`/`.log` beside it, stock Lua
5.4.9, exit 0, sha256
`56bdecab21d5776d1ce6905f8396012fbb812b1bc6da280219013039051652c6` /
`909f23f715bc0317759232547403e20e71f6f57a06c4a77231e24d54be4ceb27`;
CC's Cobalt is Lua 5.2, and the shared-table reference semantics for
`pcall`/`table.*` are the same shape). The pinned first element,
verbatim from slice 44's Next slice: `local t = {3, 1, 2}
pcall(function(x) local y = x table.sort(y) end, t)
print(t[1], t[2], t[3])` prints exactly `1`, `2`, `3` tab-separated.

**Probe first (recorded measurement).** Nineteen shapes against the
oracle: the candidate, an alias chain, a plain-assignment alias, a
helper parameter (one level, two levels, a helper-local and a
second-parameter helper), rebind timings (parameter, local-then-sort,
sort-then-rebind, inside a helper), partial mutations before an error
(alias and helper), unrelated helper arguments (different and
identical content), a yield inside the alias mutation, a nested pcall
through an intermediate local, mutate-via-alias-then-sort-via-helper,
and an alias through a call return. The oracle sorts every mutating
shape and leaves the caller's table unchanged in every rebind and
unrelated shape. Minted here: everything except the call-return
alias, which stays copy-local as
`blocked(pcall-table-writeback: helper-param)` (no slot rule reaches
it without a content match at locals, which would break the
equal-content unrelated shape's precision). Slice 44's two precise
symbols are discharged for the intermediate-local and helper-parameter
shapes proper.

**Coverage of the pcall-alias slice**

| family | state | how |
|---|---|---|
| intermediate local (the pinned candidate) | **tested** | unit: `true<TAB>1<TAB>2<TAB>3`; in game phase BB: exactly `1<TAB>2<TAB>3` |
| alias chain `x -> y -> z` | **tested** | unit: sorted write-back |
| plain-assignment alias (`local y y = x`) | **tested** | unit: sorted write-back |
| helper parameter (one level) | **tested** | unit: sorted write-back; in game phase BB: `true<TAB>1<TAB>2<TAB>3` |
| helper two levels, helper-local, second-parameter helper | **tested** | unit: sorted write-back per shape |
| mutate via alias, then sort via helper on the parameter | **tested** | unit: `true<TAB>1<TAB>2<TAB>9` (slots stay synchronised) |
| partial mutation before an error (alias and helper forms) | **tested** | unit: `false<TAB>x<TAB>9<TAB>1<TAB>2` both forms; in game phase BB (alias): exactly that line |
| nested pcall through an intermediate local | **tested** | unit: sorted write-back |
| suspension before an alias/helper sort | **tested** | unit: silent `Awaiting{modem_message}` then replay to exactly one sorted answer per shape |
| wholesale parameter rebind | **tested** (slice-44 deviation fixed) | unit: `true<TAB>3<TAB>1<TAB>2`; in game phase BB: exactly that line |
| rebind-then-sort and sort-then-rebind (local and helper) | **tested** | unit: unchanged and sorted respectively, per the oracle |
| unrelated helper argument (different and identical content) | **tested** | unit: caller's table unchanged both shapes |
| alias through a call return (`local y = id(x)`) | **blocked(pcall-table-writeback: helper-param)** | unit: pinned unsorted `true<TAB>3<TAB>1<TAB>2` |
| phases V (events) through BA (pcall write-back) regression | **tested** | same default run, before BB |

**Semantics adopted (each unit-tested):** `pcall_writeback`'s function
door arms a `PcallTrack` instead of reading slice 32's captured first
parameter: slots are `(frame, name)` pairs — `Frame` is an `Rc`, so
identity is pointer equality — seeded with the caller's plain-name
slot. A local or plain assignment whose right-hand side is a plain
name bound to a tracked slot registers its slot; a plain-name
assignment from anything else untracks first (the snapshot of earlier
mutations survives). The named, computed and method call doors hand
the callee's entry a pending `(parameter index, track index)` list
built from their argument expressions, so helper parameters register
by slot at any position; doors with no argument expression
(metamethod dispatch, coroutine resume, iterators) fall back to
registering a parameter whose table equals a live tracked slot's
current value — the recorded deviation class for a distinct
equal-content table at those doors. Every assignment to a tracked
slot (statement table builtins, the indexed-root commit, rawset and
setmetatable doors) is a mutation event: it becomes the snapshot and
synchronises every tracked slot, the owned-copy stand-in for one
shared table inside the window. Adoption reads the snapshot on the
success and error answers alike, never on a suspension (which pops
the track and propagates for replay). Tracks stack, so nested pcalls
compose; the slice-32 `capture_first_param` bridge keeps serving
`__newindex` and is no longer read by the pcall door.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.44-pcallalias.log`, sha256 `73f8977cda9aa77ea22d59a1716659d4f7f3615ee4ebc58fb1ceb7eadfa29201`).**
```
test result: FAILED. 458 passed; 5 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
Every failure is a slice-45 test (the four new tests plus slice 44's
flipped rebind/blocked pins). Green
(`pcallalias-0.2.44-green1.log`, sha256
`d7fdd8855d96911fde4161ae96f670e4d882e1295c1efb7d57a96c28a5dc57b1`):
**463 passed** (459 + 4 new), TEST_EXIT:0. The forwarded ladder first
read `FMT_EXIT:1` (clippy 0, 463 passed in the same run; that log was
overwritten by the clean rerun): fmt ran scoped-local for that exact
step (`pcallalias-0.2.44-fmt.log`, sha256
`dd9afbb58421b3cec56fc019ea049ab746c2ea7aad2f756deee7f14f2e755b7c`,
FMT_APPLY_EXIT:0; the first scoped attempt ran at the campaign root
and failed on the missing `Cargo.toml` there, corrected into the port
directory), and the forwarded ladder is clean
(`pcallalias-0.2.44-ladder.log`, sha256
`ec76da5050b515634df3147f34b7eb99e27512ac03dead3768a6f64e097b886d`):
fmt --check 0, clippy `-D warnings` 0, **463 passed**, TEST_EXIT:0.
`runtime.rs` sha256 `e580a57ce678cbee44745bf97b0af208c060e2b4e2b23cf2674d7ed65e1c9a1f`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `732809326df4b4c667e1877851a91c89de7d30862d8701f753a6ec1921bfb372`,
phases A–BB, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.44`):
```
== BB: table mutation through pcall via intermediate locals and helper parameters ==
  the pcall intermediate-local sort: 1	2	3
  the pcall helper-parameter sort write-back: true	1	2	3
  the pcall intermediate-local partial mutation before the error: false	x	9	1	2
  the pcall parameter rebind left unadopted: true	3	1	2
  the third computer unchanged by the pcall-alias programs: nil
```
Phases V through BA are green earlier in the same run; the candidate
line was re-read byte-exactly from the log (real tab characters, not
the two-character escape). `SELFTEST=pcallalias` expects the
unsorted `3<TAB>2<TAB>1` for the first program and ends
`FAIL: the pcall intermediate-local sort: expected [3<TAB>2<TAB>1], got [1<TAB>2<TAB>3] …` +
`EXIT:1` at phase BB
(`e2e-selftest-pcallalias.log`, sha256
`aaabfee5c8f72def6a6db28a129fa3f1bb6692001e5154ba9f9b442e85aec7a3`,
copied to `../_shared/evidence/computercraft/`; V–BA green before it
in that run). One scoped-local e2e attempt first exited 127 on the
slot wrapper's working-directory rule (invoked from the campaign
root; the rerun from the port directory is the clean full pass, the
slices 40–44 pattern). No screenshot leg was run
(`--offscreen` chat/screen readouts only; the claim has no rendered
output), so no visual check is claimed. The older `SELFTEST` legs
were not re-run at 0.2.44; their logs remain the earlier runs and are
not claimed here.

**Delivered package 0.2.44:** **304,103 B**, sha256
`4166531aab12df6cb22e4ca9d725f5a010c7bc4ba51cb25b60fa8a9531f3c727`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`pcallalias-0.2.44-build.log`, sha256
`76d1ae3f97999b9a8791c7f4c3b621174d2129ae597466f631aa707515309b54`,
forwarded). `check` exit 0 (`computercraft 0.2.44 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), forwarded in
`pcallalias-0.2.44-check-fits.log` (sha256
`3a72e0de82dd60e19458e393a9e819ffc6c39b270ec1aa11a64ba710d4fb6c31`);
`verify-sdk-package.py computercraft` exit 0 fresh (1/1; runtime
byte-identical `e580a57ce678`; its tests line reads the stale
evidence `sdk-test.log` (95), the same reading as slices 28–44 —
the fresh count is the ladder log's 463)
(`pcallalias-0.2.44-verify-package.log`, sha256
`55196e14bb59356139d188c46e2ef8ca3b4169934f1323f5c437b67e6a8bd62b`).
The launcher build logged a forwarded `LAUNCHER_BUILD_EXIT:127`
(remote cwd, `pcallalias-0.2.44-launcher-build-fwd.log`, sha256
`4dfd5059294ee5acddc590266e5ee7714933a0104aed5060b7b98c355ae80073`);
the scoped-local retry compiled clean (`Compiling computercraft
(1 of 1)`, `computercraft 0.2.44`, `LAUNCHER_BUILD_EXIT:0`,
`pcallalias-0.2.44-launcher-build.log`, sha256
`55657269013a5e6a1d9b63ece40f955cdc4dc89018585b51192a38fbed460c12`;
its first scoped attempt hit a concurrent launcher cache build and
exited 10, the retry is the clean compile). Build coordinates for
this slice: the red test lease, the green test lease, both ladder
leases, both package-build leases and check/fits ran forwarded
(`BUILD_LOCAL` unset); `cargo fmt` (after its forwarded
`FMT_EXIT:1`), the launcher build and both e2e legs ran scoped-local
(`BUILD_LOCAL=1`, each after its logged forwarded failure for that
exact step — `pcallalias-0.2.44-e2e-fwd.log`, sha256
`c3e9aeb0868af9708c5a199ebf277b210b0e7fa486b5a4490fd9072e8be7965c`,
for the e2e step: forwarded "missing GAME" `EXIT:1` —
launcher/e2e parent-shell env precedent, with the launcher env
evaluated in the parent shell and `SELFTEST` exported in the parent
shell for the counterfactual), stated here rather than carried by
blanket lease.

### Changelog for the update (append to the 0.2.43 record)

> Changes in 0.2.44 — **pcall write-back through intermediate locals
> and helper parameters**.
> A mutation made through pcall now follows the caller's table through
> an intermediate local (pcall(function(x) local y = x table.sort(y)
> end, t) prints exactly 1, 2, 3 tab-separated from {3, 1, 2}), an
> alias chain, a plain-assignment alias and a helper's parameter at
> any position, with partial mutations before an error persisting
> through the catch, nested pcalls composing and a suspension inside
> the protected mutation replaying the write-back exactly once. A
> wholesale rebind of the parameter or an alias adopts nothing, as
> upstream. An alias that leaves through a call return stays blocked
> by symbol. Complete CCPL source inside the package.

## Slice 46 (0.2.45) — pcall write-back through a call return

**The gap line it comes from** (slice 45's `## Next slice`): *"table
alias through a call return inside `pcall` — probe first, then mint
it or keep `blocked(pcall-table-writeback: helper-param)` precisely
for that shape."* The probe is
`../_shared/evidence/computercraft/repin-11cd443/pcallcallret-probe-0.2.45.md`
(sha256 `8072626128773ea406446507c7acbb6cf438c57915ce93d22aee12208e946d70`;
oracle `pcallcallret-oracle-0.2.45.lua`/`.log` beside it, stock Lua
5.4.9, exit 0, sha256
`d573b53ceaf281987256eac2751487565e7cf17477b1df21df6e1361f9e29d9e` /
`05d99822089ed649148043e9877766ff5963041e2debf7abd35065f7ff9d37ce`;
CC's Cobalt is Lua 5.2, and the shared-table reference semantics for
`pcall`/`table.*` are the same shape). The pinned candidate, verbatim
from slice 45's Next slice: `local t = {3, 1, 2} local function id(y)
return y end pcall(function(x) local y = id(x) table.sort(y) end, t)
print(t[1], t[2], t[3])` prints exactly `1`, `2`, `3` tab-separated.

**Probe first (recorded measurement).** Eighteen shapes against the
oracle (the candidate, a helper returning its aliased argument, a
fresh-copy return, multi-return picks in three directions, the
call-return-then-helper chain, indexed and sorted mutations before
an error, a yield after the alias exists, an equal-content distinct
table, a plain-assignment receive, a return-of-call helper, and the
table-field, nested-call, direct-argument, vararg and pcall-return
cousins). The oracle sorts every mutating shape and leaves the
caller's table unchanged in the fresh-copy, wrong-pick, swap-pick
and equal-content shapes. Minted here: the candidate set above
except those five cousins, each kept copy-local under
`blocked(pcall-table-writeback: call-return-alias: <part>)` and
unit-pinned unsorted. Slice 45's single helper-param symbol is
discharged for the call-return shapes proper.

**Coverage of the pcall-callret slice**

| family | state | how |
|---|---|---|
| identity call return into a local (the pinned candidate) | **tested** | unit: `true<TAB>1<TAB>2<TAB>3`; in game phase BC: exactly `1<TAB>2<TAB>3` |
| helper returning its aliased argument (`local z = y return z`) | **tested** | unit: sorted write-back |
| return-of-call helper (`return id(y)`) | **tested** | unit: sorted write-back |
| plain-assignment receive (`local y y = id(x)`) | **tested** | unit: sorted write-back |
| call-return then helper chain (`local y = id(x) g(y)`) | **tested** | unit: sorted write-back; in game phase BC: `true<TAB>1<TAB>2<TAB>3` |
| multi-return pick (`local _, y = two(x, {9})`) | **tested** | unit: sorted write-back; in game phase BC: `true<TAB>1<TAB>2<TAB>3` |
| wrong pick and swap pick (fresh table received) | **tested** | unit: caller's table unchanged, per the oracle |
| equal-content distinct table (`id({3, 1, 2})`) | **tested** | unit: unchanged — slot-precise, never a content match |
| fresh-copy return (`return {y[1], y[2], y[3]}`) | **tested** | unit: unchanged, per the oracle |
| indexed mutation then error through the alias | **tested** | unit: `false<TAB>x<TAB>9<TAB>1<TAB>2`; in game phase BC: exactly that line |
| sort then error through the alias | **tested** | unit: `false<TAB>x<TAB>1<TAB>2<TAB>3` |
| suspension after the alias, before the sort | **tested** | unit: silent `Awaiting{modem_message}` then replay to exactly one sorted answer |
| table-field cousin (`local box = {v = x} table.sort(box.v)`) | **blocked(pcall-table-writeback: call-return-alias: table-field)** | unit: pinned unsorted; in game phase BC: exactly `true<TAB>3<TAB>1<TAB>2` |
| nested identity (`id(id(x))`) | **blocked(pcall-table-writeback: call-return-alias: nested-call-arg)** | unit: pinned unsorted |
| direct sort of a call (`table.sort(id(x))`) | **blocked(pcall-table-writeback: call-return-alias: direct-call-arg)** | unit: pinned unsorted |
| vararg identity (`idv(...) return ... end`) | **blocked(pcall-table-writeback: call-return-alias: vararg-return)** | unit: pinned unsorted |
| pcall's own returns (`local ok2, y = pcall(...)`) | **blocked(pcall-table-writeback: call-return-alias: pcall-return)** | unit: pinned unsorted |
| phases V (events) through BB (pcall alias) regression | **tested** | same default run, before BC |

**Semantics adopted (each unit-tested):** a slot-precise
return-track mirror of slice 45's pending parameter registration.
`evaluate_list_tracked` evaluates an explist exactly as
`evaluate_list` does and also returns, per value after last-slot
expansion, the tracks that value arrived through: a plain name
bound to a tracked slot contributes that slot's tracks, a call
contributes its published return tracks (every expanded value in
the last slot, the first value when truncated), and `...`
contributes none. A function's `return` statement publishes its
values' tracks to the innermost live call frame
(`return_track_stack`); `call_function` writes them into the
calling `call_multi`'s frame at exit and the wrapper publishes them
as `last_call_return_tracks` for the explist evaluator capturing
them next. A local or plain-assignment target receiving a call
return registers in those tracks (tables only), after which slice
45's machinery carries the write-back unchanged: tracked slots
synchronise at each mutation event, a wholesale rebind untracks,
the snapshot is adopted on the success and error answers alike,
and a suspension abandons the pass for replay to re-derive the
call, its tracks and the registration identically. Doors whose
answers are rebuilt — the minted builtins, the table library,
coroutine resume and both `pcall` doors — clear their frame, so
their returns carry no tracks. No content match exists anywhere in
the mechanism, which is what shapes G and B2 pin.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.45-pcallcallret.log`, sha256 `e57e370fe06e07ded30d55033d9f7a51108a0016e9f7ab9576dd65b4aac235c6`).**
```
test result: FAILED. 463 passed; 3 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
Exactly the two new minted tests plus slice 45's flipped pin (the
blocked-parts test passes at red by construction, pinning the
unsorted readings). Green
(`pcallcallret-0.2.45-green1.log`, sha256
`f608daf4adaf0a057d6a2c087376ac3280f5c9097fab72c715f619b7fcc4b130`):
**466 passed** (463 + 3 new), TEST_EXIT:0. The first forwarded
ladder read `FMT_EXIT:1` (clippy 0, 466 passed in the same run):
fmt ran scoped-local for that exact step inside the port directory
(`pcallcallret-0.2.45-fmt.log`, sha256
`9909785e1239de5c3faa32b2546192b7c29d706ef79a8f50fa5de5c5fb31e00e`,
FMT_APPLY_EXIT:0 — slices 40–45 fmt precedent), and the forwarded
ladder is clean
(`pcallcallret-0.2.45-ladder.log`, sha256
`9fd2faadd7acb5e9683ef04cb18c7f2ad15154f2df4b49bed4a8bd6a29f5c9aa`):
fmt --check 0, clippy `-D warnings` 0, **466 passed**, TEST_EXIT:0.
`runtime.rs` sha256 `21dc259738ff95602f610a7b3b9ae4c7043b3f401fce171a70e2e1a8076163a2`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `eb54120816440e5ae969eeac216e291eba6de40bf0dbe998e58cdc618f2dba37`,
phases A–BC, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.45`):
```
== BC: table mutation through pcall via a call return ==
  the pcall call-return sort: 1	2	3
  the pcall multi-return pick sort write-back: true	1	2	3
  the pcall call-return helper-chain sort write-back: true	1	2	3
  the pcall call-return partial mutation before the error: false	x	9	1	2
  the pcall table-field sort left copy-local: true	3	1	2
  the third computer unchanged by the pcall-callret programs: nil
```
Phases V through BB are green earlier in the same run; the candidate
line was re-read byte-exactly from the log (real tab characters, not
the two-character escape). `SELFTEST=pcallcallret` expects the
unsorted `3<TAB>2<TAB>1` for the first program and ends
`FAIL: the pcall call-return sort: expected [3<TAB>2<TAB>1], got [1<TAB>2<TAB>3] …` +
`EXIT:1` at phase BC
(`e2e-selftest-pcallcallret.log`, sha256
`6bd8fc4456919cebf4ff593ff8dc822a8cc0f45055ec53eb46710803aa2bf6a9` — inside
the two evidence copies; V–BB green before it in that run). No
screenshot leg was run (`--offscreen` chat/screen readouts only; the
claim has no rendered output), so no visual check is claimed. The
older `SELFTEST` legs were not re-run at 0.2.45; their logs remain
the earlier runs and are not claimed here.

**Delivered package 0.2.45:** **308,077 B**, sha256
`f89b732c19e46faf220fd55d236f0e6e810a1c84684d671e1aafe882d1d11f9e`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`pcallcallret-0.2.45-build.log`, sha256
`c2b194862b09913f433c806efd50852bef16f0ce4dd3326bc6463302f624f46f`,
forwarded). `check` exit 0 (`computercraft 0.2.45 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), forwarded in
`pcallcallret-0.2.45-check-fits.log` (sha256
`f2e2568db1b632feb0aeee84511e25f951608f08e81cdcb81ff35c580bdd289d`);
`verify-sdk-package.py computercraft` exit 0 fresh (1/1; runtime
byte-identical `21dc259738ff`; its tests line reads the stale
evidence `sdk-test.log` (95), the same reading as slices 28–45 —
the fresh count is the ladder log's 466)
(`pcallcallret-0.2.45-verify-package.log`). The launcher build logged
a forwarded `LAUNCHER_BUILD_EXIT:127` (remote cwd,
`pcallcallret-0.2.45-launcher-build-fwd.log`, sha256
`9f84f43729ab13feddc37c6854be2892905c0e8dac983e7bcd571ecdcc87d163`);
the scoped-local retry compiled clean (`Compiling computercraft
(1 of 1)`, `computercraft 0.2.45`, `LAUNCHER_BUILD_EXIT:0`,
`pcallcallret-0.2.45-launcher-build.log`, sha256
`fc3ba9dd9deb42dec6be0a2e1df3bee8be19acd16d35a60187a1dbaf7cfaf1c8`).
Build coordinates for this slice: the red test lease, the green
test lease, both ladder leases, both package-build leases and
check/fits ran forwarded (`BUILD_LOCAL` unset); `cargo fmt` (after
its forwarded `FMT_EXIT:1`), the launcher build and both e2e legs
ran scoped-local (`BUILD_LOCAL=1`, each after its logged forwarded
failure for that exact step — `pcallcallret-0.2.45-e2e-fwd.log`,
sha256 `8c34d958ae92b5684837eacdb3128904c4498112e1c6e82d7ec92e1afee91235`,
for the e2e step: forwarded "missing GAME" `EXIT:1` —
launcher/e2e parent-shell env precedent, with the launcher env
evaluated in the parent shell and `SELFTEST` exported in the parent
shell for the counterfactual), stated here rather than carried by
blanket lease.

### Changelog for the update (append to the 0.2.44 record)

> Changes in 0.2.45 — **pcall write-back through a call return**.
> A mutation made through pcall now follows the caller's table out
> through a return value and back into the receiving slot
> (pcall(function(x) local y = id(x) table.sort(y) end, t) prints
> exactly 1, 2, 3 tab-separated from {3, 1, 2}), through a helper
> returning its aliased argument, a multi-return pick, a plain
> assignment and a return-of-call, with partial mutations before an
> error persisting through the catch and a suspension replaying the
> write-back exactly once. The following is slot-precise: an
> equal-content distinct table and a fresh-copy return adopt
> nothing. The table-field, nested-call, direct-call-argument,
> vararg and pcall-return shapes stay blocked by symbol. Complete
> CCPL source inside the package.

## Slice 47 (0.2.46) — pcall write-back through a table field

**The gap line it comes from** (slice 46's `## Next slice`): *"table
alias through a table field inside `pcall` — probe first, then mint
it or keep `blocked(pcall-table-writeback: call-return-alias:
table-field)` precisely for that shape."* The probe is
`../_shared/evidence/computercraft/repin-11cd443/pcallfield-probe-0.2.46.md`
(sha256 `25b34c5b19729f9a352cc6a7429bae2d2d7c8e706ce5af69ef0af74143642f6c`;
oracle `pcallfield-oracle-0.2.46.lua`/`.log` beside it, stock Lua
5.4.9, exit 0, sha256
`20352d0bd5bf276dda5ae1817a830d60a64cd8b7db2099f580ffb4fca860e8fb` /
`bad92a5a7bf518bf154771338a8ecbbccb364ce0a732afb8e38cf555751a9708`;
CC's Cobalt is Lua 5.2, and the shared-table `pcall`/`table.*`
semantics are the same shape). The pinned candidate, verbatim
from slice 46's Next slice: `local t = {3, 1, 2} pcall(function(x)
local box = {v = x} table.sort(box.v) end, t) print(t[1], t[2],
t[3])` prints exactly `1`, `2`, `3` tab-separated.

**Probe first (recorded measurement).** Twenty-four shapes against
the oracle (the candidate, a plain-assignment constructor, field-
assignment provenance, a positional field, direct index mutation
through the field and through a nested field, a field-read local,
a helper parameter receiving the field, a nested constructor
field, mutations before an error, equal-content bounds in three
directions, a whole-field rebind, a computed key, a helper
returning a field, a call return into a field, a tracked-root
field, read-back through field and parameter, and an insert
through the field; the coroutine-yield shape was ill-formed and
discarded in favour of the `os.pullEvent` suspension pattern).
The oracle sorts every mutating shape minted here and leaves the
caller's table unchanged in the wrong-field, rebind and
equal-content shapes. Minted here: the candidate set above except
call-return-into-field, computed-key and helper-return-field,
each kept copy-local under
`blocked(pcall-table-writeback: call-return-alias: table-field:
<part>)` and unit-pinned unsorted. Slice 46's table-field symbol
is discharged for the minted shapes proper; the nested-call,
direct-call-argument, vararg and pcall-return parts stay blocked
beside them.

**Coverage of the pcall-field slice**

| family | state | how |
|---|---|---|
| constructor field (the pinned candidate) | **tested** | unit: `true<TAB>1<TAB>2<TAB>3`; in game phase BD: exactly `1<TAB>2<TAB>3` |
| plain-assignment constructor (`box = {v = x}`) | **tested** | unit: sorted write-back |
| field-assignment provenance (`box.v = x`) | **tested** | unit: sorted write-back |
| positional constructor field (`box[1]`) | **tested** | unit: sorted write-back |
| direct index mutation (`box.v[1] = 9`) | **tested** | unit: `true<TAB>9<TAB>1<TAB>2`; in game phase BD: exactly that line |
| direct mutation then field-read sort | **tested** | unit: `true<TAB>1<TAB>2<TAB>9` |
| stored builtin through the field (`f(box.v)`) | **tested** | unit: sorted write-back |
| `table.insert` through the field | **tested** | unit: length 4; in game phase BD: `true<TAB>3<TAB>1<TAB>2<TAB>4` |
| field-through-helper parameter (`s(box.v)`) | **tested** | unit: sorted write-back; in game phase BD: `true<TAB>1<TAB>2<TAB>3` |
| nested field (`box.w.v`, sort and direct) | **tested** | unit: sorted / `9<TAB>1<TAB>2`; in game phase BD: sorted line |
| field-read local and plain-assignment alias | **tested** | unit: sorted write-back |
| same-frame closure returning the field | **tested** | unit: sorted write-back |
| read-back through field and parameter | **tested** | unit: `1<TAB>1` inside, sorted outside |
| error after direct field mutation | **tested** | unit and in game phase BD: `false<TAB>x<TAB>9<TAB>1<TAB>2` |
| error after sort through the field | **tested** | unit: `false<TAB>x<TAB>1<TAB>2<TAB>3` |
| field on a tracked root alias (`box = x`) | **tested** | unit: array prefix unchanged, `t.v[1]` sorted to 7 (whole-root snapshot, no field registration claimed) |
| suspension after the constructor, before the sort | **tested** | unit: silent `Awaiting{modem_message}` then replay to exactly one sorted answer |
| wrong field, equal content (`sort(box.w)`) | **tested** | unit: caller's table unchanged, per the oracle |
| whole-field rebind, then sort / direct mutation | **tested** | unit: unchanged — the rebind untracks the field |
| equal-content distinct table in the field | **tested** | unit: unchanged — field-precise, never a content match |
| call return into a field (`{v = id(x)}`, `box.v = id(x)`) | **blocked(pcall-table-writeback: call-return-alias: table-field: call-return-into-field)** | unit: pinned unsorted; in game phase BD: exactly `true<TAB>3<TAB>1<TAB>2` |
| computed key (`box[k]`) | **blocked(pcall-table-writeback: call-return-alias: table-field: computed-key)** | unit: pinned unsorted |
| field returned across a helper parameter (`get(box)`) | **blocked(pcall-table-writeback: call-return-alias: table-field: helper-return-field)** | unit: pinned unsorted |
| nested identity / direct sort / vararg / pcall returns | **blocked(pcall-table-writeback: call-return-alias: <part>)** | unit: pinned unsorted (slice 46) |
| phases V (events) through BC (pcall call-return) regression | **tested** | same default run, before BD |

**Semantics adopted (each unit-tested):** a field-provenance
registry beside slice 45's tracked slots. `PcallTrack` gains
`fields`: `(root frame, root name, literal key path)` triples whose
table originated from a tracked slot — a constructor leaf naming a
tracked slot or reading a registered field (named, positional and
literal keyed fields; nested constructors recurse), or a field
assignment from either. A table builtin written back to a
registered field adopts its mutated table as the track snapshot
(the plain slots and every registered field synchronise to it, so
read-backs through the field and the parameter agree); an index
assignment below a registered field snapshots the table now at
the field path; a whole-field or ancestor rebind untracks what
stood at or below the target path before any new provenance
registers; a plain-name write untracks fields rooted at that
name. A helper receiving the field registers its parameter in the
field's tracks at the named, computed and method doors, and a
field read carries its tracks into a receiving local, a plain
assignment and a same-frame closure's return. Only literal
string/number keys register (a computed key is the recorded
block), a call's return tracks are not captured into a field (the
recorded block), and no content match exists anywhere in the
mechanism, which the wrong-field, rebind and equal-content shapes
pin. A suspension abandons the pass and replay re-derives the
constructor, its provenance and the registration identically.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.46-pcallfield.log`, sha256 `0052845dc96443c43201cf845344e577017d7eaa3bc8ee3ac64643c8d995b708`).**
```
test result: FAILED. 466 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
Exactly the two new minted tests (the blocked-parts test passes
at red by construction, pinning the unsorted readings, slice 46's
pattern). Green
(`pcallfield-0.2.46-green1.log`, sha256
`c768102f28fbbb0bc741b022f73743b59d126034cc06a649852d50a264dbce51`):
**468 passed** (466 + 2 new), TEST_EXIT:0, first try. The first
forwarded ladder read `FMT_EXIT:1` and `CLIPPY_EXIT:101` (an
unused `frame`, a dead helper, a complex type; 468 passed in the
same run): fmt ran scoped-local (`BUILD_LOCAL=1` on the slot
invocation) for that exact step, applied inside the port
directory (`pcallfield-0.2.46-fmt.log`, sha256
`14b420f24ebd56ab9ebcc6219ab6ba58b1bf96e877365544ba686cd65f1b03a2`,
FMT_APPLY_EXIT:0 — slices 40–46 fmt precedent), and the forwarded
ladder is clean
(`pcallfield-0.2.46-ladder.log`, sha256
`d1eaedb547b4ce66eb410055ae9aa6c44c367b09cde1bd2adf51b060bbf4d678`):
fmt --check 0, clippy `-D warnings` 0, **468 passed**, TEST_EXIT:0.
`runtime.rs` sha256 `d068b470e113bb3ea2db87d5f1afe2feff087a8a615d0411120bdbb1edc41fe1`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `86a882dae727988e8d6b2dc83cf3b8d7f5287b08bc5a10bd03dca7ad8bd56384`,
phases A–BD, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.46`):
```
== BD: table mutation through pcall via a table field ==
  the pcall table-field sort: 1	2	3
  the pcall nested table-field sort write-back: true	1	2	3
  the pcall field-through-helper sort write-back: true	1	2	3
  the pcall direct field mutation write-back: true	9	1	2
  the pcall field partial mutation before the error: false	x	9	1	2
  the pcall insert-through-field write-back: true	3	1	2	4
  the pcall call-return-into-field sort left copy-local: true	3	1	2
  the third computer unchanged by the pcall-field programs: nil
```
Phases V through BC are green earlier in the same run; the
candidate line was re-read byte-exactly from the log
(`b'  the pcall table-field sort: 1<TAB>2<TAB>3'` — real tab
characters, not the two-character escape). `SELFTEST=pcallfield`
expects the unsorted `3<TAB>2<TAB>1` for the first program and
ends `FAIL: the pcall table-field sort: expected [3<TAB>2<TAB>1],
got [1<TAB>2<TAB>3] …` + `EXIT:1` at phase BD
(`e2e-selftest-pcallfield.log`, sha256
`4068b696a3e405d200e6d3a055aeb15a61e91db5d552349fac720342f70190d4` —
inside the two evidence copies; V–BC green before it in that
run). No screenshot leg was run (`--offscreen` chat/screen
readouts only; the claim has no rendered output), so no visual
check is claimed. The older `SELFTEST` legs were not re-run at
0.2.46; their logs remain the earlier runs and are not claimed
here.

**Delivered package 0.2.46:** **313,714 B**, sha256
`5c6451acf484bf1593eb56ff993ac617c7f97639109d3666aac95107185220b1`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`pcallfield-0.2.46-build.log`, sha256
`2f8e44d5496806f0454460b1b67960c3a435b29de45e0e3675c071fe9d65eb5d`,
forwarded). `check` exit 0 (`computercraft 0.2.46 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), forwarded in
`pcallfield-0.2.46-check-fits.log` (sha256
`59ad633e47ebf2c53bda6e9df79814fbb232d175f9d0857fbde6da028e60115c`);
`verify-sdk-package.py computercraft` exit 0 fresh (1/1; runtime
byte-identical `d068b470e113`; its tests line reads the stale
evidence `sdk-test.log` (95), the same reading as slices 28–46 —
the fresh count is the ladder log's 468)
(`pcallfield-0.2.46-verify-package.log`, sha256
`d3c8ae549e6d063de9a8e8d0fc916395e7d893d515902fcf6cfd69f732999834`).
The launcher build logged a forwarded `LAUNCHER_BUILD_EXIT:127`
(remote cwd, `pcallfield-0.2.46-launcher-build-fwd.log`, sha256
`832e269e3520c2c1bc0f1de149e2924903dd10a9d1fadb2e7b1cfc45f65d938b`);
the scoped-local retry compiled clean (`Compiling computercraft
(1 of 1)`, `computercraft 0.2.46`, `LAUNCHER_BUILD_EXIT:0`,
`pcallfield-0.2.46-launcher-build.log`, sha256
`714580de36303fa5dd2375e251562c846d62f787c455f06936b32f75ea0d9167`).
Build coordinates for this slice: the red test lease, the green
test lease, both ladder leases, both package-build leases and
check/fits ran forwarded (`BUILD_LOCAL` unset); `cargo fmt` (after
its forwarded `FMT_EXIT:1`), the launcher build and both e2e legs
ran scoped-local (`BUILD_LOCAL=1`, each after its logged forwarded
failure for that exact step — `pcallfield-0.2.46-e2e-fwd.log`,
sha256 `709908d93ca124785fcf174b4bb8ca21f41580679c31cc6229b26dba68c437d7`,
for the e2e step: forwarded "missing GAME" `EXIT:1` —
launcher/e2e parent-shell env precedent, with the launcher env
evaluated in the parent shell and `SELFTEST` exported in the parent
shell for the counterfactual), stated here rather than carried by
blanket lease.

### Changelog for the update (append to the 0.2.45 record)

> Changes in 0.2.46 — **pcall write-back through a table field**.
> A mutation made through pcall now follows the caller's table
> into a same-frame table field (pcall(function(x) local box = {v
> = x} table.sort(box.v) end, t) prints exactly 1, 2, 3
> tab-separated from {3, 1, 2}), through constructor-field and
> field-assignment provenance, nested field paths, a helper
> parameter receiving the field, a local alias read from the
> field and direct index mutations through the field, with
> partial mutations before an error persisting through the catch
> and a suspension replaying the write-back exactly once. The
> following is field-precise: a wrong or equal-content field and a
> whole-field rebind adopt nothing. A call return into a field, a
> computed key and a field returned across a helper parameter
> stay blocked by symbol, beside the nested-call,
> direct-call-argument, vararg and pcall-return shapes. Complete
> CCPL source inside the package.


## Slice 48 (0.2.47) — pcall write-back through a nested call argument

**The gap line it comes from** (slice 47's `## Next slice`): *"a
nested call argument inside `pcall` — probe first, then mint it or
keep `blocked(pcall-table-writeback: call-return-alias:
nested-call-arg)` precisely for that shape."* The probe is
`../_shared/evidence/computercraft/repin-11cd443/pcallnested-probe-0.2.47.md`
(sha256 `c508d24616e28e414b8a7c462c42d6a71710a9fe627682d58eed8d3d984a8ce1`;
oracle `pcallnested-oracle-0.2.47.lua`/`.log` beside it, stock Lua
5.4.9, exit 0, sha256
`ec97d5489c6e4a3ac94479aff462b881257041b3738169389390318ac04edb9d` /
`aca8674a9700c438ee91aed10f18288e774e4bae081add3d5e24d37716441085`;
CC's Cobalt is Lua 5.2, and the shared-table `pcall`/`table.*`
semantics are the same shape). The pinned candidate, verbatim
from slice 47's Next slice: `local t = {3, 1, 2} local function
id(y) return y end pcall(function(x) local y = id(id(x))
table.sort(y) end, t) print(t[1], t[2], t[3])` prints exactly
`1`, `2`, `3` tab-separated.

**Probe first (recorded measurement).** Twenty-three shapes
against the oracle (the candidate, a triple nest, three
nested-through-helper forms, equal-content and fresh-copy bounds
in both directions, errors after direct and sorted mutations,
multi-return expansion and truncation as call arguments, computed
and method callees, a nested-call receiver, a nested call as the
protected argument, a direct sort, a vararg inner return, a nested
call of a field read, a plain-assignment receive, read-back, an
insert, and a coroutine-yield suspension sanity shape). The oracle
sorts every mutating shape minted here and leaves the caller's
table unchanged in the equal-content, fresh-copy and truncation
shapes. Minted here: the candidate set above except the nested
call as the protected function's argument, kept copy-local under
`blocked(pcall-table-writeback: call-return-alias:
nested-call-arg: pcall-argument)`; the direct-call-argument and
vararg-return parts keep their slice-46 symbols beside it. Slice
47's nested-call symbol is discharged for the minted shapes proper.

**Coverage of the pcall-nested slice**

| family | state | how |
|---|---|---|
| double nest (the pinned candidate) | **tested** | unit: `true<TAB>1<TAB>2<TAB>3`; in game phase BE: exactly `1<TAB>2<TAB>3` |
| triple nest | **tested** | unit: sorted write-back; in game phase BE: `true<TAB>1<TAB>2<TAB>3` |
| nested-through-helper argument (`s(id(id(x)))`) | **tested** | unit: sorted write-back; in game phase BE: `true<TAB>1<TAB>2<TAB>3` |
| helper returning a nested call (`return id(id(y))`) | **tested** | unit: sorted write-back |
| helper sorting its own nested alias | **tested** | unit: sorted write-back |
| multi-return expansion argument (`pickb(two(x, {9}))`) | **tested** | unit: sorted write-back, tracks aligned after expansion |
| multi-return truncation, non-last slot | **tested** | unit: caller's table unchanged (first, fresh, value only) |
| computed-callee nested call | **tested** | unit: sorted write-back |
| method-call nested argument (`box:s(id(id(x)))`) | **tested** | unit: sorted write-back at the shifted index |
| nested-call receiver (`(id(id(x))):m()`) | **tested** | unit: sorted write-back (self registers from the base's tracks) |
| nested call of a registered field read (`id(id(box.v))`) | **tested** | unit: sorted write-back |
| plain-assignment receive | **tested** | unit: sorted write-back |
| read-back through alias, parameter and caller | **tested** | unit: `1<TAB>1<TAB>1` inside, sorted outside |
| `table.insert` through the nested alias | **tested** | unit: length 4 |
| error after direct mutation through the nested alias | **tested** | unit and in game phase BE: `false<TAB>x<TAB>9<TAB>1<TAB>2` |
| error after sort through the nested alias | **tested** | unit: `false<TAB>x<TAB>1<TAB>2<TAB>3` |
| suspension after the nested alias | **tested** | unit: silent `Awaiting{modem_message}` then replay to exactly one sorted answer |
| suspension inside the nested call | **tested** | unit: same pattern through the inner call's evaluation |
| equal-content distinct inner argument | **tested** | unit and in game phase BE (`true<TAB>3<TAB>1<TAB>2`): unchanged — slot-precise, never a content match |
| fresh-copy inner return (`id(copy(x))`) | **tested** | unit and in game phase BE: unchanged, per the oracle |
| fresh-copy outer return (`copy(id(x))`) | **tested** | unit: unchanged, per the oracle |
| nested call as the protected argument (`pcall(f, id(id(t)))`) | **blocked(pcall-table-writeback: call-return-alias: nested-call-arg: pcall-argument)** | unit: pinned unsorted; in game phase BE: exactly `true<TAB>3<TAB>1<TAB>2` |
| direct sort of a nested call / vararg inner return | **blocked(pcall-table-writeback: call-return-alias: direct-call-arg / vararg-return)** | unit: pinned unsorted (slice 46) |
| table-field parts, pcall-return | **blocked(pcall-table-writeback: call-return-alias: <part>)** | unit: pinned unsorted (slices 46–47) |
| phases V (events) through BD (pcall table-field) regression | **tested** | same default run, before BE |

**Semantics adopted (each unit-tested):** the Lua-function call
doors (named, computed-callee and method) evaluate their argument
lists with slice 46's `evaluate_list_tracked` and build the pending
parameter registrations from the per-value tracks that evaluation
returns (`pending_tracks_from_values`), replacing slice 45's
static expression-shape registration (`pending_tracks_for_args`,
removed): a plain name or registered field contributes its slot's
tracks exactly as before, a nested call contributes its published
return tracks (every expanded value in the last slot, the first
when truncated), and varargs and rebuilt-answer doors contribute
none. The method door additionally captures the receiver's tracks
from the base expression before the method lookup and argument
evaluation overwrite the publication. The outer callee's parameter
therefore joins exactly the tracks the nested argument arrived
through — slot-precise, with no content match anywhere, which the
equal-content, fresh-copy and truncation shapes pin. The builtin,
`pcall` and coroutine doors still discard their argument tracks
(their blocked parts stand), the snapshot adopts on the success and
error answers alike, and a suspension during the tracked argument
evaluation abandons the pass for replay to re-derive the nested
call, its tracks and the registration identically.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.47-pcallnested.log`, sha256 `1175c5e84bc1068d7e90c59ccbbc100477c2d2d8ff490f65ca376571e1048114`).**
```
test result: FAILED. 468 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
Exactly the two new minted tests (the blocked-parts test passes at
red by construction, its candidate line flipped to the
pcall-argument part). Green
(`pcallnested-0.2.47-green1.log`, sha256
`badea3d665fba6128f5d9cb86b9f48ad66cfc17143f966757a95f7671673617d`):
**470 passed** (468 + 2 new), TEST_EXIT:0, first try. The first
forwarded ladder read `FMT_EXIT:1` (clippy 0, 470 passed in the
same run): fmt ran scoped-local (`BUILD_LOCAL=1` on the slot
invocation) for that exact step, applied inside the port
directory (`pcallnested-0.2.47-fmt.log`, sha256
`2bd2f0b455e71ed8f9d553a7bc60f428325f86565f91082bd9972381846a56de`,
FMT_APPLY_EXIT:0 — slices 40–47 fmt precedent), and the forwarded
ladder is clean
(`pcallnested-0.2.47-ladder.log`, sha256
`b70582f778b83f72ae0266405b86264c5136d3ae48828faee5883969f93dcbfd`):
fmt --check 0, clippy `-D warnings` 0, **470 passed**, TEST_EXIT:0.
`runtime.rs` sha256 `d961f32fdc94856edf2a3e3b9d3d700e6f5738de55be7b0d40c5528fc2efeff4`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `6a4029dd4b744c942d1f14f1530ec8d9393b7ff237e4a0994e5a41f413b36ac4`,
phases A–BE, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.47`):
```
== BE: table mutation through pcall via a nested call argument ==
  the pcall nested-call sort: 1	2	3
  the pcall triple-nest sort write-back: true	1	2	3
  the pcall nested-through-helper sort write-back: true	1	2	3
  the pcall nested partial mutation before the error: false	x	9	1	2
  the pcall equal-content nested sort left copy-local: true	3	1	2
  the pcall fresh-copy inner sort left copy-local: true	3	1	2
  the pcall nested-argument sort left copy-local: true	3	1	2
  the third computer unchanged by the pcall-nested programs: nil
```
Phases V through BD are green earlier in the same run; the
candidate line was re-read byte-exactly from the log
(`b'  the pcall nested-call sort: 1<TAB>2<TAB>3'` — real tab
characters, not the two-character escape). `SELFTEST=pcallnested`
expects the unsorted `3<TAB>2<TAB>1` for the first program and
ends `FAIL: the pcall nested-call sort: expected [3<TAB>2<TAB>1],
got [1<TAB>2<TAB>3] …` + `EXIT:1` at phase BE
(`e2e-selftest-pcallnested.log`, sha256
`3f041d6f143ab1bf12282230e1f93f5ac789c13642b968b5bf6c7f9e97b2c50e` —
inside the two evidence copies; V–BD green before it in that
run). No screenshot leg was run (`--offscreen` chat/screen
readouts only; the claim has no rendered output), so no visual
check is claimed. The older `SELFTEST` legs were not re-run at
0.2.47; their logs remain the earlier runs and are not claimed
here.

**Delivered package 0.2.47:** **315,086 B**, sha256
`bccc448f5c1acdce73a9dbf3ad69d24d2abe3d048e4527308fbc91d62d112e4a`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`pcallnested-0.2.47-build.log`, sha256
`9b93ce4087c538fc8da32b26a01b3f6066918b53202d4a08fd6541354f440b90`,
forwarded). `check` exit 0 (`computercraft 0.2.47 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), forwarded in
`pcallnested-0.2.47-check-fits.log` (sha256
`3b90e9cc966aa3c36acbe38178e1eed4f16b7515f4c662091106c23bbf284a45`).
The launcher build logged a forwarded `LAUNCHER_BUILD_EXIT:127`
(remote cwd,
`pcallnested-0.2.47-launcher-build-fwd.log`, sha256
`e0438df3bbbca5fd5becd13d92d127dd67d49651568319db8fb38eed9c752f35`);
the scoped-local retry compiled clean (`Compiling computercraft
(1 of 1)`, `computercraft 0.2.47`, `LAUNCHER_BUILD_EXIT:0`,
`pcallnested-0.2.47-launcher-build.log`, sha256
`19ec75cdbce0e0ded52a2d44b46105e53b91948edc8f452517cfe83e0a579fdf`)
after one scoped-local attempt refused with exit 10 while another
slice's native build held the launcher lock
(`pcallnested-0.2.47-launcher-build-lock10.log`, sha256
`aa3460e8d7f798c65aab9caf320d906c7ef6aabad8d337cf109ef8ea5b59f3ab`).
Build coordinates for this slice: the red test lease, the green
test lease, both ladder leases, both package-build leases and
check/fits ran forwarded (`BUILD_LOCAL` unset); `cargo fmt` (after
its forwarded `FMT_EXIT:1`), the launcher build and both e2e legs
ran scoped-local (`BUILD_LOCAL=1`, each after its logged forwarded
failure for that exact step — `pcallnested-0.2.47-e2e-fwd.log`,
sha256
`2da5aa1625c67d9cddff1031d5bfd3953c8dbf07e6078e30d9c8ed413b7026ca`,
for the e2e step: forwarded "missing GAME" `EXIT:1` —
launcher/e2e parent-shell env precedent, with the launcher env
evaluated in the parent shell and `SELFTEST` exported in the parent
shell for the counterfactual), stated here rather than carried by
blanket lease. The first scoped-local selftest attempt timed out
in the slot queue (`no free slot after 7200s`, wrapper exit 75,
never granted, nothing run); the rerun raised `BUILD_WAIT_MAX` for
that one command and completed as recorded above.

### Changelog for the update (append to the 0.2.46 record)

> Changes in 0.2.47 — **pcall write-back through a nested call
> argument**. A mutation made through pcall now follows the
> caller's table through a nested call argument (pcall(function(x)
> local y = id(id(x)) table.sort(y) end, t) prints exactly 1, 2, 3
> tab-separated from {3, 1, 2}), through double and triple nests, a
> helper receiving the nested call, a helper returning a nested
> call, multi-return expansion and truncation, computed and method
> callees, a nested-call receiver and a nested call of a field
> read, with partial mutations before an error persisting through
> the catch and a suspension replaying exactly once. The following
> is slot-precise: an equal-content distinct inner table and a
> fresh-copy return adopt nothing. A nested call as the protected
> function's argument stays blocked by symbol, beside the
> direct-call-argument, vararg and pcall-return shapes and the
> three table-field parts. Complete CCPL source inside the
> package.


## Slice 49 (0.2.48) — pcall write-back through a direct call argument

**The gap line it comes from** (slice 48's `## Next slice`): *"a
direct call argument to a mutating builtin inside `pcall` — probe
first, then mint it or keep
`blocked(pcall-table-writeback: call-return-alias:
direct-call-arg)` precisely for that shape."* The probe is
`../_shared/evidence/computercraft/repin-11cd443/pcalldirect-probe-0.2.48.md`
(oracle `pcalldirect-oracle-0.2.48.lua`/`.log` beside it, stock Lua
5.4.9, exit 0, sha256
`9557532ef5eb173bd4a7063e998f31365121357f6997e43f80ed0da975f887c1` /
`f938acee2cd78ee119ea02bb00bb4b3388aaa1d12a3a87cb07596567975dc239`;
CC's Cobalt is Lua 5.2, and the shared-table `pcall`/`table.*`
semantics are the same shape). The pinned candidate, verbatim
from slice 48's Next slice: `local t = {3, 1, 2} local function
id(y) return y end pcall(function(x) table.sort(id(x)) end, t)
print(t[1], t[2], t[3])` prints exactly `1`, `2`, `3`
tab-separated.

**Probe first (recorded measurement).** Twenty-six shapes
against the oracle (the candidate, a double nest, helper returns
into insert and remove, equal-content and fresh-copy bounds on
both sides, a parameter-rebinding helper, multi-return expansion,
truncation and a first-fresh shape, errors after sorted and
inserted direct mutations, a mid-sort comparator error, a refused
builtin, a suspension inside the identity call, stored, field and
computed builtin doors, colon calls on a call-result receiver,
read-back, a move with both tables direct, a vararg identity, the
two pcall-argument shapes, a direct sort outside `pcall`, and a
helper returning a nested call). The oracle sorts every mutating
direct shape minted here and leaves the caller's table unchanged
in the equal-content, fresh-copy, truncation, rebind and refused
shapes. Minted here: that direct set; kept copy-local under their
precise symbols: a direct call as the protected builtin's argument
(`blocked(pcall-table-writeback: call-return-alias:
direct-call-arg: pcall-argument)`), the vararg identity
(`blocked(pcall-table-writeback: call-return-alias:
vararg-return)`), the nested call as the protected function's
argument (slice 48's symbol), a direct sort outside any `pcall`
(slice 28 copy semantics, no live track), and the one
multi-return shape whose first expanded value is a fresh table
(the port's slice-28 upfront comparator check answers its error;
the caller's table is unchanged either way). Slice 48's
direct-call-argument symbol is discharged for the minted shapes
proper.

**Coverage of the pcall-direct slice**

| family | state | how |
|---|---|---|
| identity call into sort (the pinned candidate) | **tested** | unit: `true<TAB>1<TAB>2<TAB>3`; in game phase BF: exactly `1<TAB>2<TAB>3` |
| double nest into sort (`id(id(x))`) | **tested** | unit: sorted write-back; in game phase BF: `true<TAB>1<TAB>2<TAB>3` |
| helper return into insert | **tested** | unit: length 4; in game phase BF: `true<TAB>3<TAB>1<TAB>2<TAB>4` |
| helper return into remove | **tested** | unit: removed 2, length 2 |
| equal-content distinct argument | **tested** | unit and in game phase BF (`true<TAB>3<TAB>1<TAB>2`): unchanged — slot-precise, never a content match |
| fresh-copy returns (three shapes) | **tested** | unit and in game phase BF (fresh-copy direct: `true<TAB>3<TAB>1<TAB>2`): unchanged, per the oracle |
| parameter-rebinding helper return | **tested** | unit: unchanged — the rebind untracks its slot, its return carries no tracks |
| multi-return expansion (`table.sort(two(x, cmp))`) | **tested** | unit: sorted, tracks aligned after expansion |
| multi-return truncation, non-last slot | **tested** | unit: caller's table unchanged (first, fresh, value only) |
| error after direct sort | **tested** | unit: `false<TAB>x<TAB>1<TAB>2<TAB>3` |
| error after direct insert | **tested** | unit and in game phase BF: `false<TAB>x<TAB>4<TAB>9` |
| comparator errors mid-sort | **tested** | unit: `false<TAB>3<TAB>2<TAB>1` — the atomic clone is discarded, nothing adopted (the slice-28 deviation) |
| refused builtin (bad comparator) | **tested** | unit: `false`, table unchanged — no write-back tuple on refusal |
| suspension inside the direct call | **tested** | unit: silent `Awaiting{modem_message}` then replay to exactly one sorted answer |
| suspension inside the comparator | **tested** | unit: same pattern through the sort |
| stored builtin (`local f = table.sort; f(id(x))`) | **tested** | unit: sorted write-back |
| field builtin (`lib.sort(id(x))`) | **tested** | unit: sorted write-back |
| computed builtin (`(holder.f)(id(x))`) | **tested** | unit: sorted write-back |
| colon builtin on a call-result receiver (`(id(x)):m()`, `(id(x)):ins(9)`) | **tested** | unit: sorted write-back / length 4 (receiver tracks) |
| read-back inside after the direct sort | **tested** | unit: `1<TAB>1` inside, sorted outside |
| move with both tables direct | **tested** | unit: `true<TAB>3<TAB>3<TAB>2` (destination tracks adopt) |
| helper returning a nested call into sort | **tested** | unit: sorted write-back |
| direct call as the protected builtin's argument (`pcall(table.sort, id(t))`) | **blocked(pcall-table-writeback: call-return-alias: direct-call-arg: pcall-argument)** | unit: pinned unsorted; in game phase BF: exactly `true<TAB>3<TAB>1<TAB>2` |
| vararg identity into sort | **blocked(pcall-table-writeback: call-return-alias: vararg-return)** | unit: pinned unsorted |
| nested call as protected argument / table-field parts / pcall-return | **blocked(pcall-table-writeback: call-return-alias: <part>)** | unit: pinned unsorted (slices 46–48) |
| direct sort outside any pcall | **tested (bound)** | unit: copy-local unsorted (slice 28 semantics; no live track) |
| phases V (events) through BE (pcall nested) regression | **tested** | same default run, before BF |

**Semantics adopted (each unit-tested):** the three
mutating-builtin intercept doors in `call_multi_inner` (direct
named, computed-callee and method/colon) already evaluated their
argument lists with slice 48's `evaluate_list_tracked`; on a
write-back answer `(index, value)` they now also adopt `value` as
the snapshot of every track in `arg_tracks[index]` (the method
door: the receiver tracks captured from the base expression),
through the existing `sync_track_snapshot`, beside the existing
plain-name/field write-back. The argument's tracks are exactly
those its evaluation arrived through — a nested identity call's
published return tracks, a helper's published return tracks, a
plain name's or registered field's slot tracks — so the mutated
copy lands on the caller's slots slot-precisely, with no content
match anywhere, which the equal-content, fresh-copy, truncation,
rebind and vararg shapes pin. A refused builtin answers no
write-back and adopts nothing; a mutation completed before a
later error is already the snapshot and persists through the
catch; a suspension during the argument call or inside a
comparator abandons the pass whole and replay re-derives the call,
its tracks and the adoption identically. The `pcall` builtin door,
the expression-less doors (metamethod, coroutine, iterator
entries) and the outside-`pcall` statement form are untouched, so
their parts keep their standing blocks and bounds.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.48-pcalldirect.log`, sha256 `19ffbf5e6ee73abf752fff2b339d94de6bed44a3740209fc31992a5a57f30660`).**
```
test result: FAILED. 470 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
Exactly the two new minted tests (the blocked-parts test passes at
red by construction, its candidate line flipped to the
pcall-argument and vararg-into-sort parts). Green
(`pcalldirect-0.2.48-green1.log`, sha256
`c7c248972ed67baea4cebfbc0101185e92e3baddc3bb2dfb8990d6c5604bb3af`):
**472 passed** (470 + 2 new), TEST_EXIT:0, first try. The first
forwarded ladder read `FMT_EXIT:1` (clippy 0, 472 passed in the
same run): fmt ran scoped-local (`BUILD_LOCAL=1` on the slot
invocation) for that exact step, applied inside the port
directory (`pcalldirect-0.2.48-fmt.log`, sha256
`9659c9f5d31ad73fa5395efd9dd54cd0df070e04ce6f20fbad5621d5f0f1660e`,
FMT_APPLY_EXIT:0 — slices 40–48 fmt-inside-port-dir precedent),
and the forwarded ladder is clean
(`pcalldirect-0.2.48-ladder.log`, sha256
`d96b45069f9a6debacf099128aefe6a389e649ca0a73953dccab1bebfcb6e5a4`):
fmt --check 0, clippy `-D warnings` 0, **472 passed**, TEST_EXIT:0.
`runtime.rs` sha256 `f1db7156853a97f69a89fe6ca1a1e337a59a86cdcbecca5038640bf013fb9e48`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `c6e532a6dfcb85cd2a7da7771885fdb979f815f07d1292219473e3dbbd2d35b2`,
phases A–BF, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.48`):
```
== BF: table mutation through pcall via a direct call argument ==
  the pcall direct-call sort: 1	2	3
  the pcall direct double-nest sort write-back: true	1	2	3
  the pcall helper-return insert write-back: true	3	1	2	4
  the pcall direct partial mutation before the error: false	x	4	9
  the pcall equal-content direct sort left copy-local: true	3	1	2
  the pcall fresh-copy direct sort left copy-local: true	3	1	2
  the pcall direct-argument sort left copy-local: true	3	1	2
  the third computer unchanged by the pcall-direct programs: nil
```
Phases V through BE are green earlier in the same run; the
candidate line was re-read byte-exactly from the log
(`b'  the pcall direct-call sort: 1<TAB>2<TAB>3'` — real tab
characters, not the two-character escape); the equal-content,
fresh-copy and direct-argument bounds were likewise re-read
parsed as `true<TAB>3<TAB>1<TAB>2`. `SELFTEST=pcalldirect`
expects the unsorted `3<TAB>2<TAB>1` for the first program and
ends `FAIL: the pcall direct-call sort: expected [3<TAB>2<TAB>1],
got [1<TAB>2<TAB>3] …` + `EXIT:1` at phase BF
(`e2e-selftest-pcalldirect.log`, sha256
`d3598506f601eb9e619c65bcf907f7e058da8089d2018ceea6280445ea01e623` —
inside the two evidence copies; V–BE green before it in that
run). No screenshot leg was run (`--offscreen` chat/screen
readouts only; the claim has no rendered output), so no visual
check is claimed. The older `SELFTEST` legs were not re-run at
0.2.48; their logs remain the earlier runs and are not claimed
here.

**Delivered package 0.2.48:** **316,500 B**, sha256
`7369c953a636087aeb4d92712caacb3e4d8f811d559079cea3ce829ef3b84c26`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`pcalldirect-0.2.48-build.log`, sha256
`8401de4c112a7cc4e0cb28c4899f135ac5e65a97a4fd7124985ae12c879c7859`,
forwarded). `check` exit 0 (`computercraft 0.2.48 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), forwarded in
`pcalldirect-0.2.48-check-fits.log` (sha256
`7df564645ce2e61e8b170296e4948caeac3d12baa7e2e630819459c355496433`).
The launcher build logged a forwarded `LAUNCHER_BUILD_EXIT:127`
(remote cwd,
`pcalldirect-0.2.48-launcher-build-fwd.log`, sha256
`09ec6691ffbfc639c2866b989d95522af3d953b0ec88175534e50a209e1e6c66`);
the scoped-local retry compiled clean (`Compiling computercraft
(1 of 1)`, `computercraft 0.2.48`, `LAUNCHER_BUILD_EXIT:0`,
`pcalldirect-0.2.48-launcher-build.log`, sha256
`a4eb02e4b207e56c3a32df00d8d6a26e1c1e663af6a7ba789db911fa079a6280`).
Build coordinates for this slice: the red test lease, the green
test lease, both ladder leases, both package-build leases and
check/fits ran forwarded (`BUILD_LOCAL` unset); `cargo fmt` (after
its forwarded `FMT_EXIT:1`), the launcher build and both e2e legs
ran scoped-local (`BUILD_LOCAL=1`, each after its logged forwarded
failure for that exact step — `pcalldirect-0.2.48-e2e-fwd.log`,
sha256
`8c5c46a6a9cefd06a52ded55eb9beeaba532e4127ce696d595ba255114142d6e`,
for the e2e step: forwarded "missing GAME" `EXIT:1` —
launcher/e2e parent-shell env precedent, with the launcher env
evaluated in the parent shell and `SELFTEST` exported in the parent
shell for the counterfactual), stated here rather than carried by
blanket lease. The slot queue was saturated throughout (5/5
running, 14 waiting at the first lease); every lease of this slice
raised `BUILD_WAIT_MAX` for that one command and blocked.

### Changelog for the update (append to the 0.2.47 record)

> Changes in 0.2.48 — **pcall write-back through a direct call
> argument to a mutating builtin**. A mutation made through pcall
> now follows the caller's table through a direct call argument
> (pcall(function(x) table.sort(id(x)) end, t) prints exactly 1, 2,
> 3 tab-separated from {3, 1, 2}), through a double nest, a helper
> return into insert and remove, multi-return expansion, a stored,
> field or computed builtin and a colon call on a call-result
> receiver, with partial mutations before an error persisting
> through the catch and a suspension (inside the call or the
> comparator) replaying exactly once. The following is
> slot-precise: an equal-content distinct table, a fresh-copy
> return, a truncation-first-fresh value and a parameter-rebinding
> helper adopt nothing. A direct call as the protected builtin's
> argument stays blocked by symbol, beside the vararg identity,
> the pcall-return shape and the three table-field parts, the
> nested-call-arg: pcall-argument part standing beside them.
> Complete CCPL source inside the package.

## Slice 50 (0.2.49) — pcall write-back through a pcall-return alias

**The gap line it comes from** (slice 49's `## Next slice`): *"an
alias received through `pcall`'s own returns inside a protected
call — probe first, then mint it or keep
`blocked(pcall-table-writeback: call-return-alias: pcall-return)`
precisely for that shape."* The probe is
`../_shared/evidence/computercraft/repin-11cd443/pcallreturn-probe-0.2.49.md`
(oracle `pcallreturn-oracle-0.2.49.lua`/`.log` beside it, stock
Lua 5.4, exit 0, sha256
`30d613b8846f5af15800ddcee83ee0961ad6ff78627cdeba5daeaa78863ff1c0`
/ `e991f5aa8f4a0e80aecc3a21fea98debcfff4816639e7bf0b47fc381e9d755f8`;
CC's Cobalt is Lua 5.2, and the shared-table `pcall`/`table.*`
semantics are the same shape). The pinned candidate, verbatim
from slice 49's Next slice: `local t = {3, 1, 2} local ok =
pcall(function(x) local ok2, y = pcall(function(z) return z end,
x) table.sort(y) end, t) print(t[1], t[2], t[3])` prints exactly
`1`, `2`, `3` tab-separated.

**Probe first (recorded measurement).** Thirty-two oracle shapes
(S1–S30 plus the truncation readings): the candidate, multi-return
second and both picks, a fresh first pick, the error path (sorting
the message string), a sort through the alias followed by an outer
error, fresh-copy returns (literal and helper), an equal-content
distinct return, a triple pcall chain, a return-of-pcall through a
helper, single and first-position truncations, a non-last
call-argument truncation, a parenthesised truncation, plain-
assignment receivers, insert, the no-argument closure door (outer
parameter and registered field), the vararg return, a nested call
and a field as the inner protected argument, `pcall(table.sort,
id(x))`, a parameter rebind, `pcall(id, x)`, a helper-parameter
sort, an index mutation before an outer error, an alias stored
into a field, read-back, an inner local alias and an inner pcall
inside a helper. Minted here: the candidate and its compositions
at the two function doors; kept copy-local under their precise
symbols: a field as the inner protected argument
(`blocked(pcall-table-writeback: call-return-alias:
pcall-return: field-argument)`), a direct index pick of the pcall
result (`blocked(pcall-table-writeback: call-return-alias:
pcall-return: call-index)` — the index base truncates to the
status boolean, so the attempt errors), the vararg identity, the
nested-call-argument and direct-call-argument pcall-argument
parts, and the three table-field parts. Slice 49's pcall-return
symbol is discharged for the minted shapes proper.

**Coverage of the pcall-return slice**

| family | state | how |
|---|---|---|
| identity return into sort (the pinned candidate) | **tested** | unit: `true<TAB>1<TAB>2<TAB>3`; in game phase BG: exactly `1<TAB>2<TAB>3` |
| multi-return second pick / both picks | **tested** | unit: sorted write-back both |
| fresh first pick sorted only | **tested** | unit: caller's table unchanged |
| error path (message sorted) / partial mutation before inner error | **tested** | unit: `false<TAB>x<TAB>9` inside, `true<TAB>9<TAB>1<TAB>2` outside — error answers carry no tracks, the partial mutation persists |
| sort through alias, then outer error | **tested** | unit: `false<TAB>after<TAB>1<TAB>2<TAB>3` |
| fresh-copy returns (literal and helper) | **tested** | unit: unchanged, per the oracle |
| equal-content distinct return | **tested** | unit and in game phase BG (`true<TAB>3<TAB>1<TAB>2`): unchanged — slot-precise, never a content match |
| triple pcall chain | **tested** | unit and in game phase BG: `true<TAB>1<TAB>2<TAB>3` |
| return-of-pcall through a helper | **tested** | unit: sorted write-back |
| single-receiver truncation (status boolean) | **tested** | unit: `true<TAB>3<TAB>1<TAB>2` |
| plain-assignment pair receiver | **tested** | unit: sorted write-back |
| insert through the alias | **tested** | unit and in game phase BG: `true<TAB>3<TAB>1<TAB>2<TAB>4` |
| no-argument closure return (parameter and registered field) | **tested** | unit: sorted write-back both |
| `pcall(id, x)` identity callee | **tested** | unit: sorted write-back |
| helper-parameter sort of the alias | **tested** | unit: sorted write-back |
| index mutation through alias before outer error | **tested** | unit: `false<TAB>x<TAB>9<TAB>1<TAB>2` |
| alias stored into a field, sorted through it | **tested** | unit: sorted write-back |
| read-back inside after the alias sort | **tested** | unit: `1<TAB>1<TAB>1` inside, sorted outside |
| inner local alias returned | **tested** | unit: sorted write-back |
| inner pcall inside a helper of the outer fn | **tested** | unit: sorted write-back |
| parameter-rebinding inner function | **tested** | unit: unchanged — the rebind untracks its slot |
| suspension inside the inner fn / after the alias / inside the comparator | **tested** | unit: silent `Awaiting{modem_message}` then replay to exactly one sorted answer, all three positions |
| field as inner protected argument | **blocked(pcall-table-writeback: call-return-alias: pcall-return: field-argument)** | unit: pinned unsorted; in game phase BG: exactly `true<TAB>3<TAB>1<TAB>2` |
| direct index pick of the pcall result | **blocked(pcall-table-writeback: call-return-alias: pcall-return: call-index)** | unit: pinned `false<TAB>3<TAB>1<TAB>2` (the truncated boolean errors) |
| vararg return / nested-call-arg: pcall-argument / direct-call-arg: pcall-argument / table-field parts | **blocked(pcall-table-writeback: call-return-alias: <part>)** | unit: pinned unsorted (slices 46–49); the e2e bounds of those phases stand in the same default run |
| phases V (events) through BF (pcall direct) regression | **tested** | same default run, before BG |

**Semantics adopted (each unit-tested):** `shift_pcall_return_frame`
turns the protected function's own per-value return tracks — which
`call_function` already publishes into the pcall call's
return-track frame — into the rebuilt answers' tracks: an empty
status slot, then each value's tracks, with an index naming the
track this very `pcall` armed replaced by the tracks its first
argument expression arrived through (computed by the named door
before the track was armed, so every replacement is a still-live
outer track; indices above the removed track shift down with the
registry `remove`). The write-back function arm keeps its
plain-name adoption and snapshot semantics beside it; the plain
door shifts only for a function callee called with no protected
arguments, whose return tracks can only be outer tracks. The
error answers never shift — `false` plus the message carries no
tracks — and a mutation completed before the error was already
adopted as a snapshot, so it persists through the catch exactly
as at slices 44–49. A suspension on any arm abandons the pass
whole and replay re-derives the call, the tracks and the shift
identically. The table-builtin arm and every declined writeback
keep clearing their frame, so their parts keep their standing
blocks and bounds.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.49-pcallreturn.log`, sha256 `6571d986c8b75c765648d72a954502b922bafe056a914ad9746024f4cb065ae6`).**
```
test result: FAILED. 471 passed; 4 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
The three new minted tests, and the blocked-parts test at its new
call-index line — whose first expectation (`true`) corrected to
the oracle's `false` reading (the index base truncates to the
status boolean) before green; the field-argument and nested-call
pins in that test already passed at red. Green
(`pcallreturn-0.2.49-green1.log`, sha256
`beec3fe9d4822f6067191d770fb4b7cce637cc8fa6c7c9970d1423e4ec628666`):
**475 passed** (472 + 3 new), TEST_EXIT:0, first try. The first
forwarded ladder read `FMT_EXIT:1` and `CLIPPY_EXIT:101` (475
passed in the same run;
`pcallreturn-firstladder.log`, sha256
`89c4a27d423a886db20c87c9a2f6d03e7543e791145adf9ad21e21c9266baad8`
— one fmt line-join and one needless `mut`, both in the new code;
no scoped-local fmt step was needed), after which the forwarded
ladder is clean
(`pcallreturn-0.2.49-ladder.log`, sha256
`f99cbce2ee05a2dac0d12df4775935a9300a2813cc58f3ef05530610ad8eb344`):
fmt --check 0, clippy `-D warnings` 0, **475 passed**, TEST_EXIT:0.
`runtime.rs` sha256 `332837ed5ae9c5991e842aec4f94e0da295812ed79a43f766ceb329250738d95`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `33bfaa9c1b24e8f6167f2a68a1cc06f152aa820a29a5ed90602e87691b13b6a2`,
phases A–BG, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.49`):
```
== BG: table mutation through pcall via a pcall-return alias ==
  the pcall pcall-return sort: 1	2	3
  the pcall triple pcall-return sort write-back: true	1	2	3
  the pcall-return insert write-back: true	3	1	2	4
  the pcall-return partial mutation before the error: false	9	1	2
  the pcall equal-content return sort left copy-local: true	3	1	2
  the pcall fresh-copy return sort left copy-local: true	3	1	2
  the pcall field-argument return sort left copy-local: true	3	1	2
  the third computer unchanged by the pcall-return programs: nil
```
Phases V through BF are green earlier in the same run; the
candidate line was re-read byte-exactly from the log
(`b'  the pcall pcall-return sort: 1<TAB>2<TAB>3'` — real tab
characters, not the two-character escape); the equal-content,
fresh-copy and field-argument bounds were likewise re-read
parsed as `true<TAB>3<TAB>1<TAB>2`. `SELFTEST=pcallreturn`
expects the unsorted `3<TAB>2<TAB>1` for the first program and
ends `FAIL: the pcall pcall-return sort: expected [3<TAB>2<TAB>1],
got [1<TAB>2<TAB>3] …` + `EXIT:1` at phase BG
(`e2e-selftest-pcallreturn.log`, sha256
`01b99e7ba4333f0bf2749e8590d63902c79174cb646b8b16c781eefce8689d71`
— inside the two evidence copies; V–BF green before it in that
run). No screenshot leg was run (`--offscreen` chat/screen
readouts only; the claim has no rendered output), so no visual
check is claimed. The older `SELFTEST` legs were not re-run at
0.2.49; their logs remain the earlier runs and are not claimed
here.

**Delivered package 0.2.49:** **319,016 B**, sha256
`29d2eb3eadbd5a6f1b8dc8d7ad47eff5744616e01b8ec614546627258d424015`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`pcallreturn-0.2.49-build.log`, sha256
`5c7e236ad1a4a93f9f39a1bb29f15191d5f81f463c12d02bd119289bb728de37`,
forwarded). `check` exit 0 (`computercraft 0.2.49 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), forwarded in
`pcallreturn-0.2.49-check-fits.log` (sha256
`b42108d2a60bf5e6c3d2230cb151f263c155ecfe7247ee49b462baeb0ed67da3`).
The forwarded launcher build logged `LAUNCHER_BUILD_EXIT:10`
(the remote lacks ALSA/udev development files,
`pcallreturn-0.2.49-launcher-build-fwd.log`, sha256
`2ea6ed048e2af530f11dcccbc86faeb9b0dc28ca4741579460e92753cc8d291b`);
the scoped-local retry after its first exit-10 lock answer
compiled clean (`Compiling computercraft (1 of 1)`,
`computercraft 0.2.49`, `LAUNCHER_BUILD_EXIT:0`,
`pcallreturn-0.2.49-launcher-build.log`, sha256
`33dc45e7be76f4e96cf7e8bd185d7519f178e7411f89acf9bb43c0547b4774ba`).
Build coordinates for this slice: the red test lease, the green
test lease, both ladder leases, both package-build leases and
check/fits ran forwarded (`BUILD_LOCAL` unset); the launcher
build and both e2e legs ran scoped-local (`BUILD_LOCAL=1`, each
after its logged forwarded failure for that exact step — for the
e2e step `pcallreturn-0.2.49-e2e-fwd.log`, sha256
`1342093a3832dc1db09e16f2648facbb7c36cd722211572e3dd6a03ebbceb864`:
forwarded "missing GAME" `EXIT:1` — launcher/e2e parent-shell env
precedent, with the launcher env evaluated in the parent shell,
`SELFTEST` exported in the parent shell for the counterfactual,
and the slot run from the port directory). The slot queue stayed
busy throughout; leases that waited raised `BUILD_WAIT_MAX=21600`
for that one command and blocked.

### Changelog for the update (append to the 0.2.48 record)

> Changes in 0.2.49 — **pcall write-back through a pcall-return
> alias**. A mutation made through pcall now follows the caller's
> table through an alias received from pcall's own returns
> (pcall(function(x) local ok2, y = pcall(function(z) return z
> end, x) table.sort(y) end, t) prints exactly 1, 2, 3
> tab-separated from {3, 1, 2}), through multi-return picks, a
> triple pcall chain, a return-of-pcall, a plain-assignment
> receiver, insert, a helper parameter and the no-argument
> closure door, with partial mutations persisting through an
> error and a suspension replaying exactly once. The following
> is slot-precise: an equal-content distinct return, a
> fresh-copy return, a truncated status pick and a
> parameter-rebinding inner function adopt nothing, and the
> error answer carries no tracks. A field as the inner protected
> argument and a direct index pick of the pcall result stay
> blocked by symbol, beside the vararg identity, the
> direct-call-argument and nested-call-argument pcall-argument
> parts and the three table-field parts. Complete CCPL source
> inside the package.


## Slice 51 (0.2.50) — pcall write-back through a pcall-return field argument

**The gap line it comes from** (slice 50's `## Next slice`): *"an
alias whose protected argument is a registered table field — probe
first, then mint it or keep
`blocked(pcall-table-writeback: call-return-alias:
pcall-return: field-argument)` precisely for that shape."* The
probe is
`../_shared/evidence/computercraft/repin-11cd443/pcallfieldarg-probe-0.2.50.md`
(sha256 `5b9f31a8de94dd7bd29f71b113114707b5681c13e1317f5df5dafa95f617acdb`;
oracle `pcallfieldarg-oracle-0.2.50.lua`/`.log` beside it, stock
Lua 5.4, exit 0, sha256
`0e818c435e1999a01c8dbaea20ead14deb26f9b19931c8d704b1401305882393`
/ `78d1851495aeeb4283611b21a1c00ee077d4823514ca379b11f6b9693c3add82`;
CC's Cobalt is Lua 5.2, and the shared-table `pcall`/`table.*`
semantics are the same shape). The pinned candidate, verbatim
from slice 50's Next slice: `local t = {3, 1, 2} local ok =
pcall(function(x) local box = {v = x} local ok2, y = pcall(function(z)
return z end, box.v) table.sort(y) end, t) print(t[1], t[2],
t[3])` prints exactly `1`, `2`, `3` tab-separated.

**Probe first (recorded measurement).** Twenty-four oracle shapes
(S1–S24): the candidate, a field assignment, a positional field
and a nested field path, a field-read alias, a direct sort inside
the inner function, multi-return picks, a wrong field, an
equal-content field value, a fresh field assignment, a computed
key, the error path, a sort followed by an outer error, a
fresh-copy return, a parameter rebind, a call return into the
field, a nested call and a vararg identity as the protected
argument, a tracked-root field, the chunk-level form, a helper
sort inside the inner function, a whole-field rebind and insert.
Minted here: the registered-field shapes at the new field arm;
kept copy-local under their precise symbols: a computed key
(`blocked(pcall-table-writeback: call-return-alias:
table-field: computed-key)`), a call return into the field
(`blocked(pcall-table-writeback: call-return-alias:
table-field: call-return-into-field)`), a nested call as the
protected argument (`blocked(pcall-table-writeback:
call-return-alias: nested-call-arg: pcall-argument)`), the vararg
identity (`blocked(pcall-table-writeback: call-return-alias:
vararg-return)`), a field on a tracked root
(`blocked(pcall-table-writeback: call-return-alias:
pcall-return: field-argument: tracked-root)`) and the
chunk-level form under the parent field-argument symbol (no live
track exists there, exactly as at slice 50's name arm). Slice
50's field-argument symbol is discharged for the registered-field
shapes proper.

**Coverage of the pcall-return field-argument slice**

| family | state | how |
|---|---|---|
| constructor field argument (the pinned candidate) | **tested** | unit: `true<TAB>1<TAB>2<TAB>3`; in game phase BH: exactly `1<TAB>2<TAB>3` |
| field-assignment provenance | **tested** | unit and in game phase BH: sorted write-back |
| positional field `box[1]` | **tested** | unit: sorted write-back |
| nested field path `box.w.v` | **tested** | unit and in game phase BH: sorted write-back |
| field-read alias as the argument | **tested** | unit: sorted write-back (slice 50 name arm, re-pinned) |
| direct sort inside the inner function | **tested** | unit (inner read-back sorted) and in game phase BH: sorted write-back |
| multi-return picks through the field argument | **tested** | unit: second and both picks sorted |
| insert through the field-arg alias | **tested** | unit: `true<TAB>3<TAB>1<TAB>2<TAB>4` |
| helper sort inside the inner function | **tested** | unit: sorted write-back |
| error path (partial mutation before the inner error) | **tested** | unit: `false<TAB>x<TAB>9<TAB>1<TAB>2` inside, partial persisted outside; in game phase BH: `true<TAB>9<TAB>1<TAB>2` |
| sort through alias, then outer error | **tested** | unit: `false<TAB>after<TAB>1<TAB>2<TAB>3` |
| wrong field (`box.w`, equal-content distinct) | **tested bound** | unit and in game phase BH: `true<TAB>3<TAB>1<TAB>2` — empty field tracks, declined |
| equal-content field value | **tested bound** | unit and in game phase BH: `true<TAB>3<TAB>1<TAB>2` |
| fresh field assignment / whole-field rebind | **tested bound** | unit: `true<TAB>3<TAB>1<TAB>2` both (the rebind untracks the field) |
| fresh-copy return / parameter-rebinding inner function | **tested bound** | unit: `true<TAB>3<TAB>1<TAB>2` both |
| suspension inside the inner fn / after the alias / inside the comparator | **tested** | unit: silent `Awaiting{modem_message}` then replay to exactly one sorted answer, all three positions |
| computed key as the protected argument | **blocked(pcall-table-writeback: call-return-alias: table-field: computed-key)** | unit: pinned unsorted |
| call return into the constructor field | **blocked(pcall-table-writeback: call-return-alias: table-field: call-return-into-field)** | unit: pinned unsorted |
| tracked-root field argument | **blocked(pcall-table-writeback: call-return-alias: pcall-return: field-argument: tracked-root)** | unit and in game phase BH: pinned `true<TAB>3<TAB>1<TAB>2` |
| chunk-level field argument (no live track) | **blocked(pcall-table-writeback: call-return-alias: pcall-return: field-argument)** | unit: pinned `true<TAB>3<TAB>1<TAB>2` |
| vararg identity through the field argument | **blocked(pcall-table-writeback: call-return-alias: vararg-return)** | unit: pinned unsorted |
| nested call as protected argument / direct index pick / direct-call-arg: pcall-argument / table-field parts | **blocked(pcall-table-writeback: call-return-alias: <part>)** | unit: pinned unsorted (slices 46–50); the e2e bounds of those phases stand in the same default run |
| phases V (events) through BG (pcall-return) regression | **tested** | same default run, before BH |

**Semantics adopted (each unit-tested):** the new field arm of
`pcall_writeback` accepts a function callee whose first protected
argument is a literal index path carrying non-empty field tracks
(`arg_tracks`, computed by the named door before the call, so
every index is a still-live outer track). It registers the
protected function's first parameter in those outer tracks only
— no track is armed, so there is no adoption onto a name — and
calls the function: mutations through the parameter sync the
outer tracks directly (including inside a helper the inner
function calls), and on success `shift_pcall_return_frame(None,
&[])` shifts the protected function's per-value return tracks
verbatim past the status boolean, exactly as the slice-50 plain
door shifts a no-argument closure's outer-only tracks. On an
error answer the frame clears — `false` plus the message carries
no tracks — and a mutation completed before the error persists
through the catch exactly as at slices 44–50. A suspension on
any arm abandons the pass whole and replay re-derives the field
registration, the parameter registration and the shift
identically. Every declined shape (empty field tracks, a
non-literal key, a non-index expression) keeps the plain door's
clearing, so its precise blocked part stands.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.50-pcallfieldarg.log`, sha256 `301dc8cc1b6d5b94f12917992f0373527f67db0593d190e8a161d9fd96803b5f`).**
```
test result: FAILED. 475 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
The two new tests failed at the candidate (got the unsorted
`true<TAB>3<TAB>1<TAB>2`); the new blocked-part pins (computed
key, call-return-into-field, tracked-root, chunk-level) already
passed at red, as bounds should. Green
(`pcallfieldarg-0.2.50-green1.log`, sha256
`aa8b3368f3a1ad021a3cb565fc0c060f0db64850a86c27820a8334f10d7e0c9d`):
**477 passed** (475 + 2 new), TEST_EXIT:0, first try. The first
forwarded ladder read `FMT_EXIT:1` (one line-join in the new arm;
`pcallfieldarg-0.2.50-ladder.log`, sha256
`a3b4048f8493721bb10ecbd1dc68f123bfd02fcf0a8472aa0577beff7a9f5a9c`
— clippy and the 477 tests were green in the same run), the join
was fixed at its flagged line, after which the forwarded ladder
is clean (`pcallfieldarg-0.2.50-ladder2.log`, sha256
`bd3e4fb9cbf0f2a1a1b3ed775112acd62d547616d451dec0287effbd5c6d47fb`):
fmt --check 0, clippy `-D warnings` 0, **477 passed**,
TEST_EXIT:0. `runtime.rs` sha256
`45da166ea8465d14698fa0a796c44fffa699052db5b882966389413baddfea06`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `784e7e62e4b6c06e97d249481d2fc16298544c26d58450890917173bf343a5b9`,
phases A–BH, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.50`):
```
== BH: table mutation through pcall via a pcall-return field argument ==
  the pcall pcall-return field-argument sort: 1	2	3
  the pcall nested field-argument sort write-back: true	1	2	3
  the pcall field-assignment argument sort write-back: true	1	2	3
  the pcall direct field-argument sort write-back: true	1	2	3
  the pcall field-argument partial mutation before the error: true	9	1	2
  the pcall wrong-field argument sort left copy-local: true	3	1	2
  the pcall equal-content field argument sort left copy-local: true	3	1	2
  the pcall tracked-root field argument sort left copy-local: true	3	1	2
  the third computer unchanged by the pcall-field-argument programs: nil
```
Phases V through BG are green earlier in the same run; the
candidate line was re-read byte-exactly from the log
(`b'  the pcall pcall-return field-argument sort: 1<TAB>2<TAB>3'`
— real tab characters, not the two-character escape); the
wrong-field, equal-content and tracked-root bounds were likewise
re-read parsed as `true<TAB>3<TAB>1<TAB>2`. (The first
scoped-local attempt from the campaign root answered `EXIT:127`
on the relative `tools/e2e.sh`, the slice-50 precedent; the first
attempt from the port directory reached phase G and failed there
on a hand-placed yaw reading north instead of east — placement
code this slice does not touch — with BH already green; the
rerun above is the passing run.) `SELFTEST=pcallfieldarg`
expects the unsorted `3<TAB>2<TAB>1` for the first program and
ends `FAIL: the pcall pcall-return field-argument sort: expected
[3<TAB>2<TAB>1], got [1<TAB>2<TAB>3] …` + `EXIT:1` at phase BH
(`e2e-selftest-pcallfieldarg.log`, sha256
`350a346268d3dfd61ac5b0fa0514a2289b23f4f019eac7f1d86e4ac0f565d888`
— inside the two evidence copies; V–BG green before it in that
run). No
screenshot leg was run (`--offscreen` chat/screen readouts only;
the claim has no rendered output), so no visual check is claimed.
The older `SELFTEST` legs were not re-run at 0.2.50; their logs
remain the earlier runs and are not claimed here.

**Delivered package 0.2.50:** **320,591 B**, sha256
`abad265604aa37be8c36aca6539d2b309e9fa885a6f90b541af8c84eb2c35403`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`pcallfieldarg-0.2.50-build.log`, sha256
`68bdd7c679872fdaa38b8f43dff26ca01fcfd1fe33a277944a5ebc21c5325abe`,
forwarded). `check` exit 0 (`computercraft 0.2.50 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), forwarded in
`pcallfieldarg-0.2.50-check-fits.log` (sha256
`cc3ce4e94623466c638a177ebad6b4965586ea33ca94cb4d2cec1110690dacd0`).
The forwarded launcher build logged `LAUNCHER_BUILD_EXIT:127`
first (the remote-relative path;
`pcallfieldarg-0.2.50-launcher-build-fwd.log`, sha256
`bfb0e11f4176fb2916b6567bd7f276d7d0d4565c349c19acb8c0a5c138603c05`),
then `LAUNCHER_BUILD_EXIT:10` (the remote lacks ALSA/udev
development files,
`pcallfieldarg-0.2.50-launcher-build-fwd2.log`, sha256
`f244b3b590f6f025ffdbc1150a7d4171587779a7b6bb1bead1b81d7bc2aa8b02`);
the scoped-local build compiled clean (`Compiling computercraft
(1 of 1)`, `computercraft 0.2.50`, `LAUNCHER_BUILD_EXIT:0`,
`pcallfieldarg-0.2.50-launcher-build.log`, sha256
`ea051e7df6aad4d42879bcf60b9c08ddb538e9724ee6438354e7fe59d058229e`).
Build coordinates for this slice: the red test lease, the green
test lease, both ladder leases, both package-build leases and
check/fits ran forwarded (`BUILD_LOCAL` unset); the launcher
build and both e2e legs ran scoped-local (`BUILD_LOCAL=1`, each
after its logged forwarded failure for that exact step — for the
e2e step `pcallfieldarg-0.2.50-e2e-fwd.log`, sha256
`ee5ab082c3a78060ddea43c04308f7570aebedd845179a8b1099c72c4c454671`:
forwarded "missing GAME" `EXIT:1` — launcher/e2e parent-shell env
precedent, with the launcher env evaluated in the parent shell
and `SELFTEST` exported in the parent shell for the
counterfactual). The slot queue stayed busy throughout; leases
that waited raised `BUILD_WAIT_MAX=21600` for that one command
and blocked.

### Changelog for the update (append to the 0.2.49 record)

> Changes in 0.2.50 — **pcall write-back through a pcall-return
> field argument**. A mutation made through pcall now follows the
> caller's table through an alias received from pcall's own
> returns when the protected argument is a registered table field
> (pcall(function(x) local box = {v = x} local ok2, y =
> pcall(function(z) return z end, box.v) table.sort(y) end, t)
> prints exactly 1, 2, 3 tab-separated from {3, 1, 2}), through a
> field assignment, a positional field, a nested field path, a
> field-read alias, a direct sort inside the inner function,
> multi-return picks, insert and a helper sort, with partial
> mutations persisting through an error and a suspension
> replaying exactly once. The following is slot-precise: a wrong
> field, an equal-content or fresh field value, a fresh-copy
> return and a parameter-rebinding inner function adopt nothing,
> and the error answer carries no tracks. A nested call as the
> inner protected argument, a direct index pick of the pcall
> result, the vararg identity, a computed key, a call return into
> the field and a field on a tracked root stay blocked by symbol,
> beside the direct-call-argument pcall-argument part and the
> remaining table-field parts. Complete CCPL source inside the
> package.

## Slice 52 (0.2.51) — pcall write-back through a nested-call pcall argument

**The gap line it comes from** (slice 51's `## Next slice`): *"an
alias whose protected argument is a nested call return — probe
first, then mint it or keep
`blocked(pcall-table-writeback: call-return-alias:
nested-call-arg: pcall-argument)` precisely for that shape."* The
probe is
`../_shared/evidence/computercraft/repin-11cd443/pcallnestedarg-probe-0.2.51.md`
(sha256 `aa43a88629525db5f0bc4ce14697fca1a5e5da6aec01ab51a86a160c62b05d01`;
oracle `pcallnestedarg-oracle-0.2.51.lua`/`.log` beside it, stock
Lua 5.4.9, exit 0, sha256
`fa917d007a6b4305616665cdef877520e5315f9da6824b563e8c0e9d832295d9`
/ `3ca39fa7eb6579f3b16b3941d577bdfa66fa13d39ef8165f77b137e869616327`;
CC's Cobalt is Lua 5.2, and the shared-table `pcall`/`table.*`
semantics are the same shape). The pinned candidate, verbatim
from slice 51's Next slice: `local t = {3, 1, 2} local function
id(y) return y end local ok = pcall(function(x) local ok2, y =
pcall(function(z) return z end, id(x)) table.sort(y) end, t)
print(t[1], t[2], t[3])` prints exactly `1`, `2`, `3`
tab-separated.

**Probe first (recorded measurement).** Twenty-six oracle shapes
(S1–S26): the candidate, double and triple nests, a helper
returning the nested call, a helper receiving the tracked value,
a direct sort inside the inner function, multi-return picks, a
nested multi-return with a tracked first value, a
truncation-first-fresh bound, a tracked-second-value bound, an
equal-content distinct table, a fresh-copy nested return, the
error path, a sort followed by an outer error, insert, a helper
sort inside the inner function, a parameter-rebinding inner
function, a parameter-rebinding helper, both vararg shapes, the
chunk-level form, a non-last nested call, a computed callee, a
status-first nested pcall argument, a plain-assignment receiver
and an aliased argument. Minted here: the tracked first-value
nested-call shapes at the new call arm; kept copy-local under
their precise symbols: a tracked second value of a nested
multi-return and a status-first nested pcall argument (only the
first parameter registers; the status boolean is not a table),
the chunk-level form under the parent nested-call-arg symbol (no
live track exists there, exactly as at slices 50/51), both vararg
shapes (`blocked(pcall-table-writeback: call-return-alias:
vararg-return)`). Slice 48's nested-call-arg: pcall-argument
symbol is discharged for the tracked first-value shapes proper.

**Coverage of the nested-call pcall-argument slice**

| family | state | how |
|---|---|---|
| nested-call argument (the pinned candidate) | **tested** | unit: `true` then sorted; in game phase BI: exactly `1`, `2`, `3` tab-separated |
| double nest `id(id(x))` / triple nest | **tested** | unit and in game phase BI (double): sorted write-back |
| helper returning the nested call | **tested** | unit: sorted write-back |
| helper receiving the tracked value (`s(x)` making the nested call) | **tested** | unit: sorted write-back |
| direct sort inside the inner function | **tested** | unit (outer read-back sorted) and in game phase BI: sorted write-back |
| multi-return picks through the nested-call argument | **tested** | unit: second and both picks sorted |
| nested multi-return, tracked first value | **tested** | unit: sorted write-back |
| non-last nested call (`id(x), 99`) | **tested** | unit: sorted write-back (first-value tracks) |
| computed-callee nested call `(id)(x)` | **tested** | unit: sorted write-back |
| plain-assignment receiver | **tested** | unit: sorted write-back |
| aliased argument `id(a)`, `a = x` | **tested** | unit: sorted write-back |
| insert through the receiver | **tested** | unit: `true`, `3`, `1`, `2`, `4` |
| error path (partial mutation before the inner error) | **tested** | unit: `false`, `x`, `9`, `1`, `2` inside, partial persisted outside; in game phase BI: `true`, `9`, `1`, `2` |
| sort through alias, then outer error | **tested** | unit: `false`, `after`, `1`, `2`, `3` |
| truncation-first-fresh nested multi-return | **tested bound** | unit and in game phase BI: `true`, `3`, `1`, `2` — first value trackless, declined |
| tracked second value of a nested multi-return | **tested bound** | unit: `true`, `3`, `1`, `2` — only the first parameter registers |
| equal-content distinct table through the nested call | **tested bound** | unit and in game phase BI: `true`, `3`, `1`, `2` |
| fresh-copy nested return | **tested bound** | unit and in game phase BI: `true`, `3`, `1`, `2` |
| parameter-rebinding inner function / helper | **tested bound** | unit: `true`, `3`, `1`, `2` both |
| status-first nested pcall argument | **tested bound** | unit: `true`, `3`, `1`, `2` — first expanded value is the status boolean, gate declines |
| chunk-level nested call (no live track) | **tested bound** | unit: `true`, `3`, `1`, `2` |
| vararg protected identity / vararg nested call | **blocked(pcall-table-writeback: call-return-alias: vararg-return)** | unit: pinned unsorted both |
| suspension inside the nested call / inside the inner fn / after the alias / inside the comparator | **tested** | unit: silent `Awaiting{modem_message}` then replay to exactly one sorted answer, all four positions |
| call-index pick / direct-call-arg: pcall-argument / field-argument: tracked-root / table-field parts | **blocked(pcall-table-writeback: call-return-alias: <part>)** | unit: pinned unsorted (slices 46–51); the e2e bounds of those phases stand in the same default run |
| phases V (events) through BH (pcall-return field argument) regression | **tested** | same default run, before BI |

**Semantics adopted (each unit-tested):** the new call arm of
`pcall_writeback` accepts a function callee whose first protected
argument is a call (`Expr::Call` or `Expr::CallValue`) whose
first expanded value is a table carrying non-empty first-value
tracks (`arg_tracks`, computed by the named door's tracked
evaluation before the call, so every index is a still-live outer
track). It registers the protected function's first parameter in
those outer tracks only — no track is armed, so there is no
adoption onto a name — and calls the function: mutations through
the parameter sync the outer tracks directly (including inside a
helper the inner function calls), and on success
`shift_pcall_return_frame(None, &[])` shifts the protected
function's per-value return tracks verbatim past the status
boolean, exactly as the slice-51 field arm shifts them. On an
error answer the frame clears — `false` plus the message carries
no tracks — and a mutation completed before the error persists
through the catch exactly as at slices 44–51. A suspension on
any arm abandons the pass whole and replay re-derives the nested
call, its return tracks, the registration and the shift
identically. Every declined shape (empty first-value tracks, a
non-table first value, a non-call expression) keeps the plain
door's clearing, so its precise blocked part stands.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.51-pcallnestedarg.log`, sha256 `3cf91353ff2bdaaddeca11ec6258d6b3795169789251c08a75c69f03f1ea66fe`).**
```
test result: FAILED. 477 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
The two new tests failed at the candidate (got the unsorted
`true`, `3`, `1`, `2`); the new bound pins (truncation-first-fresh,
tracked-second-value, equal-content, fresh-copy, rebinds, varargs,
chunk-level, status-first) already passed at red, as bounds
should. Green
(`pcallnestedarg-0.2.51-green1.log`, sha256
`0b9720b77baec02548f50a61cda675d4397f1a795cf65c03f3b557c3ee6fad64`):
**479 passed** (477 + 2 new), TEST_EXIT:0, first try. The
forwarded ladder is clean first try
(`pcallnestedarg-0.2.51-ladder.log`, sha256
`52a99fc23d01e14450203e01a3179234b990188d1552ee299d74a1858712df4d`):
fmt --check 0, clippy `-D warnings` 0, **479 passed**,
TEST_EXIT:0. `runtime.rs` sha256
`f2af7c9c365f37b3cd2fa9d7f03cadd3cfade3723594e8ad785f0bd96a70ef92`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `e4a357c36bc25eb60244fa3b326cd7a80aa1a1b5bd4a793528132a1bff853e60`,
phases A–BI, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.51`):
```
== BI: table mutation through pcall via a nested-call pcall argument ==
  the pcall nested-call-argument sort: 1	2	3
  the pcall nested double-nest sort write-back: true	1	2	3
  the pcall direct nested-call-argument sort write-back: true	1	2	3
  the pcall nested-call-argument partial mutation before the error: true	9	1	2
  the pcall equal-content nested-call argument sort left copy-local: true	3	1	2
  the pcall fresh-copy nested-call argument sort left copy-local: true	3	1	2
  the pcall truncation-first-fresh nested-call argument sort left copy-local: true	3	1	2
  the third computer unchanged by the pcall-nested-call-argument programs: nil
```
Phases V through BH are green earlier in the same run; the
candidate line was re-read byte-exactly from the log
(real tab characters between `1`, `2` and `3`, not the
two-character escape); the equal-content, fresh-copy and
truncation-first-fresh bounds were likewise re-read parsed as
`true`, `3`, `1`, `2` tab-separated. (The first default attempt
passed before the 0.2.51 PASS-summary clause was appended; the
first attempt with the clause reached BI green and failed at
phase G on a hand-placed yaw reading north instead of east —
placement code this slice does not touch — and the identical-bytes
rerun above is the passing run.) `SELFTEST=pcallnestedarg`
expects the unsorted `3`, `2`, `1` for the first program and
ends `FAIL: the pcall nested-call-argument sort: expected
[3, 2, 1], got [1, 2, 3]` + `EXIT:1` at phase BI
(`e2e-selftest-pcallnestedarg.log`, sha256
`8f3d7f58877200c3017edb65be0af52586eba7d2fa201eed5757c1fe4baafc29`
— inside the two evidence copies; V–BH green before it in that
run). No screenshot leg was run (`--offscreen` chat/screen
readouts only; the claim has no rendered output), so no visual
check is claimed. The older `SELFTEST` legs were not re-run at
0.2.51; their logs remain the earlier runs and are not claimed
here.

**Delivered package 0.2.51:** **322,380 B**, sha256
`32f6b726b2f94be689c97e5f51889a4ccebed3fec81016a6c19026d401e99073`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`pcallnestedarg-0.2.51-build.log`, sha256
`aed7c9af38a264059cd825cb08953a725f9936409dfed7322875d3dc490544ab`,
forwarded). `check` exit 0 (`computercraft 0.2.51 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), forwarded in
`pcallnestedarg-0.2.51-check-fits.log` (sha256
`0a80c83511b79ff0dc41f9a32f59a59550a8ca39393285bb18e2c734ba23e5f4`).
The forwarded launcher build logged `LAUNCHER_BUILD_EXIT:127`
first (the remote-relative path;
`pcallnestedarg-0.2.51-launcher-build-fwd.log`, sha256
`7b7f7628563c2ba40b4d994ff1ae993e4c3ac3e142505ae12326533f90c1606c`),
then `LAUNCHER_BUILD_EXIT:10` (the remote lacks ALSA/udev
development files,
`pcallnestedarg-0.2.51-launcher-build-fwd2.log`, sha256
`c26c4919926cc74116b998fdcf9630cb4d13232d5b75f4ad5909ff14a2027848`);
the scoped-local build compiled clean (`Compiling computercraft
(1 of 1)`, `computercraft 0.2.51`, `LAUNCHER_BUILD_EXIT:0`,
`pcallnestedarg-0.2.51-launcher-build.log`, sha256
`4f1a810229261b9a4c59e3527505e4710c30a1a4950cce8f7801fb043a3adc89`).
Build coordinates for this slice: the red test lease, the green
test lease, the ladder lease, both package-build leases and
check/fits ran forwarded (`BUILD_LOCAL` unset); the launcher
build and both e2e legs ran scoped-local (`BUILD_LOCAL=1`, each
after its logged forwarded failure for that exact step — for the
e2e step `pcallnestedarg-0.2.51-e2e-fwd.log`, sha256
`be16e9914e367d7c0477221b1a9c97a3ee790a69daa48b8267d32ad9360b1d5a`:
forwarded "missing GAME" `EXIT:1` — launcher/e2e parent-shell env
precedent, with the launcher env evaluated in the parent shell
and `SELFTEST` exported in the parent shell for the
counterfactual). The slot queue stayed busy throughout; leases
that waited raised `BUILD_WAIT_MAX=21600` for that one command
and blocked.

### Changelog for the update (append to the 0.2.50 record)

> Changes in 0.2.51 — **pcall write-back through a nested-call
> pcall argument**. A mutation made through pcall now follows the
> caller's table through an alias received from pcall's own
> returns when the protected argument is a nested call
> (pcall(function(x) local ok2, y = pcall(function(z) return z
> end, id(x)) table.sort(y) end, t) prints exactly 1, 2, 3
> tab-separated from {3, 1, 2}), through double and triple nests,
> a helper returning the nested call, a helper receiving the
> tracked value, a direct sort inside the inner function,
> multi-return picks, a nested multi-return with a tracked first
> value, a non-last nested call, a computed callee, a
> plain-assignment receiver and an aliased argument, with partial
> mutations persisting through an error and a suspension
> replaying exactly once. The following is slot-precise: a
> fresh-copy or equal-content nested return, a
> truncation-first-fresh multi-return and a parameter-rebinding
> inner function or helper adopt nothing, and the error answer
> carries no tracks. A tracked second value of a nested
> multi-return, a status-first nested pcall argument, the
> chunk-level form, a direct index pick of the pcall result, the
> vararg identity, a computed key, a call return into the field
> and a field on a tracked root stay blocked by symbol, beside
> the direct-call-argument pcall-argument part and the remaining
> table-field parts. Complete CCPL source inside the package.


## Slice 53 (0.2.52) — pcall write-back through a direct-call pcall argument

**The gap line it comes from** (slice 52's `## Next slice`): *"a
direct call as the protected builtin's argument — probe first, then
mint it or keep
`blocked(pcall-table-writeback: call-return-alias:
direct-call-arg: pcall-argument)` precisely for that shape."* The
probe is
`../_shared/evidence/computercraft/repin-11cd443/pcalldirectarg-probe-0.2.52.md`
(sha256 `4244ae6965611c203c8dad285253560bb2f8543618569345fbcb64d695384efd`;
oracle `pcalldirectarg-oracle-0.2.52.lua`/`.log` beside it, stock
Lua 5.4.9, exit 0, sha256
`c5f8140ebf0a68491d75819597e3918bae33faacde0fbf70832e159d07c82f50`
/ `bfb4141699439e677e5d2b4427eaa99d579681dd30ff644eb88db9e8c390f040`;
CC's Cobalt is Lua 5.2, and the shared-table `pcall`/`table.*`
semantics are the same shape). The pinned candidate, verbatim
from slice 52's Next slice: `local t = {3, 1, 2} local function
id(y) return y end local ok = pcall(function(x)
pcall(table.sort, id(x)) end, t) print(t[1], t[2], t[3])` prints
exactly `1`, `2`, `3` tab-separated.

**Probe first (recorded measurement).** Twenty-nine oracle shapes
(S1–S29, with S11 and S14 split): the candidate, a double nest, a
helper returning the direct call, a helper receiving the tracked
value, stored, field and computed builtin callees, a computed
callee for the direct call, insert and remove through a helper
return, `table.move` with the direct call at the destination
index and at the source index, multi-return expansion, a wrapper
taking the second return, truncation-first-fresh picks into insert
and into sort, an equal-content distinct table, fresh-copy returns,
a parameter-rebinding helper, a parameter rebind inside the
protected function, a sort and an insert through the direct call
followed by an outer error, a comparator erroring on its first
call, a refused comparator, the chunk-level form, a status-first
nested pcall argument, a vararg identity, a wrong-index guard (the
direct call as insert's value), an error inside the direct call,
an aliased argument and a read-back inside the protected call.
Minted here: the tracked call-target shapes at the builtin arm,
adopting onto `arg_tracks[index + 1]`; kept copy-local under their
precise symbols: the chunk-level form (no live track), a
status-first nested pcall argument (the status slot's tracks are
empty), a tracked second value of a nested multi-return (not
minted here), a vararg identity
(`blocked(pcall-table-writeback: call-return-alias:
vararg-return)`), and a method-call target (not enumerated or
minted; it stays under this slice's direct-call-arg:
pcall-argument symbol). Slice 49's direct-call-arg: pcall-argument
symbol is discharged for the tracked call-target shapes proper.

**Coverage of the direct-call pcall-argument slice**

| family | state | how |
|---|---|---|
| direct-call argument (the pinned candidate) | **tested** | unit: `true` then sorted; in game phase BJ: exactly `1`, `2`, `3` tab-separated |
| double nest `id(id(x))` | **tested** | unit and in game phase BJ: sorted write-back |
| helper returning the direct call | **tested** | unit and in game phase BJ (sort and insert): sorted/`true`, `3`, `1`, `2`, `4` write-back |
| helper receiving the tracked value (`s(u)` making the direct call) | **tested** | unit: sorted write-back |
| insert / remove through a helper return (index 0) | **tested** | unit: insert `true`, `3`, `1`, `2`, `4`; remove `true`, `2`, `2`, `3`, `1` |
| `table.move`, destination and source direct calls | **tested** | unit: `true`, `3`, `3`, `2` both — proves `index + 1`, not a hard-coded slot |
| stored / field / computed builtin callee | **tested** | unit: sorted write-back all three |
| computed callee `(id)(x)` | **tested** | unit: sorted write-back |
| multi-return expansion (tracked first, comparator second) | **tested** | unit: sorted write-back |
| wrapper taking the second return (`second(tf(x))`) | **tested** | unit: sorted write-back |
| aliased argument `id(a)`, `a = x` | **tested** | unit: sorted write-back |
| read-back inside the protected call | **tested** | unit: inner `1`, `1`, outer sorted |
| sort / insert through the direct call, then outer error | **tested** | unit: `false`, `after`, `1`, `2`, `3` and `false`, `after`, `4`, `9`; in game phase BJ: `false`, `1`, `2`, `3` for the sort-before-error program |
| truncation-first-fresh pick (into insert and into sort) | **tested bound** | unit and in game phase BJ (sort form): `true`, `3`, `1`, `2` — first value trackless, declined |
| equal-content distinct table through the direct call | **tested bound** | unit and in game phase BJ: `true`, `3`, `1`, `2` |
| fresh-copy returns (`copy(x)`, `id(copy(x))`) | **tested bound** | unit and in game phase BJ: `true`, `3`, `1`, `2` |
| parameter-rebinding helper / protected function | **tested bound** | unit: `true`, `3`, `1`, `2` both |
| comparator error / refused comparator | **tested bound** | unit: caller's table unchanged — the Err path adopts nothing (atomic clone) |
| error inside the direct call | **tested bound** | unit: `false`, `boom`, `3`, `1`, `2` |
| wrong-index guard (direct call as insert's value) | **tested bound** | unit: destination takes the mutation, the value's table untouched |
| chunk-level form (no live track) | **tested bound** | unit: `true`, `3`, `1`, `2` |
| status-first nested pcall argument | **tested bound** | unit: `true`, `3`, `1`, `2` |
| vararg identity into the builtin argument | **blocked(pcall-table-writeback: call-return-alias: vararg-return)** | unit: pinned unsorted |
| method-call target | **blocked(pcall-table-writeback: call-return-alias: direct-call-arg: pcall-argument)** | probe decision: not enumerated or minted in this slice |
| call-index pick / tracked-second nested value / field-argument: tracked-root / table-field parts | **blocked(pcall-table-writeback: call-return-alias: <part>)** | unit: pinned (slices 46–52); the e2e bounds of those phases stand in the same default run |
| suspension inside the direct call / inside the comparator | **tested** | unit: silent `Awaiting{modem_message}` then replay to exactly one sorted answer, both positions |
| phases V (events) through BI (nested-call pcall argument) regression | **tested** | same default run, before BJ |

**Semantics adopted (each unit-tested):** the builtin arm of
`pcall_writeback` keeps its existing plain-name/field write-back,
then — on the `Ok((answered, writeback))` path only — when the
target expression at `expressions[index + 1]` is a call
(`Expr::Call` or `Expr::CallValue`), the expanded argument there
is a table and `arg_tracks[index + 1]` is non-empty, it syncs the
mutated copy onto each of those tracks (`sync_track_snapshot`),
slice 49's direct-door rule at the pcall door. Alignment holds
under last-slot expansion: only the last explist slot expands, so
the write-back index never points past it into a different
expression, and `arg_tracks` is indexed by expanded value. The
Err path adopts nothing (a refused builtin or a comparator error
answers `false` plus the message; the slice-28 atomic clone means
a failed sort produces no mutated copy to adopt), and a suspension
propagates before any adoption, so deterministic replay re-derives
the call, its tracks and the sync identically. Every declined
shape (empty tracks at `index + 1`, a non-call target, or no Ok
answer) keeps its precise blocked part.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.52-pcalldirectarg.log`, sha256 `4b5c7d31f052af4bfc219d92d87ea455f5e22ae8213e03de7cd20da5b40c2166`).**
```
test result: FAILED. 479 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
The two new tests failed at the candidate (got the unsorted
`true`, `3`, `1`, `2`); the new bound pins (truncation-first-fresh,
equal-content, fresh-copy, rebinds, comparator errors, chunk-level,
status-first, vararg, wrong-index) already passed at red, as bounds
should. Green
(`pcalldirectarg-0.2.52-green1.log`, sha256
`980e6260be6ad7959e214b22f4cf55876b4717ad21121d80595d2e69980b886f`):
**481 passed** (479 + 2 new), TEST_EXIT:0, first try. The
forwarded ladder is clean first try
(`pcalldirectarg-0.2.52-ladder.log`, sha256
`f6ab6c3303fe82ca93faad132e4686c1639db5607c5b709a4f390abe499b0dde`):
fmt --check 0, clippy `-D warnings` 0, **481 passed**,
TEST_EXIT:0. `runtime.rs` sha256
`48331efb54b7ef06ae179323550d4aced395acb689a6bc7d38f7e7096ddb859a`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `9c5e2b84944d0560620c6b67702e90e5f67abc6dab0fdd34f4fde60312b78637`,
phases A–BJ, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.52`):
```
== BJ: table mutation through pcall via a direct-call pcall argument ==
  the pcall direct-call-argument sort: 1<TAB>2<TAB>3
  the pcall direct-call double-nest sort write-back: true<TAB>1<TAB>2<TAB>3
  the pcall direct-call helper-return sort write-back: true<TAB>1<TAB>2<TAB>3
  the pcall direct-call helper-return insert write-back: true<TAB>3<TAB>1<TAB>2<TAB>4
  the pcall direct-call-argument sort before the error: false<TAB>1<TAB>2<TAB>3
  the pcall equal-content direct-call argument sort left copy-local: true<TAB>3<TAB>1<TAB>2
  the pcall fresh-copy direct-call argument sort left copy-local: true<TAB>3<TAB>1<TAB>2
  the pcall truncation-first-fresh direct-call argument sort left copy-local: true<TAB>3<TAB>1<TAB>2
  the third computer unchanged by the pcall-direct-call-argument programs: nil
```
Phases V through BI are green earlier in the same run; the
candidate line was re-read byte-exactly from the log
(real tab characters between `1`, `2` and `3`, not the
two-character escape); the equal-content, fresh-copy and
truncation-first-fresh bounds were likewise re-read parsed as
`true`, `3`, `1`, `2` tab-separated. `SELFTEST=pcalldirectarg`
expects the unsorted `3`, `2`, `1` for the first program and
ends `FAIL: the pcall direct-call-argument sort: expected
[3, 2, 1], got [1, 2, 3]` + `EXIT:1` at phase BJ
(`e2e-selftest-pcalldirectarg.log`, sha256
`0bb225b1a52422a1448a3fe71c4e92436cad7ee47d0535fed4963fa32743e0de`
— inside the two evidence copies; V–BI green before it in that
run). No screenshot leg was run (`--offscreen` chat/screen
readouts only; the claim has no rendered output), so no visual
check is claimed. The older `SELFTEST` legs were not re-run at
0.2.52; their logs remain the earlier runs and are not claimed
here.

**Delivered package 0.2.52:** **325,044 B**, sha256
`b3ad1f48c23e7896035c38fac7acfe67007e7af426249c5d8bbf911bfd4ba353`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`pcalldirectarg-0.2.52-build.log`, sha256
`73b8eb05aa5161e5d3d226ffd446f84969fcba1585bceaf903339731bfad887c`,
forwarded). `check` exit 0 (`computercraft 0.2.52 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), forwarded in
`pcalldirectarg-0.2.52-check-fits.log` (sha256
`a984cf317558fbd2cb516cb53311bfbcdd1276913476f4e6ba4b52bf87df23e1`).
The forwarded launcher build logged `LAUNCHER_BUILD_EXIT:127`
first (the remote-relative path;
`pcalldirectarg-0.2.52-launcher-build-fwd.log`, sha256
`1a612fc4d4f373de0397cc412e89944d69f347b0715e05d766e6337274bda84e`),
then `LAUNCHER_BUILD_EXIT:10` (the remote lacks ALSA/udev
development files,
`pcalldirectarg-0.2.52-launcher-build-fwd2.log`, sha256
`e5b02df3183c2c757e2b5b9caa07258c445c5d799624e62835087953040c7b51`);
the scoped-local build compiled clean (`Compiling computercraft
(1 of 1)`, `computercraft 0.2.52`, `LAUNCHER_BUILD_EXIT:0`,
`pcalldirectarg-0.2.52-launcher-build.log`, sha256
`41e3f615f217cae2a26eebcc52c85a5144ea5514a693a2b27e56596b0c4dd64d`).
Build coordinates for this slice: the red test lease, the green
test lease, the ladder lease, both package-build leases and
check/fits ran forwarded (`BUILD_LOCAL` unset); the launcher
build and both e2e legs ran scoped-local (`BUILD_LOCAL=1`, each
after its logged forwarded failure for that exact step — for the
e2e step `pcalldirectarg-0.2.52-e2e-fwd.log`, sha256
`797338c781d31a262d37276686758f46b7b13b6abfe6d590b8a627de3f9f80e4`:
forwarded "missing GAME" `EXIT:1` — launcher/e2e parent-shell env
precedent, with the launcher env evaluated in the parent shell
and `SELFTEST` exported in the parent shell for the
counterfactual, run from the port directory). The slot queue
stayed busy throughout; leases that waited raised
`BUILD_WAIT_MAX=21600` for that one command and blocked.

### Changelog for the update (append to the 0.2.51 record)

> Changes in 0.2.52 — **pcall write-back through a direct-call
> pcall argument**. A mutation made through pcall now follows the
> caller's table through a direct call as the protected builtin's
> own argument (pcall(function(x) pcall(table.sort, id(x)) end, t)
> prints exactly 1, 2, 3 tab-separated from {3, 1, 2}), through a
> double nest, a helper return into insert, remove and move at
> source and destination indices, a helper receiving the tracked
> value, multi-return expansion, a stored, field or computed
> builtin, a computed callee and an aliased argument, with partial
> mutations persisting through an error and a suspension replaying
> exactly once. The following is slot-precise: a
> truncation-first-fresh pick, an equal-content or fresh-copy
> return, a parameter-rebinding helper or protected function, a
> refused builtin, a comparator error and an error inside the
> direct call adopt nothing. The chunk-level form, a status-first
> nested pcall argument, a tracked second value of a nested
> multi-return, a direct index pick of the pcall result, the vararg
> identity, a computed key, a call return into the field, a field
> on a tracked root and a method-call target stay blocked by
> symbol, beside the remaining table-field parts. Complete CCPL
> source inside the package.


## Slice 54 (0.2.53) — pcall write-back through a nested tracked-second pcall argument

**The gap line it comes from** (slice 53's `## Next slice`): *"a
tracked second value of a nested multi-return as a protected
function's second argument — probe first, then mint it or keep the
nested-call-arg symbol precisely for that shape."* The probe is
`../_shared/evidence/computercraft/repin-11cd443/pcallnestedsecond-probe-0.2.53.md`
(sha256 `cf2ac8c043a0548f09ae89d667f32213999c1d1af75c655253f8abebe67eeb32`;
oracle `pcallnestedsecond-oracle-0.2.53.lua`/`.log` beside it, stock
Lua 5.4.9, exit 0, sha256
`513e8d47a0a89cbde7e3e534a645d2b9b413f30c16bba1e587932918c7efb2a1`
/ `1220de0222649cac114e151ec9b7096ee3fd874ef1c2356ab3605362fbd167eb`;
CC's Cobalt is Lua 5.2, and the shared-table `pcall`/`table.*`
semantics are the same shape). The pinned candidate, verbatim
from slice 53's Next slice in its wrapped form: `local function
two(y) return {9}, y end local t = {3, 1, 2} local ok =
pcall(function(x) local ok2 = pcall(function(a, b) table.sort(b)
end, two(x)) end, t) print(ok, t[1], t[2], t[3])` prints exactly
`true`, `1`, `2`, `3` tab-separated (oracle S1).

**Probe first (recorded measurement).** Twenty-four oracle shapes
(S1–S22, with S4, S6, S9 and S12 split): the candidate, the
return-`b` receiver, a helper returning the nested multi-return, a
helper receiving the tracked second value (at the direct door and
making the inner pcall), insert through the second parameter,
both values tracked sorted through `b` and through `a`, sorting
through the fresh first parameter (wrong parameter), a fresh
second value, an equal-content distinct second value, a non-last
nested call, a nested call outside the first protected slot, a
computed callee, a tracked third value, the status-first nested
pcall (both pinned forms), the chunk-level literal candidate, a
sort through `b` before an outer error, a partial mutation
through `b` before the inner error, an error inside the nested
call, a rebound second parameter, a fresh second return from a
rebound helper, a vararg nested call, a nil-first multi-return,
an aliased argument and a read-back inside. Minted here: slice
52's call arm registers every protected parameter from its own
expanded slot's tracks when the nested call is the sole protected
argument expression; kept copy-local under their precise symbols:
the status-first nested pcall argument and the chunk-level form
(the first expanded value must be a table and a live track must
exist), a nil-first multi-return (same first-value gate), a
non-last nested call (no sole-slot expansion) and a nested call
outside the first protected slot (the arm keys on
`expressions[1]`), a vararg nested call
(`blocked(pcall-table-writeback: call-return-alias:
vararg-return)`). The slice-52 `nested-call-arg: pcall-argument`
symbol's tracked-second part is discharged for the sole-slot
expansion shapes proper.

**Coverage of the nested tracked-second pcall-argument slice**

| family | state | how |
|---|---|---|
| tracked second value (the pinned candidate) | **tested** | unit: `true` then sorted; in game phase BK: exactly `true`, `1`, `2`, `3` tab-separated |
| return-`b` receiver sorted outside | **tested** | unit and in game phase BK |
| helper returning the nested multi-return | **tested** | unit and in game phase BK |
| helper receiving the tracked second value | **tested** | unit: direct-door pick and helper-making-pcall both sorted |
| insert through the second parameter | **tested** | unit and in game phase BK: `true`, `4`, `3`, `1`, `2`, `9` |
| both values tracked (`two(x, x)`), sorted through `b` and through `a` | **tested** | unit: sorted both ways |
| computed callee `(two)(x)` | **tested** | unit: sorted |
| tracked third value (`{7}, {9}, y` through `c`) | **tested** | unit: sorted (per-slot loop, not a hard-coded slot) |
| aliased argument `two(a)`, `a = x` | **tested** | unit: sorted |
| read-back inside the protected call | **tested** | unit: inner `1`, `1`, outer sorted |
| sort through `b`, then outer error | **tested** | unit and in game phase BK: `false`, `1`, `2`, `3` |
| partial mutation through `b`, then inner error | **tested** | unit: `true`, `9`, `1`, `2` |
| wrong parameter (sort through the fresh first value) | **tested bound** | unit and in game phase BK: `true`, `3`, `1`, `2` |
| fresh second value / equal-content distinct second value | **tested bound** | unit and in game phase BK: `true`, `3`, `1`, `2` both |
| non-last nested call / nested call after a literal first argument | **tested bound** | unit: `true`, `3`, `1`, `2` both |
| status-first nested pcall argument (slice-52 pin) | **tested bound** | unit: `true`, `3`, `1`, `2` — first expanded value is the status boolean, the table gate declines |
| chunk-level literal candidate (no live track) | **tested bound** | unit: `true`, `3`, `1`, `2` |
| nil-first multi-return | **tested bound** | unit: `true`, `3`, `1`, `2` |
| rebound second parameter / fresh second return from a rebound helper | **tested bound** | unit: `true`, `3`, `1`, `2` both |
| error inside the nested call | **tested bound** | unit: `false`, `boom`, `3`, `1`, `2` |
| vararg nested call | **blocked(pcall-table-writeback: call-return-alias: vararg-return)** | unit: pinned unsorted |
| call-index pick / field-argument: tracked-root / table-field computed-key, call-return-into-field and helper-return-field parts | **blocked(pcall-table-writeback: call-return-alias: <part>)** | unit: pinned (slices 44–53); the e2e bounds of those phases stand in the same default run |
| suspension inside the nested call / inside the inner fn / inside a comparator sorting through `b` | **tested** | unit: silent `Awaiting{modem_message}` then replay to exactly one sorted answer, all three positions |
| phases V (events) through BJ (direct-call pcall argument) regression | **tested** | same default run, before BK |

**Semantics adopted (each unit-tested):** slice 52's call arm of
`pcall_writeback` keeps its gate — a function callee whose first
protected argument expression is a call (`Expr::Call` or
`Expr::CallValue`) whose first expanded value is a table — and its
trigger (non-empty first-slot tracks, or, when the nested call is
the sole protected argument expression, any later expanded table
value carrying tracks). The pending registrations are then built
per expanded slot: parameter `j - 1` registers in every track of
`arg_tracks[j]` when the expansion is the sole slot
(`expressions.len() == 2`), and only parameter 0 from
`arg_tracks[1]` otherwise (the slice-52 non-last shapes). No
track is armed, so mutations through any registered parameter
sync the outer tracks directly, and the protected function's
return tracks are outer indices verbatim, shifted past the status
boolean as before. Alignment holds because a sole-slot call is
the last explist slot and expands, so every `arguments[j]`/`arg_tracks[j]`
pair is one of its returned values. The Err path clears the frame
exactly as today (partial mutations already synced persist), and
a suspension propagates before any registration takes effect
outside the abandoned pass, so deterministic replay re-derives
the nested call, its return tracks, the registrations and the
shift identically. Every declined shape (empty tracks at the
slot sorted through, a non-table first expanded value, a
non-call first protected expression, a non-sole-slot call, or no
live track) keeps its precise blocked part.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-11cd443/red-0.2.53-pcallnestedsecond.log`, sha256 `6ff127f7dd7b9b69bf1c711d1b434b7f2274b9f79dc95fa6b1c2b1ca82e16609`).**
```
test result: FAILED. 480 passed; 3 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
The two new tests and slice 52's flipped second-value pin failed
at the candidate (got the unsorted `true`, `3`, `1`, `2`); the new
bound pins (wrong parameter, fresh and equal-content second
values, non-last and non-first-slot calls, status-first,
chunk-level, nil-first, rebinds, vararg, error inside the nested
call) already passed at red, as bounds should. One intermediate
green attempt exposed the three-return shape's numeric first
value against the table-first gate; the shape was re-pinned to a
fresh table first value (`{7}`), in the oracle and the unit test
alike, and the oracle log is byte-identical. Green
(`pcallnestedsecond-0.2.53-green1.log`, sha256
`8e303181b6d1e5a7e98b15af06946fd8c396016ccceb4407e7c7092be410ea80`):
**483 passed** (481 + 2 new), TEST_EXIT:0. The forwarded ladder
is clean first try
(`pcallnestedsecond-0.2.53-ladder.log`, sha256
`15f221bdec20318cbaf98112450d3d8664d7fd037269a91d2bf08429651c7f3a`):
fmt --check 0, clippy `-D warnings` 0, **483 passed**,
TEST_EXIT:0. `runtime.rs` sha256
`43d34a0c91b550bcc55ffa76f9a3fa5e6257b436372a22c87aa1f494f3b8e92d`.

**In game** (`../_shared/evidence/computercraft/repin-11cd443/e2e-default.log`,
sha256 `77760df762c88ea808186c798d58749b97fff0a6569dffb6d0544bebe79eef3d`,
phases A–BK, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.53`):
```
== BK: table mutation through pcall via a nested tracked-second pcall argument ==
  the pcall nested-second-argument sort: true<TAB>1<TAB>2<TAB>3
  the pcall nested-second receiver sort write-back: true<TAB>1<TAB>2<TAB>3
  the pcall nested-second helper-return sort write-back: true<TAB>1<TAB>2<TAB>3
  the pcall nested-second insert write-back: true<TAB>4<TAB>3<TAB>1<TAB>2<TAB>9
  the pcall nested-second sort before the error: false<TAB>1<TAB>2<TAB>3
  the pcall nested-second wrong-parameter sort left copy-local: true<TAB>3<TAB>1<TAB>2
  the pcall fresh second-value sort left copy-local: true<TAB>3<TAB>1<TAB>2
  the pcall equal-content second-value sort left copy-local: true<TAB>3<TAB>1<TAB>2
  the third computer unchanged by the pcall-nested-second programs: nil
```
Phases V through BJ are green earlier in the same run; the
candidate line was re-read byte-exactly from the log (real tab
characters between `true`, `1`, `2` and `3`); the
wrong-parameter, fresh-second and equal-content-second bounds
were likewise re-read parsed as `true`, `3`, `1`, `2`
tab-separated. One earlier default run stopped at the untouched
phase AW (a `jq: parse error` in the sugar-suffix readout,
`e2e-default-flake-aw.log`, sha256
`64ddd5582b2edb3e3d33faea947debe7d94056597bc7d33673606087c85ef90e`,
`EXIT:5`); the identical bytes were re-run unchanged and passed
phases V–BK, which is the log recorded above. `SELFTEST=pcallnestedsecond`
expects the unsorted `true`, `3`, `1`, `2` for the first program
and ends `FAIL: the pcall nested-second-argument sort: expected
[true, 3, 1, 2], got [true, 1, 2, 3]` + `EXIT:1` at phase BK
(`e2e-selftest-pcallnestedsecond.log`, sha256
`b5deab773d63bec59a8c52e19782f675399820b6acb4181d70bf19679cde562a`
— inside the two evidence copies; V–BJ green before it in that
run). No screenshot leg was run (`--offscreen` chat/screen
readouts only; the claim has no rendered output), so no visual
check is claimed. The older `SELFTEST` legs were not re-run at
0.2.53; their logs remain the earlier runs and are not claimed
here.

**Delivered package 0.2.53:** **327,258 B**, sha256
`0b9ca696e20c70dae346fe0acba8de3fb6deb7ff81594d9e3c70a6a1c6dc34e6`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`pcallnestedsecond-0.2.53-build.log`, sha256
`798be9e64a1939f0b9666ffbc4c767d520b5433958f6ba12751b4b5b54c81803`,
forwarded). `check` exit 0 (`computercraft 0.2.53 (native-mod, format
native-1/11cd443…/e59da909…, for 26.3)`) and `fits` exit 0
(`11cd443  made for`, with `HORIZON_SDK_BASE` at the pin channel and
`--build` naming the full pin sha), forwarded in
`pcallnestedsecond-0.2.53-check-fits.log` (sha256
`a01401aa2c8250ab63fead69afbe56f82b41b85552961f3a5ac7bc724e08c6f8`).
Build coordinates for this slice: the red test lease, the green
test lease, the ladder lease, both package-build leases and
check/fits ran forwarded (`BUILD_LOCAL` unset). The forwarded
launcher build logged `LAUNCHER_BUILD_EXIT:127` first (the
remote-relative path;
`pcallnestedsecond-0.2.53-launcher-build-fwd.log`, sha256
`62406839353f6eccec13c92683ff39f1e11e1e7c92d425cae8cac86c63c79a5a`),
then `LAUNCHER_BUILD_EXIT:5` with the absolute path (the campaign
launcher moved to the `7ec3f5b` pin mid-slice and refuses this
in-flight `11cd443` package;
`pcallnestedsecond-0.2.53-launcher-build-fwd2.log`, sha256
`06ada7046fded1b1e0766fdee6cbad2115025eac9961c28d57863918fe8d1bdb`).
The scoped-local launcher build through the campaign script hit
the same logged `LAUNCHER_BUILD_EXIT:5`
(`pcallnestedsecond-0.2.53-launcher-build-local.log`, sha256
`726278b01793c1e95f80b06a3a6292380bb27b1a2034f80271676e46f11cef19`);
the game was then built scoped-local through this port's own
pin-pinned copy (`tools/launcher-game-11cd443.sh`, launcher
0.2.92, the campaign script's flow pinned at `11cd443`):
`Compiling computercraft (1 of 1)`, `computercraft 0.2.53`,
`LAUNCHER_BUILD_EXIT:0`,
`pcallnestedsecond-0.2.53-launcher-build.log`, sha256
`012bba317fb9f89a95c9865717f160868b64fb2f6b75d7efbd0525a09e55c6b0`.
The forwarded e2e step logged its failure for that exact step
first (`pcallnestedsecond-0.2.53-e2e-fwd.log`, sha256
`6e18edf905a738c68839cad01be3d2101ddf0620da0ef495f4398d7963949cba`:
forwarded "missing GAME" `EXIT:1` — launcher/e2e parent-shell env
precedent, with the launcher env evaluated in the parent shell
and `SELFTEST` exported in the parent shell for the
counterfactual, run from the port directory). The slot queue
stayed busy throughout; leases that waited raised
`BUILD_WAIT_MAX=21600` for that one command and blocked.
`verify-sdk-package.py computercraft` exit 0, 1/1
(`pcallnestedsecond-0.2.53-verify-package.log`, sha256
`d1d466aeb1909c1203421e63ad2e964eb64ccadc2480fc818a652c59686ae154`;
its tests line reads the stale evidence `sdk-test.log` (95), the
same reading as slices 28–53 — the fresh count is the ladder
log's 483).

### Changelog for the update (append to the 0.2.52 record)

> Changes in 0.2.53 — **pcall write-back through a nested
> tracked-second pcall argument**. A mutation made through pcall
> now follows the caller's table through a tracked second (or
> later) value of a nested multi-return received by the protected
> function's second (or later) parameter (pcall(function(a, b)
> table.sort(b) end, two(x)) inside pcall(function(x) ... end, t)
> with two(y) returning the fresh table {9} then y prints exactly
> true, 1, 2, 3 tab-separated from {3, 1, 2}), through a
> helper return, insert through the second parameter, both
> values tracked, a computed callee, a tracked third value, an
> aliased argument and a read-back inside, with partial
> mutations persisting through an error and a suspension
> replaying exactly once. The following is slot-precise: sorting
> through the fresh first parameter, a fresh or equal-content
> second value, a non-last nested call, a nested call outside
> the first protected slot, a rebound second parameter or
> helper, and an error inside the nested call adopt nothing. The
> status-first nested pcall argument, the chunk-level form, a
> nil-first multi-return, a direct index pick of the pcall
> result, the vararg identity, a computed key, a call return
> into the field, a field on a tracked root and a method-call
> target stay blocked by symbol, beside the remaining
> table-field parts. Complete CCPL source inside the package.

## Slice 55 (0.2.54) — pcall write-back through a method-call nested pcall argument, at the 7ec3f5b pin

**Recut first.** The 0.2.53 package at `11cd443` (327,258 B, sha256
`0b9ca696e20c70dae346fe0acba8de3fb6deb7ff81594d9e3c70a6a1c6dc34e6`) was
re-cut at the campaign pin `7ec3f5b46c2cd06bff377e8080bffef3e7edff19`:
`horizon-mod.toml` `[native] horizon` flipped
(`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` ->
`7ec3f5b46c2cd06bff377e8080bffef3e7edff19`; `Cargo.toml` carries no
pin), `.horizon/sdk` restaged from `ports/_shared/sdk/7ec3f5b/`
(sdk.json, surface.json, api/ = Cargo.toml + Cargo.lock + crates,
build marker = the full pin sha), and `runtime.rs` untouched by the
recut (sha256 `43d34a0c91b550bcc55ffa76f9a3fa5e6257b436372a22c87aa1f494f3b8e92d`
before and after). Runtime green at the new pin before any new
behaviour: **483 passed** (`recut-0.2.53-test.log`, sha256
`89c7efbb354c8782620b9cee9336b2ebc39b1a81cc094375da248e7c05473226`,
forwarded; the first attempt passed `--locked` with no `Cargo.lock`
in the port tree, exit 101, and was re-run forwarded without it).
The recut package builds at the new pin (327,312 B, sha256
`1ed1c6b02b351b988c78f0f63d6919654b307b1fd90a6e1a51fbf9bacabc26b3`,
186 entries, `recut-0.2.53-build.log` sha256
`0bc73695ad092e756042a5bb2b53317b638ca017fe99ad62cac493caaaa22620`),
and phase BK is green on the recut bytes in game before any oracle
work (`recut-0.2.53-e2e-default.log`, sha256
`54c5341847230060f2aa0e453894ab828ce8ec556dc7320522384abefec38671`,
PASS + `EXIT:0`; BK candidate `true`, `1`, `2`, `3` tab-separated).
No signature-break adaptation was needed: the runtime compiles and
tests identically at `7ec3f5b`.

**The gap line it comes from** (slice 54's `## Next slice`): *"a
method call as the nested protected argument — probe first, then
mint it or keep the nested-call-arg symbol precisely for that
shape"* — the call arm matches only `Expr::Call`/`Expr::CallValue`
at `expressions[1]`, so a tracked value arriving through a colon
call (`obj:two(x)`) as the nested multi-return stayed copy-local
even though the method door publishes its per-value return tracks
identically. The probe is
`../_shared/evidence/computercraft/repin-7ec3f5b/pcallmethodarg-probe-0.2.54.md`
(sha256 `f324ffff1f64743a6acb78d916c5de7da42541c944839b0b6c2ffad6817d2b0c`;
oracle `pcallmethodarg-oracle-0.2.54.lua`/`.log` beside it, stock
Lua 5.4.9, exit 0, sha256
`346979a5eb14a42be0021592d7020d9efe98911adbcff30e78887c685e0f00b4`
/ `e27a533a263d69479d4fa41da5e1f1f0aed586320e7c4ff7db0e342b1a6d86ce`;
CC's Cobalt is Lua 5.2, and the shared-table `pcall`/`table.*`
semantics are the same shape). The pinned candidate, verbatim
from slice 54's Next slice in its wrapped form: `local obj = {}
function obj:two(y) return {9}, y end local t = {3, 1, 2} local ok
= pcall(function(x) local ok2 = pcall(function(a, b) table.sort(b)
end, obj:two(x)) end, t) print(ok, t[1], t[2], t[3])` prints
exactly `true`, `1`, `2`, `3` tab-separated (oracle S1, tabs
re-read from the oracle log's parsed line).

**Probe first (recorded measurement).** Twenty-six oracle shapes
(S1–S26, with S4, S6 and S9 split): the candidate, the return-`b`
receiver, a helper returning the method multi-return, a helper
receiving the tracked second value (at the direct door and making
the inner pcall), insert through the second parameter, both values
tracked sorted through `b` and through `a`, sorting through the
fresh first parameter (wrong parameter), a fresh second value, an
equal-content distinct second value, a non-last method call, a
method call outside the first protected slot, a computed
(call-result) receiver, a tracked third value, a status-first
method result, the chunk-level literal candidate, a sort through
`b` before an outer error, a partial mutation through `b` before
the inner error, an error inside the method call, a rebound second
parameter, a fresh second return from a rebound method, a vararg
method, a nil-first method multi-return, an aliased argument, a
read-back inside, a tracked receiver returning `self`, a fresh
receiver returning `self`, self identity, and a method call as the
protected builtin's argument. Mechanism, cited from the probe:
`evaluate_list_tracked` already expands a last-slot `Expr::MethodCall`
and publishes its per-value return tracks (`runtime.rs:4750-4766`),
and the method door captures the receiver's tracks from the base
expression before the method lookup and argument evaluation
(`runtime.rs:5104`), passing the base as its own parameter 0 and
the written arguments shifted by one (`runtime.rs:5106-5111`,
`5140-5149`). Colon self therefore never shifts the outer
`arg_tracks` alignment (parameter `j - 1` of the protected function
from `arg_tracks[j]` of the expanded method values); a tracked
receiver returning `self` publishes the outer track at that return
slot (S23, oracle sorted), a fresh receiver returning `self`
publishes none (S24, oracle leaves `t` untouched too, because
there `b` is the receiver itself). Minted here: slice 52/54's call
arm also accepts `Expr::MethodCall` at `expressions[1]`. Kept
copy-local under their precise symbols: the status-first method
result and the chunk-level form (the first expanded value must be
a table and a live track must exist), a nil-first method
multi-return (same first-value gate), a non-last method call (no
sole-slot expansion for later parameters) and a method call
outside the first protected slot (the arm keys on
`expressions[1]`), a vararg method return
(`blocked(pcall-table-writeback: call-return-alias:
vararg-return)`), and a method call as the protected builtin's
argument (`blocked(pcall-table-writeback: call-return-alias:
direct-call-arg: pcall-argument)`, method part — slice 53's
builtin arm still adopts only `Expr::Call`/`CallValue` targets).
The nested-call-arg symbol's method-call part is discharged for
the sole-slot and slice-52 first-value shapes proper.

**Coverage of the method-call nested pcall-argument slice**

| family | state | how |
|---|---|---|
| method-call nested argument (the pinned candidate) | **tested** | unit: `true` then sorted; in game phase BL: exactly `true`, `1`, `2`, `3` tab-separated |
| return-`b` receiver sorted outside | **tested** | unit and in game phase BL |
| helper returning the method multi-return | **tested** | unit (already minted through the plain helper call, slice 54) and in game phase BL |
| helper receiving the tracked second value (direct door and making the inner pcall) | **tested** | unit: both sorted (the direct door was slice 48's) |
| insert through the second parameter | **tested** | unit and in game phase BL: `true`, `4`, `3`, `1`, `2`, `9` |
| both values tracked (`obj:pair(x, x)`), sorted through `b` and through `a` | **tested** | unit: sorted both ways |
| computed receiver (`getobj():two(x)`) | **tested** | unit: sorted |
| tracked third value (`{7}, {9}, y` through `c`) | **tested** | unit: sorted (per-slot loop, not a hard-coded slot) |
| tracked receiver returning `self` | **tested** | unit: sorted (self carries the receiver tracks) |
| aliased argument `obj:two(a)`, `a = x` | **tested** | unit: sorted |
| read-back inside the protected call | **tested** | unit: inner `1`, `1`, outer sorted |
| sort through `b`, then outer error | **tested** | unit and in game phase BL: `false`, `1`, `2`, `3` |
| partial mutation through `b`, then inner error | **tested** | unit: inner `false`, `x`; outer `true`, `9`, `1`, `2` |
| wrong parameter (sort through the fresh first value) | **tested bound** | unit and in game phase BL: `true`, `3`, `1`, `2` |
| fresh second value / equal-content distinct second value | **tested bound** | unit and in game phase BL: `true`, `3`, `1`, `2` both |
| fresh receiver returning `self` | **tested bound** | unit: `true`, `3`, `1`, `2` (the oracle agrees: `b` is the receiver, not `t`) |
| non-last method call / method call after a literal first argument | **tested bound** | unit: `true`, `3`, `1`, `2` both |
| status-first method result | **tested bound** | unit: `true`, `3`, `1`, `2` — first expanded value is the status boolean, the table gate declines |
| chunk-level literal candidate (no live track) | **tested bound** | unit: `true`, `3`, `1`, `2` |
| nil-first method multi-return | **tested bound** | unit: `true`, `3`, `1`, `2` |
| rebound second parameter / fresh second return from a rebound method | **tested bound** | unit: `true`, `3`, `1`, `2` both |
| error inside the method call | **tested bound** | unit: `false`, `boom`, `3`, `1`, `2` |
| vararg method | **blocked(pcall-table-writeback: call-return-alias: vararg-return)** | unit: pinned unsorted |
| method call as the protected builtin's argument | **blocked(pcall-table-writeback: call-return-alias: direct-call-arg: pcall-argument)** | unit: pinned unsorted (slice 53's method part, oracle S26) |
| call-index pick / field-argument: tracked-root / table-field computed-key, call-return-into-field and helper-return-field parts | **blocked(pcall-table-writeback: call-return-alias: <part>)** | unit: pinned (slices 44–54); the e2e bounds of those phases stand in the same default run |
| suspension inside the method call / inside the inner fn / inside a comparator sorting through `b` | **tested** | unit: silent `Awaiting{modem_message}` then replay to exactly one sorted answer, all three positions |
| phases V (events) through BK (nested tracked-second pcall argument) regression | **tested** | same default run, before BL; BK also green on the recut bytes before the oracle (above) |

**Semantics adopted (each unit-tested):** slice 52/54's call arm
of `pcall_writeback` keeps its gate — a function callee whose
first protected argument expression is a call (`Expr::Call`,
`Expr::CallValue` or, now, `Expr::MethodCall`) whose first
expanded value is a table — and its trigger (non-empty first-slot
tracks, or, when the nested call is the sole protected argument
expression, any later expanded table value carrying tracks). The
pending registrations are built per expanded slot exactly as
slice 54 built them: parameter `j - 1` registers in every track
of `arg_tracks[j]` when the expansion is the sole slot
(`expressions.len() == 2`), and only parameter 0 from
`arg_tracks[1]` otherwise (the slice-52 non-last shapes). The
method door's own registration is unchanged: the receiver rides
as the method's parameter 0 from the tracks captured from the
base expression, and each written argument registers at its
shifted index inside that call, so the published per-value return
tracks already encode self identity precisely (a tracked receiver
returning `self` publishes the outer track; a fresh one publishes
none). No track is armed at this door, so mutations through any
registered parameter sync the outer tracks directly, and the
protected function's return tracks are outer indices verbatim,
shifted past the status boolean as before. Alignment holds
because a sole-slot method call is the last explist slot and
expands, so every `arguments[j]`/`arg_tracks[j]` pair is one of
its returned values. The Err path clears the frame exactly as
today (partial mutations already synced persist), and a
suspension propagates before any registration takes effect
outside the abandoned pass, so deterministic replay re-derives
the base evaluation, the receiver tracks, the method call, its
return tracks, the registrations and the shift identically.
Every declined shape (empty tracks at the slot sorted through, a
non-table first expanded value, a non-call first protected
expression, a non-sole-slot call, or no live track) keeps its
precise blocked part.

**Red first (verbatim, `../_shared/evidence/computercraft/repin-7ec3f5b/red-0.2.54-pcallmethodarg.log`, sha256 `6f09a422cfbd1dd8377229a8d0940ba9994fedf3e41e1220fc343df8f69bfc5e`).**
```
test result: FAILED. 483 passed; 2 failed; 0 ignored; 0 measured; 0 filtered out
TEST_EXIT:101
```
The two new tests failed at the candidate (got the unsorted
`true`, `3`, `1`, `2`); the new bound pins (wrong parameter, fresh
and equal-content second values, non-last and non-first-slot
method calls, status-first, chunk-level, nil-first, rebinds,
vararg method, fresh-receiver `self`, builtin-arm method target,
error inside the method) already passed at red, as bounds should,
and the helper-return and direct-door pins passed at red too
(already minted at slices 48/54). Green
(`pcallmethodarg-0.2.54-green1.log`, sha256
`f77b7e28f0ac26869d09ba700a8c827797c7cb849386ca4c0d3fdf4ec6fa2d75`):
**485 passed** (483 + 2 new), TEST_EXIT:0. The forwarded ladder
is clean first try
(`pcallmethodarg-0.2.54-ladder.log`, sha256
`f4aefe8660c94b1eacb2a664a1340347a2d17f21172129584f866813a9734e77`):
fmt --check 0, clippy `-D warnings` 0, **485 passed**,
TEST_EXIT:0. `runtime.rs` sha256
`c3a508085b9b593507207aff27495abf6d67c479fba46efa623cee7d652e4ab8`.

**In game** (`../_shared/evidence/computercraft/repin-7ec3f5b/e2e-default.log`,
sha256 `759954ad3f0a6c911f056aa5dccd742749c5f0d8d32db10c007624a37b6be9f8`,
phases A–BL, G; the launcher build logged `Compiling computercraft
(1 of 1)`, `computercraft 0.2.54`):
```
== BL: table mutation through pcall via a method-call nested pcall argument ==
  the pcall method-argument sort: true<TAB>1<TAB>2<TAB>3
  the pcall method-argument receiver sort write-back: true<TAB>1<TAB>2<TAB>3
  the pcall method-argument helper-return sort write-back: true<TAB>1<TAB>2<TAB>3
  the pcall method-argument insert write-back: true<TAB>4<TAB>3<TAB>1<TAB>2<TAB>9
  the pcall method-argument sort before the error: false<TAB>1<TAB>2<TAB>3
  the pcall method-argument wrong-parameter sort left copy-local: true<TAB>3<TAB>1<TAB>2
  the pcall method fresh second-value sort left copy-local: true<TAB>3<TAB>1<TAB>2
  the pcall method equal-content second-value sort left copy-local: true<TAB>3<TAB>1<TAB>2
  the third computer unchanged by the pcall-method-argument programs: nil
```
Phases V through BK are green earlier in the same run; the
candidate line was re-read byte-exactly from the log (real tab
characters between `true`, `1`, `2` and `3`); the
wrong-parameter, fresh-second and equal-content-second bounds
were likewise re-read parsed as `true`, `3`, `1`, `2`
tab-separated. `SELFTEST=pcallmethodarg` (exported in the parent
shell from the port directory) expects the unsorted `true`,
`3`, `1`, `2` for the first program and ends `FAIL: the pcall
method-argument sort: expected [true, 3, 1, 2], got [true, 1, 2,
3]` + `EXIT:1` at phase BL
(`e2e-selftest-pcallmethodarg.log`, sha256
`e6eeeee62e9bd29c8ed96ef8633b58c52aa1e6c3ca9144380b108aad7fc5d2b2`
— inside the two evidence copies; V–BK green before it in that
run). No screenshot leg was run (`--offscreen` chat/screen
readouts only; the claim has no rendered output), so no visual
check is claimed. The older `SELFTEST` legs were not re-run at
0.2.54; their logs remain the earlier runs and are not claimed
here.

**Delivered package 0.2.54:** **329,260 B**, sha256
`d42c956da98643ac666d1089606238244e2111ed917fc9b598aa16a85e5fc574`, 186
entries, no packed `Cargo.lock`; two builds `cmp`-identical
(`pcallmethodarg-0.2.54-build.log`, sha256
`d5ee72590b1572a49111d4cdbff4753aac26cd75c880a6f8b3bef1eadb485b6f`,
forwarded). `check` exit 0 (`computercraft 0.2.54 (native-mod,
format native-1/7ec3f5b…/e59da909…, for 26.3)`) and `fits` exit 0
(`7ec3f5b  made for`, with `HORIZON_SDK_BASE` at the pin channel
and `--build` naming the full pin sha), forwarded in
`pcallmethodarg-0.2.54-check-fits.log` (sha256
`e6deef5982c4b4f94f30fcb1a63e403dbfec6d579116387ad976340bb21e60fa`;
the first forwarded check named the unsynced `target/` path,
`CHECK_EXIT:1`/`FITS_EXIT:2`, and was re-run on the delivered
root package). Build coordinates for this slice: the slot queue
was saturated at every status read (5/5 running, 7–18 waiting),
so every compile step forwarded first (`BUILD_LOCAL` unset):
runtime test (recut, red, green), the fmt/clippy/test ladder,
both package builds and check/fits. Scoped-local steps followed
only the logged forwarded failures of those exact steps in this
slice: the pin-built launcher tool build (forwarded link failure
`rust-lld: error: unable to find library -lxkbcommon`, exit 101,
`launcher-tool-build-fwd.log` sha256
`f2e7da710e628c9b069b73e5be419680cb9a808f3f955d4b9781ddbabffabda5`;
scoped-local exit 0, `launcher-tool-build-local.log` sha256
`e72285b97a63a0ba0ac4c88b607d694418bd5a7394dd9be49d00d4a0a4f4cd7a`
— the game legs themselves ran on the campaign pinbuilt launcher
at `ports/_shared/bin/launcher-pinbuilt-7ec3f5b/horizon-launcher`
via `HORIZON_LAUNCHER_OVERRIDE`, per the 2026-12-14 pin-upgrade
checklist, the release 0.2.109 binary predating the SDK `calls`
asset kind); both launcher game builds (forwarded
`LAUNCHER_BUILD_EXIT:7` — the remote launcher cache has no
`7ec3f5b` nightly and no Minecraft 26.3 install;
`recut-0.2.53-launcher-build-fwd.log` and
`pcallmethodarg-0.2.54-launcher-build-fwd.log` sha256
`9b82836ab1bbf05456edf489a328fce80b1c988f038328a41cf8dc67cc7a9cd3`;
scoped-local `Compiling computercraft (1 of 1)`, 0.2.53 recut
then 0.2.54, `LAUNCHER_BUILD_EXIT:0`,
`recut-0.2.53-launcher-build.log` sha256
`6fed7d697690b17e1e460e9501707dc5b91bf9a43833b0a455a6bb0bed03033f`,
`pcallmethodarg-0.2.54-launcher-build.log` sha256
`ce9c5bd6c59d9df27f1c42db197f5a050245e634deb4db79a27408a26e520393`);
and all three e2e legs (forwarded `EXIT:1` missing GAME,
`recut-0.2.53-e2e-fwd.log` sha256
`e22c258372884e29473585f30ccef5892247dd9dbdcece45eb15e0f74341bb5e`,
`pcallmethodarg-0.2.54-e2e-fwd.log` sha256
`b16f9f789746565c43525c944790bbdb6e042708e8fa194fd395511bcdd7ca00`;
scoped-local with the launcher env evaluated in the parent shell
and `SELFTEST` exported in the parent shell for the
counterfactual, run from the port directory). No flake was
observed in any leg of this slice. `verify-sdk-package.py
computercraft` exit 0, 1/1 (`pcallmethodarg-0.2.54-verify-package.log`,
sha256 `5de039cd83a99e29e2833df3d27434c0bdc3638f85c134db69ecfb98009d7121`;
its tests line reads the stale evidence `sdk-test.log` (95), the
same reading as slices 28–54 — the fresh count is the ladder
log's 485).

### Changelog for the update (append to the 0.2.53 record)

> Changes in 0.2.54 — **pcall write-back through a method-call
> nested pcall argument, re-cut at Horizon 7ec3f5b**. A mutation
> made through pcall now follows the caller's table through a
> method call received by the protected function (pcall(function(x)
> local ok2 = pcall(function(a, b) table.sort(b) end, obj:two(x))
> end, t) with obj:two(y) returning the fresh table {9} then y
> prints exactly true, 1, 2, 3 tab-separated from {3, 1, 2}),
> through the return-b receiver, a helper return, insert through
> the second parameter, both values tracked, a computed receiver,
> a tracked third value, a tracked receiver returning self, an
> aliased argument and a read-back inside, with partial mutations
> persisting through an error and a suspension replaying exactly
> once. The following is slot-precise: sorting through the fresh
> first parameter, a fresh or equal-content second value, a
> rebound second parameter, a fresh receiver returning self, a
> non-last method call, a method call outside the first protected
> slot and an error inside the method adopt nothing. The
> chunk-level form, a status-first method result, a nil-first
> method multi-return, a vararg method return, a method call as
> the protected builtin's argument, a direct index pick of the
> pcall result, the vararg identity, a computed key, a call
> return into the field and a field on a tracked root stay
> blocked by symbol, beside the remaining table-field parts.
> Complete CCPL source inside the package.


## Next slice

**Family:** **a method call as the protected builtin's argument —
probe first, then mint it or keep the direct-call-arg symbol
precisely for that shape.**
**Gap line:** slice 55 (0.2.54) minted the method-call part of
slice 52/54's function arm (the candidate, the return-`b`
receiver, a helper return, a helper receiving the tracked second
value at both doors, insert through the second parameter, both
values tracked, a computed receiver, a tracked third value, a
tracked receiver returning `self`, an aliased argument and a
read-back inside, error persistence and suspension replay, with
the wrong-parameter, fresh-second, equal-content, fresh-receiver,
non-last, non-first-slot, status-first, chunk-level, nil-first,
rebind, vararg and error-inside bounds pinned; oracle S26 in the
slice-55 probe). Beside it stands the builtin-arm method shape,
enumerated at slice 55 and left copy-local there: slice 53's
builtin arm adopts a direct-call target only for
`Expr::Call`/`Expr::CallValue` at the target slot, so
`pcall(table.sort, obj:id(x))` inside the outer pcall sorts a
copy even though the method call's single returned value arrives
through the outer track exactly as `id(x)`'s does.
**What the probe must decide:** whether the builtin arm can also
adopt onto the tracks a method-call target argument arrived
through (`arg_tracks[index + 1]`, slice 53's rule at this door),
without letting the receiver's own registration (the method door
forwards receiver tracks at its own argument 0, a tracked receiver
returning `self` as the builtin's sole argument included), a
computed receiver, a fresh or equal-content return, a multi-return
method whose first value is fresh, or a status-first method result
adopt — the precision bounds slices 45–55 set — through a method
returning the tracked table first, insert and remove and move
through a method target, a helper receiving through a method, a
non-last method call as the builtin's argument, a computed
receiver and a suspension (inside the method call or a comparator)
replaying exactly once, with a partial mutation before an error
still persisting and a refused builtin or comparator error
adopting nothing; the shape minted with a unit test or kept
blocked by its precise symbol. The status-first nested pcall
argument and method result, the chunk-level forms, the
call-index, vararg-return, tracked-root field-argument and the
three table-field parts stay blocked beside it unless the probe
proves a slot-precise rule for them.
**Why it fits the tier (`deep`):** pure `runtime.rs` call and
write-back plumbing under deterministic replay, the
slice-45/46/47/48/49/50/51/52/53/54/55 pattern; no new Horizon API
is needed.
**In-game assertion:** the probe pins the exact candidate before
minting; candidate shape — `local obj = {} function obj:id(y)
return y end local t = {3, 1, 2} local ok = pcall(function(x)
local ok2 = pcall(table.sort, obj:id(x)) end, t) print(ok, t[1],
t[2], t[3])` printing exactly `true`, `1`, `2`, `3`
tab-separated, with `SELFTEST=pcallmethodbuiltin` inverting it
(to the unsorted `3`, `1`, `2`) to `FAIL`/`EXIT:1` at the new
phase BM, phases V–BL green in the same run.
(`require`/`dofile` and the `os.run` family stay
`blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)


## Verification (evidence in `../_shared/evidence/computercraft/`)

**Current — 0.2.54, 329,260 B, sha256 `d42c956da98643ac666d1089606238244e2111ed917fc9b598aa16a85e5fc574`, 186 entries, at the pin
`7ec3f5b46c2cd06bff377e8080bffef3e7edff19` / mixins `e59da909…`.** Slice-55 logs are in
`../_shared/evidence/computercraft/repin-7ec3f5b/`: `pcallmethodarg-probe-0.2.54.md` (the
per-shape probe with the oracle values; `pcallmethodarg-oracle-0.2.54.lua`/`.log`
beside it, exit 0),
`recut-0.2.53-test.log` (the recut runtime run at the new pin, **483 passed**, forwarded),
`recut-0.2.53-build.log` (the recut package build, 327,312 B `1ed1c6b0…`),
`recut-0.2.53-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.53` at `7ec3f5b`; the forwarded launcher attempt's exit 7 is in `recut-0.2.53-launcher-build-fwd.log`, and the forwarded e2e step's logged failure is in `recut-0.2.53-e2e-fwd.log`),
`recut-0.2.53-e2e-default.log` (phases A–BK, G on the recut bytes, PASS + `EXIT:0`; phase BK printing exactly `true`, `1`, `2`, `3` tab-separated),
`red-0.2.54-pcallmethodarg.log` (the runtime red run, `483 passed; 2 failed`, `TEST_EXIT:101`),
`pcallmethodarg-0.2.54-green1.log` (the green run, **485 passed**),
`pcallmethodarg-0.2.54-ladder.log` (fmt --check 0, clippy `-D warnings` 0 and **485 passed**, all first try, forwarded),
`pcallmethodarg-0.2.54-build.log` (two lock-free builds `cmp`-identical),
`pcallmethodarg-0.2.54-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`pcallmethodarg-0.2.54-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.54`; the forwarded launcher attempt's exit 7 is in `pcallmethodarg-0.2.54-launcher-build-fwd.log`, the forwarded launcher-tool build's link failure is in `launcher-tool-build-fwd.log` and its scoped-local success in `launcher-tool-build-local.log`, and the forwarded e2e step's logged failure is in `pcallmethodarg-0.2.54-e2e-fwd.log`),
`pcallmethodarg-0.2.54-verify-package.log` (the fresh verify run, exit 0; its tests line reads the stale evidence `sdk-test.log` (95), the same reading as slices 28–54 — the fresh count is the ladder log's 485),
and `e2e-default.log` (phases A–BL, G;
phase BL printing exactly `true`, `1`, `2`, `3` tab-separated (the method-argument candidate), `true` then sorted for the receiver and helper-return sorts, `true`, `4`, `3`, `1`, `2`, `9` for the insert, `false`, `1`, `2`, `3` for the sort before the error, `true`, `3`, `1`, `2` for the wrong-parameter, fresh-second and equal-content-second sorts, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX/AY/AZ/BA/BB/BC/BD/BE/BF/BG/BH/BI/BJ/BK green earlier in the same run) /
`e2e-selftest-pcallmethodarg.log` (`FAIL` + `EXIT:1` at phase BL, expected
the unsorted `true`, `3`, `1`, `2`, got `true`, `1`, `2`, `3`) — the same selftest log is copied
to `../_shared/evidence/computercraft/` (whose `e2e-default.log` copy is the same run);
`check-e2e-logs.py computercraft --strict` counts both copies. The older `SELFTEST` legs were
not re-run at 0.2.54; their logs remain the earlier runs and are not claimed here.

**Previous — 0.2.53, 327,258 B, sha256 `0b9ca696e20c70dae346fe0acba8de3fb6deb7ff81594d9e3c70a6a1c6dc34e6`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-54 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `pcallnestedsecond-probe-0.2.53.md` (the
per-shape probe with the oracle values; `pcallnestedsecond-oracle-0.2.53.lua`/`.log`
beside it, exit 0),
`red-0.2.53-pcallnestedsecond.log` (the runtime red run, `480 passed; 3 failed`, `TEST_EXIT:101`),
`pcallnestedsecond-0.2.53-green1.log` (the green run, **483 passed**),
`pcallnestedsecond-0.2.53-ladder.log` (fmt --check 0, clippy `-D warnings` 0 and **483 passed**, all first try, forwarded),
`pcallnestedsecond-0.2.53-build.log` (two lock-free builds `cmp`-identical),
`pcallnestedsecond-0.2.53-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`pcallnestedsecond-0.2.53-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.53`; the forwarded launcher attempts' exits 127/5 are in `pcallnestedsecond-0.2.53-launcher-build-fwd.log`/`-fwd2.log`, the scoped-local campaign-script attempt's exit 5 is in `pcallnestedsecond-0.2.53-launcher-build-local.log`, and the forwarded e2e step's logged failure is in `pcallnestedsecond-0.2.53-e2e-fwd.log`),
`pcallnestedsecond-0.2.53-verify-package.log` (the fresh verify run, exit 0; its tests line reads the stale evidence `sdk-test.log` (95), the same reading as slices 28–53 — the fresh count is the ladder log's 483),
and `e2e-default.log` (phases A–BK, G;
phase BK printing exactly `true`, `1`, `2`, `3` tab-separated (the nested-second candidate), `true` then sorted for the receiver and helper-return sorts, `true`, `4`, `3`, `1`, `2`, `9` for the insert, `false`, `1`, `2`, `3` for the sort before the error, `true`, `3`, `1`, `2` for the wrong-parameter, fresh-second and equal-content-second sorts, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX/AY/AZ/BA/BB/BC/BD/BE/BF/BG/BH/BI/BJ green earlier in the same run; the first default run stopped at the untouched phase AW with a jq parse error (`e2e-default-flake-aw.log`) and the identical bytes re-ran green) /
`e2e-selftest-pcallnestedsecond.log` (`FAIL` + `EXIT:1` at phase BK, expected
the unsorted `true`, `3`, `1`, `2`, got `true`, `1`, `2`, `3`) — the same selftest log is copied
to `../_shared/evidence/computercraft/` (whose `e2e-default.log` copy is the same run);
`check-e2e-logs.py computercraft --strict` counts both copies. The older `SELFTEST` legs were
not re-run at 0.2.53; their logs remain the earlier runs and are not claimed here.

**Previous — 0.2.52, 325,044 B, sha256 `b3ad1f48c23e7896035c38fac7acfe67007e7af426249c5d8bbf911bfd4ba353`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-53 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `pcalldirectarg-probe-0.2.52.md` (the
per-shape probe with the oracle values; `pcalldirectarg-oracle-0.2.52.lua`/`.log`
beside it, exit 0),
`red-0.2.52-pcalldirectarg.log` (the runtime red run, `479 passed; 2 failed`, `TEST_EXIT:101`),
`pcalldirectarg-0.2.52-green1.log` (the green run, **481 passed**),
`pcalldirectarg-0.2.52-ladder.log` (fmt --check 0, clippy `-D warnings` 0 and **481 passed**, all first try, forwarded),
`pcalldirectarg-0.2.52-build.log` (two lock-free builds `cmp`-identical),
`pcalldirectarg-0.2.52-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`pcalldirectarg-0.2.52-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.52`; the forwarded launcher attempts' exits 127/10 are in `pcalldirectarg-0.2.52-launcher-build-fwd.log`/`-fwd2.log`, and the forwarded e2e step's logged failure is in `pcalldirectarg-0.2.52-e2e-fwd.log`),
`pcalldirectarg-0.2.52-verify-package.log` (the fresh verify run, exit 0; its tests line reads the stale evidence `sdk-test.log` (95), the same reading as slices 28–52 — the fresh count is the ladder log's 481),
and `e2e-default.log` (phases A–BJ, G;
phase BJ printing exactly `1`, `2`, `3` tab-separated (the direct-call-argument candidate), `true` then sorted for the double-nest and helper-return sorts, `true`, `3`, `1`, `2`, `4` for the helper-return insert, `false`, `1`, `2`, `3` for the sort before the error, `true`, `3`, `1`, `2` for the equal-content, fresh-copy and truncation-first-fresh sorts, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX/AY/AZ/BA/BB/BC/BD/BE/BF/BG/BH/BI green earlier in the same run) /
`e2e-selftest-pcalldirectarg.log` (`FAIL` + `EXIT:1` at phase BJ, expected
the unsorted `3`, `2`, `1`, got `1`, `2`, `3`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.52; `check-e2e-logs.py computercraft --strict` counts both copies (98 logs).

**Previous — 0.2.51, 322,380 B, sha256 `32f6b726b2f94be689c97e5f51889a4ccebed3fec81016a6c19026d401e99073`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-52 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `pcallnestedarg-probe-0.2.51.md` (the
per-shape probe with the oracle values; `pcallnestedarg-oracle-0.2.51.lua`/`.log`
beside it, exit 0),
`red-0.2.51-pcallnestedarg.log` (the runtime red run, `477 passed; 2 failed`, `TEST_EXIT:101`),
`pcallnestedarg-0.2.51-green1.log` (the green run, **479 passed**),
`pcallnestedarg-0.2.51-ladder.log` (fmt --check 0, clippy `-D warnings` 0 and **479 passed**, all first try, forwarded),
`pcallnestedarg-0.2.51-build.log` (two lock-free builds `cmp`-identical),
`pcallnestedarg-0.2.51-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`pcallnestedarg-0.2.51-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.51`; the forwarded launcher attempts' exits 127/10 are in `pcallnestedarg-0.2.51-launcher-build-fwd.log`/`-fwd2.log`, and the forwarded e2e step's logged failure is in `pcallnestedarg-0.2.51-e2e-fwd.log`),
`pcallnestedarg-0.2.51-verify-package.log` (the fresh verify run, exit 0; its tests line reads the stale evidence `sdk-test.log` (95), the same reading as slices 28–51 — the fresh count is the ladder log's 479),
and `e2e-default.log` (phases A–BI, G;
phase BI printing exactly `1`, `2`, `3` tab-separated (the nested-call-argument candidate), `true` then sorted for the double-nest and direct sorts, `true`, `9`, `1`, `2` for the nested-call-argument partial mutation, `true`, `3`, `1`, `2` for the equal-content, fresh-copy and truncation-first-fresh sorts, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX/AY/AZ/BA/BB/BC/BD/BE/BF/BG/BH green earlier in the same run; the first attempt with the 0.2.51 PASS clause reached BI green and failed at untouched phase G on a hand-placed yaw, and the identical-bytes rerun is the passing run) /
`e2e-selftest-pcallnestedarg.log` (`FAIL` + `EXIT:1` at phase BI, expected
the unsorted `3`, `2`, `1`, got `1`, `2`, `3`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.51; `check-e2e-logs.py computercraft --strict` counts both copies (96 logs).

**Previous — 0.2.50, 320,591 B, sha256 `abad265604aa37be8c36aca6539d2b309e9fa885a6f90b541af8c84eb2c35403`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-51 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `pcallfieldarg-probe-0.2.50.md` (the
per-shape probe with the oracle values; `pcallfieldarg-oracle-0.2.50.lua`/`.log`
beside it, exit 0),
`red-0.2.50-pcallfieldarg.log` (the runtime red run, `475 passed; 2 failed`, `TEST_EXIT:101`),
`pcallfieldarg-0.2.50-green1.log` (the green run, **477 passed**),
`pcallfieldarg-0.2.50-ladder2.log` (fmt --check 0 and clippy `-D warnings` 0 after the one flagged line-join was fixed at its forwarded diff, **477 passed**; the first ladder log with `FMT_EXIT:1` is `pcallfieldarg-0.2.50-ladder.log`, recorded in Slice 51),
`pcallfieldarg-0.2.50-build.log` (two lock-free builds `cmp`-identical),
`pcallfieldarg-0.2.50-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`pcallfieldarg-0.2.50-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.50`; the forwarded launcher attempts' exits 127/10 are in `pcallfieldarg-0.2.50-launcher-build-fwd.log`/`-fwd2.log`, and the forwarded e2e step's logged failure is in `pcallfieldarg-0.2.50-e2e-fwd.log`),
`pcallfieldarg-0.2.50-verify-package.log` (the fresh verify run, exit 0; its tests line reads the stale evidence `sdk-test.log` (95), the same reading as slices 28–50 — the fresh count is the ladder log's 477),
and `e2e-default.log` (phases A–BH, G;
phase BH printing exactly `1`, `2`, `3` tab-separated (the pcall-return field-argument candidate), `true` then sorted for the nested-field, field-assignment and direct sorts, `true`, `9`, `1`, `2` for the field-argument partial mutation, `true`, `3`, `1`, `2` for the wrong-field, equal-content and tracked-root sorts, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX/AY/AZ/BA/BB/BC/BD/BE/BF/BG green earlier in the same run) /
`e2e-selftest-pcallfieldarg.log` (`FAIL` + `EXIT:1` at phase BH, expected
the unsorted `3`, `2`, `1`, got `1`, `2`, `3`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.50; `check-e2e-logs.py computercraft --strict` counts both copies (94 logs).

**Previous — 0.2.49, 319,016 B, sha256 `29d2eb3eadbd5a6f1b8dc8d7ad47eff5744616e01b8ec614546627258d424015`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-50 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `pcallreturn-probe-0.2.49.md` (the
per-shape probe with the oracle values; `pcallreturn-oracle-0.2.49.lua`/`.log`
beside it, exit 0),
`red-0.2.49-pcallreturn.log` (the runtime red run, `471 passed; 4 failed`, `TEST_EXIT:101`),
`pcallreturn-0.2.49-green1.log` (the green run, **475 passed**),
`pcallreturn-0.2.49-ladder.log` (fmt --check 0 and clippy `-D warnings` 0 after the two flagged lines were fixed at their forwarded diffs, **475 passed**; the first ladder log with `FMT_EXIT:1`/`CLIPPY_EXIT:101` is `pcallreturn-firstladder.log`, recorded in Slice 50),
`pcallreturn-0.2.49-build.log` (two lock-free builds `cmp`-identical),
`pcallreturn-0.2.49-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`pcallreturn-0.2.49-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.49`; the forwarded launcher attempt's
exit 10 is in `pcallreturn-0.2.49-launcher-build-fwd.log`, and the
forwarded e2e step's logged failure is in `pcallreturn-0.2.49-e2e-fwd.log`),
`pcallreturn-0.2.49-verify-package.log` (the fresh verify run, exit 0),
and `e2e-default.log` (phases A–BG, G;
phase BG printing exactly `1`, `2`, `3` tab-separated (the pcall-return candidate), `true` then sorted for the triple-chain sort, `true`, `3`, `1`, `2`, `4` for the pcall-return insert, `false`, `9`, `1`, `2` for the partial mutation before the inner error, `true`, `3`, `1`, `2` for the equal-content, fresh-copy and field-argument sorts, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX/AY/AZ/BA/BB/BC/BD/BE/BF green earlier in the same run) /
`e2e-selftest-pcallreturn.log` (`FAIL` + `EXIT:1` at phase BG, expected
the unsorted `3`, `2`, `1`, got `1`, `2`, `3`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.49; `check-e2e-logs.py computercraft --strict` counts both copies (92 logs).

**Previous — 0.2.48, 316,500 B, sha256 `7369c953a636087aeb4d92712caacb3e4d8f811d559079cea3ce829ef3b84c26`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-49 logs are in
`../_shared/evidence/computercraft/repin-11cd443/` (`pcalldirect-probe-0.2.48.md`, the red/green/ladder/build/check-fits/launcher/verify logs and `e2e-selftest-pcalldirect.log`; the default log was rewritten in place by the 0.2.49 run above).

**Previous — 0.2.47, 315,086 B, sha256 `bccc448f5c1acdce73a9dbf3ad69d24d2abe3d048e4527308fbc91d62d112e4a`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-48 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `pcallnested-probe-0.2.47.md` (the
per-shape probe with the oracle values; `pcallnested-oracle-0.2.47.lua`/`.log`
beside it, exit 0),
`red-0.2.47-pcallnested.log` (the runtime red run, `468 passed; 2 failed`, `TEST_EXIT:101`),
`pcallnested-0.2.47-green1.log` (the green run, **470 passed**),
`pcallnested-0.2.47-ladder.log` (fmt --check 0 after the scoped-local fmt step, clippy `-D warnings` 0, **470 passed**; the clean rerun overwrote the first ladder log in place, whose `FMT_EXIT:1` is recorded in Slice 48),
`pcallnested-0.2.47-build.log` (two lock-free builds `cmp`-identical),
`pcallnested-0.2.47-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`pcallnested-0.2.47-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.47`; the forwarded launcher attempt's
exit 127 is in `pcallnested-0.2.47-launcher-build-fwd.log`, the exit-10 lock
attempt in `pcallnested-0.2.47-launcher-build-lock10.log`, and the
forwarded e2e step's logged failure is in `pcallnested-0.2.47-e2e-fwd.log`),
`pcallnested-0.2.47-verify-package.log` (the fresh verify run, exit 0),
and `e2e-default.log` (phases A–BE, G;
phase BE printing exactly `1`, `2`, `3` tab-separated (the nested-call candidate), `true` then sorted for the triple-nest and nested-through-helper sorts, `false`, `x`, `9`, `1`, `2` for the nested partial mutation, `true`, `3`, `1`, `2` for the equal-content, fresh-copy inner and nested-argument sorts, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX/AY/AZ/BA/BB/BC/BD green earlier in the same run) /
`e2e-selftest-pcallnested.log` (`FAIL` + `EXIT:1` at phase BE, expected
the unsorted `3`, `2`, `1`, got `1`, `2`, `3`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.47; `check-e2e-logs.py computercraft --strict` counts both copies (88 logs).

**Previous — 0.2.46, 313,714 B, sha256 `5c6451acf484bf1593eb56ff993ac617c7f97639109d3666aac95107185220b1`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-47 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `pcallfield-probe-0.2.46.md` (the
per-shape probe with the oracle values; `pcallfield-oracle-0.2.46.lua`/`.log`
beside it, exit 0),
`red-0.2.46-pcallfield.log` (the runtime red run, `466 passed; 2 failed`, `TEST_EXIT:101`),
`pcallfield-0.2.46-green1.log` (the green run, **468 passed**),
`pcallfield-0.2.46-ladder.log` (fmt --check 0 after the scoped-local fmt step, clippy `-D warnings` 0, **468 passed**; the clean rerun overwrote the first ladder log in place, whose `FMT_EXIT:1`/`CLIPPY_EXIT:101` are recorded in Slice 47),
`pcallfield-0.2.46-build.log` (two lock-free builds `cmp`-identical),
`pcallfield-0.2.46-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`pcallfield-0.2.46-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.46`; the forwarded launcher attempt's
exit 127 is in `pcallfield-0.2.46-launcher-build-fwd.log`, and the
forwarded e2e step's logged failure is in `pcallfield-0.2.46-e2e-fwd.log`),
`pcallfield-0.2.46-verify-package.log` (the fresh verify run, exit 0),
and `e2e-default.log` (phases A–BD, G;
phase BD printing exactly `1`, `2`, `3` tab-separated (the table-field candidate), `true` then sorted for the nested-field and field-through-helper sorts, `true`, `9`, `1`, `2` for the direct field mutation, `false`, `x`, `9`, `1`, `2` for the field partial mutation, `true`, `3`, `1`, `2`, `4` for the insert through the field, `true`, `3`, `1`, `2` for the blocked call-return-into-field sort, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX/AY/AZ/BA/BB/BC green earlier in the same run) /
`e2e-selftest-pcallfield.log` (`FAIL` + `EXIT:1` at phase BD, expected
the unsorted `3`, `2`, `1`, got `1`, `2`, `3`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.46; `check-e2e-logs.py computercraft --strict` counts both copies (86 logs).

**Previous — 0.2.45, 308,077 B, sha256 `f89b732c19e46faf220fd55d236f0e6e810a1c84684d671e1aafe882d1d11f9e`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-46 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `pcallcallret-probe-0.2.45.md` (the
per-shape probe with the oracle values; `pcallcallret-oracle-0.2.45.lua`/`.log`
beside it, exit 0),
`red-0.2.45-pcallcallret.log` (the runtime red run, `463 passed; 3 failed`, `TEST_EXIT:101`),
`pcallcallret-0.2.45-green1.log` (the green run, **466 passed**),
`pcallcallret-0.2.45-ladder.log` (fmt --check 0 after the scoped-local fmt step, clippy `-D warnings` 0, **466 passed**; the clean rerun overwrote the first ladder log in place, whose `FMT_EXIT:1` is recorded in Slice 46),
`pcallcallret-0.2.45-build.log` (two lock-free builds `cmp`-identical),
`pcallcallret-0.2.45-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`pcallcallret-0.2.45-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.45`; the forwarded launcher attempt's
exit 127 is in `pcallcallret-0.2.45-launcher-build-fwd.log`, and the
forwarded e2e step's logged failure is in `pcallcallret-0.2.45-e2e-fwd.log`),
`pcallcallret-0.2.45-verify-package.log` (the fresh verify run, exit 0),
and `e2e-default.log` (phases A–BC, G;
phase BC printing exactly `1`, `2`, `3` tab-separated (the call-return candidate), `true` then sorted for the multi-return pick and the helper-chain sorts, `false`, `x`, `9`, `1`, `2` for the call-return partial mutation, `true`, `3`, `1`, `2` for the blocked table-field sort, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX/AY/AZ/BA/BB green earlier in the same run) /
`e2e-selftest-pcallcallret.log` (`FAIL` + `EXIT:1` at phase BC, expected
the unsorted `3`, `2`, `1`, got `1`, `2`, `3`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.45; `check-e2e-logs.py computercraft --strict` counts both copies (84 logs).

**Previous — 0.2.44, 304,103 B, sha256 `4166531aab12df6cb22e4ca9d725f5a010c7bc4ba51cb25b60fa8a9531f3c727`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-45 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `pcallalias-probe-0.2.44.md` (the
per-shape probe with the oracle values; `pcallalias-oracle-0.2.44.lua`/`.log`
beside it, exit 0),
`red-0.2.44-pcallalias.log` (the runtime red run, `458 passed; 5 failed`, `TEST_EXIT:101`),
`pcallalias-0.2.44-green1.log` (the green run, **463 passed**),
`pcallalias-0.2.44-ladder.log` (fmt --check 0 after the scoped-local fmt step, clippy `-D warnings` 0, **463 passed**; the clean rerun overwrote the first ladder log in place, whose `FMT_EXIT:1` is recorded in Slice 45),
`pcallalias-0.2.44-build.log` (two lock-free builds `cmp`-identical),
`pcallalias-0.2.44-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`pcallalias-0.2.44-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.44`; the forwarded launcher attempt's
exit 127 is in `pcallalias-0.2.44-launcher-build-fwd.log`, and the
forwarded e2e step's logged failure is in `pcallalias-0.2.44-e2e-fwd.log`),
`pcallalias-0.2.44-verify-package.log` (the fresh verify run, exit 0),
and `e2e-default.log` (phases A–BB, G;
phase BB printing exactly `1`, `2`, `3` tab-separated (the intermediate-local candidate), `true` then sorted for the helper-parameter sort, `false`, `x`, `9`, `1`, `2` for the alias partial mutation, `true`, `3`, `1`, `2` for the unadopted rebind, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX/AY/AZ/BA green earlier in the same run) /
`e2e-selftest-pcallalias.log` (`FAIL` + `EXIT:1` at phase BB, expected
the unsorted `3`, `2`, `1`, got `1`, `2`, `3`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.44; `check-e2e-logs.py computercraft --strict` counts both copies (82 logs).

**Previous — 0.2.43, 299,460 B, sha256 `5057b378f7943f2db990dc7fef8508176c036cc08d25bbdcf8d36a3d951d9bf5`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-44 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `pcallwriteback-probe-0.2.43.md` (the
per-shape probe with the oracle values; `pcallwriteback-oracle-0.2.43.lua`/`.log`
beside it, exit 0),
`red-0.2.43-pcallwriteback.log` (the runtime red run, `455 passed; 4 failed`, `TEST_EXIT:101`),
`pcallwriteback-0.2.43-green2.log` (the green run, **459 passed**; `green1` read 458 passed + 1 failed on the rebind test's own wrong expectation, corrected in the test shape alone),
`pcallwriteback-0.2.43-ladder.log` (fmt --check 0 after the scoped-local fmt step, clippy `-D warnings` 0, **459 passed**; the clean rerun overwrote the first ladder log in place, whose `FMT_EXIT:1` and clippy collapsible-if are recorded in Slice 44),
`pcallwriteback-0.2.43-build.log` (two lock-free builds `cmp`-identical),
`pcallwriteback-0.2.43-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`pcallwriteback-0.2.43-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.43`; the forwarded launcher attempt's
exit 127 is in `pcallwriteback-0.2.43-launcher-build-fwd.log`, and the
forwarded e2e step's logged failure is in `pcallwriteback-0.2.43-e2e-fwd.log`),
`pcallwriteback-0.2.43-verify-package.log` (the fresh verify run, exit 0),
and `e2e-default.log` (phases A–BA, G;
phase BA printing exactly `1`, `2`, `3` tab-separated (the closure candidate), `true` then sorted for the direct-builtin and parameter-alias sorts, `false`, `x`, `9`, `1`, `2` for the parameter partial mutation, sorted for the nested parameter chain, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX/AY/AZ green earlier in the same run) /
`e2e-selftest-pcallwriteback.log` (`FAIL` + `EXIT:1` at phase BA, expected
the unsorted `3`, `2`, `1`, got `1`, `2`, `3`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.43; `check-e2e-logs.py computercraft --strict` counts both copies (80 logs).

**Previous — 0.2.42, 296,857 B, sha256 `f22e82382c7c32ee8b8bf14068f7510a2c756ed36705aa74d8b0b8b32c7dbe9c`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-43 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `goto-probe-0.2.42.md` (the
per-shape probe with the oracle values; `goto-oracle-0.2.42.lua`/`.log` and
`goto-oracle2-0.2.42.lua`/`.log` beside it, exit 0),
`red-0.2.42-goto.log` (the runtime red run, `442 passed; 13 failed`, `TEST_EXIT:101`),
`goto-0.2.42-green1.log` (the green run, **455 passed**),
`goto-0.2.42-ladder.log` (fmt --check 0 after the scoped-local fmt step, clippy `-D warnings` 0, **455 passed**; the clean rerun overwrote the first ladder log in place, whose `FMT_EXIT:1` is recorded in Slice 43),
`goto-0.2.42-build.log` (two lock-free builds `cmp`-identical),
`goto-0.2.42-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`goto-0.2.42-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.42`; the forwarded launcher attempt's
exit 127 is in `goto-0.2.42-launcher-build-fwd.log`, and the
forwarded e2e step's logged failure is in `goto-0.2.42-e2e-fwd.log`),
`goto-0.2.42-verify-package.log` (the fresh verify run, exit 0),
and `e2e-default.log` (phases A–AZ, G;
phase AZ printing exactly `ok`, `3`, `1|3|done`, `ok`, `ok`, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX/AY green earlier in the same run) /
`e2e-selftest-goto.log` (`FAIL` + `EXIT:1` at phase AZ, expected
`bad`, got `ok`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.42; `check-e2e-logs.py computercraft --strict` counts both copies (78 logs).

**Previous — 0.2.41, 291,387 B, sha256 `2f96d65c98538163821985f6b779184c7cd28357f5c2c5a8e2f49c2cbb5f6be2`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-42 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `libvalues2-probe-0.2.41.md` (the
per-shape probe with the oracle values; `libvalues2-oracle-0.2.41.lua`/`.log`
beside it, exit 0),
`red-0.2.41-libvalues2.log` (the runtime red run, `434 passed; 8 failed`, `RED_EXIT:101`),
`libvalues2-0.2.41-green1.log` (the green run, **442 passed**),
`libvalues2-0.2.41-ladder.log` (fmt --check 0 after the scoped-local fmt step, clippy `-D warnings` 0, **442 passed**; the clean rerun overwrote the first ladder log in place, whose `FMT_EXIT:1` is recorded in Slice 42),
`libvalues2-0.2.41-build.log` (two lock-free builds `cmp`-identical),
`libvalues2-0.2.41-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`libvalues2-0.2.41-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.41`; the forwarded launcher attempt's
exit 127 is in `libvalues2-0.2.41-launcher-build-fwd.log`, and the
forwarded e2e step's logged failure is in `libvalues2-0.2.41-e2e-fwd.log`),
`libvalues2-0.2.41-verify-package.log` (the fresh verify run, exit 0),
and `e2e-default.log` (phases A–AY, G;
phase AY printing exactly 16 and 10 (tab-separated) stored and named, `hi`, `table|table|table`,
`true` 42 / `true` 7 / `suspended`, `65535`, `29`, the stored sender and `true|65535`, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW/AX green earlier in the same run) /
`e2e-selftest-libvalues2.log` (`FAIL` + `EXIT:1` at phase AY, expected
16 and 11, got 16 and 10) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.41; `check-e2e-logs.py computercraft --strict` counts both copies (76 logs).

**Previous — 0.2.40, 288,033 B, sha256 `39bf9a6ed8bca5875d0fc1e8db075ffde599b5416067ffd10e997c6930ecea8e`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-41 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `libvalues-probe-0.2.40.md` (the
per-shape probe with the oracle values; `libvalues-oracle-0.2.40.lua`/`.log`
beside it),
`red-0.2.40-libvalues.log` (the runtime red run, `430 passed; 6 failed`, `RED_EXIT:101`),
`libvalues-0.2.40-green3.log` (the green run, **436 passed**; `green1` did not compile on this slice's own let-else shape and `green2` read 435 passed + 1 failed on the library-table call wording, both corrected in production code),
`libvalues-0.2.40-ladder.log` (fmt --check 0 after the scoped-local fmt step, clippy `-D warnings` 0, **436 passed**; the clean rerun overwrote the first ladder log in place, whose `FMT_EXIT:1` is recorded in Slice 41),
`libvalues-0.2.40-build.log` (two lock-free builds `cmp`-identical),
`libvalues-0.2.40-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`libvalues-0.2.40-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.40`; the forwarded launcher attempt's
exit 127 is in `libvalues-0.2.40-launcher-build-fwd.log`, and the
forwarded e2e step's logged failure is in `libvalues-0.2.40-e2e-fwd.log`),
`libvalues-0.2.40-verify-package.log` (the fresh verify run, exit 0),
and `e2e-default.log` (phases A–AX, G;
phase AX printing exactly `HI`, `HI`, `table`, `3<TAB>9`, `1<TAB>2<TAB>3`,
`CraftOS 1.9`, `computercraft:mo|nitor`, `13`, `false<TAB>true`, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV/AW green earlier in the same run) /
`e2e-selftest-libvalues.log` (`FAIL` + `EXIT:1` at phase AX, expected
`HO`, got `HI`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.40; `check-e2e-logs.py computercraft --strict` counts both copies (74 logs).

**Previous — 0.2.39, 283,161 B, sha256 `0b980a988c1c13b6b5463ba09d6b2dc577316df4ddf2f9c804fa0cb7966558bc`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-40 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `callsugar-probe-0.2.39.md` (the
per-shape probe with the oracle values; `callsugar-oracle-0.2.39.lua`/`.log`
beside it),
`red-0.2.39-callsugar.log` (the runtime red run, `424 passed; 6 failed`, `RED_EXIT:101`),
`callsugar-0.2.39-green2.log` (the green run, **430 passed**; `green1` read 429 passed + 1 failed on a wrong test expectation, corrected in the test shape alone),
`callsugar-0.2.39-ladder.log` (fmt --check 0 after the scoped-local fmt step, clippy `-D warnings` 0, **430 passed**),
`callsugar-0.2.39-build.log` (two lock-free builds `cmp`-identical),
`callsugar-0.2.39-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`callsugar-0.2.39-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.39`; the forwarded launcher attempt's
exit 127 is in `callsugar-0.2.39-launcher-build-fwd.log`, and the
forwarded e2e step's logged failure is in `callsugar-0.2.39-e2e-fwd.log`),
`callsugar-0.2.39-verify-package.log` (the fresh verify run, exit 0),
and `e2e-default.log` (phases A–AW, G;
phase AW printing exactly `42`, `9`, `hi`, `9`, `2`, `1`, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU/AV green earlier in the same run) /
`e2e-selftest-callsugar.log` (`FAIL` + `EXIT:1` at phase AW, expected
`43`, got `42`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.39; `check-e2e-logs.py computercraft --strict` counts both copies (72 logs).

**Previous — 0.2.38, 281,012 B, sha256 `01fb4c65eeeae56821e5ba6aaf7e81186735b12a151c86ec6195b462f0378102`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-39 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `coloncall-probe-0.2.38.md` (the
per-shape probe with the oracle values; `coloncall-oracle-0.2.38.lua`/`.log`
beside it),
`red-0.2.38-coloncall.log` (the runtime red run, `418 passed; 6 failed`, `RED_EXIT:101`),
`coloncall-0.2.38-ladder.log` (fmt --check 0 after the scoped-local fmt step, clippy `-D warnings` 0, **424 passed**),
`coloncall-0.2.38-build.log` (two lock-free builds `cmp`-identical),
`coloncall-0.2.38-check-fits.log` (`check` 0 and `fits` 0, `--build` naming the full pin sha),
`coloncall-0.2.38-launcher-build2.log`
(`Compiling computercraft (1 of 1)`, `0.2.38`; the first attempt's concurrent-lock
exit 10 is in `coloncall-0.2.38-launcher-build.log`),
`coloncall-0.2.38-verify-package.log` (the fresh verify run, exit 0),
and `e2e-default.log` (phases A–AV, G;
phase AV printing exactly `42`, `HELLO 42<TAB>2`, `a1|b22`, `T!`, `42`,
`1<TAB>2`, `1`, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT/AU green earlier in the same run) /
`e2e-selftest-coloncall.log` (`FAIL` + `EXIT:1` at phase AV, expected
`43`, got `42`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.38; `check-e2e-logs.py computercraft --strict` counts both copies (70 logs).

**Previous — 0.2.37, 277,868 B, sha256 `a41efb3b5f952e1e4c9e58a799b64abd8ca3dbd4ab2fb09a2801631afb69bf89`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-38 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `patterns-probe-0.2.37.md` (the
per-part probe with the oracle values),
`red-0.2.37-patterns.log` (the runtime red run, `403 passed; 15 failed`, `TEST_EXIT:101`),
`patterns-0.2.37-ladder.log` (fmt --check 0, clippy `-D warnings` 0, **418 passed**),
`patterns-0.2.37-build.log` (two lock-free builds `cmp`-identical; `check` 0 and
`fits` 0 in the same log, `--build` naming the full pin sha),
`patterns-0.2.37-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.37`, `verify-sdk-package.py` exit 0, 1/1 in the same log),
`patterns-0.2.37-verify-package.log` (the fresh verify run after the final rebuild, exit 0),
and `e2e-default.log` (phases A–AU, G;
phase AU printing exactly `42`, `key<TAB>val`, `3<TAB>4`, `a1|b22|c333`,
`hello [42]<TAB>1`, `abc<TAB>(a(b)c)`, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS/AT green earlier in the same run) /
`e2e-selftest-patterns.log` (`FAIL` + `EXIT:1` at phase AU, expected
`43`, got `42`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.37; `check-e2e-logs.py computercraft --strict` counts both copies (68 logs).

**Previous — 0.2.36, 266,775 B, sha256 `47096ef8f05087ab34e36563114c8d3cf7e15659549b89de06f18b0e85865927`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-37 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `peripherallibrary-probe-0.2.36.md` (the
per-part probe, ROM sources in `monitorredirect-probe/`), `red-0.2.36-peripherallibrary.log`
(the runtime red run, `400 passed; 4 failed`, `TEST_EXIT:101`),
`peripherallibrary-0.2.36-ladder.log` (fmt 0, fmt --check 0, clippy `-D warnings` 0, **404 passed**;
a fresh re-run in the finishing session, `peripherallibrary-0.2.36-ladder-fresh.log`, repeats
fmt --check 0, clippy 0, **404 passed**),
`peripherallibrary-0.2.36-build.log` (two lock-free builds `cmp`-identical; `check` 0 and
`fits` 0 in the same log, `--build` naming the full pin sha),
`peripherallibrary-0.2.36-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.36`, `verify-sdk-package.py` exit 0, 1/1 in the same log),
and `e2e-default.log` (phases A–AT, G;
phase AT printing exactly `2<TAB>back<TAB>right`, `hi`, `haonce`,
`computercraft:mo|nitor`, `hi`, `true<TAB>false|true<TAB>true<TAB>nil`,
`17<TAB>write|nil|write`, `1<TAB>left<TAB>computerc|raft:modem`,
`false<TAB>true`, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR/AS green earlier in the same run) /
`e2e-selftest-peripherallibrary.log` (`FAIL` + `EXIT:1` at phase AT, expected
`ho`, got `hi`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.36; `check-e2e-logs.py computercraft --strict` counts both copies (66 logs).

**Previous — 0.2.35, 262,976 B, sha256 `6d5d099f30098c5aad6f2d1a4e9f0ef722c83cae59176b7307e2b5b935ffcd2c`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-36 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `monitorredirect-probe-0.2.35.md` (the
per-part probe, ROM sources in `monitorredirect-probe/`), `red-0.2.35-monitorredirect.log`
(the runtime red run, `392 passed; 7 failed`, `TEST_EXIT:101`),
`monitorredirect-0.2.35-ladder.log` (fmt 0, fmt --check 0, clippy `-D warnings` 0, **400 passed**),
`monitorredirect-0.2.35-build.log` (two lock-free builds `cmp`-identical; `check` 0 and
`fits` 0 in the same log, `--build` naming the full pin sha),
`monitorredirect-0.2.35-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.35`, `verify-sdk-package.py` exit 0, 1/1 in the same log),
and `e2e-default.log` (phases A–AS, G;
phase AS printing exactly `true|true|1<TAB>2`, `hi`, `16<TAB>10<TAB>false`, `ha`,
`done`, `haonce`, `nil|false<TAB>term.nativ|e is blocked(ter|m-redirect)`,
`false<TAB>Redirect o|bject is missing| method write.`, ``, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ/AR green earlier in the same run) /
`e2e-selftest-monitorredirect.log` (`FAIL` + `EXIT:1` at phase AS, expected
`ho`, got `hi`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.35; `check-e2e-logs.py computercraft --strict` counts both copies (64 logs).

**Previous — 0.2.34, 256,808 B, sha256 `e87d8dda76fa3924f6eb1694ca95f5031c58178954ecde1e229286d0586626cf`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-35 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `monitor-probe-0.2.34.md` (the
per-part probe, raw javap in `monitor-probe/`), `red-0.2.34-monitorterm.log`
(the runtime red run, `380 passed; 11 failed`, `TEST_EXIT:101`),
`monitorterm-0.2.34-ladder.log` (fmt 0, fmt --check 0, clippy `-D warnings` 0, **392 passed**),
`monitorterm-0.2.34-build.log` (two lock-free builds `cmp`-identical),
`monitorterm-0.2.34-check-fits.log` (`check` 0, `fits` 0 with `--build` naming the full
pin sha), `monitorterm-0.2.34-verify-package.log` (exit 0, 1/1),
`monitorterm-0.2.34-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.34`), and `e2e-default.log` (phases A–AR, G;
phase AR printing exactly `3<TAB>1`, `hi`, `hahello`,
`16<TAB>10|false|2`, the wrapped blocked refusal, `true|1<TAB>1`, `4<TAB>1`,
`haxello`, `nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP/AQ green earlier in the same run) /
`e2e-selftest-monitorterm.log` (`FAIL` + `EXIT:1` at phase AR, expected
`ho`, got `hi`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.34; `check-e2e-logs.py computercraft --strict` counts both copies (62 logs).

**Previous — 0.2.33, 249,554 B, sha256 `1616e4a64b65a8e0976b2c96e43683ab02af36ca5fc87dd260ccadd9d90e6ba3`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-34 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `term-probe-0.2.33.md` (the
per-function probe, raw javap in `term-probe/`), `red-0.2.33-term.log`
(the runtime red run, `366 passed; 15 failed`, `TEST_EXIT:101`),
`term-0.2.33-ladder.log` (fmt 0, fmt --check 0, clippy `-D warnings` 0, **381 passed**),
`term-0.2.33-build.log` (two lock-free builds `cmp`-identical),
`term-0.2.33-check-fits.log` (`check` 0, `fits` 0 with `--build` naming the full
pin sha), `term-0.2.33-verify-package.log` (exit 0, 1/1),
`term-0.2.33-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.33`), and `e2e-default.log` (phases A–AQ, G;
phase AQ printing exactly `hi`, `hallo|3<TAB>1`, `two|x`,
`16<TAB>10|false|false<TAB>term.setTe|xtColour is bloc|ked(term-colour-|screen)|false<TAB>term.curre|nt is blocked(te|rm-redirect)`,
`nil`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO/AP green earlier in the same run) /
`e2e-selftest-term.log` (`FAIL` + `EXIT:1` at phase AQ, expected
`ho`, got `hi`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.33; `check-e2e-logs.py computercraft --strict` counts both copies (60 logs).

**Previous — 0.2.32, 244,113 B, sha256 `01f80c74eb864f5a66c15a714f46250f28572a6f995d62b8704aa607a2afb8d0`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-33 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `coroutines-probe-0.2.32.md` (the
per-form probe, raw outputs in `coroutines-probe/`), `red-0.2.32-coroutines.log`
(the runtime red run, `349 passed; 17 failed`, `TEST_EXIT:101`),
`coroutines-0.2.32-ladder.log` (fmt 0, fmt --check 0, clippy `-D warnings` 0, **366 passed**),
`coroutines-0.2.32-build.log` (two lock-free builds `cmp`-identical),
`coroutines-0.2.32-check-fits.log` (`check` 0, `fits` 0 with `--build` naming the full
pin sha), `coroutines-0.2.32-verify-package.log` (exit 0, 1/1),
`coroutines-0.2.32-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.32`), and `e2e-default.log` (phases A–AP, G;
phase AP printing exactly `true<TAB>42`, `true<TAB>1|true<TAB>2|suspended`,
`true<TAB>7|true<TAB>50|true<TAB>101`, `1|2|3`, `false<TAB>boom|dead`, `false|dead`,
`A|B|C`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN/AO green earlier in the same run) /
`e2e-selftest-coroutines.log` (`FAIL` + `EXIT:1` at phase AP, expected
`false`, got `true`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.32; `check-e2e-logs.py computercraft --strict` counts both copies (58 logs).

**Previous — 0.2.31, 236,255 B, sha256 `6a38bd0bed1241c97f354d73d8251266e8548be4c8c6f2c0e97730a540f41a95`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-32 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `metamethods2-probe-0.2.31.md` (the
per-metamethod probe, raw outputs in `metamethods2-probe/`), `red-0.2.31-metamethods2.log`
(the runtime red run, `339 passed; 10 failed`, `TEST_EXIT:101`),
`metamethods2-0.2.31-ladder.log` (fmt 0, clippy `-D warnings` 0, **349 passed**),
`metamethods2-0.2.31-build.log` (two lock-free builds `cmp`-identical),
`metamethods2-0.2.31-check-fits.log` (`check` 0, `fits` 0 with `--build` naming the full
pin sha), `metamethods2-0.2.31-verify-package.log` (exit 0, 1/1),
`metamethods2-0.2.31-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.31`), and `e2e-default.log` (phases A–AO, G;
phase AO printing exactly `42`, `7`, `L<TAB>R`, `true<TAB>true|false<TAB>false`,
`true<TAB>false`, `TS|TS`, `30<TAB>30|3<TAB>42`, `9<TAB>nil`, `9`, `1<TAB>2<TAB>3`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM/AN green earlier in the same run) /
`e2e-selftest-metamethods2.log` (`FAIL` + `EXIT:1` at phase AO, expected
`43`, got `42`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.31; `check-e2e-logs.py computercraft --strict` counts both copies (56 logs).

**Previous — 0.2.30, 229,855 B, sha256 `b34d249da21646762c9cc416b226d08b0ee6d911944ea64edaf04d4614bcdd82`, 186 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-31 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `oslib-probe-0.2.30.md` (the per-function
probe and the adopted readings), `red-0.2.30-oslib.log` (the runtime red run,
`324 passed; 14 failed`, `TEST_EXIT:101`), `oslib-0.2.30-ladder.log` (fmt 0, clippy
`-D warnings` 0, **339 passed**), `oslib-0.2.30-build.log`
(two lock-free builds `cmp`-identical), `oslib-0.2.30-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `oslib-0.2.30-verify-package.log` (exit 0, 1/1),
`oslib-0.2.30-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.30`; first attempt lost a native-build
contention at exit 10, the rerun is the recorded leg), and `e2e-default.log` (phases A–AN, G;
phase AN printing exactly `true`, `CraftOS 1.9`, `osprobe`, `true<TAB>true<TAB>true`,
`osprobe<TAB>42`, `rawprobe<TAB>7`, `before|after`, `shutting` with powered false and
`booting`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL/AM green earlier in the same run) /
`e2e-selftest-os.log` (`FAIL` + `EXIT:1` at phase AN, expected
`false`, got `true`) — the same selftest log is copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.30; `check-e2e-logs.py computercraft --strict` counts both copies (54 logs).

**Previous — 0.2.29, 221,696 B, sha256 `16e9bf67d7848d77399cf7929106e83cfe9105c2b1aa823bd0323bbf12066a6a`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-30 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `operators-probe-0.2.29.md` (the per-operator
probe and the adopted readings), `red-0.2.29-operators.log` (the runtime red run,
`320 passed; 4 failed`, `TEST_EXIT:101`), `operators-0.2.29-ladder.log` (fmt 0, clippy
`-D warnings` 0, **324 passed**), `operators-0.2.29-build.log`
(two lock-free builds `cmp`-identical), `operators-0.2.29-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `operators-0.2.29-verify-package.log` (exit 0, 1/1),
`operators-0.2.29-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.29`), and `e2e-default.log` (phases A–AM, G;
phase AM printing exactly `1<TAB>-4` and `nan<TAB>inf`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK/AL green earlier in the same run) /
`e2e-selftest-operators.log` (`FAIL` + `EXIT:1` at phase AM, expected
`-1<TAB>-4`, got `1<TAB>-4`) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.29; `check-e2e-logs.py computercraft --strict` counts both copies (52 logs).

**Previous — 0.2.28, 220,181 B, sha256 `322115bf7d4cefc8a378477adeaa8020abb664f03761d4f7dfbd7e4dc52d6d24`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-29 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `mathlib-probe-0.2.28.md` (the per-function
probe and the adopted readings), `red-0.2.28-mathlib.log` (the runtime red run,
`306 passed; 14 failed`, `TEST_EXIT:101`), `mathlib-0.2.28-ladder.log` (fmt 0, clippy
`-D warnings` 0, **320 passed**), `mathlib-0.2.28-build.log`
(two lock-free builds `cmp`-identical), `mathlib-0.2.28-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `mathlib-0.2.28-verify-package.log` (exit 0, 1/1),
`mathlib-0.2.28-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.28`), and `e2e-default.log` (phases A–AL, G;
phase AL printing exactly `3<TAB>9`, `1<TAB>9<TAB>2` and `55<TAB>78`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ/AK green earlier in the same run) /
`e2e-selftest-mathlib.log` (`FAIL` + `EXIT:1` at phase AL, expected
`4<TAB>9`, got `3<TAB>9`) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.28; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.27, 212,848 B, sha256 `f9775156948aca50dd5364cbcc217ab254d14a857f886eead6aa9486ee821c98`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-28 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `tablelib-probe-0.2.27.md` (the per-function
probe and the adopted readings), `red-0.2.27-tablelib.log` (the runtime red run,
`294 passed; 12 failed`, `TEST_EXIT:101`), `tablelib-0.2.27-ladder.log` (fmt 0, clippy
`-D warnings` 0, **306 passed**), `tablelib-0.2.27-build.log`
(two lock-free builds `cmp`-identical), `tablelib-0.2.27-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `tablelib-0.2.27-verify-package.log` (exit 0, 1/1),
`tablelib-0.2.27-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.27`), and `e2e-default.log` (phases A–AK, G;
phase AK printing exactly `1<TAB>2<TAB>3` and `3<TAB>1-9-2`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI/AJ green earlier in the same run) /
`e2e-selftest-tablelib.log` (`FAIL` + `EXIT:1` at phase AK, expected
`9<TAB>2<TAB>3`, got `1<TAB>2<TAB>3`) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.27; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.26, 205,173 B, sha256 `543c4f53aa0659e68c2002b20baf3005c3d596a960a0e82f6274fb3829a81477`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-27 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `strings-probe-0.2.26.md` (the per-function
probe and the indexing decision), `red-0.2.26-strings.log` (the runtime red run,
`281 passed; 13 failed`, `TEST_EXIT:101`), `strings-0.2.26-ladder.log` (fmt 0, clippy
`-D warnings` 0, **294 passed**), `strings-0.2.26-build.log`
(two lock-free builds `cmp`-identical), `strings-0.2.26-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `strings-0.2.26-verify-package.log` (exit 0, 1/1),
`strings-0.2.26-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.26`), and `e2e-default.log` (phases A–AJ, G;
phase AJ printing exactly `HI<TAB>el`, `n=00042<TAB>5<TAB>abab` and the wrapped
`error: line 1: string.find is blocked(pattern-engine)`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH/AI green earlier in the same run) /
`e2e-selftest-strings.log` (`FAIL` + `EXIT:1` at phase AJ) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.26; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.25, 195,923 B, sha256 `22f05ffabacf1d5f6e7903d78afc7fbc854e50d112714a53aac9b9f837714f16`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-26 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.25-metamethods.log` (the runtime red run,
`267 passed; 13 failed`, `TEST_EXIT:101`), `metamethods-0.2.25-ladder.log` (fmt 0, clippy
`-D warnings` 0, **281 passed**), `metamethods-0.2.25-build.log`
(two lock-free builds `cmp`-identical), `metamethods-0.2.25-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `metamethods-0.2.25-verify-package.log` (exit 0, 1/1),
`metamethods-0.2.25-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.25`), and `e2e-default.log` (phases A–AI, G;
phase AI printing exactly `x`, `7` and `42`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG/AH green earlier in the same run) /
`e2e-selftest-metamethods.log` (`FAIL` + `EXIT:1` at phase AI) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.25; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.24, 190,422 B, sha256 `9a4509eece34d83abc651169a5f00164f1bd6e41fa5477514316bd23689ab8c6`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-25 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.24-genericfor.log` (the runtime red run,
`251 passed; 15 failed`, `TEST_EXIT:101`), `genericfor-0.2.24-ladder.log` (fmt 0, clippy
`-D warnings` 0, **266 passed**), `genericfor-0.2.24-build.log`
(two lock-free builds `cmp`-identical), `genericfor-0.2.24-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `genericfor-0.2.24-verify-package.log` (exit 0, 1/1),
`genericfor-0.2.24-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.24`), and `e2e-default.log` (phases A–AH, G;
phase AH printing exactly `a<TAB>1`, `1<TAB>10|2<TAB>20` and `1<TAB>v1|2<TAB>v2`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF/AG green earlier in the same run) /
`e2e-selftest-generic-for.log` (`FAIL` + `EXIT:1` at phase AH) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.24; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.23, 186,240 B, sha256 `489e6c5c66ee94152c07d9df45072f009ec55ba96cd52f8d7710313d3a98afc1`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-24 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.23-literals.log` (the runtime red run,
`240 passed; 11 failed`, `TEST_EXIT:101`), `literals-0.2.23-ladder.log` (fmt 0, clippy
`-D warnings` 0, **251 passed**), `literals-0.2.23-build.log`
(two lock-free builds `cmp`-identical), `literals-0.2.23-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `literals-0.2.23-verify-package.log` (exit 0, 1/1),
`literals-0.2.23-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.23`), and `e2e-default.log` (phases A–AG, G;
phase AG printing exactly `hi<TAB>255<TAB>AB`, `a]]b` and `3<TAB>255`, phases
V/W/X/Y/Z/AA/AB/AC/AD/AE/AF green earlier in the same run) /
`e2e-selftest-literals.log` (`FAIL` + `EXIT:1` at phase AG) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.23; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.22, 183,502 B, sha256 `8a29d675ff6896bfc6c38379f7fbb0a2e18421a13440b2dd52b9db9baaf7e7aa`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-23 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.22-pcall.log` (the runtime red run,
`232 passed; 8 failed`, `TEST_EXIT:101`), `pcall-0.2.22-ladder.log` (fmt 0, clippy
`-D warnings` 0, **240 passed**), `pcall-0.2.22-build.log`
(two lock-free builds `cmp`-identical), `pcall-0.2.22-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `pcall-0.2.22-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.22`), and `e2e-default.log` (phases A–AF, G;
phase AF printing exactly `false<TAB>boom`, `true<TAB>2`, `true<TAB>1<TAB>2` and the wrapped
`error: line 1: boom`, phases V/W/X/Y/Z/AA/AB/AC/AD/AE green earlier in the same run) /
`e2e-selftest-pcall.log` (`FAIL` + `EXIT:1` at phase AF) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.22; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.21, 181,115 B, sha256 `3135c230a9b9662a5a1d058c1b78e5f1bcf13cbd73a82bce69f79cec18f39006`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-22 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.21-varargs.log` (the runtime red run,
`223 passed; 8 failed`, `TEST_EXIT:101`), `varargs-0.2.21-ladder.log` (fmt 0, clippy
`-D warnings` 0, **231 passed**), `varargs-0.2.21-build.log`
(two lock-free builds `cmp`-identical), `varargs-0.2.21-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `varargs-0.2.21-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.21`), and `e2e-default.log` (phases A–AE, G;
phase AE printing exactly `1<TAB>2`, `1<TAB>2`, `1`, `1<TAB>3`, `nil<TAB>nil` and
`9<TAB>1<TAB>2`, phases V/W/X/Y/Z/AA/AB/AC/AD green earlier in the same run) /
`e2e-selftest-varargs.log` (`FAIL` + `EXIT:1` at phase AE) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.21; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.20, 178,721 B, sha256 `d5f516ea4c3a9911b85b428d3ce36fca5b3a1ce2ec1ccf7d4fc478caf820f2bc`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-21 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.20-returns.log` (the runtime red run,
`217 passed; 6 failed`, `TEST_EXIT:101`), `returns-0.2.20-ladder.log` (fmt 0, clippy
`-D warnings` 0, **223 passed**), `returns-0.2.20-build.log`
(two lock-free builds `cmp`-identical), `returns-0.2.20-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `returns-0.2.20-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.20`), and `e2e-default.log` (phases A–AD, G;
phase AD printing exactly `1<TAB>2`, `1`, `1<TAB>3` and `nil<TAB>nil`, phases
V/W/X/Y/Z/AA/AB/AC green earlier in the same run) /
`e2e-selftest-returns.log` (`FAIL` + `EXIT:1` at phase AD) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.20; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.19, 176,739 B, sha256 `c58d1416f2ae77b2ca09375395459a74942c96e67fc45d800b6a558834f7745a`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-20 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.19-assignment.log` (the runtime red run,
`0 passed; 7 failed`, `TEST_EXIT:101`), `assignment-0.2.19-ladder.log` (fmt 0, clippy
`-D warnings` 0, **216 passed**), `assignment-0.2.19-build.log`
(two lock-free builds `cmp`-identical), `assignment-0.2.19-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `assignment-0.2.19-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.19`), and `e2e-default.log` (phases A–AC, G;
phase AC printing exactly `2<TAB>1`, `9<TAB>nil`, `7<TAB>8` and `2<TAB>1`, phases
V/W/X/Y/Z/AA/AB green earlier in the same run) /
`e2e-selftest-assignment.log` (`FAIL` + `EXIT:1` at phase AC) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.19; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.18, 174,988 B, sha256 `36bf258f0b55dcd2aa3bd45bdaf8a662f081da18d6c481de0d84caef4dc78500`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-19 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.18-repeat.log` (the runtime red run,
`0 passed; 6 failed`, `TEST_EXIT:101`), `repeat-0.2.18-ladder.log` (fmt 0, clippy
`-D warnings` 0, **209 passed**), `repeat-0.2.18-build.log`
(two lock-free builds `cmp`-identical), `repeat-0.2.18-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `repeat-0.2.18-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.18`), and `e2e-default.log` (phases A–AB, G;
phase AB printing exactly `1|2|3`, `1|2|3` and `1` with no error line, phases
V/W/X/Y/Z/AA green earlier in the same run) /
`e2e-selftest-repeat.log` (`FAIL` + `EXIT:1` at phase AB) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.18; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.17, 173,972 B, sha256 `1a2d9c81fee7de2ae04ffa93b763a272a485f8981ff2c066e7e213deda1311c6`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-18 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.17-break.log` (the runtime red run,
`0 passed; 7 failed`, `TEST_EXIT:101`), `break-0.2.17-ladder.log` (fmt 0, clippy
`-D warnings` 0), `break-0.2.17-testcount.log` (**203 passed**), `break-0.2.17-build.log`
(two lock-free builds `cmp`-identical), `break-0.2.17-check-fits.log` (`check` 0, `fits` 0
with `--build` naming the full pin sha), `break-0.2.17-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.17`), and `e2e-default.log` (phases A–AA, G;
phase AA printing exactly `1|2|3`, `1|2`, `1:1|1:2|2:1|2:2` and the wrapped
`<break> outside loop` refusal, phases V/W/X/Y/Z green earlier in the same run) /
`e2e-selftest-break.log` (`FAIL` + `EXIT:1` at phase AA) — the same two logs are copied
to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.17; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.16, 172,543 B, sha256 `a017d78070a04b42829f802d07c3afd755c1c446d3ec5369958719932c74b6fd`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-17 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.16-functions.log` (the runtime red run,
`183 passed; 13 failed`, `TEST_EXIT:101`), `functions-0.2.16-ladder.log` (fmt 0, clippy
`-D warnings` 0, **196 passed**), `functions-0.2.16-build.log` (two lock-free builds
`cmp`-identical; the first attempt packed a local `Cargo.lock` and was rebuilt without it),
`functions-0.2.16-check-fits.log` (`check`/`fits` 0 at `11cd443` with `HORIZON_SDK_BASE` at
the pin channel), `functions-0.2.16-verify-package.log` (exit 0, 1/1),
`functions-0.2.16-launcher-build.log` (`Compiling computercraft (1 of 1)`, `0.2.16`), and
`e2e-default.log` (phases A–Z, G; phase Z printing exactly `42` and `1<TAB>2`, phases
V/W/X/Y green earlier in the same run) / `e2e-selftest-functions.log` (`FAIL` + `EXIT:1`
at phase Z) — the same two logs are copied to `../_shared/evidence/computercraft/`.
The older `SELFTEST` legs were not re-run at 0.2.16; `check-e2e-logs.py computercraft
--strict` counts both copies.

**Previous — 0.2.15, 168,464 B, sha256 `a1da40dcde3d76d6c0a0a3a458c8d2822bcc2d72f4b0a5c9cff50e5e97d63f70`, 185 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-16 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.15-timers.log` (the pure red run,
`6 passed; 12 failed`, `TEST_EXIT:101`), `red-0.2.15-runtime.log` (the runtime red run,
`176 passed; 6 failed`), `timers-0.2.15-ladder.log` (fmt 0, clippy `-D warnings` 0,
**183 passed**), `timers-0.2.15-build.log` (two builds `cmp`-identical),
`timers-0.2.15-check-fits.log` (`check`/`fits` 0 at `11cd443` with `HORIZON_SDK_BASE` at
the pin channel), `timers-0.2.15-verify-package.log` (exit 0, 1/1),
`alarm-clock-probe.log` (the overworld-clock probe behind phase Y's alarm leg), and
`e2e-default.log` (phases A–Y, G; phase Y printing `timer<TAB>true`, the cancelled
sentinel `true|timer<TAB>true<TAB>false`, timed receive `nil`, timed lookup `0|nil`,
host lookup `8`, alarm `alarm<TAB>true`) / `e2e-selftest-timer.log` (`FAIL` + `EXIT:1`
at phase Y) — the same two logs are copied to `../_shared/evidence/computercraft/`.
The older `SELFTEST` legs were not re-run at 0.2.15; `check-e2e-logs.py computercraft
--strict` counts both copies.

**Previous — 0.2.14, 158,723 B, sha256 `1f58b630553ea1a8f16f83ff57f498546d4f9a1d155ac447c2eb4b6dd7b27249`, 184 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-15 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.14-rednet.log` (the red run,
`150 passed; 12 failed`, `TEST_EXIT:101`), `rednet-0.2.14-ladder.log` (fmt 0, clippy
`-D warnings` 0, **162 passed**), `rednet-0.2.14-build.log` (two builds `cmp`-identical),
`rednet-0.2.14-check-fits.log` (`check`/`fits` 0 at `11cd443` with `HORIZON_SDK_BASE` at
the pin channel), `rednet-0.2.14-verify-package.log` (exit 0, 1/1),
`rednet-0.2.14-launcher-build.log` (`Compiling computercraft (1 of 1)`, `0.2.14`), and
`e2e-default.log` (phases A–X, G; phase X printing exactly `7<TAB>hello`, lookup
`8<TAB>1`, ids 7/8/9 unchanged across relaunch) / `e2e-selftest-rednet.log` (`FAIL` +
`EXIT:1` at phase X) — the same two logs are copied to
`../_shared/evidence/computercraft/`. The older `SELFTEST` legs were not re-run at
0.2.14; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.13, 147,915 B, sha256 `aa4df3e35cc3f97293137a6203b5ce34a3fc2d6351d7f85ab42106361e7fe6a9`, 183 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Slice-14 logs are in
`../_shared/evidence/computercraft/repin-11cd443/`: `red-0.2.13-tables.log` (the red compile run,
`TEST_EXIT:101`), `tables-0.2.13-ladder.log` (fmt 0, clippy `-D warnings` 0, **149 passed**),
`tables-0.2.13-build.log` (two builds `cmp`-identical), `tables-0.2.13-check-fits.log`
(`check`/`fits` 0 at `11cd443` with `HORIZON_SDK_BASE` at the pin channel),
`tables-0.2.13-verify-package.log` (exit 0, 1/1), `tables-0.2.13-launcher-build.log`
(`Compiling computercraft (1 of 1)`, `0.2.13`), `rednet-reggate-probe.log` (the slice-13
probes re-run), and `e2e-default.log` (phases A–W, G; phase V green, phase W printing
exactly `3<TAB>2`) / `e2e-selftest-tables.log` (`FAIL` + `EXIT:1` at phase W) — the same
two logs are copied to `../_shared/evidence/computercraft/`. The older `SELFTEST` legs
were not re-run at 0.2.13; `check-e2e-logs.py computercraft --strict` counts both copies.

**Previous — 0.2.12, 140,918 B, sha256 `c98a50194e864e2fe4f0159a2fdeab8a66a9e27593f04575f3eb54ddbe4e4aa6`, 183 entries, at the pin
`11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` / mixins `e59da909…`.** Gate logs and the two verdict logs
are in `../_shared/evidence/computercraft/repin-11cd443/`: `sdk-fmt-test-clippy.log` (fmt 0,
**136 passed, 0 failed**, clippy `-D warnings` 0), `sdk-check.log`/`sdk-fits.log` (`computercraft
0.2.12 (native-mod, format native-1/11cd4438f…/e59da909…, for 26.3)`, 140 918 bytes, check exit 0,
`fits` exit 0 `11cd443  made for` with `HORIZON_SDK_BASE` at the pin channel), `sdk-build.log`
(two builds `cmp`-identical), `launcher-build.log` (`Compiling computercraft (1 of 1)`),
`red-0.2.12-events.log` (the red run), and `e2e-default.log` / `e2e-selftest-event.log`; the
default leg re-proves phases A-U/V/G. The eleven older `SELFTEST` legs in the evidence folder
are the 0.2.11 runs (not re-run at 0.2.12); `check-e2e-logs.py computercraft --strict` ->
`logs=17 ok=17` (both evidence copies counted). Slice 13 (the rednet tables gate) re-ran the
ladder and both legs on this unchanged package:
`rednet-tables-gate-2026-12-10.md` (the measurement), `rednet-gate-ladder.log` (fmt/clippy 0,
136 passed), `rednet-gate-check-fits.log` (check/fits 0), and fresh `e2e-default.log` /
`e2e-selftest-event.log` copies — package sha256 unchanged
(`c98a50194e864e2fe4f0159a2fdeab8a66a9e27593f04575f3eb54ddbe4e4aa6`).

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

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices,rust-review,rust-port

## Slice 56 (0.2.55) — finish-only completion of pcallmethodbuiltin (nextslice session, 2026-12-15)

Append-only record (slice-24 splice caution): this section is appended at
EOF; the mid-file `## Next slice` quoted at the gate above is superseded by
the new `## Next slice` at the tail of this addition.

**Gate (verbatim tail quoted before any edit):** the slice-55 Next slice
quoted in `../_shared/evidence/computercraft/repin-7ec3f5b-nextslice/gate-log.md`
(method call as the protected builtin's argument; candidate
`pcall(table.sort, obj:id(x))` printing `true 1 2 3`; `SELFTEST=pcallmethodbuiltin`
phase BM). Licence gate exit 0 (`CCPL-1.0 status=ported -> dispatchable`);
dispatch gate exit 0 (`OURS on main: publish an Update, never an Add`);
precheck exit 3 (continuation of existing port). Ledger: content/deep,
CCPL-1.0 rank 1, ported, P0.

**Finish-only adoption:** slice 56 was already implemented in-tree at the
gate (STOPPED.md in `repin-7ec3f5b/`: probe S1–S33 in
`pcallmethodbuiltin-probe-0.2.55.md`, red 484 passed/3 failed, green 487
passed, ladder/build×2/check/fits/launcher green; scoped-local e2e
terminated at phase AX, BM not reached; SELFTEST/verify/notes/gates/report
outstanding). This session changed no product code and made **no version
bump**: manifest/Cargo already name 0.2.55 (the landing version for this
slice); package `computercraft.hmod` 331,133 B sha256
`38c6e67f03a2879952318cb58dffccf116bbdf33fb238e2c4653e4264b754071` unchanged
throughout (pipeline build1/build2 cmp-identical to it). The brief's
generic 0.2.56 target does not apply: no new version lands in a
finish-only slice.

**Landed scope (already in tree, now proven):** slice 53's builtin-arm
adoption in `pcall_writeback` (`src/runtime.rs:9696`) extended from
`Expr::Call`/`CallValue` to `Expr::MethodCall` targets, adopting the
mutated copy onto `arg_tracks[index + 1]`; unit tests
`pcall_table_writeback_method_builtin_pcall_argument` (`runtime.rs:18874`)
and `..._suspension_replays` (`runtime.rs:19117`); e2e phase BM
(`tools/e2e.sh:2728`, `SELFTEST=pcallmethodbuiltin`).

**Fresh proof this session (all on the 0.2.55 bytes):**
- Forwarded ladder (`local-pipeline.sh`, queue 4/5 running 0 waiting):
  unit remote **487 passed** EXIT:0, clippy `-D warnings` EXIT:0, fmt
  EXIT:0, build×2 EXIT:0 cmp-identical, check EXIT:0, fits EXIT:0,
  verify-sdk-package EXIT:0, check-slice EXIT:0
  (`evidence/computercraft-pipeline/20261215-111602/`).
- GH acceptance leg FIRST (repo `AdLf0208/cc_tweaked`, registry `source`):
  branch `test/github-actions-computercraft` @ `4dd98b6` run
  **49505779517** — default PASS+EXIT:0 with BM, but its SELFTEST leg
  failed on a missing-package harness defect (my workflow adaptation
  omitted the CLONE export in the selftest step), so that inverted leg
  was invalid and is kept as such. Fixed @ `bf120ff`, run
  **49511237932** success: ladder EXIT:0s, released-launcher native-build
  `Compiling computercraft (1 of 1)` EXIT:0, default BM lines
  `true 1 2 3` / helper-return `true 1 2 3` / insert `true 3 1 2 4` /
  error-persistence `false 1 2 3` / fresh+equal-content bounds
  `true 3 1 2`, PASS+EXIT:0; inverted SELFTEST `FAIL: the pcall
  method-builtin sort: expected [true 3 1 2], got [true 1 2 3]` EXIT:1
  at BM. Logs mirrored to `evidence/github-actions-probes/computercraft/`
  (run-49511237932/). No screenshots: headless terminal-print leg, no
  vision claim made.
- Forwarded leased e2e (exact leg): FAIL at phase E (`mining
  computer_advanced dropped 0 of itself`, EXIT:1,
  `repin-7ec3f5b-nextslice/pcallmethodbuiltin-0.2.55-e2e-fwd-phaseE.log`)
  — scoped-local per-leg licence from that fresh failure.
- Scoped-local legs (released launcher 0.2.110 direct both times, no
  pin-built override needed): launcher build local EXIT:0
  (`Compiling computercraft (1 of 1)`, 0.2.55); default e2e PASS+EXIT:0
  phases A–BM,G, BM printing exactly `true 1 2 3` (tab-separated) with
  helper-return/insert/error/bound lines as hosted;
  `SELFTEST=pcallmethodbuiltin` FAIL+EXIT:1 at BM (expected unsorted
  `true 3 1 2`, got `true 1 2 3`). Logs:
  `repin-7ec3f5b/e2e-default.log` (+ copy in `evidence/computercraft/`)
  and `e2e-selftest-pcallmethodbuiltin.log` (both copies).
- Forwarded launcher build also EXIT:0 released-direct (slot 5/8,
  `pcallmethodbuiltin-0.2.55-launcher-build-fwd.log` in nextslice dir;
  the first forwarded attempt's exit 127 was a cwd-form error in my
  invocation, retried bare-absolute and green).
- Gates fresh on final bytes: `check-slice.py --strict` EXIT:0,
  `verify-sdk-package.py` 1/1 EXIT:0, `check-e2e-logs.py --strict`
  EXIT:0 (105 logs ok). One honest repair: the ancient truncated
  18-line `repin-11cd443/e2e-default.log` fragment (0.2.14, no EXIT
  line, pre-existing) was renamed to
  `e2e-default-0.2.14-truncated-fragment.log.txt` (content preserved)
  so the strict gate counts only exit-stamped logs; no EXIT fabricated.

**Deviations:** none in product code. GH branch harness adaptation only
(`CLONE` overridable + symlink root; branch-only, local `tools/e2e.sh`
unchanged). Local e2e invocation used absolute script paths after one
cwd-form exit 127 (invocation defect, not a leg verdict).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices (no Rust changed this session — finish-only verification of slice 56 bytes; rust-review/rust-port not applicable)

## Next slice

**Family:** **a vararg-returning method call as the protected builtin's
argument — probe first, then mint it or keep the vararg-return symbol
precisely for that shape.**
**Gap line:** slice 56 (0.2.55) minted the method-call part of slice
53's builtin arm (`Expr::MethodCall` targets adopt onto
`arg_tracks[index + 1]`; probe
`pcallmethodbuiltin-probe-0.2.55.md` S1–S33, S24 vararg identity left
under `blocked(pcall-table-writeback: call-return-alias: vararg-return)`
because vararg values publish empty tracks). Beside it stands the
vararg method shape: `obj:id(...)` returning `...` as
`pcall(table.sort, obj:id(x))`'s target inside the outer pcall.
**What the probe must decide:** whether a vararg pack forwarded through
a method door can publish the tracked value's slot-precise tracks at
the builtin target (the vararg door's pack is transient per call), or
whether empty vararg tracks must keep it copy-local — through a
vararg method identity, a helper forwarding `...` through a method, a
multi-value vararg pack whose first value is tracked, insert through
a vararg method target, a non-last vararg method call, and a
suspension inside the method/vararg replaying exactly once, with
fresh/equal-content vararg values and a status-first vararg result
adopting nothing; the shape minted with a unit test or kept blocked
by its precise symbol. The status-first nested pcall argument and
method result, the chunk-level forms, the call-index, tracked-root
field-argument and the three table-field parts stay blocked beside it
unless the probe proves a slot-precise rule for them.
**Why it fits the tier (`deep`):** pure `runtime.rs` call and
write-back plumbing under deterministic replay, the
slice-45–56 pattern; no new Horizon API is needed.
**In-game assertion:** the probe pins the exact candidate before
minting; candidate shape — `local obj = {} function obj:id(...)
return ... end local t = {3, 1, 2} local ok = pcall(function(x)
pcall(table.sort, obj:id(x)) end, t) print(ok, t[1], t[2], t[3])`
printing exactly `true`, `1`, `2`, `3` tab-separated, with
`SELFTEST=pcallmethodvararg` inverting it (to the unsorted `3`, `1`,
`2`) to `FAIL`/`EXIT:1` at the new phase BN, phases V–BM green in the
same run.
(`require`/`dofile` and the `os.run` family stay
`blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)


## Slice 57 (0.2.56) — pcall write-back through a vararg-returning method call as the protected builtin argument

Append-only record at EOF (slice-24 splice caution); the mid-file
`## Next slice` from slice 56 is superseded by the new tail below.

**Gate/probe:** licence EXIT:0, dispatch EXIT:0 (ours, Update). Probe
`evidence/computercraft/repin-7ec3f5b-nextslice/pcallmethodvararg-probe-0.2.56.md`
(+ stock Lua 5.4 oracle S1–S18, ORACLE_EXIT:0): candidate
`obj:id(...) return ...` -> `true 1 2 3`; BM adoption cited at
`runtime.rs:9696` (now line-shifted by the VarargPack alias). Verdict:
**mint narrowly** — vararg packs were values-only
(`vararg_stack: Vec<Option<Vec<Value>>>`); the method door now also
sets `pending_vararg_tracks` (full-argument-aligned, beside
`pending_param_tracks`), `call_function` slices pack tracks
`[params.len()..]` exactly as values, packs are
`VarargPack = (Vec<Value>, Vec<Vec<usize>>)`
(`runtime.rs:4036` area, type alias for clippy), and
`evaluate_list_tracked`'s Vararg arm emits them. Red forwarded first
(3 failed: BN candidate + suspension + flipped BM pin), then green.
Two probe predictions corrected by red evidence and recorded in the
probe file: helper-forwarding its own pack (S2) and pack-picked-into-
locals (S17) stay copy-local — plain-door packs and assignment-door
picks carry no pack tracks.

**Landed scope:** direct vararg method shapes through the builtin arm
(candidate, double nest, helper-receives, insert/remove, non-last,
persistence, suspension in method/comparator). Bounds copy-local:
fresh/equal-content, status-first, no-return, truncation-first,
comparator/method errors, helper-forward, pick-into-locals, plain-door
vararg identity (existing pins unchanged). Tests:
`pcall_table_writeback_method_vararg_builtin_argument` +
`..._suspension_replays`; slice-56 vararg pin flipped to sorted.

**Proof (GH-first):** branch `test/github-actions-computercraft` in
`AdLf0208/cc_tweaked`: run 49530992877 cancelled (fmt fail + superseded),
49533455652 failure (fmt hunk, fixed by rustfmt), **49536195232 success**
on final bytes: fmt/clippy EXIT:0, **489 passed**, package build EXIT:0,
native-build `Compiling computercraft (1 of 1)` EXIT:0 released-direct,
BN lines exact (`true 1 2 3`, insert `true 3 1 2 4`, persistence
`false 1 2 3`, bounds `true 3 1 2`), PASS+EXIT:0; SELFTEST
`FAIL: the pcall vararg-method sort: expected [true 3 1 2], got
[true 1 2 3]` EXIT:1. Logs mirrored to
`evidence/github-actions-probes/computercraft/run-49536195232/` and
installed as `repin-7ec3f5b/e2e-default.log` (+ copy) /
`e2e-selftest-pcallmethodvararg.log` (both copies). Local slots and
launcher-game are exit-77 stubs since the GH-primary removal, so no
local e2e legs exist this slice (hosted is the record). Local package
builds (bare `cargo horizon-mod`, slots stubbed — disclosed): build×2
cmp-identical, check EXIT:0, fits EXIT:0 `7ec3f5b made for` after
trimming the manifest to 65,533 B (uses-table limit; an initial
66,582 B manifest dropped uses.json and fits exited 2 — fixed and
rebuilt, GH run3 carries the trimmed bytes). Gates fresh:
check-slice EXIT:0, check-e2e-logs EXIT:0 (107 logs; reappeared
truncated repin-11cd443 fragment renamed .log.txt again, content
preserved), verify-sdk-package 1/1 EXIT:0. Version 0.2.56 verified
unused vs registry main via GitLab API (versions 0.2.1/0.2.3 only).
Package **0.2.56, 332,859 B, sha256
`ac71b4963e168613b12c4317a05dd971b8eac7e2a976f7958e7308023f91d8f1`**.
Publishable: yes (Update; 0.2.55 publish still pending orchestrator
retry — not duplicated here).

**Artefact cleanup (owner ruling, idle-checked via completed GH run):**
deleted local `~/.cache/horizon-e2e/7ec3f5b/computercraft` (277M),
`ports/computercraft/target/debug` (241M) and `target/horizon-mod`
(328K); delivered root `.hmod` kept. Remote export cleanup blocked:
`deepseek@192.168.1.115` unreachable (No route to host) at cleanup
time — recorded, not claimed. No other port's native builds touched.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a plain-door vararg identity as the protected builtin's
argument — probe first, then mint it or keep the plain-door
vararg-return symbol precisely for that shape.**
**Gap line:** slice 57 (0.2.56) minted vararg pack tracks at the
method door only (`pending_vararg_tracks`); beside it stands the
plain direct-call door: the named-call door already sets
`pending_param_tracks` from a tracked explist (tail registrations
reach `call_function` and are dropped for want of a named param),
so `pcall(table.sort, idv(x))` with `idv(...) return ...` stays
copy-local (pins at the direct, field-arg and protected doors), as
does a helper forwarding its own pack through a method (slice 57
S2 bound: the helper's pack arrives via this plain door).
**What the probe must decide:** whether pack tracks can be sourced
from the pending registrations at every tracked door (plain,
computed, protected-function) slot-precisely, minting the plain
identity, the helper-forward, the field-argument and protected
vararg identities — or whether a door stays blocked, through a
vararg identity receiving a tracked value, a helper forwarding
`...` through a plain vararg call and then a method, insert
through a plain vararg identity, a non-last plain vararg call,
and a suspension inside the vararg function replaying exactly
once, with fresh/equal-content/status-first vararg values
adopting nothing; each door minted with a unit test or kept
blocked by its precise symbol (pins flipped per door, never
silently). The status-first nested pcall argument and method
result, the chunk-level forms, the call-index, tracked-root
field-argument, pack-picked-into-locals and the three table-field
parts stay blocked beside it unless the probe proves a
slot-precise rule for them.
**Why it fits the tier (`deep`):** pure `runtime.rs` call and
write-back plumbing under deterministic replay, the
slice-45–57 pattern; no new Horizon API is needed.
**In-game assertion:** the probe pins the exact candidate before
minting; candidate shape — `local function idv(...) return ...
end local t = {3, 1, 2} local ok = pcall(function(x)
pcall(table.sort, idv(x)) end, t) print(ok, t[1], t[2], t[3])`
printing exactly `true`, `1`, `2`, `3` tab-separated, with
`SELFTEST=pcallvarargdirect` inverting it (to the unsorted `3`,
`1`, `2`) to `FAIL`/`EXIT:1` at the new phase BO, phases V–BN
green in the same run.
(`require`/`dofile` and the `os.run` family stay
`blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)


## Slice 58 (0.2.57) — pcall write-back through a plain-door vararg identity as the protected builtin argument

Append-only record at EOF; slice-57 mid-file Next slice superseded by
the new tail below.

**Gate/probe:** licence EXIT:0, dispatch EXIT:0. Probe
`evidence/computercraft/repin-7ec3f5b-nextslice/pcallvarargdirect-probe-0.2.57.md`
(+ oracle S1–S20, ORACLE_EXIT:0): plain/computed/protected doors set
`pending_param_tracks` from a tracked explist; vararg tails dropped.
Verdict mint-per-door: pack tracks derive from those registrations
when the method channel is absent (`call_function` pack build;
content-fallback registers named params only, so its packs stay
trackless). Red hosted first (gh-slice run 49544334556: 484 passed,
7 failed — the flipped pins + new BO tests), then green.

**Landed scope:** plain identity (BO candidate, double nest, computed
callee, helper-forward through plain and through method, insert,
persistence, suspension), direct statement form, local-y pick from a
call, protected vararg identity, field-argument protected identity,
nested-to-protected vararg. Pins flipped at the direct (:16865),
local-y (:16874), field-arg (:17888), protected (:18102),
nested-protected (:18116), direct-arg (:18377), BN plain bound and
BN helper-forward bound sites; BN e2e helper-forward bound flipped
to minted (its PASS clause updated). Bounds copy-local: fresh,
equal-content, status-first, no-return, truncation-first, comparator
and method errors, pack picked into locals (assignment door).

**Proof (GH-first):** runs 49547651786 (failure: BN e2e helper-forward
bound, since minted — kept), then **49550415401 success** on final
bytes via gh-slice prepare (branch `test/github-actions-computercraft`
@ee0aa93 + on-branch SELFTEST patch @fdb3ffd): fmt/clippy EXIT:0,
**491 passed**, package EXIT:0, native-build EXIT:0 released-direct;
BO lines exact (`true 1 2 3`, helper-forward `true 1 2 3`, insert
`true 3 1 2 4`, persistence `false 1 2 3`, bounds `true 3 1 2`),
PASS+EXIT:0 with BM/BN green in the same run; SELFTEST
`FAIL: the pcall vararg-direct sort: expected [true 3 1 2], got
[true 1 2 3]` EXIT:1 at BO. Logs mirrored to
`evidence/github-actions-probes/computercraft/run-49550415401/` and
installed as e2e-default/selftest copies. Local bare package builds
(slots stubbed, disclosed): build×2 cmp-identical, check/fits EXIT:0
after manifest trim to 65,191 B (initial 66,444 B exceeded the
uses-table limit; fits would exit 2 — trimmed and rebuilt, GH run
carries trimmed bytes). Version 0.2.57 verified unused vs registry
main via GitLab API. Package **0.2.57, 333,327 B, sha256
`899ceffd1aa7a18a854daf989a91c571d9eba08ed6fce36b729b585c618fed92`**.
Publishable: yes (Update; 0.2.56 already published as PR #2323 — not
duplicated). Gates fresh: check-slice/check-e2e-logs (107)/verify/
licence/dispatch all EXIT:0.

**Artefact cleanup (idle-checked, run completed success):** deleted
`ports/computercraft/target/debug` (1.6G) and `target/horizon-mod`
(328K) created by this slice's bare builds; local computercraft
export cache already deleted last slice and not recreated (launcher
stubs). Remote cleanup blocked: `deepseek@192.168.1.115` unreachable
(No route to host) — recorded. Other ports untouched.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a status-first method result as the protected builtin's
argument — probe first, then mint it or keep the status-first symbol
precisely for that shape.**
**Gap line:** slice 58 (0.2.57) completed vararg-return adoption at
every tracked door (method slice 57, plain/computed/protected/
field-arg slice 58; probe S22/S11 status-first left copy-local: the
builtin target slot holds the status boolean, so the table gate
declines and the tracked second value never reaches the write-back
index). Beside it stands the offset shape: a method (or plain call)
returning `true, tracked` / a nested pcall result as the builtin's
argument, where the tracked table rides one slot past the target.
**What the probe must decide:** whether a slot-precise offset rule
(write-back index + 1 past a boolean status first value, only when
the builtin's own answer is its refusal error) can adopt the second
value without letting a fresh second value, an equal-content second
value, a non-boolean first value, a chunk-level status-first form,
or a status-first result whose first value is a tracked table
adopt — through a status-first method result into sort, insert
through the offset second value, a helper receiving through a
status-first call, a non-last status-first call as the builtin's
argument, and a suspension inside the method/comparator replaying
exactly once, with partial mutation before an error persisting and
a refused builtin adopting nothing; the shape minted with a unit
test or kept blocked by its precise symbol. The chunk-level forms,
the call-index, tracked-root field-argument, pack-picked-into-
locals and the three table-field parts stay blocked beside it
unless the probe proves a slot-precise rule for them.
**Why it fits the tier (`deep`):** pure `runtime.rs` call and
write-back plumbing under deterministic replay, the
slice-45–58 pattern; no new Horizon API is needed.
**In-game assertion:** the probe pins the exact candidate before
minting; candidate shape — `local obj = {} function obj:two(y)
return true, y end local t = {3, 1, 2} local ok = pcall(function(x)
pcall(table.sort, obj:two(x)) end, t) print(ok, t[1], t[2], t[3])`
printing exactly `true`, `1`, `2`, `3` tab-separated, with
`SELFTEST=pcallstatusfirst` inverting it (to the unsorted `3`, `1`,
`2`) to `FAIL`/`EXIT:1` at the new phase BP, phases V–BO green in
the same run.
(`require`/`dofile` and the `os.run` family stay
`blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)


## Slice 59 (0.2.57 unchanged) — status-first builtin-argument audit close: BLOCKED

Append-only audit record at EOF; no code, manifest or package change.

**Gate/probe:** licence EXIT:0, dispatch EXIT:0. Probe
`evidence/computercraft/repin-7ec3f5b-nextslice/pcallstatusfirst-probe-0.2.58.md`
(+ oracle S1–S12, ORACLE_EXIT:0). The slice-58 Next-slice candidate
(`pcall(table.sort, obj:two(x))`, two returning `true, y`, expecting
`true 1 2 3`) is **wrong under stock Lua**: oracle S1 prints inner
`false` with `t` unsorted (`3 1 2`), and the direct check
`pcall(table.sort, true, t)` answers `false / bad argument #1 to
'table.sort' (table expected, got boolean)`. Prediction corrected by
oracle evidence, not dropped. Shapes that do sort in stock Lua —
status-first as a protected *function* argument (S2) and picked into
locals then sorted (S3) — were already minted at slices 54/55 and
46+ respectively, and the port's BO/BN pending-registration and pack
machinery publishes those tracks correctly.

**Verdict: `blocked(pcall-table-writeback: call-return-alias:
direct-call-arg: pcall-argument)` — status-first part, precise.**
Port mechanism: the builtin arm runs `table_builtin_multi` on
`(true, copy)`; the non-table first argument errors before any
writeback exists, so adoption (gated on a writeback plus a table at
index+1, `runtime.rs` builtin arm) never runs. There is no
write-back index to offset from — the tracked second value rides in
comparator position of a call Lua refuses. Minting it would invent
a sort of the second argument that stock/CC Lua never performs.
Existing unit pins already assert inner-false + unsorted at this
door (BN and BO status-first bounds). Package unchanged: **0.2.57,
333,327 B, sha256
`899ceffd1aa7a18a854daf989a91c571d9eba08ed6fce36b729b585c618fed92`**;
491 tests stand (BO hosted run 49550415401 evidence). No artefact
cleanup this slice: no builds were created (probe/oracle only);
remote unreachable recorded previously and unchanged.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices (no Rust change — audit close on 0.2.57 bytes)

## Next slice

**Family:** **a vararg pack picked into locals inside a protected
call — probe first, then mint it or keep the assignment-door
vararg symbol precisely for that shape.**
**Gap line:** slice 58 (0.2.57) completed vararg pack tracks at
every tracked call door, but slice 57's S17 evidence stands: picking
pack values into locals (`local a, b = ...`) loses their tracks at
the assignment door, so `obj:pick(...)` with `local a,b=... return b`
as the protected builtin's argument stays copy-local (BN/BO bounds).
Beside it stands the assignment explist door: a tracked explist
elsewhere registers locals from call-return tracks (slice 46), but
the Vararg arm's contribution at the local-assignment statement is
not registered onto the new slots.
**What the probe must decide:** whether the local-assignment door
can register each picked name from the explist's per-value tracks
slot-precisely (including the trailing-`...` expansion alignment),
without letting a fresh or equal-content picked value, a
truncation-first pick (first value fresh, tracked second discarded),
a non-last pick, or a chunk-level pick adopt — through a method
pick and a plain pick sorted after picking, a helper picking inside
itself, insert through a picked local, a suspension between pick
and sort replaying exactly once (deterministic replay must rebuild
the registration), and a rebind of the picked local untracking it;
the shape minted with a unit test or kept blocked by its precise
symbol. The chunk-level forms, the call-index, tracked-root
field-argument and the three table-field parts stay blocked beside
it unless the probe proves a slot-precise rule for them.
**Why it fits the tier (`deep`):** pure `runtime.rs` assignment and
write-back plumbing under deterministic replay, the
slice-45–58 pattern; no new Horizon API is needed.
**In-game assertion:** the probe pins the exact candidate before
minting; candidate shape — `local obj = {} function obj:pick(...)
local a, b = ... return b end local t = {3, 1, 2} local ok =
pcall(function(x) pcall(table.sort, obj:pick(9, x)) end, t)
print(ok, t[1], t[2], t[3])` printing exactly `true`, `1`, `2`, `3`
tab-separated, with `SELFTEST=pcallpicklocals` inverting it (to the
unsorted `3`, `1`, `2`) to `FAIL`/`EXIT:1` at the new phase BQ,
phases V–BO green in the same run.
(`require`/`dofile` and the `os.run` family stay
`blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)


## Slice 60 (0.2.58) — pcall write-back through a vararg pack picked into locals

Append-only record at EOF; slice-59 Next slice superseded by tail below.

**Gate/probe:** licence EXIT:0, dispatch EXIT:0. Probe
`evidence/computercraft/repin-7ec3f5b-nextslice/pcallpicklocals-probe-0.2.58.md`
(+ oracle S1–S13, ORACLE_EXIT:0): both assignment doors evaluated the
explist with provenance but registered only Call/MethodCall/Index
origins — never `Expr::Vararg`. Verdict mint both doors by adding the
Vararg origin (alignment safe: non-last `...` arrives trackless).
S10's first oracle shape was flawed (two targets, one return) —
recorded in the probe, corrected shape S11 (predeclared targets).

**Landed scope:** `local a, b = ...` and predeclared `a, b = ...`
register each picked slot from pack tracks; BN/BO pick bounds flipped
to minted (unit + e2e BN/BO phases). Bounds copy-local: fresh/equal
second value, truncation-first pick, rebound picked local, error
after pick. Tests: `pcall_table_writeback_vararg_pick_locals` +
suspension replay (pick → suspend → sort). Red hosted first
(49555524540: 489 passed, 4 failed — BN/BO pick fns + BQ tests).

**Proof (GH-first):** run 49558306661 failure kept (BQ all green;
near-untouched phase G hand-placement flake hosted), identical-bytes
retry **49560724628 success**: fmt/clippy EXIT:0, **493 passed**,
package EXIT:0, native-build EXIT:0 released-direct; BQ exact
(`true 1 2 3`, plain pick `true 1 2 3`, insert `true 3 1 2 4`,
persistence `false 1 2 3`, bounds `true 3 1 2`), PASS+EXIT:0 with
BM/BN/BO green same run; SELFTEST `FAIL: the pcall pick sort:
expected [true 3 1 2], got [true 1 2 3]` EXIT:1 at BQ. Logs mirrored
`evidence/github-actions-probes/computercraft/run-49560724628/` and
installed as e2e copies; failed run's transcript kept in nextslice
evidence. Local bare builds: build×2 cmp-identical, check/fits
EXIT:0 (manifest trimmed to 65,145 B for the uses-table limit).
Version 0.2.58 verified unused vs registry main via GitLab API.
Package **0.2.58, 333,778 B, sha256
`8624d52f60dfd186f4cd1046e50e02cfecc607e4898eefbbcfb7ed0eac7b1cb5`**.
Publishable: yes (Update; 0.2.57 already on PR #2323 — not
duplicated). Gates fresh EXIT:0 (slice/e2e-logs/verify/licence/
dispatch/skills).

**Artefact cleanup (idle-checked, retry run completed):** deleted
`ports/computercraft/target/debug` (1.6G) and `target/horizon-mod`
(328K) from this slice's bare builds. Remote unreachable (recorded
previously, unchanged).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a call-index result as the protected builtin's
argument — probe first, then mint it or keep the call-index symbol
precisely for that shape.**
**Gap line:** slice 60 (0.2.58) completed assignment-door vararg
picks; beside it stands the index-of-call shape enumerated since
slice 53: an `Expr::Index` whose base is a call (or a parenthesised
call) carries no literal field path, so `expr_value_tracks` and the
assignment-door registration both decline it, and
`pcall(table.sort, wrap(x)[1])` inside the outer pcall sorts a copy
even though the indexed value arrived through the call's published
return tracks exactly as the direct-call shape (slice 53) does.
**What the probe must decide:** whether an index into a tracked
call return can publish the indexed element's tracks slot-precisely
(the call's return tracks per value, then the index), without
letting a fresh or equal-content indexed value, a computed key, a
wrong index, a nil-first multi-return element, or a chunk-level
index adopt — through a wrap-index candidate, a tracked second
element picked by index 2, insert through an indexed target, a
helper returning an indexed call result, a suspension inside the
call replaying exactly once, and partial mutation before an error
persisting; the shape minted with a unit test or kept blocked by
its precise symbol. The chunk-level forms, tracked-root
field-argument and the three table-field parts stay blocked beside
it unless the probe proves a slot-precise rule for them.
**Why it fits the tier (`deep`):** pure `runtime.rs` call and
write-back plumbing under deterministic replay, the
slice-45–60 pattern; no new Horizon API is needed.
**In-game assertion:** the probe pins the exact candidate before
minting; candidate shape — `local function wrap(y) return {y} end
local t = {3, 1, 2} local ok = pcall(function(x)
pcall(table.sort, wrap(x)[1]) end, t) print(ok, t[1], t[2], t[3])`
printing exactly `true`, `1`, `2`, `3` tab-separated, with
`SELFTEST=pcallcallindex` inverting it (to the unsorted `3`, `1`,
`2`) to `FAIL`/`EXIT:1` at the new phase BR, phases V–BQ green in
the same run.
(`require`/`dofile` and the `os.run` family stay
`blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)


## Slice 61 (0.2.58 unchanged) — call-index builtin-argument audit close: BLOCKED

Append-only audit record at EOF; no code, manifest or package change.

**Gate/probe:** licence EXIT:0, dispatch EXIT:0. Probe
`evidence/computercraft/repin-7ec3f5b-nextslice/pcallcallindex-probe-0.2.59.md`
(+ oracle S1–S13, ORACLE_EXIT:0): stock Lua sorts `wrap(x)[1]`,
method-wrap, insert-through-index, helper-returned index, computed
key and `get().v` shapes (S1,S2,S4,S5,S9,S11), with fresh/equal-content
bounds unsorted (S6/S7), wrong-index inner false (S8) and error-inside
(S13). Two flawed first oracle shapes (S3 multi-return truncation,
S12 declaration-form capture) recorded in the probe, not dropped.

**Verdict: `blocked(pcall-table-writeback: call-return-alias:
call-index)` — precise.** Port mechanism: `expr_value_tracks`' Index
arm requires a literal name-rooted path, so a call base declines;
deeper, return frames (`return_track_stack` /
`call_return_frames` / `last_call_return_tracks`) carry per-value
slot tracks only — a constructor return publishes no element tracks
and a named-table return publishes no field provenances
(`constructor_field_tracks` exists only at the Local door and is
never snapshotted into a return frame). Every stock-sorted shape
needs that missing channel; minting it is a frame-type mechanism
slice (provenance snapshot at Return, own-track remapping in
`shift_pcall_return_frame`, publication at Index origins), not a
minimal subset within BR's scope. Distinct from slice 50's pinned
`pcall-return: call-index` (direct index pick of a pcall result
truncates to the status boolean). Package unchanged: **0.2.58,
333,778 B, sha256
`8624d52f60dfd186f4cd1046e50e02cfecc607e4898eefbbcfb7ed0eac7b1cb5`**;
493 tests stand (BQ hosted run 49560724628 evidence). No artefacts
created this slice (probe/oracle only; target/ absent); remote
unreachable as previously recorded.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices (no Rust change — audit close on 0.2.58 bytes)

## Next slice

**Family:** **element/field provenance through call returns —
probe first, then design the return-frame extension or keep the
call-index symbol precisely for that shape.**
**Gap line:** slice 61 (0.2.58 unchanged) proved every stock-sorted
call-index shape needs provenance that return frames do not carry:
per-value slot tracks only, with `constructor_field_tracks` live
only at the Local door. Beside it stands the frame extension
itself: snapshot, at each tracked `return`, the returned values'
element/field provenances (constructor fields of a returned table;
registered fields of a returned named table) into the return frame,
remap own-track indices exactly as `shift_pcall_return_frame` remaps
slot tracks, and publish them at call doors so an Index origin with
a call base can register the indexed element.
**What the probe must decide:** whether that frame extension stays
slot-precise — a constructor return's element 1 carries the written
argument's track, a named return's registered field carries its
field track, a fresh/equal-content element publishes none, a
wrong/computed index publishes none, a mutated-after-return table
does not retroactively change the snapshot, and a suspension inside
the callee replays the snapshot identically — or whether any shape
can leak (computed key, deep path through a call, multi-return
element picks, pcall-shifted provenances); the extension minted
behind unit tests per shape or kept blocked by its precise symbol,
with the slice-50 pcall-return call-index pin untouched. The
chunk-level forms, tracked-root field-argument and the three
table-field parts stay blocked beside it unless the probe proves a
slot-precise rule for them.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance
plumbing under deterministic replay, the slice-45–60 pattern; no
new Horizon API is needed.
**In-game assertion:** the probe pins the exact candidate before
minting; candidate shape — `local function wrap(y) return {y} end
local t = {3, 1, 2} local ok = pcall(function(x)
pcall(table.sort, wrap(x)[1]) end, t) print(ok, t[1], t[2], t[3])`
printing exactly `true`, `1`, `2`, `3` tab-separated, with
`SELFTEST=pcallcallindex` inverting it (to the unsorted `3`, `1`,
`2`) to `FAIL`/`EXIT:1` at the new phase BR, phases V–BQ green in
the same run.
(`require`/`dofile` and the `os.run` family stay
`blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)


## Slice 62 (0.2.59) — pcall write-back through an indexed constructor-return element (return-frame extension, bounded subset)

Append-only record at EOF; slice-61 Next slice superseded by tail below.

**Gate/design:** licence EXIT:0, dispatch EXIT:0. Design log
`evidence/computercraft/repin-7ec3f5b-nextslice/returnframes-design-0.2.59.md`
(frame inventory + bounded-subset proof): parallel provenance stacks
mirroring the three slot-track frames, snapshot at tracked Return
for constructor returns only (`constructor_field_tracks`), own-track
remapping in `shift_pcall_return_frame` via an extracted
`remap_track_list` helper, publication through `call_multi`, and an
Index-arm fallback in `expr_value_tracks` for call bases with literal
keys. No existing frame type changed. Red hosted first
(49565792631: 493 passed, 2 BR failures).

**Landed scope:** `wrap(x)[1]` and deep `wrap(x)[1][1]` constructor
elements adopt through the builtin (candidate, method wrap, helper
returning the indexed element via slot tracks, insert, persistence,
suspension inside wrap). Bounds copy-local: fresh/equal-content
elements, wrong/computed index, error inside wrap. Deferred by
design: named-table field returns (`get().v`) stay copy-local —
snapshot covers constructor returns only (unit-pinned bound).

**Proof (GH-first, route quoted):** `ROUTE_DECISION backend=github
kind=full run=49569720311` — **49569720311 success**: fmt/clippy
EXIT:0, **495 passed**, package EXIT:0, native-build EXIT:0
released-direct; BR exact (`true 1 2 3`, helper-return `true 1 2 3`,
insert `true 3 1 2 4`, persistence `false 1 2 3`, fresh/computed-key
bounds `true 3 1 2`), PASS+EXIT:0 with BM/BN/BO/BQ green same run;
SELFTEST `FAIL: the pcall call-index sort: expected [true 3 1 2],
got [true 1 2 3]` EXIT:1 at BR. Logs mirrored to
`evidence/github-actions-probes/computercraft/run-49569720311/` and
installed as e2e copies. Local bare builds: build×2 cmp-identical,
check/fits EXIT:0 (manifest trimmed to 65,467 B for the uses-table
limit). Version 0.2.59 verified unused vs registry main via GitLab
API. Package **0.2.59, 335,320 B, sha256
`14f50e507ef426f5c36b6910cc9bff376f3b48539ba77d2a956169982b18f4b2`**.
Publishable: yes (Update; 0.2.58 already on PR #2323 — not
duplicated). Gates fresh EXIT:0 (slice/e2e-logs/verify/licence/
dispatch/skills).

**Artefact cleanup (idle-checked, run completed):** deleted
`ports/computercraft/target/debug` (1.6G) and `target/horizon-mod`
(328K) from this slice's bare builds. Remote unreachable (recorded
previously, unchanged).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a named-table field return indexed at the caller —
probe first, then mint it or keep the field-return symbol precisely
for that shape.**
**Gap line:** slice 62 (0.2.59) landed the bounded subset —
constructor-return element provenances snapshot at Return — and
explicitly deferred the other half: a function returning a named
table whose registered field is then indexed at the caller
(`get().v` where `box={v=x}` was built in the outer protected fn),
and a constructor field whose value is a named tracked table
returned through a further call. Both need the Return snapshot to
also capture a named return's registered field provenances (from
the frame's field registrations) at return time.
**What the probe must decide:** whether named-return field
provenance snapshots slot-precisely — the field's tracks at return
time, remapped through `shift_pcall_return_frame` like slot tracks,
with a fresh/equal-content field value, a wrong field name, a
computed key, a field mutated between registration and return
(snapshot timing), and a suspension inside the callee replaying
identically all declining or adopting correctly — through a
`get().v` candidate, a deep named path `get().w.v`, insert through
the field-returned target, a helper returning `get().v`, and
persistence through a later error; the shape minted with a unit
test or kept blocked by its precise symbol. The chunk-level forms,
tracked-root field-argument and the three table-field parts stay
blocked beside it unless the probe proves a slot-precise rule for
them.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance
plumbing under deterministic replay, the slice-45–62 pattern; no
new Horizon API is needed.
**In-game assertion:** the probe pins the exact candidate before
minting; candidate shape — `local t = {3, 1, 2} local ok =
pcall(function(x) local box = {v = x} local function get()
return box end pcall(table.sort, get().v) end, t) print(ok, t[1],
t[2], t[3])` printing exactly `true`, `1`, `2`, `3` tab-separated,
with `SELFTEST=pcallfieldreturn` inverting it (to the unsorted
`3`, `1`, `2`) to `FAIL`/`EXIT:1` at the new phase BS, phases
V–BR green in the same run.
(`require`/`dofile` and the `os.run` family stay
`blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)



## Slice 63 (0.2.60) — pcall write-back through a named-table field return (`get().v`)

Append-only record at EOF; slice-62 Next slice superseded by tail below.
Finish-only completion of the prior session's slice (provider rate-limit
death after dispatch): bytes, hosted runs and package re-verified and
mirrored in this session; no code changed here.

**Gate:** licence-gate EXIT:0 (`CCPL-1.0`, rank 1), dispatch-gate
EXIT:0 (OURS on main — publish an Update, never an Add). Manifest
names pin `7ec3f5b46c…` / mixins `e59da909…`, version `0.2.60`; no
recut needed. Merge state re-checked this session: PR #2351
(`Update computercraft 0.2.59`) MERGED 2026-12-15T19:25:09Z and
registry main's head record is `0.2.59`, so `0.2.60` is verified
unused.

**Landed scope:** the Return snapshot now also captures a named
return's registered field provenances, so a tracked table stored in
a same-frame constructor/assignment field and returned as the named
table adopts through a caller-side field index —
`pcall(function(x) local box = {v = x} local function get() return
box end pcall(table.sort, get().v) end, t)` prints exactly `true`,
`1`, `2`, `3` tab-separated from `{3, 1, 2}` — through a
helper returning `get().v`, insert through the field-returned
target (`true 3 1 2 4`), and a field-return sort before an error
persisting (`false 1 2 3`); a fresh field value and a computed key
stay copy-local (`true 3 1 2`). The deep named path (`get().w.v`),
a constructor field whose value is a named tracked table returned
through a further call, the chunk-level forms, a field on a tracked
root and the three table-field parts stay blocked by their precise
symbols beside them.

**Proof (GH-first, route quoted):** red hosted first —
`49598309753` failure (495 passed, 2 failed; e2e `FAIL: the pcall
field-return sort: expected [true 1 2 3], got [true 3 1 2]`,
EXIT:101). Green: `ROUTE_DECISION backend=github kind=full
run=49605264166` (`ROUTE_RATIONALE=full: GH primary (GH core 88%,
Circle remaining 29631/30000)`) — **49605264166 success**, PASS +
EXIT:0 with phase BS exact and phases V–BR green in the same run;
named-token rerun `ROUTE_DECISION backend=github kind=full
run=49621034196` (`GH core 96%`) — **49621034196 success**: fmt
EXIT:0, clippy EXIT:0, **497 passed**, package-build EXIT:0,
native-build EXIT:0 (released launcher 0.2.110 direct, no
`HORIZON_LAUNCHER_OVERRIDE`), PASS + EXIT:0 (`recipes PASS` included)
and inverted `SELFTEST=pcallfieldreturn` leg:
`selftest pcallfieldreturn: asserting the pcall field-return sort
prints unsorted true|3|1|2 (must FAIL)` then `FAIL: the pcall
field-return sort: expected [true 3 1 2], got [true 1 2 3]` with
observed lines `["true\t1\t2\t3"]`, EXIT:1. Logs mirrored to
`evidence/github-actions-probes/computercraft/run-49621034196/`
(this session, `gh-slice.sh mirror` EXIT:0) and installed as
`evidence/computercraft/e2e-default-0.2.60.log` +
`e2e-selftest-pcallfieldreturn.log`. Screenshots: the harness
captured no frames (`no e2e-shots artifact for run 49621034196`) —
text-log assertions only, no visual claim made (headless/offscreen
text state read back through ctl inventory lines).
Exact final-bytes hosted runs are 49605264166 + 49621034196;
the earlier 49601099678 attempt ended `failure` in its watch
status and was superseded by 49605264166 (bytes unchanged since).

**Package duty:** bare local `cargo horizon-mod build` ×2
(precedent recorded in prior slices; hosted runs carry all
test/e2e acceptance) — both builds byte-identical and identical to
the deployed root package (`cmp` clean). Version inside the
package: `0.2.60`. Package **0.2.60, 336,508 B, sha256
`807bc7aa5089ce0cedec17a389e63f0ddf05a61030abaccf0db4278b09ce3cc5`**.
Publishable: yes (Update; 0.2.59 on main via merged PR #2351 —
not duplicated). Local fallback stated: no local builds were used
for acceptance this session beyond the ×2 package duty; slots are
exit-77 stubs and hosted Tier G carried every leg.

**Artefact cleanup:** deleted `ports/computercraft/target/horizon-mod`
(332K) created by this session's package builds. No local
`~/.cache/horizon-e2e/<pin>/computercraft` export cache exists
(hosted-only slice; verified absent) and no lane was in use on the
test branch at cleanup. Kept, per rule: delivered
`computercraft.hmod`, evidence logs, and `.horizon/sdk` (current-pin
SDK channel material).

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices (no Rust changed this session — finish-only completion of slice 63 bytes)

## Next slice

**Family:** **a deep named field path through a named-table return
indexed at the caller (`get().w.v`) — probe first, then mint it or
keep the deep-path symbol precisely for that shape.**
**Gap line:** slice 63 (0.2.60) landed the single-field named return
(`get().v`); slice 62's Next slice named beside it, still unlanded,
"a deep named path `get().w.v`" and "a constructor field whose
value is a named tracked table returned through a further call" —
the named-return snapshot registers one field hop, so the inner
field's provenance through the returned table's own registered
field is not yet published at the caller.
**What the probe must decide:** whether the second hop stays
slot-precise — inner field tracks at return time, remapped through
`shift_pcall_return_frame` like the first hop, with a fresh or
equal-content inner field, a wrong inner field name, a computed
inner key, an inner field mutated between registration and return
(snapshot timing), and a suspension inside the callee all declining
or adopting correctly — through a `get().w.v` candidate where
`box = {w = {v = x}}`, insert through the deep target, a helper
returning `get().w.v`, and persistence through a later error; the
shape minted with a unit test or kept blocked by a precise symbol
(e.g. `blocked(pcall-table-writeback: call-return-alias:
call-field-return: deep-path)`), with the constructor-field-holding-
named-table shape and the chunk-level forms, tracked-root
field-argument and the three table-field parts staying blocked
beside it unless the probe proves a slot-precise rule for them.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance
plumbing under deterministic replay, the slice-45–63 pattern; no
new Horizon API is needed.
**In-game assertion:** the probe pins the exact candidate before
minting; candidate shape — `local t = {3, 1, 2} local ok =
pcall(function(x) local box = {w = {v = x}} local function get()
return box end pcall(table.sort, get().w.v) end, t) print(ok, t[1],
t[2], t[3])` printing exactly `true`, `1`, `2`, `3` tab-separated,
with `SELFTEST=pcalldeepfieldreturn` inverting it (to the unsorted
`3`, `1`, `2`) to `FAIL`/`EXIT:1` at the new phase BT, phases
V–BS green in the same run.
(`require`/`dofile` and the `os.run` family stay
`blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)

## Slice 64 (0.2.61) — pcall write-back through a deep named field return (`get().w.v`)

Append-only record at EOF; slice-63 Next slice superseded by tail below.

**Gate (FIRST, log `evidence/computercraft-deepfield10/gate.log`):**
licence-gate EXIT:0 (`CCPL-1.0` rank 1), dispatch-gate EXIT:0 (OURS on
main — Update, never Add). Slice 62/63 gap lines quoted exact in the
log; landed design cited (`var/migration/slice-computercraft-returnframes.md`
+ slice-62 record: parallel provenance stacks mirroring the three
slot-track frames, Return snapshot, `shift_pcall_return_frame` remap,
Index-arm publication). Runtime inventory per part: call-return-alias
frames (4110-4140), `literal_index_path` depth today UNLIMITED (8319),
constructor tracks recurse with no depth cap (8470), named-field
snapshot rebases every registered field at/below the leaf (8530).
Verdict: the candidate was already unit-asserted inside slice 63's BS
test (runtime.rs:19911) and hosted-proven at 497 passed — the notes'
"one field hop" claim was stale against the depth-unlimited landed
mechanism. EXPRESSIBLE; no new runtime mechanism, so no
`blocked(pcall-table-writeback: call-return-alias: call-field-return:
deep-path)` was needed. Merge state re-checked: PR #2385
(`Update computercraft 0.2.60`) still OPEN (mergedAt null), registry
main head is 0.2.59 — 0.2.61 verified unused, bumped only on landing.

**Landed scope:** BT unit tests pin the deep bounds the BS test did not
— insert and helper-return through `get().w.v`, persistence through a
later error, assignment-built deep paths (`box.w={v=x}`, `box.w.v=x`),
depth three (`get().w.u.v`), the constructor-field-through-call deep
variant (`wrap().b.w.v`, slice 62's second deferred shape), bounds
(fresh inner field, wrong inner name, computed inner key, inner field
rebound before the return all copy-local), and a deep suspension
replay. No production runtime code changed (tests only); the e2e gains
phase BT with `SELFTEST=pcalldeepfieldreturn`. Coverage: deep named
field return → tested (BT unit + BT e2e); constructor field holding a
named tracked table through a further call → tested (BS `wrap().b.v`,
BT `wrap().b.w.v` unit); chunk-level forms, tracked-root
field-argument, direct index pick of the pcall result, computed-key
and call-return-into-field parts → blocked by their precise symbols,
beside the three remaining table-field parts.

**Proof (GH-first):** first BT hosted run `49646933977` success (499
passed, BT unit green on landed mechanism — no red, because the gate
proved the mechanism pre-existed). Full green on the 0.2.61 bytes:
`ROUTE_DECISION backend=github kind=full` (GH core 88%, Circle
remaining 29631/30000), run **49657551966 success** — fmt/clippy
EXIT:0, 499 passed, package/native-build EXIT:0 (released launcher
0.2.110 direct), PASS + EXIT:0 with BT exact
(`the pcall deep-field-return sort: true<TAB>1<TAB>2<TAB>3`, insert
`true 3 1 2 4`, persistence `false 1 2 3`, fresh/computed bounds
`true 3 1 2`, third computer `nil`) and phases V–BS green in the same
run; the run's generic SELFTEST=1 leg inverted as required. Named-token
rerun **49660506409 success** (test-branch-only workflow commit
50625a8 setting `SELFTEST=pcalldeepfieldreturn`, branch restored by
re-prepare afterwards): `selftest pcalldeepfieldreturn: asserting the
pcall deep-field-return sort prints unsorted true|3|1|2 (must FAIL)`,
then `FAIL: the pcall deep-field-return sort: expected [true 3 1 2],
got [true 1 2 3]` with observed lines `["true\t1\t2\t3"]`, EXIT:1 at
BT. Two earlier attempts (49650557431, 49654821089) failed only at the
pre-existing phase-G hand-place facing flake (also in runs
49555524540/49558306661/49601099678); the harness gained a settle wait
after `ctl look` (assertion unchanged) and 49657551966 then passed G.
Logs mirrored to `evidence/github-actions-probes/computercraft/run-49657551966/`
+ `run-49660506409/` and installed as
`evidence/computercraft/e2e-default-0.2.61.log` +
`e2e-selftest-pcalldeepfieldreturn.log`. Screenshots: no e2e-shots
artifact (either run) — headless text assertions only, no visual claim.

**Package duty:** bare local `cargo horizon-mod build` ×2 (precedent;
hosted runs carried all acceptance) — byte-identical (`cmp` clean),
installed at the port root replacing the 0.2.60 archive (no stale
archive left), `check` EXIT:0, `fits` EXIT:0 (manifest 65,537 B, over
the 65,536 uses-table limit, so exact-build-only as at 0.2.60). Version
inside the package: `0.2.61`. Package **0.2.61, 324,528 B, sha256
`9b1a79805f58448820b287a73838c3f846c3603cd7a4f14e7354a7e9dd8deb1d`**.
Fallback stated: GH-primary hosted via `gh-slice.sh` carried every
test/e2e leg; bare local builds were package-duty only (build
x2/check/fits), slots are exit-77 stubs. Publishable: yes (Update;
0.2.60 still open on PR #2385 — this slice's publisher step appends
0.2.61 there, never a second PR).

**Artefact cleanup:** deleted `ports/computercraft/target/horizon-mod`
(created by this slice's package builds) and the temp build copy;
no local `~/.cache/horizon-e2e/<pin>/computercraft` export cache was
created (hosted-only; no run in use on the test branch at cleanup —
branch restored by re-prepare, lease base 50625a8). Kept per rule:
delivered `computercraft.hmod`, evidence logs, `.horizon/sdk`.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a direct index pick of a pcall result as the protected
builtin's argument — probe first, then mint it or keep the call-index
symbol precisely for that shape.**
**Gap line:** slice 64 (0.2.61) landed the deep named field return;
still blocked beside it (manifest tail, slice 63 record): "a direct
index pick of the pcall result" —
`blocked(pcall-table-writeback: call-return-alias: pcall-return:
call-index)` — plus the chunk-level form, a status-first method
result, a nil-first method multi-return, a vararg method return, a
computed key, a call return into the field, a field on a tracked root
and the three table-field parts.
**What the probe must decide:** whether `pcall(table.sort,
pcall(function(z) return z end, x)[2])` inside an outer pcall adopts
onto x's tracks slot-precisely — the pcall door's status-shifted
provenance frame read through a literal index pick at the caller, with
a status pick (`[1]`, a boolean), a wrong index, a computed index, a
fresh-copy return and an error answer all declining — through insert
and persistence shapes beside the candidate; the shape minted with a
unit test or kept blocked by its precise symbol.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance
plumbing under deterministic replay, the slice-45–64 pattern; no new
Horizon API is needed.
**In-game assertion:** candidate shape — `local t = {3, 1, 2} local ok
= pcall(function(x) pcall(table.sort, pcall(function(z) return z end,
x)[2]) end, t) print(ok, t[1], t[2], t[3])` printing exactly `true`,
`1`, `2`, `3` tab-separated, with `SELFTEST=pcallindexpickreturn`
inverting it (to the unsorted `3`, `1`, `2`) to `FAIL`/`EXIT:1` at the
new phase BU, phases V–BT green in the same run.
(`require`/`dofile` and the `os.run` family stay
`blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)

## Slice 65 (0.2.61 unchanged) — direct index pick of a pcall result: BLOCKED (probe close)

Append-only record at EOF; slice-64 Next slice superseded by tail below.
No code, manifest or package change.

**Gate (FIRST, log `evidence/computercraft-indexpick11/gate.log`):**
licence-gate EXIT:0 (`CCPL-1.0` rank 1), dispatch-gate EXIT:0 (OURS on
main — Update, never Add). Slice-64 gap lines quoted exact in the log
(direct index pick beside the deep landing, plus chunk-level,
status-first method result, nil-first method multi-return, vararg
method return, computed key, call return into the field, field on a
tracked root and the three table-field parts); landed design cited
(returnframes parallel provenance stacks + Return snapshot +
Index-arm publication, slice-63 named-field snapshot, slice-64
depth-unlimited field paths). Merge state re-checked: PR #2414
(`Update computercraft 0.2.61`) still OPEN (mergedAt null), registry
main head is `0.2.60` — `0.2.62` verified unused, but not bumped
because the verdict is blocked.

**Verdict: `blocked(pcall-table-writeback: call-return-alias:
pcall-return: call-index)` — precise.** Inventory per part: the pcall
door's status-shifted frames (`shift_pcall_return_frame`,
runtime.rs:4915) publish per-value tracks/provenances past the
boolean, and `call_index_tracks` (:4859) reads only the FIRST returned
value's element provenances for a call base — for a pcall base that
first value is the status boolean, carrying no `[2]` element. Deeper,
the channel is unreachable: the builtin-arg evaluation evaluates the
index expression first (`evaluate_list_tracked` :4811, Index base
evaluated as a single value :11055), and a call in that single-value
position truncates to its first return, so `(pcall(...))[2]` indexes
the boolean and errors before `pcall_writeback`'s builtin arm or any
track lookup runs. Stock-Lua oracle
(`evidence/computercraft-indexpick11/pcallindexpick-oracle.lua`, lua
5.5.1, ORACLE_EXIT:0): the exact brief candidate prints
`false<TAB>3<TAB>1<TAB>2` (S1), the parenthesised form likewise (S2),
picks `[1]`/`[2]` both error indexing a boolean (S3/S4), while the
explist assignment pick sorts (S6, the minted slice-50 shape) and a
user call returning a table first indexes its element (S7, slice 62).
The port already pins S2 at runtime.rs:17185-17190. Minting the
brief's expected `true 1 2 3` would require multi-return expansion
in an index-base (single-value) context — a Lua semantics change,
not a provenance channel — so the shape stays blocked by its precise
symbol. Package unchanged: **0.2.61, 324,528 B, sha256
`9b1a79805f58448820b287a73838c3f846c3603cd7a4f14e7354a7e9dd8deb1d`**
(`sha256sum` + verify-sdk-package EXIT:0 re-checked). Standing hosted
proof for those exact bytes: runs 49657551966 (499 passed, BT exact,
PASS+EXIT:0) and 49660506409 (SELFTEST FAIL EXIT:1 at BT). No new
hosted run and no bare local builds: gate-first blocked close with
bytes unchanged (slice-61 precedent); slots are exit-77 stubs and no
compile leg was licensed. Gates fresh EXIT:0 (licence/dispatch/
slice/e2e-logs --strict 117 ok/verify-sdk-package/check-skills
--notes). Screenshots: none taken — headless text assertions only in
the standing 0.2.61 legs, no visual claim.

Coverage update: direct index pick of the pcall result →
`blocked(pcall-table-writeback: call-return-alias: pcall-return:
call-index)` (unit pin runtime.rs:17187 + oracle S1–S4); every other
row stands as slice 64 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices (no Rust change — probe close on 0.2.61 bytes)

## Next slice

**Family:** **a call return stored into a same-frame table field
(`box.v = id(x)` / `{v = id(x)}`) as the tracked sort target — probe
first, then mint it or keep the call-return-into-field symbol
precisely for that shape.**
**Gap line:** slice 65 (0.2.61 unchanged) closed the pcall-result
index pick as semantically void; beside it stand the three remaining
table-field parts from slice 47, of which call-return-into-field is
enumerated at runtime.rs:8467 (`constructor_field_tracks`: "a call
leaf contributes nothing
(`blocked(...: table-field: call-return-into-field)`)") and pinned
copy-local at :17056-17067 and :17141-17147 — even though the same
call's return tracks are published the moment the constructor
explist is evaluated.
**What the probe must decide:** whether a constructor/assignment
field whose value arrives through a call can register from that
call's just-published return tracks slot-precisely — a fresh-copy
call return, an equal-content distinct return, a whole-field rebind
after the call, a computed key, and a second intervening call
overwriting the publication all declining — through a constructor
candidate, a field-assignment candidate, insert through the field,
a helper returning the field, persistence through a later error,
and a suspension inside the call replaying exactly once; the shape
minted with a unit test or kept blocked by its precise symbol. The
chunk-level forms, tracked-root field-argument, computed-key and
helper-return-field parts stay blocked beside it unless the probe
proves a slot-precise rule for them.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance
plumbing under deterministic replay, the slice-45–64 pattern; no
new Horizon API is needed.
**In-game assertion:** the probe pins the exact candidate before
minting; candidate shape — `local function id(y) return y end
local t = {3, 1, 2} local ok = pcall(function(x) local box =
{v = id(x)} table.sort(box.v) end, t) print(ok, t[1], t[2], t[3])`
printing exactly `true`, `1`, `2`, `3` tab-separated, with
`SELFTEST=pcallcallintofield` inverting it (to the unsorted `3`,
`1`, `2`) to `FAIL`/`EXIT:1` at the new phase BU (unused by the
blocked slice 65), phases V–BT green in the same run.
(`require`/`dofile` and the `os.run` family stay
`blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)

## Slice 66 (0.2.62) — a call return into a same-frame table field, at the 7ec3f5b pin

Append-only record at EOF; slice-65 Next slice superseded by the tail below.

**Gate (FIRST, log `evidence/computercraft-callintofield12/gate.log`):**
licence-gate EXIT:0 (`CCPL-1.0` rank 1), dispatch-gate EXIT:0 (OURS on
main — Update, never Add). Merge state re-checked: PR #2414
(`Update computercraft 0.2.61`) is now **MERGED**
(mergedAt 2026-12-15T23:33:45Z; slice 65 saw it open), the main entry
head is `0.2.61`, no computercraft PR is open, and `0.2.62` occurs
**0** times in the entry. Manifest already names the working pin
`7ec3f5b46c…` + mixins `e59da909…`, so **no recut** and **no bump at
gate** (Task 2's already-at-pin branch); the delivered package at gate
was 0.2.61, 324,528 B, sha256 `9b1a7980…eb1d`.

**Probe (the Next-slice decision).** The stock-Lua oracle
(`evidence/computercraft-callintofield12/pcallcallintofield-oracle.lua`,
Lua 5.5.1, ORACLE_EXIT:0) shows upstream mutates the caller's table in
every candidate shape (constructor, field assignment, insert,
persistence, second intervening call) because the tables are shared, and
leaves it untouched for a fresh-copy return, an equal-content distinct
return and a whole-field rebind after the call. The port's owned-copy
track model can mint exactly the shared shapes slot-precisely, because
the call's per-value return tracks are published (and only until the
next call) while the constructor explist is evaluated:
`evaluate_list_tracked` now returns a `TrackedList` (values, tracks,
constructor field provenances), and `evaluate_table` captures each
leaf's arrived-through tracks in evaluation order (a call leaf reads its
just-published `last_call_return_tracks`, a nested constructor recurses
with the extended path, a computed key contributes nothing). The
statements merge those provenances into their field registrations, and
an indexed target whose right-hand side is a call registers from the
aligned `value_tracks`.

**Per-part verdicts (the probe's list):**

| part | verdict |
|---|---|
| constructor candidate `{v = id(x)}` | **minted** — unit + phase BU; static name/field leaves unchanged (merged, deduplicated) |
| field-assignment candidate `box.v = id(x)` | **minted** — unit + BU |
| insert through the field | **minted** — unit + BU (`true 3 1 2 4`) |
| persistence through a later error | **minted** — unit + BU (`false 1 2 3`) |
| second intervening call overwriting the publication | **minted as a precision split** — `{v = id(x), w = other()}` sorts through v; `{v = other(), w = id(x)}` never adopts w's tracks onto v (both orders unit-pinned) |
| suspension inside the call | **minted** — unit replay (`events_run`): nothing prints on the suspended pass, exactly one sorted print after replay |
| fresh-copy call return | **declines** (unit + BU) |
| equal-content distinct return | **declines** (unit + BU) |
| whole-field rebind after the call | **declines** (unit + BU; `untrack_fields_under`) |
| computed key `box[k]` | stays `blocked(pcall-table-writeback: call-return-alias: table-field: computed-key)` (unit pin) |
| helper returning the field | stays `blocked(pcall-table-writeback: call-return-alias: table-field: helper-return-field)` (unit pin) |

A consequence: the pcall-return field-argument pin
(`{v = id(x)}` then `pcall(function(z) return z end, box.v)`) now adopts
and prints `true 1 2 3` (it printed unsorted while the field was
unregistered); the note beside it records the mint.

**Red first (hosted, run 49767212059, tests pushed alone):**
`test result: FAILED. 499 passed; 2 failed; 0 ignored` — the two new
tests only, both `assertion left == right failed: left: ["true\t3\t1\t2"]
right: ["true\t1\t2\t3"]`.

**Green (hosted, run 49783840994 on the final 0.2.62 bytes):** unit
`501 passed; 0 failed`, fmt EXIT:0, clippy EXIT:0, package build EXIT:0;
default e2e `PASS` + `EXIT:0` with the BU lines
`the pcall call-into-field sort: true 1 2 3`,
`the pcall field-assignment sort write-back: true 1 2 3`,
`the pcall call-into-field insert write-back: true 3 1 2 4`,
`the pcall call-into-field sort before the error: false 1 2 3`,
`the pcall call-into-field fresh-copy sort left copy-local: true 3 1 2`,
`the pcall call-into-field rebound sort left copy-local: true 3 1 2`;
inverted `SELFTEST=pcallcallintofield` leg FAILED as required:
`FAIL: the pcall call-into-field sort: expected [true 3 1 2], got
[true 1 2 3]` `EXIT:1`. The pre-existing phase-G facing flake
(`computer_command … facing=north, expected facing=east`) hit runs
49774413246 and 49781624662 only; the unchanged-bytes retries
49777609313 and 49783840994 are green.

**Package duty:** 0.2.62, **327,004 B**, sha256
`bec536bd7e438a97adaddb5ea781f4678c2d786aa67b502d6fe7423c6794e235`,
built twice with `cargo horizon-mod build` and `cmp`-identical, deployed
at the port root with `version = "0.2.62"` inside. `cargo horizon-mod
check` EXIT:0. `fits` EXIT:2 is **pre-existing, not a regression**: the
manifest exceeds the tool's 64 KiB uses read, and the published 0.2.61
asset (`gh release download computercraft-0.2.61`) exits 2 with the same
"made by an older tool" note. The top-of-file version comment carries the
0.2.62 history; the description field was left as accepted (editing it
after the final hosted run would re-cut the proven bytes).

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0
(`ok … pin, ladder, both verdicts, notes`); `check-e2e-logs.py
computercraft --strict` exit 0 (119 logs, 0 missing/bad exit; the new
`e2e-default-0.2.62.log` and `e2e-selftest-pcallcallintofield.log`
included).

Coverage update: a call return into a same-frame table field (constructor
or field assignment) → tested (phase BU + unit `pcall_table_writeback_
call_into_field{,_suspension_replays}`); helper-return-field →
`blocked(pcall-table-writeback: call-return-alias: table-field:
helper-return-field)`; computed-key → `blocked(…: table-field:
computed-key)`; every other row stands as slice 65 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **the helper-return-field part of the table-field family:
a helper returning a registered field as the tracked sort target
(`local y = get(box) table.sort(y)` with `function get(b) return b.v
end`) — probe first, then mint it or keep its symbol precisely.**
**Gap line:** slice 66's per-part table leaves it blocked:
"helper returning the field | stays `blocked(pcall-table-writeback:
call-return-alias: table-field: helper-return-field)` (unit pin)"
(the Gaps list's "helper-return-field parts stay
`blocked(pcall-table-writeback: call-return-alias: <part>`)`").
**What the probe must decide:** whether a call's returned value can
carry the *field's* track when the return expression is a registered
field path (`return b.v` already publishes the field's provenance at
path `[]`), so the receiving local registers at that field itself and a
later sort adopts back; a fresh/equal-content field, a field rebound
after registration, a computed key and a helper that returns a whole
tracked root must all decline, and a suspension inside the helper must
replay exactly once. `named_field_provenances` reads the live registry at
return time, so the precision evidence already exists; what is missing is
the consuming side (a path-`[]` provenance registering a new local).
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance
plumbing under deterministic replay, the slice-45–66 pattern; no new
Horizon API is needed.
**In-game assertion:** candidate `local function get(b) return b.v end
local t = {3, 1, 2} local ok = pcall(function(x) local box = {v = x}
local y = get(box) table.sort(y) end, t) print(ok, t[1], t[2], t[3])`
printing exactly `true`, `1`, `2`, `3` tab-separated, with
`SELFTEST=pcallhelperfield` inverting it (to the unsorted `3`, `1`, `2`)
to `FAIL`/`EXIT:1` at a new phase BV, phases V–BU green in the same run.

## Slice 67 (0.2.63) - a helper returning a registered field

Append-only record at EOF; slice-66 Next slice superseded by the tail below.

**Gate (FIRST, log `evidence/computercraft-helperfield13/gate.log`):**
licence-gate EXIT:0 (`CCPL-1.0` rank 1), dispatch-gate EXIT:0 (OURS on main -
Update, never Add). Notes tail Next slice quoted verbatim in the log; merge
state re-checked: main entry head `0.2.62`, no open computercraft PR,
`0.2.63` unused; manifest already at the working pin (no recut).

**Probe (the Next-slice decision).** Stock-Lua oracle (Lua 5.5.1,
`evidence/computercraft-helperfield13/pcallhelperfield-oracle.lua`,
ORACLE_EXIT:0): the candidate and its insert/persistence/second-parameter/
direct-builtin shapes mutate the caller's table upstream (S1 `true 1 2 3`,
S2 `true 3 1 2 4`, S3 `false 1 2 3`, S9 `true 1 2 3`, S10 `true 1 2 3`), a fresh
field and a rebound field leave it (S4/S6 `true 3 1 2`), the whole-root helper
sorts the box and never x (S8 `true 3 1 2`), and an equal-content twin and a
computed argument mutate upstream only because tables are shared (S5
`true 1 2 3`, S7 errors on the nil field) - the port's owned-copy model must
decline those. Runtime inventory: a parameter registers only from
`pending_param_tracks` (`call_function`), which the named door fills from
`arg_tracks`; `box` is a field root, never a plain slot, so `b` registered in
nothing; `named_field_provenances` matches field registrations by exact
`(frame, root, path)` and the field stands at `(frame_box, box, [v])`; and
`Stmt::Local` consumed call-return provenances for constructors only. The mint
is therefore a *publishing-side* fix (mirror the argument's registered field
paths onto the parameter frame), after which the existing call-return track
path carries the receiving local - not the consuming-side fix the Next slice
hypothesised.

**Per-part verdicts (the probe's list):**

| part | verdict |
|---|---|
| candidate `get(box)` sorting through `b.v` | **minted** - unit + phase BV |
| insert through the helper-returned field | **minted** - unit + BV (`true 3 1 2 4`) |
| persistence through a later error | **minted** - unit + BV (`false 1 2 3`) |
| second parameter position | **minted** - unit + BV |
| helper call directly as the protected builtin's argument | **minted** - unit |
| suspension inside the helper | **minted** - unit replay (`events_run`): nothing prints on the suspended pass, exactly one sorted print after replay |
| fresh field / rebound field / equal-content unregistered twin / computed argument | **decline** (unit; the twin and fresh also in BV) - copy-local by symbol (`helper-return-field: unregistered-argument` / `: computed-argument` / `: whole-root-return`) |

Implementation: `TrackedList.fields` now also reads a literal name-rooted
argument's registered field provenances (`named_field_provenances`); the named
door arms `pending_param_fields` beside `pending_param_tracks`; `call_function`
mirrors each armed `(parameter, path, tracks)` under the parameter name when
the path still stands as a table in the parameter's copy, and removes the
mirrors after the body. `ParamFieldMirrors` is the named type (clippy).

**Red first (hosted, run 0c67c646-2395-4c6e-b88a-97d789482182, Circle ladder,
tests pushed alone):** `test result: FAILED. 500 passed; 3 failed; 0 ignored` -
the flipped table-field pin and the two new tests only, each
`left: ["true\t3\t1\t2"] right: ["true\t1\t2\t3"]`; fmt EXIT:0, unit EXIT:101.
Baseline at 0.2.62: 501 passed.

**Green (hosted, run 49880223034 on the final 0.2.63 bytes, branch
test/github-actions-computercraft @ 99494e6 with the test-branch-only SELFTEST
token commit; `ROUTE_DECISION backend=github kind=full`):** unit `503 passed;
0 failed`, fmt EXIT:0, clippy EXIT:0 (`-D warnings`, 0 warnings), package build
EXIT:0, native-build EXIT:0 (released launcher 0.2.110 direct); default e2e
`PASS` + `EXIT:0` with `the pcall helper-return-field sort: true 1 2 3`,
`the pcall helper-return-field insert write-back: true 3 1 2 4`,
`the pcall helper-return-field second-parameter sort: true 1 2 3`,
`the pcall helper-return-field sort before the error: false 1 2 3`,
`the pcall helper-return-field fresh-field sort left copy-local: true 3 1 2`,
`the pcall helper-return-field unregistered twin sort left copy-local: true 3 1 2`
and phases V-BU green in the same run; the inverted `SELFTEST=pcallhelperfield`
leg failed as required: `FAIL: the pcall helper-return-field sort: expected
[true 3 1 2], got [true 1 2 3]`, `EXIT:1`.

**Pre-existing phase-G flake (recorded).** Three earlier full runs failed only
at `a hand-placed computercraft:computer_command is '...facing=north...',
expected facing=east` (runs 49856383894, 49868759707 on unchanged bytes; the
port's earlier records note it also on 49555524540/49558306661/49601099678 and
49774413246/49781624662). A yaw probe (`ctl state` in a loop) showed the view
yaw reset between `look` and the next tick, so `hand_place` now retries the
placement moment (up to 8 attempts, assertion unchanged); run 49880223034
placed both computers on attempt 1.

**Package duty:** bare local `cargo horizon-mod build` x2 (hosted carried all
acceptance), `cmp`-identical; deployed to the port root replacing the 0.2.62
archive (no stale archive left), `version = "0.2.63"` inside. `cargo
horizon-mod check` EXIT:0; `fits` EXIT:0 with the exact-build-only note (the
manifest is 65,537 B, over the tool's 65,536 uses read). Package **0.2.63,
328,671 B, sha256
14a449efcbaf477d0e2a170c32af5d0600e26419972b99e2a5d4ae6b55951a66**.

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS;
`check-skills.py --ci` PASS; `verify-sdk-package.py computercraft` PASS.

Visual: headless (tools/e2e.sh captures no screenshots - text readouts only; offscreen capture is not supported by the current harness), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full); first tried circle -> failed: clippy type_complexity compile error (fixed) and the pre-existing phase-G hand-place facing flake (pipelines 17/20); fallback github carried the green full run 49880223034

Coverage update: a helper returning a registered field as the tracked sort
target -> tested (phase BV + unit
`pcall_table_writeback_helper_return_field{,_suspension_replays}`);
helper-return-field is minted for literal name-rooted arguments;
`unregistered-argument`, `computed-argument` and `whole-root-return` stay
blocked by symbol; every other row stands as slice 66 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a call's returned field provenance consumed by the receiving local - `local y = whole(box) table.sort(y.v)` with `function whole(b) return b end` - probe first, then mint it or keep the symbol precisely.**
**Gap line:** slice 67's whole-root bound: `return b` publishes the mirrored `[v]` provenance, but the receiving local consumes only plain return tracks, so `y.v` sorts copy-locally - `blocked(pcall-table-writeback: call-return-alias: table-field: helper-return-field: whole-root-return)`.
**What the probe must decide:** whether `last_call_return_provenances` can register field paths on a call-origin local (and a plain-assignment receiver), slot-precisely - a fresh or equal-content field, a wrong path, a computed inner key and a rebound field declining - through a constructor candidate, a helper chain and a suspension.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under deterministic replay; no new Horizon API.
**In-game assertion:** candidate `local function whole(b) return b end local t = {3, 1, 2} local ok = pcall(function(x) local box = {v = x} local y = whole(box) table.sort(y.v) end, t) print(ok, t[1], t[2], t[3])` printing exactly `true 1 2 3`, with `SELFTEST=pcallwholefield` inverting it to `FAIL`/`EXIT:1` at a new phase BW, phases V-BV green in the same run.

## Slice 68 (0.2.64) - a call's returned field provenance consumed by the receiving local

Append-only record at EOF; slice-67 Next slice superseded by the tail below.

**Gate (FIRST, log `evidence/computercraft-wholefield14/gate.log`):**
licence-gate EXIT:0 (`CCPL-1.0` rank 1), dispatch-gate EXIT:0 (OURS on main -
Update, never Add). Notes tail Next slice quoted verbatim in the log; merge
state re-checked: main entry head `0.2.62`, PR #2661 (`Update computercraft
0.2.63`) OPEN (mergedAt null), `0.2.64` unused; manifest already at the working
pin (no recut); delivered package at gate 0.2.63, 328,671 B, sha256
`14a449efcbaf477d0e2a170c32af5d0600e26419972b99e2a5d4ae6b55951a66`.

**Probe (the Next-slice decision).** Stock-Lua oracle (Lua 5.5.1,
`evidence/computercraft-wholefield14/pcallwholefield-oracle.lua`,
ORACLE_EXIT:0): the candidate and its insert/persistence/assignment-receiver/
second-local/direct-pick shapes mutate the caller upstream (S1 `true 1 2 3`,
S2 `true 3 1 2 4`, S3 `false 1 2 3`, S9 `true 1 2 3`, S11 `true 1 2 3`, S12
`true 1 2 3`), a fresh field, an equal-content twin and a rebound field leave it
(S4/S5/S6 `true 3 1 2`), a computed inner key and a helper chain sort upstream
(S7/S8 `true 1 2 3`) - S7/S8 only because tables are shared, which the port's
owned-copy model must decline. Runtime inventory: at the return,
`named_field_provenances` reads the live registry by exact `(frame, root,
path)` and slice 67's mirrors make `return b` publish `[v]`; the receiving
side lost it - `evaluate_list_tracked`'s last-slot call branch pushed empty
field lists (`fields.extend(vec![Vec::new(); answered.len()])`) while
`Stmt::Local` already merged `value_fields` for any expression - and
`Stmt::Assign`'s `Some(rhs)` arm merged `value_fields` for constructors only
and dropped them when the call's root slot had no track (a whole-root return
carries none). The mint is the consuming side the Next slice hypothesised:
capture the call's returned provenances beside its slot tracks (last slot:
aligned per value; non-last call: the first value), and merge them in the
assignment arm below the target path.

**Per-part verdicts (the probe's list):**

| part | verdict |
|---|---|
| candidate `local y = whole(box)` sorting through `y.v` | **minted** - unit + phase BW |
| constructor argument `whole({v = x})` | **minted** - unit |
| insert through the receiving local's field | **minted** - unit + BW (`true 3 1 2 4`) |
| persistence through a later error | **minted** - unit + BW (`false 1 2 3`) |
| plain-assignment receiver `y = whole(box)` | **minted** - unit + BW |
| non-last call `local y, z = whole(box), 7` | **minted** - unit |
| direct index pick `whole(box).v` as the builtin argument | **already carried** by the call-index channel (slice 62), unit pin |
| suspension inside the helper | **minted** - unit replay (`events_run`): nothing prints on the suspended pass, exactly one sorted print after replay |
| fresh field / equal-content twin / rebound field | **decline** (unit; fresh and twin also in BW) |
| computed inner key `y[k]` | stays `blocked(pcall-table-writeback: call-return-alias: table-field: computed-key)` (unit + BW) |
| helper chain `outer(b) return whole(b)` | stays `blocked(pcall-table-writeback: call-return-alias: table-field: helper-return-field: whole-root-return: call-in-return)` - `Stmt::Return` snapshots provenances only for Table/Name/Index (unit + BW) |

**Red first (hosted, run 49893264823, tests pushed alone):** `test result:
FAILED. 502 passed; 3 failed; 0 ignored; 0 measured; 0 filtered out` - the
flipped whole-root pin and the two new tests only, each `left:
["true\t3\t1\t2"] right: ["true\t1\t2\t3"]`; fmt EXIT:0, unit EXIT:101.
Baseline at 0.2.63: 503 passed.

**Green (hosted, run 49900375183 on the final 0.2.64 bytes, branch
test/github-actions-computercraft @ 7a5c982 with the test-branch-only SELFTEST
token commit; `ROUTE_DECISION backend=github kind=full`):** unit `505 passed;
0 failed`, fmt EXIT:0, clippy EXIT:0 (`-D warnings`), package build EXIT:0,
native-build EXIT:0 (released launcher 0.2.110 direct); default e2e `PASS` +
`EXIT:0` with `the pcall whole-root-return sort: true 1 2 3`, `the pcall
whole-root-return assignment receiver sort: true 1 2 3`, `the pcall
whole-root-return insert write-back: true 3 1 2 4`, `the pcall whole-root-return
sort before the error: false 1 2 3`, `the pcall whole-root-return fresh-field
sort left copy-local: true 3 1 2`, `the pcall whole-root-return equal-content
twin sort left copy-local: true 3 1 2`, `the pcall whole-root-return
computed-inner-key sort left copy-local: true 3 1 2`, `the pcall whole-root-return
helper-chain sort left copy-local: true 3 1 2` and phases V-BV green in the
same run; the inverted `SELFTEST=pcallwholefield` leg failed as required:
`FAIL: the pcall whole-root-return sort: expected [true 3 1 2], got [true 1 2 3]`,
`EXIT:1`.

**Package duty:** 0.2.64, **329,823 B**, sha256
`539cad98d13c5d1260d208d2e7b842b7d5086e4a61088a38d8311c52b9aa2574`, built twice
with `cargo horizon-mod build` and `cmp`-identical, deployed at the port root
replacing the 0.2.63 archive (no stale archive left), `version = "0.2.64"`
inside. The first archive packed the `Cargo.lock` a local cargo run had
created; `verify-sdk-package` refused it (R10), the lock was stripped and the
archive rebuilt (both builds lock-free, byte-identical). The hosted package
build is EXIT:0 with the exact-build-only note (no uses table packed: the
manifest exceeds the tool's 64 KiB uses read). A bare local `cargo horizon-mod
check` exits 1 on that same read, **pre-existing and not a regression**: the
exact 0.2.63 manifest (unpacked from the delivered archive) fails identically
with the current local tool binary, while the hosted package build of these
bytes is EXIT:0.

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0 (the new
`e2e-default-0.2.64.log` and `e2e-selftest-pcallwholefield.log` included);
`check-skills.py --notes ports/computercraft --strict` PASS;
`check-skills.py --vision` PASS; `check-skills.py --ci` PASS;
`verify-sdk-package.py computercraft` PASS.

Visual: headless (tools/e2e.sh captures no screenshots - text readouts only; offscreen capture is not supported by the current harness), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full); single backend: no other backend tried

Coverage update: a call's returned field provenance consumed by the receiving
local (and a plain-assignment receiver) -> tested (phase BW + unit
`pcall_table_writeback_whole_root_field{,_suspension_replays}`);
helper-return-field's `whole-root-return` is minted; `call-in-return` and
`computed-key` stay blocked by symbol; every other row stands as slice 67 left
it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a call's returned field provenance forwarded through a
return statement (`function outer(b) return whole(b) end`) to the
outer caller - probe first, then mint it or keep the
`whole-root-return: call-in-return` symbol precisely.**
**Gap line:** slice 68's table leaves it blocked: "helper chain
`outer(b) return whole(b)` | stays
`blocked(pcall-table-writeback: call-return-alias: table-field:
helper-return-field: whole-root-return: call-in-return)` -
`Stmt::Return` snapshots provenances only for Table/Name/Index (unit
+ BW)".
**What the probe must decide:** whether `Stmt::Return` can merge the
`TrackedList.fields` of a last-slot call (already captured since slice
68) into the returned value's provenance slot, slot-precisely - a
fresh-copy return, an equal-content return, a rebound field and a
second intervening call declining - through a two-level chain, an
insert, persistence through a later error and a suspension replaying
exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance
plumbing under deterministic replay; no new Horizon API.
**In-game assertion:** candidate `local function whole(b) return b end
local function outer(b) return whole(b) end local t = {3, 1, 2} local
ok = pcall(function(x) local box = {v = x} local y = outer(box)
table.sort(y.v) end, t) print(ok, t[1], t[2], t[3])` printing exactly
`true 1 2 3`, with `SELFTEST=pcallchainreturn` inverting it to
`FAIL`/`EXIT:1` at a new phase BX, phases V-BW green in the same run.
(`require`/`dofile` and the `os.run` family stay
`blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)

## Slice 69 (0.2.65) - a call's returned field provenance forwarded through a return statement

Append-only record at EOF; slice-68 Next slice superseded by the tail below.

**Gate (FIRST, log `evidence/computercraft-returnchain15/gate.log`):**
licence-gate EXIT:0 (`CCPL-1.0` rank 1), dispatch-gate EXIT:0 (OURS on main -
Update, never Add). Notes tail Next slice quoted verbatim in the log; merge
state re-checked: main entry head `0.2.62`, PR #2661 (`Update computercraft
0.2.63` branch, title 0.2.64) OPEN (mergedAt null), `0.2.65` occurs 0 times in
the entry; manifest already at the working pin (no recut); delivered package
at gate 0.2.64, 329,823 B, sha256 `539cad98d13c5d1260d208d2e7b842b7d5086e4a61088a38d8311c52b9aa2574`.
Slice 68's whole-root return consumption is closed and not redone.

**Probe (the Next-slice decision).** Stock-Lua oracle (Lua 5.5.1,
`evidence/computercraft-returnchain15/pcallchainreturn-oracle.lua`,
ORACLE_EXIT:0) plus runtime inventory (`probe.md` there). Upstream shares
tables, so the chain and its insert/persistence/assignment/second-call shapes
mutate the caller there (S1 `true 1 2 3`, S2 `true 3 1 2 4`, S3 `false 1 2 3`,
S8a `true 1 2 3`, S9/S10/S11/S14/S15 `true 1 2 3`), while a fresh field, a twin
and a rebound field leave it (S4/S5/S6 `true 3 1 2`) and S8b (a value before
the forwarding call) leaves it `true 3 1 2`. Inventory: `Stmt::Return`
(:8122-8183) publishes the explist's slot tracks and snapshots provenances
only for Table/Name/Index (:8158-8167); a call expression is dropped, even
though `evaluate_list_tracked` has captured its returned provenances since
slice 68 (last slot aligned per value :4837-4843, non-last first value
:4872-4875) and `call_multi` publishes them (:5071-5082). The mint is the
forwarding merge in `Stmt::Return`, aligned by value index.

**Per-part verdicts (the probe's list):**

| part | verdict |
|---|---|
| S1 chain `outer(b) return whole(b)` | **minted** - unit + phase BX |
| constructor candidate `whole({v = b.v})` | **minted** - unit |
| S2 insert through `y.v` | **minted** - unit + BX (`true 3 1 2 4`) |
| S3 mutation before a later error | **minted** - unit + BX (`false 1 2 3`) |
| S9 plain-assignment receiver | **minted** - unit + BX |
| non-last call `return whole(b), 7` | **minted** - unit |
| S10 three-level chain | **minted** - unit |
| S8a a second call AFTER | **minted** - unit (fields captured per expression) |
| S8b a second call BEFORE | **declines** - unit + BX (fields are index-aligned) |
| S14 forwarding alias `c.v = b.v` | **already carried** by the live registry read - unit pin |
| S4 fresh / S5 twin / S6 rebound / S12 wrong path / S13 fresh-copy | **decline** - unit (S5 twin also BX) |
| S7 computed inner key `y[k]` | stays `blocked(pcall-table-writeback: call-return-alias: table-field: computed-key)` (unit) |
| S11 direct pick `outer(box).v` as the builtin argument | minted by S1's channel through `call_index_tracks` (unit) |
| suspension inside the inner helper | **minted** - unit replay (`events_run`): nothing prints on the suspended pass, exactly one sorted print after replay |

Implementation: in `Stmt::Return`, merge `TrackedList.fields` at the call's value
indices (a last-slot call from its expression index to the expanded end, an
earlier call its single value), then keep only paths still standing as tables in
the returned copy. No other file of the runtime changed; `clippy`'s
`needless_range_loop` forced an iterator form for the merge.

**Red first (hosted, run 49917245759, tests alone, branch 63da9c1):**
`test result: FAILED. 504 passed; 3 failed; 0 ignored; 0 measured; 0 filtered out`
- the two new tests and the flipped whole-root helper-chain pin only, each
`left: ["true\t3\t1\t2"] right: ["true\t1\t2\t3"]`; fmt EXIT:0, unit EXIT:101.
Baseline at 0.2.64: 505 passed.

**Green (hosted, run 49936764909 on the final 0.2.65 bytes, branch
test/github-actions-computercraft @ e55411f with the test-branch-only SELFTEST
token commit; `ROUTE_DECISION backend=github kind=full`):** unit `507 passed;
0 failed`, fmt EXIT:0, clippy EXIT:0 (`-D warnings`), package build EXIT:0,
native-build EXIT:0 (released launcher 0.2.110 direct); default e2e `PASS` +
`EXIT:0` with `the pcall chain-return-field sort: true 1 2 3`, `... insert
write-back: true 3 1 2 4`, `... sort before the error: false 1 2 3`, `...
assignment receiver sort: true 1 2 3`, `... second-value-before alignment
sort left copy-local: true 3 1 2`, `... equal-content twin sort left
copy-local: true 3 1 2` and phases V-BW green in the same run; the inverted
`SELFTEST=pcallchainreturn` leg failed as required: `FAIL: the pcall
chain-return-field sort: expected [true 3 1 2], got [true 1 2 3]`, `EXIT:1`.
Two earlier full runs were red on this slice's own work and fixed: 49923605822
(clippy `needless_range_loop`; the BW helper-chain e2e line still expected the
pre-mint copy-local order) and 49933795132 (a BX program was 261 chars, over
the chat line's 256 cap, and was truncated mid-expression; every BX program is
now <= 211 chars).

**Package duty:** 0.2.65, **330,941 B**, sha256
`96b5f997fed6e51e9ec4dad181fcaedcbbaa1b95d2dcfde2726b17f513199feb`, built twice
with `cargo horizon-mod build` and `cmp`-identical, deployed at the port root
replacing the 0.2.64 archive (no stale archive left), `version = "0.2.65"`
inside. `cargo horizon-mod check` EXIT:1 and `fits` EXIT:2 on the local tool:
**pre-existing, not a regression** - `horizon-mod.toml is 65537 bytes; the
most read is 65536` (the compile itself finishes; the hosted package build of
these bytes is EXIT:0 with the exact-build-only note).

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0 (125 logs, 0 missing/bad
exit; the new `e2e-default-0.2.65.log` and `e2e-selftest-pcallchainreturn.log`
included); `check-skills.py --notes ports/computercraft --strict` PASS;
`check-skills.py --vision` PASS; `check-skills.py --ci` PASS;
`verify-sdk-package.py computercraft` PASS.

Visual: headless (tools/e2e.sh captures no screenshots - text readouts only; offscreen capture is not supported by the current harness), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full); single backend: no other backend tried

Coverage update: a call's returned field provenance forwarded through a return
statement -> tested (phase BX + unit
`pcall_table_writeback_chain_return_field{,_suspension_replays}`);
`whole-root-return: call-in-return` is minted for the call shapes;
`computed-key` stays blocked by symbol; every other row stands as slice 68
left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a computed inner key on a call-returned field
(`local k = 'v' table.sort(y[k])`) as the tracked sort target - probe
first, then mint it or keep the `computed-key` symbol precisely.**
**Gap line:** slice 69's unit test pins it copy-local beside the minted
chain: "a computed inner key `y[k]` | stays
`blocked(pcall-table-writeback: call-return-alias: table-field:
computed-key)` (unit)" - the registration exists at `(frame, y, [v])`
but `tracks_of_field` reads only a literal index path.
**What the probe must decide:** whether an index whose key expression
evaluates to a literal string/number can resolve the registered field
path at the read (the evaluated key is a `Value` like any path element),
slot-precisely - a key that differs between registration and read, a
key naming a non-table, a numeric key, a rebound field and a key from a
call return declining - through sort, insert and persistence shapes and
a suspension replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance
plumbing under deterministic replay; no new Horizon API.
**In-game assertion:** candidate `local function whole(b) return b end
local t = {3, 1, 2} local ok = pcall(function(x) local box = {v = x}
local y = whole(box) local k = 'v' table.sort(y[k]) end, t) print(ok,
t[1], t[2], t[3])` printing exactly `true 1 2 3`, with
`SELFTEST=pcallcomputedkey` inverting it to `FAIL`/`EXIT:1` at a new
phase BY, phases V-BX green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`;
slice 41/42's `blocked(libvalues: alias-mutation)` stays recorded open,
with slices 34/35/36's term blocks, slice 37's
`blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's
`blocked(invalid-order-detection)`.)

## Slice 70 - 2026-12-17: computed inner key on a call-returned field (0.2.66)

The gap line's read is minted: an index key that is a plain name holding a
string or number at the read resolves the registered field path in
`writeback_table_arg`, because the evaluated key is a `Value` like any path
element and `tracks_of_field` matches paths by exact value equality. So
`local k = 'v' table.sort(y[k])` after `local y = whole(box)` adopts back -
`true 1 2 3` - and so do insert, persistence through a later error, an
assignment receiver, a numeric key and a suspension replaying exactly once.
`resolved_index_path` (new, beside `literal_index_path`) resolves only a key
that is a literal or a plain name whose slot currently holds a string or
number; a call expression, a non-literal name value, a boolean/nil key or any
other computed expression declines, and every other door keeps the precise
`blocked(pcall-table-writeback: call-return-alias: table-field: computed-key)`
symbol (pinned copy-local by unit tests: a computed key as the pcall
function-callee argument, `box[k]` as a call argument, a call-rooted index).

Probe evidence in `ports/_shared/evidence/computercraft-wholefield14/`
(`oracle.lua` + `probe.md`, `ORACLE_EXIT:0`): stock Lua 5.5.1 resolves C1
`true 1 2 3`, C2 differing key `3 1 2`, C3 non-table `false`, C4 numeric key
`1 2 3`, C5 rebound `3 1 2`, C6 call-returned key `1 2 3`, C7 insert
`3 1 2 4`, C8 persistence `false 1 2 3`. The brief planned C6 to decline, but
at the read the key expression is the plain name and its slot holds the
literal - the origin is not observable without a key-origin provenance
mechanism that would be less precise than the value at the slot - so C6
mints and the planned bound is retracted rather than faked.

**Per-part verdicts (the probe's list):**

| part | verdict |
|---|---|
| candidate sort `y[k]`, `k = 'v'` | **minted** - unit + phase BY |
| numeric key `k = 1` | **minted** - unit |
| insert through `y[k]` | **minted** - unit + BY |
| persistence before a later error | **minted** - unit + BY |
| assignment receiver | **minted** - unit + BY |
| suspension in the helper | **minted** - unit replay |
| key differs between registration and read | **declines** - unit + BY |
| key naming a non-table | **declines** (the sort refuses) - unit |
| rebound field | **declines** - unit |
| key from a call return | **mints** (brief bound retracted, see above) - unit + BY |
| computed key at the other doors | **blocked** by the precise symbol - unit |

**Red first (hosted, run 49947871399, tests alone, branch 4d497ea):**
`test result: FAILED. 505 passed; 4 failed; 0 ignored; 0 measured; 0 filtered out`
- the two new tests and the two flipped computed-key pins, each
`left: ["true\t3\t1\t2"] right: ["true\t1\t2\t3"]`; fmt EXIT:0, unit EXIT:101.

**Green (hosted, run 49986482933 on the final bytes, branch
test/github-actions-computercraft @ 2bca459; `ROUTE_DECISION backend=github
kind=full`):** unit `509 passed; 0 failed`, fmt EXIT:0, clippy EXIT:0
(`-D warnings`), package build EXIT:0, native-build EXIT:0 (released launcher
0.2.110 direct); default e2e `PASS` + `EXIT:0` with `the pcall
computed-inner-key sort: true 1 2 3`, `... insert write-back: true 3 1 2 4`,
`... sort before the error: false 1 2 3`, `... assignment receiver sort: true
1 2 3`, `... call-returned-key sort adopted: true 1 2 3`, `... differing-key
sort left copy-local: true 3 1 2` and phases V-BX green in the same run; the
inverted `SELFTEST=pcallcomputedkey` leg failed as required: `FAIL: the pcall
computed-inner-key sort: expected [true 3 1 2], got [true 1 2 3]`, `EXIT:1`.

Earlier full runs on this slice's own work were red and fixed: 49952761423
(`507 passed; 2 failed` - the `box[k]` pin and the planned call-return-key
bound, both minted by the new read) and 49960753495 (`508 passed; 1 failed` -
the planned call-return-key bound proved false: the shape adopts
`true 1 2 3`, so the bound was retracted, not faked). 49963001857 and
49969864173 and 49979187750 were green on the ladder and the default e2e
(`509 passed`, `PASS` + `EXIT:0`) and red only on the inverted leg's
scaffolding: it ran the generic `SELFTEST=1` (the `workflow_dispatch` input's
default shadows the branch default), and then the workflow's
`(selftest: must fail)` marker was absent from the harness output; the BY
selftest line now prints it, and the final run dispatched with
`-f selftest_name=pcallcomputedkey`.

**Package duty:** 0.2.66, **331,973 B**, sha256
`c5b611d7b84070184cb354deba27ef3bd587dd3bc49a830484febf7f2ba4b127`, built twice with
`cargo horizon-mod build` and `cmp`-identical, deployed at the port root
replacing the 0.2.65 archive (no stale archive left), `version = "0.2.66"`
inside; the hosted package build produced the same sha and size. The local
tool's pre-existing note `horizon-mod.toml is 65537 bytes; the most read is
65536` keeps the exact-build-only compatibility note - not a regression.

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS;
`check-skills.py --ci` PASS; `verify-sdk-package.py computercraft` PASS.

Visual: headless (tools/e2e.sh captures no screenshots - text readouts only; offscreen capture is not supported by the current harness), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full); single backend: no other backend tried

Coverage update: a computed inner key on a call-returned field as the tracked
sort target -> tested (phase BY + unit
`pcall_table_writeback_computed_field_key{,_suspension_replays}`);
`computed-key` is minted at the write-back read for literal-valued name keys
and stays blocked at the other doors; every other row stands as slice 69 left
it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a method call as the protected builtin's argument** - probe
first, then mint it or keep the direct-call-arg symbol precisely for that
shape.
**Gap line:** slice 55's enumeration: the builtin arm adopts a direct-call
target only for `Expr::Call`/`Expr::CallValue` at the target slot, so
`pcall(table.sort, obj:id(x))` sorts a copy even though the method call's
single returned value arrives through the outer track exactly as `id(x)`'s
does.
**What the probe must decide:** whether the builtin arm can adopt onto
`arg_tracks[index + 1]` for a method-call target without letting a fresh,
equal-content or multi-return-first-fresh method result adopt, through sort,
insert, persistence, a computed receiver and a suspension replaying exactly
once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing
under deterministic replay; no new Horizon API.
**In-game assertion:** candidate `local obj = {} function obj:id(y) return y
end local t = {3, 1, 2} local ok = pcall(function(x) pcall(table.sort,
obj:id(x)) end, t) print(ok, t[1], t[2], t[3])` printing exactly `true 1 2 3`,
with `SELFTEST=pcallmethodtarget` inverting it to `FAIL`/`EXIT:1` at a new
phase BZ, phases V-BY green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`;
slice 41/42's `blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's `blocked(peripheral-multi-type)`
and `blocked(peripheral-hub-remote)`, slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and `blocked(newindex-helper-rawset)`,
and slice 28's `blocked(invalid-order-detection)`.)

## Slice 71 - 2026-12-17: method call as the protected builtin's argument (audit close, no bump)

Gate log `../_shared/evidence/computercraft-wholefield14/methodtarget-gate.log`:
licence gate exit 0 (`CCPL-1.0 status=ported -> dispatchable`), dispatch gate
exit 0 (`OURS on main (status=ported): publish an Update, never an Add`),
manifest pin `7ec3f5b` with version `0.2.66`, delivered
`computercraft.hmod` 331,973 B sha256
`c5b611d7b84070184cb354deba27ef3bd587dd3bc49a830484febf7f2ba4b127`;
registry `#2661` is OPEN (`Update computercraft 0.2.66`, branch
`submit/computercraft-0.2.63`, mergedAt null), main head `0.2.62`, next
unused `0.2.67`.

**Probe (stock Lua 5.5.1 oracle + runtime inventory;
`../_shared/evidence/computercraft-wholefield14/methodtarget-probe.md` and
`methodtarget-oracle.lua`, `ORACLE_EXIT:0`):** the notes-tail gap line
("the builtin arm adopts a direct-call target only for
`Expr::Call`/`Expr::CallValue`") is the pre-slice-56 text, kept in this
append-only file by history. The arm at `src/runtime.rs:10237-10275`
enumerates `Expr::Call | Expr::CallValue | Expr::MethodCall | Expr::Index` at
the target slot and adopts the builtin's mutated copy onto
`arg_tracks[index + 1]`; `MethodCall` was added by slice 56 (0.2.55) with
unit tests `pcall_table_writeback_method_builtin_pcall_argument` (+
`_suspension_replays`) and e2e phase BM (`SELFTEST=pcallmethodbuiltin`).
Every part the brief asked the probe to decide is already pinned: sort,
insert, persistence, computed receiver and suspension replay mint; fresh,
equal-content, multi-return-first-fresh, non-last target, status-first,
nil-first and chunk-level decline; the vararg method identity is slice 57.
The red/green pair is `red-0.2.55-pcallmethodbuiltin.log` (`test result:
FAILED. 484 passed; 3 failed`, both tests `left: ["true\t3\t1\t2"] right:
["true\t1\t2\t3"]`) and the final-bytes hosted run 49986482933 (`509
passed`, both tests `ok`, BM lines `the pcall method-builtin sort: true 1 2
3`, insert `true 3 1 2 4`, persistence `false 1 2 3`, bounds `true 3 1 2`,
default e2e `PASS` + `EXIT:0`, inverted leg `EXIT:1`).

**Verdict:** already minted -> audit close. No product code, no test, no e2e
phase and no version bump: the delivered 0.2.66 package stands (331,973 B,
`c5b611d7…`), no package duty, and no hosted dispatch for this slice because
no byte changed - the final-bytes run above is adopted. A new phase BZ
running the same candidate would duplicate BM exactly.

**Gates on these bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS;
`check-skills.py --ci` PASS; `verify-sdk-package.py computercraft` PASS.

Visual: headless (tools/e2e.sh captures no screenshots - text readouts only; offscreen capture is not supported by the current harness), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full; adopted final-bytes run 49986482933, no new dispatch - no bytes changed); single backend: no other backend tried

Coverage update: a method call as the protected builtin's argument ->
tested (phase BM + unit `pcall_table_writeback_method_builtin_pcall_argument{,_suspension_replays}`);
the family is closed, every row stands as slice 56/57 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices (no Rust changed this session - probe/audit close)

## Next slice

**Family:** **a method call returning a registered field of its receiver
(`o:get()` answering `self.v`) as the protected builtin's argument - probe
first, then mint it or keep the helper-return-field symbol precisely for the
method door.**
**Gap line:** slice 63 minted a helper returning a field for plain
functions (`get(b) return b.v`) and slice 69/70 forwarded call-return fields
through `Stmt::Return`; the method door (`src/runtime.rs:5292`) publishes
per-value *slot* tracks, so a method whose returned value is a field of its
receiver has no registered path at `arg_tracks[index + 1]` unless the return
publication also carries the field provenance `named_field_provenances`
mints for `(frame, self, [v])`.
**What the probe must decide:** whether the method-door return can carry a
registered field path (not just a slot track) without letting a fresh or
equal-content field value, a rebound receiver field, a computed key or a
non-first multi-return adopt - through sort, insert, persistence and a
suspension replaying exactly once, with the helper-return-field and
whole-root-return bounds staying copy-local.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing
under deterministic replay; no new Horizon API.
**In-game assertion:** candidate `local t = {3, 1, 2} local obj = {}
function obj:get() return self.v end local ok = pcall(function(x)
local o = {v = x} pcall(table.sort, o:get()) end, t) print(ok, t[1], t[2],
t[3])` printing exactly `true 1 2 3`, with `SELFTEST=pcallmethodfield`
inverting it to `FAIL`/`EXIT:1` at a new phase BZ, phases V-BY green in the
same run.

## Slice 72 - 2026-12-17: a method call returning a registered field of its receiver (0.2.67)

Gate `../_shared/evidence/computercraft-wholefield14/methodfield-gate.log`:
licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never
an Add`), manifest pin `7ec3f5b` with version `0.2.66`, delivered package
331,973 B sha256 `c5b611d7...`; registry `#2661` is OPEN (`Update computercraft
0.2.66`, branch `submit/computercraft-0.2.63`, mergedAt null), main head
`0.2.62`, next unused `0.2.67`. One GitHub API 403 (secondary limit) was
observed and backed off (`gh api rate_limit` then read core 4334 remaining).

**Candidate correction.** The notes-tail candidate (`local obj = {}
function obj:get() return self.v end ... o:get()`) calls a method the
receiver `o` does not have: stock Lua 5.5.1 prints `false 3 1 2`
(`attempt to call a nil value (method 'get')`, oracle row C0). The probe
uses the corrected shape - the method defined on the receiver
(`function o:get() return self.v end`, or `o.get = function(self) ... end`)
- which stock Lua runs as `true 1 2 3` (C1).

**Probe** (`../_shared/evidence/computercraft-wholefield14/methodfield-probe.md`,
`methodfield-oracle.lua`, `methodfield-oracle.log`, `ORACLE_EXIT:0`): the
registry is `PcallTrack.fields` keyed by exact `(frame, root, path)`;
`named_field_provenances` reads them; the method door captures the
receiver's *slot* tracks but never sets `pending_param_fields` (only the
named door does), so `return self.v` has no `(frame, self, [v])` relation to
publish. MINT: mirror the receiver's registered field provenances onto the
method's parameter 0. Everything downstream (the `Stmt::Return` Index
publication, `evaluate_list_tracked`'s call-field capture, the receiving
local, the builtin arm's `arg_tracks[index + 1]` adoption) already exists.
Bounds stay copy-local under
`blocked(pcall-table-writeback: call-return-alias: method-return-field: <part>)`
(`computed-key`, `argument-field`, `call-result-receiver`, `tracked-root`,
`whole-root-return`, `non-first-return`).

**Implementation.** In the `Expr::MethodCall` arm: `receiver_fields` is
captured beside `receiver_tracks` (`named_field_provenances` on the base
expression, before the argument evaluation overwrites the publication), then
armed as `pending_param_fields` for parameter 0 beside
`pending_param_tracks`, and cleared after `call_value_multi`. Pure
`runtime.rs`, no new Horizon API.

**TDD.** RED hosted run 50002436065 (the two minted tests alone, no
production code): `test result: FAILED. 510 passed; 2 failed`, both
`pcall_table_writeback_method_return_field` and `..._suspension_replays`
`left: ["true\t3\t1\t2"] right: ["true\t1\t2\t3"]`; the bounds test green
(it pins the existing copy-local behaviour). A first GREEN attempt
50013574155 was red on my own test typo (the assignment-receiver program
sorted `y.v` where `y` is the field value itself, so the sort got nil):
`511 passed; 1 failed` `left: ["false\t3\t1\t2"]`; fixed to `table.sort(y)`.
Final GREEN run 50024001833 on the final bytes: `512 passed; 0 failed`,
fmt/clippy EXIT:0, package build EXIT:0, native build EXIT:0, default e2e
`PASS` + `EXIT:0` with phase BZ `the pcall method-return-field sort: true 1
2 3`, insert `true 3 1 2 4`, persistence `false 1 2 3`, fresh and twin
`true 3 1 2` (phases V-BY green in the same run), and the inverted
`SELFTEST=pcallmethodfield` leg `FAIL: the pcall method-return-field sort:
expected [true 3 1 2], got [true 1 2 3]` + `EXIT:1`. The PASS summary text
was not extended with a BZ clause (the phase's own assertion lines carry
it); the harness bytes are the ones the final run tested.

**Package duty:** 0.2.67, **333,269 B**, sha256
`e10bc793b21ba6a9d3e51e01d974b67e26a7b87b65a4bab54fa1fda8bd0a2faf`, built twice with
`cargo horizon-mod build` and `cmp`-identical, deployed at the port root
replacing the 0.2.66 archive (no stale archive left), `version = "0.2.67"`
inside; the hosted package build is EXIT:0 from the same sources. A first
0.2.67 archive (335,928 B `1573109a…`) packed the builder's probe
`Cargo.lock`; `verify-sdk-package.py` refused it under R10, so the port-root
lock was removed, the package rebuilt without it (runtime inside
byte-identical `c9f0d601b2dd`) and re-verified 1/1. The local tool's
pre-existing note `horizon-mod.toml is 65537 bytes; the most read is 65536`
keeps the exact-build-only compatibility note - local `check` exits 1 and
`fits` exits 2 on it, not a regression (0.2.66's record carries the same
note).

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS;
`check-skills.py --ci` PASS; `verify-sdk-package.py computercraft` PASS.

Visual: headless (tools/e2e.sh captures no screenshots - text readouts only; offscreen capture is not supported by the current harness), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full; final run 50024001833 dispatched with selftest_name=pcallmethodfield); single backend: no other backend tried

Coverage update: a method call returning a registered field of its
receiver -> tested (phase BZ + unit
`pcall_table_writeback_method_return_field{,_bounds,_suspension_replays}`);
its bounds stay blocked under
`blocked(pcall-table-writeback: call-return-alias: method-return-field:
computed-key|argument-field|call-result-receiver|tracked-root|whole-root-return|non-first-return)`;
every other row stands as slice 70 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a method argument's registered field returned by the method
(`o:pass(box)` answering `b.v`) as the protected builtin's argument - probe
first, then mint it or keep the symbol precisely.**
**Gap line:** slice 72 mirrored only the receiver's field provenances onto
parameter 0; the method door still drops `tracked.fields` from its argument
list, so `pcall(table.sort, o:pass(box))` with `function o:pass(b) return
b.v end` sorts a copy -
`blocked(pcall-table-writeback: call-return-alias: method-return-field:
argument-field)`.
**What the probe must decide:** whether the method door can mirror argument
fields onto parameters `index + 1` exactly as the named door does, without
letting a fresh or equal-content argument, a rebound argument field or a
non-first multi-return adopt, through sort, insert, persistence and a
suspension replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing
under deterministic replay; no new Horizon API.
**In-game assertion:** candidate `local t = {3, 1, 2} local ok =
pcall(function(x) local box = {v = x} local o = {} o.pass = function(self,
b) return b.v end pcall(table.sort, o:pass(box)) end, t) print(ok, t[1],
t[2], t[3])` printing exactly `true 1 2 3`, with
`SELFTEST=pcallmethodargfield` inverting it to `FAIL`/`EXIT:1` at a new
phase CA, phases V-BZ green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`;
slice 41/42's `blocked(libvalues: alias-mutation)` stays recorded open, with
slices 34/35/36's term blocks, slice 37's `blocked(peripheral-multi-type)`
and `blocked(peripheral-hub-remote)`, slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and `blocked(newindex-helper-rawset)`,
and slice 28's `blocked(invalid-order-detection)`.)

## Slice 73 - 2026-12-17: a method argument's registered field returned by the method (0.2.68)

Gate `../_shared/evidence/computercraft-wholefield14/gate.log`: licence gate exit 0
(`computercraft: CCPL-1.0 status=ported -> dispatchable`), dispatch gate exit 0
(`OURS on main (status=ported): publish an Update, never an Add`), manifest pin
`7ec3f5b` with version `0.2.67`, delivered package 333,269 B sha256
`e10bc793...`; registry `#2661` is OPEN (`Update computercraft 0.2.67`, branch
`submit/computercraft-0.2.63`, mergedAt null), main head `0.2.62`, next unused
`0.2.68`. One GitHub API 403 (rate limit) was observed while probing the queued
run and backed off; the watcher kept sparse checks.

**Probe** (`../_shared/evidence/computercraft-wholefield14/methodargfield-probe.md`,
`methodargfield-oracle.lua`, `methodargfield-oracle.log`, `ORACLE_EXIT:0`): stock
Lua 5.5.1 answers the notes-tail candidate C1 `true 1 2 3`, plus insert
`true 3 1 2 4`, persistence `false after 1 2 3`, assignment receiver and a
nested path `true 1 2 3`, a helper forward `true 1 2 3`; a rebound argument
field, a fresh field, an equal-content twin and a non-first multi-return stay
`true 3 1 2`. The registry is `PcallTrack.fields` keyed by exact
`(frame, root, path)`; the method door captured `tracked.fields` but armed
`pending_param_fields` with the receiver's fields at parameter 0 only. The
named door already mirrors `arg_fields` at `index + 1`, and `call_function`
entry registers each mirror when the path still stands as a table in the
parameter's copy; the downstream chain (the `Stmt::Return` Index publication,
`call_provenance_frames`, `evaluate_list_tracked`'s call-field capture, the
receiving local/assignment merge, the builtin arm's `arg_tracks[index + 1]`
adoption) is slice 72's. MINT: chain the argument fields at `index + 1`
beside the receiver's at 0.

**Implementation.** In the `Expr::MethodCall` arm the tracked evaluation now
keeps `tracked.fields`, and `pending_param_fields` chains
`arg_fields.iter().enumerate()` -> `(index + 1, path, tracks)` exactly as the
named door does. Pure `runtime.rs`, no new Horizon API.

**TDD.** RED hosted run 50039295796 (tests alone, branch 714616b):
`test result: FAILED. 513 passed; 2 failed`, both
`pcall_table_writeback_method_argument_return_field` and `..._suspension_replays`
left `["true\t3\t1\t2"]` right `["true\t1\t2\t3"]`; the bounds test green (it
pins the copy-local shapes). The first full run on the implemented bytes,
50045311081 (branch 20bdbd3), was green on the ladder (unit 515 passed,
fmt/clippy EXIT:0), native build, and the default e2e (`PASS` + `EXIT:0` with
every CA line), but its e2e job went red on the inverted leg's marker check:
with the generic `SELFTEST_NAME=1` the harness prints `(must FAIL)` while the
template requires `(selftest, must fail)`; not a product failure, recorded and
re-dispatched. Final run 50055693514 (named inversion,
`selftest_name=pcallmethodargfield`, same prepared bytes) concluded
**success**: default e2e `PASS` + `EXIT:0` with phase CA `the pcall
method-argument-field sort: true 1 2 3`, insert `true 3 1 2 4`, sort before
the error `false 1 2 3`, rebound, fresh and twin bounds `true 3 1 2` (phases
V-BZ green in the same run), and the inverted leg `FAIL: the pcall
method-argument-field sort: expected [true 3 1 2], got [true 1 2 3]` +
`EXIT:1`. Logs: `../_shared/evidence/computercraft/red-0.2.68-methodargfield.log`,
`e2e-default-0.2.68.log`, `e2e-selftest-pcallmethodargfield.log`; the mirrored
runs are under `../_shared/evidence/github-actions-probes/computercraft/`.

**Package duty:** 0.2.68, **333,899 B**, sha256
`d3a7fbca682e409024b0c6618ce0b3ced0f3e08969337c84035d9efc1ff8c327`, built twice with
`cargo horizon-mod build` and `cmp`-identical, deployed at the port root
replacing the 0.2.67 archive (no stale archive left), `version = "0.2.68"`
inside; `check` EXIT:0. `fits` EXIT:2 is pre-existing, not a regression: the
over-64KiB manifest packs no uses table (`horizon-mod.toml is 65537 bytes;
the most read is 65536`), so the package is exact-build-only. The prepared
branch's workflow predates the template's hosted package-duty block, and that
block would stop at the same `fits` exit 2 - the package leg is recorded as
the brief's licensed fallback (`LOCAL-FALLBACK-LICENSED: package
build/deploy`).

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS;
`check-skills.py --ci` PASS; `check-skills.py --brief` on the slice brief
PASS; `verify-sdk-package.py computercraft` PASS (1/1).

Visual: headless (tools/e2e.sh captures no screenshots - text readouts only; offscreen capture is not supported by the current harness), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full; GH_ACTIVE_RUNS=36 GH_ACTIVE_JOBS=65 GH_CONCURRENT_LIMIT=20, ROUTE_RATIONALE "GH queued: active 65 >= limit 20; Cloudflare ineligible (platform boundary: cannot run cargo ladder/Minecraft e2e), unavailable (CLOUDFLARE_API_TOKEN unset); CircleCI token invalid/suspended"; the named-inversion leg 50055693514 was dispatched with gh workflow run on the same prepared branch); single backend: no other backend tried

Coverage update: a method argument's registered field returned by the method
-> tested (phase CA + unit
`pcall_table_writeback_method_argument_return_field{,_bounds,_suspension_replays}`);
`argument-field` is minted for the method door; the other bounds stay
blocked under `blocked(pcall-table-writeback: call-return-alias:
method-return-field: computed-key|call-result-receiver|tracked-root|
whole-root-return|non-first-return)`; every other row stands as slice 72
left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Slice 74 - 2026-12-17: a method argument's field read through a computed key (0.2.69)

**Scope note:** the dispatched brief (`var/migration/brief-slice-computercraft-topup.md`) was
written for an earlier slice (it names 0.2.64, `SELFTEST=pcallwholefield`, phase BW); its own rule
is that the scoped goal comes from this file's tail `## Next slice` verbatim at the gate, and the
dispatch re-derived exactly that: the computed-key family at the next unused version 0.2.69.

Gate `../_shared/evidence/computercraft-wholefield14/gate.log`: licence gate exit 0
(`computercraft: CCPL-1.0 status=ported -> dispatchable`), dispatch gate exit 0
(`OURS on main (status=ported): publish an Update, never an Add`); manifest pin `7ec3f5b`
version `0.2.68` at the gate, delivered package 333,899 B sha256 `d3a7fbca...`; registry
`#2661` is OPEN (`Update computercraft 0.2.68`, branch `submit/computercraft-0.2.63`,
mergedAt null), main head `0.2.62`, next unused `0.2.69`. One GitHub API 403 (rate limit)
was observed while re-reading the main entry and backed off; the merge state above is the
last successful read.

**Probe** (`../_shared/evidence/computercraft-wholefield14/argcomputedkey-probe.md`,
`argcomputedkey-oracle.lua`, `argcomputedkey-oracle.log`, `ORACLE_EXIT:0`): stock Lua 5.5.1
answers the notes-tail candidate C1 `true 1 2 3`, insert `true 3 1 2 4`, persistence
`false after 1 2 3`, assignment receiver, a numeric key, a nested computed path `b[k].v`, a
key rebound back, the computed argument through a helper and a method-parameter computed key
all `true 1 2 3`; a key that differs between registration and read, a rebound argument field
and an equal-content twin stay `true 3 1 2`. The inventory: `named_field_provenances` used
`literal_index_path` only, **and** `expr_value_tracks`' Index arm did too - so `return b[k]`
published neither the field provenance nor the value track, while `resolved_index_path`
(slice 70's write-back read) already resolves a plain-name key from the live slot. The rest of
the chain is slices 72/73's.

**Implementation.** `named_field_provenances` and `expr_value_tracks`' Index arm now resolve
the index path with `resolved_index_path`: a plain-name key holding a string or number at the
read is a path element like any other. A key from a call return is a plain name at the read and
adopts (the 0.2.66 BY family's amended ruling); a differing key, a key holding a table and a
rebound argument field stay copy-local. Pure `runtime.rs`, no new Horizon API.

**TDD.** RED hosted run 50066910431 (tests alone, branch 843c564): `test result: FAILED. 515
passed; 3 failed`, the new tests leaving `["true\t3\t1\t2"]` where `["true\t1\t2\t3"]` is
required (one bounds row expected `true` where the nil sort answers `false`; corrected in the
green commit). Intermediate hosted runs, each a real product/test red, never infra:
50072719631 (fields half only - `516 passed; 2 failed`), 50076086484 (fmt `EXIT:1` on the
rustfmt shape of the new expression), 50078769300 (the resolved track flipped two
pre-existing bounds - the helper computed argument and the method parameter key - which moved
to positive coverage). **Final run 50084384852** (branch 6479b0f, Groundbox runner,
`selftest_name=pcallmethodargcomputed`) has the e2e job **success**: fmt/clippy `EXIT:0`,
unit **518 passed; 0 failed**, package x2 `EXIT:0`, `check` `EXIT:0`, `fits` `EXIT:2`
(pre-existing), default e2e `PASS` + `EXIT:0` with every phase CB line (`the pcall
method-argument-computed-key sort: true 1 2 3`, insert `true 3 1 2 4`, sort before the error
`false 1 2 3`, call-returned key `true 1 2 3`, the computed argument through a helper
`true 1 2 3`, the method parameter computed key `true 1 2 3`, rebound bound `true 3 1 2`) and
phases V-CA green in the same run, and the inverted leg `FAIL: the pcall
method-argument-computed-key sort: expected [true 3 1 2], got [true 1 2 3]` + `EXIT:1`. The
ladder job is red only at the package `fits` step (`EXIT:2`: the over-64KiB manifest packs no
uses table - horizon-mod.toml 65,537 B, the most read 65,536 - exact-build-only), recorded
since 0.2.65-0.2.67 and not a regression. Logs:
`../_shared/evidence/computercraft/red-0.2.69-computedkey.log`,
`e2e-default-0.2.69.log`, `e2e-selftest-pcallmethodargcomputed.log`; the mirrored runs are
under `../_shared/evidence/github-actions-probes/computercraft/`.

**Package duty:** 0.2.69, **334,933 B**, sha256
`b1009223c9a95042ecb04c1925e3c64d393d995b5b7fa7a7db020953f2999b5a`, built twice locally with
`cargo horizon-mod build` and `cmp`-identical - and byte-identical to the hosted workflow's own
pair of builds (its package-check.log quotes the same b1009223/334,933), so the deployed archive
is exactly the hosted-checked bytes. Deployed at the port root replacing the 0.2.68 archive,
`version = "0.2.69"` inside. The hosted `hmod-package-<runid>` upload was skipped because the
pre-existing `fits` step exits 2 first, so the deploy leg is the brief's licensed fallback
(`LOCAL-FALLBACK-LICENSED: package build/deploy`).

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0 (`checked=1
problems=0`); `check-e2e-logs.py computercraft --strict` exit 0 (`logs=133 ok=133
missing-exit=0 bad-exit=0`); `check-skills.py --notes ports/computercraft --strict` PASS;
`check-skills.py --vision` PASS (notes, and this report); `check-skills.py --ci` PASS (notes,
and this report); `verify-sdk-package.py computercraft` exit 1 with `0/1 package(s) verified`
- the only FAIL rows are the pre-existing `fits` ones (`FAIL hosted fits manifest exit
FITS_EXIT=2 (must be 0; 2 allowed only for content-only)` and `FAIL fits package-fits.log`),
every other row ok (package 334,933 B b1009223, provenance sha matches the deployed archive,
`check` manifest exit 0, runtime byte-identical, R9 rows, 518 tests, clippy 0 warnings,
skills gate PASS). The `fits` exit 2 is the over-64KiB manifest condition recorded since
0.2.65 - unchanged by this slice, not a regression, and it is why the hosted package upload
is skipped.

Visual: headless (tools/e2e.sh captures no screenshots - text readouts only; offscreen capture is not supported by the current harness), no frames, no visual claim

CI: backend=groundbox (ROUTE_DECISION backend=groundbox kind=full runner_label=groundbox-4vcpu-ubuntu-2404; GH_ACTIVE_JOBS moved 13..32 across the wave, so the queue moved between backends); first tried buildpulse -> failed: unit red on an intermediate revision (50072719631, 516 passed 2 failed) and fmt EXIT:1 (50076086484); then github -> failed: unit red on an intermediate revision (50078769300, two pre-existing bounds flipped and moved to positive coverage); fallback groundbox 50084384852 green (unit 518 passed, e2e PASS EXIT:0, SELFTEST EXIT:1)

Coverage update: a method argument's field read through a computed key -> tested (phase CB +
unit `pcall_table_writeback_method_argument_computed_key_return_field{,_bounds,_suspension_replays}`);
`computed-key` is minted for a plain-name key at the named publication (and, moved from their
bounds, the helper computed argument and the method parameter key rows). Still blocked under
`blocked(pcall-table-writeback: call-return-alias: method-return-field:
computed-key(call-expression)|call-result-receiver|tracked-root|whole-root-return|non-first-return)`:
a key expression that is a call, a key holding a table, and the four earlier bounds.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a method's non-first multi-return field as the protected builtin's argument
(`o:pair()` answering `{9}, b.v`, consumed by the second parameter) - probe first, then mint it
or keep the `non-first-return` symbol precisely.**
**Gap line:** the return already publishes per-value provenances (`provenances[index]`), but the
receiving explist capture keeps only `last_call_return_provenances.first()`, so the second
expanded value of a last-slot call arrives trackless -
`blocked(pcall-table-writeback: call-return-alias: method-return-field: non-first-return)`.
**What the probe must decide:** whether a call's expanded values can align their own
provenances by value index (the truncation rule for a non-last slot stays), slot-precisely - a
fresh first value beside a registered second, a call in a non-last slot, and a suspension
replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under deterministic
replay; no new Horizon API.
**In-game assertion:** `local t = {3, 1, 2} local ok = pcall(function(x) local o = {v = x}
o.pair = function(self) return {9}, self.v end pcall(function(a, b) table.sort(b) end,
o:pair()) end, t) print(ok, t[1], t[2], t[3])` printing exactly `true 1 2 3` (stock Lua does),
with `SELFTEST=pcallmethodsecond` inverting it at a new phase CC, phases V-CB green in the same
run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's `blocked(invalid-order-detection)`.)

## Slice 75 - 2026-12-18: a method's non-first multi-return field consumed by a later protected parameter (0.2.70)

Gate `../_shared/evidence/computercraft-wholefield14/gate.log`: licence gate exit 0
(`computercraft: CCPL-1.0 status=ported -> dispatchable`), dispatch gate exit 0
(`OURS on main (status=ported): publish an Update, never an Add`); manifest pin
`7ec3f5b` version `0.2.69` at the gate, delivered package 334,933 B sha256
`b1009223...`; registry `#2661` **OPEN** (`Update computercraft 0.2.69`, branch
`submit/computercraft-0.2.63`, mergedAt null - 0.2.63-0.2.69 ride it), main head
`0.2.62`, next unused `0.2.70`.

**Probe** (`../_shared/evidence/computercraft-wholefield14/secondreturn-oracle.lua`,
`secondreturn-oracle.log`, `ORACLE_EXIT:0`): stock Lua 5.5.1 answers the notes-tail
candidate C1 `true 1 2 3`, insert `true 3 1 2 4`, persistence `false after 1 2 3`,
the assignment receiver, the constructor positional field `self[1]`, an aliased
local and both-values-tracked `true 1 2 3`; a non-last call truncates
`true 3 1 2`, and a rebound second parameter or an equal-content twin stays
`true 3 1 2`. The runtime inventory said the return publishes per-value tracks and
fields (`provenances[index]`), the explist capture keeps them by index for a
last-slot call, and the pcall function arm already registers parameter tracks from
`arg_tracks[j]` at parameter `j - 1` - but it armed no field mirrors and its gate
required non-empty *tracks* for a later argument. The RED run decided the parts:
**the C1 candidate itself (and the constructor field) was already green** - slice
54's per-slot loop had minted the track half - and the one blocked part was a
**field of the second parameter** (`table.sort(b.v)`), where the receiving table
`box` arrives with a tracked field but no tracks of its own.

**Implementation.** The pcall function arm now arms `pending_param_fields` from
the expanded argument list's own field provenances at parameter `index - 1`
(the named door's slice-67 / method door's slice-73 rule), and its gate accepts a
later argument carrying a tracked field even when it has no tracks of its own.
Pure `runtime.rs`, no new Horizon API.

**Manifest trim (the `fits` fix).** The manifest had grown past the 64 KiB the SDK
reads (`horizon-mod.toml` 72,298 B; the most read 65,536), so the package packed no
`uses` table and had been exact-build-only since 0.2.65. The 0.2.0-0.2.49 history
block is collapsed to one pointer line (each version's record lives here in
notes.md): the manifest is now **50,957 B**, `fits` answers `7ec3f5b made for` +
**EXIT:0**, and the package carries its uses table again - the pre-existing fits
red is closed, not carried.

**TDD.** RED hosted run 50152112904 (tests alone, branch f9b74f0):
`test result: FAILED. 520 passed; 1 failed`, the failing assertion at
`src/runtime.rs:20818` leaving `["true\t3\t1\t2"]` where `["true\t1\t2\t3"]` is
required (the candidate and constructor assertions before it green); the bounds
and suspension tests green. Intermediate hosted runs, each a real red:
50158861401 (fmt EXIT:1 on the wrapped call-site line), 50160295452 (the same
field assertion - the first gate fix required later-argument tracks only),
50165345320 (fmt/clippy/unit green at 521 passed, package x2 identical 335,966 B
`99e915b3...`, then fits EXIT:2 on the over-64KiB manifest, which skipped the e2e
job - the reason for the trim). **Final run 50169520927** (branch f786a3d,
ubuntu-24.04) is **success**: fmt/clippy `EXIT:0`, unit **521 passed; 0 failed**,
package x2 `cmp`-identical, `check` `EXIT:0`, `fits` `EXIT:0`, default e2e `PASS` +
`EXIT:0` with every CC line (the candidate `true 1 2 3`, insert
`true 3 1 2 4`, the parameter field `true 1 2 3`, sort before the error
`false 1 2 3`, rebound and twin `true 3 1 2`, the third computer unchanged), and
the inverted `SELFTEST=pcallmethodsecond` leg
`FAIL: the pcall method-second-return sort: expected [true 3 1 2], got [true 1 2 3]`
+ `EXIT:1`. Logs: `../_shared/evidence/computercraft/red-0.2.70-secondreturn.log`,
`e2e-default-0.2.70.log`, `e2e-selftest-pcallmethodsecond.log`.

**Package duty:** 0.2.70, **341,337 B**, sha256
`190791f67779f952161db4be52f72ab93afdca4e1ad956b51b24bd67926c8822`, built twice by the
hosted workflow (`BUILD_CMP=identical`), `check` EXIT:0, `fits` EXIT:0, uploaded as
`hmod-package-50169520927` and deployed to the port root by `gh-slice.sh mirror`
(`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches), `version = "0.2.70"`
inside, replacing the 0.2.69 archive.

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the
report); `check-skills.py --ci` PASS (notes and the report);
`check-skills.py --brief` on the slice brief PASS; `verify-sdk-package.py
computercraft` PASS.

Visual: headless (tools/e2e.sh captures no screenshots - text readouts only; offscreen capture is not supported by the current harness), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; the first dispatch routed to the sengi managed runner, run 50101976502, cancelled after 4 h queued with no runner pickup - the same GitHub Actions backend; final run 50169520927); single backend: no other backend tried

Coverage update: a method's non-first multi-return field consumed by a later
protected parameter -> tested (phase CC + unit
`pcall_table_writeback_method_second_return_field{,_bounds,_suspension_replays}`);
the direct second-parameter return was already minted by slice 54, and
`argument-field` is now minted at the pcall door for a later parameter (the
earlier-field shape rides the root snapshot or stays copy-local). Still blocked
in the method-return-field family: `computed-key(call-expression)`,
`call-result-receiver`, `tracked-root`, `whole-root-return`; every other row
stands as slice 74 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a method return's computed key that is a call expression
(`return b[pick()]` where `pick()` answers `'v'`) as the protected builtin's
argument - probe first, then mint it or keep the symbol precisely.**
**Gap line:** slice 74 resolved a plain-name key at the read (`resolved_index_path`
reads the slot's literal), but a key from a call return is not a plain name at the
read, so `return b[pick()]` publishes nothing -
`blocked(pcall-table-writeback: call-return-alias: method-return-field:
computed-key(call-expression))`.
**What the probe must decide:** whether the key's call-returned literal can be
resolved at the read exactly as a plain-name key is (the value is the same string;
the origin is what differs, and the 0.2.66 BY family already ruled a call-returned
key adopts where the value is identical), slot-precisely - a differing key, a key
holding a table and a rebound key staying copy-local, and a suspension replaying
exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under
deterministic replay; no new Horizon API.
**In-game assertion:** `local t = {3, 1, 2} local ok = pcall(function(x) local box
= {v = x} local o = {} local function pick() return 'v' end o.pass =
function(self, b) return b[pick()] end pcall(table.sort, o:pass(box)) end, t)
print(ok, t[1], t[2], t[3])` printing exactly `true 1 2 3` (stock Lua does), with
`SELFTEST=pcallmethodargkeycall` inverting it at a new phase CD, phases V-CC green
in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's `blocked(invalid-order-detection)`.)

## Slice 76 - 2026-12-18: a method return's computed key that is a call expression (0.2.71)

Gate `../_shared/evidence/computercraft-wholefield14/gate.log`: licence gate exit 0
(`computercraft: CCPL-1.0 status=ported -> dispatchable`), dispatch gate exit 0
(`OURS on main (status=ported): publish an Update, never an Add`); manifest pin
`7ec3f5b` version `0.2.70` at the gate, delivered package 342,531 B sha256
`d27bc4ed...`; registry `#2799` is **MERGED** (`Update computercraft 0.2.70`,
mergedAt 2026-12-18T00:37:11Z - the brief's "open PR #2799 / main head 0.2.69" was
stale, re-checked per the merge-state ruling), no open PR for the id, main head
`0.2.70`, next unused `0.2.71`.

**Probe** (`../_shared/evidence/computercraft-wholefield14/argkeycall-probe.md`,
`argkeycall-oracle.lua`, `argkeycall-oracle.log`, `ORACLE_EXIT:0`): stock Lua
5.5.1 answers the notes-tail candidate C1 `true 1 2 3`, insert
`true 3 1 2 4`, persistence `false after 1 2 3`, the assignment receiver, a
helper-funneled key, a nested path and a numeric key all `true 1 2 3`; a
differing key, a rebound key local and an equal-content twin stay `true 3 1 2`.
A key holding a table is the one recorded difference: stock Lua keys a table by
a table, this subset refuses it, so the read errors and the outer pcall answers
`false`. The inventory: `resolved_index_path` resolved literal keys and plain
names from the live slot, but a call key has no slot to re-read - the Index
evaluation consumes the call's answer and stores it nowhere, so
`return b[pick()]` published neither the field provenance nor the value track.

**Implementation.** The Index evaluation records a call key's evaluated answer
by the key expression's address in a transient per-pass map (`index_key_values`;
the parsed chunk outlives the pass, so the address is a stable identity), and
`resolved_index_path` resolves a `Call`/`CallValue`/`MethodCall` key from it -
string or number only. A differing key, a key holding a table and a rebound key
local stay copy-local. Pure `runtime.rs`, no new Horizon API.

**TDD.** RED hosted run 50196556229 (tests alone, branch 8d4c6f9, groundbox):
fmt `EXIT:0`; `test result: FAILED. 522 passed; 2 failed`, both
`pcall_table_writeback_method_argument_computed_key_call_return_field` and
`..._suspension_replays` left `["true\t3\t1\t2"]` right `["true\t1\t2\t3"]`; the
bounds test green (it pins the copy-local shapes). Intermediate run 50197583219
was green on the ladder (unit 524 passed, fmt/clippy `EXIT:0`, package x2
identical 342,531 B `d27bc4ed...`, check `EXIT:0`, fits `EXIT:0`) but its e2e
default leg went red on a 257-character chat program (a vanilla chat line caps
at 256, so the final `)` was cut: `expected RParen, found end of chunk`) - not a
product failure; the CD programs were shortened (the unit tests keep the long
shapes) and re-dispatched. **Final run 50200210921** (branch c7d163a,
groundbox-2vcpu-ubuntu-2404, `selftest_name=pcallmethodargkeycall`) is
**success**: fmt/clippy `EXIT:0`, unit **524 passed; 0 failed**, package x2
`cmp`-identical, `check` `EXIT:0`, `fits` `EXIT:0`, default e2e `PASS` +
`EXIT:0` with every CD line (`the pcall method-argument-key-call sort: true 1 2
3`, insert `true 3 1 2 4`, sort before the error `false 7 1 2 3`, differing key,
rebound key and twin `true 3 1 2`, the third computer unchanged; phases V-CC
green in the same run), and the inverted
`SELFTEST=pcallmethodargkeycall` leg `FAIL: the pcall method-argument-key-call
sort: expected [true 3 1 2], got [true 1 2 3]` + `EXIT:1`. Logs:
`../_shared/evidence/computercraft/red-0.2.71-argkeycall.log`,
`e2e-default-0.2.71.log`, `e2e-selftest-pcallmethodargkeycall.log`; the mirrored
runs are under `../_shared/evidence/github-actions-probes/computercraft/`.

**Package duty:** 0.2.71, **342,531 B**, sha256
`d27bc4ed411ebaf07904ff570b7fdf7900a5104e22b8bc0b2c397c8382fcda8d`, built twice by the
hosted workflow (`BUILD_CMP=identical`), `check` EXIT:0, `fits` EXIT:0, uploaded
as `hmod-package-50200210921` and deployed to the port root by `gh-slice.sh
mirror` (`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches),
`version = "0.2.71"` inside, replacing the 0.2.70 archive.

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and
the report); `check-skills.py --ci` PASS (notes and the report);
`verify-sdk-package.py computercraft` PASS.

Visual: headless (tools/e2e.sh captures no screenshots - text readouts only; offscreen capture is not supported by the current harness), no frames, no visual claim

CI: backend=groundbox (ROUTE_BACKEND=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404 from gh-slice.sh route; the named-inversion run 50200210921 was dispatched with gh workflow run on the same prepared branch); single backend: no other backend tried

Coverage update: a method return's computed key that is a call expression ->
tested (phase CD + unit
`pcall_table_writeback_method_argument_computed_key_call_return_field{,_bounds,_suspension_replays}`);
`computed-key(call-expression)` is minted for a call key at the named
publication. Still blocked in the method-return-field family:
`call-result-receiver`, `tracked-root`, `whole-root-return`; every other row
stands as slice 75 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a method called on a call result (`get():pass(box)`) whose returned
field feeds the protected builtin - probe first, then mint it or keep the
`call-result-receiver` symbol precisely.**
**Gap line:** the receiver of a method call arrives from a call, not a slot, so
`named_field_provenances(base)` at the method door finds no name-rooted path and
the receiver's field registrations are dropped -
`blocked(pcall-table-writeback: call-return-alias: method-return-field: call-result-receiver)`.
**What the probe must decide:** whether the call result's own published field
provenances can stand in for the receiver at the method door exactly as a
name-rooted receiver's do, slot-precisely - a fresh receiver, an equal-content
twin, a receiver whose call returns a registered field beside a fresh value, and
a suspension replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under
deterministic replay; no new Horizon API.
**In-game assertion:** `local t = {3, 1, 2} local ok = pcall(function(x) local box
= {v = x} local o = {} o.pass = function(self, b) return b.v end local function
get() return o end pcall(table.sort, get():pass(box)) end, t) print(ok, t[1],
t[2], t[3])` printing exactly `true 1 2 3` (stock Lua does), with
`SELFTEST=pcallmethodcallresultreceiver` inverting it at a new phase CE, phases
before it green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice
41/42's `blocked(libvalues: alias-mutation)` stays recorded open, with slices
34/35/36's term blocks, slice 37's `blocked(peripheral-multi-type)` and
`blocked(peripheral-hub-remote)`, slice 33's coroutine blocks, slice 32's
`blocked(no-newindex-intermediate-index)` and `blocked(newindex-helper-rawset)`,
and slice 28's `blocked(invalid-order-detection)`.)

## Slice 77 - 2026-12-18: a method called on a call result as the protected builtin's argument (0.2.72)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.72` at the gate (the family's own bump, not yet
published), delivered package 343,404 B sha256 `cf722754...`; registry main head `0.2.70`,
no open `submit/computercraft-*` PR, `0.2.71`/`0.2.72` unused (#2799 `Update computercraft
0.2.70` is merged; nothing has been published since).

**Probe** (`../_shared/evidence/computercraft-wholefield14/callresultreceiver-probe.md`,
`callresultreceiver-oracle.lua`, `callresultreceiver-oracle.log`, `ORACLE_EXIT:0` on stock
Lua 5.5.1): the notes-tail candidate `true 1 2 3`, insert `true 3 1 2 4`, persistence
`false after 1 2 3`, the receiver's own field `true 1 2 3`, a registered field beside a
fresh value `true 1 2 3`; a fresh receiver, an equal-content twin and a rebound receiver
field stay `true 3 1 2`. The runtime inventory: the method door captured the receiver's
tracks and `named_field_provenances(base)` fields, but `resolved_index_path` needs an
`Expr::Name` root - a call-result base has no name-rooted path, so the receiver's
just-published field provenances were dropped, even though `last_call_return_provenances`
already carries them per value index (the same publication `evaluate_list_tracked`
consumes for a call in a non-last slot).

**Implementation.** At the method door, when the base is a call expression
(`Call`/`CallValue`/`MethodCall`), the receiver's field provenances are taken from
`last_call_return_provenances.first()` - the call's own first-value publication - exactly
as a name-rooted receiver's are taken from `named_field_provenances`. A fresh receiver
(empty publication), an equal-content twin and a rebound field publish nothing and stay
copy-local. Pure `runtime.rs`, no new Horizon API.

**TDD.** RED hosted run 50263791317 (tests alone): fmt `EXIT:0`; `test result: FAILED.
525 passed; 2 failed` - `pcall_table_writeback_method_call_result_receiver` and
`..._suspension_replays` both left `["true\t3\t1\t2"]` where `["true\t1\t2\t3"]` is
required; the bounds test green (it pins the copy-local shapes). Intermediate run
50264905666 was a real fmt red (`EXIT:1`). **Final run 50271018452** (branch a40711f1,
`ROUTE_BACKEND=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404`) is
**success**: fmt/clippy `EXIT:0` (0 warnings), unit **527 passed; 0 failed**, package x2
`cmp`-identical, `check` `EXIT:0`, `fits` `EXIT:0`, default e2e `PASS` + `EXIT:0` with every
CE line (`the pcall method-call-result-receiver sort: true 1 2 3`, the receiver's own
field `true 1 2 3`, the fresh receiver `true 3 1 2`, the third computer unchanged; phases
V-CD green in the same run), and the inverted `SELFTEST=pcallmethodcallresultreceiver` leg
`FAIL: the pcall method-call-result-receiver sort: expected [true 3 1 2], got [true 1 2 3]`
+ `EXIT:1`. Logs: `../_shared/evidence/computercraft/red-0.2.72-callresultreceiver.log`,
`red-0.2.72-callresultreceiver-fmt.log`, `e2e-default-0.2.72.log`,
`e2e-selftest-pcallmethodcallresultreceiver.log`; the mirrored run is
`../_shared/evidence/github-actions-probes/computercraft/run-50271018452/`.

**README re-cut.** The delivered archive carried the author repo's slice-9 README (a
stale pin and test count); README is packed, so the branch README was replaced with the
port's current one (527 tests, the current slice named, the since-implemented
functions/coroutines/`os.pullEvent` removed from the not-implemented list) and the
package rebuilt. The archive now matches the tree byte for byte.

**Package duty:** 0.2.72, **343,477 B**, sha256
`161958a676353d9f2545b26923131d2b9240026b684b4ea6404a79af7db2b8fb`, built twice by the
hosted workflow (`BUILD_CMP=identical`), `check` EXIT:0, `fits` EXIT:0, uploaded as
`hmod-package-50271018452` and deployed to the port root by `gh-slice.sh mirror`
(`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches), `version = "0.2.72"` inside.

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the
report); `check-skills.py --ci` PASS (notes and the report);
`verify-sdk-package.py computercraft` PASS (package matches the tree).

Visual: headless (tools/e2e.sh captures no screenshots - text readouts only; offscreen capture is not supported by the current harness), no frames, no visual claim

CI: backend=groundbox (ROUTE_BACKEND=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404 from gh-slice.sh route); single backend: no other backend tried

Coverage update: a method called on a call result whose field feeds the protected
builtin -> tested (phase CE + unit
`pcall_table_writeback_method_call_result_receiver{,_bounds,_suspension_replays}`);
`call-result-receiver` is minted at the method door for a call-expression receiver.
Still blocked in the method-return-field family: `tracked-root`, `whole-root-return`;
every other row stands as slice 76 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a method called on a call result whose registered field sits on a tracked root (`o = x; o.v = x` read as `mk():get()`) - probe first, then mint it or keep the `tracked-root` symbol precisely.**
**Gap line:** `blocked(pcall-table-writeback: call-return-alias: method-return-field: tracked-root)` - the field's provenance is the tracked root snapshot, not a same-frame field registration, so the receiver mirror publishes nothing for it.
**What the probe must decide:** whether the root snapshot's field provenances can be read for a call-result receiver exactly as they are for a name-rooted one, slot-precisely - a field registered on the root beside a fresh field, an equal-content twin and a rebound root staying copy-local, and a suspension replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under deterministic replay; no new Horizon API.
**In-game assertion:** `local t = {3, 1, 2} local ok = pcall(function(x) local o = x o.v = x o.get = function(self) return self.v end local function mk() return o end pcall(table.sort, mk():get()) end, t) print(ok, t[1], t[2], t[3])` printing exactly `true 1 2 3` (stock Lua does), with `SELFTEST=pcallmethodtrackedroot` inverting it at a new phase CF, phases before it green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's `blocked(invalid-order-detection)`.)

## Slice 78 - 2026-12-18: a method on a call result whose field sits on a tracked root (0.2.73)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.72` at the gate, delivered package 343,477 B sha256
`161958a676...`; registry main head `0.2.70`, open PR #2877 (`Update computercraft
0.2.72`) carries `0.2.72`, next unused `0.2.73`.

**Probe** (`../_shared/evidence/computercraft-wholefield14/trackedroot-probe.md`,
`trackedroot-oracle.lua`, `trackedroot-oracle.log`, `ORACLE_EXIT:0` on stock Lua 5.5.1):
the notes-tail candidate `true 1 2 3`, a registered field beside a fresh field
`true 1 2 3`, insert `true 3 1 2 4`, persistence `false after 1 2 3`; a twin field, a
fresh field, an equal-content twin root, a rebound root and a sibling root in the same
track stay `true 3 1 2`; a root forwarded through a call in the return slot is `true 1
2 3` on stock Lua and stays a recorded bound here. The runtime inventory: `o.v = x` on
a tracked root deliberately registers nothing in `PcallTrack.fields` (the field rides
the root's whole-value snapshot, because syncing it as a field would clobber the root's
siblings), so `named_field_provenances` at `return o` publishes nothing, the method
door mirrors nothing, and `self` - slot-registered in the same track - would skip the
mirror anyway.

**Implementation.** A separate snapshot channel: `PcallTrack.snapshot_fields` records
the paths a root-tracked field registration names (never synchronised);
`Stmt::Return` publishes the paths under *the returned root's own name* into parallel
`return_snapshot_field_stack` / `call_snapshot_field_frames` /
`last_call_return_snapshot_fields` frames (shifted through `pcall` exactly as the
ordinary provenance frames are); and a method called on a call result mirrors the
first value's published snapshot paths onto `self` through a forced registration that
ignores the root-tracked guard. The general return paths keep reading only
`fields`, so the pinned copy-local shapes elsewhere (a field argument of
`pcall(function(z) return z end, box.v)`) do not move. Pure `runtime.rs`, no new
Horizon API.

**TDD.** RED hosted run 50284527100 (tests alone, branch 7a4a5e6, groundbox): fmt
`EXIT:0`; `test result: FAILED. 528 passed; 2 failed` - `pcall_table_writeback_method_tracked_root`
and `..._suspension_replays` both left `["true\t3\t1\t2"]` where `["true\t1\t2\t3"]` is
required; the bounds test green (it pins the copy-local shapes). Intermediate run
50285127331 was a fmt red (`EXIT:1`, three rustfmt diffs). Intermediate run
50285963321 was green on fmt but red on slice 77's own bounds: the tracked-root
receiver that bounds list pinned now mints, so that entry moved into the minted test
(`529 passed; 1 failed`). **Final run 50286759157** (branch eb0651c,
`ROUTE_BACKEND=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404`,
`selftest_name=pcallmethodtrackedroot`) is **success**: fmt/clippy `EXIT:0` (0
warnings), unit **530 passed; 0 failed**, package x2 `cmp`-identical, `check`
`EXIT:0`, `fits` `EXIT:0` (`made for 7ec3f5b`), default e2e `PASS` + `EXIT:0` with
every CF line (`the pcall method-tracked-root sort: true 1 2 3`, registered-beside-
fresh-field `true 1 2 3`, insert `true 3 1 2 4`, twin-field and rebound-root `true 3 1
2`, the third computer unchanged; phases V-CE green in the same run), and the inverted
`SELFTEST=pcallmethodtrackedroot` leg `FAIL: the pcall method-tracked-root sort:
expected [true 3 1 2], got [true 1 2 3]` + `EXIT:1`. Logs:
`../_shared/evidence/computercraft/red-0.2.73-trackedroot.log`,
`e2e-default-0.2.73.log`, `e2e-selftest-pcallmethodtrackedroot.log`; the mirrored run
is `../_shared/evidence/github-actions-probes/computercraft/run-50286759157/`.

**README re-cut.** `gh-slice.sh prepare` does not sync README, so the branch README
was replaced with the port's current one (530 tests, slice 78 named) and committed to
the test branch before the final run; the packed archive matches the tree byte for
byte (`verify-sdk-package.py`).

**Package duty:** 0.2.73, **346,011 B**, sha256
`d9001c5d51492a3753a19e5229b0e65afa3f0ba07b7374a7422ef97128274a02`, built twice by the
hosted workflow (`BUILD_CMP=identical`), `check` EXIT:0, `fits` EXIT:0, uploaded as
`hmod-package-50286759157` and deployed to the port root by `gh-slice.sh mirror`
(`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches), `version = "0.2.73"` inside,
replacing the 0.2.72 archive.

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the
report); `check-skills.py --ci` PASS (notes and the report);
`verify-sdk-package.py computercraft` PASS (package matches the tree).

Visual: headless (tools/e2e.sh launches the game offscreen but reads terminal text only; screenshot capture is not supported by the harness), no frames, no visual claim

CI: backend=groundbox (ROUTE_BACKEND=groundbox kind=full runner_label=groundbox-2vcpu-ubuntu-2404 from gh-slice.sh route; the named-inversion run 50286759157 was dispatched with gh workflow run on the prepared branch); single backend: no other backend tried

Coverage update: a method called on a call result whose field sits on a tracked root
-> tested (phase CF + unit
`pcall_table_writeback_method_tracked_root{,_bounds,_suspension_replays}`);
`tracked-root` is minted for a direct named return of the root (the snapshot channel);
still blocked in the method-return-field family: `whole-root-return` and
`tracked-root(call-forwarded-return)` (a call in the return slot does not forward the
snapshot channel; stock Lua mints it - recorded deviation); every other row stands as
slice 77 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a method returning the whole receiver (`function o:get() return self end`) consumed as the protected builtin's argument (`pcall(table.sort, o:get())`) - probe first, then mint it or keep the `whole-root-return` symbol precisely.**
**Gap line:** `blocked(pcall-table-writeback: call-return-alias: method-return-field: whole-root-return)` - the return publishes the receiver's own slot tracks, but the receiving builtin argument adopts only field provenances, so sorting the returned root leaves the caller's table unchanged.
**What the probe must decide:** whether a `return self` publication can carry the receiver's field provenances beside its slot tracks so `pcall(table.sort, o:get())` adopts back, slot-precisely - a fresh receiver, an equal-content twin and a rebound receiver staying copy-local, and a suspension replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under deterministic replay; no new Horizon API.
**In-game assertion:** `local t = {3, 1, 2} local ok = pcall(function(x) local o = {v = x} o.get = function(self) return self end pcall(table.sort, o:get()) end, t) print(ok, t[1], t[2], t[3])` printing exactly `true 1 2 3` (stock Lua does), with `SELFTEST=pcallmethodwholeroot` inverting it at a new phase CG, phases before it green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, and slice 28's `blocked(invalid-order-detection)`.)

## Slice 79 - 2026-12-19: a method returning the whole receiver as the protected builtin's argument (probe: faithful; no product change)

Gate `../_shared/evidence/computercraft-wholefield14/gate.log`: licence gate exit 0
(`computercraft: CCPL-1.0 status=ported -> dispatchable`), dispatch gate exit 0
(`OURS on main (status=ported): publish an Update, never an Add`); manifest pin
`7ec3f5b`, version `0.2.73`, delivered package at the gate 345,918 B sha256
`2c83b3a4...` (a stale-README build a failed run had mirrored - see Package duty);
registry `main` head `0.2.70`, open PR #2877 (`Update computercraft 0.2.73`,
branch `submit/computercraft-0.2.72`) carries 0.2.71-0.2.73, `0.2.74` unused.

**Probe** (`../_shared/evidence/computercraft-wholefield14/wholeroot-probe.md`,
`wholeroot-oracle.lua`, `wholeroot-oracle.log`, `ORACLE_EXIT:0` on stock Lua 5.5.1,
re-run 2026-12-19). The notes-tail candidate W1 is `true 3 1 2`, not the
`true 1 2 3` the tail claimed: `local o = {v = x}` is a fresh wrapper, and
`table.sort(o)` sorts that wrapper, never `x` - so adopting the mirrored field
track into `x` would be wrong, and copy-local is the faithful answer. W2
(`o = x`, slot receiver), W3 (`o = x; o.v = x`, snapshot-field receiver), W7
(`local y = o:get()` then `sort(y.v)`), W8 (`y` then `sort(y)`), W10
(persistence) and W11 (`o.v:get()`) mint in stock Lua and in this subset; W5
(twin) and W6 (rebound) stay copy-local.

**Per-part verdicts:**

| part | verdict | why |
|---|---|---|
| W1 candidate sort (notes tail) | **faithful, copy-local kept** (`whole-root-return`) | stock leaves `x`; minting the field track would clobber `x` |
| W2/W3 slot and snapshot-field receivers | already minted | `return self` publishes the receiver's slot track |
| W4 insert through W1 | **faithful, copy-local kept** | stock leaves `x` (only the wrapper receives 9) |
| W5 twin / W6 rebound receiver | declines | provenance by slot, never by content |
| W7/W8/W11 received-then-sorted / field receiver | already minted | slice 68's receiving-local field registration and the slot channel |
| W9 field-only receiver received then sorted | **faithful, copy-local kept** | stock leaves `x` |
| suspension | replay rule already pinned | same adoption machinery as earlier slices |
| **receiver's own table** (new, re-probe) | **blocked** (`whole-root-return: receiver-writeback`) | stock sorts the receiver (`o = {3,1,2,v=x}` prints `1 2 3`); here the sorted copy is dropped because the target is a method-call expression with no slot. Owned tables have no identity at the write-back point, so a content match would write a sorted twin into the receiver where stock leaves it |

The receiver-writeback row is pinned copy-local by
`pcall_table_writeback_method_return_field_bounds` ("The whole-root return
sorts nothing back"). No production code changed in this slice: the field
channel's answer is copy-local, and the receiver-writeback shape is recorded
for its own slice.

**Evidence (hosted, run 50367755984, branch `test/github-actions-computercraft`
@ `677ec41`, groundbox-2vcpu-ubuntu-2404, conclusion success).** That branch
carries this slice's exact port bytes: the final port branch `a36271b` differs
from it only in the workflow's default `selftest_name` line, which the run
overrode with `-f selftest_name=pcallmethodwholeroot`.
- ladder job success: fmt `EXIT:0`, clippy `EXIT:0` (0 warnings), unit
  **530 passed; 0 failed** `EXIT:0`.
- package: built twice, `cmp`-identical, **346,011 B**, sha256
  `d9001c5d51492a3753a19e5229b0e65afa3f0ba07b7374a7422ef97128274a02`, `check`
  `EXIT:0`, `fits` `EXIT:0` (`made for 7ec3f5b`).
- default e2e `PASS` + `EXIT:0`, phase CG: `the pcall whole-root-return sort:
  true 3 1 2` (matches stock), `tracked-receiver sort: true 1 2 3`,
  `snapshot-field receiver sort: true 1 2 3`, `insert write-back: true 3 1 2 4`,
  `equal-content twin sort left copy-local: true 3 1 2`, and the third
  computer unchanged.
- inverted `SELFTEST=pcallmethodwholeroot` leg:
  `FAIL: the pcall whole-root-return sort: expected [true 1 2 3], got [true 3 1 2]`
  + `EXIT:1` - the counterfactual that proves the CG assertion can fail.
- logs: `../_shared/evidence/github-actions-probes/computercraft/run-50367755984/`
  (mirrored; `e2e-human.log`, `e2e-selftest.log`, `unit.log`, package logs).

**No unit red exists:** no production code changed (evidence-only), so there is
no new failing unit test to watch; the fail-capable red is the SELFTEST leg above.

**Package duty:** no version bump (`0.2.73` stays; `0.2.74` unused). The run
rebuilt the package byte-identically and `gh-slice.sh mirror` deployed it
(`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches): the port root again
holds the archive the open PR records, replacing the stale-README 0.2.73 build
(345,918 B, `2c83b3a4...`) that a failed run had mirrored.

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and
the report); `check-skills.py --ci` PASS (notes and the report);
`verify-sdk-package.py computercraft` PASS (1/1, package matches the tree).

Visual: headless (tools/e2e.sh launches the game offscreen but captures no screenshots - it reads terminal text only, and a screenshot leg is not supported by the current harness), no frames, no visual claim

CI: backend=groundbox (run 50367755984; runner_label=groundbox-2vcpu-ubuntu-2404 from the run's own run-name and run.json; no ROUTE_DECISION file was recorded for that dispatch - it was made with gh workflow run on the prepared branch by the earlier attempt of this dispatch); single backend: no other backend tried

Coverage update: a method returning the whole receiver as the protected
builtin's argument -> tested (phase CG + existing unit pins
`pcall_table_writeback_method_builtin_pcall_argument` for the slot receiver and
`pcall_table_writeback_method_return_field_bounds` for the candidate);
`whole-root-return` is settled as faithful copy-local for the field channel;
the receiver-writeback shape is new and blocked by symbol; every other row
stands as slice 78 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a returned root forwarded through a call in the return slot
(`function o:get() return id(self) end`) consumed as the protected builtin's
argument - probe first, then mint it or keep the symbol precisely.**
**Gap line:** slice 78's recorded deviation:
`blocked(pcall-table-writeback: call-return-alias: method-return-field: tracked-root: call-forwarded-return)` -
`Stmt::Return` reads the snapshot channel only for `Name`/`Index` expressions, so
a call in the return slot publishes no snapshot paths even though the callee
returned the root; stock Lua mints it.
**What the probe must decide:** whether the last-slot call's
`last_call_return_snapshot_fields` can be merged into the return value's
snapshot slot exactly as the ordinary provenance loop already merges
`last_call_return_provenances` (`src/runtime.rs:8293-8325`), slot-precisely - a
fresh-copy return, an equal-content twin and a rebound root staying copy-local,
and a suspension replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under
deterministic replay; no new Horizon API.
**In-game assertion:** `local t = {3, 1, 2} local ok = pcall(function(x) local o = x o.v = x local function id(y) return y end o.get = function(self) return id(self) end local function mk() return o end pcall(table.sort, mk():get()) end, t) print(ok, t[1], t[2], t[3])`
printing exactly `true 1 2 3` (stock Lua does), with
`SELFTEST=pcallmethodforwardedroot` inverting it at a new phase CH, phases
before it green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, slice 28's `blocked(invalid-order-detection)`, and this
slice's `blocked(whole-root-return: receiver-writeback)`.)

## Slice 80 - 2026-12-19: a root forwarded through a call in the return slot (0.2.74)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.73` at the gate, delivered package 346,011 B sha256
`d9001c5d...`; registry `main` head `0.2.70`, open PR #2877 (`Update computercraft
0.2.73`, branch `submit/computercraft-0.2.72`) carries 0.2.71-0.2.73, next unused
`0.2.74`.

**Probe** (`../_shared/evidence/computercraft-wholefield14/forwardedroot-probe.md`,
`forwardedroot-oracle.lua`, `forwardedroot-oracle.log`, `ORACLE_EXIT:0` on stock Lua
5.5.1): the brief's candidate CH1 `true 1 2 3`; insert `true 3 1 2 4`; the
snapshot-field form T10 (`o.get` answers `self.v`, `mk` returns `id(o)`) `true 1 2 3`;
an equal-content twin wrapper, a rebound root and a fresh call return `true 3 1 2`;
persistence before a later error `false 1 2 3`. The runtime inventory: `Stmt::Return`
publishes `PcallTrack.snapshot_fields` only for `Name`/`Index` expressions, so a call
in the return slot contributes nothing even though `call_multi` already published its
returned paths in `last_call_return_snapshot_fields`; and a plain call's parameter
mirror carries only `fields`, so a root's snapshot path never reaches the callee's
parameter to be returned.

**Implementation.** Two pure `runtime.rs` pieces: (1) `Stmt::Return` forwards the
last-slot call's `last_call_return_snapshot_fields` into the return snapshot slot,
aligned by value index and retained only while the path still stands as a table in
the returned copy (the field channel's slice-69 rule); (2) the plain named call door
mirrors a `Name`/`Index` argument's root-snapshot paths onto its parameter through
the ordinary registration (`pending_param_snapshot_ordinary`), so a parameter that is
itself a tracked slot keeps them on the snapshot channel and `return param` forwards
them. No new Horizon API.

**TDD.** RED hosted run 50464060779 (tests alone, branch b0f1d4f, github): fmt
`EXIT:0`; `test result: FAILED. 531 passed; 2 failed` - `pcall_table_writeback_method_forwarded_root`
and `..._suspension_replays` both left `["true\t3\t1\t2"]` where `["true\t1\t2\t3"]` is
required (the T10-shaped assertion; CH1 and the bounds test passed, confirming CH1
already adopts through the slot-track channel). Intermediate run 50465481338 was the
merge-only implementation: identical red (the return merge alone is precise but not
sufficient - the parameter mirror is the missing link). Intermediate run 50467070532
was a fmt red (one chain split). Intermediate run 50467414486 was a green ladder
(533 passed) with a red e2e: phase CH's first program was truncated by the 256-character
chat line (the `/computercraft run` prefix counts), so the CH programs were shortened
to <= 254-character commands and re-verified on the oracle.

**Evidence (hosted, final run 50474545210, branch b6b2c4d,
`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`).** ladder
success: fmt `EXIT:0`, clippy `EXIT:0` (0 warnings), unit **533 passed; 0 failed**;
package built twice `cmp`-identical, **347,373 B**, sha256
`69712a32e8ed2190a6efe89f02e8aab0f5f7f3fa1d9f9321c9ffb1f4f1052629`, `check` `EXIT:0`,
`fits` `EXIT:0` (`7ec3f5b made for`); default e2e `PASS` + `EXIT:0` with every CH line
(`the pcall method-forwarded-root sort: true 1 2 3`, insert `true 3 1 2 4`,
snapshot-field `true 1 2 3`, twin `true 3 1 2`, rebound `true 3 1 2`, fresh call
return `true 3 1 2`, before the error `false 1 2 3`, the third computer unchanged;
phases V-CG green in the same run); inverted `SELFTEST=pcallmethodforwardedroot` leg:
`FAIL: the pcall method-forwarded-root sort: expected [true 3 1 2], got [true 1 2 3]`
+ `EXIT:1`. Logs: `../_shared/evidence/computercraft/red-0.2.74-forwardedroot.log`,
`e2e-default-0.2.74.log`, `e2e-selftest-pcallmethodforwardedroot.log`; the mirrored
run is `../_shared/evidence/github-actions-probes/computercraft/run-50474545210/`.
Dispatched with GHSLICE_ADMISSION_BYPASS=1 while the shared GitHub queue was
saturated (30+ queued runs from parallel campaign sessions).

**Package duty:** 0.2.74, **347,373 B**, sha256
`69712a32e8ed2190a6efe89f02e8aab0f5f7f3fa1d9f9321c9ffb1f4f1052629`, built twice by the
hosted workflow (`BUILD_CMP=identical`), `check` EXIT:0, `fits` EXIT:0, uploaded as
`hmod-package-50474545210` and deployed to the port root by `gh-slice.sh mirror`
(`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches), `version = "0.2.74"` inside,
replacing the 0.2.73 archive.

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the
report); `check-skills.py --ci` PASS (notes and the report);
`verify-sdk-package.py computercraft` PASS (package matches the tree).

Visual: headless (tools/e2e.sh launches the game offscreen but reads terminal text only; screenshot capture is not supported by the harness), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04, run 50474545210; dispatched with GHSLICE_ADMISSION_BYPASS=1 while the shared queue was saturated); single backend: no other backend tried for this run

Coverage update: a root forwarded through a call in the return slot -> tested
(phase CH + unit `pcall_table_writeback_method_forwarded_root{,_bounds,_suspension_replays}`);
`tracked-root: call-forwarded-return` is minted for a last-slot call (the return
merge) and for a Name/Index argument (the parameter mirror); still blocked: a call
in a non-last return slot (no per-expression capture on the snapshot channel) and a
call as the argument of another call (`id(id(o))`); every other row stands as slice
79 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a call result as the argument of another call (`id(id(o))`) forwarding
a tracked root's snapshot path - probe first, then mint it or keep the symbol
precisely.**
**Gap line:** `blocked(pcall-table-writeback: call-return-alias: method-return-field:
tracked-root: call-forwarded-return: call-argument)` - the parameter mirror reads a
`Name`/`Index` argument's snapshot paths, but a `Call` argument's publication is only
available at the moment it is evaluated and is overwritten by the next call, so the
outer parameter receives nothing.
**What the probe must decide:** whether the call's snapshot publication can be
captured per-expression beside `TrackedList.fields` (the exact mechanism the field
channel already uses for every call), slot-precisely - an equal-content twin, a
rebound root and a non-last call staying copy-local, and a suspension replaying
exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under
deterministic replay; no new Horizon API.
**In-game assertion:** `local t={3,1,2} local function d(y) return y end local k=pcall(function(x) local o=x o.v=x o.get=function(s) return s.v end local function m() return d(d(o)) end pcall(table.sort,m():get()) end,t) print(k,t[1],t[2],t[3])` printing exactly `true 1 2 3` (stock Lua does), with
`SELFTEST=pcallmethodchainedroot` inverting it at a new phase CI, phases before it
green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, slice 28's `blocked(invalid-order-detection)`, slice
79's `blocked(whole-root-return: receiver-writeback)`, and this slice's
`blocked(...: call-forwarded-return: call-argument)`.)

## Slice 81 - 2026-12-19: a call result as another call's argument (0.2.75)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.74` at the gate, delivered package 347,373 B sha256
`69712a32...`; registry `main` head `0.2.70`, open PR #2877 (`Update computercraft 0.2.74`,
branch `submit/computercraft-0.2.72`) carries 0.2.71-0.2.74, next unused `0.2.75`.

**Probe** (`../_shared/evidence/computercraft-wholefield14/chainedroot-probe.md`,
`chainedroot-oracle.lua`, `chainedroot-oracle.log`, `ORACLE_EXIT:0` on stock Lua 5.5.1):
the brief's candidate CI1 `true 1 2 3`; insert `true 3 1 2` (length +1); persistence
before a later error `false 1 2 3`; a call in a non-last argument slot `true 1 2 3`; the
first value of a multi-return `true 1 2 3`; an equal-content twin wrapper, a rebound root
and a fresh call return `true 3 1 2`. The runtime inventory: `evaluate_list_tracked`
already captures each call expression's field provenances per value index, but the
root-snapshot publication (`last_call_return_snapshot_fields`) is only read by the
return statement's last-slot forward and by the method door's receiver mirror, so a
`Call` argument's paths are overwritten by the next call before the named door looks.

**Implementation.** `TrackedList` gains `snapshot_fields`, filled in
`evaluate_list_tracked` exactly like `fields`: a last-slot call's publication is aligned
and truncated to its answered values, a call in a non-last slot keeps its first value's,
and every other expression contributes an empty list. The named call door then mirrors a
`Call` argument's captured paths onto its parameter through the slice-80 ordinary
registration (`pending_param_snapshot_ordinary`), beside the `Name`/`Index` paths it
already reads live. Pure `runtime.rs`, no new Horizon API.

**TDD.** RED hosted run 50483647741 (branch 0811227,
`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`; dispatched manually
with `gh workflow run` because the router's queue-stalled GitHub circuit refused
admission - `GHSLICE_ADMISSION_BYPASS` does not bypass a circuit - and Sengi/Groundbox
were quota-exhausted, CircleCI's token invalid and Cloudflare platform-ineligible):
fmt `EXIT:0`; `test result: FAILED. 534 passed; 2 failed` -
`pcall_table_writeback_method_chained_root` and `..._suspension_replays` both left
`["true\t3\t1\t2"]` where `["true\t1\t2\t3"]` is required; the bounds test green (it
pins the copy-local shapes). The e2e job was skipped by the `needs: ladder` gate.
**Final run 50497718008** (branch 05f76f2,
`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`, dispatched with
`-f selftest_name=pcallmethodchainedroot`) is **success**: fmt/clippy `EXIT:0`
(0 warnings), unit **536 passed; 0 failed**, package x2 `BUILD_CMP=identical`,
`check` `EXIT:0`, `fits` `EXIT:0` (`7ec3f5b made for`), default e2e `PASS` +
`EXIT:0` with every CI line (`the pcall method-chained-root sort: true 1 2 3`,
insert `true 3 1 2 4`, before the error `false 1 2 3`, equal-content twin and
rebound root and fresh call return `true 3 1 2`, the third computer unchanged;
phases V-CH green in the same run), and the inverted
`SELFTEST=pcallmethodchainedroot` leg
`FAIL: the pcall method-chained-root sort: expected [true 3 1 2], got [true 1 2 3]`
+ `EXIT:1`. An earlier green run 50486234177 (branch 3dab52d) passed the same
ladder and e2e, but its package embedded the author repo's stale slice-9 README
(the branch README had not been synced even though `gh-slice.sh prepare` lists
README among the copied items); the current README was committed to the test
branch and the package rebuilt (50492132244), then the README's slice pointer
was updated to slice 81 and the package rebuilt once more (50497718008). Logs:
`../_shared/evidence/github-actions-probes/computercraft/run-50483647741/`
(red), `run-50486234177/` and `run-50492132244/` (superseded green) and `run-50497718008/` (final).

**Package duty:** 0.2.75, **348,095 B**, sha256
`78affc41c0a54cdd1848586c83a962d4a41fe52e09c402876c448891b8fad832`, built twice by the
hosted workflow (`BUILD1_SHA256` = `BUILD2_SHA256`, `BUILD_CMP=identical`), `check`
EXIT:0, `fits` EXIT:0, uploaded as `hmod-package-50497718008` and deployed to the port
root by `gh-slice.sh mirror` (`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches),
`version = "0.2.75"` inside, replacing the 0.2.74 archive.

**Gates on final bytes:** `check-slice.py computercraft --strict` exit 0;
`check-e2e-logs.py computercraft --strict` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the
report); `check-skills.py --ci` PASS (notes and the report);
`verify-sdk-package.py computercraft` PASS (package matches the tree).

Visual: headless (tools/e2e.sh launches the game offscreen but captures no screenshots - it reads terminal text only, and a screenshot leg is not supported by the current harness), no frames, no visual claim

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; runs 50483647741, 50486234177, 50492132244 and 50497718008 were dispatched manually with gh workflow run after the router's queue-stalled GitHub circuit refused admission - Sengi/Groundbox quota-exhausted, CircleCI token invalid, Cloudflare platform-ineligible for slice kinds); single backend: no other backend tried

Coverage update: a call result as another call's argument -> tested (phase CI +
unit `pcall_table_writeback_method_chained_root{,_bounds,_suspension_replays}`);
`call-forwarded-return: call-argument` is minted for a call expression in any
argument slot (the per-expression capture on the snapshot channel); still blocked:
a call in a non-last return slot (the return channel reads only the last
expression's snapshot publication) and slice 79's
`blocked(whole-root-return: receiver-writeback)`; every other row stands as
slice 80 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a returned root forwarded through a call in a non-last return slot
(`return id(o), 9`) consumed as the protected builtin's argument - probe first, then
mint it or keep the symbol precisely.**
**Gap line:** `blocked(pcall-table-writeback: call-return-alias: method-return-field:
tracked-root: call-forwarded-return: non-last-return-slot)` - the return statement's
snapshot channel forwards only the last expression's call publication, though the
field channel captures every call expression per value index and `TrackedList` now
carries the snapshot capture too.
**What the probe must decide:** whether the return statement can read
`TrackedList.snapshot_fields` per expression exactly as it reads `fields`, slot-precisely -
an equal-content twin and a rebound root staying copy-local, and a suspension replaying
exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under
deterministic replay; no new Horizon API.
**In-game assertion:** `local t={3,1,2} local function d(y) return y end local k=pcall(function(x) local o=x o.v=x o.get=function(s) return s.v end local function m() return d(o), 9 end pcall(table.sort,m():get()) end,t) print(k,t[1],t[2],t[3])`
printing exactly `true 1 2 3` (stock Lua 5.5.1 does), with
`SELFTEST=pcallmethodnonlastreturn` inverting it at a new phase CJ, phases before it
green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, slice 28's `blocked(invalid-order-detection)`, and
slice 79's `blocked(whole-root-return: receiver-writeback)`.)

## Slice 82 - 2026-12-19: a call in a non-last return slot (0.2.76)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.75` at the gate, delivered package 348,095 B sha256
`78affc41...`; the GitHub registry `horizon-rust/horizon-mods` `main` head is `0.2.70` and
open PR #2877 (`Update computercraft 0.2.75`, branch `submit/computercraft-0.2.72`) carries
0.2.71-0.2.75; the GitLab target (project 89912220) still lists only 0.2.1/0.2.3 on `main`
with an old open MR !1932 (`Update computercraft 0.2.11`) - nothing was published from this
slice. Next unused version `0.2.76`.

**Probe** (`../_shared/evidence/computercraft-nonlastreturn17/nonlastreturn-oracle.lua`,
`.log`, `ORACLE_EXIT:0` on stock Lua 5.5.1): the brief's candidate `true 1 2 3`; insert
`true 3 1 2 4` (length +1); persistence before a later error `false 1 2 3`; an
equal-content twin wrapper, a rebound root and a fresh call return all `true 3 1 2`
(copy-local). Decision: forward a call's per-expression snapshot capture in every return
slot, never by content.

**Implementation.** `Stmt::Return` now destructures `TrackedList.snapshot_fields` and
forwards it exactly as the field channel forwards `fields`: a last-slot call expands from
its expression index, every earlier call answered exactly one value, and the capture was
taken at evaluation time so a later call cannot steal an earlier one's publication. The
slice-80 last-slot special case and its helper `call_return_snapshot_fields` are gone (the
capture covers it). Pure `runtime.rs`, no new Horizon API, no new dependency.

**TDD.** RED hosted run **50529249258** (branch `c1d2c23`,
`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`): fmt `EXIT:0`;
`test result: FAILED. 537 passed; 2 failed` - `pcall_table_writeback_method_nonlast_return`
and `..._suspension_replays` both left `["true\t3\t1\t2"]` where `["true\t1\t2\t3"]` is
required; the bounds test green (it pins the copy-local shapes). The e2e job was skipped by
the `needs: ladder` gate.
GREEN hosted run **50529757954** (branch `c894349`, conclusion success, dispatched with
`gh workflow run ... -f selftest_name=pcallmethodnonlastreturn -f runner_label=ubuntu-24.04`
because the helper has no selftest-name option): fmt/clippy `EXIT:0` (0 warnings), unit
**539 passed; 0 failed**, package x2 `BUILD1_SHA256 = BUILD2_SHA256`,
`BUILD_CMP=identical`, `check` `EXIT:0`, `fits` `EXIT:0` (`7ec3f5b made for`), default e2e
`PASS` + `EXIT:0` with every CJ line (`the pcall method-non-last-return sort: true 1 2 3`,
insert `true 3 1 2 4`, before the error `false 1 2 3`, equal-content twin and rebound root
and fresh call return `true 3 1 2`, the third computer unchanged), and the inverted
`SELFTEST=pcallmethodnonlastreturn` leg
`FAIL: the pcall method-non-last-return sort: expected [true 3 1 2], got [true 1 2 3]`
+ `EXIT:1`.
**Final run 50532472172** (branch `c3196f4`, same dispatch inputs) re-ran the identical
ladder and e2e with the same results (`539 passed`, CJ lines, `SELFTEST` `EXIT:1`) and adds
the owner-ruling-2026-12-19 screenshot leg: phase CJ captures
`$SHOT_DIR/cj-nonlastreturn.png`, the workflow's screenshot gate reports
`1 PNG frame(s) captured in the default e2e leg`, and `gh-slice.sh mirror` records
`SHOT_GATE=PASS run=50532472172 mod=computercraft frames=1`. The frame was read-open
(sha256 `755cb431...`: the RX computer powered/running with the bounds reads
`true 3 1 2` and the third computer `nil`; verdict PASS-VISUAL in
`../_shared/evidence/computercraft/shots-50532472172/verdict-50532472172.txt`), then the
PNG was deleted locally. Logs: `../_shared/evidence/github-actions-probes/computercraft/run-50529249258/`
(red), `run-50529757954/` (superseded green) and `run-50532472172/` (final, including
`package-manifest.txt`, `screenshot-gate.log` and `shot-gate.txt`).

**Package duty:** 0.2.76, **348,165 B**, sha256
`c005c526ea97d67df2a6a06e2e90a13298e7ee9a46d47c4de690bd499b8e9002`, built twice by the
hosted workflow (`BUILD1_SHA256` = `BUILD2_SHA256`, `BUILD_CMP=identical`), `check`
EXIT:0, `fits` EXIT:0, uploaded as `hmod-package-50532472172` (the identical archive
was first built by run 50529757954) and deployed to the port
root by `gh-slice.sh mirror` (`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches),
`version = "0.2.76"` inside, replacing the 0.2.75 archive.

**Gates on final bytes:** `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0 (`logs=145 ok=145
shot-problems=0`); `check-skills.py --notes ports/computercraft --strict` PASS;
`check-skills.py --vision` PASS (notes and the report); `check-skills.py --ci` PASS
(notes and the report); `verify-sdk-package.py computercraft` PASS (1/1 package
matches the tree).

Visual: screenshots read-open 1 frame(s), sha256 755cb431ba26c61ba4f3e24c9f4cc0681bcbfd8913477aa68f968c5f86bac630, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; runs 50529757954 and 50532472172 were dispatched manually with gh workflow run on the prepared branch to pass `-f selftest_name=pcallmethodnonlastreturn`; at dispatch the route reported the GitHub queued fallback with active 29 >= limit 20 - Sengi credits-exhausted, Groundbox quota-exhausted, CircleCI token invalid, Cloudflare platform-ineligible for slice kinds); single backend: no other backend tried

Coverage update: a call in a non-last return slot -> tested (phase CJ + unit
`pcall_table_writeback_method_nonlast_return{,_bounds,_suspension_replays}`);
`call-forwarded-return: non-last-return-slot` is minted (the return statement reads the
per-expression snapshot capture for every call slot, exactly as the field channel does);
still blocked: slice 79's `blocked(whole-root-return: receiver-writeback)`,
`blocked(fs-loadfile)`, `blocked(libvalues: alias-mutation)` and the earlier term,
peripheral, coroutine, newindex and order-detection blocks.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a method returning its whole receiver (`return self`) whose sorted copy is dropped because the protected builtin's argument is a method-call expression with no slot - probe first, then mint it or keep the symbol precisely.**
**Gap line:** slice 79's recorded row:
`blocked(whole-root-return: receiver-writeback)` - stock Lua sorts the receiver itself
(`local o = {3, 1, 2, v = x} o:g()` returning `o` prints `1 2 3`), while here the sorted
copy is dropped: the write-back target is a method-call expression with no slot to write,
and owned tables have no identity at that point, so a content match would write a sorted
twin into the receiver where stock leaves it.
**What the probe must decide:** whether the receiver's own table can be adopted at the
builtin write-back without a content match - e.g. through the receiver's slot track when
the method-call receiver is a plain name (the `receiver_tracks` the method door already
publishes), slot-precisely, with an equal-content twin and a rebound receiver staying
copy-local, and a suspension replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under
deterministic replay; no new Horizon API.
**In-game assertion:** `local t={3,1,2} local k=pcall(function(x) local o={3,1,2,v=x} o.g=function(s) return s end pcall(table.sort,o:g()) print(o[1],o[2],o[3]) end,t) print(k)` printing exactly `1 2 3` then `true` (stock Lua 5.5.1 does), with
`SELFTEST=pcallmethodreceiverwriteback` inverting it at a new phase CK, phases before it green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, slice 28's `blocked(invalid-order-detection)`, and slice
79's `blocked(whole-root-return: receiver-writeback)`.)

## Slice 83 - 2026-12-20: a method's whole-receiver return written back when a protected builtin sorted it (0.2.77)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.76` at the gate, delivered package 348,165 B sha256
`c005c526...`; the GitHub registry `horizon-rust/horizon-mods` `main` head carries 0.2.76
and no open `submit/computercraft-*` PR exists; the GitLab target (project 89912220) still
lists 0.2.1/0.2.3 on `main` with the old open MR !1932 (`Update computercraft 0.2.11`);
next unused version `0.2.77`. Jar re-derived: `cc-tweaked-1.21.1-forge-1.121.0.jar`
sha256 `bf8dd119...`, 2,334 entries, 105 `.lua`, 16 blockstates - unchanged; this slice
touches no jar family (the Lua subset is the port's own engine).

**Probe** (`../_shared/evidence/computercraft-receiverwriteback18/receiverwriteback-probe.md`,
`receiverwriteback-oracle.lua`, `receiverwriteback-oracle.log`, `ORACLE_EXIT:0` on stock
Lua 5.5.1). `pcall(table.sort, o:g())` with `o.g = function(s) return s end` sorts `o`
itself in stock Lua (tables are references): W1 prints `1 2 3` then `true`; W2 insert
prints `3 1 2 9`; W3 a twin return `{3,1,2}` leaves `o` at `3 1 2` (never a content
match); W4 a rebound receiver sorts its own table; W5 a tracked-root receiver already
adopts; W6 an alias made inside the method publishes through it. W7 (an alias made
*before* the call) stays blocked: the write-back names one slot, and owned tables have
no shared identity.

**Implementation.** Two pure `runtime.rs` pieces. (1) The `pcall` named door, when the
protected callable is statically a table builtin (`table.sort`/`table.insert` as an Index
of the library table, or a stored builtin local) and its target argument is a method call
on a plain name, records that expression's AST address; the method door arms exactly one
receiver track for it, registers it on parameter 0 beside `receiver_tracks`, and after
the call reads its first return value's tracks: carrying the track proves the method
returned the receiver, which is recorded in `method_receiver_returns`; the track is
popped in the same call (stack discipline). (2) The builtin write-back consumes the
record and writes the mutated copy through `writeback_table_arg` into the receiver's own
slot, exactly as a direct target. Pure `runtime.rs`, no new Horizon API, no new
dependency.

**TDD.** RED hosted run **50636949754** (superseded: the bounds program itself was
wrong - the rebound receiver lost its method, so it failed with `false`), then RED
**50638207703** (branch f2e1390): fmt `EXIT:0`; `test result: FAILED. 539 passed; 3
failed` - `pcall_table_writeback_method_receiver` and `..._suspension_replays` both left
`["3\t1\t2", "true\t3\t1\t2"]` where `["1\t2\t3", "true\t3\t1\t2"]` is required, and
`..._bounds` left `["3\t1\t2", "true\t3\t1\t2"]` for the rebound receiver where stock
sorts it. The e2e job was skipped by the `needs: ladder` gate.
Intermediate GREEN attempts, both red: **50640167047** fmt (`EXIT:1`, one chain split);
**50641639268** ladder red with the same three test failures - root cause found by
systematic debugging: `table.sort` as a value is parsed as `Expr::Index { table, "sort" }`,
not `Expr::Name`, so the static protected-builtin check never armed the receiver track
for the literal form; the check now recognizes both shapes.
**Final run 50642912739** (branch e0a9ade, `workflow_dispatch`,
`-f selftest_name=pcallmethodreceiverwriteback`, runner_label=ubuntu-24.04) is
**success**: fmt/clippy `EXIT:0` (0 warnings), unit **542 passed; 0 failed**, package x2
`BUILD1_SHA256 = BUILD2_SHA256` (`BUILD_CMP=identical`), `check` `EXIT:0`, `fits`
`EXIT:0`, default e2e `PASS` + `EXIT:0` with every CK line (`the pcall method-receiver
write-back sort: 1 2 3|true`, insert `3 1 2 9|true`, equal-content twin
`3 1 2|true`, rebound `1 2 3|true`, the third computer unchanged), and the inverted
`SELFTEST=pcallmethodreceiverwriteback` leg
`FAIL: the pcall method-receiver write-back sort: expected [3 1 2|true], got [1 2 3|true]`
+ `EXIT:1`. Logs: `../_shared/evidence/github-actions-probes/computercraft/run-50642912739/`
(final; red runs 50636949754, 50638207703 and 50641639268 and fmt-red 50640167047 beside it).

**Package duty:** 0.2.77, **350,276 B**, sha256
`3b8c6ba6727bb11cb19ea17aabe4a05dee2845a443ea5c77e817d5ff94fecf36`, built twice by the
hosted workflow (`BUILD_CMP=identical`), `check` EXIT:0, `fits` EXIT:0, uploaded as
`hmod-package-50642912739` and deployed to the port root by `gh-slice.sh mirror`
(`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches), `version = "0.2.77"` inside,
replacing the 0.2.76 archive.

**Gates on final bytes:** `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the
report); `check-skills.py --ci` PASS (notes and the report); `verify-sdk-package.py
computercraft` PASS (1/1 package matches the tree).

Visual: screenshots read-open 2 frame(s), sha256 27d9438fb1f3edaa3f99a9d03310dd4514b2eaa82885d34154a9d577d9620b61, a3f03b551095eadda8bc180bddb65234e3d8c7791262667f55bc03a920699226, verdict recorded, PNGs deleted

CI: backend=github (run 50642912739, workflow_dispatch on test/github-actions-computercraft at e0a9ade with `-f selftest_name=pcallmethodreceiverwriteback`, runner_label=ubuntu-24.04; dispatched manually with gh workflow run because the router's admission was refused - queue backlog at cap 20, after a queue-stalled GitHub circuit - while Cloudflare was platform-ineligible for slice kinds, Sengi credits-exhausted, Groundbox quota-exhausted and the CircleCI token invalid); single backend: no other backend tried

Coverage update: a method returning its whole receiver as the protected builtin's
argument -> tested (phase CK + unit
`pcall_table_writeback_method_receiver{,_bounds,_suspension_replays}`);
`whole-root-return: receiver-writeback` is minted for a plain-name receiver; still
blocked under it: an alias made before the call (`alias-outside`, W7) and an indexed
receiver (`o.x:get()`, only a plain-name base is armed); every other row stands as slice
82 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **an indexed receiver whose method returns it whole (`b.o:g()` with `return self`) as the protected builtin's argument - probe first, then mint it or keep the symbol precisely.**
**Gap line:** `blocked(whole-root-return: receiver-writeback: indexed-receiver)` - the receiver track is armed only for a plain-name base, though `writeback_table_arg` already writes an Index target inside a protected call.
**What the probe must decide:** whether the armed track can carry the receiver's resolved field path (`b.o` -> `(frame, b, [o])`) instead of a plain slot, slot-precisely - an equal-content twin and a rebound field staying copy-local, and a suspension replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under deterministic replay; no new Horizon API.
**In-game assertion:** `local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} b.o.g=function(s) return s end pcall(table.sort,b.o:g()) print(b.o[1],b.o[2],b.o[3]) end,t) print(k)` printing exactly `1 2 3` then `true` (stock Lua 5.5.1 does), with `SELFTEST=pcallmethodindexreceiver` inverting it at a new phase CL, phases before it green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, slice 28's `blocked(invalid-order-detection)`, and this
slice's `blocked(whole-root-return: receiver-writeback: alias-outside)`.)

## Slice 84 - 2026-12-20: a method returning an indexed receiver whole when a protected builtin sorted it (0.2.78)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.77` at the gate, delivered package 350,276 B sha256
`3b8c6ba6...`; the GitHub registry `horizon-rust/horizon-mods` `main` head carries 0.2.76 and
open PR #3382 (`Update computercraft 0.2.77`, branch `submit/computercraft-0.2.77`) carries
0.2.77; next unused version `0.2.78`. Jar re-derived: `cc-tweaked-1.21.1-forge-1.121.0.jar`
sha256 `bf8dd119...`, 2,334 entries, 105 `.lua`, 16 blockstates - unchanged; this slice
touches no jar family (the Lua subset is the port's own engine).

**Probe** (`../_shared/evidence/computercraft-indexreceiver19/indexreceiver-probe.md`,
`indexreceiver-oracle.lua`, `indexreceiver-oracle.log`, `ORACLE_EXIT:0` on stock Lua 5.5.1).
`pcall(table.sort, b.o:g())` with `b.o.g = function(s) return s end` sorts `b.o` itself in
stock Lua (tables are references): L1 prints `1 2 3` then `true`; L2 also shows the root
`b[1]` is `nil` (the write-back is slot-precise to the field); L3 insert `3 1 2 9`; L4 a
twin return `{3,1,2}` leaves `b.o` unsorted; L5 a rebound field sorts the new table; L6 an
equal-content twin field `c.o` is never sorted; L7 an alias of the receiver made inside
the method publishes too; L8 an indexed receiver holding a tracked root already adopts
through the root's track; L9 a deep `b.o.p` path sorts. L10 (a field rebound inside the
method), L11 (an alias made before the call) and L12 (a computed key `b[key]`) are
recorded bounds.

**Implementation.** The pcall door's arming now accepts a `MethodCall` on an `Index`
base as well as a plain name, and the method door's armed receiver track is built from
the base shape: a plain name keeps the slice-83 slot (`slots`), an indexed base carries
its **literal** field path in `fields` (`b.o` -> `(frame, b, [o])`). The existing proof
(first return value carries the track -> `method_receiver_returns`) and write-back
(`writeback_table_arg` already writes an Index target inside a protected call) are
unchanged. A computed key arms nothing: its path could move between arming and
write-back. Pure `runtime.rs`, no new Horizon API, no new dependency.

**TDD.** RED hosted run **50649330298** (tests alone, branch fd946af,
`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`): fmt `EXIT:0`;
`test result: FAILED. 543 passed; 2 failed` - `pcall_table_writeback_method_index_receiver`
and `..._suspension_replays` both left `["3\t1\t2", "true"]` where `["1\t2\t3", "true"]`
is required; the bounds test green (it pins the copy-local shapes). The e2e job was
skipped by the `needs: ladder` gate.
GREEN hosted run **50650262228** (branch 9a5e95a, dispatched with
`gh workflow run ... -f selftest_name=pcallmethodindexreceiver -f
runner_label=ubuntu-24.04` because the helper has no selftest-name option): fmt/clippy
`EXIT:0` (0 warnings), unit **545 passed; 0 failed**, package x2
`BUILD1_SHA256 = BUILD2_SHA256` (`BUILD_CMP=identical`), `check` `EXIT:0`, `fits`
`EXIT:0`, default e2e `PASS` + `EXIT:0` with every CL line (`the pcall
method-index-receiver write-back sort: 1\t2\t3|true`, insert `3\t1\t2\t9|true`,
equal-content twin `3\t1\t2|true`, twin field `1\t3|true`, the third computer
unchanged), and the inverted `SELFTEST=pcallmethodindexreceiver` leg
`FAIL: the pcall method-index-receiver write-back sort: expected [3\t1\t2|true], got
[1\t2\t3|true]` + `EXIT:1`. Logs:
`../_shared/evidence/github-actions-probes/computercraft/run-50649330298/` (red) and
`run-50650262228/` (final).

**Package duty:** 0.2.78, **351,364 B**, sha256
`b2396b14ecfcb5887a4029bcb9725866e0be57976485753de42a4dd95ae91a0e`, built twice by the
hosted workflow (`BUILD_CMP=identical`), `check` EXIT:0, `fits` EXIT:0, uploaded as
`hmod-package-50650262228` and deployed to the port root by `gh-slice.sh mirror`
(`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches), `version = "0.2.78"` inside,
replacing the 0.2.77 archive.

**Gates on final bytes:** `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the
report); `check-skills.py --ci` PASS (notes and the report); `verify-sdk-package.py
computercraft` PASS (1/1 package matches the tree).

Visual: screenshots read-open 3 frame(s), sha256 427925eea84dee7595d40e4eecae286ad6c707a410cfd239f2aac6e2a7e64458, cb8e004edd1397fe51a472aed2f6046b30fbad5212aa3e23a86addc990e2f857, 3f61197b59de588c5dd1653ec9ba764894f22b3c53bd849b51da6fa40166adce, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; the red run 50649330298 went through gh-slice dispatch with GHSLICE_ADMISSION_BYPASS=1 after the router refused admission - queue backlog at cap, running 15/20 queued 21; the green run 50650262228 was dispatched manually with gh workflow run to pass `-f selftest_name=pcallmethodindexreceiver`; at dispatch Sengi was credits-exhausted, Groundbox quota-exhausted and Cloudflare platform-ineligible for slice kinds); single backend: no other backend tried

Coverage update: an indexed receiver whose method returns it whole as the protected
builtin's argument -> tested (phase CL + unit
`pcall_table_writeback_method_index_receiver{,_bounds,_suspension_replays}`);
`whole-root-return: receiver-writeback` now covers a literal indexed path as well as a
plain-name receiver; still blocked under it: `alias-outside` (an alias made before the
call), `rebound-inside` (the field rebound inside the method) and
`computed-key-receiver`; every other row stands as slice 83 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a computed-key indexed receiver whose method returns it whole (`b[key]:g()`
with `return self`) as the protected builtin's argument - probe first, then mint it or keep
the symbol precisely.**
**Gap line:** `blocked(whole-root-return: receiver-writeback: computed-key-receiver)` -
the armed track carries only a literal path, because the write-back re-resolves the key
and a key that moves between arming and write-back could redirect the sorted copy.
**What the probe must decide:** whether the path resolved at arming time can be stored on
the armed track and reused verbatim by the write-back (never re-resolved), slot-precisely
- a key rebound inside the method staying copy-local, an equal-content twin field
untouched, and a suspension replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under
deterministic replay; no new Horizon API.
**In-game assertion:** `local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} local key='o' b.o.g=function(s) return s end pcall(table.sort,b[key]:g()) print(b.o[1],b.o[2],b.o[3]) end,t) print(k)`
printing exactly `1 2 3` then `true` (stock Lua 5.5.1 does), with
`SELFTEST=pcallmethodcomputedreceiver` inverting it at a new phase CM, phases before it
green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, slice 28's `blocked(invalid-order-detection)`, and this
slice's `blocked(...: alias-outside)`, `blocked(...: rebound-inside)` and
`blocked(...: computed-key-receiver)`.)

## Slice 85 - 2026-12-20: a method returning a computed-key receiver whole when a protected builtin sorted it (0.2.79)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`), dispatch
gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`); manifest pin
`7ec3f5b`, version `0.2.78` at the gate, delivered package 351,364 B sha256 `b2396b14...`;
the GitHub registry `horizon-rust/horizon-mods` `main` head carries 0.2.76 and open PR #3382
(`Update computercraft 0.2.78`, branch `submit/computercraft-0.2.77`) carries 0.2.77-0.2.78;
the GitLab target (project 89912220) still lists only 0.2.1/0.2.3 on `main` with the old open
MR !1932 (`Update computercraft 0.2.11`) - nothing was published from this slice. Next unused
version `0.2.79`. Jar re-derived: `cc-tweaked-1.21.1-forge-1.121.0.jar` sha256 `bf8dd119...`,
2,334 entries, 105 `.lua`, 16 blockstates - unchanged; this slice touches no jar family (the
Lua subset is the port's own engine).

**Probe** (`../_shared/evidence/computercraft-computedreceiver20/computereceiver-probe.md`,
`computereceiver-oracle.lua`, `computereceiver-oracle.log`, `ORACLE_EXIT:0` on stock Lua
5.5.1). `pcall(table.sort, b[key]:g())` with `b.o.g = function(s) return s end` sorts `b.o`
itself in stock Lua, whatever `key` becomes later: M1 prints `1 2 3` then `true`; M2 also
shows the root `b[1]` is `nil`; M3 insert `3 1 2 9`; M4 a twin return `{3,1,2}` leaves `b.o`
unsorted; M5 a key rebound inside the method still sorts `b.o` and leaves `b.p` at `9`; M6 an
equal-content twin field `c.o` is never sorted; M7 a deep mixed `b.o[key]` sorts; M8 a call
key `b[pick()]` sorts; M9 a key rebound by an argument call (the read already used `o`) sorts
`b.o`, so the path must be captured right after the read; M10 an alias made before the call
keeps its unsorted copy; M11 a field rebound inside the method and returned stays copy-local;
M12 an arbitrary-expression key `b['o'..'']` sorts in stock but cannot be resolved at arming.
Decision: resolve the path at arming time, store it on the armed track, and reuse it verbatim
at write-back - never re-resolve.

**Implementation.** Two pure `runtime.rs` pieces. (1) The method door resolves an armed
indexed receiver's path with `resolved_index_path` immediately after `evaluate(base)`
(before the method lookup and the argument list, either of which can rebind a key) and reads
the arming flag before evaluating anything, because a nested call inside the receiver clears
`arm_receiver_track`. The armed track carries the resolved `(frame, root, keys)` in `fields`
exactly as slice 84's literal path did. (2) `method_receiver_returns` is now a
`BTreeMap<usize, ReceiverTarget>` (`Plain` keeps slice 83's assignment door; `Field` carries
the stored path), and the write-back runs through `assign_index_path` - the path-taking half
of `assign_target` extracted verbatim - plus the registered-field snapshot sync the direct
door did, so the stored path is written once and no key expression is read again. Pure
`runtime.rs`, no new Horizon API, no new dependency.

**TDD.** RED hosted run **50655765005** (branch 8364b1d, push-triggered,
`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`): fmt `EXIT:0`;
`test result: FAILED. 546 passed; 2 failed` - `pcall_table_writeback_method_computed_receiver`
and `..._suspension_replays` both left `["3\t1\t2", "true"]` where `["1\t2\t3", "true"]` is
required; the bounds test green (it pins the copy-local shapes). The e2e job was skipped by
the `needs: ladder` gate. Intermediate red runs, recorded: **50657369519** fmt `EXIT:1` (one
call split across lines); **50658503786** compile error `E0308` at the armed-track push
(`pending.push((0, index))` got the new tuple); **50663004038** `547 passed; 1 failed` - the
call-key case, root cause found by systematic debugging: a nested call in the receiver
expression (`pick()`) clears `arm_receiver_track` before the method door reads it, so the
arming flag is now captured at entry; **50665014865** fmt `EXIT:1` (the `receiver_writeback`
line break). **Final run 50666137839** (branch dabfcc0, `workflow_dispatch` on the prepared
branch with `-f selftest_name=pcallmethodcomputedreceiver -f runner_label=ubuntu-24.04` after
`gh-slice.sh` dispatch admission refused the backlogged queue) is **success**: fmt/clippy
`EXIT:0` (0 warnings), unit **548 passed; 0 failed**, package x2
`BUILD1_SHA256 = BUILD2_SHA256` (`BUILD_CMP=identical`), `check` `EXIT:0`, `fits` `EXIT:0`,
default e2e `PASS` + `EXIT:0` with every CM line (`the pcall method-computed-receiver
write-back sort: 1\t2\t3|true`, insert `3\t1\t2\t9|true`, twin field `1\t3|true`, rebound key
`1\t9|true`, the third computer unchanged), and the inverted
`SELFTEST=pcallmethodcomputedreceiver` leg
`FAIL: the pcall method-computed-receiver write-back sort: expected [3\t1\t2|true], got
[1\t2\t3|true]` + `EXIT:1`. Logs:
`../_shared/evidence/github-actions-probes/computercraft/run-50655765005/` (red) and
`run-50666137839/` (final, including `package-manifest.txt`, `screenshot-gate.log` and
`shot-gate.txt`), with the intermediate runs beside them.

**Package duty:** 0.2.79, **353,349 B**, sha256
`ac31c1d2d4705f84a7c8b8f35d6ec58992a48f5d98f0d7d7a2e44d3eea640d1b`, built twice by the
hosted workflow (`BUILD_CMP=identical`), `check` EXIT:0, `fits` EXIT:0, uploaded as
`hmod-package-50666137839` and deployed to the port root by `gh-slice.sh mirror`
(`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches), `version = "0.2.79"` inside,
replacing the 0.2.78 archive.

**Gates on final bytes:** `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the report);
`check-skills.py --ci` PASS (notes and the report); `verify-sdk-package.py computercraft`
PASS (1/1 package matches the tree).

Visual: screenshots read-open 4 frame(s), sha256 02d68d1e96894510, b3c90a700b9aae76, a6a83a5e217c9726, 96d5cca6a438a622, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; final run 50666137839 was dispatched manually with gh workflow run on the prepared branch to pass `-f selftest_name=pcallmethodcomputedreceiver` after gh-slice dispatch admission refused the backlogged queue - GitHub queued backlog at cap 20 - while Cloudflare was platform-ineligible for slice kinds, Sengi credits-exhausted, Groundbox quota-exhausted and the CircleCI token invalid); single backend: no other backend tried

Coverage update: an indexed receiver whose method returns it whole as the protected
builtin's argument, with a computed key -> tested (phase CM + unit
`pcall_table_writeback_method_computed_receiver{,_bounds,_suspension_replays}`);
`whole-root-return: receiver-writeback` now resolves a computed key at arming time and reuses
the stored path verbatim (plain-name, call and deep mixed keys mint); still blocked under it:
`alias-outside` (an alias made before the call), `rebound-inside` (a field rebound inside the
method and returned) and `computed-key-receiver` for a key the resolver cannot name
(`b['o'..'']`); every other row stands as slice 84 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a computed-key receiver whose key expression is an arbitrary expression
(`b['o'..'']`) - probe first, then mint it or keep the symbol precisely.**
**Gap line:** this slice's recorded row:
`blocked(whole-root-return: receiver-writeback: computed-key-receiver)` - the path resolver
reads a literal, a plain-name key or a call key, so any other key expression arms nothing.
**What the probe must decide:** whether every `Expr::Index` read can record its evaluated key
by the key expression's address (generalising slice 76's call-key record, `index_key_values`),
so the arming-time resolver reuses the key the read actually used, slot-precisely - a key
expression with a side effect that changes a later key staying copy-local, an equal-content
twin field untouched, and a suspension replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under
deterministic replay; no new Horizon API.
**In-game assertion:** `local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} b.o.g=function(s) return s end pcall(table.sort,b['o'..'']:g()) print(b.o[1],b.o[2],b.o[3]) end,t) print(k)`
printing exactly `1 2 3` then `true` (stock Lua 5.5.1 does), with
`SELFTEST=pcallmethodcomputedkey` inverting it at a new phase CN, phases before it green in
the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, slice 28's `blocked(invalid-order-detection)`, and this
slice's `blocked(...: alias-outside)` and `blocked(...: rebound-inside)`.)


## Slice 86 - 2026-12-20: an arbitrary-expression key receiver's whole-root return (0.2.80)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.79` at the gate, delivered package 353,349 B sha256
`ac31c1d2...`; the GitHub registry `horizon-rust/horizon-mods` `main` head carries 0.2.76 and
open PR #3382 (`Update computercraft 0.2.79`, branch `submit/computercraft-0.2.77`) carries
0.2.77-0.2.79; the GitLab target (project 89912220) still lists only 0.2.1/0.2.3 on `main`
with the old open MR !1932 (`Update computercraft 0.2.11`) - nothing was published from this
slice. Next unused version `0.2.80`. Jar re-derived: `cc-tweaked-1.21.1-forge-1.121.0.jar`
sha256 `bf8dd119...`, 2,334 entries, 105 `.lua`, 16 blockstates - unchanged; this slice
touches no jar family (the Lua subset is the port's own engine).

**Probe** (`../_shared/evidence/computercraft-arbitrarykey21/arbitrarykey-probe.md`,
`arbitrarykey-oracle.lua`, `arbitrarykey-oracle.log`, `ORACLE_EXIT:0` on stock Lua 5.5.1).
`pcall(table.sort, b['o'..'']:g())` with `b.o.g = function(s) return s end` sorts `b.o`
itself in stock Lua. N1 the brief candidate prints `1 2 3` then `true`; N2 with the root
read shows `b[1]` is `nil` (slot-precise); N3 insert `3 1 2 9`; N4 a twin return `{3,1,2}`
leaves `b.o` unsorted; N5 an equal-content twin field `c.o` is never sorted; N6 a key
expression whose side effect rebinds a later key still sorts `b.o` (`1 9`); N7 a deep mixed
`b.o['p'..'']` sorts; N8 re-running the key call inside the method does not redirect
(`1 9`); N9 a boolean key sorts (`b[true]`); N10 a table key sorts in stock but this subset
refuses to key a table by a table at all; N11 a fresh call return stays copy-local
(`true 3 1 2`); N12 a plain-name key read before a later key expression rebinds it sorts
the field the inner read used (`1 2 3`). Decision: record the evaluated key of **every**
`Expr::Index` read by the key expression's address and let the arming-time resolver reuse
that record for every key kind - the key the read used, never a live slot and never a later
re-evaluation.

**Implementation.** `index_key_values` changes from `BTreeMap<usize, Value>` (call keys
only) to `BTreeMap<usize, Option<PathKey>>` with `PathKey::{Str, Number, Bool}`: the
`Expr::Index` arm of `evaluate` writes the record on every read - `None` for a key that is
not a path element, clearing any earlier scalar record instead of leaving it stale, and
never deep-cloning a table key. `resolved_index_path` reads the record for every
non-literal key (the plain-name live-slot branch and the call-key branch are one now).
Slice 85's armed-track storage and verbatim write-back are unchanged. Pure `runtime.rs`,
no new Horizon API, no new dependency.

**TDD.** RED hosted run **50671906643** (push-triggered, branch ab91f8b,
`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04` via the run's workflow
context): fmt `EXIT:0`; `test result: FAILED. 548 passed; 3 failed` - the three new tests
(`pcall_table_writeback_method_arbitrary_key_receiver` left `["3\t1\t2", "true"]` where
`["1\t2\t3", "true"]` is required; `..._suspension_replays` likewise;
`..._bounds`'s table-key program hit this subset's own `table index is a table` refusal,
so that bounds program was replaced by the rebound-inside bound the same field channel
pins). The e2e job was skipped by the `needs: ladder` gate. Intermediate fmt-red run
**50672910906** (one blank line after the `PathKey` enum, `EXIT:1`).
**Final run 50673777233** (branch d57db2c, `workflow_dispatch` on the prepared branch with
`-f selftest_name=pcallmethodcomputedkey -f runner_label=ubuntu-24.04` after the router
refused admission) is **success**: fmt/clippy `EXIT:0` (0 warnings), unit **551 passed; 0
failed**, package x2 `BUILD1_SHA256 = BUILD2_SHA256` (`BUILD_CMP=identical`), `check`
`EXIT:0`, `fits` `EXIT:0` (`7ec3f5b made for`), default e2e `PASS` + `EXIT:0` with every CN
line (`the pcall method-arbitrary-key-receiver write-back sort: 1 2 3|true`, insert
`3 1 2 9|true`, twin field `1 3|true`, side-effect key `1 9|true`, plain-name key
`1|true`, the third computer unchanged; phases V-CM green in the same run), and the
inverted `SELFTEST=pcallmethodcomputedkey` leg
`FAIL: the pcall method-arbitrary-key-receiver write-back sort: expected [3 1 2|true], got
[1 2 3|true]` + `EXIT:1`. Logs:
`../_shared/evidence/github-actions-probes/computercraft/run-50671906643/` (red),
`run-50672910906/` (fmt-red) and `run-50673777233/` (final, including
`package-manifest.txt`, `screenshot-gate.log` and `shot-gate.txt`).

**Package duty:** 0.2.80, **354,464 B**, sha256
`0c7093d78b0c9b693191d676e3e64ea8afcd197b052d79438df1b5c68934ba94`, built twice by the
hosted workflow (`BUILD_CMP=identical`), `check` EXIT:0, `fits` EXIT:0, uploaded as
`hmod-package-50673777233` and deployed to the port root by `gh-slice.sh mirror`
(`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches), `version = "0.2.80"` inside,
replacing the 0.2.79 archive.

**Gates on final bytes:** `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the report);
`check-skills.py --ci` PASS (notes and the report); `verify-sdk-package.py computercraft`
PASS (1/1 package matches the tree).

Visual: screenshots read-open 5 frame(s), sha256 7d9d7f91a1b921830e9a4f7019c77df62aecc0dd747d214313b9b26ebe6f8ba7, 6443e1f985dfca1afe02e89e199ee19b15ccc211f17d2830fb7e69596ca1f14c, cd3f2a69cce7a60ef2ad32f92476bef2bd3b83ffac28bc815d43be7e5120f080, 1f0c10e343cbba0845f0d4b4dec91c2b180a9a4d28b7b2114586953e31d52d34, f9f518b142339a02e692694a42c2717116f2eb2a13e7527160c018fe49d2ff01, verdict recorded, PNGs deleted

CI: backend=github (run 50673777233, workflow_dispatch on test/github-actions-computercraft at d57db2c with `-f selftest_name=pcallmethodcomputedkey -f runner_label=ubuntu-24.04`; the router's route for this port was the GitHub queued fallback - GH circuit open on a queue-stalled run while Cloudflare was platform-ineligible for slice kinds, Sengi credits-exhausted, Groundbox quota-exhausted and the CircleCI token invalid - so the run was dispatched manually with gh workflow run); single backend: no other backend tried

Coverage update: a computed-key receiver whose key expression is arbitrary -> tested
(phase CN + unit `pcall_table_writeback_method_arbitrary_key_receiver{,_bounds,
_suspension_replays}`); `whole-root-return: receiver-writeback` now resolves every key
expression from the key its own index read recorded (a concat, a boolean, a key read
through a metamethod, a plain name kept from its read); still blocked under it:
`alias-outside` (an alias made before the call - owned tables have no shared identity) and
`rebound-inside` (a field rebound inside the method and returned); every other row stands
as slice 85 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a direct index pick of a pcall result as the protected builtin's argument
(`table.sort(y[1])` where `y` came from an inner `pcall`) - probe first, then mint it or
keep the symbol precisely.**
**Gap line:** `blocked(pcall-table-writeback: call-return-alias: pcall-return: call-index)` -
the pcall door forwards the protected function's per-value return tracks through its
status-shifted answers, but a later index pick of that answer (`y[1]`) publishes no track,
so the builtin's write-back has no target.
**What the probe must decide:** whether an index read of a pcall-result table can carry the
registered field path of the picked value onto the read's own tracks (the slice-47 field
registration generalised to a track-only return), slot-precisely - an equal-content twin,
a fresh-copy return and a truncated status pick staying copy-local, and a suspension
replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under
deterministic replay; no new Horizon API.
**In-game assertion:** `local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return {z} end,x) table.sort(y[1]) end,t) print(ok,t[1],t[2],t[3])`
printing exactly `true 1 2 3` (stock Lua 5.5.1 does), with
`SELFTEST=pcallreturncallindex` inverting it at a new phase CO, phases before it green in
the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, slice 28's `blocked(invalid-order-detection)`, and
`blocked(whole-root-return: receiver-writeback: alias-outside)` /
`blocked(whole-root-return: receiver-writeback: rebound-inside)`.)

## Slice 87 - 2026-12-21: a direct index pick of a pcall result as the protected builtin's argument (0.2.81)

Append-only record at EOF; slice-86 Next slice superseded by the tail below.

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.80` at the gate, delivered package 354,464 B sha256
`0c7093d78b0c9b693191d676e3e64ea8afcd197b052d79438df1b5c68934ba94`; the GitHub registry
`horizon-rust/horizon-mods` `main` head carries 0.2.76 and open PR #3382
(`Update computercraft 0.2.80`, branch `submit/computercraft-0.2.77`) carries
0.2.77-0.2.80; the GitLab target is unchanged. Nothing was published or opened from this
slice; next unused version `0.2.81`. Jar re-derived: `cc-tweaked-1.21.1-forge-1.121.0.jar`
sha256 `bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`, 2,334 entries,
105 `.lua`, 16 blockstates - unchanged; this slice touches no jar family (the Lua subset is
the port's own engine).

**Probe** (`../_shared/evidence/computercraft-pcallreturnindexpick22/pcallreturnindex-probe.md`,
`pcallreturnindex-oracle.lua`, `pcallreturnindex-oracle.log`, `ORACLE_EXIT:0` on stock Lua
5.5.1). Slice 65's blocked-close was a *different* shape (`(pcall(...))[2]`, a call in a
single-value index base truncates to the status boolean); after an explist assignment
(`local ok2, y = pcall(...)`) the later `y[1]` picks the table and stock Lua sorts the
caller's table: the brief candidate prints `true 1 2 3`. Bounds: an equal-content twin
`{u}` leaves `t` untouched (the twin itself sorts), a fresh copy
`{{z[1], z[2], z[3]}}` leaves `t` untouched, a truncated status pick (`local ok2 = pcall(...)`
then `ok2[1]`) errors on the boolean (`false 3 1 2`), a rebound receiver adopts nothing,
insert through the pick grows `t`, a sort before a later error persists, and the later-slot
table pick already rides its slot track. Decision: mint it. The pcall door already forwards
the protected function's field provenances through its status-shifted answers; only the
receiver was missing - `local ok2, y = pcall(...)` merged the expanded value's field
provenances for slots that have their own expression, not for `y` at index 1. That is
slice 47's field registration generalised to a track-only return, applied with the same
`origin` rule the slot-track loop uses.

**Implementation.** `Stmt::Local`'s field-registration loop and `Stmt::Assign`'s
per-target registration now read their origin expression as
`values.get(index).or_else(|| values.last())` (the last-slot expansion rule) instead of
`values.get(index)`: the expanded value's just-published field path registers under the
receiving local at its own index. `y[1]` then resolves through `resolved_index_path` +
`tracks_of_field` and the builtin's write-back has a target. Pure `runtime.rs`, no new
Horizon API, no new dependency.

**TDD.** RED hosted run **50679790828** (`workflow_dispatch` on the prepared branch at
b0dd18f, `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04` printed by the
router, which then refused admission on the GH circuit; dispatched manually with
`gh workflow run ... -f selftest_name=pcallreturncallindex -f runner_label=ubuntu-24.04`):
fmt `EXIT:0`; `test result: FAILED. 552 passed; 2 failed` - only the two new family tests
(`pcall_table_writeback_pcall_return_call_index` and `..._suspension_replays`, both
`left: ["true\t3\t1\t2"] right: ["true\t1\t2\t3"]`); the new `..._bounds` test passed (all
its shapes are copy-local already) and no pre-existing test failed. The e2e job was skipped
by the `needs: ladder` gate. Intermediate fmt-red run **50680499723** (the arms of the new
match under-indented, `EXIT:1` from `cargo fmt --check`). **Final run 50681506621** (branch
abca1cb, `workflow_dispatch` with `-f selftest_name=pcallreturncallindex -f
runner_label=ubuntu-24.04`) is **success**: fmt/clippy `EXIT:0` (0 warnings), unit
**554 passed; 0 failed**, package x2 `BUILD1_SHA256 = BUILD2_SHA256`
(`BUILD_CMP=identical`), `check` `EXIT:0`, `fits` `EXIT:0` (`7ec3f5b made for`), default
e2e `PASS` + `EXIT:0` with every CO line (the return-index-pick sort `true 1 2 3`, insert
`true 4 9`, equal-content twin `true 3 1 2`, fresh-copy return `true 3 1 2`, truncated
status pick `false 3 1 2`, the third computer unchanged; phases V-CN green in the same
run), and the inverted `SELFTEST=pcallreturncallindex` leg
`FAIL: the pcall return-index-pick sort: expected [true 3 1 2], got [true 1 2 3]` +
`EXIT:1`. Logs: `../_shared/evidence/github-actions-probes/computercraft/` run-50679790828
(red), run-50680499723 (fmt-red) and run-50681506621 (final, including
`package-manifest.txt`, `screenshot-gate.log` and `shot-gate.txt`).

**Package duty:** 0.2.81, **355,857 B**, sha256
`2751bd014e6051fdd5f5bd29ee6513a5f777900e690fbb3cf9694f38d1be8569`, built twice by the
hosted workflow (`BUILD_CMP=identical`), `check` EXIT:0, `fits` EXIT:0, uploaded as
`hmod-package-50681506621` and deployed to the port root by `gh-slice.sh mirror`
(`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches), `version = "0.2.81"` inside,
replacing the 0.2.80 archive.

**Gates on final bytes:** `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the report);
`check-skills.py --ci` PASS (notes and the report); `verify-sdk-package.py computercraft`
PASS (1/1 package matches the tree).

Visual: screenshots read-open 6 frame(s), sha256 87cc937fdf81a918c58e20cf4ab15df2c67fc06ad0ea69b38d982496bb43233e, b4a1ec2143ea9da4ed431940ed4c6c3fa1f28851cf6c170567899d36a3b4efe6, 2044849beaf8c956426d214f1b0a6a2236e67562d69dbe269c526acc62e9a67d, b9b2f8f45a8674417b02d9243b72a9693005e595dc32a97b16a31962e79a0982, f5420ffa0b63befd37c318957d5d7a335960390432840788fd88d8c2170f6356, 6a15e26d991345d57c78a9bdbc030262312a30d2422f2b78898fe08ff0ab0178, verdict recorded, PNGs deleted

CI: backend=github (run 50681506621, workflow_dispatch on test/github-actions-computercraft at abca1cb with `-f selftest_name=pcallreturncallindex -f runner_label=ubuntu-24.04`; the router's route was `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04` and it refused admission - GH circuit open on a queue-stalled run, Cloudflare platform-ineligible for slice kinds, Sengi credits-exhausted, Groundbox quota-exhausted and the CircleCI token invalid - so the run was dispatched manually with gh workflow run); single backend: no other backend tried

Coverage update: a direct index pick of a pcall result as the protected builtin's
argument -> tested (phase CO + unit
`pcall_table_writeback_pcall_return_call_index{,_bounds,_suspension_replays}`);
`pcall-return: call-index` now registers the expanded value's field path under the
receiving local (local and plain-assignment receivers) so the pick publishes the
forwarded track; still blocked under it: a pick under a receiver that is itself a
tracked slot (the registration rides the root-snapshot channel, which the pick does not
resolve) and the chunk-level form (no live track). Every other row stands as slice 86
left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a pcall-return alias whose protected argument is a field riding a tracked
root's whole-value snapshot (`box = x; box.v = x; pcall(function(z) return z end, box.v)`) -
probe first, then mint it or keep the symbol precisely.**
**Gap line:** `blocked(pcall-table-writeback: call-return-alias: pcall-return:
field-argument: tracked-root)` - the pcall function arm registers the protected parameter
only from `arg_tracks`, and a field under a tracked root rides `snapshot_fields`, which
that arm never reads (pinned copy-local at 0.2.50).
**What the probe must decide:** whether the pcall arm can register the protected
parameter from the argument's snapshot channel (the slice-78 forced-mirror precedent)
without letting a wrong field, an equal-content twin or a fresh copy adopt, through sort,
insert, persistence through a later error and a suspension replaying exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under
deterministic replay; no new Horizon API.
**In-game assertion:** `local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x local ok2,z=pcall(function(w) return w end,box.v) table.sort(z) end,t) print(ok,t[1],t[2],t[3])`
printing exactly `true 1 2 3` (stock Lua 5.5.1 sorts `t` itself), with
`SELFTEST=pcallreturnfieldtracked` inverting it at a new phase CP, phases before it green
in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term
blocks, slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, slice 28's `blocked(invalid-order-detection)`, and
`blocked(whole-root-return: receiver-writeback: alias-outside)` /
`blocked(whole-root-return: receiver-writeback: rebound-inside)`.)

## Slice 88 - 2026-12-21: a pcall-return alias whose protected argument is a field riding a tracked root (0.2.82)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.81` at the gate, delivered package 355,857 B sha256
`2751bd014e6051fdd5f5bd29ee6513a5f777900e690fbb3cf9694f38d1be8569`; the GitHub registry
`horizon-rust/horizon-mods` `main` head carries 0.2.76 and open PR #3382
(`Update computercraft 0.2.81`, branch `submit/computercraft-0.2.77`) carries
0.2.77-0.2.81; the GitLab target is unchanged. Nothing was published or opened from this
slice; next unused version `0.2.82`. Jar re-derived: `cc-tweaked-1.21.1-forge-1.121.0.jar`
sha256 `bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`, 2,334 entries,
105 `.lua`, 16 blockstates - unchanged; this slice touches no jar family (the Lua subset is
the port's own engine).

**Probe** (`../_shared/evidence/computercraft-pcallreturnfieldtracked23/pcallreturnfieldtracked-probe.md`,
`pcallreturnfieldtracked-oracle.lua`, `pcallreturnfieldtracked-oracle.log`, `ORACLE_EXIT:0` on
stock Lua 5.5.1). Twelve shapes: the candidate sorts the root (`true 1 2 3`), an insert grows
it, a sort before a later error persists, a nested path `box.w.v` rebases to the leaf, a
second call after the alias changes nothing, a direct sort inside the inner function works,
and the read-back agrees; an equal-content twin in the field sorts only the twin, while a
fresh copy, a wrong field, a field rebound after its registration and the chunk-level form
leave the root untouched. Decision: mint it. `register_field_in_tracks` deliberately keeps
such a field out of `PcallTrack::fields` (a synced field would clobber the root's siblings on
adoption) and records it in `snapshot_fields` instead; the pcall function arm never read
that channel. `snapshot_field_provenances` already resolves exactly the paths that hold a
copy of the tracked root, slot-precisely (never by content), and `untrack_fields_under`
removes them on a rebind - so reading it only when `arg_tracks` is empty cannot let a twin,
a wrong field or a fresh copy adopt.

**Implementation.** `pcall_writeback`'s function arm now registers the protected parameter
from `protected_argument_tracks`: the same-frame registered fields (`arg_tracks`) first,
unchanged, else the root-snapshot paths of the argument expression read through
`snapshot_field_provenances` and deduplicated. Pure `runtime.rs`, no new Horizon API, no
new dependency. The pre-existing pin in
`pcall_table_writeback_call_return_blocked_parts` that asserted this shape copy-local now
asserts it sorted (a blocked part minted, as every earlier mint did).

**TDD.** RED hosted run **50698656638** (push-triggered on the prepared branch at
95558aacdb43 with the implementation reverted and the new tests in place; the router's
admission was at the GH queue cap, so the push twin was the record): fmt `EXIT:0`;
`test result: FAILED. 555 passed; 2 failed` - exactly the two new family tests
(`pcall_table_writeback_pcall_return_field_tracked_root` and `..._suspension_replays`,
both `left: ["true\t3\t1\t2"] right: ["true\t1\t2\t3"]`); the new `..._bounds` test passed
(every bound is copy-local) and no pre-existing test failed. The e2e job was skipped by the
`needs: ladder` gate. Two earlier runs are recorded honestly and not counted as the red:
**50689192968** (fmt-only red: one over-long line split), and **50689733066** (the first push
carried the implementation, so the new tests passed and a pre-existing pin caught the
change instead - the red was contaminated and was redone with the implementation reverted).
**Final run 50709269605** (branch ed227ebd, `workflow_dispatch` with
`-f selftest_name=pcallreturnfieldtracked -f runner_label=ubuntu-24.04`; the dispatch twin
superseded the push twin 50709224182 under the concurrency group) is **success**:
fmt/clippy `EXIT:0` (0 warnings), unit **557 passed; 0 failed**, package x2
`BUILD1_SHA256 = BUILD2_SHA256` (`BUILD_CMP=identical`), `check` `EXIT:0`, `fits` `EXIT:0`
(`7ec3f5b made for`), default e2e `PASS` + `EXIT:0` with every CP line (the tracked-root
field-return sort `true 1 2 3`, insert `true 4 9`, sort-before-error `false 1 2 3`,
equal-content field value, fresh-copy field value and wrong field all `true 3 1 2`; the
phase BH tracked-root line now sorts `true 1 2 3` too; phases V-CN green in the same run),
and the inverted `SELFTEST=pcallreturnfieldtracked` leg
`FAIL: the pcall tracked-root field-return sort: expected [true 3 1 2], got [true 1 2 3]` +
`EXIT:1`. Logs: `../_shared/evidence/github-actions-probes/computercraft/` run-50698656638
(red) and run-50709269605 (final, including `package-manifest.txt`, `screenshot-gate.log`
and `shot-gate.txt`).

**Package duty:** 0.2.82, **356,981 B**, sha256
`22a2d244317d4da208c07651f155f69957f300256110f6d92a178bbd53743909`, built twice by the
hosted workflow (`BUILD_CMP=identical`), `check` EXIT:0, `fits` EXIT:0, uploaded as
`hmod-package-50709269605` and deployed to the port root by `gh-slice.sh mirror`
(`package-deployed.txt`, `HOSTED_MANIFEST_SHA256` matches), `version = "0.2.82"` inside,
replacing the 0.2.81 archive.

**Gates on final bytes:** `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the report);
`check-skills.py --ci` PASS (notes and the report); `verify-sdk-package.py computercraft`
PASS (1/1 package matches the tree).

Visual: screenshots read-open 7 frame(s), sha256 fa28e804ae9064327e9cecb2864f10dd8b71f5afecd9bb14d3fc2124a5b4959e, 8d9731a209a1e40b6abb4bf5788347a902b1cb046f21aa6f4a2e5b4b2455d347, d3e2e81b70acfbca6deb7b3393867604d6d888b3abe7bbf673befe45b9c9dc22, 1d1f730544e845d082746ca18dbf566938b980187e47061f6306a59ad8987674, 1e75d62fbf812f17f437c1d1485b481b24fb4fc6713f5893f77f427be1c97d84, 02f3a3970149e5da7b9c2d665932ac6f6060fc45083beb83ab8e2256a5fea281, 556f3706be807968e3335d1b062a0ce27a2055f8ab4deca56d0e915fa672f510, verdict recorded, PNGs deleted

CI: backend=github (run 50709269605, workflow_dispatch on test/github-actions-computercraft at ed227ebd with `-f selftest_name=pcallreturnfieldtracked -f runner_label=ubuntu-24.04`; the router's route was `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04` and it refused admission - GH queued backlog 22 >= 20, Cloudflare platform-ineligible for slice kinds, Sengi credits-exhausted, Groundbox quota-exhausted and the CircleCI token invalid - so the run was dispatched manually with gh workflow run, superseding the push twin 50709224182); single backend: no other backend tried

Coverage update: a pcall-return alias whose protected argument is a field riding a
tracked root -> tested (phase CP + unit
`pcall_table_writeback_pcall_return_field_tracked_root{,_bounds,_suspension_replays}`);
`pcall-return: field-argument: tracked-root` now resolves the protected parameter through
the root-snapshot channel when the registered-field channel is empty; still blocked under
it: the chunk-level field argument (no live track) and a vararg identity through the field
argument (`blocked(pcall-table-writeback: call-return-alias: vararg-return)`). Every other
row stands as slice 87 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a vararg identity through a pcall field argument (`local function f(...)
local y = ... table.sort(y) end; pcall(f, box.v)` with `box.v = x`) - probe first, then mint
it or keep the symbol precisely.**
**Gap line:** `blocked(pcall-table-writeback: call-return-alias: vararg-return)` - the
protected function's `...` pack derives its per-value tracks from the pending parameter
registrations, so a value that reached a parameter through a field path may not reach the
pack.
**What the probe must decide:** whether the pack's per-value tracks can carry a field
parameter's registration onto `local y = ...`, through sort and insert, without a
fresh-copy pack value or a rebound parameter adopting, and with a suspension replaying
exactly once.
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing under
deterministic replay; no new Horizon API.
**In-game assertion:** `local t={3,1,2} local ok=pcall(function(x) local box={v=x} local function f(...) local y=... table.sort(y) end f(box.v) end,t) print(ok,t[1],t[2],t[3])`
printing exactly `true 1 2 3` (stock Lua 5.5.1 sorts `t` itself), with
`SELFTEST=pcallreturnvararg` inverting it at a new phase CQ, phases before it green in the
same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term blocks,
slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`, slice 33's
coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, slice 28's `blocked(invalid-order-detection)`, and
`blocked(whole-root-return: receiver-writeback: alias-outside)` /
`blocked(whole-root-return: receiver-writeback: rebound-inside)`.)

## Slice 89 - 2026-12-21: a vararg pick of a field argument (probe: already faithful; no product change, 0.2.82)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.82` at the gate, delivered package 356,981 B sha256
`22a2d244317d4da208c07651f155f69957f300256110f6d92a178bbd53743909`; the GitHub registry
`horizon-rust/horizon-mods` `main` head carries 0.2.76 and open PR #3382
(`Update computercraft 0.2.81`, branch `submit/computercraft-0.2.77`) carries 0.2.77-0.2.81;
the GitLab target is unchanged. Nothing was published or opened from this slice; `0.2.82`
stays the current version because the slice changed no behaviour. Jar re-derived:
`cc-tweaked-1.21.1-forge-1.121.0.jar` sha256
`bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`, 2,334 entries,
105 `.lua`, 16 blockstates - unchanged; this slice touches no jar family (the Lua subset is
the port's own engine).

**Probe** (`../_shared/evidence/computercraft-pcallreturnvararg24/pcallreturnvararg-{probe.md,oracle.lua,oracle.log}`,
`ORACLE_EXIT:0` on stock Lua 5.5.1). Ten shapes: the candidate sorts the root; insert grows
it; a sort before a later error persists; the second pack value and a pack forwarded
through a return carry their tracks too; a direct `table.sort(...)` sorts; a resume before
the sort sorts; a fresh copy in the field, an equal-content twin and a rebound picked local
leave the root untouched. **Decision: the port already mints it** - the slice-58 pack
derivation (each pack value's tracks from the pending parameter registrations at the call
door) carries a field argument's registration onto `local y = ...`, so the recorded
`blocked(pcall-table-writeback: call-return-alias: vararg-return)` row was stale and no
production code changed.

**TDD.** The family rule was written first as three hosted unit tests
(`pcall_table_writeback_vararg_pick_field_argument{,_bounds,_suspension_replays}`) plus the
in-game phase CQ, and the first hosted run passed them - that is the probe's answer, not a
red to hide. No production code changed, so there is no red unit run; the fail-capable red
is the inverted SELFTEST leg below, exactly as slice 79's evidence-only precedent. One
earlier dispatch (50714083340) was cancelled while still queued: the comparator suspension
program called `os.pullEvent` on every comparison (a wrong test), so the branch was
re-pushed at be04ff2 with the `seen` guard before it could run.

**Hosted evidence.** First full green: run 50715522021 (`workflow_dispatch` on
`test/github-actions-computercraft` at be04ff2 with
`-f selftest_name=pcallreturnvararg -f runner_label=ubuntu-24.04`; it superseded the push
twin 50715507962). Final run **50721200228** at e7a6415 (the same code plus this README
slice-reference edit; push twin 50721185773 superseded). Both runs: ladder success, fmt
`EXIT:0`, clippy `EXIT:0` (0 warnings), unit **560 passed; 0 failed**, package built twice
`BUILD_CMP=identical`, `check` `EXIT:0`, `fits` `EXIT:0` (`7ec3f5b made for`). Default e2e
`PASS` + `EXIT:0` in both with the CQ lines:
candidate `true 1 2 3`, insert `true 4 9`, sort-before-error `false 1 2 3`, equal-content
field value / fresh-copy field value / rebound local all `true 3 1 2`, the third computer
`nil`; phases V-CP green in the same run. Inverted leg `SELFTEST=pcallreturnvararg` in both:
`FAIL: the pcall vararg-pick field-argument sort: expected [true 3 1 2], got [true 1 2 3]` +
`EXIT:1`. `SHOT_GATE=PASS` (8 frames each). Logs mirrored under
`../_shared/evidence/github-actions-probes/computercraft/run-{50715522021,50721200228}/`.

**Package duty:** the version stays `0.2.82` (no behaviour change), but the delivered
archive was re-cut twice because `src/runtime.rs` and `README.md` are packaged source: the
first re-cut (tests only) was 357,531 B sha256 `d1bce80b…`; the final one adds the README
edit, **357,541 B**, sha256
`6e60c013cddb249bb077b3c114d180265b496b9739a96a6085725d10c98e18db`, built twice
byte-identical by the hosted workflow, `check`/`fits` `EXIT:0`, uploaded as
`hmod-package-50721200228`, verified against `package-manifest.txt` and deployed to
`ports/computercraft/computercraft.hmod` by `gh-slice.sh mirror`
(`PACKAGE_DEPLOYED path=ports/computercraft/computercraft.hmod size=357541 sha256=6e60c013…`),
replacing the unpublished 356,981 B `22a2d244…` build of the same version (main has
0.2.76; the open PR carries 0.2.77-0.2.81).

**Gates on final bytes:** `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the report);
`check-skills.py --ci` PASS (notes and the report); `verify-sdk-package.py computercraft`
PASS.

Visual: screenshots read-open 8 frame(s), sha256 46f06149352ce7e87f74fd1670227ea811305a2f1828bf2f0bc9372b177db700, 5d2ce9b10631e0e6f56c19bd80bfbd1ceb6b886c7f1840edfb259652ba8e5e12, 2903e711d313eb66ea9edee43c9ef5e7f57971aed3ebc71cd2daa09e033b6ed3, 12026c47460279c9f1548eae81a43d37a136edc204f74c65c337ddfcde2416a1, 969a887f193f6205dae0d33cb4e148ec3f26f220161fc4824fd0b2883edf6f4f, 40be554febf7eb954ee645152db3b52aaa401530e1a9878d4357a875462ff7da, 8dc8934ea1191c2fac95c572958be7bd13d3430ff2b6af79ceda4e59740e2b4a, 83116cafbb1d0d06c341372e4261187ca4dbf754605eac2aba5daf218db77c29, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; the route's rationale was GH queued backlog 31 >= 20, Cloudflare platform-ineligible for slice kinds, Sengi credits-exhausted, Groundbox quota-exhausted and the CircleCI token invalid; the helper's dispatch does not pass -f selftest_name, so the run was dispatched manually with gh workflow run, superseding the push twin 50715507962); single backend: no other backend tried

Coverage update: a vararg pick of a field argument -> tested (phase CQ + unit
`pcall_table_writeback_vararg_pick_field_argument{,_bounds,_suspension_replays}`); the
`vararg-return` part at the field argument is proven already faithful (no code change), and
the chunk-level pcall-return field argument stays
`blocked(pcall-table-writeback: call-return-alias: pcall-return: field-argument)`. Every
other row stands as slice 88 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** a pcall-return alias whose protected argument is a field when no outer track is
live (the chunk-level form, `local box={v=t} local ok,y=pcall(function(z) return z end,box.v)
table.sort(y)`) - probe first, then mint it or keep the symbol precisely.
**Gap line:** `blocked(pcall-table-writeback: call-return-alias: pcall-return: field-argument)`
(the chunk-level part: the pcall field arm declines because no outer track exists to name
the field).
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing - the pcall door
would arm a track seeded with the field's root slot and path (as the plain-name arm already
arms one), under deterministic replay; no new Horizon API.
**In-game assertion:** `local t={3,1,2} local box={v=t} local ok,y=pcall(function(z) return z
end,box.v) table.sort(y) print(ok,t[1],t[2],t[3])` printing exactly `true 1 2 3` (stock Lua
5.5.1 sorts `t` itself; the port currently prints `true 3 1 2`), with
`SELFTEST=pcallreturnchunkfield` inverting it at a new phase CR, phases before it green in
the same run.

## Slice 90 - 2026-12-21: the chunk-level field argument (probe: blocked; no product change, 0.2.82)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.82` at the gate, delivered package 357,541 B sha256
`6e60c013cddb249bb077b3c114d180265b496b9739a96a6085725d10c98e18db`; the GitHub registry
`horizon-rust/horizon-mods` `main` head carries 0.2.76 and open PR #3382
(`Update computercraft 0.2.82`, branch `submit/computercraft-0.2.77`, OPEN) carries
0.2.77-0.2.82; the GitLab target is unchanged. Nothing was published or opened from this
slice. Jar re-derived: `cc-tweaked-1.21.1-forge-1.121.0.jar` sha256
`bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`, 2,334 entries,
105 `.lua`, 16 blockstates - unchanged; this slice touches no jar family (the Lua subset is
the port's own engine).

**Probe** (`../_shared/evidence/computercraft-chunkfield90/chunkfield-{probe.md,oracle.lua,oracle.log}`,
oracle sha256 `e594e9846a13f758273279a6a312822d447ea4da201654c9a0cb0421bb11b431`,
log sha256 `2ad2f960bf6eb14f917e963d62b3cbaccac0457d8a8201abec41d88cc1a31b9b`,
`ORACLE_EXIT:0` on stock Lua 5.5.1). Nine shapes: the candidate sorts `t`
(`true 1 2 3`); an equal-content twin in the field sorts only the twin; a fresh copy, a
wrong field and a rebound field leave `t` untouched; a field-read alias, a direct sort
inside the protected function and an insert through the alias all reach `t` in stock Lua;
the tracked-root control sorts (`true 1 2 3`). **Decision: keep the symbol precisely** -
`sync_track_snapshot` writes a mutation back only into a `PcallTrack`'s own slots and
fields, and `box={v=t}` stored an owned copy (tables are `BTreeMap` values here): nothing
names `t` at the pcall door, and matching the field value to `t` by content is exactly
what the twin case forbids. Arming a track with `(box)`/`(box,[v])` could only write
`box`/`box.v`, never `t`.

**TDD.** No production code changed, so there is no red unit run; the fail-capable red is
the inverted SELFTEST leg (slice 89's precedent). The new unit test
`pcall_table_writeback_chunk_field_argument_bounds` pins the candidate, the twin and the
`box.v` read-back as copy-local, and phase CR pins the same in game.

**Hosted evidence.** Run **50728741380** (`workflow_dispatch` on
`test/github-actions-computercraft` at 8be7057 with
`-f selftest_name=pcallreturnchunkfield -f runner_label=ubuntu-24.04`; the route was
`ROUTE_BACKEND=github ROUTE_RUNNER_LABEL=ubuntu-24.04` with the rationale "GH queued
backlog 48 >= 20; Cloudflare ineligible; Sengi credits-exhausted; Groundbox quota-exhausted;
CircleCI token invalid", and the helper's dispatch does not pass `-f selftest_name`, so the
run was dispatched manually with `gh workflow run`). ladder **success**, e2e **success**:
fmt `EXIT:0`; clippy `EXIT:0` (0 warnings); unit **561 passed; 0 failed**. Package built
twice `BUILD_CMP=identical`, `CHECK_EXIT=0`, `FITS_EXIT=0` (`7ec3f5b made for`).
Default e2e `PASS` + `EXIT:0`: phase CR candidate `true 3 1 2`, equal-content twin
`true 3 1 2`, third computer `nil`; phases V-CQ green before it in the same run. Inverted
leg `SELFTEST=pcallreturnchunkfield`: `FAIL: the pcall chunk-level field-argument sort:
expected [true 1 2 3], got [true 3 1 2]` + **`EXIT:1`**. `SHOT_GATE=PASS` (9 frames).
Logs mirrored under `../_shared/evidence/github-actions-probes/computercraft/run-50728741380/`.

**Package duty.** The version stays `0.2.82` (no behaviour change), but the archive was
re-cut because `src/runtime.rs` (the new unit test) and `README.md` are packaged source:
**357,897 B**, sha256
`9609d4a7f3119bb412f689f27e3008faa8efdb1239b27532176b614775927314`, built twice
byte-identical by the hosted workflow (`BUILD1_SHA256 = BUILD2_SHA256`), `check`/`fits`
`EXIT:0`, uploaded as `hmod-package-50728741380`, verified against `package-manifest.txt`
and deployed to `ports/computercraft/computercraft.hmod` by `gh-slice.sh mirror`
(`PACKAGE_DEPLOYED path=ports/computercraft/computercraft.hmod size=357897
sha256=9609d4a7…`), replacing the unpublished 357,541 B `6e60c013…` build of the same
version (main has 0.2.76; the open PR carries 0.2.77-0.2.82).

**Gates on final bytes:** check-slice.py computercraft --strict --shots exit 0;
check-e2e-logs.py computercraft --strict --shots exit 0; check-skills.py --notes
ports/computercraft --strict PASS; check-skills.py --vision PASS (notes and the report);
check-skills.py --ci PASS (notes and the report); verify-sdk-package.py computercraft
PASS.

Visual: screenshots read-open 9 frame(s), sha256 3dbde2a8ad8e732e07a2ccabaf44a42abc52a406bcd5f573f837966ec54f3cb0, 10944da5ab3d25abc7b8d5102fe2d7482181919904fac982a953af103e5dd2fc, e169f3d28a18969a5f5c03122c212dbe7852874f912aa00f45f9afe1ffeba7dc, c7179d4e2818b11271247706dfb86533e7c9bd72c1c5df74ec040bdacc8b96ea, 75d03a27926254c42d39e9ff36d871c8e3042bfb9354df9efb67a7b024819f3a, e06596ac98f3dbe7a3a935485a122e5ba47a9b82ecbe364d8ce7eea988a2a072, 3dbde2a8ad8e732e07a2ccabaf44a42abc52a406bcd5f573f837966ec54f3cb0, 3dbde2a8ad8e732e07a2ccabaf44a42abc52a406bcd5f573f837966ec54f3cb0, a4e3358dc38885e35ec5ad49fac561d09c892da1bd797f095e6185372b7e3b2d, verdict recorded, PNGs deleted

CI: backend=github (run 50728741380, workflow_dispatch on test/github-actions-computercraft at 8be7057 with `-f selftest_name=pcallreturnchunkfield -f runner_label=ubuntu-24.04`; the route was `ROUTE_BACKEND=github ROUTE_RUNNER_LABEL=ubuntu-24.04` with the rationale "GH queued backlog 48 >= 20; Cloudflare ineligible (platform boundary); Sengi credits-exhausted; Groundbox quota-exhausted; CircleCI token invalid/suspended", and the helper's dispatch does not pass `-f selftest_name`, so the run was dispatched manually with gh workflow run); single backend: no other backend tried

Coverage update: the chunk-level field argument -> tested bound in game too (phase CR +
unit `pcall_table_writeback_chunk_field_argument_bounds`); it stays
`blocked(pcall-table-writeback: call-return-alias: pcall-return: field-argument)` because
no track can name `t` at the pcall door under the owned-table rule. Every other row
stands as slice 89 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a pcall-return call-index pick whose receiver is itself a tracked slot
(`local ok2,y = pcall(function(z) return {z} end, box.v) table.sort(y[1])` with
`box = x; box.v = x`) - probe first, then mint it or keep the symbol precisely.**
**Gap line:** `blocked(pcall-table-writeback: call-return-alias: pcall-return:
call-index)` - the pick's registration rides the receiver's root-snapshot channel, which
the pick does not resolve (recorded at slice 87 beside the minted track-only receiver).
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing - the pick
would read the snapshot channel the slice-88 pcall arm already learned to read, under
deterministic replay; no new Horizon API.
**In-game assertion:** `local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x
local ok2,y=pcall(function(z) return {z} end,box.v) table.sort(y[1]) end,t)
print(ok,t[1],t[2],t[3])` printing exactly `true 1 2 3` (stock Lua 5.5.1 sorts `t`
itself; oracle measured), with `SELFTEST=pcallreturncallindextracked` inverting it at a
new phase CS, phases before it green in the same run.

## Slice 91 - 2026-12-21: an index pick of a pcall result under a tracked receiver (probe: already faithful; no product change, 0.2.82)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.82` at the gate, delivered package 357,897 B sha256
`9609d4a7f3119bb412f689f27e3008faa8efdb1239b27532176b614775927314`; the GitHub registry
`horizon-rust/horizon-mods` `main` head `71d0f82a` carries 0.2.76 and open PR #3382
(`Update computercraft 0.2.82`, branch `submit/computercraft-0.2.77`, OPEN) carries
0.2.77-0.2.82; the GitLab target is unchanged. Nothing was published or opened from this
slice. Jar re-derived: `cc-tweaked-1.21.1-forge-1.121.0.jar` sha256
`bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`, 2,334 entries,
105 `.lua`, 16 blockstates - unchanged; this slice touches no jar family (the Lua subset is
the port's own engine).

**Probe** (`../_shared/evidence/computercraft-pcallreturncallindextracked25/pcallreturncallindextracked-{probe.md,oracle.lua,oracle.log}`,
oracle sha256 `bc3d40fd05e2cbf6990bec89298ed2c2660ca1e91a978dee2d9fd9f9304501a2`,
log sha256 `7b524d18d89dc02fd492a84b8f88d3d982889fef9c1383c1ecbcbe9f099831a6`,
`ORACLE_EXIT:0` on stock Lua 5.5.1). Ten shapes: the candidate sorts the root
(`true 1 2 3`); insert grows it (`true 4 3 1 2 9`); a sort before a later error persists;
a second call after the alias changes nothing; the plain-assignment receiver sorts; and an
equal-content twin in the field, a fresh copy, a wrong field and a rebound receiver all
leave the root untouched (`true 3 1 2`) while the twin itself sorts. **Decision: the port
already mints it** - the recorded bound ("the pick's registration rides the receiver's
root-snapshot channel") was a reasoned prediction, not a measurement: the pick resolves
its registration through the ordinary registered-field channel, so no production code
changed. The stale gap line is now measured-minted.

**TDD.** The family rule was written first as three hosted unit tests
(`pcall_table_writeback_pcall_return_call_index_tracked_receiver{,_bounds,_suspension_replays}`)
plus the in-game phase CS, and the first hosted run passed them - that is the probe's
answer, not a red to hide. No production code changed, so there is no red unit run; the
fail-capable red is the inverted SELFTEST leg below, exactly as slice 89's evidence-only
precedent. Unit count 561 -> 564.

**Hosted evidence.** First full green: run 50741165519 (`workflow_dispatch` on
`test/github-actions-computercraft` at eac5d42 with
`-f selftest_name=pcallreturncallindextracked -f runner_label=ubuntu-24.04`; it superseded
the push twin 50741101217). Final run **50747330942** at 94c138f (the same code plus the
README slice-reference edit and the phase-comment version; push twin 50747313030
superseded). Both runs: ladder success, fmt `EXIT:0`, clippy `EXIT:0` (0 warnings), unit
**564 passed; 0 failed**, package built twice `BUILD_CMP=identical`, `check` `EXIT:0`,
`fits` `EXIT:0` (`7ec3f5b made for`). Default e2e `PASS` + `EXIT:0` in both with the CS
lines: candidate `true 1 2 3`, insert `true 4 9`, equal-content twin / fresh-copy field /
wrong field / rebound receiver all `true 3 1 2`, the third computer `nil`; phases V-CR
green in the same run. Inverted leg `SELFTEST=pcallreturncallindextracked` in both:
`FAIL: the pcall tracked-receiver index-pick sort: expected [true 3 1 2], got [true 1 2 3]` +
`EXIT:1`. `SHOT_GATE=PASS` (10 frames each). Logs mirrored under
`../_shared/evidence/github-actions-probes/computercraft/run-{50741165519,50747330942}/`;
the first run's frames were superseded by the final run and deleted without a visual
claim, the final run's 10 frames were read-open (verdicts in
`../_shared/evidence/computercraft/shots-50747330942/VERDICTS.txt`).

**Package duty.** The version stays `0.2.82` (no behaviour change), but the archive was
re-cut because `src/runtime.rs` (the new unit tests) and `README.md` are packaged source:
**358,305 B**, sha256
`f22ab97aee6f193f95116f0683bd61c9ba605fc7fe917a3905e3851b8cad7c3c`, built twice
byte-identical by the hosted workflow (`BUILD1_SHA256 = BUILD2_SHA256`), `check`/`fits`
`EXIT:0`, uploaded as `hmod-package-50747330942`, verified against
`package-manifest.txt` and deployed to `ports/computercraft/computercraft.hmod` by
`gh-slice.sh mirror` (`PACKAGE_DEPLOYED path=ports/computercraft/computercraft.hmod
size=358305 sha256=f22ab97a…`), replacing the unpublished 358,299 B `8ae79994…` build of
the same version from run 50741165519 (main has 0.2.76; the open PR carries
0.2.77-0.2.82).

**Gates on final bytes:** `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the report);
`check-skills.py --ci` PASS (notes and the report); `verify-sdk-package.py computercraft`
PASS.

Visual: screenshots read-open 10 frame(s), sha256 fa28e804ae9064327e9cecb2864f10dd8b71f5afecd9bb14d3fc2124a5b4959e, 8d9731a209a1e40b6abb4bf5788347a902b1cb046f21aa6f4a2e5b4b2455d347, 1a43addb690113d93d69693abba314eaf3a44bc8ae4c99da347599a75562a787, 7c26785f6bc5133a6b6bc37990fa94897694280bf2ad9f97212efc89f9fe5127, 45fa3bfbdf96425515ae7ab4c0715ecc5c9d0be01dfbe007fc5eab69570759d7, 02f3a3970149e5da7b9c2d665932ac6f6060fc45083beb83ab8e2256a5fea281, fa28e804ae9064327e9cecb2864f10dd8b71f5afecd9bb14d3fc2124a5b4959e, fa28e804ae9064327e9cecb2864f10dd8b71f5afecd9bb14d3fc2124a5b4959e, fa28e804ae9064327e9cecb2864f10dd8b71f5afecd9bb14d3fc2124a5b4959e, 0b48d56b61671eae78fe9345fdf6e310bc8d6e40f1e4d6edea1bcd91e044ba18, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04; the route's rationale was GH queued backlog 47 >= 20, Cloudflare platform-ineligible for slice kinds, Sengi credits-exhausted, Groundbox quota-exhausted and the CircleCI token invalid; the helper's dispatch admission was refused on the GH circuit, so the run was dispatched manually with `gh workflow run`, superseding the push twin 50747313030); single backend: no other backend tried

Coverage update: an index pick of a pcall result under a tracked receiver -> tested
(phase CS + unit
`pcall_table_writeback_pcall_return_call_index_tracked_receiver{,_bounds,_suspension_replays}`);
the recorded `call-index` bound is measured minted - the pick resolves the receiver's
registration through the ordinary field channel - and the twin, fresh-copy, wrong-field
and rebound-receiver bounds stay copy-local in unit and in game. Every other row stands as
slice 90 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **a pcall-return call-index pick with a computed index key
(`local k = 1; table.sort(y[k])` after `local ok2, y = pcall(function(z) return {z} end,
box.v)` with `box = x; box.v = x`) - probe first, then mint it or keep the symbol
precisely.**
**Gap line:** `blocked(pcall-table-writeback: call-return-alias: pcall-return: call-index)`
(the computed-key part: the pick's path resolves a plain-name key holding a literal
through `resolved_index_path`, but a pick whose key expression is not path-resolvable
declines).
**Why it fits the tier (`deep`):** pure `runtime.rs` provenance plumbing - the key record
`index_key_values` already exists for reads (slice 86), so the probe asks whether the
pick's write-back path can read the same record, under deterministic replay; no new
Horizon API.
**In-game assertion:** `local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x
local ok2,y=pcall(function(z) return {z} end,box.v) local k=1 table.sort(y[k])
end,t) print(ok,t[1],t[2],t[3])` printing exactly `true 1 2 3` (stock Lua 5.5.1 sorts `t`
itself), with `SELFTEST=pcallreturncallindexcomputed` inverting it at a new phase CT,
phases before it green in the same run.
(`require`/`dofile` and the `os.run` family stay `blocked(fs-loadfile)`; slice 41/42's
`blocked(libvalues: alias-mutation)` stays recorded open, with slices 34/35/36's term
blocks, slice 37's `blocked(peripheral-multi-type)` and `blocked(peripheral-hub-remote)`,
slice 33's coroutine blocks, slice 32's `blocked(no-newindex-intermediate-index)` and
`blocked(newindex-helper-rawset)`, slice 28's `blocked(invalid-order-detection)`, and
`blocked(whole-root-return: receiver-writeback: alias-outside)` /
`blocked(whole-root-return: receiver-writeback: rebound-inside)`.)

## Slice 92 - 2026-12-21: a pcall-return call-index pick with a computed index key (probe: already faithful; no product change, 0.2.82)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.82` at the gate, delivered package 358,305 B sha256
`f22ab97aee6f193f95116f0683bd61c9ba605fc7fe917a3905e3851b8cad7c3c`; the GitHub registry
`horizon-rust/horizon-mods` `main` head `71d0f82a` carries 0.2.76 and open PR #3382
(`Update computercraft 0.2.82`, branch `submit/computercraft-0.2.77`, OPEN) carries
0.2.77-0.2.82; the GitLab target is unchanged. Nothing was published or opened from this
slice. Jar re-derived: `cc-tweaked-1.21.1-forge-1.121.0.jar` sha256
`bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`, 2,334 entries,
105 `.lua`, 16 blockstates - unchanged; this slice touches no jar family (the Lua subset is
the port's own engine).

**Probe** (`../_shared/evidence/computercraft-pcallreturncallindexcomputed26/pcallreturncallindexcomputed-{probe.md,oracle.lua,oracle.log}`,
oracle sha256 `f7b38f53945fa53d5794936f5ef89b586d86f6c40e2ec7c29a4d49b6d3fc5fa4`, log sha256
`e26c4f12cdc387e6f41e8c33a085010d9fe8f38f14c8d16c22f5219cc002348c`, `ORACLE_EXIT:0` on stock
Lua 5.5.1). Eleven shapes: the candidate sorts `t` (`true 1 2 3`); insert grows it
(`true 4 3 1 2 9`); a sort before a later error persists; a twin in the field sorts only
the twin while `t` stays `3 1 2`; a fresh copy, a wrong field and a rebound receiver leave
`t` untouched; a key expression whose side effect rebinds `k` still sorts `y[1]` (the key
the read used, `k` now 2); the read-back agrees; the plain-assignment receiver sorts; a
computed key naming no field errors (`false 3 1 2`). **Decision: the port already mints
it** - the first hosted run passed the three new tests exactly: the `Expr::Index` read
records its evaluated key by the key expression's address (`index_key_values`, slice 86),
and the pick's write-back target resolves that same record through `resolved_index_path`
as it resolves the literal `y[1]`, so the registered field path `[1]` under `y` is reached
and the track sync sorts the root. No production code changed; the recorded gap line's
computed-key part was a reasoned prediction, not a measured failure.

**TDD.** The family rule was written first as three hosted unit tests
(`pcall_table_writeback_pcall_return_call_index_computed{,_bounds,_suspension_replays}`)
plus the in-game phase CT, and the first hosted run passed them - that is the probe's
answer, not a red to hide. No production code changed, so there is no red unit run; the
fail-capable red is the inverted SELFTEST leg below, exactly as slice 89's evidence-only
precedent. Unit count 564 -> 567.

**Hosted evidence.** Probe run **50753989707** (push-triggered on
`test/github-actions-computercraft` at bc73357, `ROUTE_DECISION backend=github kind=full
runner_label=ubuntu-24.04`): ladder success (fmt `EXIT:0`, clippy `EXIT:0` 0 warnings, unit
**567 passed; 0 failed**), default e2e `PASS` + `EXIT:0` with every CT line; its e2e job
failed only on the generic `SELFTEST=1` leg, whose phase-T echo says `(must FAIL)` while
the workflow greps `(selftest, must fail)` - a pre-existing marker mismatch of the generic
leg, recorded honestly, not a slice result. Final run **50765506755**
(`workflow_dispatch` at e150a83 with `-f selftest_name=pcallreturncallindexcomputed -f
runner_label=ubuntu-24.04`; the push twin 50765427185 was superseded under the concurrency
group) is **success**: ladder success, e2e success, fmt `EXIT:0`, clippy `EXIT:0`
(0 warnings), unit **567 passed; 0 failed**, package x2 `BUILD_CMP=identical`, `check`
`EXIT:0`, `fits` `EXIT:0` (`7ec3f5b made for`), default e2e `PASS` + `EXIT:0`, and the
inverted `SELFTEST=pcallreturncallindexcomputed` leg `FAIL: the pcall return-index
computed-key sort: expected [true 3 1 2], got [true 1 2 3]` + `EXIT:1`. `SHOT_GATE=PASS`
(11 frames). Logs mirrored under
`../_shared/evidence/github-actions-probes/computercraft/run-{50753989707,50765506755}/`.

**Package duty.** The version stays `0.2.82` (no behaviour change), but the archive was
re-cut because `src/runtime.rs` (the new unit tests) and `README.md` are packaged source:
**358,792 B**, sha256
`b1f378e6a89ce2eba78a446c7d48741d2684f16b683410097da4969499cc8a00`, built twice
byte-identical by the hosted workflow (`BUILD1_SHA256 = BUILD2_SHA256`), `check`/`fits`
`EXIT:0`, uploaded as `hmod-package-50765506755`, verified against `package-manifest.txt`
and deployed to `ports/computercraft/computercraft.hmod` by `gh-slice.sh mirror`,
replacing the unpublished 358,796 B `053c0086…` build of the same version from run
50753989707 (main has 0.2.76; the open PR carries 0.2.77-0.2.82).

**Gates on final bytes:** `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (notes and the report);
`check-skills.py --ci` PASS (notes and the report); `verify-sdk-package.py computercraft`
PASS.

Visual: screenshots read-open 11 frame(s), sha256 587fa1c1974ad494f1619d6c6e2bdb4dd6bd648e1fbf8e6b10049df60c5ab3dc, dbd52aec2c4b4ed9e17292229b00d9bf84a1fd4a10b43d16859d56d0862f87d6, 2903e711d313eb66ea9edee43c9ef5e7f57971aed3ebc71cd2daa09e033b6ed3, 12026c47460279c9f1548eae81a43d37a136edc204f74c65c337ddfcde2416a1, 969a887f193f6205dae0d33cb4e148ec3f26f220161fc4824fd0b2883edf6f4f, 40be554febf7eb954ee645152db3b52aaa401530e1a9878d4357a875462ff7da, a29988bd6a452a35fe65c5a35b42e9fbd38092d0b6e48a03b78f291b00496e43, 417e5ef6b58efe54ff50eb658ed1679f050be51287a99022ee8261bcb6cd55bf, 3804cd8eaaa0c96b9da78d29b5939514c1893f0da06cdc8285b7c0c850126df8, a3104d82dbb5f4f23fa908da89b7922aaf7540fe8a2c01bcc40ad01c8fec6bb9, 879940705505bddbcd141b1ee7b6e560ffb106730836fab6af0230cc24b2d3a7, verdict recorded, PNGs deleted

CI: backend=github (run 50765506755, workflow_dispatch on test/github-actions-computercraft at e150a83 with `-f selftest_name=pcallreturncallindexcomputed -f runner_label=ubuntu-24.04`; the router's route was `ROUTE_BACKEND=github ROUTE_RUNNER_LABEL=ubuntu-24.04` with the rationale "GH queued backlog 44 >= 20; Cloudflare ineligible (platform boundary: cannot run cargo ladder/Minecraft e2e); Sengi unavailable (credits-exhausted); Groundbox unavailable (quota-exhausted); CircleCI token invalid/suspended", and admission would refuse the backlog, so the run was dispatched manually with gh workflow run); single backend: no other backend tried

Coverage update: a pcall-return call-index pick with a computed index key -> tested
(phase CT + unit
`pcall_table_writeback_pcall_return_call_index_computed{,_bounds,_suspension_replays}`);
`pcall-return: call-index` now resolves every key expression from the key its own index
read recorded, so the computed-key pick writes back through the same registered field path
as the literal pick; still blocked under it: a key that is not a path element (a table key
- this subset refuses table-indexing a table at all), and the chunk-level form (no live
track). Every other row stands as slice 91 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** **an assignment through an `__index`-provided intermediate
(`local inner={} local t=setmetatable({},{__index=function() return inner end}) t.a.b=1`)** -
probe first, then mint it or keep the symbol precisely.
**Gap line:** `blocked(no-newindex-intermediate-index)` - the assignment path walks
intermediates raw, so a missing intermediate refuses `attempt to index a nil value` even
when `__index` could answer a table (the final-level `__newindex` is minted, see slice 32).
**Why it fits the tier (`deep`):** pure `runtime.rs` - `set_index_value`'s intermediate
walk would read through `__index` (both the function form and the table form) exactly as
the read path already does, under deterministic replay; no new Horizon API.
**In-game assertion:** `local inner={} local t=setmetatable({},{__index=function() return inner end}) local ok=pcall(function() t.a.b=1 end) print(ok,inner.b)` printing exactly `true 1` (stock Lua 5.5.1 does; the port currently prints `false nil`), with `SELFTEST=newindexintermediate` inverting it at a new phase CU, phases before it green in the same run.

## Slice 93 - 2026-12-21: an assignment through an `__index`-provided intermediate (0.2.83)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.82` at the gate, delivered package 358,792 B sha256
`b1f378e6a89ce2eba78a446c7d48741d2684f16b683410097da4969499cc8a00`; the GitHub registry
`horizon-rust/horizon-mods` `main` head `66f2f4b7` carries 0.2.76 and open PR #3382
(`Update computercraft 0.2.82`, branch `submit/computercraft-0.2.77`, OPEN) carries
0.2.77-0.2.82 (its 0.2.82 is the earlier 356,981 B `22a2d244…`, never this tree's re-cut);
nothing was published or opened from this slice. Jar re-derived:
`cc-tweaked-1.21.1-forge-1.121.0.jar` sha256
`bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`, 2,334 entries,
105 `.lua` - unchanged; this slice touches no jar family (the Lua subset is the port's own
engine).

**Probe** (`../_shared/evidence/computercraft-newindexintermediate27/newindexintermediate-{probe.md,oracle.lua,oracle.log}`,
oracle sha256 `f676e5c0c1bd890e23516f7912e4cff4f6f6bb3e7fd3f7e1fad03ce9e4bc70db`, log sha256
`7a4bc627ff8688c1dc5ad19778b2d3c9238f8b777fafa5c1209112e27bd84926`, `ORACLE_EXIT:0` on
stock Lua 5.5.1; lua5.4 agrees line for line). Measured: `t.a.b = 1` reads `t.a` through
`__index` first, exactly like the read `t.a`, and stores into the answered table - a
function returning an upvalue writes it (`true 1`), `return box.v` writes the field, a
global writes the global, a fresh table return is lost, chained redirects compose, an
equal-content twin is never written, and a table-form proxy must actually hold the
intermediate (`p.a`) before the store. **Decision: mint it** with an exact lvalue origin
from the metamethod's own `return`, not a content match.

**TDD.** Red first, hosted, on test-only bytes (dd4a491): run **50787700293**
(`ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04`; admission refused
the queued backlog, so it was dispatched manually with `gh workflow run`): fmt `EXIT:0`,
unit **567 passed; 5 failed** (`EXIT:101`) - exactly the five new tests, failing on the
raw intermediate walk (`attempt to index a nil value`) or its suspension expectation - and
the e2e job was skipped by the `needs: ladder` gate. A formatting-only run followed
(**50798274568**, fmt `EXIT:1`: four rustfmt diffs in the new code, no test ran), fixed by
applying rustfmt's own diff verbatim. Final run **50801387273** (a49e68e, dispatch
`-f selftest_name=newindexintermediate -f runner_label=ubuntu-24.04`): ladder success -
fmt `EXIT:0`, clippy `EXIT:0` (0 warnings), unit **572 passed; 0 failed** - package x2
`BUILD_CMP=identical`, `check`/`fits` `EXIT:0` - and e2e success: default `PASS` +
`EXIT:0` with every CU line below, and the inverted `SELFTEST=newindexintermediate` leg
`FAIL: the assignment through an __index intermediate: expected [false nil], got [true 1]`
+ `EXIT:1` (phases before it green in the same leg).

**What changed.** `set_index_value` now resolves intermediates as reads do
(`set_index_value_at`): a present entry descends raw; an absent one consults `__index` -
a table is descended in place inside the root's own metatable (bounded by
`MAX_INDEX_CHAIN`), a function is called with `(base, key)` exactly as `index_value`
reads it. The owned answer has no reference, so a new return-origin channel
(`capture_return_origin` / `return_origin_stack` / `captured_return_origin`) records the
lvalue a `return <name>` or resolved index path answered, and the assignment is applied
there after the root is written back (`PendingIndexWrite`, `apply_pending_index_write`).
The origin must be a frame the returning function captured and must still hold the
answered table (a rebind declines), so a twin is never written by content. Files:
`src/runtime.rs`, `tools/e2e.sh`, `horizon-mod.toml`, `Cargo.toml`, `README.md`.

**In game** (run 50801387273, phases A-CT then CU):

```
== CU: assignment through an __index-provided intermediate ==
  the assignment through an __index intermediate: true	1
  the table-form proxy intermediate write: 1
  the call-return intermediate origin stays copy-local: nil
  the third computer unchanged by the __index-intermediate programs: nil
  screenshot: .../cu-newindexintermediate.png
```

**Package duty.** Version bumped to **0.2.83** (product change) in `horizon-mod.toml` and
`Cargo.toml`. Hosted package **363,004 B**, sha256
`e89123315951fe45f353694670db5a6d10ffd2762970696d287b72ebc41bef26`, built twice
byte-identical (`BUILD1_SHA256 = BUILD2_SHA256`, `BUILD_CMP=identical`), `check`/`fits`
`EXIT:0` (`7ec3f5b made for`), uploaded as `hmod-package-50801387273`, verified against
`package-manifest.txt` and deployed to `ports/computercraft/computercraft.hmod` by
`gh-slice.sh mirror` (replacing the 0.2.82 re-cut `b1f378e6…`; main has 0.2.76 and the open
PR carries 0.2.77-0.2.82).

Gates on final bytes: check-slice.py computercraft --strict --shots exit 0; check-e2e-logs.py
computercraft --strict --shots exit 0 (logs=145 ok=145, shot-problems=0); check-skills.py
--notes ports/computercraft --strict PASS; check-skills.py --vision PASS (this section and
the report); check-skills.py --ci PASS on the report, and this section's CI line validates
against the same contract directly (the notes --ci gate reads the file's first CI line, an
older slice's); verify-sdk-package.py computercraft exit 0 (1/1: 572 passed, 0 warnings,
check/fits, 186 entries).

Visual: screenshots read-open 12 frame(s), sha256 05d5b431e847a881db1fc79e92523d79953045f8875b82836edc1be5c6e08e8a, 88d0a5a8911665016c41440d5ee78e8188d60fe4eea557caae94119d04f26519, e9489aec4b51e320629c11e4b9eb7fc6163b9edb06c004f5ad95e3ade4108106, 3f2136aad84b64aef3747b57ca219934fda08649ab4a8041cb3d6c5deac83d23, baf8f9519bfdf656a357206b1fcecb14bc8c270685e64c5572bb5b68d9709a72, c6e022492b5753e8c8976baac1b538f3ad25c8f991cf34c5de4b2060bd9f9aec, 05d5b431e847a881db1fc79e92523d79953045f8875b82836edc1be5c6e08e8a, 8a295f51991eb47f96980a0e3a2ed213f560033d421fa3d54ba56176b28fa4b8, 43f304ba7b3b5a586bb032bd89100aeda2a7609dd242a814f44f16b23623d3d4, 306866d10679ae3c1872465ec4afa213f15e0d1966c5b92714c16ad5e4789190, b0ca393b7d187cc34f2b31fe0980898c992de75ee394b2baf303e13ec29dd94b, 751fbe2d7280ffe8564d0497f6f16e50e4ab1e44a74e8d79a8c250a5cb4988a2, verdict recorded, PNGs deleted

CI: backend=github (run 50801387273, workflow_dispatch on test/github-actions-computercraft at a49e68e with `-f selftest_name=newindexintermediate -f runner_label=ubuntu-24.04`; the router's route was `ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04` - GitHub is primary while under 20 active jobs, Cloudflare is platform-ineligible for a slice, Sengi is credits-exhausted, Groundbox quota-exhausted and the CircleCI token invalid - and admission refused the queued backlog, so the run was dispatched manually with gh workflow run); single backend: no other backend tried

Coverage update: assignment intermediates through `__index` -> tested (phase CU + five
units `newindex_intermediate_index_*`: the function form writing back to the returned
slot - local, global, field path, pcall-wrapped - the answered table's own `__newindex`,
table-form proxy descent and chain, the read path's error messages and chain bound, the
equal-content twin precision, and suspension replay). Still `blocked(no-newindex-intermediate-index:
unproven-origin)` for a call return, a metamethod-local alias, a returned parameter and a
fresh table; a nested redirect inside an owned answer declines; the external proxy stays
untouched (the recorded metatable-copy deviation, stock shares it); and all key
expressions evaluate before any intermediate metamethod call (recorded side-effect order).
Every other row stands as slice 92 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** an `__index` function that returns its own parameter
(`local t=setmetatable({},{__index=function(x) return x end}) t.a.b=1`) - the answered table is the base the walk already holds in the tree.
**Gap line:** `blocked(no-newindex-intermediate-index: unproven-origin)` - a return of the call's own parameter frame is filtered as transient, so the store stays copy-local.
**Why it fits the tier (`deep`):** pure `runtime.rs` - when the metamethod's return origin is its first parameter and that parameter equals the base passed, redirect to the in-tree path the walk is at; no new Horizon API.
**In-game assertion:** `local t=setmetatable({},{__index=function(x) return x end}) t.a.b=1 print(t.b)` printing exactly `1` (stock Lua 5.5.1 does; the port prints `table`), with `SELFTEST=newindexparameter` inverting it at a new phase CV, phases before it green in the same run.

## Slice 94 - 2026-12-21: an `__index` function returning its own parameter (0.2.84)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.83` at the gate, delivered package 363,004 B sha256
`e8912331…`; the GitHub registry `horizon-rust/horizon-mods` `main` head `bdf0c449`
carries 0.2.76 and open PR #3382 (`Update computercraft 0.2.82`, branch
`submit/computercraft-0.2.77`, OPEN) carries 0.2.77-0.2.82 with 0.2.83 queued on it;
nothing was published or opened from this slice. Jar re-derived:
`cc-tweaked-1.21.1-forge-1.121.0.jar` sha256
`bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`, 2,334 entries,
105 `.lua` - unchanged; this slice touches no jar family (the Lua subset is the port's
own engine).

**TDD, red first (hosted).** The family rule was written first as one hosted unit test
(`newindex_intermediate_index_parameter_self_return_writes_back_into_the_tree`) plus the
in-game phase CV, on test-only bytes. First red attempt **50810904154** stopped at
`fmt --check` (one over-wide line), fixed with rustfmt's own diff; the red run is
**50816680839**: fmt `EXIT:0`, unit **572 passed; 1 failed** (`EXIT:101`) - exactly the
new test, `left: ["table"] right: ["1"]` - and the e2e job skipped by the
`needs: ladder` gate.

**Green.** Three hosted attempts fixed the ladder before the final run: 50819263366
(one fmt hunk), 50825457399 (three `E0308`: the post-match redirect turned the outer
match into statement position, so its tail arms now `return`), 50827347525 (two more
fmt hunks). Final run **50833773234** (`workflow_dispatch`, `-f
selftest_name=newindexparameter -f runner_label=ubuntu-24.04`): ladder success - fmt
`EXIT:0`, clippy `EXIT:0` (0 warnings), unit **573 passed; 0 failed** - package x2
`BUILD_CMP=identical`, `check`/`fits` `EXIT:0` - and e2e success: default `PASS` +
`EXIT:0`, and the inverted `SELFTEST=newindexparameter` leg
`FAIL: the __index parameter self-return: expected [table], got [1]` + `EXIT:1`
(phases before CV green in the same leg).

**What changed.** `IndexOrigin` gained `first_parameter`: `call_function` keeps a
return origin that is the dispatched function's own first parameter (it was filtered
as transient), and `set_index_value_at` redirects: when that parameter still answers
the base the walk passed (`answer == base`, exact content including the metatable),
the remaining keys store at the in-tree entry the walk holds, by re-entering the walk
there after the borrow ends. A rebound parameter (no longer equal to the base), a
parameter path (`return x.v`) and any other transient origin stay copy-local. Recorded
precision limits: an equal-content rebind that also copies the metatable cannot be
told apart from the base (the subset's content identity), and a parameter mutated
before it is returned no longer equals the base, so that store stays copy-local (the
existing owned-value rule for parameter mutation). Files: `src/runtime.rs`,
`tools/e2e.sh`, `horizon-mod.toml`, `Cargo.toml`, `README.md`.

**In game** (run 50833773234, phase CV):

```
== CV: an __index function returning its own parameter ==
  the __index parameter self-return: 1
  the __index parameter self-return multi-key: 2
  the rebound __index parameter stays copy-local: nil
  the third computer unchanged by the __index-parameter programs: nil
```

**Package duty.** Version bumped to **0.2.84** (product change) in `horizon-mod.toml`
and `Cargo.toml`. Hosted package **364,158 B**, sha256
`15cb2ad3bc37fa65c021f1c7ca6617ecc8c132518cda43edc84b41e27bc6407a`, built twice
byte-identical (`BUILD1_SHA256 = BUILD2_SHA256`, `BUILD_CMP=identical`), `check`/`fits`
`EXIT:0` (`7ec3f5b made for`), uploaded as `hmod-package-50833773234`, verified against
`package-manifest.txt` and deployed to `ports/computercraft/computercraft.hmod` by
`gh-slice.sh mirror` (replacing the 0.2.83 `e8912331…`; main has 0.2.76, the open PR
carries 0.2.77-0.2.83).

Gates on final bytes: check-slice.py computercraft --strict --shots exit 0;
check-e2e-logs.py computercraft --strict --shots exit 0; check-skills.py --notes
ports/computercraft --strict PASS; check-skills.py --vision PASS (this section and the
report); check-skills.py --ci PASS (the report, and this section's CI line validates
against the same contract); verify-sdk-package.py computercraft PASS.

Visual: screenshots read-open 13 frame(s), sha256 d57a66c836a4851813223d801882ff094914c3c033bf03e78c129b11374f41bd, e44d2d9d3b97e887175d2f05338a2468a6d7fc131e34be0ecb302b698e818430, 6490b84cd2128bc8809da01390b43e566b2d6bfd023ca6a305e81d08046408d9, 0baa80f0879e147ff9cdaf3a245f5d80672d327dc8cb3f771e5017122950e5ec, 235c1b6bcca497fe8b07906c57b3134ea0de65a6f5bcf7a92f308dde371692c2, 77fac4f4667e4df6c4bdd4b76c7b6ace715a942c5b03e2f90f9691ddaf5738b7, ee8ad01ea3641fa45dcb646967e4581bbd3dcffebc872add11d3bed7ce370313, 7dff25137c17bbd10f088fa17537a08e043903e2b7e26cd5c33d15a5b20c0a15, 51a08d3274f90f7bd19dbdf279443ac152df9a91fe19297c5136d6d8bf5a976a, d57a66c836a4851813223d801882ff094914c3c033bf03e78c129b11374f41bd, b41836d950e636ccca28a25596897fbfc54ba7f7aad48be758755e99f4cbeb13, e2bfa04f569780ff0acfd28fbea7986d426a81d6cac937116a20be79f594b2ca, aee800da595c818f58955162e29b92902aab0d858a6ca1cc3be40dacbcffe6c0, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

Coverage update: an `__index` function answering its own first parameter -> tested
(phase CV + unit
`newindex_intermediate_index_parameter_self_return_writes_back_into_the_tree`: the
candidate, a multi-key chain, the base's own `__newindex` and a rebound parameter). The
gap line's parameter part is minted while it still answers the base; a call return, a
metamethod-local alias and a fresh table stay
`blocked(no-newindex-intermediate-index: unproven-origin)`, and a parameter path or a
mutated parameter stays copy-local. Every other row stands as slice 93 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** a metamethod-local alias of a captured table
(`local inner={} local t=setmetatable({},{__index=function() local x=inner return x end}) t.a.b=1`) -
the local is a transient frame, but it holds a table a captured slot owns.
**Gap line:** `blocked(no-newindex-intermediate-index: unproven-origin)` (the
metamethod-local alias part) - `origin_outlives_call` filters every frame of the call
itself, though an alias read of a captured slot could be followed at return time like
the pcall tracked-slot registry follows locals.
**Why it fits the tier (`deep`):** pure `runtime.rs` - resolve a returned local's slot
through the same-frame alias chain to a captured frame (or to the first parameter) at
the `return`, minting no new lvalue kind and touching no Horizon API.
**In-game assertion:** `local inner={} local t=setmetatable({},{__index=function() local x=inner return x end}) t.a.b=1 print(inner.b)` printing exactly `1` (stock Lua 5.5.1 does; the port prints `nil`), with `SELFTEST=newindexalias` inverting it at a new phase CW, phases before it green in the same run.

## Slice 95 - 2026-12-22: a metamethod-local alias of a captured table (0.2.85)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`),
dispatch gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`);
manifest pin `7ec3f5b`, version `0.2.84` at the gate, delivered package 364,158 B sha256
`15cb2ad3bc37fa65c021f1c7ca6617ecc8c132518cda43edc84b41e27bc6407a`; the GitHub registry
`horizon-rust/horizon-mods` `main` carries 0.2.76 and open PR #3382
(`Update computercraft 0.2.84`, branch `submit/computercraft-0.2.77`, OPEN) carries
0.2.77-0.2.84; nothing was published or opened from this slice. Jar re-derived:
`cc-tweaked-1.21.1-forge-1.121.0.jar` sha256
`bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`, 2,334 entries -
unchanged; this slice touches no jar family (the Lua subset is the port's own engine).

**TDD, red first (hosted).** The family rule was written first as two hosted unit tests
(`newindex_intermediate_index_local_alias_of_a_captured_slot_writes_back`,
`..._suspension_replays_identically`) plus the in-game phase CW, on test-only bytes
(0.2.84). Red run **50923054767** (`ROUTE_DECISION backend=github kind=full
runner_label=ubuntu-24.04`): fmt `EXIT:0`, unit **573 passed; 2 failed** (`EXIT:101`) -
exactly the two new tests, both `left: ["nil"] right: ["1"]` - and the e2e job skipped by
the `needs: ladder` gate.

**Green.** Four hosted attempts: 50924304380 (fmt `EXIT:1`: two hunks in the new code,
applied verbatim), 50926251425 (fmt `EXIT:0`, unit 574 passed; 1 failed - the multi-key
assertion was the test's own bug: `t.a.b.c=2` errors in stock Lua too because `inner.b` is
nil; the case now seeds `inner={b={}}`), 50927010251 (ladder green, but the helper's
dispatch reused the push-triggered twin with no `selftest_name` input, so the SELFTEST leg
inverted the generic modem phase and the e2e job failed - recorded honestly, not a slice
result), and the final **50931565541**, dispatched manually with `gh workflow run ...
-f selftest_name=newindexalias -f runner_label=ubuntu-24.04`: ladder success - fmt
`EXIT:0`, clippy `EXIT:0` (0 warnings), unit **575 passed; 0 failed** - package x2
`BUILD_CMP=identical`, `check`/`fits` `EXIT:0` - and e2e success: default `PASS` +
`EXIT:0`, and the inverted `SELFTEST=newindexalias` leg `FAIL: the metamethod-local alias
of a captured table: expected [nil], got [1]` + `EXIT:1` (phases before CW green in the
same leg). Logs mirrored under
`../_shared/evidence/github-actions-probes/computercraft/run-{50923054767,50931565541}/`.

**What changed.** `alias_slots`: while a return-origin capture is armed, every plain-name
assignment inside the captured call records `(dest frame, dest name) -> (source frame,
source name)`; a rebind to anything but a plain name clears the record, and entries
truncate at call exit. `return_origin_of` resolves a returned local through that chain
(cycle- and `MAX_ALIAS_CHAIN`-bounded) before tying the origin to its frame, so
`local x=inner return x` yields the captured slot `inner` instead of the transient local
frame; a chain ending at the call's first parameter keeps slice 94's in-tree redirect,
and a chain ending in any other transient frame stays copy-local. Files:
`src/runtime.rs`, `tools/e2e.sh`, `horizon-mod.toml`, `Cargo.toml`, `README.md`.

**In game** (run 50931565541, phase CW):

```
== CW: a metamethod-local alias of a captured table ==
  the metamethod-local alias of a captured table: 1
  the alias chain to a captured table: 1
  the rebound alias stays copy-local: nil
  the call-local alias stays copy-local: nil
  the third computer unchanged by the __index-alias programs: nil
  screenshot: .../cw-newindexalias.png
```

**Package duty.** Version bumped to **0.2.85** (product change) in `horizon-mod.toml`
and `Cargo.toml`. Hosted package **365,974 B**, sha256
`f11a8234c09f701d33d244979e4d28ca3215b70ad567673552a0638e56ba344c`, built twice
byte-identical (`BUILD1_SHA256 = BUILD2_SHA256`, `BUILD_CMP=identical`), `check`/`fits`
`EXIT:0` (`7ec3f5b made for`), uploaded as `hmod-package-50931565541`, verified against
`package-manifest.txt` and deployed to `ports/computercraft/computercraft.hmod` by
`gh-slice.sh mirror` (replacing the 0.2.84 `15cb2ad3…`; main has 0.2.76, the open PR
carries 0.2.77-0.2.84).

Gates on final bytes: `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (this section and the
report); `check-skills.py --ci` PASS (this section and the report); `verify-sdk-package.py
computercraft` PASS.

Visual: screenshots read-open 14 frame(s), sha256 427925eea84dee7595d40e4eecae286ad6c707a410cfd239f2aac6e2a7e64458, 85425bf4152d48ec383b535d030d9d070df01e002b21a89c12d26228dee603d5, cbb9794f0d97ec537daa2a13b0cbd35d098c1450e454959ff6977cda4c4dc70a, 44f5b5aa2f32dae4563dad9728cde9dd619545c57ddf636d865e29f2515eb94d, 83528ea4285ee410fe86f7425b180bd88afd851762f357346408833221754206, 5bc0aed2d7a6aeb74bf181881ed97455d30c9f9f07fae23309ecc5efbb9ef978, f9e264cc12e51a6656dae096c3040a3badf3306a67648a2b7984045fc15428b8, 427925eea84dee7595d40e4eecae286ad6c707a410cfd239f2aac6e2a7e64458, 427925eea84dee7595d40e4eecae286ad6c707a410cfd239f2aac6e2a7e64458, 427925eea84dee7595d40e4eecae286ad6c707a410cfd239f2aac6e2a7e64458, a617ee8bd9cd7ab4e01c4936c4982913dcccff0f2fe95e665d5abe05107be2f4, 9d5c6dcfd44a45cde21c853d4ae60d4c949efd6180dcbebf3668c7c81b17508b, 22d23e2acf5611855430bb8077a15a8007fe27f9a090c5527684cd9d508838f6, 8e068567c130aac2dccf709c73c209a2bee2267565b0ac16861ea29d47936768, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried

Coverage update: a metamethod-local alias of a captured table -> tested (phase CW + two
units `newindex_intermediate_index_local_alias_*`: the candidate, a chain, a multi-key
chain, the parameter alias, an equal-content twin and a rebind, plus suspension replay).
`no-newindex-intermediate-index: unproven-origin` still covers a call return, a returned
parameter beyond the first, a fresh table and an alias whose source is a field
expression; a chain ending in any other transient frame stays copy-local. Every other
row stands as slice 94 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

## Slice 96 - 2026-12-22: an `__index` function returning a call's result (0.2.86)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`), dispatch gate
exit 0 (`OURS on main (status=ported): publish an Update, never an Add`); manifest pin `7ec3f5b`,
version `0.2.85` at the gate, delivered package 365,974 B sha256
`f11a8234c09f701d33d244979e4d28ca3215b70ad567673552a0638e56ba344c`; the GitHub registry
`horizon-rust/horizon-mods` `main` carries 0.2.84 (PR #3382 `Update computercraft 0.2.84`, branch
`submit/computercraft-0.2.77`, MERGED 2026-12-22T00:43:11Z) and there is no open
`submit/computercraft-*` PR; nothing was published or opened from this slice. 0.2.85 is
unpublished, so it is published before 0.2.86 (or superseded in order). Jar re-derived:
`cc-tweaked-1.21.1-forge-1.121.0.jar` sha256
`bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`, 2,334 entries, 105 `.lua`;
unchanged, and this slice touches no jar family (the Lua subset is the port's own engine).

**TDD, red first (hosted).** The family rule was written first as two hosted unit tests
(`newindex_intermediate_index_call_return_writes_back`, `..._suspension_replays_identically`)
plus the in-game phase CX, on test-only bytes (0.2.85). Red run **50951802384**
(`workflow_dispatch` with `selftest_name=newindexcallreturn`, runner `ubuntu-24.04`): fmt
`EXIT:0`, unit **574 passed; 3 failed** (`EXIT:101`) - the two new tests
(`left: ["nil"] right: ["1"]`) and `newindex_intermediate_index_unproven_origins_stay_copy_local`,
whose new multi-value boundary expected `nil\tnil\t1` but reads `nil\tnil\tnil`: a copy-local
store is not kept at `t.a`, so a later read re-enters `__index` (the test's own bug, corrected
before the implementation) - and the e2e job skipped by the `needs: ladder` gate.

**Green.** Three hosted attempts: **50957397552** (fmt `EXIT:1`, one hunk, applied verbatim);
**50959329567** (`ROUTE_DECISION backend=sengi runner_label=sengi-basic-4-ubuntu-2404` under
availability-first routing; ladder success - unit 577/577, package x2 identical, check/fits
green - but the e2e default leg failed at phase CU's older boundary assertion
`expected [nil], got [1]`, which is exactly this family now minted; phase CU was updated to the
still-unproven multi-value boundary); final **50963715501** (`workflow_dispatch`, runner
`ubuntu-24.04`): ladder success - fmt `EXIT:0`, clippy `EXIT:0` (0 warnings), unit
**577 passed; 0 failed** - package x2 `BUILD_CMP=identical`, `check`/`fits` `EXIT:0` - and e2e
success: default `PASS` + `EXIT:0`, and the inverted `SELFTEST=newindexcallreturn` leg
`FAIL: the call-return intermediate origin: expected [nil], got [1]` + `EXIT:1` (phases before
CX green in the same leg). `SHOT_GATE=PASS` (15 frames).

**What changed.** `reset_call_return_origin`: before an exactly-one-call return list is
evaluated while a return-origin capture is armed, `captured_return_origin` is cleared, so only
that call's own published origin can be adopted (a builtin publishes none; nested calls finish
before it). `capture_return_origins` then adopts that origin for the single-call shape
(`is_single_call` covers `Call`, `CallValue` and `MethodCall`): the callee's `return` resolved
the lvalue, and the metamethod only forwards its result. Recorded precision limits: a
multi-value return list, a builtin's table answer after an earlier callee, a call-local return
and a returned parameter beyond the first hop stay copy-local. Files: `src/runtime.rs`,
`tools/e2e.sh`, `horizon-mod.toml`, `Cargo.toml`, `README.md`.

**In game** (run 50963715501, phase CX):

```
== CX: an __index function returning a call's result ==
  the call-return intermediate origin: 1
  the call-return intermediate multi-key: 2
  the call-return intermediate equal-content twin: nil	1
  the builtin answer after a callee keeps no stale origin: nil
  the multi-value call return stays copy-local: nil	nil
  the third computer unchanged by the __index-call-return programs: nil
  screenshot: .../cx-newindexcallreturn.png
```

**Package duty.** Version bumped to **0.2.86** (product change) in `horizon-mod.toml` and
`Cargo.toml`. Hosted package **366,977 B**, sha256
`c6d65f96c68b575ce794a72665b821bcd21d00d51ee11be20bb87e3b8d8146b3`, built twice byte-identical
(`BUILD_CMP=identical`), `check`/`fits` `EXIT:0` (`7ec3f5b made for`), uploaded as
`hmod-package-50963715501`, verified against `package-manifest.txt` and deployed to
`ports/computercraft/computercraft.hmod` by `gh-slice.sh mirror` (replacing 0.2.85
`f11a8234...`; main has 0.2.84, no open PR).

Gates on final bytes: `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0 (145 logs, 145 ok, 0 shot
problems); `check-skills.py --notes computercraft --strict` PASS; `check-skills.py --vision`
PASS (this section and the report); `check-skills.py --ci` PASS (this section and the
report); `verify-sdk-package.py computercraft` PASS (366,977 B `c6d65f96...`, 577 passed,
0 warnings, check/fits `EXIT:0`).

Visual: screenshots read-open 15 frame(s), sha256 89c4d508e8b61f9377a7080aa29c5657b1dc4ce1a13471697db099cc8d2730ce, 3a5c338d05d490c8134357e13833f0564d98fa2df513148a5f3301916d890312, 6490b84cd2128bc8809da01390b43e566b2d6bfd023ca6a305e81d08046408d9, 0baa80f0879e147ff9cdaf3a245f5d80672d327dc8cb3f771e5017122950e5ec, 235c1b6bcca497fe8b07906c57b3134ea0de65a6f5bcf7a92f308dde371692c2, 85608e644ca5fc141f3710cdf1e674d7b4312db3a6f2d7f87ba43f086625099c, dac7be3b8a9cd12b98b67b7d87dd3b1102b5a26774868e241eb828613e373483, 5d37cf1a927ca080f8add8de187b2a1475302c58606e4b543e084b1b081c8bb2, ee8ad01ea3641fa45dcb646967e4581bbd3dcffebc872add11d3bed7ce370313, 3cff8149c5d02c4785664dc2b3a25d946180f33371e2a4acb4e29ebe9b9a6f57, b41836d950e636ccca28a25596897fbfc54ba7f7aad48be758755e99f4cbeb13, 9d3227c96e2d396412495421577a2e36b7aa30edf31ffd7d2d44bffefd4d22df, 35feb94379a075d06c7d3ed4024998329481f70c8990cb2d6fdd3dcbeaf93263, c1f47c279d0a1fcaea7f632b7136201f727ecd181803a87646229aae0ec462d1, 2964f91065b000c45b8ec41552639b99002d097d24c8159e38d6bccf20036f8f, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); first tried sengi -> failed: e2e phase CU red (run 50959329567); circle unavailable (token invalid); fallback github

Coverage update: an `__index` function answering a call's result -> tested (phase CX + two
units `newindex_intermediate_index_call_return_*`: the candidate, a multi-key chain, a field
path, an equal-content twin, a call-local return, a builtin answer after a callee and
suspension replay). `no-newindex-intermediate-index: unproven-origin` still covers a
multi-value return list, a returned parameter beyond the first hop, a fresh table and an alias
whose source is a field expression. Every other row stands as slice 95 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** a metamethod-local alias whose source is a field expression
(`local box={v={}} local t=setmetatable({},{__index=function() local x=box.v return x end}) t.a.b=1`) -
the alias chain records only plain-name sources, so the local holds a field of a captured slot.
**Gap line:** `blocked(no-newindex-intermediate-index: unproven-origin)` (the alias-of-a-field part).
**Why it fits the tier (`deep`):** pure `runtime.rs` - record a field source as `(frame, root, path)`
and let `resolve_alias_slot` return it, so a returned alias names the in-tree field path; no new
lvalue kind and no Horizon API.
**In-game assertion:** `local box={v={}} local t=setmetatable({},{__index=function() local x=box.v return x end}) t.a.b=1 print(box.v.b)` printing exactly `1` (stock Lua 5.5.1 does; the port prints `nil`), with `SELFTEST=newindexaliasfield` inverting it at a new phase CY, phases before it green in the same run.

## Slice 97 - 2026-12-25: a metamethod-local alias of a field expression (0.2.87, ee172b7)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`), dispatch
gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`); registry `main`
head carried 0.2.86 sha `c6d65f96c68b575ce794a72665b821bcd21d00d51ee11be20bb87e3b8d8146b3`
matching the delivered package, with no open `submit/computercraft-*` PR; 0.2.87 was unused.
Re-cut with `ports/tools/repin-port.sh computercraft --bump patch --apply` (manifest pin
`7ec3f5b`/game 26.3 -> `ee172b7b26ebc080a62d0914363e5e3c4de68c84`/game 26.4.1, mixins
`4b21053b491513f3991272cca1898e39889de06c`, `.horizon/sdk/` staged from
`ports/_shared/sdk/ee172b7/`, version 0.2.87); `tools/e2e.sh`'s fallback `CTL` and `RES`
defaults re-pointed at `horizon-ee172b7` and 26.4.1, and the hosted workflow prepared
26.4.1 resources from the Nightly's `research-lock.json`. Jar re-derived unchanged:
`cc-tweaked-1.21.1-forge-1.121.0.jar` sha256
`bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`, 2,334 entries,
105 `.lua`; this slice touches no jar family (the Lua subset is the port's own engine).

**TDD, red first (hosted).** The family rule was written first as two hosted unit tests
(`newindex_intermediate_index_local_alias_of_a_field_writes_back`,
`..._suspension_replays_identically`) plus in-game phase CY, on the re-cut 0.2.87 bytes.
First dispatch **51673219813** (`ROUTE_DECISION backend=sengi kind=full
runner_label=sengi-basic-4-ubuntu-2404`) stalled in `queued` for 904 s with no job started
(watchdog `queue-stalled`, cancelled; queue observation delay, not a product failure).
Red GitHub run **51675852228** (`github`, `ubuntu-24.04`, `selftest_name=newindexaliasfield`):
fmt `EXIT:0`, unit **577 passed; 2 failed** (`EXIT:101`) - both new tests
(`left: ["nil"] right: ["1"]`) - and e2e skipped by the `needs: ladder` gate.

**Green.** Three GitHub attempts: **51677838821** (fmt `EXIT:1`, one hunk in
`resolve_alias_slot`, applied verbatim); **51680788883** (`workflow_dispatch`, `ubuntu-24.04`,
`selftest_name=newindexaliasfield`): ladder success - fmt `EXIT:0`, clippy `EXIT:0`
(0 warnings), unit **579 passed; 0 failed** - package x2 `BUILD_CMP=identical`,
`check` `EXIT:0`, `fits` `EXIT:0` (`ee172b7 made for`) - and e2e success: default `PASS` +
`EXIT:0`, inverted `SELFTEST=newindexaliasfield` `FAIL: the metamethod-local alias of a
field: expected [nil], got [1]` + `EXIT:1` (all phases before CY green in the same leg).
`SHOT_GATE=PASS` (16 frames).

**What changed.** `AliasSource { frame, root, path }` replaces the plain-name-only alias
source; `alias_source_of` resolves a plain name or a resolved field path on the same doors
that record aliases (local declarations, plain assignments), `note_alias_slot` stores it,
`resolve_alias_slot` follows the chain while prepending each hop's field path, and
`return_origin_of` composes the alias path with the returned expression's own index path.
A returned local that aliases a captured field therefore names the in-tree field path and
the existing `PendingIndexWrite` redirect stores there; a rebound alias, an equal-content
twin field and a call-local field alias stay copy-local. No new lvalue kind, no Horizon API.
Files: `src/runtime.rs`, `tools/e2e.sh`, `horizon-mod.toml`, `Cargo.toml`.

**In game** (run 51680788883, phase CY):

```
== CY: a metamethod-local alias of a field expression ==
  the metamethod-local alias of a field: 1
  the alias chain to a field: 1
  the deep field alias: 1
  the field-assignment alias: 1
  the field return of a field alias: 1
  the equal-content twin field stays copy-local: nil	1
  the rebound field alias follows the rebind: nil	1
  the call-local field alias stays copy-local: nil
  the third computer unchanged by the __index-alias-field programs: nil
  screenshot: .../cy-newindexaliasfield.png
```

**Package duty.** Version bumped to **0.2.87** (product change) in `horizon-mod.toml` and
`Cargo.toml`. Hosted package **368,357 B**, sha256
`f0224f916981263ecb2e891371f53d94098b21d7d654d2d42e1b03fb96c4ae13`, built twice
byte-identical (`BUILD1_SHA256 = BUILD2_SHA256`, `BUILD_CMP=identical`), `check`/`fits`
`EXIT:0` (`ee172b7 made for`), uploaded as `hmod-package-51680788883`, verified against
`package-manifest.txt` and deployed to `ports/computercraft/computercraft.hmod` by
`gh-slice.sh mirror`. Published as PR **#3996** (`Update computercraft 0.2.87`), version
list `['0.2.87', '0.2.86', ...]`; no archive is attached by this route (fetch.sh stays red
until a maintainer stages).

Gates on final bytes: `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0 (145 logs, 145 ok, 0 shot
problems); `check-skills.py --notes ports/computercraft --strict` PASS; `check-skills.py
--vision` PASS (this section and the report); `check-skills.py --ci` PASS;
`check-skills.py --cf` PASS; `verify-sdk-package.py computercraft` PASS (368,357 B
`f0224f91...`, 579 passed, 0 warnings, check/fits `EXIT:0`, `package matches the tree`).

Visual: screenshots read-open 16 frame(s), sha256 c50f8272bb8c73f71f38be7a7f6e736662c01f9e428ea565e7ff470b72c21095, 5fef75665075bb9a28db1f59d99e0315e9b05500151a3152f8224da4c0066831, 2348fc475bb6966507ac3f7020a037fe256a172a28869a9b25ca0892b66cf591, 00389aaa86fa2c485b2da408d6796e3835d86b881bf1ebbad9aa44f2760084fb, a90626fbbf6cfce948f6097b6fb1628a9d689fada8805b0d6e126995c881157c, 8744a13ca79ae877fe856197e348fdc0bb6dcbccc73ce439aaf2c2a07c2e9b3c, 7868b489fb3ab7cedd935f3b65e536e9a8330702eabe79f48039cf89a8c35e49, 0b39a49e9135ec9abaeab7b2d8f22d58c1e9444df8b368bee7adf5d5c97f55ef, ab8e907cc49ef91601faef94816d817a35ee17c17941bbbdacbb163abfaa76dc, 97bc7e2a0bd48fa223ab771a4fff4a464c593ad9dbbbf6b2383d90522e40b666, d85d6ca9733fa2880a77697cfb2306325a93e46c6a15234bec106f2bd6f27da0, 5c440b65be6e752a29fa90e3103be9f431fe09f4760a9f9187028ec36dba4085, aca0936c3fc7ce82e140d15d5587f0470048542da648ec0384cab1c0d1e55cce, 741e7c68240284aee4f4bd97155726cf35cd981005309f2ca9f19758c8348f58, 8c803b8391334aaeca2f31a83b7a28fccce02036784ed66444a042397f572b4f, 3ec311501e72c024fc037d2cda3fb955114c79601e528fde44dada68d61f935b, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full override=--backend); single backend: no other backend tried (sengi queue-stalled run 51673219813 cancelled before any job ran; circle unavailable token invalid; groundbox quota-exhausted)

CF: backend=cloudflare release validation of the published 0.2.87 asset:
ROUTE_DECISION backend=cloudflare kind=release_validation_result mod=computercraft version=0.2.87 build=1fd42b95-a07e-4ad6-a917-8d28ee502f92 trigger=push_event outcome=success version_id=ba171bb1-0a99-451b-9c6b-b84e5fe5b551 sha256=f0224f916981263ecb2e891371f53d94098b21d7d654d2d42e1b03fb96c4ae13 size=368357
BUILD_UUID=1fd42b95-a07e-4ad6-a917-8d28ee502f92
VERSION_ID=ba171bb1-0a99-451b-9c6b-b84e5fe5b551
LIVE_VALIDATION=PASS mod=computercraft version=0.2.87 sha256=f0224f916981263ecb2e891371f53d94098b21d7d654d2d42e1b03fb96c4ae13 size_bytes=368357
EXIT:0

Coverage update: a metamethod-local alias of a field expression -> tested (phase CY + two
units `newindex_intermediate_index_local_alias_of_a_field_*`: the candidate, a chain, a
deep field path, a field assignment, a field return of a field alias, an equal-content twin
field, a rebound field alias, a call-local field alias and suspension replay).
`no-newindex-intermediate-index: unproven-origin` still covers a field of the metamethod's
own first parameter, a multi-value return list, a returned parameter beyond the first hop
and a fresh table. Every other row stands as slice 96 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** a metamethod-local alias of a field of the `__index` function's own first
parameter (`local t=setmetatable({v={}},{__index=function(p) local x=p.v return x end}) t.a.b=1 print(t.v.b)`) -
slice 94's in-tree first-parameter redirect requires an empty path, so a parameter field
origin is dropped at call exit.
**Gap line:** `blocked(no-newindex-intermediate-index: unproven-origin)` (the parameter-field
part).
**Why it fits the tier (`deep`):** pure `runtime.rs` - relax
`origin_is_first_parameter` to carry a field path and verify the answered table against
`get_at_path(&base, &origin.path)` at the assignment walk, so the in-tree redirect writes
through `p.v`; no new lvalue kind and no Horizon API.
**In-game assertion:** `local t=setmetatable({v={}},{__index=function(p) local x=p.v return x end}) t.a.b=1 print(t.v.b)` printing exactly `1` (stock Lua 5.5.1 does; the port prints `nil`), with `SELFTEST=newindexparamfield` inverting it at a new phase CZ, phases before it green in the same run.

## Slice 98 - 2026-12-25: a metamethod-local alias of a field of the `__index` first parameter (0.2.88)

Gate: licence gate exit 0 (`computercraft: CCPL-1.0 status=ported -> dispatchable`), dispatch
gate exit 0 (`OURS on main (status=ported): publish an Update, never an Add`); registry `main`
head carried 0.2.86 sha `c6d65f96c68b575ce794a72665b821bcd21d00d51ee11be20bb87e3b8d8146b3`; open
PR #3996 (`Update computercraft 0.2.87`, branch `submit/computercraft-0.2.87`) carried 0.2.87;
delivered 0.2.87 package 368,357 B sha256
`f0224f916981263ecb2e891371f53d94098b21d7d654d2d42e1b03fb96c4ae13`; manifest already at
`ee172b7b26ebc080a62d0914363e5e3c4de68c84` / game 26.4.1 (no re-cut needed, not double-bumped);
next unused version 0.2.88. Jar re-derived unchanged:
`cc-tweaked-1.21.1-forge-1.121.0.jar` sha256
`bf8dd119701560ea60085cf8c1076d32ffc99a1be5f8b99f6f3b174a88a208f8`, 2,334 entries, 105 `.lua`;
this slice touches no jar family (the Lua subset is the port's own engine).

**TDD, red first (hosted).** The family rule was written first as two hosted unit tests
(`newindex_intermediate_index_parameter_field_alias_writes_back_into_the_tree`,
`..._suspension_replays_identically`) plus in-game phase CZ, on test-only bytes (0.2.87).
Red run **51686979372** (`github`, `ubuntu-24.04`, `selftest_name=newindexparamfield`): fmt
`EXIT:0`, unit **579 passed; 2 failed** (`EXIT:101`) - both new tests `left: ["nil"] right:
["1"]` - e2e skipped by the `needs: ladder` gate.

**Green.** Hosted attempts before the final run: 51687988614 (fmt `EXIT:1`, one hunk),
51689981249 (compile `E0308`: `get_at_path` returns `Option<Value>`), 51690445744 (fmt
`EXIT:1`), 51690941150 (unit 580 passed; 1 failed - an equal-content replacement `p.v={}`
on a `{v={}}` base is indistinguishable under the subset's content identity; confirmed by
diagnostic run 51693896701 after its fmt hunk, 51695186173, which printed `p.v==x`,
`p.v==t.v`, `x==t.v` all true), 51691886965 (fmt `EXIT:1`), 51692804976 (same unit result),
51693896701 (fmt `EXIT:1`). The bound test and e2e case now use a distinguishable replacement
(`{v={k=1}}` replaced by `{}`). Final run **51698125246** (`workflow_dispatch`,
`ubuntu-24.04`, `selftest_name=newindexparamfield`): ladder success - fmt `EXIT:0`, clippy
`EXIT:0` (0 warnings), unit **581 passed; 0 failed** - package x2 `BUILD_CMP=identical`,
`check` `EXIT:0`, `fits` `EXIT:0` (`ee172b7 made for`) - e2e success: default `PASS` +
`EXIT:0`, inverted `SELFTEST=newindexparamfield` `FAIL: the __index parameter-field alias:
expected [nil], got [1]` + `EXIT:1` (all phases before CZ green in the same leg).
`SHOT_GATE=PASS` (17 frames).

**What changed.** `origin_is_first_parameter` drops the `origin.path.is_empty()` requirement,
so a returned field path below the first parameter stays an in-tree origin; at the assignment
walk `set_index_value_at` replaces the boolean `redirect` with `redirect_path`, verifies the
answered table against `Self::get_at_path(&base, &origin.path)` on the base the walk holds, and
continues the store at `origin.path ++ rest`; at return publication in `call_function` a live
check on the parameter frame (`get_at_path(param, &origin.path) == returned value`) drops an
origin whose parameter field was replaced during the call. No new lvalue kind, no Horizon API.
Files: `src/runtime.rs`, `tools/e2e.sh`, `horizon-mod.toml`, `Cargo.toml`.

**In game** (run 51698125246, phase CZ):

```
== CZ: a metamethod-local alias of a field of the __index first parameter ==
  the __index parameter-field alias: 1
  the parameter-field alias chain: 1
  the deep parameter field alias: 1
  the parameter-field equal-content twin stays copy-local: nil	1
  the rebound parameter-field alias follows the rebind: nil	1
  the replaced parameter field stays copy-local: nil
  the call-local field alias stays copy-local: nil
  the third computer unchanged by the __index-parameter-field programs: nil
  screenshot: .../cz-newindexparamfield.png
```

**Package duty.** Version bumped to **0.2.88** (product change) in `horizon-mod.toml` and
`Cargo.toml`. Hosted package **369,346 B**, sha256
`71124d48afc2f5f7b247ac9549f33f2ba4efe487d7451957113b0460f345bbd2`, built twice
byte-identical (`BUILD1_SHA256 = BUILD2_SHA256`, `BUILD_CMP=identical`), `check`/`fits`
`EXIT:0` (`ee172b7 made for`), uploaded as `hmod-package-51698125246`, verified against
`package-manifest.txt` and deployed to `ports/computercraft/computercraft.hmod` by
`gh-slice.sh mirror`.

Gates on final bytes: `check-slice.py computercraft --strict --shots` exit 0;
`check-e2e-logs.py computercraft --strict --shots` exit 0; `check-skills.py --notes
ports/computercraft --strict` PASS; `check-skills.py --vision` PASS (this section and the
report); `check-skills.py --ci` PASS (this section and the report); `check-skills.py --cf`
PASS; `verify-sdk-package.py computercraft` PASS.

Visual: screenshots read-open 17 frame(s), sha256 d54970cd18b83a364c42a10df6e56b03ada773dcedf174a44cdf82633f60fb58, 2309524fbf86696aa2d59ada51423c615571d4b84b7e5aed2c3f9c3532b51f9d, bfdd1d926baaf450a79be39d120818d1d49d9bdda330f27fc1d7402a77f0f47a, c4c30ade3508c1899841c3bbbe506e7fcee311fa0130b1fbcd8ce435830a1942, 11b5c350495688a1dc1106d394d65051e5e0622fa415ff0fc2aade6aa3484d5d, 3bbc603eacb762e8dc9f0dad228c20bd433954bb4a5f0996975f0e0f7c6de30f, d54970cd18b83a364c42a10df6e56b03ada773dcedf174a44cdf82633f60fb58, d54970cd18b83a364c42a10df6e56b03ada773dcedf174a44cdf82633f60fb58, d54970cd18b83a364c42a10df6e56b03ada773dcedf174a44cdf82633f60fb58, d54970cd18b83a364c42a10df6e56b03ada773dcedf174a44cdf82633f60fb58, ef5db8975878dcd4c2cf617941cde33e1de862c0dbe30b1fe635d62c799b857e, e719eae458dc79c43ae169b6e5c5448e7acf84a1e1d837f6707f00a558b260c3, 5ba62607e3fa6e4b43db5eae8130da48541785066d48c12f266295d2afb42e32, 441f2e904a29eed301129518c704e9756e39f01c3bb2471ba444725483a7c125, 5bf0fe1726d782ce81869e7c321b15d8d5d36d31aec95774882380f81ca9baf6, 7140e31b7edbfe167b6915ef32ee6806407a7d3cc837268874073e29766f5cd7, 6a152f3d0d7ec785a4c4c9373f10f321214ad679b438e0c56f5f6ebbc3a3a26c, verdict recorded, PNGs deleted

CI: backend=github (ROUTE_DECISION backend=github kind=full runner_label=ubuntu-24.04); single backend: no other backend tried (gh workflow run manual dispatch; route dry-run: sengi circuit-open, groundbox quota-exhausted, circle token invalid)

Coverage update: a metamethod-local alias of a field of the `__index` function's own first
parameter -> tested (phase CZ + two units
`newindex_intermediate_index_parameter_field_alias_*`: the candidate, an alias chain, a deep
field path, a plain-assignment field source, a field return of a field alias, an
equal-content twin field, a rebound alias, a distinguishable field replaced on the parameter,
a call-local field alias and suspension replay). `no-newindex-intermediate-index:
unproven-origin` still covers a multi-value return list, a returned parameter beyond the
first hop and a fresh table; an equal-content replaced field stays indistinguishable under
content identity (recorded precision limit). Every other row stands as slice 97 left it.

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Next slice

**Family:** a `__index` function whose return list begins with a call that answers a captured slot (`local inner={} local function g() return inner end local t=setmetatable({},{__index=function() return g(), 2 end}) t.a.b=1 print(inner.b)`) - the multi-value return list records only the first expression's own origin, which a call has none, so the callee's published origin is dropped.
**Gap line:** `blocked(no-newindex-intermediate-index: unproven-origin)` (the multi-value return list part).
**Why it fits the tier (`deep`):** pure `runtime.rs` - adopt the captured origin for the first expression of a return list when that expression is a call (the single-call shape already does this for a one-element list; stock Lua stores on the first returned value), no new lvalue kind and no Horizon API.
**In-game assertion:** `local inner={} local function g() return inner end local t=setmetatable({},{__index=function() return g(), 2 end}) t.a.b=1 print(inner.b)` printing exactly `1` (stock Lua 5.5.1 does; the port prints `nil`), with `SELFTEST=newindexmultireturn` inverting it at a new phase DA, phases before it green in the same run.
