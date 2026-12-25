#!/usr/bin/env bash
# In-game check for CC: Tweaked (SDK format, slice 10: the modems).
#
# The claim: the jar's three computers — `computer_normal`, `computer_advanced` and
# `computer_command` — are all real blocks in game; each carries its own terminal,
# each is craftable from its own recipe, each drops itself, and the port's readout
# names the block it actually read. And a placed computer **asks its neighbours**
# through `computercraft:peripheral`: `peripheral.call('right', 'getType')` on a block
# that answers the key prints its type, while the same call on a plain stone neighbour
# prints `nil`. Slice 4 replaces the port-only probe on `right` with the jar's own
# `monitor_normal` and `monitor_advanced`: both report the one type the artefact
# documents, wrapped at the computer's 16-column terminal.
#
# The readout is the port's own command, `/computercraft screen <x> <y> <z>`, which
# answers one line of JSON with the block it read and the terminal's lines (the
# block also *draws* them on its front face; `tools/visual.sh` is the screenshot
# leg).
#
# Since the SDK migration the code mod is one flat `.hmod` the launcher compiles
# into the game, so GAME must name a launcher-built game:
#   ports/tools/launcher-game.sh build computercraft
#   eval "$(ports/tools/launcher-game.sh env computercraft)"
#   bash tools/e2e.sh
# Without one the script stops with "missing GAME" rather than running an
# unmodified game.
#
# Legs
#   default        the modded game: every phase below, all assertions true
#   SELFTEST=peripheral  the peripheral assertion inverted (the harness side must print
#                  `nil`): the run must reach phase H and fail there, proving the
#                  slice's own assertion can fail. (0.2.11 moved `SELFTEST=1` to the
#                  modem network's receive assertion, by the brief's own request.)
#   SELFTEST=2     the recipe phase inverted (`craft_family.py`)
#   SELFTEST=1     (0.2.11) the modem-network RECEIVE inverted: the receiver must show only its
#                  boot lines, so the run reaches phase T and fails on a computer that received
#                  nothing — the same `EXIT:1` leg the brief asks for
#   SELFTEST=3     the advanced computer's terminal inverted (slice 2's pair)
#   SELFTEST=peripheral-api  the monitor answer inverted (slice 4's pair): the run must
#                  reach phase M and fail there, proving the monitor assertion can fail
#   SELFTEST=disk-drive  the disk-drive answer inverted (slice 5's pair): the run must
#                  reach phase N and fail there, proving the drive assertion can fail
#   SELFTEST=speaker     the speaker answer inverted (slice 6's pair): the run must
#                  reach phase P and fail there, proving the speaker assertion can fail
#   SELFTEST=printer     the printer answer inverted (slice 8's pair): the run must
#                  reach phase Q and fail there, proving the printer assertion can fail
#   SELFTEST=relay       the redstone-relay answer inverted (slice 9's pair): the run must
#                  reach phase R and fail there, proving the relay assertion can fail
#   SELFTEST=modem       the modem answer inverted (slice 10's pair): the run must reach
#                  phase S and fail there, proving the modem answer can fail
#   SELFTEST=1           (0.2.11) the modem-network RECEIVE inverted: the third computer's
#                  silence is asserted as a message, so the run must reach phase T and fail
#                  on a computer that received nothing
#   NETWORK=modem        run only the 0.2.11 modem-network leg (phases T/U) on a clean arena
#   SELFTEST=event       (0.2.12) the event-queue assertion inverted: the receiver program
#                        must print the wrong message, so the run reaches phase V and fails
#                        there (proving the pullEvent assertion can fail)
#   SELFTEST=tables      (0.2.13) the table assertion inverted: `local t = {3, 4} print(t[1], #t)`
#                        must print 3<TAB>9, so the run reaches phase W and fails there
#   SELFTEST=rednet      (0.2.14) the rednet assertion inverted: the receiver's
#                        `rednet.receive()` print must show the wrong message, so the
#                        run reaches phase X and fails there
#   SELFTEST=timer       (0.2.15) the timer assertion inverted: the timer program's
#                        `print(e, t == id)` must read timer<TAB>false, so the run
#                        reaches phase Y and fails there
#   SELFTEST=functions   (0.2.16) the function assertion inverted: `twice(21)` must
#                        print 43, so the run reaches phase Z and fails there
#   SELFTEST=break       (0.2.17) the break assertion inverted: the for-break program
#                        must print 1|2|3|4, so the run reaches phase AA and fails there
#   SELFTEST=repeat      (0.2.18) the repeat assertion inverted: the repeat-counter
#                        program must print 1|2|3|4, so the run reaches phase AB and fails there
#   SELFTEST=assignment  (0.2.19) the multiple-assignment swap inverted: `a, b = b, a`
#                        must print 1<TAB>2 (the unswapped pair), so the run reaches
#                        phase AC and fails there
#   SELFTEST=returns     (0.2.20) the multiple-return expansion inverted: `local a, b =
#                        pair()` must print only 1 (truncated), so the run reaches
#                        phase AD and fails there
#   SELFTEST=varargs     (0.2.21) the vararg expansion inverted: `local a, b = f(1, 2)`
#                        with `function f(...) return ... end` must print only 1
#                        (truncated), so the run reaches phase AE and fails there
#   SELFTEST=pcall       (0.2.22) the pcall catch inverted: `pcall(function() error("boom")
#                        end)` must answer true<TAB>boom, so the run reaches phase AF
#                        and fails there
#   SELFTEST=literals    (0.2.23) the long-string/hex first value inverted:
#                        `print([[hi]], 0xff, "\065\066")` must print
#                        bye<TAB>255<TAB>AB, so the run reaches phase AG and fails there
#   SELFTEST=generic-for (0.2.24) the generic-for pairs value inverted:
#                        `for k, v in pairs({a = 1}) do print(k, v) end` must
#                        print a<TAB>2, so the run reaches phase AH and fails there
#   SELFTEST=metamethods (0.2.25) the __index answered key inverted:
#                        `local t = setmetatable({}, {__index = function(_, k)
#                        return k end}) print(t.x)` must print z, so the run
#                        reaches phase AI and fails there
#   SELFTEST=strings     (0.2.26) the string-library upper-cased word
#                        inverted: `print(string.upper("hi"),
#                        string.sub("hello", 2, 3))` must print
#                        XX<TAB>el, so the run reaches phase AJ and fails
#                        there
#   SELFTEST=tablelib    (0.2.27) the table-library sort's first element
#                        inverted: `local t = {3, 1, 2} table.sort(t)
#                        print(t[1], t[2], t[3])` must print
#                        9<TAB>2<TAB>3, so the run reaches phase AK and
#                        fails there
#   SELFTEST=mathlib     (0.2.28) the math-library floor value inverted:
#                        `print(math.floor(3.7), math.max(1, 9, 4))` must
#                        print 4<TAB>9, so the run reaches phase AL and
#                        fails there
#   SELFTEST=operators   (0.2.29) the floor-modulo value inverted:
#                        `print(-5 % 3, -7 // 2)` must print
#                        -1<TAB>-4, so the run reaches phase AM and
#                        fails there
#   SELFTEST=os          (0.2.30) the os clock comparison inverted:
#                        `local a = os.clock() local b = os.clock()
#                        print(b >= a)` must print false, so the run
#                        reaches phase AN and fails there
#   SELFTEST=metamethods2 (0.2.31) the __len first element inverted:
#                        `local t = setmetatable({}, {__len =
#                        function() return 42 end}) print(#t)` must
#                        print 43, so the run reaches phase AO and
#                        fails there
#   SELFTEST=coroutines  (0.2.32) the first resume inverted:
#                        `local co = coroutine.create(function()
#                        coroutine.yield(42) end) local ok, v =
#                        coroutine.resume(co) print(ok, v)` must print
#                        false<TAB>42, so the run reaches phase AP and
#                        fails there
#   SELFTEST=monitor-term (0.2.34) the monitor clear/cursor/write
#                        screen inverted: the right monitor must read
#                        `ho` instead of `hi`, so the run reaches
#                        phase AR and fails there
#   SELFTEST=monitor-redirect (0.2.35) the wrapped-monitor redirect
#                        inverted: the right monitor must read `ho`
#                        instead of the redirected print's `hi`, so
#                        the run reaches phase AS and fails there
#   SELFTEST=peripheral-find (0.2.36) the find first element inverted:
#                        the back monitor must read `ho` instead of
#                        the `t[1].write("hi")` landing, so the run
#                        reaches phase AT and fails there
#   SELFTEST=patterns    (0.2.37) the match first element inverted:
#                        `print(string.match("hello 42", "%d+"))` must
#                        print 43, so the run reaches phase AU and
#                        fails there
#   SELFTEST=coloncall   (0.2.38) the colon-match first element
#                        inverted: `print(s:match("%d+"))` must print
#                        43, so the run reaches phase AV and fails
#                        there
#   SELFTEST=callsugar   (0.2.39) the sugar colon-match first element
#                        inverted: `print(s:match "%d+")` must print
#                        43, so the run reaches phase AW and fails
#                        there
#   SELFTEST=libvalues   (0.2.40) the stored-library upper element
#                        inverted: `local s = string
#                        print(s.upper("hi"))` must print HO, so the
#                        run reaches phase AX and fails there
#   SELFTEST=libvalues2  (0.2.41) the stored-term size element
#                        inverted: `local t = term
#                        print(t.getSize())` must print 16<TAB>11, so
#                        the run reaches phase AY and fails there
#   SELFTEST=goto        (0.2.42) the forward-goto skip inverted:
#                        `goto skip print("bad") ::skip:: print("ok")`
#                        must print bad, so the run reaches phase AZ
#                        and fails there
#   SELFTEST=pcallwriteback (0.2.43) the pcall sort candidate
#                        inverted: `local t = {3, 1, 2}
#                        pcall(function() table.sort(t) end)
#                        print(t[1], t[2], t[3])` must print the
#                        unsorted 3<TAB>2<TAB>1, so the run reaches
#                        phase BA and fails there
#   SELFTEST=pcallalias (0.2.44) the pcall intermediate-local
#                        candidate inverted: `local t = {3, 1, 2}
#                        pcall(function(x) local y = x
#                        table.sort(y) end, t)
#                        print(t[1], t[2], t[3])` must print the
#                        unsorted 3<TAB>2<TAB>1, so the run reaches
#                        phase BB and fails there
#   SELFTEST=pcallcallret (0.2.45) the pcall call-return
#                        candidate inverted: `local t = {3, 1, 2}
#                        local function id(y) return y end
#                        pcall(function(x) local y = id(x)
#                        table.sort(y) end, t)
#                        print(t[1], t[2], t[3])` must print the
#                        unsorted 3<TAB>2<TAB>1, so the run reaches
#                        phase BC and fails there
#   SELFTEST=pcallnested (0.2.47) the pcall nested-call candidate
#                        inverted: `local t = {3, 1, 2}
#                        local function id(y) return y end
#                        pcall(function(x) local y = id(id(x))
#                        table.sort(y) end, t)
#                        print(t[1], t[2], t[3])` must print the
#                        unsorted 3<TAB>2<TAB>1, so the run reaches
#                        phase BE and fails there
#   SELFTEST=pcalldirect (0.2.48) the pcall direct-call candidate
#                        inverted: `local t = {3, 1, 2}
#                        local function id(y) return y end
#                        pcall(function(x) table.sort(id(x))
#                        end, t) print(t[1], t[2], t[3])` must print
#                        the unsorted 3<TAB>2<TAB>1, so the run
#                        reaches phase BF and fails there
#   SELFTEST=pcallreturn (0.2.49) the pcall-return candidate
#                        inverted: `local t = {3, 1, 2}
#                        local ok = pcall(function(x)
#                        local ok2, y = pcall(function(z)
#                        return z end, x) table.sort(y)
#                        end, t) print(t[1], t[2], t[3])` must
#                        print the unsorted 3<TAB>2<TAB>1, so
#                        the run reaches phase BG and fails there
#   SELFTEST=pcallfieldarg (0.2.50) the pcall-return field-argument
#                        candidate inverted: `local t = {3, 1, 2}
#                        local ok = pcall(function(x)
#                        local box = {v = x} local ok2, y =
#                        pcall(function(z) return z end, box.v)
#                        table.sort(y) end, t)
#                        print(t[1], t[2], t[3])` must print the
#                        unsorted 3<TAB>2<TAB>1, so the run reaches
#                        phase BH and fails there
#   SELFTEST=pcallnestedarg (0.2.51) the nested-call-argument
#                        candidate inverted: `local t = {3, 1, 2}
#                        local function id(y) return y end
#                        local ok = pcall(function(x) local ok2,
#                        y = pcall(function(z) return z end,
#                        id(x)) table.sort(y) end, t)
#                        print(t[1], t[2], t[3])` must print the
#                        unsorted 3<TAB>2<TAB>1, so the run reaches
#                        phase BI and fails there
#   SELFTEST=pcalldirectarg (0.2.52) the direct-call-argument
#                        candidate inverted: `local t = {3, 1, 2}
#                        local function id(y) return y end
#                        local ok = pcall(function(x)
#                        pcall(table.sort, id(x)) end, t)
#                        print(t[1], t[2], t[3])` must print the
#                        unsorted 3<TAB>2<TAB>1, so the run reaches
#                        phase BJ and fails there
#   SELFTEST=pcallnestedsecond (0.2.53) the nested tracked-second
#                        candidate inverted: `local function two(y)
#                        return {9}, y end local t = {3, 1, 2}
#                        local ok = pcall(function(x) local ok2 =
#                        pcall(function(a, b) table.sort(b) end,
#                        two(x)) end, t) print(ok, t[1], t[2],
#                        t[3])` must print the unsorted 3<TAB>1<TAB>2
#                        after true, so the run reaches phase BK
#                        and fails there
#   SELFTEST=pcallmethodarg (0.2.54) the method-call nested
#                        candidate inverted: `local obj = {}
#                        function obj:two(y) return {9}, y end
#                        local t = {3, 1, 2} local ok =
#                        pcall(function(x) local ok2 =
#                        pcall(function(a, b) table.sort(b) end,
#                        obj:two(x)) end, t) print(ok, t[1], t[2],
#                        t[3])` must print the unsorted 3<TAB>1<TAB>2
#                        after true, so the run reaches phase BL
#                        and fails there
#   SELFTEST=pcallcallindex (0.2.59) the call-index candidate
#                        inverted: `local function wrap(y) return
#                        {y} end local t = {3, 1, 2} local ok =
#                        pcall(function(x) pcall(table.sort,
#                        wrap(x)[1]) end, t) print(ok, t[1], t[2],
#                        t[3])` must print the unsorted 3<TAB>1<TAB>2
#                        after true, so the run reaches phase BR
#                        and fails there
#   SELFTEST=pcallpicklocals (0.2.58) the vararg pick candidate
#                        inverted: `local obj = {} function
#                        obj:pick(...) local a, b = ... return b
#                        end local t = {3, 1, 2} local ok =
#                        pcall(function(x) pcall(table.sort,
#                        obj:pick(9, x)) end, t) print(ok, t[1],
#                        t[2], t[3])` must print the unsorted
#                        3<TAB>1<TAB>2 after true, so the run
#                        reaches phase BQ and fails there
#   SELFTEST=pcallvarargdirect (0.2.57) the plain vararg direct
#                        candidate inverted: `local function
#                        idv(...) return ... end local t = {3, 1, 2}
#                        local ok = pcall(function(x)
#                        pcall(table.sort, idv(x)) end, t)
#                        print(ok, t[1], t[2], t[3])` must print
#                        the unsorted 3<TAB>1<TAB>2 after true, so
#                        the run reaches phase BO and fails there
#   SELFTEST=pcallmethodvararg (0.2.56) the vararg-method-builtin
#                        candidate inverted: `local obj = {}
#                        function obj:id(...) return ... end
#                        local t = {3, 1, 2} local ok =
#                        pcall(function(x) pcall(table.sort,
#                        obj:id(x)) end, t) print(ok, t[1], t[2],
#                        t[3])` must print the unsorted 3<TAB>1<TAB>2
#                        after true, so the run reaches phase BN
#                        and fails there
#   SELFTEST=pcallmethodbuiltin (0.2.55) the method-builtin
#                        candidate inverted: `local obj = {}
#                        function obj:id(y) return y end
#                        local t = {3, 1, 2} local ok =
#                        pcall(function(x) pcall(table.sort,
#                        obj:id(x)) end, t) print(ok, t[1], t[2],
#                        t[3])` must print the unsorted 3<TAB>1<TAB>2
#                        after true, so the run reaches phase BM
#                        and fails there
#   SELFTEST=pcallhelperfield (0.2.63) the helper-return-field
#                        candidate inverted: `local function get(b)
#                        return b.v end local t = {3, 1, 2} local ok =
#                        pcall(function(x) local box = {v = x}
#                        local y = get(box) table.sort(y) end, t)
#                        print(ok, t[1], t[2], t[3])` must print the
#                        unsorted 3<TAB>1<TAB>2 after true, so the run
#                        reaches phase BV and fails there

#   SELFTEST=pcallwholefield (0.2.64) the whole-root-return
#                        candidate inverted: `local function whole(b)
#                        return b end local t = {3, 1, 2} local ok =
#                        pcall(function(x) local box = {v = x}
#                        local y = whole(box) table.sort(y.v) end, t)
#                        print(ok, t[1], t[2], t[3])` must print the
#                        unsorted 3<TAB>1<TAB>2 after true, so the run
#                        reaches phase BW and fails there
#   SELFTEST=pcallchainreturn (0.2.65) the chain-return-field
#                        candidate inverted: `local function whole(b)
#                        return b end local function outer(b)
#                        return whole(b) end local t = {3, 1, 2}
#                        local ok = pcall(function(x) local box =
#                        {v = x} local y = outer(box) table.sort(y.v)
#                        end, t) print(ok, t[1], t[2], t[3])` must print
#                        the unsorted 3<TAB>1<TAB>2 after true, so the
#                        run reaches phase BX and fails there
#   SELFTEST=pcallcomputedkey (0.2.66) the computed-inner-key
#                        candidate inverted: `local function whole(b)
#                        return b end local t = {3, 1, 2} local ok =
#                        pcall(function(x) local box = {v = x}
#                        local y = whole(box) local k = "v"
#                        table.sort(y[k]) end, t) print(ok, t[1], t[2],
#                        t[3])` must print the unsorted 3<TAB>1<TAB>2
#                        after true, so the run reaches phase BY and
#                        fails there
#   SELFTEST=pcallmethodfield (0.2.67) the method-return-field
#                        candidate inverted: `local t = {3, 1, 2}
#                        local ok = pcall(function(x) local o = {v = x}
#                        o.get = function(self) return self.v end
#                        pcall(table.sort, o:get()) end, t)
#                        print(ok, t[1], t[2], t[3])` must print the
#                        unsorted 3<TAB>1<TAB>2 after true, so the run
#                        reaches phase BZ and fails there
#   SELFTEST=pcallmethodargfield (0.2.68) the method-argument-field
#                        candidate inverted: `local t = {3, 1, 2}
#                        local ok = pcall(function(x) local box = {v = x}
#                        local o = {} o.pass = function(self, b)
#                        return b.v end pcall(table.sort, o:pass(box))
#                        end, t) print(ok, t[1], t[2], t[3])` must print
#                        the unsorted 3<TAB>1<TAB>2 after true, so the
#                        run reaches phase CA and fails there
#   SELFTEST=pcallmethodargcomputed (0.2.69) the method-argument-field
#                        candidate with a computed key inverted:
#                        `local t = {3, 1, 2} local ok =
#                        pcall(function(x) local box = {v = x}
#                        local o = {} o.pass = function(self, b)
#                        local k = 'v' return b[k] end
#                        pcall(table.sort, o:pass(box)) end, t)
#                        print(ok, t[1], t[2], t[3])` must print the
#                        unsorted 3<TAB>1<TAB>2 after true, so the run
#                        reaches phase CB and fails there
#   SELFTEST=pcallmethodsecond (0.2.70) the method's non-first
#                        multi-return field consumed by the second
#                        parameter inverted: `local t = {3, 1, 2}
#                        local ok = pcall(function(x) local o = {v = x}
#                        o.pair = function(self) return {9}, self.v end
#                        pcall(function(a, b) table.sort(b) end,
#                        o:pair()) end, t) print(ok, t[1], t[2], t[3])`
#                        must print the unsorted 3<TAB>1<TAB>2 after
#                        true, so the run reaches phase CC and fails there
#   SELFTEST=pcallmethodargkeycall (0.2.71) the method-argument-field
#                        candidate with a call-expression key inverted:
#                        `local t={3,1,2} local ok =
#                        pcall(function(x) local bx={v=x} local o={}
#                        local p=function() return "v" end
#                        o.f=function(_,b) return b[p()] end
#                        pcall(table.sort,o:f(bx)) end,t)
#                        print(ok,t[1],t[2],t[3])` must print the
#                        unsorted 3<TAB>1<TAB>2 after true, so the run
#                        reaches phase CD and fails there
#   SELFTEST=pcallmethodcallresultreceiver (0.2.72) the method-call-
#                        result-receiver candidate inverted: `local t={3,1,2}
#                        local ok=pcall(function(x) local b={v=x} local o={}
#                        o.f=function(_,y) return y.v end local function
#                        g() return o end pcall(table.sort,g():f(b)) end,t)
#                        print(ok,t[1],t[2],t[3])` must print the unsorted
#                        3<TAB>1<TAB>2 after true, so the run reaches phase CE
#                        and fails there
#   SELFTEST=pcallmethodtrackedroot (0.2.73) the method-call-result
#                        receiver whose field sits on a tracked root
#                        inverted: `local t={3,1,2} local ok=pcall(function(x)
#                        local o=x o.v=x o.g=function(s) return s.v end local
#                        function m() return o end pcall(table.sort,m():g())
#                        end,t) print(ok,t[1],t[2],t[3])` must print the
#                        unsorted 3<TAB>1<TAB>2 after true, so the run reaches
#                        phase CF and fails there
#   SELFTEST=pcallmethodwholeroot (0.2.73 evidence) the whole-root-return
#                        candidate inverted: `local t={3,1,2} local ok =
#                        pcall(function(x) local o={v=x} o.g=function(s)
#                        return s end pcall(table.sort,o:g()) end,t)
#                        print(ok,t[1],t[2],t[3])` prints the copy-local
#                        true<TAB>3<TAB>1<TAB>2 by default (stock Lua 5.5.1
#                        agrees: the receiver is a fresh table, sorting it does
#                        not touch the protected argument); the inverted leg
#                        expects the hypothetical mint true<TAB>1<TAB>2<TAB>3,
#                        so the run reaches phase CG and fails there
#   SELFTEST=pcallmethodforwardedroot (0.2.74) the method-returned root
#                        forwarded through a call inverted: `local t={3,1,2}
#                        local ok=pcall(function(x) local o=x o.v=x local
#                        function id(y) return y end o.get=function(self)
#                        return id(self) end local function mk() return o end
#                        pcall(table.sort,mk():get()) end,t)
#                        print(ok,t[1],t[2],t[3])` must print the unsorted
#                        3<TAB>1<TAB>2 after true, so the run reaches phase CH
#                        and fails there
#   SELFTEST=pcallmethodchainedroot (0.2.75) the chained-call root
#                        inverted: `local t={3,1,2} local function d(y)return y
#                        end local k=pcall(function(x) local o=x o.v=x
#                        o.g=function(s)return s.v end local function
#                        m()return d(d(o))end pcall(table.sort,m():g())end,t)
#                        print(k,t[1],t[2],t[3])` must print the unsorted
#                        3<TAB>1<TAB>2 after true, so the run reaches phase CI
#                        and fails there
#   SELFTEST=pcallmethodnonlastreturn (0.2.76) the call in a non-last return
#                        slot inverted: `local t={3,1,2} local function
#                        d(y)return y end local k=pcall(function(x) local o=x
#                        o.v=x o.g=function(s)return s.v end local function
#                        m()return d(o),9 end pcall(table.sort,m():g())end,t)
#                        print(k,t[1],t[2],t[3])` must print the unsorted
#                        3<TAB>1<TAB>2 after true, so the run reaches phase CJ
#                        and fails there
#   SELFTEST=pcallmethodreceiverwriteback (0.2.77) the method returning its
#                        whole receiver as the protected builtin's argument
#                        inverted: `local t={3,1,2} local k=pcall(function(x)
#                        local o={3,1,2,v=x} o.g=function(s) return s end
#                        pcall(table.sort,o:g()) print(o[1],o[2],o[3]) end,t)
#                        print(k)` must print the unsorted 3|1|2 then true,
#                        so the run reaches phase CK and fails there
#   SELFTEST=pcallmethodindexreceiver (0.2.78) the indexed receiver's
#                        whole-root return inverted: `local t={3,1,2} local
#                        k=pcall(function(x) local b={o={3,1,2,v=x}}
#                        b.o.g=function(s) return s end
#                        pcall(table.sort,b.o:g()) print(b.o[1],b.o[2],b.o[3])
#                        end,t) print(k)` must print the unsorted 3|1|2 then
#                        true, so the run reaches phase CL and fails there
#   SELFTEST=pcallmethodcomputedreceiver (0.2.79) the computed-key receiver's
#                        whole-root return inverted: `local t={3,1,2} local
#                        k=pcall(function(x) local b={o={3,1,2,v=x}} local
#                        key="o" b.o.g=function(s) return s end
#                        pcall(table.sort,b[key]:g()) print(b.o[1],b.o[2],b.o[3])
#                        end,t) print(k)` must print the unsorted 3|1|2 then
#                        true, so the run reaches phase CM and fails there
#   SELFTEST=pcallmethodcomputedkey (0.2.80) the arbitrary-expression key
#                        receiver's whole-root return inverted: `local t={3,1,2}
#                        local k=pcall(function(x) local b={o={3,1,2,v=x}}
#                        b.o.g=function(s) return s end
#                        pcall(table.sort,b['o'..'']:g())
#                        print(b.o[1],b.o[2],b.o[3]) end,t) print(k)` must print
#                        the unsorted 3|1|2 then true, so the run reaches phase
#                        CN and fails there

#   SELFTEST=pcallreturncallindex (0.2.81) the pcall return-index-pick
#                        sort inverted: `table.sort(y[1])` with y the inner
#                        pcall's table return must print the unsorted
#                        true|3|1|2, so the run reaches phase CO and fails
#                        there
#
#   SELFTEST=pcallreturnfieldtracked (0.2.82) the pcall tracked-root
#                        field-argument sort inverted: `box = x; box.v = x;
#                        local ok2, z = pcall(function(w) return w end,
#                        box.v) table.sort(z)` must print the unsorted
#                        true|3|1|2, so the run reaches phase CP and fails
#                        there

#   SELFTEST=pcallreturnvararg (0.2.82, slice 89) the pcall vararg-pick
#                        field-argument sort inverted: `local function
#                        f(...) local y = ... table.sort(y) end; f(box.v)`
#                        with `box.v = x` must print the unsorted
#                        true|3|1|2, so the run reaches phase CQ and fails
#                        there
#   SELFTEST=pcallreturnchunkfield (0.2.82, slice 90) the chunk-level
#                        field-argument sort inverted: `local box={v=t}`
#                        with no outer track must print the sorted
#                        true|1|2|3 (stock Lua sorts t), so the run
#                        reaches phase CR and fails there
#   SELFTEST=pcallreturncallindextracked (0.2.82, slice 91) the pcall
#                        tracked-receiver index-pick sort inverted: with
#                        `box=x; box.v=x; local ok2,y=pcall(function(z)
#                        return {z} end, box.v)` the pick `table.sort(y[1])`
#                        must print the unsorted true|3|1|2, so the run
#                        reaches phase CS and fails there
#   SELFTEST=newindexparamfield (0.2.88, slice 98) the __index parameter-field
#                        alias inverted: `local t=setmetatable({v={}},
#                        {__index=function(p) local x=p.v return x end})
#                        t.a.b=1 print(t.v.b)` must print the pre-mint nil,
#                        so the run reaches phase CZ and fails there

#   GAME=$CONTROL_GAME   the same Nightly without the package: the first
#                  assertion (the item exists) fails, which is the differential
#                  that the ids come from this package
#
# The scenario, in The End on a stone floor (an empty level: no ambient items):
#   A  the three items exist and the three blocks place with the state asked for,
#      and `state=dancing` is refused where `state=blinking` is accepted
#   B  each computer boots its own terminal; a program loaded into the advanced
#      computer leaves the normal and command terminals unchanged (differential)
#   C  the readout names the block it read, for all three
#   D  all sixteen carried recipes craft in a crafting table with the ingredients consumed,
#      and the advanced recipe with a stone in place of a gold ingot makes nothing
#   E  each block breaks and drops one of itself (the 26.3 loot dialect)
#   F  CONTROLS: a stone block is not a computer; a powered-off computer runs
#      nothing through a load and ten ticks; powering it back on runs the program
#   H  PERIPHERALS: a computer facing north calls `peripheral.call('right', …)` on
#      the harness block beside it and prints its type, its method names, an echoed
#      string and a summed number; the same calls on a plain stone neighbour, and
#      above the computer where there is air, print `nil` (the differential)
#   M  MONITORS: the jar's own monitor blocks take the harness's place on `right`;
#      `peripheral.getType('right')` prints the exact sixteen-column-wrapped type for
#      both variants, while a plain stone neighbour on `left` still prints exactly nil
#   N  DISK DRIVE: the jar's disk drive takes the same neighbour; its type is the exact
#      wrapped `computercraft:dr|ive`, a stone neighbour is exactly nil, and
#      `peripheral.call('right','isDiskPresent')` is false empty / true at `state=full`
#      (the jar's own disk-present signal)
#   P  SPEAKER: the jar's speaker takes the same neighbour; its type is the exact
#      wrapped `computercraft:sp|eaker`, a stone neighbour is exactly nil, and
#      `peripheral.call('right','getVolume')` is the artefact's real unknown-method
#      error (there is no getVolume/setVolume in SpeakerPeripheral), never a number
#   Q  PRINTER: the jar's printer takes the same neighbour; its type is the exact
#      wrapped `computercraft:pr|inter`, a stone neighbour is exactly nil, and both
#      of the artefact's tray booleans are accepted and read back from the block state
#   R  REDSTONE RELAY: the jar's relay takes the same neighbour; its type is the exact
#      wrapped `computercraft:re|dstone_relay` (javap's own getType literal) and a plain
#      stone neighbour on `left` is exactly nil. The artefact's redstone methods take a
#      ComputerSide the shared handler is never told, so none is carried.
#   S  MODEMS: the jar's four modem blocks take the same neighbour; all report the exact
#      wrapped `computercraft:mo|dem` type (javap's literal), `isWireless` is true for both
#      wireless blocks and false for the wired modem and an attached cable, an idle cable
#      (modem=none) answers nil, and a plain stone neighbour on `left` answers exactly nil.
#   T  MODEM NETWORK (0.2.11): one computer transmits on channel 65536 from the wireless modem
#      on its right; the computer six blocks away that has the channel open shows the exact
#      `modem_message` line on its terminal, a third computer a channel away shows nothing (and
#      its terminal keeps exactly its boot lines), and the transmitter reports one receiver
#   U  MODEM CHANNELS (0.2.11): `modemopen` then `isOpen` true, `modemclose` then false, and a
#      reserved channel 0 is the artefact's own `Invalid channel number`, refused
#   V  EVENT QUEUE (0.2.12): the receiver runs `os.pullEvent('modem_message')`, suspends with
#      an empty terminal, and after `modemsend` resumes on the next tick printing exactly
#      `65536<TAB>hello`; the third computer keeps its boot lines
#   W  TABLES (0.2.13): the receiver runs `local t = {3, 4} print(t[1], #t)` and its screen
#      shows exactly `3<TAB>2`; nested indexed assignment and a table returned through
#      `peripheral.call` (the harness `echo`) read back likewise; the third computer is
#      unchanged
#   X  REDNET (0.2.14): the sender/receiver/third computers of phase T each hold a
#      persistent id (read through the screen readout, stable across a relaunch);
#      the receiver opens rednet, hosts `testsvc`, and suspends at `rednet.receive()`;
#      the sender opens rednet, prints `os.getComputerID()`, finds the receiver in
#      `rednet.lookup('testsvc')` (a table) and by hostname, and `rednet.send` delivers
#      so the receiver prints exactly `<senderId><TAB>hello` while the third, also
#      receiving, stays silent; a broadcast then reaches the third; close/isOpen
#      read back false
#   Y  timers: os.startTimer/os.cancelTimer + the timer event, a cancelled timer that
#      never fires (a sentinel timer bounds the wait), timed rednet.receive answering
#      nil and timed rednet.lookup answering empty/nil at their timeouts, and
#      os.setAlarm + the alarm event
#   Z  FUNCTIONS (0.2.16): `local function twice(x) return x * 2 end print(twice(21))`
#      prints exactly `42`, and a closure counter prints exactly `1<TAB>2` across
#      two calls in one program run; the third computer is unchanged
#   AA BREAK (0.2.17): `for i = 1, 10 do if i == 4 then break end print(i) end`
#      prints exactly `1|2|3` (one terminal line per iteration), a `while` break
#      prints `1|2`, a nested break exits only the inner loop, and a break inside
#      a function called from a loop is refused (`<break> outside loop`); the
#      third computer is unchanged
#   AB REPEAT (0.2.18): `local n = 0 repeat n = n + 1 print(n) until n == 3`
#      prints exactly `1|2|3`; a local declared in the body drives `until`
#      likewise; a break on the second pass prints exactly `1` and never
#      evaluates a condition that would error if it ran; the third computer
#      is unchanged
#   AC MULTIPLE ASSIGNMENT (0.2.19): `local a, b = 1, 2 a, b = b, a print(a, b)`
#      prints exactly `2<TAB>1` (every RHS value is evaluated before any
#      target is written); fewer RHS values pad with nil (`9<TAB>nil`), extra
#      RHS values are discarded (`7<TAB>8`), and table-index targets swap
#      likewise (`2<TAB>1`); the third computer is unchanged
#   AE VARARGS (0.2.21): `local function f(...) return ... end local a, b = f(1, 2)
#      print(a, b)` prints exactly `1<TAB>2`; `print(...)` forwards the pack,
#      a single target truncates it to `1`, a non-last `...` contributes one
#      value (`1<TAB>3`), zero varargs pad with nil (`nil<TAB>nil`), and
#      `g(a, ...)` binds the named argument before the pack (`9<TAB>1<TAB>2`);
#      the third computer is unchanged
#   AF PCALL/ERROR (0.2.22): `local ok, e = pcall(function() error("boom") end)
#      print(ok, e)` prints exactly `false<TAB>boom`; a successful pcall prints
#      `true<TAB>2`, and multiple returns through pcall print `true<TAB>1<TAB>2`;
#      an uncaught `error("boom")` still stops its program with the usual
#      `error: line 1: boom` line; the third computer is unchanged
#   AG LITERALS (0.2.23): `print([[hi]], 0xff, "\065\066")` prints exactly
#      `hi<TAB>255<TAB>AB`; a levelled long string `print([==[a]]b]==])`
#      prints exactly `a]]b` (the `]]` inside does not close level 2), and a
#      hex float `print(0x1.8p1, 0XFF)` prints exactly `3<TAB>255`; the third
#      computer is unchanged
#   AH GENERIC FOR (0.2.24): `for k, v in pairs({a = 1}) do print(k, v) end`
#      prints exactly `a<TAB>1`; `for i, v in ipairs({10, 20}) do print(i, v) end`
#      prints exactly `1<TAB>10|2<TAB>20`; a custom iterator function with an
#      explicit state and control prints exactly `1<TAB>v1|2<TAB>v2`; the
#      third computer is unchanged
#   AI METAMETHODS (0.2.25): `local t = setmetatable({}, {__index =
#      function(_, k) return k end}) print(t.x)` prints exactly `x`; an
#      __add metamethod on two tables prints exactly `7` (the left
#      operand's metamethod answers), and a callable table prints exactly
#      `42`; the third computer is unchanged
#   AJ STRINGS (0.2.26): `print(string.upper("hi"), string.sub("hello",
#      2, 3))` prints exactly `HI<TAB>el`;
#      `print(string.format("%s=%05d", "n", 42), string.len("hello"),
#      string.rep("ab", 2))` prints exactly `n=00042<TAB>5<TAB>abab`; and
#      `print(string.find("hello", "ll"))` prints exactly `3<TAB>4`
#      (0.2.37 answers it; at 0.2.26 it stopped with the recorded
#      `blocked(pattern-engine)` error); the third computer is unchanged
#   AK TABLE LIBRARY (0.2.27): `local t = {3, 1, 2} table.sort(t)
#      print(t[1], t[2], t[3])` prints exactly `1<TAB>2<TAB>3`; an
#      insert/remove/concat sequence prints exactly `3<TAB>1-9-2`; the
#      third computer is unchanged
#   AL MATH LIBRARY (0.2.28): `print(math.floor(3.7), math.max(1, 9, 4))`
#      prints exactly `3<TAB>9`; a ceil/abs/min sequence prints exactly
#      `1<TAB>9<TAB>2`; a seeded random sequence prints exactly
#      `55<TAB>78`; the third computer is unchanged
#   AM OPERATORS (0.2.29): `print(-5 % 3, -7 // 2)` prints exactly
#      `1<TAB>-4`; a zero-divisor sequence prints exactly
#      `nan<TAB>inf`; the third computer is unchanged
#   AN OS LIBRARY (0.2.30): `local a = os.clock() local b = os.clock()
#      print(b >= a)` prints exactly `true`; os.version prints
#      `CraftOS 1.9`; a set label reads back `osprobe` (and through its
#      alias after a reload); the ingame time/day/epoch comparisons print
#      `true<TAB>true<TAB>true`; os.queueEvent delivers `osprobe<TAB>42`
#      to a later pull and os.pullEventRaw delivers `rawprobe<TAB>7`;
#      os.sleep prints `before|after`; os.shutdown prints only
#      `shutting` and powers the computer off, os.reboot keeps the
#      sender's screen at `booting`; the third computer is unchanged
#   AO METAMETHODS2 (0.2.31): `local t = setmetatable({}, {__len =
#      function() return 42 end}) print(#t)` prints exactly `42`;
#      __unm prints `7`; __concat answers `L<TAB>R` left then right; a
#      shared __lt metatable answers <, > and the <=/>= fallback, a
#      shared __eq answers == and ~=;
#      __tostring answers `TS` through tostring() and print;
#      rawget/rawset/rawlen bypass __index/__len (`30<TAB>30|3<TAB>42`);
#      __newindex stores through a proxy table (`9<TAB>nil`) and through
#      the canonical rawset idiom (`9`); table.sort orders through a
#      shared __lt (`1<TAB>2<TAB>3`); the third computer is unchanged
#   G  a computer placed by hand from two yaws faces the player (the block moment)
set -euo pipefail

CLONE=/home/adlf/Desktop/all_the_mods_10_rust_rewrite
PORT=$CLONE/ports/computercraft
CTL=${CTL:-$CLONE/ports/_shared/bin/horizon-ee172b7/horizon-ctl}
# The launcher-built game; there is no per-port `horizon.py build` any more.
GAME=${GAME:-}
RES=${RES:-${HORIZON_RES:-/home/adlf/Desktop/horizon/.local/horizon-client/26.4.1}}
SOCK=${SOCK:-/tmp/opencode/computercraft-e2e.sock}
SELFTEST=${SELFTEST:-0}
WORLD=${WORLD:-CCE2E}
NORMAL=computercraft:computer_normal
ADVANCED=computercraft:computer_advanced
COMMAND=computercraft:computer_command
# The port's peripheral probe (slice 3): the block that answers `computercraft:peripheral`.
HARNESS=computercraft:peripheral_harness
# The jar's own answering peripherals (slice 4).
MONITOR_NORMAL=computercraft:monitor_normal
MONITOR_ADVANCED=computercraft:monitor_advanced
# The jar's disk drive and its floppy (slice 5).
DRIVE=computercraft:disk_drive
DISK=computercraft:disk
# The jar's speaker (slice 6).
SPEAKER=computercraft:speaker
# The jar's printer (slice 8).
PRINTER=computercraft:printer
# The jar's redstone relay (slice 9).
RELAY=computercraft:redstone_relay
# The jar's four modem blocks and the wired-modem item (slice 10).
MODEM_WIRELESS_NORMAL=computercraft:wireless_modem_normal
MODEM_WIRELESS_ADVANCED=computercraft:wireless_modem_advanced
MODEM_WIRED_FULL=computercraft:wired_modem_full
CABLE=computercraft:cable
WIRED_MODEM=computercraft:wired_modem
# The arena: the End's void, far from the central island (a fill at 0,0 lands inside it).
X0=200
FLOOR=$((X0 - 4))
X=$X0; Y=101; Z=0       # the normal computer
AX=203; AZ=0            # the advanced computer
CX=206; CZ=0            # the command computer
SX=209; SZ=0            # a stone block, the "no computer here" control
TABLE_X=200; TABLE_Z=4  # the crafting table
LOT_X=197; LOT_Z=0      # where a block is placed, broken and counted
LOT_PX=196              # where the player stands to break it

[ -x "$CTL" ] || { echo "missing horizon-ctl: $CTL" >&2; exit 1; }
[ -n "$GAME" ] || {
    echo "missing GAME: the SDK-format mod is compiled into the game by the launcher;" >&2
    echo "  ports/tools/launcher-game.sh build computercraft" >&2
    echo "  eval \"\$(ports/tools/launcher-game.sh env computercraft)\"; bash tools/e2e.sh" >&2
    exit 1
}
[ -x "$GAME" ] || { echo "missing horizon-client: $GAME" >&2; exit 1; }
[ -d "$RES/assets" ] || { echo "missing prepared resources: $RES" >&2; exit 1; }
command -v jq >/dev/null || { echo "missing jq (every assertion parses a ctl reply)" >&2; exit 1; }

# The game's scratch home. `launcher-game.sh env` exports `E2E_TMP` (under ~/.cache, never the
# 7.5 GB `/tmp` tmpfs, which filled mid-run on 2026-11-21 and made the game exit 3 with "No space
# left on device" before its socket); otherwise the campaign's usual `/tmp/opencode`.
SCRATCH_BASE=${E2E_TMP:-/tmp/opencode}
mkdir -p "$SCRATCH_BASE"
SCRATCH=$(mktemp -d "$SCRATCH_BASE/computercraft-home.XXXXXX")
# Owner ruling 2026-12-19: an in-game e2e captures at least one frame in the
# same default leg. The hosted workflow exports SHOT_DIR=$PWD/e2e-shots so the
# `e2e-shots-<runid>` artifact carries it; a local run keeps it beside the
# scratch home.
SHOT_DIR=${SHOT_DIR:-$SCRATCH/shots}
mkdir -p "$SHOT_DIR"
export HORIZON_HOME=$SCRATCH/game
export HORIZON_LAUNCHER_HOME=$SCRATCH/launcher
export XDG_DATA_HOME=$SCRATCH/data
export XDG_CONFIG_HOME=$SCRATCH/config
export HORIZON_NO_AUDIO=1
mkdir -p "$(dirname "$SOCK")" "$SCRATCH/config"
rm -f "$SOCK"
# The game folder is the working directory: keep saves/options out of the port.
cd "$SCRATCH"

ctl() { "$CTL" --socket "$SOCK" "$@"; }
fail() { echo "FAIL: $*" >&2; ctl logs --lines 40 >&2 || true; echo "FAIL: $*" >&2; exit 1; }

cleanup() {
    local status=$?
    ctl quit >/dev/null 2>&1 || true
    sleep 1
    rm -rf "$SCRATCH" 2>/dev/null || true
    # Last line of every run: `check-e2e-logs.py` reads it as the verdict.
    echo "EXIT:$status"
}
trap cleanup EXIT

launch() {
    local world=${1:-$WORLD} game=${2:-$GAME}
    rm -f "$SOCK"
    # No --dev-mod: the blocks, their block entity, the tick, the screen and the
    # commands are all compiled in from the one `.hmod`. `--offscreen`, not
    # `--headless`: the recipe phase opens a crafting-table menu and clicks its
    # slots, and a headless client never opens a screen.
    "$CTL" --socket "$SOCK" launch --game "$game" --world "$world" --seed 20261104 \
        --creative --offscreen --wait --resources "$RES" >"$SCRATCH/game-console.log" 2>&1
    ctl wait-ready 120 >/dev/null
    ctl wait 20 >/dev/null
    # Teleport first so the chunks the fills touch are loaded: a player over the void falls.
    ctl command "execute in minecraft:the_end run tp @s $X0.5 104 0.5" >/dev/null
    local loaded=false
    for _ in $(seq 1 60); do
        ctl wait 5 >/dev/null
        if [ "$(ctl block "$X0" 100 0 | jq -r '.loaded // false')" = true ]             || [ "$(ctl block "$X0" 100 0 | jq -r '.name // empty')" = "minecraft:end_stone" ]; then
            loaded=true
            break
        fi
    done
    ctl command "execute in minecraft:the_end run fill $FLOOR 100 -8 $((X0 + 14)) 100 8 minecraft:stone" >/dev/null
    ctl wait 6 >/dev/null
    ctl command "execute in minecraft:the_end run fill $FLOOR 101 -8 $((X0 + 14)) 108 8 minecraft:air" >/dev/null
    ctl wait 6 >/dev/null
    ctl command "execute in minecraft:the_end run tp @s $X0.5 101 0.5" >/dev/null
    ctl wait 10 >/dev/null
    ctl command "execute in minecraft:the_end run kill @e[type=!player]" >/dev/null 2>&1 || true
    ctl wait 5 >/dev/null
    floor=$(block_state "$X0" 100 0)
    [ "$floor" = "minecraft:stone" ] || fail "the arena floor is not stone (got '$floor')"
    echo "  arena: stone floor at y=100, computers at y=$Y, loaded=$loaded"
}

# The terminal the server keeps, as the port's command reports it.
screen() { # screen X Z — the computers all sit at $Y
    ctl chat "/computercraft screen $1 $Y $2" >/dev/null
    ctl wait 2 >/dev/null
    ctl messages 4 | jq -r '.chat[0]'
}
screen_lines() { screen "$@" | jq -r '.lines | join("|")'; }
screen_field() { local field=$1; shift; screen "$@" | jq -r ".$field"; }
# `ctl block` answers `block` (the name) and `state` (name plus properties).
block_state() { ctl block "$1" "$2" "$3" | jq -r '.state // .name // "unknown"'; }
# A command's own answer (the reply the mod gives through `Commands::feedback`).
reply() {
    ctl chat "$1" >/dev/null
    ctl wait 2 >/dev/null
    ctl messages 4 | jq -r '.chat[0]'
}
# The newest N chat lines joined into one string: a vanilla command's refusal is two lines (the
# message, then a pointer to the bad argument), and `messages` answers newest first.
reply_lines() { # reply_lines N command
    ctl chat "$2" >/dev/null
    ctl wait 2 >/dev/null
    ctl messages 8 | jq -r --argjson n "$1" '.chat[0:$n] | join(" | ")'
}
load_program() { # load_program X Z program
    ctl chat "/computercraft load $1 $Y $2 $3" >/dev/null
    ctl wait 4 >/dev/null
}
# The dispatch's own command shape: load and run a program in one usage (`run <pos> <program>`).
run_program() { # run_program X Z program
    ctl chat "/computercraft run $1 $Y $2 $3" >/dev/null
    ctl wait 4 >/dev/null
}
expect_lines() { # expect_lines X Z expected what
    local x=$1 z=$2 expected=$3 what=$4 got
    got=$(screen_lines "$x" "$z")
    [ "$got" = "$expected" ] || fail "$what: expected [$expected], got [$got] ($(screen "$x" "$z"))"
    echo "  $what: $got"
}
# Place one computer of `block` at x/z, facing south, and read the state back.
place_computer() { # place_computer BLOCK X Z
    local block=$1 x=$2 z=$3 placed
    ctl give "$block" 1 >/dev/null || fail "the package did not provide $block"
    ctl command "execute in minecraft:the_end run setblock $x $Y $z ${block}[facing=south,state=off]" >/dev/null \
        || fail "cannot place $block"
    ctl wait 4 >/dev/null
    placed=$(block_state "$x" "$Y" "$z")
    case "$placed" in
        "$block[facing=south,state=on]"|"$block[facing=south,state=off]") echo "  placed $block: $placed" ;;
        *) fail "$block did not place (got $placed)" ;;
    esac
}
item_count() { ctl inventory | jq -r --arg b "$1" '.counts[$b] // 0'; }

echo "== the package under test =="
[ -f "$PORT/computercraft.hmod" ] || fail "missing package: $PORT/computercraft.hmod"
echo "  $(cd "$PORT" && sha256sum computercraft.hmod)"
echo "  $(stat -c '%s bytes' "$PORT/computercraft.hmod"), $(grep -m1 '^version' "$PORT/horizon-mod.toml")"
echo "  game: $GAME ($(sha256sum "$GAME" | cut -d' ' -f1))"

echo "== launch (creative, The End arena, one SDK package, offscreen) =="
launch

echo "== A: the three computers exist and place; the state enum is the jar's =="
ctl command "clear @s" >/dev/null
place_computer "$NORMAL" "$X" "$Z"
place_computer "$ADVANCED" "$AX" "$AZ"
place_computer "$COMMAND" "$CX" "$CZ"
# The blockstate's `state` enum: `blinking` is a value, `dancing` is not. Both writes go
# through the same command, so the acceptance and the refusal are a differential — and both
# answers are the game's own parsed reply, not the presence or absence of an error.
ok_reply=$(reply "/setblock $SX $Y $SZ ${NORMAL}[facing=south,state=blinking]")
case "$ok_reply" in
    "Changed the block"*) echo "  state=blinking accepted: $ok_reply" ;;
    *) fail "state=blinking was refused on $NORMAL: $ok_reply" ;;
esac
bad_reply=$(reply_lines 2 "/setblock $SX $Y $SZ ${NORMAL}[facing=south,state=dancing]")
case "$bad_reply" in
    *"does not accept 'dancing'"*) echo "  state=dancing refused: $bad_reply" ;;
    *) fail "state=dancing was not refused, so the state property is not the jar's: $bad_reply" ;;
esac
ctl command "execute in minecraft:the_end run setblock $SX $Y $SZ minecraft:air" >/dev/null

echo "== B: each computer boots its own terminal =="
expect_lines "$X" "$Z" "CraftOS 1.9|no ROM: see|/computercraft" "normal boot terminal"
expect_lines "$AX" "$AZ" "CraftOS 1.9|no ROM: see|/computercraft" "advanced boot terminal"
expect_lines "$CX" "$CZ" "CraftOS 1.9|no ROM: see|/computercraft" "command boot terminal"
for pair in "$X:$Z" "$AX:$AZ" "$CX:$CZ"; do
    [ "$(screen_field running "${pair%%:*}" "${pair##*:}")" = "true" ] \
        || fail "the computer at ${pair%%:*},${pair##*:} did not report that it ran"
done
if [ "$SELFTEST" = 3 ]; then
    echo "  selftest 3: asserting the advanced computer's terminal is 'selftest' (must FAIL)"
    expect_lines "$AX" "$AZ" "selftest" "selftest advanced terminal"
fi

echo "== B2: a program runs on one computer only (differential) =="
load_program "$AX" "$AZ" 'print(2+2)'
expect_lines "$AX" "$AZ" "4" "advanced after its own program"
expect_lines "$X" "$Z" "CraftOS 1.9|no ROM: see|/computercraft" "normal unchanged by the advanced load"
expect_lines "$CX" "$CZ" "CraftOS 1.9|no ROM: see|/computercraft" "command unchanged by the advanced load"

echo "== C: the readout names the block it read =="
readout_check() { # readout_check BLOCK X Z
    local block=$1 x=$2 z=$3 got
    got=$(screen_field block "$x" "$z")
    [ "$got" = "$block" ] || fail "the readout at $x,$z names '$got', expected '$block'"
    echo "  readout at $x,$z names $got"
}
readout_check "$NORMAL" "$X" "$Z"
readout_check "$ADVANCED" "$AX" "$AZ"
readout_check "$COMMAND" "$CX" "$CZ"
# And the address is the one asked for, not a neighbour's.
[ "$(screen "$AX" "$AZ" | jq -c '.pos')" = "[$AX,$Y,$AZ]" ] || fail "the advanced readout names another position"

echo "== D: all nine carried recipes craft, and a wrong ingredient makes nothing =="
python3 "$PORT/tools/craft_family.py" "$SOCK" "$CTL" "$TABLE_X" "$Y" "$TABLE_Z" \
    || fail "the recipe phase failed"
echo "  recipes PASS"

echo "== E: each block drops one of itself (the 26.3 loot dialect) =="
loot_leg() { # loot_leg BLOCK [STATE] -> sets DROPPED
    local block=$1 state=${2-[facing=north,state=off]} placed
    ctl command "execute in minecraft:the_end run tp @s $LOT_PX.5 $Y 0.5" >/dev/null
    ctl command "clear @s" >/dev/null
    ctl command "gamemode survival" >/dev/null
    ctl wait 4 >/dev/null
    ctl command "execute in minecraft:the_end run setblock $LOT_X $Y $LOT_Z ${block}${state}" >/dev/null
    ctl wait 4 >/dev/null
    placed=$(block_state "$LOT_X" "$Y" "$LOT_Z")
    case "$placed" in
        "$block$state"|"$block[facing=north,state=on]"|"$block[facing=north,state=blinking]") ;;
        *) fail "the drop-test $block did not place (got $placed)" ;;
    esac
    ctl break "$LOT_X" "$Y" "$LOT_Z" >/dev/null
    ctl wait 30 >/dev/null
    [ "$(block_state "$LOT_X" "$Y" "$LOT_Z")" = "minecraft:air" ] \
        || fail "the $block at $LOT_X,$Y,$LOT_Z did not break"
    # The drop may still be lying there or already picked up: count both, and demand exactly one.
    on_ground=$(ctl entities 8 item \
        | jq --arg b "$block" '[.entities[] | select(.kind == "item" and .item.item == $b) | .item.count] | add // 0')
    held=$(item_count "$block")
    DROPPED=$((on_ground + held))
    echo "  $block: broke; $on_ground on the ground, $held picked up"
}
for block in "$NORMAL" "$ADVANCED" "$COMMAND" "$HARNESS" "$MONITOR_NORMAL" "$MONITOR_ADVANCED" "$DRIVE" "$SPEAKER" "$PRINTER" "$RELAY" "$MODEM_WIRELESS_NORMAL" "$MODEM_WIRELESS_ADVANCED" "$MODEM_WIRED_FULL" "$CABLE"; do
    case "$block" in
        "$HARNESS") loot_leg "$block" "" ;;
        "$MONITOR_NORMAL"|"$MONITOR_ADVANCED") loot_leg "$block" "[facing=north,state=none]" ;;
        "$DRIVE") loot_leg "$block" "[facing=north,state=empty]" ;;
        "$SPEAKER") loot_leg "$block" "[facing=north]" ;;
        "$PRINTER") loot_leg "$block" "[bottom=false,facing=north,top=false]" ;;
        "$RELAY") loot_leg "$block" "[facing=north]" ;;
        "$MODEM_WIRELESS_NORMAL"|"$MODEM_WIRELESS_ADVANCED") loot_leg "$block" "[facing=north,on=false]" ;;
        "$MODEM_WIRED_FULL") loot_leg "$block" "[modem=false,peripheral=false]" ;;
        "$CABLE") loot_leg "$block" "[cable=true,modem=none]" ;;
        *) loot_leg "$block" ;;
    esac
    [ "$DROPPED" = 1 ] \
        || fail "mining $block dropped $DROPPED of itself, expected the one its 26.3 loot table names"
done
ctl command "gamemode creative" >/dev/null

echo "== F: controls =="
ctl command "execute in minecraft:the_end run setblock $SX $Y $SZ minecraft:stone" >/dev/null
ctl wait 2 >/dev/null
answer=$(reply_lines 2 "/computercraft screen $SX $Y $SZ")
case "$answer" in
    "No computer at"*) echo "  a stone block answers: $answer" ;;
    *) fail "a stone block answered the screen command: $answer" ;;
esac
# The monitors this slice registers are now real items; an id the jar has but this port does
# not register is still refused (the same differential, moved off the newly ported family).
for block in "$MONITOR_NORMAL" "$MONITOR_ADVANCED" "$DRIVE" "$DISK" "$SPEAKER" "$PRINTER" "$RELAY" "$MODEM_WIRELESS_NORMAL" "$MODEM_WIRELESS_ADVANCED" "$MODEM_WIRED_FULL" "$CABLE" "$WIRED_MODEM"; do
    ctl give "$block" 1 >/dev/null || fail "the package did not provide $block"
done
if ctl give computercraft:lectern 1 >/dev/null 2>&1; then
    fail "the game accepted computercraft:lectern, which this port does not register"
fi
ctl command "clear @s" >/dev/null
echo "  both monitors, the drive, the floppy, the speaker, the printer and the relay exist; an unregistered jar id is refused"

echo "== F2: a powered-off computer runs nothing, and power-on runs the loaded program =="
ctl chat "/computercraft power $CX $Y $CZ off" >/dev/null
ctl wait 4 >/dev/null
[ "$(screen_field powered "$CX" "$CZ")" = "false" ] || fail "the command computer is not powered off"
[ "$(screen_lines "$CX" "$CZ")" = "" ] || fail "powering off left a terminal: $(screen_lines "$CX" "$CZ")"
load_program "$CX" "$CZ" 'print("broken")'
expect_lines "$CX" "$CZ" "" "the powered-off computer printed nothing"
ctl wait 10 >/dev/null
expect_lines "$CX" "$CZ" "" "still nothing ten ticks later"
ctl chat "/computercraft power $CX $Y $CZ on" >/dev/null
ctl wait 6 >/dev/null
expect_lines "$CX" "$CZ" "broken" "the loaded program ran after power-on"

echo "== H: the peripheral surface (a placed computer asks its neighbours) =="
# A computer facing north: its screen faces north, so looking out of it the computer's *right*
# — the name the program passes — is the east neighbour.
ctl command "execute in minecraft:the_end run setblock $X $Y $Z ${NORMAL}[facing=north,state=off]" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((X + 1)) $Y $Z $HARNESS" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((X - 1)) $Y $Z minecraft:stone" >/dev/null
ctl command "execute in minecraft:the_end run setblock $X $((Y + 1)) $Z minecraft:air" >/dev/null
ctl wait 6 >/dev/null
[ "$(block_state "$((X + 1))" "$Y" "$Z")" = "$HARNESS" ] \
    || fail "the harness block did not place at the computer's right (got '$(block_state "$((X + 1))" "$Y" "$Z")')"
[ "$(block_state "$((X - 1))" "$Y" "$Z")" = "minecraft:stone" ] \
    || fail "the stone control did not place at the computer's left (got '$(block_state "$((X - 1))" "$Y" "$Z")')"
echo "  neighbours: $HARNESS at right, minecraft:stone at left, air at top"

# The brief's own command: `peripheral.call('right', 'getType')` printed. The terminal is 16
# columns wide, so the type name wraps at its width (the port's one-block screen, not a monitor).
p1_expected="computercraft:ha|rness"
if [ "$SELFTEST" = "peripheral" ]; then
    echo "  selftest peripheral: asserting the harness side answers nil (must FAIL)"
    p1_expected="nil"
fi
load_program "$X" "$Z" "print(peripheral.call('right','getType'))"
expect_lines "$X" "$Z" "$p1_expected" "peripheral.call('right','getType')"

# 0.2.13: `getNames` now answers the table upstream answers, so the names are
# read by index (before tables, the same line arrived as one tab-joined string).
load_program "$X" "$Z" "local n = peripheral.getNames('right') print(n[1], n[2])"
expect_lines "$X" "$Z" $'add\techo' "peripheral.getNames('right') as a table"

# Values cross in both directions: a string out and back, and two numbers summed.
load_program "$X" "$Z" "print(peripheral.call('right','echo','hi'))"
expect_lines "$X" "$Z" "hi" "echo round-trips a string"
load_program "$X" "$Z" "print(peripheral.call('right','add',2,3))"
expect_lines "$X" "$Z" "5" "add sums two numbers"

# The differential: the left neighbour is a plain stone block, and it answers nothing. A call
# that answered `nil` because the side was empty would not prove the lookup read a block, so the
# stone is asserted to be there first (above) and read back again here.
load_program "$X" "$Z" "print(peripheral.call('left','getType'))"
expect_lines "$X" "$Z" "nil" "call on a stone neighbour"
load_program "$X" "$Z" "print(peripheral.getType('left'), peripheral.getNames('left'))"
expect_lines "$X" "$Z" $'nil\tnil' "getType and getNames on a stone neighbour"
# And a side that reaches air: the block above the computer is air, and answers nothing either,
# so the nil above is about the *block* that answers, not about the side's existence.
load_program "$X" "$Z" "print(peripheral.call('top','echo','x'))"
expect_lines "$X" "$Z" "nil" "call on the air above the computer"
# A method the harness does not have is the program's error, not a silent nil.
load_program "$X" "$Z" "print(peripheral.call('right','explode'))"
expect_lines "$X" "$Z" "error: line 1: a|ttempt to call a| nil value (meth|od 'explode' of |computercraft:ha|rness)" \
    "an unknown method is an error"

echo "== M: the jar's monitors answer the same peripheral key (the answering half) =="
# The artefact's `rom/help/monitors.txt` gives BOTH variants one type; the port namespaces it
# `computercraft:monitor`. The one-block terminal is 16 columns, so the 21-character answer is
# exactly two lines (the same wrap the harness type takes). This is the exact parsed assertion,
# not a substring: a type that was renamed, unwrapped or prefixed would fail it.
MONITOR_EXPECTED="computercraft:mo|nitor"
if [ "$SELFTEST" = "peripheral-api" ]; then
    echo "  selftest peripheral-api: asserting the monitor side answers nil (must FAIL)"
    MONITOR_EXPECTED="nil"
fi
for monitor in "$MONITOR_NORMAL" "$MONITOR_ADVANCED"; do
    ctl command "execute in minecraft:the_end run setblock $((X + 1)) $Y $Z ${monitor}[facing=west,state=none]" >/dev/null
    ctl wait 4 >/dev/null
    got_state=$(block_state "$((X + 1))" "$Y" "$Z")
    [ "$got_state" = "${monitor}[facing=west,state=none]" ] \
        || fail "$monitor did not place at the computer's right (got '$got_state')"
    load_program "$X" "$Z" "print(peripheral.getType('right'))"
    expect_lines "$X" "$Z" "$MONITOR_EXPECTED" "getType('right') on $monitor"
    echo "  $monitor answers the exact sixteen-column-wrapped type ($MONITOR_EXPECTED)"
done
# The differential: a plain stone neighbour on the left is asserted to be there first, so the
# `nil` cannot come from an empty side. Both variants have been asked by now.
[ "$(block_state "$((X - 1))" "$Y" "$Z")" = "minecraft:stone" ] \
    || fail "the stone control did not stay at the computer's left"
load_program "$X" "$Z" "print(peripheral.getType('left'))"
expect_lines "$X" "$Z" "nil" "getType on a stone neighbour beside a monitor"

echo "== N: the jar's disk drive answers the key with its presence method =="
# The drive takes the same right-hand neighbour. The artefact's `state` property is upstream's
# disk-present signal (`empty`/`full`/`invalid`), so the provider reads the neighbour's own state:
# flipping it is what "inserting a floppy" means here, and each program run re-asks the key.
ctl command "execute in minecraft:the_end run setblock $((X + 1)) $Y $Z ${DRIVE}[facing=north,state=empty]" >/dev/null
ctl wait 4 >/dev/null
got_state=$(block_state "$((X + 1))" "$Y" "$Z")
[ "$got_state" = "${DRIVE}[facing=north,state=empty]" ] \
    || fail "$DRIVE did not place at the computer's right (got '$got_state')"
DRIVE_EXPECTED="computercraft:dr|ive"
if [ "$SELFTEST" = "disk-drive" ]; then
    echo "  selftest disk-drive: asserting the drive side answers nil (must FAIL)"
    DRIVE_EXPECTED="nil"
fi
load_program "$X" "$Z" "print(peripheral.getType('right'))"
expect_lines "$X" "$Z" "$DRIVE_EXPECTED" "getType('right') on $DRIVE"
echo "  $DRIVE answers the exact sixteen-column-wrapped type ($DRIVE_EXPECTED)"
# The differential: the stone neighbour on `left` is asserted to be there before the call, so the
# nil cannot come from an empty side.
[ "$(block_state "$((X - 1))" "$Y" "$Z")" = "minecraft:stone" ] \
    || fail "the stone control did not stay at the computer's left"
load_program "$X" "$Z" "print(peripheral.getType('left'))"
expect_lines "$X" "$Z" "nil" "getType on a stone neighbour beside a drive"
# The artefact's presence method, read through peripheral.call: false empty, true once a floppy is
# inserted (the jar's own `state=full`). This is the fail-capable proof of the drive's method.
load_program "$X" "$Z" "print(peripheral.call('right','isDiskPresent'))"
expect_lines "$X" "$Z" "false" "isDiskPresent with no floppy"
ctl command "execute in minecraft:the_end run setblock $((X + 1)) $Y $Z ${DRIVE}[facing=north,state=full]" >/dev/null
ctl wait 4 >/dev/null
[ "$(block_state "$((X + 1))" "$Y" "$Z")" = "${DRIVE}[facing=north,state=full]" ] \
    || fail "the floppy did not go in: $DRIVE is not at state=full"
load_program "$X" "$Z" "print(peripheral.call('right','isDiskPresent'))"
expect_lines "$X" "$Z" "true" "isDiskPresent after a floppy is inserted"
echo "  $DRIVE: isDiskPresent false empty, true at state=full"

echo "== P: the jar's speaker answers the key with only the artefact's getType =="
# The artefact's blockstate carries only `facing`, so the provider needs no world read: it hands the
# pure Speaker, whose one answer is its type. Its sound methods are blocked(lua-disk-media), and
# getVolume/setVolume are not artefact methods at all (SpeakerPeripheral.class, javap).
ctl command "execute in minecraft:the_end run setblock $((X + 1)) $Y $Z ${SPEAKER}[facing=north]" >/dev/null
ctl wait 4 >/dev/null
got_state=$(block_state "$((X + 1))" "$Y" "$Z")
[ "$got_state" = "${SPEAKER}[facing=north]" ] \
    || fail "$SPEAKER did not place at the computer's right (got '$got_state')"
SPEAKER_EXPECTED="computercraft:sp|eaker"
if [ "$SELFTEST" = "speaker" ]; then
    echo "  selftest speaker: asserting the speaker side answers nil (must FAIL)"
    SPEAKER_EXPECTED="nil"
fi
run_program "$X" "$Z" "print(peripheral.getType('right'))"
expect_lines "$X" "$Z" "$SPEAKER_EXPECTED" "getType('right') on $SPEAKER"
echo "  $SPEAKER answers the exact sixteen-column-wrapped type ($SPEAKER_EXPECTED)"
# The differential: the plain stone neighbour on `left` is asserted to be there before the call, so
# the nil cannot come from an empty side.
[ "$(block_state "$((X - 1))" "$Y" "$Z")" = "minecraft:stone" ] \
    || fail "the stone control did not stay at the computer's left"
run_program "$X" "$Z" "print(peripheral.getType('left'))"
expect_lines "$X" "$Z" "nil" "getType on a stone neighbour beside a speaker"
# The artefact has no getVolume method (javap: SpeakerPeripheral exposes getType, playNote,
# playSound, playAudio, stop). The call must be the program's unknown-method error, wrapped at the
# computer's 16-column terminal, never a number as the superseded 0.2.6 package reported.
run_program "$X" "$Z" "print(peripheral.call('right','getVolume'))"
expect_lines "$X" "$Z" \
    "error: line 1: a|ttempt to call a| nil value (meth|od 'getVolume' o|f computercraft:|speaker)" \
    "getVolume is an unknown method on $SPEAKER"
echo "  $SPEAKER: getVolume is an unknown-method error, not a number"

echo "== Q: the jar's printer answers the key with only the artefact's getType =="
# The artefact's blockstate carries `facing` x `top` x `bottom`, so the provider needs no world
# read: it hands the pure Printer, whose one answer is its type. Every ink/paper/page method is
# blocked(lua-item-surface); startPrint/getPaper are not artefact methods at all (javap + help).
ctl command "execute in minecraft:the_end run setblock $((X + 1)) $Y $Z ${PRINTER}[bottom=false,facing=north,top=false]" >/dev/null
ctl wait 4 >/dev/null
got_state=$(block_state "$((X + 1))" "$Y" "$Z")
[ "$got_state" = "${PRINTER}[bottom=false,facing=north,top=false]" ] \
    || fail "$PRINTER did not place at the computer's right (got '$got_state')"
PRINTER_EXPECTED="computercraft:pr|inter"
if [ "$SELFTEST" = "printer" ]; then
    echo "  selftest printer: asserting the printer side answers nil (must FAIL)"
    PRINTER_EXPECTED="nil"
fi
run_program "$X" "$Z" "print(peripheral.getType('right'))"
expect_lines "$X" "$Z" "$PRINTER_EXPECTED" "getType('right') on $PRINTER"
echo "  $PRINTER answers the exact sixteen-column-wrapped type ($PRINTER_EXPECTED)"
# The differential: the plain stone neighbour on `left` is asserted to be there before the call, so
# the nil cannot come from an empty side.
[ "$(block_state "$((X - 1))" "$Y" "$Z")" = "minecraft:stone" ] \
    || fail "the stone control did not stay at the computer's left"
run_program "$X" "$Z" "print(peripheral.getType('left'))"
expect_lines "$X" "$Z" "nil" "getType on a stone neighbour beside a printer"
# The jar's two tray booleans are real blockstate values: both accepted and read back in game.
ctl command "execute in minecraft:the_end run setblock $((X + 1)) $Y $Z ${PRINTER}[bottom=true,facing=north,top=true]" >/dev/null
ctl wait 4 >/dev/null
[ "$(block_state "$((X + 1))" "$Y" "$Z")" = "${PRINTER}[bottom=true,facing=north,top=true]" ] \
    || fail "the printer's top/bottom tray booleans were not accepted"
echo "  $PRINTER: top=true,bottom=true accepted and read back"

echo "== R: the jar's redstone relay answers the key with the artefact's getType =="
# `javap -c -p RedstoneRelayPeripheral.class` returns the literal `redstone_relay` from getType();
# the blockstate carries only `facing`, so the provider hands the pure Relay with no world read.
# The ten inherited RedstoneMethods take a ComputerSide the shared handler is never told, so none
# is carried; `getType` is answered by the wrapper's built-in exactly as in every prior slice.
ctl command "execute in minecraft:the_end run setblock $((X + 1)) $Y $Z ${RELAY}[facing=north]" >/dev/null
ctl wait 4 >/dev/null
got_state=$(block_state "$((X + 1))" "$Y" "$Z")
[ "$got_state" = "${RELAY}[facing=north]" ] \
    || fail "$RELAY did not place at the computer's right (got '$got_state')"
RELAY_EXPECTED="computercraft:re|dstone_relay"
if [ "$SELFTEST" = "relay" ]; then
    echo "  selftest relay: asserting the relay side answers nil (must FAIL)"
    RELAY_EXPECTED="nil"
fi
run_program "$X" "$Z" "print(peripheral.getType('right'))"
expect_lines "$X" "$Z" "$RELAY_EXPECTED" "getType('right') on $RELAY"
echo "  $RELAY answers the exact sixteen-column-wrapped type ($RELAY_EXPECTED)"
# The differential: the plain stone neighbour on `left` is asserted to be there, so the nil cannot
# come from an empty side. It was placed in phase H and no phase has moved it since.
[ "$(block_state "$((X - 1))" "$Y" "$Z")" = "minecraft:stone" ] \
    || fail "the stone control did not stay at the computer's left"
run_program "$X" "$Z" "print(peripheral.getType('left'))"
expect_lines "$X" "$Z" "nil" "getType on a stone neighbour beside a relay"

echo "== S: the jar's four modems answer the key with javap's getType literal =="
# `javap -c -p ModemPeripheral.class` returns the literal `modem`; neither the wired nor the
# wireless subclass overrides it, so all four blocks answer the one namespaced type. The one-block
# terminal is 16 columns, so `computercraft:modem` is exactly `computercraft:mo|dem`.
MODEM_EXPECTED="computercraft:mo|dem"
if [ "$SELFTEST" = "modem" ]; then
    echo "  selftest modem: asserting the modem side answers nil (must FAIL)"
    MODEM_EXPECTED="nil"
fi
for modem in "$MODEM_WIRELESS_NORMAL" "$MODEM_WIRELESS_ADVANCED"; do
    ctl command "execute in minecraft:the_end run setblock $((X + 1)) $Y $Z ${modem}[facing=north,on=false]" >/dev/null
    ctl wait 4 >/dev/null
    got_state=$(block_state "$((X + 1))" "$Y" "$Z")
    [ "$got_state" = "${modem}[facing=north,on=false]" ] \
        || fail "$modem did not place at the computer's right (got '$got_state')"
    run_program "$X" "$Z" "print(peripheral.getType('right'))"
    expect_lines "$X" "$Z" "$MODEM_EXPECTED" "getType('right') on $modem"
    echo "  $modem answers the exact sixteen-column-wrapped type ($MODEM_EXPECTED)"
    # `isWireless()` is the artefact's own honest answer (javap WirelessModemPeripheral): true
    # for both wireless blocks. No channel method is carried (blocked(no-modem-network-events)).
    run_program "$X" "$Z" "print(peripheral.call('right','isWireless'))"
    expect_lines "$X" "$Z" "true" "isWireless on $modem"
done
# The wired modem and the cable answer the same type but isWireless() is false. The cable needs a
# modem attached (the jar's `modem` property must not be `none`), as CableBlockEntity's
# getPeripheral(Direction) does; an idle cable answers nothing.
ctl command "execute in minecraft:the_end run setblock $((X + 1)) $Y $Z ${MODEM_WIRED_FULL}[modem=false,peripheral=false]" >/dev/null
ctl wait 4 >/dev/null
[ "$(block_state "$((X + 1))" "$Y" "$Z")" = "${MODEM_WIRED_FULL}[modem=false,peripheral=false]" ] \
    || fail "$MODEM_WIRED_FULL did not place at the computer's right"
run_program "$X" "$Z" "print(peripheral.getType('right'))"
expect_lines "$X" "$Z" "$MODEM_EXPECTED" "getType('right') on $MODEM_WIRED_FULL"
run_program "$X" "$Z" "print(peripheral.call('right','isWireless'))"
expect_lines "$X" "$Z" "false" "isWireless on $MODEM_WIRED_FULL"
ctl command "execute in minecraft:the_end run setblock $((X + 1)) $Y $Z ${CABLE}[cable=true,modem=north_on]" >/dev/null
ctl wait 4 >/dev/null
[ "$(block_state "$((X + 1))" "$Y" "$Z")" = "${CABLE}[cable=true,modem=north_on]" ] \
    || fail "$CABLE did not place at the computer's right with a modem attached"
run_program "$X" "$Z" "print(peripheral.getType('right'))"
expect_lines "$X" "$Z" "$MODEM_EXPECTED" "getType('right') on $CABLE"
run_program "$X" "$Z" "print(peripheral.call('right','isWireless'))"
expect_lines "$X" "$Z" "false" "isWireless on $CABLE"
ctl command "execute in minecraft:the_end run setblock $((X + 1)) $Y $Z ${CABLE}[cable=true,modem=none]" >/dev/null
ctl wait 4 >/dev/null
run_program "$X" "$Z" "print(peripheral.getType('right'))"
expect_lines "$X" "$Z" "nil" "an idle cable without an attached modem answers nil"
# The differential: the plain stone neighbour on `left` was placed in phase H and never moved.
[ "$(block_state "$((X - 1))" "$Y" "$Z")" = "minecraft:stone" ] \
    || fail "the stone control did not stay at the computer's left"
run_program "$X" "$Z" "print(peripheral.getType('left'))"
expect_lines "$X" "$Z" "nil" "getType on a stone neighbour beside a modem"

echo "== T: the modem network — one computer transmits, a second hears, a third does not =="
# 0.2.11 (slice 11). Three computers stand on the arena floor:
#   S  the transmitter at 209,102,-6  — a wireless modem on its RIGHT (east), facing north;
#   R  the receiver    at 213,102,-6  — a wireless modem on its LEFT  (west), four blocks away;
#   N  the third one   at 209,102,-11 — a wireless modem on its RIGHT (east), a channel away.
# A computer facing north looks out of its screen to the north, so its right is east. The
# receiver's own right is east at 206, so its modem sits on the *left* (205) to face the sender.
# The sender keeps its own side of the arenas: 200..206 and z=-2..2 are where the slices before
# this one (H..S) send and read, so the network's three computers stand clear of them.
TBX=209; TBZ=-6; RX=213; RZ=-6; NX=209; NZ=-11
CHANNEL=65536
# The exact line the receiver shows: the artefact's `modem_message` arguments, tab-separated,
# wrapped at the one-block terminal's 16 columns. `print` inserts no spaces, so `jq` reads the
# tabs as JSON `\t`. The reply channel `modemsend` names is the channel + 1.
READ_EXPECTED=$(printf 'modem_message\t65|536\t65537\thello\t|3.0')
BOOT_EXPECTED="CraftOS 1.9|no ROM: see|/computercraft"
# `SELFTEST=1` inverts the RECEIVE assertion: the receiver must hold the artefact's line
# (default), and must show only its boot lines when inverted — nothing to receive.
RECEIVED_EXPECTED="READY|$READ_EXPECTED"
THIRD_EXPECTED="$BOOT_EXPECTED"
if [ "$SELFTEST" = 1 ]; then
    echo "  selftest 1: asserting the receiver received NOTHING (must FAIL)"
    RECEIVED_EXPECTED="$BOOT_EXPECTED"
fi
# Clear the modem leg's three columns (the loot phase left blocks around) and place the family.
for spec in "209 -6" "213 -6" "209 -11"; do
    set -- $spec
    ctl command "execute in minecraft:the_end run fill $1 101 $2 $1 107 $2 minecraft:air" >/dev/null
done
ctl command "execute in minecraft:the_end run setblock $TBX $Y $TBZ ${NORMAL}[facing=north,state=off]" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((TBX + 1)) $Y $TBZ ${MODEM_WIRELESS_NORMAL}[facing=east,on=false]" >/dev/null
ctl command "execute in minecraft:the_end run setblock $RX $Y $RZ ${NORMAL}[facing=north,state=off]" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((RX - 1)) $Y $RZ ${MODEM_WIRELESS_NORMAL}[facing=west,on=false]" >/dev/null
ctl command "execute in minecraft:the_end run setblock $NX $Y $NZ ${NORMAL}[facing=north,state=off]" >/dev/null
ctl command "execute in minecraft:the_end run setblock $((NX + 1)) $Y $NZ ${MODEM_WIRELESS_NORMAL}[facing=east,on=false]" >/dev/null
ctl wait 8 >/dev/null
for pair in "$TBX:$TBZ" "$RX:$RZ" "$NX:$NZ"; do
    [ "$(block_state "${pair%%:*}" "$Y" "${pair##*:}")" = "${NORMAL}[facing=north,state=on]" ] \
        || fail "a modem-network computer at ${pair%%:*},${pair##*:} did not place and boot (got '$(block_state "${pair%%:*}" "$Y" "${pair##*:}")')"
done
[ "$(block_state $((TBX + 1)) "$Y" "$TBZ")" = "${MODEM_WIRELESS_NORMAL}[facing=east,on=false]" ] \
    || fail "the sender's wireless modem did not place (got '$(block_state $((TBX + 1)) "$Y" "$TBZ")')"
[ "$(block_state $((RX - 1)) "$Y" "$RZ")" = "${MODEM_WIRELESS_NORMAL}[facing=west,on=false]" ] \
    || fail "the receiver's wireless modem did not place (got '$(block_state $((RX - 1)) "$Y" "$RZ")')"
echo "  three computers booted; wireless modems at 210,102,-6 (sender right) and 212,102,-6 (receiver left), 210,102,-11 (third)"

# The receiver opens the channel its own modem faces the sender on (`left`), then confirms it.
open_reply=$(reply "/computercraft modemopen $RX $Y $RZ $CHANNEL")
case "$open_reply" in
    "Modem channel $CHANNEL opened; open: [$CHANNEL].") echo "  receiver opened $CHANNEL: $open_reply" ;;
    *) fail "the receiver did not open channel $CHANNEL: $open_reply" ;;
esac
run_program "$RX" "$RZ" "print(peripheral.call('left','isOpen',$CHANNEL))"
expect_lines "$RX" "$RZ" "true" "isOpen(left,$CHANNEL) on the receiver"
# The receiver goes back to a one-line program, so what it shows after the packet is the packet.
run_program "$RX" "$RZ" 'print("READY")'
expect_lines "$RX" "$RZ" "READY" "receiver terminal cleared to READY"

# `reply` answers the first chat line of the newest message: a vanilla `fill`/`setblock` answer
# can arrive between, so the packet's answer is read by its own shape.
# The packet's own answer is read by its shape: /computercraft screen and a program's `run`
# also answer in chat, and a plain "newest line" would pick whichever arrived last.
send_reply=""
ctl wait 2 >/dev/null
ctl chat "/computercraft modemsend $TBX $Y $TBZ right $CHANNEL hello" >/dev/null
for _ in $(seq 1 10); do
    ctl wait 2 >/dev/null
    got=$(ctl messages 6 | jq -r '.chat[]' | grep -m1 -E 'Packet sent on channel|No computercraft modem' || true)
    if [ -n "$got" ]; then send_reply=$got; break; fi
done
case "$send_reply" in
    "Packet sent on channel $CHANNEL: 1 receiver(s): $TBX,$Y,$TBZ"*|"Packet sent on channel $CHANNEL: 2 receiver(s):"*)
        fail "the packet reached the sender's own computer: $send_reply" ;;
    "Packet sent on channel $CHANNEL: 1 receiver(s): $RX,$Y,$RZ"*) echo "  modemsend: $send_reply" ;;
    *) fail "modemsend did not report exactly the receiver six blocks away: $send_reply" ;;
esac
# The receiver's terminal shows the artefact's `modem_message` line under its own READY line:
# channel, reply channel, the message and the distance the packet travelled, wrapped at the
# one-block terminal's 16 columns. The line is drawn from the packet the router delivered; the
# router found the receiver through the modem's mirrored channel set.
expect_lines "$RX" "$RZ" "$RECEIVED_EXPECTED" "the receiver's modem_message line"
# The differential that proves the router read the receiver's channel: with the same three
# computers and the same packet, the command names exactly the receiver and nobody else.
case "$send_reply" in
    *"1 receiver(s): $RX,$Y,$RZ at "*) echo "  the router read exactly the receiver's channel" ;;
    *) fail "the router did not name exactly the receiver: $send_reply" ;;
esac
# The third computer holds another channel, so it heard nothing: its terminal is its boot lines.
expect_lines "$NX" "$NZ" "$THIRD_EXPECTED" "the third computer on another channel"
# The receiver's channel list holds only the one it opened.
run_program "$RX" "$RZ" "print(peripheral.call('left','isOpen',$((CHANNEL + 1))))"
expect_lines "$RX" "$RZ" "false" "the receiver did not open the next channel"

echo "== U: the channel methods (open/close via the command, isOpen via the peripheral) =="
close_reply=$(reply "/computercraft modemclose $RX $Y $RZ $CHANNEL")
case "$close_reply" in
    "Modem channel $CHANNEL closed; open: [].") echo "  receiver closed $CHANNEL: $close_reply" ;;
    *) fail "the receiver did not close channel $CHANNEL: $close_reply" ;;
esac
run_program "$RX" "$RZ" "print(peripheral.call('left','isOpen',$CHANNEL))"
expect_lines "$RX" "$RZ" "false" "isOpen(left,$CHANNEL) after modemclose"
# A reserved channel is the artefact's own refusal, in game.
reserved=$(reply "/computercraft modemopen $RX $Y $RZ 0")
case "$reserved" in
    "Invalid channel number") echo "  channel 0 refused: $reserved" ;;
    *) fail "channel 0 was not refused with the artefact's message: $reserved" ;;
esac
# And a closed channel hears nothing: the same send now reports silence.
# A closed channel hears nothing: with its channel closed the receiver no longer hears, and
# the third computer never held this channel either, so the packet reaches nobody. The assertion
# can fail: while the receiver held the channel, the same send named it (above).
silent_reply=""
ctl chat "/computercraft modemsend $TBX $Y $TBZ right $CHANNEL hello" >/dev/null
for _ in $(seq 1 10); do
    ctl wait 2 >/dev/null
    got=$(ctl messages 6 | jq -r '.chat[]' | grep -m1 -E 'Packet sent on channel|No computercraft modem' || true)
    if [ -n "$got" ]; then silent_reply=$got; break; fi
done
sr_expected="Packet sent on channel $CHANNEL: no receivers"
reason=${silent_reply#"$sr_expected"}
case "$reason" in
    " (modems beside it: computercraft:wireless_modem_normal)."|" (no modem beside the computer).")
        echo "  after modemclose: $silent_reply" ;;
    *) fail "a closed channel still received the packet: $silent_reply" ;;
esac


echo "== V: the event queue — a suspended program hears the modem network =="
# 0.2.12 (slice 12). The receiver (channel reopened) runs a program that pulls
# modem_message and prints its channel and message. It must suspend — printing nothing —
# until the sender transmits, then resume on the next tick. The router enqueues the event
# instead of writing the 0.2.11 line while a program is waiting.
EVENT_EXPECTED=$(printf '65536\thello')
if [ "$SELFTEST" = event ]; then
    echo "  selftest event: asserting the receiver prints the wrong message (must FAIL)"
    EVENT_EXPECTED=$(printf '65536\tgoodbye')
fi
open_reply=$(reply "/computercraft modemopen $RX $Y $RZ $CHANNEL")
case "$open_reply" in
    "Modem channel $CHANNEL opened; open: [$CHANNEL].") echo "  receiver reopened $CHANNEL: $open_reply" ;;
    *) fail "the receiver did not reopen channel $CHANNEL: $open_reply" ;;
esac
run_program "$RX" "$RZ" "local t,c,r,m = os.pullEvent('modem_message') print(c, m)"
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "" "the suspended receiver prints nothing yet"
[ "$(screen_field running "$RX" "$RZ")" = "true" ] \
    || fail "the suspended receiver did not report running"
echo "  receiver suspended at os.pullEvent('modem_message') with an empty terminal"
ctl chat "/computercraft modemsend $TBX $Y $TBZ right $CHANNEL hello" >/dev/null
# Poll the receiver's screen, not the chat: the router's reply can lag the send by more
# than a few polls (it scans the wireless radius), and a stale "no receivers" line from
# phase U still sits in the last chat lines. The resumed print is the assertion.
resumed=""
for _ in $(seq 1 40); do
    ctl wait 4 >/dev/null
    resumed=$(screen_lines "$RX" "$RZ")
    [ -n "$resumed" ] && break
done
send_reply=$(ctl messages 6 | jq -r '.chat[]' | grep -m1 -E 'Packet sent on channel' || true)
echo "  modemsend: $send_reply (receiver screen after the send: $resumed)"
expect_lines "$RX" "$RZ" "$EVENT_EXPECTED" "the resumed receiver's pullEvent print"
expect_lines "$NX" "$NZ" "$BOOT_EXPECTED" "the third computer heard no event (still boot lines)"

echo "== W: Lua tables — a constructor indexes and lengths on screen =="
# 0.2.13 (slice 14). The exact brief assertion: the receiver's screen shows
# `3<TAB>2` after the tick — the constructor, the index and `#t` in one line.
# `SELFTEST=tables` expects `3<TAB>9` instead, so this assertion can fail.
TABLES_EXPECTED=$(printf '3\t2')
if [ "$SELFTEST" = tables ]; then
    echo "  selftest tables: asserting the table program prints the wrong length (must FAIL)"
    TABLES_EXPECTED=$(printf '3\t9')
fi
run_program "$RX" "$RZ" 'local t = {3, 4} print(t[1], #t)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$TABLES_EXPECTED" "the table program's print(t[1], #t)"
# Nested indexed assignment reaches the stored nested table.
run_program "$RX" "$RZ" 'local t = {{1, 2}} t[1][2] = 9 print(t[1][2])'
expect_lines "$RX" "$RZ" "9" "nested indexed assignment t[1][2] = 9"
# A table-valued API return: the harness `echo` hands the program's own table
# back across `peripheral.call`, and the returned table indexes and lengths.
ctl command "execute in minecraft:the_end run setblock $((RX + 1)) $Y $RZ $HARNESS" >/dev/null
ctl wait 4 >/dev/null
[ "$(block_state "$((RX + 1))" "$Y" "$RZ")" = "$HARNESS" ] \
    || fail "the harness block did not place at the receiver's right (got '$(block_state "$((RX + 1))" "$Y" "$RZ")')"
run_program "$RX" "$RZ" "local p = peripheral.call('right', 'echo', {3, 4}) print(p[1], #p)"
expect_lines "$RX" "$RZ" "$(printf '3\t2')" "echo's table return indexed and lengthed"
ctl command "execute in minecraft:the_end run setblock $((RX + 1)) $Y $RZ minecraft:air" >/dev/null
# The differential: the table programs ran only on the receiver.
expect_lines "$NX" "$NZ" "$BOOT_EXPECTED" "the third computer after the table programs (still boot lines)"

echo "== X: rednet — persistent ids, send/receive, lookup, broadcast, a silent third =="
# 0.2.14 (slice 15). The three computers of phase T stand at TBX/RX/NX with wireless
# modems facing north (sender right, receiver left, third right). Each holds a
# persistent id allocated from the world counter on its first powered tick and kept
# in its saved compound; the screen readout names it (`id` field), and the sender's
# `os.getComputerID()` must agree with its own.
SID=$(screen_field id "$TBX" "$TBZ")
RID=$(screen_field id "$RX" "$RZ")
NID=$(screen_field id "$NX" "$NZ")
case "$SID/$RID/$NID" in
    null/*|*/null/*|*/*/null) fail "a phase-T computer has no persistent id: sender=$SID receiver=$RID third=$NID" ;;
esac
[ "$SID" != "$RID" ] && [ "$SID" != "$NID" ] && [ "$RID" != "$NID" ] \
    || fail "the three rednet ids are not distinct: sender=$SID receiver=$RID third=$NID"
echo "  persistent ids: sender=$SID receiver=$RID third=$NID"
REDNET_EXPECTED=$(printf '%s\thello' "$SID")
if [ "$SELFTEST" = rednet ]; then
    echo "  selftest rednet: asserting the receiver prints the wrong message (must FAIL)"
    REDNET_EXPECTED=$(printf '%s\tgoodbye' "$SID")
fi
# The receiver opens rednet on its left modem, hosts testsvc as recvhost, and
# suspends at receive() with an empty terminal.
run_program "$RX" "$RZ" "rednet.open('left') rednet.host('testsvc','recvhost') local s,m = rednet.receive() print(s,m)"
ctl wait 8 >/dev/null
expect_lines "$RX" "$RZ" "" "the rednet receiver suspended silent"
# The third computer also opens rednet and receives; a unicast to the receiver
# must not reach it.
run_program "$NX" "$NZ" "rednet.open('right') local s,m = rednet.receive() print(s,m)"
ctl wait 8 >/dev/null
expect_lines "$NX" "$NZ" "" "the third computer suspended silent"
# The sender: own id in the screen sense, the lookup table containing the
# receiver, the hostname answering the same id, and the send itself.
run_program "$TBX" "$TBZ" "rednet.open('right') print(os.getComputerID()) local t = rednet.lookup('testsvc') print(t[1], #t) print(rednet.lookup('testsvc','recvhost')) print(rednet.send($RID,'hello'))"
# The sender's tick scans the wireless radius per lookup/send, so replies lag:
# poll for the JSON readout line itself, never the newest chat line.
screen_lines_poll() { # screen_lines_poll X Z
    ctl chat "/computercraft screen $1 $Y $2" >/dev/null
    ctl wait 2 >/dev/null
    ctl messages 8 | jq -r '
        ([.chat[] | select(startswith("{\"block\""))][0] // "")
        | if . == "" then "" else (fromjson | .lines | join("|")) end'
}
resumed=""
for _ in $(seq 1 60); do
    ctl wait 6 >/dev/null
    resumed=$(screen_lines_poll "$RX" "$RZ")
    [ -n "$resumed" ] && break
done
echo "  rednet receiver screen after the send: $resumed"
expect_lines "$RX" "$RZ" "$REDNET_EXPECTED" "the rednet receiver's print(s, m)"
expect_lines "$TBX" "$TBZ" "$(printf '%s|%s\t1|%s|true' "$SID" "$RID" "$RID")" \
    "sender getComputerID, lookup table, lookup hostname, send"
expect_lines "$NX" "$NZ" "" "the third computer stayed silent at the unicast"
# Broadcast reaches every rednet-open computer, the third included; the receiver's
# finished program keeps exactly its one printed line.
run_program "$TBX" "$TBZ" "rednet.broadcast('again')"
heard=""
for _ in $(seq 1 60); do
    ctl wait 6 >/dev/null
    heard=$(screen_lines_poll "$NX" "$NZ")
    [ -n "$heard" ] && break
done
expect_lines "$NX" "$NZ" "$(printf '%s\tagain' "$SID")" "the third computer's broadcast print(s, m)"
expect_lines "$RX" "$RZ" "$(printf '%s\thello' "$SID")" "the receiver unchanged by the broadcast"
# close/isOpen read back in game (the sender's open state persisted across programs).
run_program "$TBX" "$TBZ" "rednet.close('right') print(rednet.isOpen('right')) print(rednet.isOpen())"
expect_lines "$TBX" "$TBZ" "$(printf 'false|false')" "rednet.isOpen after close"
# Ids survive a relaunch of the same world: quit, reopen, read the same three.
ctl quit >/dev/null 2>&1 || true
sleep 2
rm -f "$SOCK"
"$CTL" --socket "$SOCK" launch --game "$GAME" --world "$WORLD" --seed 20261104 \
    --creative --offscreen --wait --resources "$RES" >"$SCRATCH/relaunch-console.log" 2>&1 \
    || fail "the relaunch itself failed: $(tail -5 "$SCRATCH/relaunch-console.log")"
ctl wait-ready 120 >/dev/null
ctl wait 20 >/dev/null
ctl command "execute in minecraft:the_end run tp @s $X0.5 104 0.5" >/dev/null
ctl wait 10 >/dev/null
SID2=$(screen_field id "$TBX" "$TBZ")
RID2=$(screen_field id "$RX" "$RZ")
NID2=$(screen_field id "$NX" "$NZ")
[ "$SID2" = "$SID" ] && [ "$RID2" = "$RID" ] && [ "$NID2" = "$NID" ] \
    || fail "ids changed across relaunch: before $SID/$RID/$NID, after $SID2/$RID2/$NID2"
echo "  ids unchanged across relaunch: sender=$SID2 receiver=$RID2 third=$NID2"
expect_lines "$RX" "$RZ" "$(printf '%s\thello' "$SID")" "the receiver's screen survives relaunch"

echo "== Y: timers — os.startTimer/cancelTimer, timed rednet forms, alarms =="
# 0.2.15 (slice 16). A timer is a remaining-ticks deadline in the computer's saved
# compound: the tick counts it down, enqueues the timer event when it reaches zero,
# and the suspended program resumes by replay reading the same id back. The brief's
# exact assertion comes first; `SELFTEST=timer` inverts it and fails here.
TIMER_EXPECTED=$(printf 'timer\ttrue')
if [ "$SELFTEST" = timer ]; then
    echo "  selftest timer: asserting the timer program prints the wrong verdict (must FAIL)"
    TIMER_EXPECTED=$(printf 'timer\tfalse')
fi
run_program "$RX" "$RZ" "local id = os.startTimer(1) local e, t = os.pullEvent('timer') print(e, t == id)"
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "" "the timer program suspended silent before its second"
got=""
for _ in $(seq 1 60); do
    ctl wait 6 >/dev/null
    got=$(screen_lines_poll "$RX" "$RZ")
    [ "$got" = "$(printf 'timer\ttrue')" ] && break
done
echo "  the timer program's screen after its due ticks: $got"
expect_lines "$RX" "$RZ" "$TIMER_EXPECTED" "the timer program's print(e, t == id)"
# A cancelled timer never fires: the sentinel timer bounds the wait, and the first
# timer event pulled must be the sentinel's, not the cancelled one's.
CANCEL_EXPECTED=$(printf 'true|timer\ttrue\tfalse')
run_program "$RX" "$RZ" "local bad = os.startTimer(1) print(os.cancelTimer(bad)) local good = os.startTimer(1) local e, t = os.pullEvent('timer') print(e, t == good, t == bad)"
got=""
for _ in $(seq 1 60); do
    ctl wait 6 >/dev/null
    got=$(screen_lines_poll "$RX" "$RZ")
    [ "$got" = "$CANCEL_EXPECTED" ] && break
done
echo "  the cancelled-timer program's screen after the sentinel fired: $got"
expect_lines "$RX" "$RZ" "$CANCEL_EXPECTED" "the cancelled timer never fired (the sentinel did)"
# A timed receive with no message answers nil after its timeout, not a wedge.
run_program "$NX" "$NZ" "rednet.open('right') local s = rednet.receive(nil, 1) print(s)"
ctl wait 6 >/dev/null
expect_lines "$NX" "$NZ" "" "the timed receiver suspended silent before its timeout"
got=""
for _ in $(seq 1 60); do
    ctl wait 6 >/dev/null
    got=$(screen_lines_poll "$NX" "$NZ")
    [ "$got" = "nil" ] && break
done
echo "  the timed receiver's screen after its timeout: $got"
expect_lines "$NX" "$NZ" "nil" "the timed receive's print(s) after its timeout"
# A timed lookup with no host waits out its timeout: an empty table (no hostname)
# and nil (with one). The sender's rednet was closed in phase X, so it finds nobody.
run_program "$TBX" "$TBZ" "local t = rednet.lookup('nosuchsvc', nil, 1) print(#t) print(rednet.lookup('nosuchsvc', 'nohost', 1))"
got=""
for _ in $(seq 1 80); do
    ctl wait 6 >/dev/null
    got=$(screen_lines_poll "$TBX" "$TBZ")
    [ "$got" = "0|nil" ] && break
done
echo "  the timed lookup's screen after its timeouts: $got"
expect_lines "$TBX" "$TBZ" "0|nil" "the timed lookup's empty table and nil"
# A timed lookup that finds its host answers at once (the receiver still hosts
# testsvc as recvhost from phase X, and lookups find their own registration).
run_program "$RX" "$RZ" "print(rednet.lookup('testsvc', 'recvhost', 1))"
ctl wait 8 >/dev/null
expect_lines "$RX" "$RZ" "$RID" "the timed hostname lookup answered the host at once"
# An alarm set for CC time 7.3 (day tick 1300) fires its alarm event with its id.
# The clock the alarm reads is the overworld clock (`level_day_time`), so the time
# is set in the overworld, not here in the End (measured: an End `time set` does
# not move it, and `time query daytime` does not exist at this pin — probe log
# alarm-clock-probe.log). 300 ticks of margin absorb the load's own ticks.
ctl command "execute in minecraft:overworld run time set 1000" >/dev/null
ctl wait 4 >/dev/null
run_program "$RX" "$RZ" "local id = os.setAlarm(7.3) local e, t = os.pullEvent('alarm') print(e, t == id)"
got=""
for _ in $(seq 1 100); do
    ctl wait 6 >/dev/null
    got=$(screen_lines_poll "$RX" "$RZ")
    [ "$got" = "$(printf 'alarm\ttrue')" ] && break
done
echo "  the alarm program's screen after its due ticks: $got"
expect_lines "$RX" "$RZ" "$(printf 'alarm\ttrue')" "the alarm program's print(e, t == id)"

echo "== Z: functions and closures — declarations, calls, captured upvalues =="
# 0.2.16 (slice 17). The exact brief assertions: a local function declaration called
# with 21 prints exactly `42`, and a closure counter in one program run prints
# exactly `1<TAB>2` (the shared upvalue frame). `SELFTEST=functions` expects `43`
# for the first, so that assertion can fail at this phase.
FUNCTIONS_EXPECTED="42"
COUNTER_EXPECTED=$(printf '1\t2')
if [ "$SELFTEST" = functions ]; then
    echo "  selftest functions: asserting twice(21) prints the wrong value (must FAIL)"
    FUNCTIONS_EXPECTED="43"
fi
run_program "$RX" "$RZ" 'local function twice(x) return x * 2 end print(twice(21))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$FUNCTIONS_EXPECTED" "the function program's print(twice(21))"
run_program "$RX" "$RZ" 'local function counter() local n = 0 return function() n = n + 1 return n end end local c = counter() print(c(), c())'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$COUNTER_EXPECTED" "the closure counter's print(c(), c())"
# The differential: the function programs ran only on the receiver; the third
# computer's screen is still the `nil` its timed receive printed in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the function programs"

echo "== AA: break — innermost loop only, refused across a function boundary =="
# 0.2.17 (slice 18). `print(i)` writes one terminal line per iteration, so the
# screen readout joins them with `|`; the for-break program must stop at `1|2|3`.
# `SELFTEST=break` expects `1|2|3|4` for the first, so that assertion can fail.
BREAK_EXPECTED="1|2|3"
if [ "$SELFTEST" = break ]; then
    echo "  selftest break: asserting the for-break program prints 1|2|3|4 (must FAIL)"
    BREAK_EXPECTED="1|2|3|4"
fi
run_program "$RX" "$RZ" 'for i = 1, 10 do if i == 4 then break end print(i) end'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$BREAK_EXPECTED" "the for-break program's print(i) lines"
run_program "$RX" "$RZ" 'local n = 0 while true do n = n + 1 if n == 3 then break end print(n) end'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "1|2" "the while-break program's print(n) lines"
run_program "$RX" "$RZ" 'for i = 1, 2 do for j = 1, 10 do if j == 3 then break end print(i .. ":" .. j) end end'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "1:1|1:2|2:1|2:2" "the nested break exits only the inner loop"
# A break inside a function called from the loop is refused at the call boundary,
# with the exact wrapped error as the terminal's line — never a silent unwind
# into the caller's loop (which would print 1|2|3 here).
run_program "$RX" "$RZ" 'local function bad() break end for i = 1, 3 do bad() print(i) end'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "error: line 1: <|break> outside l|oop" "break inside a function called from a loop is refused"
# The differential: the break programs ran only on the receiver; the third
# computer's screen is still the `nil` its timed receive printed in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the break programs"

echo "== AB: repeat/until — body scope, break skips until =="
# 0.2.18 (slice 19). `print(n)` writes one terminal line per pass, so the
# counter's screen lines join with `|`; `SELFTEST=repeat` expects `1|2|3|4`
# for the first, so that assertion can fail.
REPEAT_EXPECTED="1|2|3"
if [ "$SELFTEST" = repeat ]; then
    echo "  selftest repeat: asserting the repeat-counter program prints 1|2|3|4 (must FAIL)"
    REPEAT_EXPECTED="1|2|3|4"
fi
run_program "$RX" "$RZ" 'local n = 0 repeat n = n + 1 print(n) until n == 3'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$REPEAT_EXPECTED" "the repeat-counter program's print(n) lines"
# `until` is evaluated in the body scope: a local declared in the body drives it.
run_program "$RX" "$RZ" 'local n = 0 repeat n = n + 1 local c = n print(c) until c == 3'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "1|2|3" "the body-local repeat program's print(c) lines"
# A break on the second pass exits without evaluating `until`: `cond()` would
# error (a number compared with a string) if it ran at n == 2, so exactly `1`
# (and no error line) proves the condition never ran on that pass.
run_program "$RX" "$RZ" 'local n = 0 local function cond() if n == 2 then return 1 < "a" end return false end repeat n = n + 1 if n == 2 then break end print(n) until cond()'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "1" "the break-on-second-pass repeat program's print(n) lines"
# The differential: the repeat programs ran only on the receiver; the third
# computer's screen is still the `nil` its timed receive printed in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the repeat programs"

echo "== AC: multiple assignment — all RHS evaluated before any write =="
# 0.2.19 (slice 20). `local a, b = 1, 2 a, b = b, a print(a, b)` must print
# exactly `2<TAB>1`: every RHS value is read before any target is written,
# so a write-as-you-go order (which would print `1<TAB>1`) fails here.
# `SELFTEST=assignment` expects the unswapped `1<TAB>2`, so that assertion
# can fail at this phase.
ASSIGNMENT_EXPECTED=$(printf '2\t1')
if [ "$SELFTEST" = assignment ]; then
    echo "  selftest assignment: asserting the swap prints the unswapped pair (must FAIL)"
    ASSIGNMENT_EXPECTED=$(printf '1\t2')
fi
run_program "$RX" "$RZ" 'local a, b = 1, 2 a, b = b, a print(a, b)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$ASSIGNMENT_EXPECTED" "the swap program's print(a, b)"
# Arity: fewer RHS values than targets pad the rest with nil (Lua's rule).
run_program "$RX" "$RZ" 'local a, b = 1, 2 a, b = 9 print(a, b)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '9\tnil')" "the fewer-RHS program's print(a, b) (nil pads)"
# Arity: extra RHS values are evaluated and discarded.
run_program "$RX" "$RZ" 'local a, b = 1, 2 a, b = 7, 8, 9 print(a, b)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '7\t8')" "the extra-RHS program's print(a, b) (extras discarded)"
# Table-index targets swap exactly like name targets.
run_program "$RX" "$RZ" 'local t = {1, 2} t[1], t[2] = t[2], t[1] print(t[1], t[2])'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '2\t1')" "the table-index swap program's print(t[1], t[2])"
# The differential: the assignment programs ran only on the receiver; the third
# computer's screen is still the `nil` its timed receive printed in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the assignment programs"

echo "== AD: multiple returns — expansion only in the last explist slot =="
# 0.2.20 (slice 21). `local a, b = pair()` must print exactly `1<TAB>2`: the
# call is the last (only) RHS expression, so it expands to every value
# pair() returns. In a single-value slot it truncates to the first value,
# before a later RHS value it does not expand, and a function returning
# nothing pads both targets with nil. `SELFTEST=returns` expects the
# truncated `1` for the first, so that assertion can fail at this phase.
RETURNS_EXPECTED=$(printf '1\t2')
if [ "$SELFTEST" = returns ]; then
    echo "  selftest returns: asserting pair() expansion prints the truncated value (must FAIL)"
    RETURNS_EXPECTED="1"
fi
run_program "$RX" "$RZ" 'local function pair() return 1, 2 end local a, b = pair() print(a, b)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$RETURNS_EXPECTED" "the multiple-returns program's print(a, b)"
# Truncation: one target keeps only the first returned value.
run_program "$RX" "$RZ" 'local function pair() return 1, 2 end local x = pair() print(x)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "1" "the truncated single-target program's print(x)"
# Non-last: a call before a later RHS value contributes one value only.
run_program "$RX" "$RZ" 'local function pair() return 1, 2 end local a, b = pair(), 3 print(a, b)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t3')" "the non-last-call program's print(a, b)"
# Zero returns pad the targets with nil.
run_program "$RX" "$RZ" 'local function none() end local a, b = none() print(a, b)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'nil\tnil')" "the zero-returns program's print(a, b) (nil pads)"
# The differential: the returns programs ran only on the receiver; the third
# computer's screen is still the `nil` its timed receive printed in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the returns programs"

echo "== AE: varargs — the pack expands only in the last explist slot =="
# 0.2.21 (slice 22). `local a, b = f(1, 2)` through `function f(...) return ...
# end` must print exactly `1<TAB>2`: the call's argument list is captured as
# the function's vararg pack and `...` re-expands it in the last slot of the
# return list. `print(...)` forwards the pack, one target truncates it, a
# non-last `...` contributes one value, zero varargs pad with nil, and a
# named parameter before `...` binds first. `SELFTEST=varargs` expects the
# truncated `1` for the first, so that assertion can fail at this phase.
VARARGS_EXPECTED=$(printf '1\t2')
if [ "$SELFTEST" = varargs ]; then
    echo "  selftest varargs: asserting f(1, 2) expansion prints the truncated value (must FAIL)"
    VARARGS_EXPECTED="1"
fi
run_program "$RX" "$RZ" 'local function f(...) return ... end local a, b = f(1, 2) print(a, b)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$VARARGS_EXPECTED" "the varargs program's print(a, b)"
# Forwarding: `print(...)` inside a vararg function prints the whole pack.
run_program "$RX" "$RZ" 'local function f(...) print(...) end f(1, 2)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t2')" "the vararg-forwarding program's print(...)"
# Truncation: one target keeps only the first vararg.
run_program "$RX" "$RZ" 'local function f(...) local x = ... print(x) end f(1, 2)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "1" "the truncated vararg program's print(x)"
# Non-last: `...` before a later RHS value contributes one value only.
run_program "$RX" "$RZ" 'local function f(...) local a, b = ..., 3 print(a, b) end f(1, 2)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t3')" "the non-last-vararg program's print(a, b)"
# Zero varargs expand to nothing and pad the targets with nil.
run_program "$RX" "$RZ" 'local function f(...) local a, b = ... print(a, b) end f()'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'nil\tnil')" "the zero-varargs program's print(a, b) (nil pads)"
# Named parameters before `...`: `a` binds first, the pack follows.
run_program "$RX" "$RZ" 'local function g(a, ...) print(a, ...) end g(9, 1, 2)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '9\t1\t2')" "the named-then-vararg program's print(a, ...)"
# The differential: the vararg programs ran only on the receiver; the third
# computer's screen is still the `nil` its timed receive printed in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the varargs programs"

echo "== AF: pcall/error — catches a runtime error at the call boundary, never a suspension =="
# 0.2.22 (slice 23). `pcall(function() error("boom") end)` must print exactly
# `false<TAB>boom`: `error(msg)` raises through the subset's one error
# boundary and `pcall` catches it there, answering false plus the message
# (no `line N:` prefix). A success answers true plus every returned value,
# through the same last-slot expansion as any call. An uncaught `error()`
# behaves like any runtime error today: the program stops and the terminal
# shows the usual wrapped `error: line 1: boom`, with nothing after it.
# `SELFTEST=pcall` expects `true<TAB>boom` for the first, so that assertion
# can fail at this phase.
PCALL_EXPECTED=$(printf 'false\tboom')
if [ "$SELFTEST" = pcall ]; then
    echo "  selftest pcall: asserting the caught boom answers true (must FAIL)"
    PCALL_EXPECTED=$(printf 'true\tboom')
fi
run_program "$RX" "$RZ" 'local ok, e = pcall(function() error("boom") end) print(ok, e)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$PCALL_EXPECTED" "the pcall-catch program's print(ok, e)"
# Success: true plus the function's return value.
run_program "$RX" "$RZ" 'local function two() return 2 end local ok, v = pcall(two) print(ok, v)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t2')" "the pcall-success program's print(ok, v)"
# Multiple returns through pcall expand in the last slot (slice 21's rule).
run_program "$RX" "$RZ" 'local function pair() return 1, 2 end local ok, a, b = pcall(pair) print(ok, a, b)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2')" "the pcall-multiple-returns program's print(ok, a, b)"
# Uncaught: the error still stops the program; `after` never prints. The
# 16-column terminal wraps the 20-character line after its first `b`.
run_program "$RX" "$RZ" 'error("boom") print("after")'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "error: line 1: b|oom" "the uncaught error still stops the program"
# The differential: the pcall programs ran only on the receiver; the third
# computer's screen is still the `nil` its timed receive printed in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall programs"

echo "== AG: literals — long strings, hex numbers and decimal escapes =="
# 0.2.23 (slice 24). `[[hi]]` is literal text to its matching close (a
# backslash inside would be a backslash, not an escape), `0xff` is the
# number 255 and `\065\066` are the bytes 65 and 66: the line is exactly
# `hi<TAB>255<TAB>AB` (9 columns, so the 16-column terminal does not wrap
# it). `SELFTEST=literals` expects `bye` for the first value, so that
# assertion can fail at this phase.
LITERALS_EXPECTED=$(printf 'hi\t255\tAB')
if [ "$SELFTEST" = literals ]; then
    echo "  selftest literals: asserting the long string reads bye (must FAIL)"
    LITERALS_EXPECTED=$(printf 'bye\t255\tAB')
fi
run_program "$RX" "$RZ" 'print([[hi]], 0xff, "\065\066")'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$LITERALS_EXPECTED" "the literals program's print([[hi]], 0xff, \"\\065\\066\")"
# Level matching: the `]]` inside a level-2 long string is text, not the close.
run_program "$RX" "$RZ" 'print([==[a]]b]==])'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "a]]b" "the levelled long string program's print([==[a]]b]==])"
# A hex float and the uppercase-X spelling take the same number path.
run_program "$RX" "$RZ" 'print(0x1.8p1, 0XFF)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t255')" "the hex-float program's print(0x1.8p1, 0XFF)"
# The differential: the literals programs ran only on the receiver; the third
# computer's screen is still the `nil` its timed receive printed in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the literals programs"

echo "== AH: generic for — pairs, ipairs and a custom iterator =="
# 0.2.24 (slice 25). `pairs({a = 1})` mints the (next, table, nil) triple
# and the loop prints exactly `a<TAB>1` (3 columns, so the 16-column
# terminal does not wrap it). `SELFTEST=generic-for` expects the value 2,
# so that assertion can fail at this phase.
GENERIC_EXPECTED=$(printf 'a\t1')
if [ "$SELFTEST" = generic-for ]; then
    echo "  selftest generic-for: asserting the pairs value reads 2 (must FAIL)"
    GENERIC_EXPECTED=$(printf 'a\t2')
fi
run_program "$RX" "$RZ" 'for k, v in pairs({a = 1}) do print(k, v) end'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$GENERIC_EXPECTED" "the generic-for pairs program's print(k, v)"
# A second iterator flavour over the same loop: ipairs walks the array
# part as 1<TAB>10 then 2<TAB>20 (one terminal line per iteration).
run_program "$RX" "$RZ" 'for i, v in ipairs({10, 20}) do print(i, v) end'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t10|2\t20')" "the ipairs program's print(i, v)"
# And a user function as the iterator, driven by an explicit state and
# control triple: it answers n, "v"..n until n passes the state.
run_program "$RX" "$RZ" 'local function iter(s, c) local n = c + 1 if n > s then return nil end return n, "v" .. n end for i, v in iter, 2, 0 do print(i, v) end'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\tv1|2\tv2')" "the custom iterator program's print(i, v)"
# The differential: the generic-for programs ran only on the receiver; the
# third computer's screen is still the `nil` its timed receive printed in
# phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the generic-for programs"

echo "== AI: metamethods — setmetatable, __index, __add and __call =="
# 0.2.25 (slice 26). The required leg: an absent key through a function
# __index prints exactly `x` (one column, no wrap). `SELFTEST=metamethods`
# expects the key `z`, so that assertion can fail at this phase.
METAMETHODS_EXPECTED="x"
if [ "$SELFTEST" = metamethods ]; then
    echo "  selftest metamethods: asserting the __index answer reads z (must FAIL)"
    METAMETHODS_EXPECTED="z"
fi
run_program "$RX" "$RZ" 'local t = setmetatable({}, {__index = function(_, k) return k end}) print(t.x)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$METAMETHODS_EXPECTED" "the metamethod __index program's print(t.x)"
# __add: the left operand's metamethod answers (3 + 4), not the right's
# (which would answer 100).
run_program "$RX" "$RZ" 'local a = setmetatable({v = 3}, {__add = function(x, y) return x.v + y.v end}) local b = setmetatable({v = 4}, {__add = function(x, y) return 100 end}) print(a + b)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "7" "the metamethod __add program's print(a + b)"
# __call: a table whose metatable holds __call is callable, with itself as
# the first argument.
run_program "$RX" "$RZ" 'local t = setmetatable({}, {__call = function(self, x) return x * 2 end}) print(t(21))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "42" "the metamethod __call program's print(t(21))"
# The differential: the metamethod programs ran only on the receiver; the
# third computer's screen is still the `nil` its timed receive printed in
# phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the metamethod programs"

echo "== AJ: the string library — upper, sub, format, len, rep and find =="
# 0.2.26 (slice 27). The required leg: upper and sub print exactly
# `HI<TAB>el` (5 columns, so the 16-column terminal does not wrap it).
# `SELFTEST=strings` expects `XX<TAB>el`, so that assertion can fail at
# this phase.
STRINGS_EXPECTED=$(printf 'HI\tel')
if [ "$SELFTEST" = strings ]; then
    echo "  selftest strings: asserting the upper-cased word reads XX (must FAIL)"
    STRINGS_EXPECTED=$(printf 'XX\tel')
fi
run_program "$RX" "$RZ" 'print(string.upper("hi"), string.sub("hello", 2, 3))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$STRINGS_EXPECTED" "the string upper/sub program's print(string.upper(\"hi\"), string.sub(\"hello\", 2, 3))"
# One more adopted leg, exact: format with a zero-padded integer, len and
# rep on one line (14 columns, no wrap).
run_program "$RX" "$RZ" 'print(string.format("%s=%05d", "n", 42), string.len("hello"), string.rep("ab", 2))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'n=00042\t5\tabab')" "the string format/len/rep program's print"
# 0.2.37 (slice 38) supersedes slice 27's blocked-pattern leg here:
# string.find now answers the match positions (the full pattern surface
# is phase AU below).
run_program "$RX" "$RZ" 'print(string.find("hello", "ll"))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t4')" "the string find positions"
# The differential: the string programs ran only on the receiver; the
# third computer's screen is still the `nil` its timed receive printed
# in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the string programs"

echo "== AK: the table library — sort, insert, remove and concat =="
# 0.2.27 (slice 28). The required leg: sort prints exactly
# `1<TAB>2<TAB>3` (5 columns, so the 16-column terminal does not wrap
# it). `SELFTEST=tablelib` expects `9<TAB>2<TAB>3`, so that assertion
# can fail at this phase.
TABLELIB_EXPECTED=$(printf '1\t2\t3')
if [ "$SELFTEST" = tablelib ]; then
    echo "  selftest tablelib: asserting the sorted first element reads 9 (must FAIL)"
    TABLELIB_EXPECTED=$(printf '9\t2\t3')
fi
run_program "$RX" "$RZ" 'local t = {3, 1, 2} table.sort(t) print(t[1], t[2], t[3])'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$TABLELIB_EXPECTED" "the table sort program's print(t[1], t[2], t[3]) after table.sort(t)"
# One more adopted leg, exact: sort, insert at position 2, remove the
# last element (its answer prints first), then concat the rest.
run_program "$RX" "$RZ" 'local t = {3, 1, 2} table.sort(t) table.insert(t, 2, 9) print(table.remove(t), table.concat(t, "-"))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t1-9-2')" "the table insert/remove/concat program's print"
# The differential: the table programs ran only on the receiver; the
# third computer's screen is still the `nil` its timed receive printed
# in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the table programs"

echo "== AL: the math library — floor, max, ceil, abs, min and the seeded random =="
# 0.2.28 (slice 29). The required leg: floor and max print exactly
# `3<TAB>9` (3 columns, so the 16-column terminal does not wrap it).
# `SELFTEST=mathlib` expects `4<TAB>9`, so that assertion can fail at
# this phase.
MATHLIB_EXPECTED=$(printf '3\t9')
if [ "$SELFTEST" = mathlib ]; then
    echo "  selftest mathlib: asserting the floored value reads 4 (must FAIL)"
    MATHLIB_EXPECTED=$(printf '4\t9')
fi
run_program "$RX" "$RZ" 'print(math.floor(3.7), math.max(1, 9, 4))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$MATHLIB_EXPECTED" "the math floor/max program's print(math.floor(3.7), math.max(1, 9, 4))"
# One more adopted leg, exact: ceil, abs and min on one line (5 columns).
run_program "$RX" "$RZ" 'print(math.ceil(0.5), math.abs(-9), math.min(4, 2, 8))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t9\t2')" "the math ceil/abs/min program's print"
# The seeded random stream is deterministic in game too: seed 42's
# first two draws in [1, 100] are 55 and 78 (the unit-pinned stream).
run_program "$RX" "$RZ" 'math.randomseed(42) print(math.random(100), math.random(100))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '55\t78')" "the math randomseed program's print"
# The differential: the math programs ran only on the receiver; the
# third computer's screen is still the `nil` its timed receive printed
# in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the math programs"

echo "== AM: operator semantics — floor-modulo and floor division =="
# 0.2.29 (slice 30). The required leg: floor-modulo and floor division
# print exactly `1<TAB>-4` (5 columns, so the 16-column terminal does
# not wrap it). `SELFTEST=operators` expects `-1<TAB>-4`, so that
# assertion can fail at this phase.
OPERATORS_EXPECTED=$(printf '1\t-4')
if [ "$SELFTEST" = operators ]; then
    echo "  selftest operators: asserting the floor-modulo value reads -1 (must FAIL)"
    OPERATORS_EXPECTED=$(printf '%s\t%s' -1 -4)
fi
run_program "$RX" "$RZ" 'print(-5 % 3, -7 // 2)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$OPERATORS_EXPECTED" "the operators program's print(-5 % 3, -7 // 2)"
# One more adopted leg, exact: a zero divisor is not an error in the
# one-number-type subset — `%` answers NaN and `//` answers infinity,
# exactly as `/` and math.fmod already ride IEEE arithmetic.
run_program "$RX" "$RZ" 'print(5 % 0, 1 // 0)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'nan\tinf')" "the zero-divisor operators program's print(5 % 0, 1 // 0)"
# The differential: the operator programs ran only on the receiver; the
# third computer's screen is still the `nil` its timed receive printed in
# phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the operator programs"

echo "== AN: the os library — version, label, recorded clocks, queueEvent, sleep and power =="
# 0.2.30 (slice 31). The required leg (probe-pinned first element): the
# clock read twice prints their comparison, exactly `true`, so the
# 16-column terminal does not wrap it. `SELFTEST=os` expects `false`, so
# that assertion can fail at this phase.
OSLIB_EXPECTED="true"
if [ "$SELFTEST" = os ]; then
    echo "  selftest os: asserting the clock comparison reads false (must FAIL)"
    OSLIB_EXPECTED="false"
fi
run_program "$RX" "$RZ" 'local a = os.clock() local b = os.clock() print(b >= a)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$OSLIB_EXPECTED" "the os clock program's print(b >= a)"
run_program "$RX" "$RZ" 'print(os.version())'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "CraftOS 1.9" "the os version program's print(os.version())"
run_program "$RX" "$RZ" 'os.setComputerLabel("osprobe") print(os.getComputerLabel())'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "osprobe" "the os label program's print(os.getComputerLabel())"
run_program "$RX" "$RZ" 'print(os.computerLabel())'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "osprobe" "the os label alias program's print(os.computerLabel())"
run_program "$RX" "$RZ" 'local t = os.time() local d = os.day() local e = os.epoch() print(e >= d * 86400000, t >= 0, t < 24)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\ttrue\ttrue')" "the os ingame clock program's comparisons"
# queueEvent delivers on a later pass: the first pass suspends at the pull,
# the loopback folds in after the run, and the replayed pull answers once.
run_program "$RX" "$RZ" 'os.queueEvent("osprobe", 42) local e, v = os.pullEvent("osprobe") print(e, v)'
got=""
for _ in $(seq 1 60); do
    ctl wait 6 >/dev/null
    got=$(screen_lines_poll "$RX" "$RZ")
    [ "$got" = "$(printf 'osprobe\t42')" ] && break
done
echo "  the queueEvent program's screen after its loopback tick: $got"
expect_lines "$RX" "$RZ" "$(printf 'osprobe\t42')" "the queueEvent program's print(e, v)"
run_program "$RX" "$RZ" 'os.queueEvent("rawprobe", 7) local e, v = os.pullEventRaw("rawprobe") print(e, v)'
got=""
for _ in $(seq 1 60); do
    ctl wait 6 >/dev/null
    got=$(screen_lines_poll "$RX" "$RZ")
    [ "$got" = "$(printf 'rawprobe\t7')" ] && break
done
echo "  the pullEventRaw program's screen after its loopback tick: $got"
expect_lines "$RX" "$RZ" "$(printf 'rawprobe\t7')" "the pullEventRaw program's print(e, v)"
# sleep waits out its second on its own timer, then prints after.
run_program "$RX" "$RZ" 'print("before") os.sleep(1) print("after")'
got=""
for _ in $(seq 1 60); do
    ctl wait 6 >/dev/null
    got=$(screen_lines_poll "$RX" "$RZ")
    [ "$got" = "before|after" ] && break
done
echo "  the sleep program's screen after its second: $got"
expect_lines "$RX" "$RZ" "before|after" "the sleep program's print lines"
# The differential: the os programs ran only on the receiver; the third
# computer's screen is still the `nil` its timed receive printed in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the os programs"
# shutdown halts the pass (the `after` print never runs) and powers off.
run_program "$RX" "$RZ" 'print("shutting") os.shutdown() print("after")'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "shutting" "the shutdown program's screen (after never printed)"
[ "$(screen_field powered "$RX" "$RZ")" = "false" ] \
    || fail "the receiver did not power off at os.shutdown()"
echo "  the receiver powered off at os.shutdown(): powered false"
# reboot on the sender: the invocation reruns each tick, so the screen
# stays at the pre-reboot line.
run_program "$TBX" "$TBZ" 'print("booting") os.reboot()'
ctl wait 8 >/dev/null
expect_lines "$TBX" "$TBZ" "booting" "the reboot program's screen"

echo "== AO: the remaining metamethods — __len, __unm, __concat, comparisons, __tostring, the raw family and __newindex =="
# 0.2.31 (slice 32). The required leg (probe-pinned first element): a
# table whose __len answers 42 prints exactly `42` from #t.
# `SELFTEST=metamethods2` expects `43`, so that assertion can fail here.
METAMETHODS2_EXPECTED="42"
if [ "$SELFTEST" = metamethods2 ]; then
    echo "  selftest metamethods2: asserting #t through __len reads 43 (must FAIL)"
    METAMETHODS2_EXPECTED="43"
fi
# The receiver powered off at os.shutdown() in phase AN: load while off
# (it does not run), then power on so the harmless loaded program runs
# instead of the shutdown program.
load_program "$RX" "$RZ" 'print("awake")'
ctl chat "/computercraft power $RX $Y $RZ on" >/dev/null
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "awake" "the receiver powered back on for phase AO"
run_program "$RX" "$RZ" 'local t = setmetatable({}, {__len = function() return 42 end}) print(#t)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$METAMETHODS2_EXPECTED" "the __len program's print(#t)"
run_program "$RX" "$RZ" 'local t = setmetatable({}, {__unm = function() return 7 end}) print(-t)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "7" "the __unm program's print(-t)"
run_program "$RX" "$RZ" 'local a = setmetatable({}, {__concat = function() return "L" end}) local b = setmetatable({}, {__concat = function() return "R" end}) print(a .. "x", "x" .. b)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'L\tR')" "the __concat program's print"
# Two programs, not one: the chat line carrying the program caps at
# Minecraft's 256 characters, and the combined form truncated mid-call
# (the first AO run's parse error). __lt alone also proves the <=/>=
# fallback: a <= b is not (b < a), a >= b is not (a < b).
run_program "$RX" "$RZ" 'local mt = {__lt = function(a, b) return a.v < b.v end} local a = setmetatable({v = 1}, mt) local b = setmetatable({v = 2}, mt) print(a < b, a <= b) print(a > b, a >= b)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\ttrue|false\tfalse')" "the __lt/__le-fallback program's prints"
run_program "$RX" "$RZ" 'local mt = {__eq = function(a, b) return a.v == b.v end} local a = setmetatable({v = 1}, mt) local b = setmetatable({v = 1}, mt) print(a == b, a ~= b)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\tfalse')" "the __eq program's print"
run_program "$RX" "$RZ" 'local t = setmetatable({}, {__tostring = function() return "TS" end}) print(tostring(t)) print(t)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "TS|TS" "the __tostring program's prints"
run_program "$RX" "$RZ" 'local t = setmetatable({10, 20}, {__index = function() return 99 end, __len = function() return 42 end}) rawset(t, 3, 30) print(rawget(t, 3), t[3]) print(rawlen(t), #t)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '30\t30|3\t42')" "the rawget/rawset/rawlen program's prints"
run_program "$RX" "$RZ" 'local p = {} local t = setmetatable({}, {__newindex = p, __index = p}) t.x = 9 print(t.x, rawget(t, "x"))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '9\tnil')" "the __newindex table-form program's print"
run_program "$RX" "$RZ" 'local t = setmetatable({}, {__newindex = function(s, k, v) rawset(s, k, v) end}) t.x = 9 print(t.x)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "9" "the __newindex function-form program's print(t.x)"
run_program "$RX" "$RZ" 'local mt = {__lt = function(a, b) return a.v < b.v end} local t = {setmetatable({v = 3}, mt), setmetatable({v = 1}, mt), setmetatable({v = 2}, mt)} table.sort(t) print(t[1].v, t[2].v, t[3].v)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t2\t3')" "the table.sort __lt program's print"
# The differential: the metamethods2 programs ran only on the receiver;
# the third computer's screen is still the `nil` its timed receive
# printed in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the metamethods2 programs"

echo "== AP: coroutines — create/resume/yield/wrap/status under deterministic replay =="
# 0.2.32 (slice 33). The required leg (probe-pinned first element): a
# coroutine whose body yields 42 answers exactly `true<TAB>42` from
# the first resume. `SELFTEST=coroutines` expects `false<TAB>42`, so
# that assertion can fail here.
COROUTINES_EXPECTED="$(printf 'true\t42')"
if [ "$SELFTEST" = coroutines ]; then
    echo "  selftest coroutines: asserting the first resume reads false<TAB>42 (must FAIL)"
    COROUTINES_EXPECTED="$(printf 'false\t42')"
fi
run_program "$RX" "$RZ" 'local co = coroutine.create(function() coroutine.yield(42) end) local ok, v = coroutine.resume(co) print(ok, v)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$COROUTINES_EXPECTED" "the coroutine first-resume print(ok, v)"
run_program "$RX" "$RZ" 'local co = coroutine.create(function() for i = 1, 3 do coroutine.yield(i) end return "done" end) print(coroutine.resume(co)) print(coroutine.resume(co)) print(coroutine.status(co))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1|true\t2|suspended')" "the coroutine generator resumes and status"
run_program "$RX" "$RZ" 'local co = coroutine.create(function(a, b) local x = coroutine.yield(a + b) local y = coroutine.yield(x * 10) return y + 1 end) print(coroutine.resume(co, 3, 4)) print(coroutine.resume(co, 5)) print(coroutine.resume(co, 100))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t7|true\t50|true\t101')" "the coroutine resume-argument yields"
run_program "$RX" "$RZ" 'local w = coroutine.wrap(function() coroutine.yield(1) coroutine.yield(2) return 3 end) print(w()) print(w()) print(w())'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "1|2|3" "the coroutine.wrap yields and return"
run_program "$RX" "$RZ" 'local co = coroutine.create(function() error("boom") end) print(coroutine.resume(co)) print(coroutine.status(co))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\tboom|dead')" "the coroutine body-error resume and status"
run_program "$RX" "$RZ" 'local co = coroutine.create(function() return 1 end) coroutine.resume(co) local ok, m = coroutine.resume(co) print(ok) print(coroutine.status(co))'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "false|dead" "the dead coroutine resume"
run_program "$RX" "$RZ" 'local co = coroutine.create(function() print("A") coroutine.yield(1) print("B") coroutine.yield(2) print("C") end) coroutine.resume(co) coroutine.resume(co) coroutine.resume(co)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "A|B|C" "the coroutine segment prints exactly once each"
# The differential: the coroutine programs ran only on the receiver;
# the third computer's screen is still the `nil` its timed receive
# printed in phase Y.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the coroutine programs"

echo "== AQ: the term library — cursor writes, scroll, clear and size over the screen lines =="
# 0.2.33 (slice 34). The required leg (probe-pinned first element):
# term.clear, term.setCursorPos(1, 1) and term.write("hi") leave the
# screen exactly `hi`. `SELFTEST=term` expects `ho`, so that assertion
# can fail here. No screenshot leg: screen readouts only.
TERM_EXPECTED="hi"
if [ "$SELFTEST" = term ]; then
    echo "  selftest term: asserting the clear/write screen reads ho (must FAIL)"
    TERM_EXPECTED="ho"
fi
run_program "$RX" "$RZ" 'term.clear() term.setCursorPos(1, 1) term.write("hi")'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$TERM_EXPECTED" "the term clear/cursor/write screen"
run_program "$RX" "$RZ" 'term.write("hello") term.setCursorPos(2, 1) term.write("a") print(term.getCursorPos())'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'hallo|3\t1')" "the term overwrite and cursor position"
run_program "$RX" "$RZ" 'term.write("one") term.setCursorPos(1, 2) term.write("two") term.setCursorPos(1, 3) term.write("six") term.scroll(1) term.setCursorPos(1, 2) term.clearLine() term.write("x")'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "two|x" "the term scroll and clearLine"
run_program "$RX" "$RZ" 'print(term.getSize()) print(term.isColor()) local ok, e = pcall(function() term.setTextColour(1) end) print(ok, e) local ok2, e2 = pcall(function() return term.current() end) print(ok2, e2)'
ctl wait 4 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '16\t10|false|false\tterm.setTe|xtColour is bloc|ked(term-colour-|screen)|true\ttable')" "the term size, colour flag and blocked kin"
# The differential: the term programs ran only on the receiver; the
# third computer's screen is still its phase-Y `nil`.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the term programs"

echo "== AR: the monitors term surface — peripheral.call over per-monitor state =="
# 0.2.34 (slice 35). The required leg (probe-pinned first element): on a
# fresh monitor_normal at the receiver's right, clear + setCursorPos(1, 1)
# + write("hi") leaves the monitor screen exactly `hi` and answers
# getCursorPos (3, 1) through the receiver's own print. The advanced
# monitor at the back is the isolation differential. `SELFTEST=monitor-term`
# expects the monitor screen to read `ho`, so that assertion can fail here.
MONITORTERM_EXPECTED="hi"
if [ "$SELFTEST" = monitor-term ]; then
    echo "  selftest monitor-term: asserting the monitor screen reads ho (must FAIL)"
    MONITORTERM_EXPECTED="ho"
fi
ctl command "execute in minecraft:the_end run setblock $((RX + 1)) $Y $RZ ${MONITOR_NORMAL}[facing=west,state=none]" >/dev/null
ctl command "execute in minecraft:the_end run setblock $RX $Y $((RZ + 1)) ${MONITOR_ADVANCED}[facing=north,state=none]" >/dev/null
ctl wait 4 >/dev/null
[ "$(block_state $((RX + 1)) "$Y" "$RZ")" = "${MONITOR_NORMAL}[facing=west,state=none]" ] \
    || fail "the right monitor did not place (got '$(block_state $((RX + 1)) "$Y" "$RZ")')"
[ "$(block_state "$RX" "$Y" $((RZ + 1)))" = "${MONITOR_ADVANCED}[facing=north,state=none]" ] \
    || fail "the back monitor did not place (got '$(block_state "$RX" "$Y" $((RZ + 1)))')"
run_program "$RX" "$RZ" 'peripheral.call("right", "clear") peripheral.call("right", "setCursorPos", 1, 1) peripheral.call("right", "write", "hi") print(peripheral.call("right", "getCursorPos"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t1')" "the monitor write and cursor position"
expect_lines $((RX + 1)) "$RZ" "$MONITORTERM_EXPECTED" "the right monitor clear/cursor/write screen"
# Three programs, not one: the chat line caps at 256 characters and the
# combined form truncated mid-call (the first AR run's parse error, as
# phase AO recorded). The monitor state carries across them.
run_program "$RX" "$RZ" 'peripheral.call("right", "write", "hello") peripheral.call("right", "setCursorPos", 2, 1) peripheral.call("right", "write", "a") print(peripheral.call("right", "getCursorPos"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t1')" "the monitor overwrite and cursor position"
expect_lines $((RX + 1)) "$RZ" "hahello" "the right monitor after the overwrite program"
run_program "$RX" "$RZ" 'print(peripheral.call("right", "getSize")) print(peripheral.call("right", "isColor")) peripheral.call("right", "setTextScale", 2) print(peripheral.call("right", "getTextScale"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '16\t10|false|2')" "the monitor size, colour flag and text scale"
run_program "$RX" "$RZ" 'local ok, e = pcall(function() return peripheral.call("right", "setTextColor", 1) end) print(ok, e)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\tmonitor.se|tTextColor is bl|ocked(term-colou|r-screen)')" "the monitor blocked colour kin"
run_program "$RX" "$RZ" 'print(peripheral.call("back", "isColor")) print(peripheral.call("back", "getCursorPos"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true|1\t1')" "the back advanced monitor isColor and fresh cursor"
expect_lines "$RX" $((RZ + 1)) "" "the back monitor unchanged by the right monitor writes"
# The replay leg: the write lands before a timer suspension; the resumed
# pass replays from the invocation snapshot, so the write lands exactly
# once (cursor 4, monitor haxello) instead of twice.
run_program "$RX" "$RZ" 'peripheral.call("right", "write", "x") local id = os.startTimer(1) local e, t = os.pullEvent("timer") print(peripheral.call("right", "getCursorPos"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "" "the monitor timer program suspended silent before its second"
got=""
for _ in $(seq 1 60); do
    ctl wait 6 >/dev/null
    got=$(screen_lines_poll "$RX" "$RZ")
    [ "$got" = "$(printf '4\t1')" ] && break
done
echo "  the monitor timer program's screen after its due ticks: $got"
expect_lines "$RX" "$RZ" "$(printf '4\t1')" "the monitor timer program replayed the write exactly once (cursor)"
expect_lines $((RX + 1)) "$RZ" "haxello" "the right monitor after the replayed write"
# The differential: the monitor programs ran only on the receiver; the
# third computer's screen is still its phase-Y `nil`.
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the monitor programs"

echo "== AS: wrapped monitors + term.redirect/current over per-monitor state =="
# 0.2.35 (slice 36). The required leg (probe-pinned first element): wrap
# the right monitor, redirect print to it, and the monitor reads exactly
# `hi` with its cursor at (1, 2) after bios's newline, while
# term.current() is the wrapped table until the restore answers the same
# sentinel back. `SELFTEST=monitor-redirect` expects `ho`, failing here.
MONITORREDIRECT_EXPECTED="hi"
if [ "$SELFTEST" = monitor-redirect ]; then
    echo "  selftest monitor-redirect: asserting the redirected monitor reads ho (must FAIL)"
    MONITORREDIRECT_EXPECTED="ho"
fi
# Compact spacing: with the run-command prefix the line caps at 256
# characters (the spaced form truncated mid-string; phase AO's finding).
run_program "$RX" "$RZ" 'local m=peripheral.wrap("right")m.clear()m.setCursorPos(1,1)local old=term.redirect(m)local cur=term.current()print("hi")term.redirect(old)print(cur==m)print(term.current()==old)print(peripheral.call("right","getCursorPos"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true|true|1\t2')" "the redirect identity and restore prints"
expect_lines $((RX + 1)) "$RZ" "$MONITORREDIRECT_EXPECTED" "the right monitor after the redirected print"
# Routed term.*: the cursor write and the size/colour answers come from
# the monitor, captured while redirected and printed after the restore.
run_program "$RX" "$RZ" 'local m = peripheral.wrap("right") local old = term.redirect(m) term.setCursorPos(1, 1) term.write("ha") local w, h = term.getSize() local c = term.isColor() term.redirect(old) print(w, h, c)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '16\t10\tfalse')" "the routed term size and colour answers"
expect_lines $((RX + 1)) "$RZ" "ha" "the right monitor after the routed term write"
# The replay leg: the routed print lands before a timer suspension; the
# resumed pass replays from the invocation snapshot, so it lands once.
run_program "$RX" "$RZ" 'local m = peripheral.wrap("right") local old = term.redirect(m) print("once") local id = os.startTimer(1) local e, t = os.pullEvent("timer") term.redirect(old) print("done")'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "" "the redirect timer program suspended silent before its second"
got=""
for _ in $(seq 1 60); do
    ctl wait 6 >/dev/null
    got=$(screen_lines_poll "$RX" "$RZ")
    [ "$got" = "done" ] && break
done
echo "  the redirect timer program's screen after its due ticks: $got"
expect_lines "$RX" "$RZ" "done" "the redirect timer program replayed the print exactly once (receiver)"
expect_lines $((RX + 1)) "$RZ" "haonce" "the right monitor after the replayed routed print"
# wrap on a side with no peripheral answers nil, and term.native stays
# blocked(term-redirect) (slice 36's per-part verdict).
run_program "$RX" "$RZ" 'print(peripheral.wrap("top")) local ok, e = pcall(function() return term.native() end) print(ok, e)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'nil|false\tterm.nativ|e is blocked(ter|m-redirect)')" "the absent wrap and the blocked native kin"
# A target with no term fields redirects, then answers the stub wording.
run_program "$RX" "$RZ" 'local old = term.redirect({}) local ok, e = pcall(function() term.write("x") end) term.redirect(old) print(ok, e)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\tRedirect o|bject is missing| method write.')" "the missing-method stub wording"
# Isolation: the back advanced monitor was never redirected to, and the
# third computer is still its phase-Y nil.
expect_lines "$RX" $((RZ + 1)) "" "the back monitor unchanged by the redirected programs"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the redirect programs"

echo "== AT: the peripheral library — find/getMethods/isPresent/hasType/getName over the six sides =="
# 0.2.36 (slice 37). The probe-pinned first element: over the receiver's
# six sides in upstream NAMES order (bottom stone floor, top air, back
# advanced monitor, front air, right normal monitor, left modem),
# {peripheral.find("computercraft:monitor")} answers two wrapped tables,
# back first, and t[1].write("hi") lands on the back monitor.
# `SELFTEST=peripheral-find` expects the back monitor to read `ho`,
# failing here. Compact spacing keeps each chat line under the cap.
PERIPHERALFIND_EXPECTED="hi"
if [ "$SELFTEST" = peripheral-find ]; then
    echo "  selftest peripheral-find: asserting the back monitor reads ho (must FAIL)"
    PERIPHERALFIND_EXPECTED="ho"
fi
run_program "$RX" "$RZ" 'local t={peripheral.find("computercraft:monitor")}print(#t,peripheral.getName(t[1]),peripheral.getName(t[2]))t[1].clear()t[1].setCursorPos(1,1)t[1].write("hi")'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '2\tback\tright')" "the find count and side names"
expect_lines "$RX" $((RZ + 1)) "$PERIPHERALFIND_EXPECTED" "the back monitor after t[1].write"
expect_lines $((RX + 1)) "$RZ" "haonce" "the right monitor unchanged by t[1].write"
# The filtered find: name == "right" hands back only the right monitor,
# and the wrapped-table getType answers its namespaced type.
run_program "$RX" "$RZ" 'local m=peripheral.find("computercraft:monitor",function(n,w)return n=="right"end)m.clear()m.setCursorPos(1,1)m.write("hi")print(peripheral.getType(m))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "computercraft:mo|nitor" "the wrapped getType answer"
expect_lines $((RX + 1)) "$RZ" "hi" "the right monitor after the filtered find write"
# The side forms: presence, the bare and namespaced type spellings, the
# absent-side nil, and the method list (also through peripheral.call).
run_program "$RX" "$RZ" 'print(peripheral.isPresent("right"),peripheral.isPresent("top"))print(peripheral.hasType("right","monitor"),peripheral.hasType("right","computercraft:monitor"),peripheral.hasType("top","monitor"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\tfalse|true\ttrue\tnil')" "the isPresent and hasType answers"
run_program "$RX" "$RZ" 'local ms=peripheral.getMethods("right")print(#ms,ms[1])print(peripheral.getMethods("top"))print(peripheral.call("right","getMethods")[1])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '17\twrite|nil|write')" "the getMethods answers"
# A find for the modem type answers only the left modem, and getName on
# a plain table errors the bad-peripheral wording (compared in-program;
# the byte-exact message is unit-pinned).
run_program "$RX" "$RZ" 'local t={peripheral.find("computercraft:modem")}print(#t,peripheral.getName(t[1]),peripheral.getType(t[1]))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\tleft\tcomputerc|raft:modem')" "the modem find, getName and wrapped getType"
run_program "$RX" "$RZ" 'local ok,e=pcall(function()return peripheral.getName({})end)print(ok,e=="bad argument #1 (table is not a peripheral)")'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\ttrue')" "the bad-table getName wording"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the peripheral-library programs"

echo "== AU: the string pattern functions — match, find, gmatch and gsub =="
# 0.2.37 (slice 38). The probe-pinned first element:
# print(string.match("hello 42", "%d+")) prints exactly 42.
# `SELFTEST=patterns` expects 43, failing here. Compact spacing keeps
# each chat line under the cap.
PATTERNS_EXPECTED="42"
if [ "$SELFTEST" = patterns ]; then
    echo "  selftest patterns: asserting the match prints 43 (must FAIL)"
    PATTERNS_EXPECTED="43"
fi
run_program "$RX" "$RZ" 'print(string.match("hello 42","%d+"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PATTERNS_EXPECTED" "the match first element"
# Captures, find positions, and the gmatch iterator over the same rig.
run_program "$RX" "$RZ" 'print(string.match("key=val","(%w+)=(%w+)"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'key\tval')" "the match captures"
run_program "$RX" "$RZ" 'print(string.find("hello","ll"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t4')" "the find positions"
run_program "$RX" "$RZ" 'for w in string.gmatch("a1b22c333","%a%d+")do print(w)end'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "a1|b22|c333" "the gmatch words"
# gsub string replacement, a back-reference, and a balanced match.
run_program "$RX" "$RZ" 'print(string.gsub("hello 42","%d+","[%0]"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'hello [42]\t1')" "the gsub replacement"
run_program "$RX" "$RZ" 'print(string.match("abcabc","(%a+)%1"),string.match("f(a(b)c)d","%b()"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'abc\t(a(b)c)')" "the backref and balanced match"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pattern programs"

echo "== AV: method-call colon syntax — s:match, table methods, method definitions =="
# 0.2.38 (slice 39). The probe-pinned first element (verbatim shape from
# slice 38's Next slice): local s = "hello 42" print(s:match("%d+"))
# prints exactly 42. `SELFTEST=coloncall` expects 43, failing here.
# Compact spacing keeps each chat line under the cap.
COLONCALL_EXPECTED="42"
if [ "$SELFTEST" = coloncall ]; then
    echo "  selftest coloncall: asserting the colon match prints 43 (must FAIL)"
    COLONCALL_EXPECTED="43"
fi
run_program "$RX" "$RZ" 'local s="hello 42" print(s:match("%d+"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$COLONCALL_EXPECTED" "the colon match first element"
# String-library methods by colon, chained, and gmatch driving a
# generic for over a parenthesised literal receiver.
run_program "$RX" "$RZ" 'local s="hello 42" print(s:upper(),s:match("%d+"):len())'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'HELLO 42\t2')" "the colon upper and chained len"
run_program "$RX" "$RZ" 'for w in ("a1 b22"):gmatch("%a%d*") do print(w) end'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "a1|b22" "the colon gmatch words"
# A table method defined with the colon form receives its receiver as
# self, and an index chain ending in a string calls its methods.
run_program "$RX" "$RZ" 'local t={tag="T"} function t:m(x) return self.tag..x end print(t:m("!"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "T!" "the method definition and colon call"
run_program "$RX" "$RZ" 'local h={s="hello 42"} print(h.s:match("%d+"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "42" "the index-chain colon match"
# Multi-return expansion through a colon call, and the statement form.
run_program "$RX" "$RZ" 'local tp={pair=function(self) return 1,2 end} local x,y=tp:pair() print(x,y)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t2')" "the colon pair expansion"
run_program "$RX" "$RZ" 'local c=0 local t={m=function(self) c=c+1 end} t:m() print(c)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "1" "the colon statement form"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the colon programs"

echo "== AW: parenthesis-free call arguments — s:match \"%d+\", t:m{...}, plain sugar =="
# 0.2.39 (slice 40). The probe-pinned elements (verbatim from slice
# 39's Next slice): local s = "hello 42" print(s:match "%d+") prints
# exactly 42, and local t = {m = function(self, a) return a.x end}
# print(t:m{x = 9}) prints exactly 9. `SELFTEST=callsugar` expects 43
# for the first, failing here. Compact spacing keeps each chat line
# under the cap.
CALLSUGAR_EXPECTED="42"
if [ "$SELFTEST" = callsugar ]; then
    echo "  selftest callsugar: asserting the sugar colon match prints 43 (must FAIL)"
    CALLSUGAR_EXPECTED="43"
fi
run_program "$RX" "$RZ" 'local s="hello 42" print(s:match "%d+")'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CALLSUGAR_EXPECTED" "the sugar colon match first element"
run_program "$RX" "$RZ" 'local t={m=function(self,a)return a.x end} print(t:m{x=9})'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "9" "the sugar colon table element"
# Plain sugar: a named global, a local function value, a table argument,
# and a suffix chained after sugar.
run_program "$RX" "$RZ" 'print"hi"'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "hi" "the plain named sugar call"
run_program "$RX" "$RZ" 'local f=function(a)return a.x end print(f{x=9})'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "9" "the plain sugar table call"
run_program "$RX" "$RZ" 'local s="hello 42" print(s:match"%d+":len())'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "2" "the suffix chained after sugar"
run_program "$RX" "$RZ" 'local c=0 local f=function(a)c=c+1 end f"hi" print(c)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "1" "the plain sugar statement form"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the sugar programs"

echo "== AX: library tables as values — local s = string, stored math/table/os/peripheral =="
# 0.2.40 (slice 41). The probe-pinned elements (verbatim from slice
# 40's Next slice): local s = string print(s.upper("hi")) prints
# exactly HI, and print(string.upper("hi")) still prints exactly HI
# through the named door. `SELFTEST=libvalues` expects HO for the
# first, failing here. Compact spacing keeps each chat line under
# the cap.
LIBVALUES_EXPECTED="HI"
if [ "$SELFTEST" = libvalues ]; then
    echo "  selftest libvalues: asserting the stored string library upper prints HO (must FAIL)"
    LIBVALUES_EXPECTED="HO"
fi
run_program "$RX" "$RZ" 'local s=string print(s.upper("hi"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$LIBVALUES_EXPECTED" "the stored string library upper"
run_program "$RX" "$RZ" 'print(string.upper("hi"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "HI" "the named string library upper"
run_program "$RX" "$RZ" 'print(string)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "table" "the bare string library read"
run_program "$RX" "$RZ" 'local m=math print(m.floor(3.7),m.max(1,9,4))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t9')" "the stored math library floor and max"
run_program "$RX" "$RZ" 'local t={3,1,2} local tb=table tb.sort(t) print(t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t2\t3')" "the stored table library sort"
run_program "$RX" "$RZ" 'local o=os print(o.version())'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "CraftOS 1.9" "the stored os library version"
run_program "$RX" "$RZ" 'local p=peripheral print(p.getType("right"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "computercraft:mo|nitor" "the stored peripheral library getType"
run_program "$RX" "$RZ" 'local c=0 for k in pairs(string) do c=c+1 end print(c)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "13" "the string library enumeration count"
run_program "$RX" "$RZ" 'local ok,e=pcall(function()return string:upper("hi")end)print(ok,e=="bad argument #1 to '"'"'string.upper'"'"' (string expected, got table)")'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\ttrue')" "the library colon self refusal"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the library-value programs"

echo "== AY: remaining library tables as values — stored term/coroutine/rednet =="
# 0.2.41 (slice 42). The probe-pinned elements (verbatim from slice
# 41's Next slice): local t = term print(t.getSize()) prints exactly
# 16<TAB>10, and print(term.getSize()) still prints exactly 16<TAB>10
# through the named door. `SELFTEST=libvalues2` expects 16<TAB>11 for
# the first, failing here. Compact spacing keeps each chat line under
# the cap.
LIBVALUES2_EXPECTED=$(printf '16\t10')
if [ "$SELFTEST" = libvalues2 ]; then
    echo "  selftest libvalues2: asserting the stored term size prints 16<TAB>11 (must FAIL)"
    LIBVALUES2_EXPECTED=$(printf '16\t11')
fi
run_program "$RX" "$RZ" 'local t=term print(t.getSize())'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$LIBVALUES2_EXPECTED" "the stored term library size"
run_program "$RX" "$RZ" 'print(term.getSize())'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '16\t10')" "the named term library size"
run_program "$RX" "$RZ" 'local t=term t.write("hi")'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "hi" "the stored term library write"
run_program "$RX" "$RZ" 'print(term)print(coroutine)print(rednet)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "table|table|table" "the bare term/coroutine/rednet reads"
run_program "$RX" "$RZ" 'local c=coroutine local co=c.create(function()coroutine.yield(42)coroutine.yield(7)end)print(c.resume(co))print(c.resume(co))print(c.status(co))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t42|true\t7|suspended')" "the stored coroutine library resumes"
run_program "$RX" "$RZ" 'print(rednet.CHANNEL_BROADCAST)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "65535" "the rednet channel constant"
run_program "$RX" "$RZ" 'local c=0 for k in pairs(term) do c=c+1 end print(c)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "29" "the term library enumeration count"
# Stored rednet: the receiver suspends at a stored-table receive, the
# sender answers through its own stored table (phase X's wiring: the
# receiver's modem is on its left, the sender's on its right).
run_program "$RX" "$RZ" "local r=rednet r.open('left') local s,m=r.receive() print(s,m)"
ctl wait 8 >/dev/null
expect_lines "$RX" "$RZ" "" "the stored-rednet receiver suspended silent"
run_program "$TBX" "$TBZ" "local r=rednet r.open('right') print(r.send($RID,'stored')) print(r.CHANNEL_BROADCAST)"
stored_resumed=""
for _ in $(seq 1 60); do
    ctl wait 6 >/dev/null
    stored_resumed=$(screen_lines_poll "$RX" "$RZ")
    [ -n "$stored_resumed" ] && break
done
echo "  stored-rednet receiver screen after the send: $stored_resumed"
expect_lines "$RX" "$RZ" "$(printf '%s\tstored' "$SID")" "the stored rednet receiver's print(s, m)"
expect_lines "$TBX" "$TBZ" "$(printf 'true|65535')" "the stored rednet sender's send and constant"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the libvalues2 programs"

echo "== AZ: goto and labels — forward/backward jumps, end-of-block labels, loops and functions =="
# 0.2.42 (slice 43). The probe-pinned first element (verbatim from
# slice 42's Next slice): goto skip print("bad") ::skip:: print("ok")
# prints exactly ok. `SELFTEST=goto` expects bad for the first, failing
# here. Compact spacing keeps each chat line under the cap.
GOTO_EXPECTED="ok"
if [ "$SELFTEST" = goto ]; then
    echo "  selftest goto: asserting the forward goto prints bad (must FAIL)"
    GOTO_EXPECTED="bad"
fi
run_program "$RX" "$RZ" 'goto skip print("bad") ::skip:: print("ok")'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$GOTO_EXPECTED" "the forward goto skip"
run_program "$RX" "$RZ" 'local n=0 ::top:: n=n+1 if n<3 then goto top end print(n)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "3" "the backward goto loop"
run_program "$RX" "$RZ" 'local n=0 while n<3 do n=n+1 if n==2 then goto continue end print(n) ::continue:: end print("done")'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "1|3|done" "the end-of-block label continue idiom"
run_program "$RX" "$RZ" 'local function f() goto skip print("bad") ::skip:: return "ok" end print(f())'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "ok" "the goto inside a function to its own label"
run_program "$RX" "$RZ" 'while true do goto out end ::out:: print("ok")'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "ok" "the goto out of a loop to an outer label"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the goto programs"

echo "== BA: table mutation through pcall — closure, direct builtin, parameter alias, partial mutation, nested =="
# 0.2.43 (slice 44). The probe-pinned candidate (verbatim from slice
# 43's Next slice): local t = {3, 1, 2} pcall(function() table.sort(t)
# end) print(t[1], t[2], t[3]) prints exactly 1<TAB>2<TAB>3.
# `SELFTEST=pcallwriteback` expects the unsorted 3<TAB>2<TAB>1 for the
# first, failing here.
PWB_EXPECTED=$(printf '1\t2\t3')
if [ "$SELFTEST" = pcallwriteback ]; then
    echo "  selftest pcallwriteback: asserting the pcall sort prints unsorted 3|2|1 (must FAIL)"
    PWB_EXPECTED=$(printf '3\t2\t1')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} pcall(function() table.sort(t) end) print(t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PWB_EXPECTED" "the pcall closure-capture sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(table.sort,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall direct-builtin sort write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) table.sort(x) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall parameter-alias sort write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok,e=pcall(function(x) x[1]=9 error("x") end,t) print(ok,e,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\tx\t9\t1\t2')" "the pcall parameter partial mutation before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local inner=pcall(function(y) table.sort(y) end,x) return inner end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the nested pcall parameter-chain sort write-back"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-writeback programs"

echo "== BB: table mutation through pcall via intermediate locals and helper parameters =="
# 0.2.44 (slice 45). The probe-pinned candidate (verbatim from slice
# 44's Next slice): local t = {3, 1, 2} pcall(function(x) local y = x
# table.sort(y) end, t) print(t[1], t[2], t[3]) prints exactly
# 1<TAB>2<TAB>3. `SELFTEST=pcallalias` expects the unsorted
# 3<TAB>2<TAB>1 for the first, failing here.
PA_EXPECTED=$(printf '1\t2\t3')
if [ "$SELFTEST" = pcallalias ]; then
    echo "  selftest pcallalias: asserting the pcall sort prints unsorted 3|2|1 (must FAIL)"
    PA_EXPECTED=$(printf '3\t2\t1')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} pcall(function(x) local y=x table.sort(y) end,t) print(t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PA_EXPECTED" "the pcall intermediate-local sort"
run_program "$RX" "$RZ" 'local function g(y) table.sort(y) end local t={3,1,2} local ok=pcall(function(x) g(x) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall helper-parameter sort write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok,e=pcall(function(x) local y=x y[1]=9 error("x") end,t) print(ok,e,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\tx\t9\t1\t2')" "the pcall intermediate-local partial mutation before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) x={9} end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall parameter rebind left unadopted"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-alias programs"

echo "== BC: table mutation through pcall via a call return =="
# 0.2.45 (slice 46). The probe-pinned candidate (verbatim from slice
# 45's Next slice): local t = {3, 1, 2} local function id(y) return y
# end pcall(function(x) local y = id(x) table.sort(y) end, t)
# print(t[1], t[2], t[3]) prints exactly 1<TAB>2<TAB>3.
# `SELFTEST=pcallcallret` expects the unsorted 3<TAB>2<TAB>1 for the
# first, failing here. The table-field cousin minted at 0.2.46
# (slice 47, phase BD below) sorts here too.
CR_EXPECTED=$(printf '1\t2\t3')
if [ "$SELFTEST" = pcallcallret ]; then
    echo "  selftest pcallcallret: asserting the pcall sort prints unsorted 3|2|1 (must FAIL)"
    CR_EXPECTED=$(printf '3\t2\t1')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local function id(y) return y end pcall(function(x) local y=id(x) table.sort(y) end,t) print(t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CR_EXPECTED" "the pcall call-return sort"
run_program "$RX" "$RZ" 'local function two(a,b) return b,a end local t={3,1,2} local ok=pcall(function(x) local _,y=two(x,{9}) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall multi-return pick sort write-back"
run_program "$RX" "$RZ" 'local function id(y) return y end local function g(y) table.sort(y) end local t={3,1,2} local ok=pcall(function(x) local y=id(x) g(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall call-return helper-chain sort write-back"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok,e=pcall(function(x) local y=id(x) y[1]=9 error("x") end,t) print(ok,e,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\tx\t9\t1\t2')" "the pcall call-return partial mutation before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} table.sort(box.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall table-field sort write-back"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-callret programs"

echo "== BD: table mutation through pcall via a table field =="
# 0.2.46 (slice 47). The probe-pinned candidate (verbatim from slice
# 46's Next slice): local t = {3, 1, 2} pcall(function(x) local
# box = {v = x} table.sort(box.v) end, t) print(t[1], t[2], t[3])
# prints exactly 1<TAB>2<TAB>3. `SELFTEST=pcallfield` expects the
# unsorted 3<TAB>2<TAB>1 for the first, failing here. The call return
# into a constructor field was copy-local until slice 66 minted it
# (phase BU); it asserts the adopted sort here too.
PF_EXPECTED=$(printf '1\t2\t3')
if [ "$SELFTEST" = pcallfield ]; then
    echo "  selftest pcallfield: asserting the pcall field sort prints unsorted 3|2|1 (must FAIL)"
    PF_EXPECTED=$(printf '3\t2\t1')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} pcall(function(x) local box={v=x} table.sort(box.v) end,t) print(t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PF_EXPECTED" "the pcall table-field sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={w={v=x}} table.sort(box.w.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall nested table-field sort write-back"
run_program "$RX" "$RZ" 'local function s(u) table.sort(u) end local t={3,1,2} local ok=pcall(function(x) local box={v=x} s(box.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall field-through-helper sort write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} box.v[1]=9 end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t9\t1\t2')" "the pcall direct field mutation write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok,e=pcall(function(x) local box={v=x} box.v[1]=9 error("x") end,t) print(ok,e,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\tx\t9\t1\t2')" "the pcall field partial mutation before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} table.insert(box.v,9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall insert-through-field write-back"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) local box={v=id(x)} table.sort(box.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall call-return-into-field sort write-back"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-field programs"

echo "== BE: table mutation through pcall via a nested call argument =="
# 0.2.47 (slice 48). The probe-pinned candidate (verbatim from slice
# 47's Next slice): local t = {3, 1, 2} local function id(y) return y
# end pcall(function(x) local y = id(id(x)) table.sort(y) end, t)
# print(t[1], t[2], t[3]) prints exactly 1<TAB>2<TAB>3.
# `SELFTEST=pcallnested` expects the unsorted 3<TAB>2<TAB>1 for the
# first, failing here. Precision bounds stay copy-local, asserted
# unsorted: an equal-content distinct inner table, a fresh-copy inner
# return, and a nested call as the protected function's argument
# (blocked(pcall-table-writeback: call-return-alias:
# nested-call-arg: pcall-argument)).
PN_EXPECTED=$(printf '1\t2\t3')
if [ "$SELFTEST" = pcallnested ]; then
    echo "  selftest pcallnested: asserting the pcall nested sort prints unsorted 3|2|1 (must FAIL)"
    PN_EXPECTED=$(printf '3\t2\t1')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local function id(y) return y end pcall(function(x) local y=id(id(x)) table.sort(y) end,t) print(t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PN_EXPECTED" "the pcall nested-call sort"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) local y=id(id(id(x))) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall triple-nest sort write-back"
run_program "$RX" "$RZ" 'local function id(y) return y end local function s(u) table.sort(u) end local t={3,1,2} local ok=pcall(function(x) s(id(id(x))) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall nested-through-helper sort write-back"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok,e=pcall(function(x) local y=id(id(x)) y[1]=9 error("x") end,t) print(ok,e,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\tx\t9\t1\t2')" "the pcall nested partial mutation before the error"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) local y=id(id({3,1,2})) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall equal-content nested sort left copy-local"
run_program "$RX" "$RZ" 'local function id(y) return y end local function copy(y) return {y[1],y[2],y[3]} end local t={3,1,2} local ok=pcall(function(x) local y=id(copy(x)) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall fresh-copy inner sort left copy-local"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(z) table.sort(z) end,id(id(t))) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall nested-argument sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-nested programs"

echo "== BF: table mutation through pcall via a direct call argument =="
# 0.2.48 (slice 49). The probe-pinned candidate (verbatim from slice
# 48's Next slice): local t = {3, 1, 2} local function id(y) return y
# end pcall(function(x) table.sort(id(x)) end, t)
# print(t[1], t[2], t[3]) prints exactly 1<TAB>2<TAB>3.
# `SELFTEST=pcalldirect` expects the unsorted 3<TAB>2<TAB>1 for the
# first, failing here. Precision bounds stay copy-local, asserted
# unsorted: an equal-content distinct table, a fresh-copy return, and
# a direct call as the protected builtin's argument
# (blocked(pcall-table-writeback: call-return-alias:
# direct-call-arg: pcall-argument)).
PD_EXPECTED=$(printf '1\t2\t3')
if [ "$SELFTEST" = pcalldirect ]; then
    echo "  selftest pcalldirect: asserting the pcall direct sort prints unsorted 3|2|1 (must FAIL)"
    PD_EXPECTED=$(printf '3\t2\t1')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local function id(y) return y end pcall(function(x) table.sort(id(x)) end,t) print(t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PD_EXPECTED" "the pcall direct-call sort"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) table.sort(id(id(x))) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall direct double-nest sort write-back"
run_program "$RX" "$RZ" 'local function h(y) return y end local t={3,1,2} local ok=pcall(function(x) table.insert(h(x),9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall helper-return insert write-back"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok,e=pcall(function(x) table.insert(id(x),9) error("x") end,t) print(ok,e,#t,t[4])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\tx\t4\t9')" "the pcall direct partial mutation before the error"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) table.sort(id({3,1,2})) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall equal-content direct sort left copy-local"
run_program "$RX" "$RZ" 'local function copy(y) return {y[1],y[2],y[3]} end local t={3,1,2} local ok=pcall(function(x) table.sort(copy(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall fresh-copy direct sort left copy-local"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(table.sort,id(t)) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall direct-argument sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-direct programs"

echo "== BG: table mutation through pcall via a pcall-return alias =="
# 0.2.49 (slice 50). The probe-pinned candidate (verbatim from slice
# 49's Next slice): local t = {3, 1, 2} local ok = pcall(function(x)
# local ok2, y = pcall(function(z) return z end, x) table.sort(y)
# end, t) print(t[1], t[2], t[3]) prints exactly 1<TAB>2<TAB>3.
# `SELFTEST=pcallreturn` expects the unsorted 3<TAB>2<TAB>1 for the
# first, failing here. Precision bounds stay copy-local, asserted
# unsorted: an equal-content distinct return and a fresh-copy
# return. A registered field as the inner protected argument
# sorts since 0.2.50 (phase BH pins the candidate verbatim).
PR_EXPECTED=$(printf '1\t2\t3')
if [ "$SELFTEST" = pcallreturn ]; then
    echo "  selftest pcallreturn: asserting the pcall-return sort prints unsorted 3|2|1 (must FAIL)"
    PR_EXPECTED=$(printf '3\t2\t1')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return z end,x) table.sort(y) end,t) print(t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PR_EXPECTED" "the pcall pcall-return sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) local ok3,w=pcall(function(q) return q end,z) return w end,x) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall triple pcall-return sort write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return z end,x) table.insert(y,9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall-return insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok,e=pcall(function(x) local ok2,y=pcall(function(z) z[1]=9 error("x") return z end,x) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t9\t1\t2')" "the pcall-return partial mutation before the error"
run_program "$RX" "$RZ" 'local u={3,1,2} local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return u end,x) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall equal-content return sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return {z[1],z[2],z[3]} end,x) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall fresh-copy return sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local ok2,y=pcall(function(z) return z end,box.v) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall field-argument return sort write-back"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-return programs"

echo "== BH: table mutation through pcall via a pcall-return field argument =="
# 0.2.50 (slice 51). The probe-pinned candidate (verbatim from slice
# 50's Next slice): local t = {3, 1, 2} local ok = pcall(function(x)
# local box = {v = x} local ok2, y = pcall(function(z) return z end,
# box.v) table.sort(y) end, t) print(t[1], t[2], t[3]) prints exactly
# 1<TAB>2<TAB>3. `SELFTEST=pcallfieldarg` expects the unsorted
# 3<TAB>2<TAB>1 for the first, failing here. Precision bounds stay
# copy-local, asserted unsorted: a wrong field holding an
# equal-content distinct table and an equal-content field value. The
# field on a tracked root, copy-local through 0.2.81
# (blocked(pcall-table-writeback: call-return-alias:
# pcall-return: field-argument: tracked-root)), is minted at 0.2.82
# and asserted sorted here and in phase CP.
PF_EXPECTED=$(printf '1\t2\t3')
if [ "$SELFTEST" = pcallfieldarg ]; then
    echo "  selftest pcallfieldarg: asserting the pcall field-argument sort prints unsorted 3|2|1 (must FAIL)"
    PF_EXPECTED=$(printf '3\t2\t1')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local ok2,y=pcall(function(z) return z end,box.v) table.sort(y) end,t) print(t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PF_EXPECTED" "the pcall pcall-return field-argument sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={w={v=x}} local ok2,y=pcall(function(z) return z end,box.w.v) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall nested field-argument sort write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={} box.v=x local ok2,y=pcall(function(z) return z end,box.v) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall field-assignment argument sort write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local ok2=pcall(function(z) table.sort(z) end,box.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall direct field-argument sort write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local ok2,e=pcall(function(z) z[1]=9 error("x") end,box.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t9\t1\t2')" "the pcall field-argument partial mutation before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x,w={3,1,2}} local ok2,y=pcall(function(z) return z end,box.w) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall wrong-field argument sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v={3,1,2}} local ok2,y=pcall(function(z) return z end,box.v) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall equal-content field argument sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x local ok2,y=pcall(function(z) return z end,box.v) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall tracked-root field argument sort write-back (minted at 0.2.82, was copy-local through 0.2.81)"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-field-argument programs"

echo "== BI: table mutation through pcall via a nested-call pcall argument =="
# 0.2.51 (slice 52). The probe-pinned candidate (verbatim from slice
# 51's Next slice): local t = {3, 1, 2} local function id(y) return y
# end local ok = pcall(function(x) local ok2, y = pcall(function(z)
# return z end, id(x)) table.sort(y) end, t) print(t[1], t[2], t[3])
# prints exactly 1<TAB>2<TAB>3. `SELFTEST=pcallnestedarg` expects the
# unsorted 3<TAB>2<TAB>1 for the first, failing here. Precision
# bounds stay copy-local, asserted unsorted: an equal-content
# distinct table through the nested call, a fresh-copy nested
# return, and a truncation-first-fresh nested multi-return.
PN_EXPECTED=$(printf '1\t2\t3')
if [ "$SELFTEST" = pcallnestedarg ]; then
    echo "  selftest pcallnestedarg: asserting the pcall nested-call-argument sort prints unsorted 3|2|1 (must FAIL)"
    PN_EXPECTED=$(printf '3\t2\t1')
fi
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return z end,id(x)) table.sort(y) end,t) print(t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PN_EXPECTED" "the pcall nested-call-argument sort"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return z end,id(id(x))) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall nested double-nest sort write-back"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) local ok2=pcall(function(z) table.sort(z) end,id(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall direct nested-call-argument sort write-back"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) local ok2,e=pcall(function(z) z[1]=9 error("x") end,id(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t9\t1\t2')" "the pcall nested-call-argument partial mutation before the error"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) local other={3,1,2} local ok2,y=pcall(function(z) return z end,id(other)) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall equal-content nested-call argument sort left copy-local"
run_program "$RX" "$RZ" 'local function fresh(y) return {y[1],y[2],y[3]} end local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return z end,fresh(x)) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall fresh-copy nested-call argument sort left copy-local"
run_program "$RX" "$RZ" 'local function tf(y) return {3,1,2},y end local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return z end,tf(x)) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall truncation-first-fresh nested-call argument sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-nested-call-argument programs"

echo "== BJ: table mutation through pcall via a direct-call pcall argument =="
# 0.2.52 (slice 53). The probe-pinned candidate (verbatim from slice
# 52's Next slice): local t = {3, 1, 2} local function id(y) return y
# end local ok = pcall(function(x) pcall(table.sort, id(x)) end, t)
# print(t[1], t[2], t[3]) prints exactly 1<TAB>2<TAB>3.
# `SELFTEST=pcalldirectarg` expects the unsorted 3<TAB>2<TAB>1 for
# the first, failing here. Precision bounds stay copy-local,
# asserted unsorted: an equal-content distinct table through the
# direct call, a fresh-copy return, and a truncation-first-fresh
# multi-return.
PD_EXPECTED=$(printf '1\t2\t3')
if [ "$SELFTEST" = pcalldirectarg ]; then
    echo "  selftest pcalldirectarg: asserting the pcall direct-call-argument sort prints unsorted 3|2|1 (must FAIL)"
    PD_EXPECTED=$(printf '3\t2\t1')
fi
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,id(x)) end,t) print(t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PD_EXPECTED" "the pcall direct-call-argument sort"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,id(id(x))) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall direct-call double-nest sort write-back"
run_program "$RX" "$RZ" 'local function id(y) return y end local function h(y) return id(y) end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,h(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall direct-call helper-return sort write-back"
run_program "$RX" "$RZ" 'local function h(y) return y end local t={3,1,2} local ok=pcall(function(x) pcall(table.insert,h(x),9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall direct-call helper-return insert write-back"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok,e=pcall(function(x) pcall(table.sort,id(x)) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall direct-call-argument sort before the error"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,id({3,1,2})) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall equal-content direct-call argument sort left copy-local"
run_program "$RX" "$RZ" 'local function copy(y) return {y[1],y[2],y[3]} end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,copy(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall fresh-copy direct-call argument sort left copy-local"
run_program "$RX" "$RZ" 'local function tf(y) return {3,1,2},y end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,tf(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall truncation-first-fresh direct-call argument sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-direct-call-argument programs"

echo "== BK: table mutation through pcall via a nested tracked-second pcall argument =="
# 0.2.53 (slice 54). The probe-pinned candidate (verbatim from slice
# 53's Next slice in its wrapped form): local function two(y) return
# {9}, y end local t = {3, 1, 2} local ok = pcall(function(x)
# local ok2 = pcall(function(a, b) table.sort(b) end, two(x)) end,
# t) print(ok, t[1], t[2], t[3]) prints exactly true<TAB>1<TAB>2<TAB>3.
# `SELFTEST=pcallnestedsecond` expects the unsorted true<TAB>3<TAB>1<TAB>2
# for the first, failing here. Precision bounds stay copy-local,
# asserted unsorted: sorting through the fresh first parameter, a
# fresh second value, and an equal-content distinct second value.
PS_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallnestedsecond ]; then
    echo "  selftest pcallnestedsecond: asserting the pcall nested-second sort prints unsorted true|3|1|2 (must FAIL)"
    PS_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local function two(y) return {9},y end local t={3,1,2} local ok=pcall(function(x) local ok2=pcall(function(a,b) table.sort(b) end,two(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PS_EXPECTED" "the pcall nested-second-argument sort"
run_program "$RX" "$RZ" 'local function two(y) return {9},y end local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(a,b) return b end,two(x)) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall nested-second receiver sort write-back"
run_program "$RX" "$RZ" 'local function two(y) return {9},y end local function h(y) return two(y) end local t={3,1,2} local ok=pcall(function(x) local ok2=pcall(function(a,b) table.sort(b) end,h(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall nested-second helper-return sort write-back"
run_program "$RX" "$RZ" 'local function two(y) return {9},y end local t={3,1,2} local ok=pcall(function(x) local ok2=pcall(function(a,b) table.insert(b,9) end,two(x)) end,t) print(ok,#t,t[1],t[2],t[3],t[4])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t4\t3\t1\t2\t9')" "the pcall nested-second insert write-back"
run_program "$RX" "$RZ" 'local function two(y) return {9},y end local t={3,1,2} local ok,e=pcall(function(x) local ok2=pcall(function(a,b) table.sort(b) end,two(x)) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall nested-second sort before the error"
run_program "$RX" "$RZ" 'local function two(y) return {9},y end local t={3,1,2} local ok=pcall(function(x) local ok2=pcall(function(a,b) table.sort(a) end,two(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall nested-second wrong-parameter sort left copy-local"
run_program "$RX" "$RZ" 'local function two(y) return {9},{3,1,2} end local t={3,1,2} local ok=pcall(function(x) local ok2=pcall(function(a,b) table.sort(b) end,two(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall fresh second-value sort left copy-local"
run_program "$RX" "$RZ" 'local function two(y) return {9},{3,1,2} end local t={3,1,2} local ok=pcall(function(x) local other={3,1,2} local ok2=pcall(function(a,b) table.sort(b) end,two(other)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall equal-content second-value sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-nested-second programs"

echo "== BL: table mutation through pcall via a method-call nested pcall argument =="
# 0.2.54 (slice 55). The probe-pinned candidate (verbatim from slice
# 54's Next slice in its wrapped form): local obj = {} local function
# obj:two(y) return {9}, y end local t = {3, 1, 2} local ok =
# pcall(function(x) local ok2 = pcall(function(a, b) table.sort(b)
# end, obj:two(x)) end, t) print(ok, t[1], t[2], t[3]) prints exactly
# true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallmethodarg` expects the
# unsorted true<TAB>3<TAB>1<TAB>2 for the first, failing here.
# Precision bounds stay copy-local, asserted unsorted: sorting
# through the fresh first parameter, a fresh second value, and an
# equal-content distinct second value.
PM_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodarg ]; then
    echo "  selftest pcallmethodarg: asserting the pcall method-argument sort prints unsorted true|3|1|2 (must FAIL)"
    PM_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local obj={} function obj:two(y) return {9},y end local t={3,1,2} local ok=pcall(function(x) local ok2=pcall(function(a,b) table.sort(b) end,obj:two(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PM_EXPECTED" "the pcall method-argument sort"
run_program "$RX" "$RZ" 'local obj={} function obj:two(y) return {9},y end local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(a,b) return b end,obj:two(x)) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall method-argument receiver sort write-back"
run_program "$RX" "$RZ" 'local obj={} function obj:two(y) return {9},y end local function h(y) return obj:two(y) end local t={3,1,2} local ok=pcall(function(x) local ok2=pcall(function(a,b) table.sort(b) end,h(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall method-argument helper-return sort write-back"
run_program "$RX" "$RZ" 'local obj={} function obj:two(y) return {9},y end local t={3,1,2} local ok=pcall(function(x) local ok2=pcall(function(a,b) table.insert(b,9) end,obj:two(x)) end,t) print(ok,#t,t[1],t[2],t[3],t[4])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t4\t3\t1\t2\t9')" "the pcall method-argument insert write-back"
run_program "$RX" "$RZ" 'local obj={} function obj:two(y) return {9},y end local t={3,1,2} local ok,e=pcall(function(x) local ok2=pcall(function(a,b) table.sort(b) end,obj:two(x)) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall method-argument sort before the error"
run_program "$RX" "$RZ" 'local obj={} function obj:two(y) return {9},y end local t={3,1,2} local ok=pcall(function(x) local ok2=pcall(function(a,b) table.sort(a) end,obj:two(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-argument wrong-parameter sort left copy-local"
run_program "$RX" "$RZ" 'local obj={} function obj:two(y) return {9},{3,1,2} end local t={3,1,2} local ok=pcall(function(x) local ok2=pcall(function(a,b) table.sort(b) end,obj:two(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method fresh second-value sort left copy-local"
run_program "$RX" "$RZ" 'local obj={} function obj:two(y) return {9},{3,1,2} end local t={3,1,2} local ok=pcall(function(x) local other={3,1,2} local ok2=pcall(function(a,b) table.sort(b) end,obj:two(other)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method equal-content second-value sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-argument programs"

echo "== BM: table mutation through pcall via a method-call protected builtin argument =="
# 0.2.55 (slice 56). The probe-pinned candidate (verbatim from slice
# 55's Next slice): local obj = {} function obj:id(y) return y end
# local t = {3, 1, 2} local ok = pcall(function(x) pcall(table.sort,
# obj:id(x)) end, t) print(ok, t[1], t[2], t[3]) prints exactly
# true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallmethodbuiltin` expects the
# unsorted true<TAB>3<TAB>1<TAB>2 for the first, failing here.
# Precision bounds stay copy-local, asserted unsorted: a fresh
# method return and an equal-content distinct method argument.
PMB_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodbuiltin ]; then
    echo "  selftest pcallmethodbuiltin: asserting the pcall method-builtin sort prints unsorted true|3|1|2 (must FAIL)"
    PMB_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local obj={} function obj:id(y) return y end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,obj:id(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PMB_EXPECTED" "the pcall method-builtin sort"
run_program "$RX" "$RZ" 'local obj={} function obj:id(y) return y end local function h(y) return obj:id(y) end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,h(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall method-builtin helper-return sort write-back"
run_program "$RX" "$RZ" 'local obj={} function obj:id(y) return y end local t={3,1,2} local ok=pcall(function(x) pcall(table.insert,obj:id(x),9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall method-builtin insert write-back"
run_program "$RX" "$RZ" 'local obj={} function obj:id(y) return y end local t={3,1,2} local ok,e=pcall(function(x) pcall(table.sort,obj:id(x)) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall method-builtin sort before the error"
run_program "$RX" "$RZ" 'local obj={} function obj:give(y) return {3,1,2} end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,obj:give(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method fresh-return sort left copy-local"
run_program "$RX" "$RZ" 'local obj={} function obj:id(y) return y end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,obj:id({3,1,2})) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method equal-content argument sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-builtin programs"

echo "== BN: table mutation through pcall via a vararg method-call protected builtin argument =="
# 0.2.56 (slice 57). Candidate: local obj = {} function obj:id(...)
# return ... end local t = {3, 1, 2} local ok = pcall(function(x)
# pcall(table.sort, obj:id(x)) end, t) print(ok, t[1], t[2], t[3])
# prints exactly true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallmethodvararg`
# expects unsorted true<TAB>3<TAB>1<TAB>2, failing here. Bounds stay
# copy-local: fresh/equal-content vararg values and a pack picked
# into locals. (Helper-forward minted at 0.2.57 BO.)
PMV_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodvararg ]; then
    echo "  selftest pcallmethodvararg: asserting the pcall vararg-method sort prints unsorted true|3|1|2 (must FAIL)"
    PMV_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local obj={} function obj:id(...) return ... end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,obj:id(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PMV_EXPECTED" "the pcall vararg-method sort"
run_program "$RX" "$RZ" 'local obj={} function obj:id(...) return ... end local function s(u) return pcall(table.sort,obj:id(u)) end local t={3,1,2} local ok=pcall(function(x) s(x) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall vararg-method helper-receives sort write-back"
run_program "$RX" "$RZ" 'local obj={} function obj:id(...) return ... end local t={3,1,2} local ok=pcall(function(x) pcall(table.insert,obj:id(x),9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall vararg-method insert write-back"
run_program "$RX" "$RZ" 'local obj={} function obj:id(...) return ... end local t={3,1,2} local ok,e=pcall(function(x) pcall(table.sort,obj:id(x)) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall vararg-method sort before the error"
run_program "$RX" "$RZ" 'local obj={} function obj:give(...) return {3,1,2} end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,obj:give(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall vararg-method fresh-return sort left copy-local"
run_program "$RX" "$RZ" 'local obj={} function obj:id(...) return ... end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,obj:id({3,1,2})) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall vararg-method equal-content sort left copy-local"
run_program "$RX" "$RZ" 'local obj={} function obj:id(...) return ... end local function h(...) return obj:id(...) end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,h(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall vararg-method helper-forward sort write-back (0.2.57 BO flip)"
run_program "$RX" "$RZ" 'local obj={} function obj:pick(...) local a,b = ... return b end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,obj:pick(9,x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall vararg-method pick sort write-back (0.2.58 BQ flip)"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-vararg-method programs"

echo "== BO: table mutation through pcall via a plain vararg identity protected builtin argument =="
# 0.2.57 (slice 58). Candidate: local function idv(...) return ...
# end local t = {3, 1, 2} local ok = pcall(function(x)
# pcall(table.sort, idv(x)) end, t) print(ok, t[1], t[2], t[3])
# prints exactly true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallvarargdirect`
# expects unsorted true<TAB>3<TAB>1<TAB>2, failing here. Bounds stay
# copy-local: fresh/equal-content values and a pack picked into
# locals.
PVD_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallvarargdirect ]; then
    echo "  selftest pcallvarargdirect: asserting the pcall vararg-direct sort prints unsorted true|3|1|2 (must FAIL)"
    PVD_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local function idv(...) return ... end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,idv(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PVD_EXPECTED" "the pcall vararg-direct sort"
run_program "$RX" "$RZ" 'local function idv(...) return ... end local function h(...) return idv(...) end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,h(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall vararg-direct helper-forward sort write-back"
run_program "$RX" "$RZ" 'local function idv(...) return ... end local t={3,1,2} local ok=pcall(function(x) pcall(table.insert,idv(x),9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall vararg-direct insert write-back"
run_program "$RX" "$RZ" 'local function idv(...) return ... end local t={3,1,2} local ok,e=pcall(function(x) pcall(table.sort,idv(x)) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall vararg-direct sort before the error"
run_program "$RX" "$RZ" 'local function give(...) return {3,1,2} end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,give(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall vararg-direct fresh-return sort left copy-local"
run_program "$RX" "$RZ" 'local function idv(...) return ... end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,idv({3,1,2})) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall vararg-direct equal-content sort left copy-local"
run_program "$RX" "$RZ" 'local function pick(...) local a,b = ... return b end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,pick(9,x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall vararg-direct pick sort write-back (0.2.58 BQ flip)"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-vararg-direct programs"

echo "== BQ: table mutation through pcall via a vararg pack picked into locals =="
# 0.2.58 (slice 60). Candidate: local obj = {} function
# obj:pick(...) local a, b = ... return b end local t = {3, 1, 2}
# local ok = pcall(function(x) pcall(table.sort, obj:pick(9, x))
# end, t) print(ok, t[1], t[2], t[3]) prints exactly
# true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallpicklocals` expects
# unsorted true<TAB>3<TAB>1<TAB>2, failing here. Bounds stay
# copy-local: a fresh second pack value and a rebound picked
# local.
PPL_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallpicklocals ]; then
    echo "  selftest pcallpicklocals: asserting the pcall pick sort prints unsorted true|3|1|2 (must FAIL)"
    PPL_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local obj={} function obj:pick(...) local a,b = ... return b end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,obj:pick(9,x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PPL_EXPECTED" "the pcall pick sort"
run_program "$RX" "$RZ" 'local function pick(...) local a,b = ... return b end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,pick(9,x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall plain pick sort write-back"
run_program "$RX" "$RZ" 'local obj={} function obj:pick(...) local a,b = ... return b end local t={3,1,2} local ok=pcall(function(x) pcall(table.insert,obj:pick(9,x),9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall pick insert write-back"
run_program "$RX" "$RZ" 'local obj={} function obj:pick(...) local a,b = ... return b end local t={3,1,2} local ok,e=pcall(function(x) pcall(table.sort,obj:pick(9,x)) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall pick sort before the error"
run_program "$RX" "$RZ" 'local obj={} function obj:pick(...) local a,b = ... return b end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,obj:pick(9,{3,1,2})) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall pick fresh-second sort left copy-local"
run_program "$RX" "$RZ" 'local obj={} function obj:pick(...) local a,b = ... b={3,1,2} return b end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,obj:pick(9,x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall pick rebound sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-pick programs"

echo "== BR: table mutation through pcall via an indexed constructor-return element =="
# 0.2.59 (slice 62). Candidate: local function wrap(y) return {y}
# end local t = {3, 1, 2} local ok = pcall(function(x)
# pcall(table.sort, wrap(x)[1]) end, t) print(ok, t[1], t[2], t[3])
# prints exactly true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallcallindex`
# expects unsorted true<TAB>3<TAB>1<TAB>2, failing here. Bounds
# stay copy-local: fresh/equal-content elements and a computed
# key (0.2.60 mints the named-table field return at BS).
PCI_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallcallindex ]; then
    echo "  selftest pcallcallindex: asserting the pcall call-index sort prints unsorted true|3|1|2 (must FAIL)"
    PCI_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local function wrap(y) return {y} end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,wrap(x)[1]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PCI_EXPECTED" "the pcall call-index sort"
run_program "$RX" "$RZ" 'local function wrap(y) return {y} end local function h(y) return wrap(y)[1] end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,h(x)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall call-index helper-return sort write-back"
run_program "$RX" "$RZ" 'local function wrap(y) return {y} end local t={3,1,2} local ok=pcall(function(x) pcall(table.insert,wrap(x)[1],9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall call-index insert write-back"
run_program "$RX" "$RZ" 'local function wrap(y) return {y} end local t={3,1,2} local ok,e=pcall(function(x) pcall(table.sort,wrap(x)[1]) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall call-index sort before the error"
run_program "$RX" "$RZ" 'local function wrap(y) return {{3,1,2}} end local t={3,1,2} local ok=pcall(function(x) pcall(table.sort,wrap(x)[1]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall call-index fresh-element sort left copy-local"
run_program "$RX" "$RZ" 'local function wrap(y) return {y} end local t={3,1,2} local ok=pcall(function(x) local k=1 pcall(table.sort,wrap(x)[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall call-index computed-key sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-call-index programs"

echo "== BS: table mutation through pcall via a named-table field return =="
# 0.2.60 (slice 63). Candidate: local t = {3, 1, 2} local ok =
# pcall(function(x) local box = {v = x} local function get()
# return box end pcall(table.sort, get().v) end, t) print(ok,
# t[1], t[2], t[3]) prints exactly true<TAB>1<TAB>2<TAB>3.
# `SELFTEST=pcallfieldreturn` expects unsorted true<TAB>3<TAB>1<TAB>2,
# failing here. Bounds stay copy-local: a fresh equal-content
# field and a computed key.
PFR_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallfieldreturn ]; then
    echo "  selftest pcallfieldreturn: asserting the pcall field-return sort prints unsorted true|3|1|2 (must FAIL)"
    PFR_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local function get() return box end pcall(table.sort,get().v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PFR_EXPECTED" "the pcall field-return sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local function get() return box end local function h() return get().v end pcall(table.sort,h()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall field-return helper-return sort write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local function get() return box end pcall(table.insert,get().v,9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall field-return insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok,e=pcall(function(x) local box={v=x} local function get() return box end pcall(table.sort,get().v) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall field-return sort before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v={3,1,2}} local function get() return box end pcall(table.sort,get().v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall field-return fresh-field sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local function get() return box end local k="v" pcall(table.sort,get()[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall field-return computed-key sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-field-return programs"

echo "== BT: table mutation through pcall via a deep named-table field return =="
# 0.2.61 (slice 64). Candidate: local t = {3, 1, 2} local ok =
# pcall(function(x) local box = {w = {v = x}} local function get()
# return box end pcall(table.sort, get().w.v) end, t) print(ok,
# t[1], t[2], t[3]) prints exactly true<TAB>1<TAB>2<TAB>3.
# `SELFTEST=pcalldeepfieldreturn` expects unsorted
# true<TAB>3<TAB>1<TAB>2, failing here. Bounds stay copy-local:
# a fresh inner field and a computed inner key.
PDF_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcalldeepfieldreturn ]; then
    echo "  selftest pcalldeepfieldreturn: asserting the pcall deep-field-return sort prints unsorted true|3|1|2 (must FAIL)"
    PDF_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={w={v=x}} local function get() return box end pcall(table.sort,get().w.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PDF_EXPECTED" "the pcall deep-field-return sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={w={v=x}} local function get() return box end local function h() return get().w.v end pcall(table.sort,h()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall deep-field-return helper-return sort write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={w={v=x}} local function get() return box end pcall(table.insert,get().w.v,9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall deep-field-return insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok,e=pcall(function(x) local box={w={v=x}} local function get() return box end pcall(table.sort,get().w.v) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall deep-field-return sort before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={w={v={3,1,2}}} local function get() return box end pcall(table.sort,get().w.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall deep-field-return fresh-inner-field sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={w={v=x}} local function get() return box end local k="v" pcall(table.sort,get().w[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall deep-field-return computed-inner-key sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-deep-field-return programs"

echo "== BU: table mutation through pcall via a call return into a same-frame table field =="
# 0.2.62 (slice 66). Candidate: local function id(y) return y end local t =
# {3, 1, 2} local ok = pcall(function(x) local box = {v = id(x)}
# table.sort(box.v) end, t) print(ok, t[1], t[2], t[3]) prints exactly
# true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallcallintofield` expects unsorted
# true<TAB>3<TAB>1<TAB>2, failing here. Bounds stay copy-local: a
# fresh-copy return, an equal-content distinct return and a whole-field
# rebind after the call.
PCF_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallcallintofield ]; then
    echo "  selftest pcallcallintofield: asserting the pcall call-into-field sort prints unsorted true|3|1|2 (must FAIL)"
    PCF_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) local box={v=id(x)} table.sort(box.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PCF_EXPECTED" "the pcall call-into-field sort"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) local box={} box.v=id(x) table.sort(box.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall field-assignment sort write-back"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) local box={v=id(x)} table.insert(box.v,9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall call-into-field insert write-back"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok,e=pcall(function(x) local box={v=id(x)} table.sort(box.v) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall call-into-field sort before the error"
run_program "$RX" "$RZ" 'local function copy(y) return {y[1],y[2],y[3]} end local t={3,1,2} local ok=pcall(function(x) local box={v=copy(x)} table.sort(box.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall call-into-field fresh-copy sort left copy-local"
run_program "$RX" "$RZ" 'local function id(y) return y end local t={3,1,2} local ok=pcall(function(x) local box={v=id(x)} box.v={3,1,2} table.sort(box.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall call-into-field rebound sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-call-into-field programs"

echo "== BV: table mutation through pcall via a helper returning a registered field =="
# 0.2.63 (slice 67). Candidate: local function get(b) return b.v end local t =
# {3, 1, 2} local ok = pcall(function(x) local box = {v = x}
# local y = get(box) table.sort(y) end, t) print(ok, t[1], t[2], t[3]) prints
# exactly true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallhelperfield` expects unsorted
# true<TAB>3<TAB>1<TAB>2, failing here. Bounds stay copy-local: a fresh field,
# a rebound field, an equal-content unregistered twin and a computed argument.
PHF_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallhelperfield ]; then
    echo "  selftest pcallhelperfield: asserting the pcall helper-return-field sort prints unsorted true|3|1|2 (must FAIL)"
    PHF_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local function get(b) return b.v end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y=get(box) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PHF_EXPECTED" "the pcall helper-return-field sort"
run_program "$RX" "$RZ" 'local function get(b) return b.v end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y=get(box) table.insert(y,9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall helper-return-field insert write-back"
run_program "$RX" "$RZ" 'local function get2(a,b) return b.v end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y=get2(7,box) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall helper-return-field second-parameter sort"
run_program "$RX" "$RZ" 'local function get(b) return b.v end local t={3,1,2} local ok,e=pcall(function(x) local box={v=x} local y=get(box) table.sort(y) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall helper-return-field sort before the error"
run_program "$RX" "$RZ" 'local function get(b) return b.v end local t={3,1,2} local ok=pcall(function(x) local box={v={3,1,2}} local y=get(box) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall helper-return-field fresh-field sort left copy-local"
run_program "$RX" "$RZ" 'local function get(b) return b.v end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local twin={v={3,1,2}} local y=get(twin) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall helper-return-field unregistered twin sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-helper-field programs"

echo "== BW: table mutation through pcall via a call-returned field consumed by the receiving local =="
# 0.2.64 (slice 68). Candidate: local function whole(b) return b end local t =
# {3, 1, 2} local ok = pcall(function(x) local box = {v = x}
# local y = whole(box) table.sort(y.v) end, t) print(ok, t[1], t[2], t[3]) prints
# exactly true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallwholefield` expects unsorted
# true<TAB>3<TAB>1<TAB>2, failing here. Bounds stay copy-local: a fresh field
# and an equal-content twin; a helper chain forwards (slice 69) and a
# computed inner key adopts (slice 70).
PWF_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallwholefield ]; then
    echo "  selftest pcallwholefield: asserting the pcall whole-root-return sort prints unsorted true|3|1|2 (must FAIL)"
    PWF_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y=whole(box) table.sort(y.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PWF_EXPECTED" "the pcall whole-root-return sort"
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y y=whole(box) table.sort(y.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall whole-root-return assignment receiver sort"
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y=whole(box) table.insert(y.v,9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall whole-root-return insert write-back"
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local ok,e=pcall(function(x) local box={v=x} local y=whole(box) table.sort(y.v) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall whole-root-return sort before the error"
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local ok=pcall(function(x) local box={v={3,1,2}} local y=whole(box) table.sort(y.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall whole-root-return fresh-field sort left copy-local"
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local ok=pcall(function(x) local twin={v={3,1,2}} local y=whole(twin) table.sort(y.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall whole-root-return equal-content twin sort left copy-local"
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y=whole(box) local k="v" table.sort(y[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall whole-root-return computed-inner-key sort adopted"
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local function outer(b) return whole(b) end local ok=pcall(function(x) local box={v=x} local y=outer(box) table.sort(y.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall whole-root-return helper-chain sort forwarded"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-whole-root programs"

echo "== BX: table mutation through pcall via a call-returned field forwarded through a return =="
# 0.2.65 (slice 69). Candidate: local function w(b) return b end local
# function o(b) return w(b) end local t = {3, 1, 2} local ok =
# pcall(function(x) local box = {v = x} local y = o(box)
# table.sort(y.v) end, t) print(ok, t[1], t[2], t[3]) prints exactly
# true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallchainreturn` expects unsorted
# true<TAB>3<TAB>1<TAB>2, failing here. Bounds stay copy-local: an
# equal-content twin and a value before the forwarding call (the fields
# are aligned by value index).
PCR_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallchainreturn ]; then
    echo "  selftest pcallchainreturn: asserting the pcall chain-return-field sort prints unsorted true|3|1|2 (must FAIL)"
    PCR_EXPECTED=$(printf 'true\t3\t1\t2')
fi
# Every program stays under the chat line's 256-character cap (the command
# prefix counts), so no program is truncated mid-expression.
run_program "$RX" "$RZ" 'local function w(b) return b end local function o(b) return w(b) end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y=o(box) table.sort(y.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PCR_EXPECTED" "the pcall chain-return-field sort"
run_program "$RX" "$RZ" 'local function w(b) return b end local function o(b) return w(b) end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y=o(box) table.insert(y.v,9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall chain-return-field insert write-back"
run_program "$RX" "$RZ" 'local function w(b) return b end local function o(b) return w(b) end local t={3,1,2} local ok,e=pcall(function(x) local box={v=x} local y=o(box) table.sort(y.v) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall chain-return-field sort before the error"
run_program "$RX" "$RZ" 'local function w(b) return b end local function o(b) return w(b) end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y y=o(box) table.sort(y.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall chain-return-field assignment receiver sort"
run_program "$RX" "$RZ" 'local function w(b) return b end local t={3,1,2} local z={v={9,8}} local function o(b) return z, w(b) end local ok=pcall(function(x) local box={v=x} local y=o(box) table.sort(y.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall chain-return-field second-value-before alignment sort left copy-local"
run_program "$RX" "$RZ" 'local function w(b) return b end local function o(b) return w(b) end local t={3,1,2} local ok=pcall(function(x) local twin={v={3,1,2}} local y=o(twin) table.sort(y.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall chain-return-field equal-content twin sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-chain-return programs"

echo "== BY: table mutation through pcall via a computed inner key on a call-returned field =="
# 0.2.66 (slice 70). Candidate: local function whole(b) return b end local t =
# {3, 1, 2} local ok = pcall(function(x) local box = {v = x}
# local y = whole(box) local k = "v" table.sort(y[k]) end, t) print(ok, t[1],
# t[2], t[3]) prints exactly true<TAB>1<TAB>2<TAB>3.
# `SELFTEST=pcallcomputedkey` expects unsorted true<TAB>3<TAB>1<TAB>2, failing
# here. Bounds stay copy-local: a key that differs between registration and
# read. A key that arrived from a call return adopts: at the read it is a plain
# name holding the literal, indistinguishable from a literal key (stock Lua
# resolves it too).
PCK_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallcomputedkey ]; then
    echo "  selftest pcallcomputedkey: asserting the pcall computed-inner-key sort prints unsorted true|3|1|2 (selftest: must fail)"
    PCK_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y=whole(box) local k="v" table.sort(y[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PCK_EXPECTED" "the pcall computed-inner-key sort"
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y=whole(box) local k="v" table.insert(y[k],9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall computed-inner-key insert write-back"
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local ok,e=pcall(function(x) local box={v=x} local y=whole(box) local k="v" table.sort(y[k]) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall computed-inner-key sort before the error"
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y y=whole(box) local k="v" table.sort(y[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall computed-inner-key assignment receiver sort"
run_program "$RX" "$RZ" 'local function whole(b) return b end local t={3,1,2} local other={9,8} local ok=pcall(function(x) local box={v=x,w=other} local y=whole(box) local k="w" table.sort(y[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall computed-inner-key differing-key sort left copy-local"
run_program "$RX" "$RZ" 'local function whole(b) return b end local function pick() return "v" end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local y=whole(box) local k=pick() table.sort(y[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall computed-inner-key call-returned-key sort adopted"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-computed-key programs"

echo "== BZ: table mutation through pcall via a method returning its receiver's field =="
# 0.2.67 (slice 72). Candidate: local t = {3, 1, 2} local ok =
# pcall(function(x) local o = {v = x} o.get = function(self) return self.v
# end pcall(table.sort, o:get()) end, t) print(ok, t[1], t[2], t[3]) prints
# exactly true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallmethodfield` expects
# unsorted true<TAB>3<TAB>1<TAB>2, failing here. Bounds stay copy-local: a
# fresh receiver field and an equal-content twin. (The notes-tail shape
# `function obj:get()` + `o:get()` is not used: the method would not exist on
# the receiver - the stock-Lua oracle prints false<TAB>3<TAB>1<TAB>2 for it.)
PMF_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodfield ]; then
    echo "  selftest pcallmethodfield: asserting the pcall method-return-field sort prints unsorted true|3|1|2 (selftest: must fail)"
    PMF_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o={v=x} o.get=function(self) return self.v end pcall(table.sort,o:get()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PMF_EXPECTED" "the pcall method-return-field sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o={v=x} o.get=function(self) return self.v end pcall(table.insert,o:get(),9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall method-return-field insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o={v=x} o.get=function(self) return self.v end pcall(table.sort,o:get()) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall method-return-field sort before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o={v={3,1,2}} o.get=function(self) return self.v end pcall(table.sort,o:get()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-return-field fresh-field sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local twin={v={3,1,2}} twin.get=function(self) return self.v end pcall(table.sort,twin:get()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-return-field equal-content twin sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-field programs"

echo "== CA: table mutation through pcall via a method returning its argument's field =="
# 0.2.68 (slice 73). Candidate: local t = {3, 1, 2} local ok =
# pcall(function(x) local box = {v = x} local o = {} o.pass = function(self, b)
# return b.v end pcall(table.sort, o:pass(box)) end, t) print(ok, t[1], t[2],
# t[3]) prints exactly true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallmethodargfield`
# expects unsorted true<TAB>3<TAB>1<TAB>2, failing here. Bounds stay
# copy-local: a rebound argument field, a fresh field and an equal-content
# twin.
PMA_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodargfield ]; then
    echo "  selftest pcallmethodargfield: asserting the pcall method-argument-field sort prints unsorted true|3|1|2 (selftest: must fail)"
    PMA_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local o={} o.pass=function(self,b) return b.v end pcall(table.sort,o:pass(box)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PMA_EXPECTED" "the pcall method-argument-field sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local o={} o.pass=function(self,b) return b.v end pcall(table.insert,o:pass(box),9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall method-argument-field insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok,e=pcall(function(x) local box={v=x} local o={} o.pass=function(self,b) return b.v end pcall(table.sort,o:pass(box)) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall method-argument-field sort before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} box.v={3,1,2} local o={} o.pass=function(self,b) return b.v end pcall(table.sort,o:pass(box)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-argument-field rebound-field sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v={3,1,2}} local o={} o.pass=function(self,b) return b.v end pcall(table.sort,o:pass(box)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-argument-field fresh-field sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local twin={v={3,1,2}} local o={} o.pass=function(self,b) return b.v end pcall(table.sort,o:pass(twin)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-argument-field equal-content twin sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-argument-field programs"

echo "== CB: table mutation through pcall via a method returning its argument's computed-key field =="
# 0.2.69 (slice 74). Candidate: local t = {3, 1, 2} local ok =
# pcall(function(x) local box = {v = x} local o = {} o.pass = function(self,
# b) local k = 'v' return b[k] end pcall(table.sort, o:pass(box)) end, t)
# print(ok, t[1], t[2], t[3]) prints exactly true<TAB>1<TAB>2<TAB>3.
# `SELFTEST=pcallmethodargcomputed` expects unsorted true<TAB>3<TAB>1<TAB>2,
# failing here. Bounds stay copy-local: a differing key and a rebound
# argument field; a call-returned key is a plain name at the read and
# adopts (stock Lua resolves it too).
PMCK_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodargcomputed ]; then
    echo "  selftest pcallmethodargcomputed: asserting the pcall method-argument-computed-key sort prints unsorted true|3|1|2 (selftest: must fail)"
    PMCK_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local o={} o.pass=function(self,b) local k="v" return b[k] end pcall(table.sort,o:pass(box)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PMCK_EXPECTED" "the pcall method-argument-computed-key sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local o={} o.pass=function(self,b) local k="v" return b[k] end pcall(table.insert,o:pass(box),9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall method-argument-computed-key insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok,e=pcall(function(x) local box={v=x} local o={} o.pass=function(self,b) local k="v" return b[k] end pcall(table.sort,o:pass(box)) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall method-argument-computed-key sort before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local o={} local function pick() return "v" end o.pass=function(self,b) local k=pick() return b[k] end pcall(table.sort,o:pass(box)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall method-argument-computed-key call-returned key adopts at the read"
run_program "$RX" "$RZ" 'local function pass(b) return b end local t={3,1,2} local ok=pcall(function(x) local box={v=x} local k="v" local y=pass(box[k]) table.sort(y) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the computed argument through a helper adopts"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o={v=x} o.getk=function(self,k) return self[k] end pcall(table.sort,o:getk("v")) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the method parameter computed key adopts"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} box.v={3,1,2} local o={} o.pass=function(self,b) local k="v" return b[k] end pcall(table.sort,o:pass(box)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-argument-computed-key rebound-field sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-argument-computed-key programs"

echo "== CC: table mutation through pcall via a method's non-first multi-return field consumed by the second parameter =="
# 0.2.70 (slice 75). Candidate: local t = {3, 1, 2} local ok =
# pcall(function(x) local o = {v = x} o.pair = function(self) return {9},
# self.v end pcall(function(a, b) table.sort(b) end, o:pair()) end, t)
# print(ok, t[1], t[2], t[3]) prints exactly true<TAB>1<TAB>2<TAB>3.
# `SELFTEST=pcallmethodsecond` expects unsorted true<TAB>3<TAB>1<TAB>2,
# failing here. Bounds stay copy-local: a rebound second parameter and an
# equal-content twin as the second value.
PM2_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodsecond ]; then
    echo "  selftest pcallmethodsecond: asserting the pcall method-second-return sort prints unsorted true|3|1|2 (selftest: must fail)"
    PM2_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o={v=x} o.pair=function(self) return {9}, self.v end pcall(function(a,b) table.sort(b) end, o:pair()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PM2_EXPECTED" "the pcall method-second-return sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o={v=x} o.pair=function(self) return {9}, self.v end pcall(function(a,b) table.insert(b,9) end, o:pair()) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall method-second-return insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local o={} o.pair=function(self) return {9}, box end pcall(function(a,b) table.sort(b.v) end, o:pair()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall method-second-return parameter field sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok,e=pcall(function(x) local o={v=x} o.pair=function(self) return {9}, self.v end pcall(function(a,b) table.sort(b) end, o:pair()) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall method-second-return sort before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o={v=x} o.pair=function(self) return {9}, self.v end pcall(function(a,b) b={3,1,2} table.sort(b) end, o:pair()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-second-return rebound-parameter sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o={v=x} o.pair=function(self) return {9}, {3,1,2} end pcall(function(a,b) table.sort(b) end, o:pair()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-second-return equal-content twin sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-second-return programs"

echo "== CD: table mutation through pcall via a method returning its argument's call-keyed field =="
# 0.2.71 (slice 76). Candidate: local t={3,1,2} local ok =
# pcall(function(x) local bx={v=x} local o={} local p=function() return "v"
# end o.f=function(_,b) return b[p()] end pcall(table.sort,o:f(bx)) end,t)
# print(ok,t[1],t[2],t[3]) prints exactly true<TAB>1<TAB>2<TAB>3.
# `SELFTEST=pcallmethodargkeycall` expects unsorted true<TAB>3<TAB>1<TAB>2,
# failing here. Bounds stay copy-local: a differing key, a rebound key local
# and an equal-content twin. (Short names and short programs on purpose: a
# vanilla chat line is capped at 256 characters, so the longest program must
# stay well below it.)
PMCALL_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodargkeycall ]; then
    echo "  selftest pcallmethodargkeycall: asserting the pcall method-argument-key-call sort prints unsorted true|3|1|2 (selftest: must fail)"
    PMCALL_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local bx={v=x} local o={} local p=function() return "v" end o.f=function(_,b) return b[p()] end pcall(table.sort,o:f(bx)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$PMCALL_EXPECTED" "the pcall method-argument-key-call sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local bx={v=x} local o={} local p=function() return "v" end o.f=function(_,b) return b[p()] end pcall(table.insert,o:f(bx),9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall method-argument-key-call insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok,e=pcall(function(x) local bx={v=x} local o={} local p=function() return "v" end o.f=function(_,b) return b[p()] end pcall(table.sort,o:f(bx)) error(7) end,t) print(ok,e,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t7\t1\t2\t3')" "the pcall method-argument-key-call sort before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local bx={v=x,w={3,1,2}} local o={} local p=function() return "w" end o.f=function(_,b) return b[p()] end pcall(table.sort,o:f(bx)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-argument-key-call differing-key sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local bx={v=x,w={9,8}} local k="v" local o={} local p=function() return k end o.f=function(_,b) return b[p()] end k="w" pcall(table.sort,o:f(bx)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-argument-key-call rebound-key sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local twin={v={3,1,2}} local o={} local p=function() return "v" end o.f=function(_,b) return b[p()] end pcall(table.sort,o:f(twin)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-argument-key-call equal-content twin sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-argument-key-call programs"

echo "== CE: table mutation through pcall via a method called on a call result =="
# 0.2.72 (slice 77). Candidate: local t={3,1,2} local ok=pcall(function(x)
# local b={v=x} local o={} o.f=function(_,y) return y.v end local function
# g() return o end pcall(table.sort,g():f(b)) end,t) print(ok,t[1],t[2],t[3])
# prints exactly true<TAB>1<TAB>2<TAB>3.
# `SELFTEST=pcallmethodcallresultreceiver` expects unsorted true<TAB>3<TAB>1<TAB>2,
# failing here. The second program is the receiver's own registered field
# read through the call result; the third pins a fresh receiver as
# copy-local. (Short names and short programs on purpose: a vanilla chat line
# is capped at 256 characters.)
CERR_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodcallresultreceiver ]; then
    echo "  selftest pcallmethodcallresultreceiver: asserting the pcall method-call-result-receiver sort prints unsorted true|3|1|2 (selftest: must fail)"
    CERR_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local b={v=x} local o={} o.f=function(_,y) return y.v end local function g() return o end pcall(table.sort,g():f(b)) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CERR_EXPECTED" "the pcall method-call-result-receiver sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local function mk(v) return {v=v,f=function(self) return self.v end} end local ok=pcall(function(x) pcall(table.sort,mk(x):f()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall method-call-result receiver own-field sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local function mk() return {v={3,1,2},f=function(self) return self.v end} end local ok=pcall(function(x) pcall(table.sort,mk(x):f()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-call-result receiver fresh-field sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-call-result-receiver programs"

echo "== CF: table mutation through pcall via a method on a call result whose field sits on a tracked root =="
# 0.2.73 (slice 78). Candidate: local t={3,1,2} local ok=pcall(function(x)
# local o=x o.v=x o.g=function(s) return s.v end local function m() return o
# end pcall(table.sort,m():g()) end,t) print(ok,t[1],t[2],t[3]) prints
# exactly true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallmethodtrackedroot` expects
# unsorted true<TAB>3<TAB>1<TAB>2, failing here. Bounds stay copy-local: a
# twin field on the root and a rebound root. (Short names and short
# programs on purpose: a vanilla chat line is capped at 256 characters.)
CTR_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodtrackedroot ]; then
    echo "  selftest pcallmethodtrackedroot: asserting the pcall method-tracked-root sort prints unsorted true|3|1|2 (selftest: must fail)"
    CTR_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o=x o.v=x o.g=function(s) return s.v end local function m() return o end pcall(table.sort,m():g()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CTR_EXPECTED" "the pcall method-tracked-root sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o=x o.v=x o.w={9,8} o.g=function(s) return s.v end local function m() return o end pcall(table.sort,m():g()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall method-tracked-root registered-beside-fresh-field sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o=x o.v=x o.g=function(s) return s.v end local function m() return o end pcall(table.insert,m():g(),9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall method-tracked-root insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o=x o.v=x o.w={3,1,2} o.g=function(s) return s.w end local function m() return o end pcall(table.sort,m():g()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-tracked-root twin-field sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o=x o.v=x o.g=function(s) return s.v end local f={v={3,1,2}} f.g=o.g o=f local function m() return o end pcall(table.sort,m():g()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-tracked-root rebound-root sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-tracked-root programs"

echo "== CG: table mutation through pcall via a method returning the whole receiver =="
# 0.2.73 evidence (no product change). Candidate: local t={3,1,2} local ok =
# pcall(function(x) local o={v=x} o.g=function(s) return s end
# pcall(table.sort,o:g()) end,t) print(ok,t[1],t[2],t[3]) prints exactly
# true<TAB>3<TAB>1<TAB>2 - the receiver is a fresh table holding x at [v], so
# sorting it does not touch the protected argument, and stock Lua 5.5.1
# prints the same (probed: the earlier notes-tail claim of true 1 2 3 was
# wrong). `SELFTEST=pcallmethodwholeroot` expects the hypothetical mint
# true<TAB>1<TAB>2<TAB>3, failing here. Root receivers (the receiver is the
# tracked table itself) do adopt and stay asserted beside it.
CWR_EXPECTED=$(printf 'true\t3\t1\t2')
if [ "$SELFTEST" = pcallmethodwholeroot ]; then
    echo "  selftest pcallmethodwholeroot: asserting the pcall whole-root-return sort prints minted true|1|2|3 (selftest: must fail)"
    CWR_EXPECTED=$(printf 'true\t1\t2\t3')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o={v=x} o.g=function(s) return s end pcall(table.sort,o:g()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CWR_EXPECTED" "the pcall whole-root-return sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o=x o.g=function(s) return s end pcall(table.sort,o:g()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall whole-root-return tracked-receiver sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o=x o.v=x o.g=function(s) return s end pcall(table.sort,o:g()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall whole-root-return snapshot-field receiver sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o=x o.g=function(s) return s end pcall(table.insert,o:g(),9) end,t) print(ok,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall whole-root-return insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local o={v={3,1,2}} o.g=function(s) return s end pcall(table.sort,o:g()) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall whole-root-return equal-content twin sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-whole-root-return programs"

echo "== CH: table mutation through a method returning the root forwarded by a call =="
# 0.2.74 (slice 80). Candidate: local t={3,1,2} local k=pcall(function(x)
# local o=x o.v=x local function d(y) return y end o.get=function(s)
# return d(s) end local function m() return o end
# pcall(table.sort,m():get()) end,t) print(k,t[1],t[2],t[3]) prints
# exactly true<TAB>1<TAB>2<TAB>3. `SELFTEST=pcallmethodforwardedroot` expects
# unsorted true<TAB>3<TAB>1<TAB>2, failing here. Bounds stay copy-local: an
# equal-content twin wrapper, a rebound root and a call returning a fresh
# table. (Short names and short programs on purpose: a vanilla chat line is
# capped at 256 characters, and the /computercraft prefix counts.)
CFR_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodforwardedroot ]; then
    echo "  selftest pcallmethodforwardedroot: asserting the pcall method-forwarded-root sort prints unsorted true|3|1|2 (selftest: must fail)"
    CFR_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local o=x o.v=x local function d(y) return y end o.get=function(s) return d(s) end local function m() return o end pcall(table.sort,m():get()) end,t) print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CFR_EXPECTED" "the pcall method-forwarded-root sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local o=x o.v=x local function d(y) return y end o.get=function(s) return d(s) end local function m() return o end pcall(table.insert,m():get(),9) end,t) print(k,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall method-forwarded-root insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y) return y end local k=pcall(function(x) local o=x o.v=x o.get=function(s) return s.v end local function m() return d(o) end pcall(table.sort,m():get()) end,t) print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall method-forwarded-root snapshot-field sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local o={v={3,1,2}} local function d(y) return y end o.get=function(s) return d(s) end local function m() return o end pcall(table.sort,m():get()) end,t) print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-forwarded-root equal-content twin sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local o=x local function d(y) return y end o.g=function(s) return d(s) end o={v={3,1,2},g=o.g} local function m() return o end pcall(table.sort,m():g()) end,t) print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-forwarded-root rebound-root sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local function d(y) return y end local function m() local o={v={3,1,2}} o.get=function(s) return d(s) end return o end pcall(table.sort,m():get()) end,t) print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-forwarded-root fresh call return sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local o=x o.v=x local function d(y) return y end o.get=function(s) return d(s) end local function m() return o end pcall(table.sort,m():get()) error(7) end,t) print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall method-forwarded-root sort before the error"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-forwarded-root programs"

echo "== CI: table mutation through a call result as another call's argument =="
# 0.2.75 (slice 81). Candidate: local t={3,1,2} local function d(y)return y end
# local k=pcall(function(x) local o=x o.v=x o.g=function(s)return s.v end
# local function m()return d(d(o))end pcall(table.sort,m():g())end,t)
# print(k,t[1],t[2],t[3]) prints exactly true<TAB>1<TAB>2<TAB>3.
# `SELFTEST=pcallmethodchainedroot` expects unsorted true<TAB>3<TAB>1<TAB>2,
# failing here. Bounds stay copy-local: an equal-content twin wrapper, a
# rebound root and a call returning a fresh table. (Short names on purpose:
# a vanilla chat line is capped at 256 characters.)
CCR_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodchainedroot ]; then
    echo "  selftest pcallmethodchainedroot: asserting the pcall method-chained-root sort prints unsorted true|3|1|2 (selftest: must fail)"
    CCR_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y)return y end local k=pcall(function(x) local o=x o.v=x o.g=function(s)return s.v end local function m()return d(d(o))end pcall(table.sort,m():g())end,t)print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CCR_EXPECTED" "the pcall method-chained-root sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y)return y end local k=pcall(function(x) local o=x o.v=x o.g=function(s)return s.v end local function m()return d(d(o))end pcall(table.insert,m():g(),9)end,t)print(k,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall method-chained-root insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y)return y end local k=pcall(function(x) local o=x o.v=x o.g=function(s)return s.v end local function m()return d(d(o))end pcall(table.sort,m():g()) error(7)end,t)print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall method-chained-root sort before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y)return y end local k=pcall(function(x) local o={v={3,1,2}} o.g=function(s)return s.v end local function m()return d(d(o))end pcall(table.sort,m():g())end,t)print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-chained-root equal-content twin sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y)return y end local k=pcall(function(x) local o=x o.g=function(s)return s.v end o={v={3,1,2},g=o.g} local function m()return d(d(o))end pcall(table.sort,m():g())end,t)print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-chained-root rebound-root sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y)return y end local k=pcall(function(x) local function m() local o={v={3,1,2}} o.g=function(s)return s.v end return d(d(o))end pcall(table.sort,m():g())end,t)print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-chained-root fresh call return sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-chained-root programs"

echo "== CJ: table mutation through a call in a non-last return slot =="
# 0.2.76 (slice 82). Candidate: local t={3,1,2} local function d(y)return y
# end local k=pcall(function(x) local o=x o.v=x o.g=function(s)return s.v end
# local function m()return d(o),9 end pcall(table.sort,m():g())end,t)
# print(k,t[1],t[2],t[3]) prints exactly true<TAB>1<TAB>2<TAB>3.
# `SELFTEST=pcallmethodnonlastreturn` expects unsorted true<TAB>3<TAB>1<TAB>2,
# failing here. Bounds stay copy-local: an equal-content twin wrapper, a
# rebound root and a call returning a fresh table. (Short names on purpose:
# a vanilla chat line is capped at 256 characters.)
CNR_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallmethodnonlastreturn ]; then
    echo "  selftest pcallmethodnonlastreturn: asserting the pcall method-non-last-return sort prints unsorted true|3|1|2 (selftest: must fail)"
    CNR_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y)return y end local k=pcall(function(x) local o=x o.v=x o.g=function(s)return s.v end local function m()return d(o),9 end pcall(table.sort,m():g())end,t)print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CNR_EXPECTED" "the pcall method-non-last-return sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y)return y end local k=pcall(function(x) local o=x o.v=x o.g=function(s)return s.v end local function m()return d(o),9 end pcall(table.insert,m():g(),9)end,t)print(k,t[1],t[2],t[3],#t)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2\t4')" "the pcall method-non-last-return insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y)return y end local k=pcall(function(x) local o=x o.v=x o.g=function(s)return s.v end local function m()return d(o),9 end pcall(table.sort,m():g()) error(7)end,t)print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall method-non-last-return sort before the error"
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y)return y end local k=pcall(function(x) local o={v={3,1,2}} o.g=function(s)return s.v end local function m()return d(o),9 end pcall(table.sort,m():g())end,t)print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-non-last-return equal-content twin sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y)return y end local k=pcall(function(x) local o=x o.g=function(s)return s.v end o={v={3,1,2},g=o.g} local function m()return d(o),9 end pcall(table.sort,m():g())end,t)print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-non-last-return rebound-root sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local function d(y)return y end local k=pcall(function(x) local function m() local o={v={3,1,2}} o.g=function(s)return s.v end return d(o),9 end pcall(table.sort,m():g())end,t)print(k,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall method-non-last-return fresh call return sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-non-last-return programs"

# The frame for this slice: the arena after the CJ programs ran. It is
# read-open against the parsed terminal assertions (which stay the evidence);
# the screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cj-nonlastreturn.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cj-nonlastreturn.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CK: table mutation through pcall via a method returning its whole receiver =="
# 0.2.77 (slice 83). Candidate: local t={3,1,2} local k=pcall(function(x)
# local o={3,1,2,v=x} o.g=function(s) return s end pcall(table.sort,o:g())
# print(o[1],o[2],o[3]) end,t) print(k) prints exactly 1<TAB>2<TAB>3 then true
# (stock Lua sorts the receiver itself; the write-back target is a method-call
# expression with no slot, so the sorted copy used to be dropped).
# `SELFTEST=pcallmethodreceiverwriteback` expects the unsorted 3|1|2 then
# true, failing here. Bounds: an equal-content twin return stays copy-local;
# a rebound receiver sorts its own (new) table. (Short names on purpose: a
# vanilla chat line is capped at 256 characters.)
CKR_EXPECTED=$(printf '1\t2\t3|true')
if [ "$SELFTEST" = pcallmethodreceiverwriteback ]; then
    echo "  selftest pcallmethodreceiverwriteback: asserting the pcall method-receiver sort prints unsorted 3|1|2 then true (selftest: must fail)"
    CKR_EXPECTED=$(printf '3\t1\t2|true')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local o={3,1,2,v=x} o.g=function(s) return s end pcall(table.sort,o:g()) print(o[1],o[2],o[3]) end,t) print(k)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CKR_EXPECTED" "the pcall method-receiver write-back sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local o={3,1,2,v=x} o.g=function(s) return s end pcall(table.insert,o:g(),9) print(o[1],o[2],o[3],o[4]) end,t) print(k)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t1\t2\t9|true')" "the pcall method-receiver insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local o={3,1,2,v=x} o.g=function(s) return {3,1,2} end pcall(table.sort,o:g()) print(o[1],o[2],o[3]) end,t) print(k)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t1\t2|true')" "the pcall method-receiver equal-content twin sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local o={3,1,2,v=x} o.g=function(s) return s end local f={3,1,2} f.g=o.g o=f pcall(table.sort,o:g()) print(o[1],o[2],o[3]) end,t) print(k)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t2\t3|true')" "the pcall method-receiver rebound sort"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-receiver programs"

# The frame for this slice: the arena after the CK programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/ck-receiverwriteback.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/ck-receiverwriteback.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CL: table mutation through pcall via a method returning an indexed receiver =="
# 0.2.78 (slice 84). Candidate: local t={3,1,2} local k=pcall(function(x)
# local b={o={3,1,2,v=x}} b.o.g=function(s) return s end
# pcall(table.sort,b.o:g()) print(b.o[1],b.o[2],b.o[3]) end,t) print(k) prints
# exactly 1<TAB>2<TAB>3 then true (stock Lua sorts the indexed receiver
# itself; the armed receiver track now carries the field path b.o ->
# (frame, b, [o]), not only a plain slot). `SELFTEST=pcallmethodindexreceiver`
# expects the unsorted 3|1|2 then true, failing here. Bounds: an equal-content
# twin return stays copy-local, and a twin field is never sorted by content.
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CIR_EXPECTED=$(printf '1\t2\t3|true')
if [ "$SELFTEST" = pcallmethodindexreceiver ]; then
    echo "  selftest pcallmethodindexreceiver: asserting the pcall method-index-receiver sort prints unsorted 3|1|2 then true (selftest: must fail)"
    CIR_EXPECTED=$(printf '3\t1\t2|true')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} b.o.g=function(s) return s end pcall(table.sort,b.o:g()) print(b.o[1],b.o[2],b.o[3]) end,t) print(k)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CIR_EXPECTED" "the pcall method-index-receiver write-back sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} b.o.g=function(s) return s end pcall(table.insert,b.o:g(),9) print(b.o[1],b.o[2],b.o[3],b.o[4]) end,t) print(k)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t1\t2\t9|true')" "the pcall method-index-receiver insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} b.o.g=function(s) return {3,1,2} end pcall(table.sort,b.o:g()) print(b.o[1],b.o[2],b.o[3]) end,t) print(k)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t1\t2|true')" "the pcall method-index-receiver equal-content twin sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} local c={o={3,1,2,v=x}} b.o.g=function(s) return s end pcall(table.sort,b.o:g()) print(b.o[1],c.o[1]) end,t) print(k)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t3|true')" "the pcall method-index-receiver twin field never sorted by content"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-index-receiver programs"

# The frame for this slice: the arena after the CL programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cl-indexreceiver.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cl-indexreceiver.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CM: table mutation through pcall via a method returning a computed-key receiver =="
# 0.2.79 (slice 85). Candidate: local t={3,1,2} local k=pcall(function(x)
# local b={o={3,1,2,v=x}} local key="o" b.o.g=function(s) return s end
# pcall(table.sort,b[key]:g()) print(b.o[1],b.o[2],b.o[3]) end,t) print(k) prints
# exactly 1<TAB>2<TAB>3 then true (stock Lua sorts the receiver itself; the
# armed receiver track now stores the path resolved at arming and reuses it
# verbatim, never re-resolving a key that may have moved).
# `SELFTEST=pcallmethodcomputedreceiver` expects the unsorted 3|1|2 then true,
# failing here. Bounds: an equal-content twin field is never sorted by content,
# and a key rebound inside the method never redirects the copy.
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CMR_EXPECTED=$(printf '1\t2\t3|true')
if [ "$SELFTEST" = pcallmethodcomputedreceiver ]; then
    echo "  selftest pcallmethodcomputedreceiver: asserting the pcall method-computed-receiver sort prints unsorted 3|1|2 then true (selftest: must fail)"
    CMR_EXPECTED=$(printf '3\t1\t2|true')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} local key="o" b.o.g=function(s) return s end pcall(table.sort,b[key]:g()) print(b.o[1],b.o[2],b.o[3]) end,t) print(k)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CMR_EXPECTED" "the pcall method-computed-receiver write-back sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} local key="o" b.o.g=function(s) return s end pcall(table.insert,b[key]:g(),9) print(b.o[1],b.o[2],b.o[3],b.o[4]) end,t) print(k)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t1\t2\t9|true')" "the pcall method-computed-receiver insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} local c={o={3,1,2,v=x}} local key="o" b.o.g=function(s) return s end pcall(table.sort,b[key]:g()) print(b.o[1],c.o[1]) end,t) print(k)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t3|true')" "the pcall method-computed-receiver twin field never sorted by content"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x},p={9,8,7}} local key="o" b.o.g=function(s) key="p" return s end pcall(table.sort,b[key]:g()) print(b.o[1],b.p[1]) end,t) print(k)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t9|true')" "the pcall method-computed-receiver rebound key never redirects"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-computed-receiver programs"

# The frame for this slice: the arena after the CM programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cm-computedreceiver.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cm-computedreceiver.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CN: table mutation through pcall via a method returning an arbitrary-key receiver =="
# 0.2.80 (slice 86). Candidate: local t={3,1,2} local k=pcall(function(x)
# local b={o={3,1,2,v=x}} b.o.g=function(s) return s end
# pcall(table.sort,b['o'..'']:g()) print(b.o[1],b.o[2],b.o[3]) end,t) print(k)
# prints exactly 1<TAB>2<TAB>3 then true (stock Lua sorts the receiver itself;
# every index read now records its evaluated key by the key expression's
# address, so the arming-time resolver reuses the key the read used).
# `SELFTEST=pcallmethodcomputedkey` expects the unsorted 3|1|2 then true,
# failing here. Bounds: a twin field is never sorted by content, and a
# side-effect key that rebinds a later key never redirects the copy.
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CKR2_EXPECTED=$(printf '1\t2\t3|true')
if [ "$SELFTEST" = pcallmethodcomputedkey ]; then
    echo "  selftest pcallmethodcomputedkey: asserting the pcall method-arbitrary-key-receiver sort prints unsorted 3|1|2 then true (selftest: must fail)"
    CKR2_EXPECTED=$(printf '3\t1\t2|true')
fi
run_program "$RX" "$RZ" "local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} b.o.g=function(s) return s end pcall(table.sort,b['o'..'']:g()) print(b.o[1],b.o[2],b.o[3]) end,t) print(k)"
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CKR2_EXPECTED" "the pcall method-arbitrary-key-receiver write-back sort"
run_program "$RX" "$RZ" "local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} b.o.g=function(s) return s end pcall(table.insert,b['o'..'']:g(),9) print(b.o[1],b.o[2],b.o[3],b.o[4]) end,t) print(k)"
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '3\t1\t2\t9|true')" "the pcall method-arbitrary-key-receiver insert write-back"
run_program "$RX" "$RZ" "local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x}} local c={o={3,1,2,v=x}} b.o.g=function(s) return s end pcall(table.sort,b['o'..'']:g()) print(b.o[1],c.o[1]) end,t) print(k)"
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t3|true')" "the pcall method-arbitrary-key-receiver twin field never sorted by content"
run_program "$RX" "$RZ" "local t={3,1,2} local k=pcall(function(x) local b={o={3,1,2,v=x},p={9,8,7}} local q='o' b.o.g=function(s) return s end pcall(table.sort,b[((function() q='p' return 'o' end)())..'']:g()) print(b.o[1],b.p[1]) end,t) print(k)"
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1\t9|true')" "the pcall method-arbitrary-key-receiver side-effect key never redirects"
run_program "$RX" "$RZ" "local t={3,1,2} local k=pcall(function(x) local b={o={p={3,1,2,v=x}}} local q='o' b.o.p.g=function(s) return s end pcall(table.sort,b[q][(function() q='p' return 'p' end)()]:g()) print(b.o.p[1]) end,t) print(k)"
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf '1|true')" "the pcall method-arbitrary-key-receiver plain-name key kept from its read"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-method-arbitrary-key-receiver programs"

# The frame for this slice: the arena after the CN programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cn-arbitrarykeyreceiver.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cn-arbitrarykeyreceiver.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CO: table mutation through pcall via a direct index pick of the pcall result =="
# 0.2.81 (slice 87). Candidate: local t={3,1,2} local ok=pcall(function(x)
# local ok2,y=pcall(function(z) return {z} end,x) table.sort(y[1]) end,t)
# print(ok,t[1],t[2],t[3]) prints exactly true<TAB>1<TAB>2<TAB>3 (stock Lua
# sorts t itself: y[1] is the protected argument, and the pcall door's
# forwarded field path rides the receiving local, so the index read publishes
# the track and the builtin's write-back has a target).
# `SELFTEST=pcallreturncallindex` expects the unsorted true|3|1|2, failing
# here. Bounds: an equal-content twin, a fresh-copy return and a truncated
# status pick stay copy-local. (Short names on purpose: a vanilla chat line is
# capped at 256 characters.)
COR_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallreturncallindex ]; then
    echo "  selftest pcallreturncallindex: asserting the pcall return-index-pick sort prints unsorted true|3|1|2 (selftest: must fail)"
    COR_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return {z} end,x) table.sort(y[1]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$COR_EXPECTED" "the pcall return-index-pick sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return {z} end,x) table.insert(y[1],9) end,t) print(ok,#t,t[4])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t4\t9')" "the pcall return-index-pick insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local u={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return {u} end,x) table.sort(y[1]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall return-index-pick equal-content twin sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local ok2,y=pcall(function(z) return {{z[1],z[2],z[3]}} end,x) table.sort(y[1]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall return-index-pick fresh-copy return sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local ok2=pcall(function(z) return {z} end,x) table.sort(ok2[1]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t3\t1\t2')" "the pcall return-index-pick truncated status pick indexes the boolean"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-return-index-pick programs"

# The frame for this slice: the arena after the CO programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/co-pcallreturnindexpick.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/co-pcallreturnindexpick.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CP: table mutation through pcall via a field riding a tracked root =="
# 0.2.82 (slice 88). Candidate: local t={3,1,2} local ok=pcall(function(x)
# local box=x box.v=x local ok2,z=pcall(function(w) return w end,box.v)
# table.sort(z) end,t) print(ok,t[1],t[2],t[3]) prints exactly
# true<TAB>1<TAB>2<TAB>3 (stock Lua sorts t itself: box.v is x, and the pcall
# arm now reads the root-snapshot channel that registered box.v, registering
# the protected parameter in that track).
# `SELFTEST=pcallreturnfieldtracked` expects the unsorted true|3|1|2, failing
# here. Bounds: an equal-content twin in the field, a fresh copy in the
# field, a wrong field and a rebound root stay copy-local.
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CPF_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallreturnfieldtracked ]; then
    echo "  selftest pcallreturnfieldtracked: asserting the pcall tracked-root field-argument sort prints unsorted true|3|1|2 (selftest: must fail)"
    CPF_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x local ok2,z=pcall(function(w) return w end,box.v) table.sort(z) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CPF_EXPECTED" "the pcall tracked-root field-return sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x local ok2,z=pcall(function(w) return w end,box.v) table.insert(z,9) end,t) print(ok,#t,t[4])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t4\t9')" "the pcall tracked-root field-return insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x local ok2,z=pcall(function(w) return w end,box.v) table.sort(z) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall tracked-root field-return sort before the error persists"
run_program "$RX" "$RZ" 'local t={3,1,2} local u={3,1,2} local ok=pcall(function(x) local box=x box.v=u local ok2,z=pcall(function(w) return w end,box.v) table.sort(z) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall tracked-root equal-content field value stays copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v={x[1],x[2],x[3]} local ok2,z=pcall(function(w) return w end,box.v) table.sort(z) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall tracked-root fresh-copy field value stays copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x box.w={3,1,2} local ok2,z=pcall(function(w) return w end,box.w) table.sort(z) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall tracked-root wrong field stays copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-tracked-root-field programs"

# The frame for this slice: the arena after the CP programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cp-pcallreturnfieldtracked.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cp-pcallreturnfieldtracked.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CQ: table mutation through pcall via a vararg pick of a field argument =="
# Slice 89. Candidate: local t={3,1,2} local ok=pcall(function(x) local
# box={v=x} local function f(...) local y=... table.sort(y) end f(box.v)
# end,t) print(ok,t[1],t[2],t[3]) prints exactly true<TAB>1<TAB>2<TAB>3
# (stock Lua sorts t itself: the pack value is x, picked into y).
# `SELFTEST=pcallreturnvararg` expects the unsorted true|3|1|2, failing here.
# Bounds: an equal-content twin, a fresh copy and a rebound picked local stay
# copy-local. (Short names on purpose: a vanilla chat line is capped at 256
# characters.)
CPV_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallreturnvararg ]; then
    echo "  selftest pcallreturnvararg: asserting the pcall vararg-pick field-argument sort prints unsorted true|3|1|2 (selftest: must fail)"
    CPV_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local function f(...) local y=... table.sort(y) end f(box.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CPV_EXPECTED" "the pcall vararg-pick field-argument sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local function f(...) local y=... table.insert(y,9) end f(box.v) end,t) print(ok,#t,t[4])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t4\t9')" "the pcall vararg-pick field-argument insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box={v=x} local function f(...) local y=... table.sort(y) error("after") end f(box.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall vararg-pick field-argument sort before the error persists"
run_program "$RX" "$RZ" 'local t={3,1,2} local u={3,1,2} local ok=pcall(function(x) local b={v=x,w=u} local function f(...) local y=... table.sort(y) end f(b.w) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall vararg-pick equal-content field value stays copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local b={v={x[1],x[2],x[3]}} local function f(...) local y=... table.sort(y) end f(b.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall vararg-pick fresh-copy field value stays copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local b={v=x} local function f(...) local y=... y={3,1,2} table.sort(y) end f(b.v) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall vararg-pick rebound local stays copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-vararg-pick programs"

# The frame for this slice: the arena after the CQ programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cq-pcallreturnvararg.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cq-pcallreturnvararg.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CR: table mutation through pcall via a chunk-level field argument =="
# Slice 90. The chunk-level form of the pcall-return field argument: no
# outer track is live, and `box={v=t}` stored an owned copy (tables are
# values here), so nothing names t at the pcall door. Pinned copy-local under
# blocked(pcall-table-writeback: call-return-alias: pcall-return: field-argument);
# `SELFTEST=pcallreturnchunkfield` expects stock Lua's sorted true|1|2|3 and
# fails here. The twin bound stays copy-local in both legs (never by content).
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CRC_EXPECTED=$(printf 'true\t3\t1\t2')
if [ "$SELFTEST" = pcallreturnchunkfield ]; then
    echo "  selftest pcallreturnchunkfield: asserting the chunk-level field-argument sort prints sorted true|1|2|3 (selftest: must fail)"
    CRC_EXPECTED=$(printf 'true\t1\t2\t3')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local box={v=t} local ok,y=pcall(function(z) return z end,box.v) table.sort(y) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CRC_EXPECTED" "the pcall chunk-level field-argument sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local u={3,1,2} local box={v=u} local ok,y=pcall(function(z) return z end,box.v) table.sort(y) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall chunk-level equal-content field value stays copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-chunk-level-field programs"

# The frame for this slice: the arena after the CR programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cr-pcallreturnchunkfield.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cr-pcallreturnchunkfield.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CS: table mutation through pcall via an index pick under a tracked receiver =="
# Slice 91 (0.2.82). Candidate: local t={3,1,2} local ok=pcall(function(x)
# local box=x box.v=x local ok2,y=pcall(function(z) return {z} end,box.v)
# table.sort(y[1]) end,t) print(ok,t[1],t[2],t[3]) prints exactly
# true<TAB>1<TAB>2<TAB>3 (stock Lua sorts t itself: box.v is x, the inner
# pcall registers its parameter, and the expanded return's field path [1]
# under y rides y's root-snapshot channel, which the pick now resolves).
# `SELFTEST=pcallreturncallindextracked` expects the unsorted true|3|1|2,
# failing here. Bounds: an equal-content twin in the field, a fresh copy, a
# wrong field and a rebound receiver stay copy-local.
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CST_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallreturncallindextracked ]; then
    echo "  selftest pcallreturncallindextracked: asserting the pcall tracked-receiver index-pick sort prints unsorted true|3|1|2 (selftest: must fail)"
    CST_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x local ok2,y=pcall(function(z) return {z} end,box.v) table.sort(y[1]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CST_EXPECTED" "the pcall tracked-receiver index-pick sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x local ok2,y=pcall(function(z) return {z} end,box.v) table.insert(y[1],9) end,t) print(ok,#t,t[4])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t4\t9')" "the pcall tracked-receiver index-pick insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local u={3,1,2} local ok=pcall(function(x) local box=x box.v=u local ok2,y=pcall(function(z) return {z} end,box.v) table.sort(y[1]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall tracked-receiver equal-content twin sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v={x[1],x[2],x[3]} local ok2,y=pcall(function(z) return {z} end,box.v) table.sort(y[1]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall tracked-receiver fresh-copy field sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x box.w={3,1,2} local ok2,y=pcall(function(z) return {z} end,box.w) table.sort(y[1]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall tracked-receiver wrong field sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x local ok2,y=pcall(function(z) return {z} end,box.v) y={{3,1,2}} table.sort(y[1]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall tracked-receiver rebound receiver sort left copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-tracked-receiver programs"

# The frame for this slice: the arena after the CS programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cs-pcallreturncallindextracked.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cs-pcallreturncallindextracked.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CT: table mutation through pcall via a computed index pick =="
# Slice 92. Candidate: local t={3,1,2} local ok=pcall(function(x) local
# box=x box.v=x local ok2,y=pcall(function(z) return {z} end,box.v) local k=1
# table.sort(y[k]) end,t) print(ok,t[1],t[2],t[3]) prints exactly
# true<TAB>1<TAB>2<TAB>3 (stock Lua sorts t itself: the pick's path resolves
# the key its own read recorded, not a live slot).
# `SELFTEST=pcallreturncallindexcomputed` expects the unsorted true|3|1|2,
# failing here. Bounds: an equal-content twin, a fresh copy, a wrong field
# and a rebound receiver stay copy-local; a key with a side effect still
# sorts the field its read used.
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CKC_EXPECTED=$(printf 'true\t1\t2\t3')
if [ "$SELFTEST" = pcallreturncallindexcomputed ]; then
    echo "  selftest pcallreturncallindexcomputed: asserting the pcall return-index computed-key sort prints unsorted true|3|1|2 (selftest: must fail)"
    CKC_EXPECTED=$(printf 'true\t3\t1\t2')
fi
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x local ok2,y=pcall(function(z) return {z} end,box.v) local k=1 table.sort(y[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CKC_EXPECTED" "the pcall return-index computed-key sort"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x local ok2,y=pcall(function(z) return {z} end,box.v) local k=1 table.insert(y[k],9) end,t) print(ok,#t,t[4])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t4\t9')" "the pcall return-index computed-key insert write-back"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x local ok2,y=pcall(function(z) return {z} end,box.v) local k=1 table.sort(y[k]) error("after") end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'false\t1\t2\t3')" "the pcall return-index computed-key sort before the error persists"
run_program "$RX" "$RZ" 'local t={3,1,2} local u={3,1,2} local ok=pcall(function(x) local box=x box.v=u local ok2,y=pcall(function(z) return {z} end,box.v) local k=1 table.sort(y[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall return-index computed-key equal-content twin sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v={x[1],x[2],x[3]} local ok2,y=pcall(function(z) return {z} end,box.v) local k=1 table.sort(y[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall return-index computed-key fresh-copy field sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x box.w={3,1,2} local ok2,y=pcall(function(z) return {z} end,box.w) local k=1 table.sort(y[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall return-index computed-key wrong field sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local ok=pcall(function(x) local box=x box.v=x local ok2,y=pcall(function(z) return {z} end,box.v) y={{3,1,2}} local k=1 table.sort(y[k]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t3\t1\t2')" "the pcall return-index computed-key rebound receiver sort left copy-local"
run_program "$RX" "$RZ" 'local t={3,1,2} local k=1 local ok=pcall(function(x) local box=x box.v=x local ok2,y=pcall(function(z) return {z} end,box.v) local function key() k=2 return 1 end table.sort(y[key()]) end,t) print(ok,t[1],t[2],t[3])'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'true\t1\t2\t3')" "the pcall return-index computed-key side-effect key sorts the key its read used"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the pcall-return-index computed-key programs"

# The frame for this slice: the arena after the CT programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/ct-pcallreturncallindexcomputed.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/ct-pcallreturncallindexcomputed.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CU: assignment through an __index-provided intermediate =="
# Slice 93 (0.2.83). Candidate: local inner={} local t=setmetatable({},{__index=
# function() return inner end}) local ok=pcall(function() t.a.b=1 end)
# print(ok,inner.b) prints exactly true<TAB>1 (stock Lua 5.5.1 writes into the
# table the metamethod returned; the subset applies the write to the lvalue the
# metamethod's return resolved). `SELFTEST=newindexintermediate` expects the
# pre-mint false|nil, failing here. Bounds: a multi-value call return stays
# copy-local (an exactly-one-call return is phase CX).
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CUE_EXPECTED=$(printf 'true\t1')
if [ "$SELFTEST" = newindexintermediate ]; then
    echo "  selftest newindexintermediate: asserting the pre-mint answer false|nil (selftest: must fail)"
    CUE_EXPECTED=$(printf 'false\tnil')
fi
run_program "$RX" "$RZ" 'local inner={} local t=setmetatable({},{__index=function() return inner end}) local ok=pcall(function() t.a.b=1 end) print(ok,inner.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CUE_EXPECTED" "the assignment through an __index intermediate"
run_program "$RX" "$RZ" 'local p={a={}} local t=setmetatable({},{__index=p}) t.a.b=1 print(t.a.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "1" "the table-form proxy intermediate write"
run_program "$RX" "$RZ" 'local i={} local o={} local function g() return i end local function h() return o end local t=setmetatable({},{__index=function() return g(), h() end}) t.a.b=1 print(i.b,o.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'nil\tnil')" "the multi-value call return stays copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the __index-intermediate programs"

# The frame for this slice: the arena after the CU programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cu-newindexintermediate.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cu-newindexintermediate.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CV: an __index function returning its own parameter =="
# Slice 94. Candidate: local t=setmetatable({},{__index=function(x) return x
# end}) t.a.b=1 print(t.b) prints exactly 1 (stock Lua 5.5.1 stores into the
# base the walk holds; the subset redirects the intermediate to that in-tree
# entry when the parameter still answers the base).
# `SELFTEST=newindexparameter` expects the pre-mint table, failing here.
# Bounds: a rebound parameter and a multi-key chain.
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CVE_EXPECTED=$(printf '1')
if [ "$SELFTEST" = newindexparameter ]; then
    echo "  selftest newindexparameter: asserting the pre-mint table answer (selftest: must fail)"
    CVE_EXPECTED=$(printf 'table')
fi
run_program "$RX" "$RZ" 'local t=setmetatable({},{__index=function(x) return x end}) t.a.b=1 print(t.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CVE_EXPECTED" "the __index parameter self-return"
run_program "$RX" "$RZ" 'local t=setmetatable({},{__index=function(x) return x end}) t.a.b.c=2 print(t.b.c)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "2" "the __index parameter self-return multi-key"
run_program "$RX" "$RZ" 'local t=setmetatable({},{__index=function(x) x={} return x end}) t.a.b=1 print(rawget(t,"b"))'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "nil" "the rebound __index parameter stays copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the __index-parameter programs"

# The frame for this slice: the arena after the CV programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cv-newindexparameter.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cv-newindexparameter.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CW: a metamethod-local alias of a captured table =="
# Slice 95. Candidate: local inner={} local t=setmetatable({},{__index=function()
# local x=inner return x end}) t.a.b=1 print(inner.b) prints exactly 1 (stock Lua
# 5.5.1 stores into the table the returned alias holds; the subset resolves the
# alias chain to the captured slot that owns it).
# `SELFTEST=newindexalias` expects the pre-mint nil, failing here.
# Bounds: an alias chain, a rebound alias and an alias of a call-local.
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CWE_EXPECTED=$(printf '1')
if [ "$SELFTEST" = newindexalias ]; then
    echo "  selftest newindexalias: asserting the pre-mint nil answer (selftest: must fail)"
    CWE_EXPECTED=$(printf 'nil')
fi
run_program "$RX" "$RZ" 'local inner={} local t=setmetatable({},{__index=function() local x=inner return x end}) t.a.b=1 print(inner.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CWE_EXPECTED" "the metamethod-local alias of a captured table"
run_program "$RX" "$RZ" 'local inner={} local t=setmetatable({},{__index=function() local x=inner local y=x return y end}) t.a.b=1 print(inner.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "1" "the alias chain to a captured table"
run_program "$RX" "$RZ" 'local inner={} local t=setmetatable({},{__index=function() local x=inner x={} return x end}) t.a.b=1 print(inner.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "nil" "the rebound alias stays copy-local"
run_program "$RX" "$RZ" 'local t=setmetatable({},{__index=function() local y={} local x=y return x end}) t.a.b=1 print(t.a.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "nil" "the call-local alias stays copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the __index-alias programs"

# The frame for this slice: the arena after the CW programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cw-newindexalias.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cw-newindexalias.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CX: an __index function returning a call's result =="
# Slice 96. Candidate: local inner={} local function get() return inner end
# local t=setmetatable({},{__index=function() return get() end}) t.a.b=1
# print(inner.b) prints exactly 1 (stock Lua 5.5.1 stores into the table the
# callee returned; the subset keeps the callee's captured return origin when
# the metamethod's return expression is exactly that call).
# `SELFTEST=newindexcallreturn` expects the pre-mint nil, failing here.
# Bounds: a multi-value return, a builtin's table answer and a call-local return.
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CXE_EXPECTED=$(printf '1')
if [ "$SELFTEST" = newindexcallreturn ]; then
    echo "  selftest newindexcallreturn: asserting the pre-mint nil answer (selftest: must fail)"
    CXE_EXPECTED=$(printf 'nil')
fi
run_program "$RX" "$RZ" 'local inner={} local function get() return inner end local t=setmetatable({},{__index=function() return get() end}) t.a.b=1 print(inner.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CXE_EXPECTED" "the call-return intermediate origin"
run_program "$RX" "$RZ" 'local inner={b={}} local function get() return inner end local t=setmetatable({},{__index=function() return get() end}) t.a.b.c=2 print(inner.b.c)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "2" "the call-return intermediate multi-key"
run_program "$RX" "$RZ" 'local a,b={},{} local function get() return b end local t=setmetatable({},{__index=function() return get() end}) t.a.x=1 print(a.x,b.x)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'nil\t1')" "the call-return intermediate equal-content twin"
run_program "$RX" "$RZ" 'local inner={} local function first() return inner end local t=setmetatable({},{__index=function() local x=first() return setmetatable({}, getmetatable(x)) end}) t.a.b=1 print(inner.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "nil" "the builtin answer after a callee keeps no stale origin"
run_program "$RX" "$RZ" 'local i={} local o={} local function g() return i end local function h() return o end local t=setmetatable({},{__index=function() return g(), h() end}) t.a.b=1 print(i.b,o.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'nil\tnil')" "the multi-value call return stays copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the __index-call-return programs"

# The frame for this slice: the arena after the CX programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cx-newindexcallreturn.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cx-newindexcallreturn.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CY: a metamethod-local alias of a field expression =="
# Slice 97. Candidate: local box={v={}} local
# t=setmetatable({},{__index=function() local x=box.v return x end})
# t.a.b=1 print(box.v.b) prints exactly 1 (stock Lua 5.5.1 stores into the
# field the returned alias holds; the subset records field sources on the
# alias chain so the return names the in-tree field path).
# `SELFTEST=newindexaliasfield` expects the pre-mint nil, failing here.
# Bounds: an alias chain, a deep field path, a field assignment, an alias of
# a field followed by a field return, an equal-content twin field, a rebound
# field alias and an alias of a call-local field.
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CYE_EXPECTED=$(printf '1')
if [ "$SELFTEST" = newindexaliasfield ]; then
    echo "  selftest newindexaliasfield: asserting the pre-mint nil answer (selftest: must fail)"
    CYE_EXPECTED=$(printf 'nil')
fi
run_program "$RX" "$RZ" 'local box={v={}} local t=setmetatable({},{__index=function() local x=box.v return x end}) t.a.b=1 print(box.v.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CYE_EXPECTED" "the metamethod-local alias of a field"
run_program "$RX" "$RZ" 'local box={v={}} local t=setmetatable({},{__index=function() local x=box.v local y=x return y end}) t.a.b=1 print(box.v.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "1" "the alias chain to a field"
run_program "$RX" "$RZ" 'local box={w={v={}}} local t=setmetatable({},{__index=function() local x=box.w.v return x end}) t.a.b=1 print(box.w.v.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "1" "the deep field alias"
run_program "$RX" "$RZ" 'local box={v={}} local t=setmetatable({},{__index=function() local x x=box.v return x end}) t.a.b=1 print(box.v.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "1" "the field-assignment alias"
run_program "$RX" "$RZ" 'local box={v={w={}}} local t=setmetatable({},{__index=function() local x=box.v return x.w end}) t.a.b=1 print(box.v.w.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "1" "the field return of a field alias"
run_program "$RX" "$RZ" 'local box={v={},w={}} local t=setmetatable({},{__index=function() local x=box.w return x end}) t.a.b=1 print(box.v.b,box.w.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'nil\t1')" "the equal-content twin field stays copy-local"
run_program "$RX" "$RZ" 'local box={v={},w={}} local t=setmetatable({},{__index=function() local x=box.v x=box.w return x end}) t.a.b=1 print(box.v.b,box.w.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'nil\t1')" "the rebound field alias follows the rebind"
run_program "$RX" "$RZ" 'local t=setmetatable({},{__index=function() local y={v={}} local x=y.v return x end}) t.a.b=1 print(t.a.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "nil" "the call-local field alias stays copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the __index-alias-field programs"

# The frame for this slice: the arena after the CY programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cy-newindexaliasfield.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cy-newindexaliasfield.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== CZ: a metamethod-local alias of a field of the __index first parameter =="
# Slice 98. Candidate: local t=setmetatable({v={}},
# {__index=function(p) local x=p.v return x end}) t.a.b=1 print(t.v.b)
# prints exactly 1 (stock Lua 5.5.1 stores into the field of the reference
# the metamethod answered; the subset's first-parameter origin now carries
# its field path and is checked against the base's field at the walk).
# `SELFTEST=newindexparamfield` expects the pre-mint nil, failing here.
# Bounds: an alias chain, a deep parameter field path, an equal-content twin
# field, a rebound alias, a field replaced on the parameter before return,
# and an alias of a call-local field.
# (Short names on purpose: a vanilla chat line is capped at 256 characters.)
CZE_EXPECTED=$(printf '1')
if [ "$SELFTEST" = newindexparamfield ]; then
    echo "  selftest newindexparamfield: asserting the pre-mint nil answer (selftest: must fail)"
    CZE_EXPECTED=$(printf 'nil')
fi
run_program "$RX" "$RZ" 'local t=setmetatable({v={}},{__index=function(p) local x=p.v return x end}) t.a.b=1 print(t.v.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$CZE_EXPECTED" "the __index parameter-field alias"
run_program "$RX" "$RZ" 'local t=setmetatable({v={}},{__index=function(p) local x=p.v local y=x return y end}) t.a.b=1 print(t.v.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "1" "the parameter-field alias chain"
run_program "$RX" "$RZ" 'local t=setmetatable({w={v={}}},{__index=function(p) local x=p.w.v return x end}) t.a.b=1 print(t.w.v.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "1" "the deep parameter field alias"
run_program "$RX" "$RZ" 'local t=setmetatable({v={},w={}},{__index=function(p) local x=p.w return x end}) t.a.b=1 print(t.v.b,t.w.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'nil\t1')" "the parameter-field equal-content twin stays copy-local"
run_program "$RX" "$RZ" 'local t=setmetatable({v={},w={}},{__index=function(p) local x=p.v x=p.w return x end}) t.a.b=1 print(t.v.b,t.w.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "$(printf 'nil\t1')" "the rebound parameter-field alias follows the rebind"
run_program "$RX" "$RZ" 'local t=setmetatable({v={k=1}},{__index=function(p) local x=p.v p.v={} return x end}) t.a.b=1 print(t.v.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "nil" "the replaced parameter field stays copy-local"
run_program "$RX" "$RZ" 'local t=setmetatable({},{__index=function(p) local y={v={}} local x=y.v return x end}) t.a.b=1 print(t.a.b)'
ctl wait 6 >/dev/null
expect_lines "$RX" "$RZ" "nil" "the call-local field alias stays copy-local"
expect_lines "$NX" "$NZ" "nil" "the third computer unchanged by the __index-parameter-field programs"

# The frame for this slice: the arena after the CZ programs ran, read-open
# against the parsed terminal assertions (which stay the evidence); the
# screenshot itself can never be the assertion.
ctl screenshot "$SHOT_DIR/cz-newindexparamfield.png" >/dev/null \
    && echo "  screenshot: $SHOT_DIR/cz-newindexparamfield.png" \
    || fail "ctl screenshot failed (SHOT_DIR=$SHOT_DIR)"

echo "== G: a computer placed by hand faces the player (the block moment) =="
# `state_for_placement` is a block moment, so `/setblock` never exercises it: the item has to be
# placed by a player. The expected facing is `runtime::facing_for_placement`'s own table (yaw 0 =
# looking south -> the block's front faces north, towards the player standing north of it).
hand_place() { # hand_place BLOCK BX BZ PX PZ YAW WANT
    local block=$1 bx=$2 bz=$3 px=$4 pz=$5 yaw=$6 want=$7 placed seen tries=0
    ctl command "execute in minecraft:the_end run tp @s $px $Y $pz" >/dev/null \
        || fail "cannot teleport to $px,$Y,$pz"
    ctl command "clear @s" >/dev/null
    # The block moment reads the view yaw at place time, and the yaw can be
    # reset by the level sync between the look and the next tick (the
    # intermittent north-at-90 flake): place immediately after the look and
    # re-do the whole moment when the read-back says the yaw did not take.
    # A broken block moment fails every attempt, so the assertion still bites.
    while [ "$tries" -lt 8 ]; do
        tries=$((tries + 1))
        ctl command "execute in minecraft:the_end run setblock $bx $Y $bz minecraft:air" >/dev/null
        ctl command "item replace entity @s hotbar.0 with $block 1" >/dev/null
        ctl wait 3 >/dev/null
        ctl look "$yaw" 0 >/dev/null || fail "cannot look yaw $yaw"
        seen=$(ctl state | jq -r '.yaw')
        ctl place "$bx" "$Y" "$bz" --item "$block" >"$SCRATCH/place.log" 2>&1 \
            || fail "ctl place of $block at $bx,$Y,$bz failed: $(cat "$SCRATCH/place.log")"
        ctl wait 3 >/dev/null
        placed=$(block_state "$bx" "$Y" "$bz")
        case "$placed" in
            "$block[facing=$want,state=on]"|"$block[facing=$want,state=off]")
                echo "  $block hand-placed facing $want (attempt $tries)"
                return 0
                ;;
        esac
        echo "  attempt $tries: $block placed '$placed', wanted facing=$want (yaw read $seen before place); retrying" >&2
    done
    fail "a hand-placed $block is '$placed', expected facing=$want"
}
hand_place "$ADVANCED" 200 -2 200.5 -3.5 0 north
hand_place "$COMMAND" 203 -2 204.5 -1.5 90 east

echo "PASS: (0.2.27) on three computers with wireless modems, the receiver opened channel 65536, read isOpen(left,65536) true, and after one /computercraft modemsend showed the artefact's modem_message line (channel, reply channel, message, distance) under its own READY line while a third computer a channel away kept exactly its boot lines; modemclose turned isOpen false, channel 0 was refused with the artefact's Invalid channel number, and the same send then reported no receivers; and all three computers (normal, advanced, command) exist and place with the jar's state property (blinking accepted, dancing refused), each boots its own terminal, a program loaded into the advanced one left the other two unchanged, the readout names the block and position it read, all sixteen carried recipes (three computers, two monitors, a disk drive, a floppy, a speaker, a printer, four modem blocks, the wired-modem item, both of its full conversions and the revisited redstone relay) crafted in a table with their ingredients consumed while the advanced pattern with a stone instead of gold made nothing, each block broke and dropped exactly one of itself, a stone block answered that there is no computer, an unregistered id was refused, a powered-off computer ran nothing through a load and ten ticks before power-on ran the loaded program, a computer facing north called peripheral.call('right','getType'), getNames('right'), echo and add on the harness block beside it through computercraft:peripheral and printed computercraft:harness, add echo, hi and 5 while the same calls on a plain stone neighbour and on the air above printed nil and a method the harness does not have raised an error, both of the jar's monitor blocks placed beside the computer, reported the exact sixteen-column-wrapped computercraft:mo|nitor type and left a plain stone neighbour answering exactly nil, both monitor recipes crafted (one normal and four advanced) with their ingredients consumed, each monitor dropped itself, a computer placed by hand from two different yaws faced the player both times, the jar's disk drive placed beside the computer and reported the exact sixteen-column-wrapped computercraft:dr|ive type while a stone neighbour answered exactly nil, and peripheral.call('right','isDiskPresent') read false empty and true at the jar's state=full (a floppy inserted), the jar's speaker placed beside the computer and reported the exact sixteen-column-wrapped computercraft:sp|eaker type while a stone neighbour answered exactly nil, and peripheral.call('right','getVolume') reported the artefact's real unknown-method error rather than a number, the jar's printer placed beside the computer and reported the exact sixteen-column-wrapped computercraft:pr|inter type while a stone neighbour answered exactly nil, and its top/bottom tray booleans were accepted and read back, and the jar's redstone relay placed beside the computer at facing=north and reported the exact sixteen-column-wrapped computercraft:re|dstone_relay type from javap's own getType literal while a plain stone neighbour on the left answered exactly nil, and the jar's four modem blocks placed beside the computer and reported the exact sixteen-column-wrapped computercraft:mo|dem type from ModemPeripheral.getType()'s own literal, with isWireless true for both wireless modems and false for the wired modem and a cable with a modem attached, an idle cable with modem=none answering nil, and a plain stone neighbour on the left answering exactly nil, and at 0.2.12 a receiver program suspended at os.pullEvent('modem_message') with an empty terminal resumed on the next tick after modemsend and printed exactly 65536<TAB>hello while the third computer kept exactly its boot lines, and at 0.2.13 a receiver program built local t = {3, 4} and printed exactly 3<TAB>2 from t[1] and #t, a nested indexed assignment read back 9, and a table echoed through peripheral.call indexed and lengthed to 3<TAB>2 while the third computer kept its boot lines, and at 0.2.14 three computers held persistent distinct ids (unchanged across a relaunch), the receiver hosted testsvc and suspended at rednet.receive() until the sender's rednet.send delivered, printing exactly <senderId><TAB>hello while a third receiving computer stayed silent, the sender's rednet.lookup('testsvc') table and hostname lookup both named the receiver, a broadcast reached the third, and rednet.close made isOpen read false, and at 0.2.15 os.startTimer delivered its timer event with the same id it returned (timer<TAB>true after its second, silent before), a cancelled timer never fired while its sentinel did, rednet.receive(nil, 1) answered nil at its timeout, a timed rednet.lookup with no host answered an empty table and nil at its timeout while one with a host answered at once, and os.setAlarm delivered its alarm event, and at 0.2.16 a local function twice(x) printed exactly 42 for twice(21) and a closure counter printed exactly 1<TAB>2 across two calls in one program run while the third computer stayed unchanged, and at 0.2.17 a for-break program printed exactly 1|2|3, a while-break printed exactly 1|2, a nested break exited only the inner loop, and a break inside a function called from a loop was refused with <break> outside loop while the third computer stayed unchanged, and at 0.2.18 a repeat-counter program printed exactly 1|2|3, a body-local-driven until printed exactly 1|2|3, and a break on the second pass printed exactly 1 without evaluating a condition that would have errored, while the third computer stayed unchanged, and at 0.2.19 a multiple-assignment swap printed exactly 2<TAB>1, fewer RHS values padded to 9<TAB>nil, extra RHS values were discarded to 7<TAB>8, and a table-index swap printed exactly 2<TAB>1, while the third computer stayed unchanged, and at 0.2.20 a multiple-returns program printed exactly 1<TAB>2 from pair(), a single target truncated it to 1, a non-last call bound 1<TAB>3, and a zero-return function padded to nil<TAB>nil, while the third computer stayed unchanged, and at 0.2.21 a vararg program printed exactly 1<TAB>2 from f(1, 2) through return ..., print(...) forwarded the pack, a single target truncated it to 1, a non-last ... bound 1<TAB>3, zero varargs padded to nil<TAB>nil, and g(a, ...) printed 9<TAB>1<TAB>2, while the third computer stayed unchanged, and at 0.2.22 a pcall program printed exactly false<TAB>boom for pcall(function() error("boom") end), true<TAB>2 for a successful pcall and true<TAB>1<TAB>2 through multiple returns, while an uncaught error("boom") still stopped its program with the usual error line, while the third computer stayed unchanged, and at 0.2.23 a literals program printed exactly hi<TAB>255<TAB>AB from print([[hi]], 0xff, "\065\066"), a levelled long string printed exactly a]]b, and a hex float with the uppercase-X spelling printed exactly 3<TAB>255, while the third computer stayed unchanged, and at 0.2.24 a generic-for program printed exactly a<TAB>1 from pairs({a = 1}), an ipairs program printed exactly 1<TAB>10|2<TAB>20, and a custom iterator function with explicit state and control printed exactly 1<TAB>v1|2<TAB>v2, while the third computer stayed unchanged, and at 0.2.25 a metamethods program printed exactly x from t.x through a function __index, an __add program printed exactly 7 from the left operand's metamethod, and a callable-table program printed exactly 42 through __call, while the third computer stayed unchanged, and at 0.2.26 a strings program printed exactly HI<TAB>el from print(string.upper("hi"), string.sub("hello", 2, 3)), a format/len/rep program printed exactly n=00042<TAB>5<TAB>abab, and string.find stopped with its blocked(pattern-engine) error (answered at 0.2.37, phase AU), while the third computer stayed unchanged, and at 0.2.27 a table-library program printed exactly 1<TAB>2<TAB>3 from local t = {3, 1, 2} table.sort(t) print(t[1], t[2], t[3]), an insert/remove/concat sequence printed exactly 3<TAB>1-9-2, while the third computer stayed unchanged, and at 0.2.28 a math-library program printed exactly 3<TAB>9 from print(math.floor(3.7), math.max(1, 9, 4)), a ceil/abs/min sequence printed exactly 1<TAB>9<TAB>2, and a seeded random sequence printed exactly 55<TAB>78, while the third computer stayed unchanged, and at 0.2.29 an operators program printed exactly 1<TAB>-4 from print(-5 % 3, -7 // 2), a zero-divisor operators program printed exactly nan<TAB>inf from print(5 % 0, 1 // 0), while the third computer stayed unchanged, and at 0.2.30 an os clock program printed exactly true from print(b >= a) over two os.clock() reads, os.version printed CraftOS 1.9, a set computer label read back osprobe through getComputerLabel and its computerLabel alias after a reload, the ingame time/day/epoch comparisons printed true<TAB>true<TAB>true, os.queueEvent delivered osprobe<TAB>42 to a later os.pullEvent and os.pullEventRaw delivered rawprobe<TAB>7, os.sleep printed before|after, os.shutdown printed only shutting and powered the receiver off, os.reboot kept the sender at booting, while the third computer stayed unchanged, and at 0.2.31 a metamethods2 program printed exactly 42 from #t through __len, __unm printed 7, __concat answered L<TAB>R left then right, shared __lt and __eq metatables answered the comparisons with <= and >= through the __lt fallback, __tostring answered TS through tostring() and print, rawget/rawset/rawlen bypassed __index and __len printing 30<TAB>30 and 3<TAB>42, __newindex stored through a proxy table and through the canonical rawset idiom, table.sort ordered through a shared __lt printing 1<TAB>2<TAB>3, and at 0.2.32 a coroutines program printed exactly true<TAB>42 from the first resume of a yield(42) body, a generator resumed true<TAB>1 then true<TAB>2 with status suspended, resume arguments became yield results printing true<TAB>7, true<TAB>50 and true<TAB>101, coroutine.wrap yielded 1 and 2 and returned 3, a body error resumed false<TAB>boom with status dead and a dead resume answered false, segment prints A, B and C each appeared exactly once, while the third computer stayed unchanged, and at 0.2.34 a monitor-term program wrote hi through peripheral.call clear/setCursorPos/write on the right monitor and printed 3<TAB>1 from getCursorPos with the monitor screen reading exactly hi, an overwrite/size/isColor/setTextScale program printed 3<TAB>1|16<TAB>10|false|2 plus the blocked(term-colour-screen) refusal while the monitor held hahello, the advanced monitor at the back answered isColor true with cursor 1<TAB>1 and empty lines, and a timer-suspended monitor write replayed to exactly one landing (haxello, cursor 4<TAB>1) while the third computer stayed unchanged, and at 0.2.36 a peripheral-library program found two monitors with {peripheral.find} printing 2<TAB>back<TAB>right and t[1].write landing hi on the back advanced monitor while the right monitor kept haonce, a filtered find by name right wrote hi to the right monitor and answered computercraft:mo|nitor from the wrapped getType, isPresent and hasType answered true<TAB>false and true<TAB>true<TAB>nil over the six sides, getMethods answered 17<TAB>write, nil and write, a modem find answered 1<TAB>left with wrapped getType computercraft:modem, getName on a plain table answered the bad-peripheral wording, and the third computer stayed unchanged, and at 0.2.37 a patterns program printed exactly 42 from print(string.match("hello 42", "%d+")), match captures key<TAB>val, find positions 3<TAB>4, gmatch words a1|b22|c333, a gsub replacement hello [42] with count 1, and a back-reference plus balanced match abc<TAB>(a(b)c), while the third computer stayed unchanged, and at 0.2.38 a colon-call program printed exactly 42 from local s = "hello 42" print(s:match("%d+")), HELLO 42 with chained len 2 from s:upper() and s:match("%d+"):len(), gmatch words a1|b22 over a for loop, T! from a method definition called by colon, 42 through an index chain, 1<TAB>2 from a multi-return colon pair, and 1 from the colon statement form, while the third computer stayed unchanged, and at 0.2.39 a callsugar program printed exactly 42 from local s = "hello 42" print(s:match "%d+"), exactly 9 from t:m{x=9} with a table sugar argument, hi from print"hi", 9 from a plain table sugar call, 2 from a suffix chained after sugar, and 1 from the sugar statement form, while the third computer stayed unchanged, and at 0.2.40 a library-values program printed exactly HI from local s = string print(s.upper("hi")), exactly HI through the named door, table from print(string), 3<TAB>9 from a stored math library, 1<TAB>2<TAB>3 from a stored table library sort, CraftOS 1.9 from a stored os library, the wrapped monitor type from a stored peripheral library, 13 from enumerating the string library, and false<TAB>true from the colon self refusal, while the third computer stayed unchanged, and at 0.2.41 a libvalues2 program printed exactly 16<TAB>10 from local t = term print(t.getSize()), exactly 16<TAB>10 through the named door, hi from a stored term write, table|table|table from the three bare reads, true<TAB>42|true<TAB>7|suspended from a stored coroutine table resumed twice, 65535 from rednet.CHANNEL_BROADCAST, 29 from enumerating term, and <senderId><TAB>stored through a stored rednet receive answered by a stored rednet send, while the third computer stayed unchanged, and at 0.2.42 a goto program printed exactly ok from goto skip print(bad) ::skip:: print(ok), a backward goto loop counted to 3, an end-of-block label gave the continue idiom 1|3|done, a goto inside a function to its own label returned ok, and a goto out of a while loop printed ok, while the third computer stayed unchanged, and at 0.2.43 a pcall-writeback program printed exactly 1<TAB>2<TAB>3 from local t = {3, 1, 2} pcall(function() table.sort(t) end) print(t[1], t[2], t[3]), the direct-builtin pcall(table.sort, t) and parameter-alias pcall(function(x) table.sort(x) end, t) sorts wrote back the same 1<TAB>2<TAB>3, a parameter partial mutation before an error persisted printing false<TAB>x<TAB>9<TAB>1<TAB>2, and a nested parameter chain sorted to 1<TAB>2<TAB>3, and at 0.2.44 a pcall-alias program printed exactly 1<TAB>2<TAB>3 from local t = {3, 1, 2} pcall(function(x) local y = x table.sort(y) end, t) print(t[1], t[2], t[3]), a helper-parameter sort (local function g(y) table.sort(y) end with pcall(function(x) g(x) end, t)) wrote back the same 1<TAB>2<TAB>3, an intermediate-local partial mutation before an error persisted printing false<TAB>x<TAB>9<TAB>1<TAB>2, and a wholesale parameter rebind stayed unadopted printing true<TAB>3<TAB>1<TAB>2, and at 0.2.45 a pcall-callret program printed exactly 1<TAB>2<TAB>3 from local t = {3, 1, 2} local function id(y) return y end pcall(function(x) local y = id(x) table.sort(y) end, t) print(t[1], t[2], t[3]), a multi-return pick and a call-return helper chain wrote back the same 1<TAB>2<TAB>3, a call-return partial mutation before an error persisted printing false<TAB>x<TAB>9<TAB>1<TAB>2, and the table-field cousin sorted writing back true<TAB>1<TAB>2<TAB>3, and at 0.2.46 a pcall-field program printed exactly 1<TAB>2<TAB>3 from local t = {3, 1, 2} pcall(function(x) local box = {v = x} table.sort(box.v) end, t) print(t[1], t[2], t[3]), a nested-field sort (box.w.v) and a field-through-helper sort wrote back the same true<TAB>1<TAB>2<TAB>3, a direct field mutation printed true<TAB>9<TAB>1<TAB>2, a field partial mutation before an error persisted printing false<TAB>x<TAB>9<TAB>1<TAB>2, table.insert through the field printed true<TAB>3<TAB>1<TAB>2<TAB>4, and a call return into a constructor field stayed copy-local printing true<TAB>3<TAB>1<TAB>2, and at 0.2.47 a pcall-nested program printed exactly 1<TAB>2<TAB>3 from local t = {3, 1, 2} local function id(y) return y end pcall(function(x) local y = id(id(x)) table.sort(y) end, t) print(t[1], t[2], t[3]), a triple nest and a nested-through-helper sort wrote back the same true<TAB>1<TAB>2<TAB>3, a nested partial mutation before an error persisted printing false<TAB>x<TAB>9<TAB>1<TAB>2, an equal-content inner table and a fresh-copy inner return stayed copy-local printing true<TAB>3<TAB>1<TAB>2, and a nested call as the protected argument stayed copy-local printing true<TAB>3<TAB>1<TAB>2, and at 0.2.48 a pcall-direct program printed exactly 1<TAB>2<TAB>3 from local t = {3, 1, 2} local function id(y) return y end pcall(function(x) table.sort(id(x)) end, t) print(t[1], t[2], t[3]), a double nest and a helper-return insert wrote back true<TAB>1<TAB>2<TAB>3 and true<TAB>3<TAB>1<TAB>2<TAB>4, a direct-insert partial mutation before an error persisted printing false<TAB>x<TAB>4<TAB>9, an equal-content table and a fresh-copy return stayed copy-local printing true<TAB>3<TAB>1<TAB>2, and a direct call as the protected builtin argument stayed copy-local printing true<TAB>3<TAB>1<TAB>2, and at 0.2.49 a pcall-return program printed exactly 1<TAB>2<TAB>3 from local t = {3, 1, 2} local ok = pcall(function(x) local ok2, y = pcall(function(z) return z end, x) table.sort(y) end, t) print(t[1], t[2], t[3]), a triple pcall chain and a pcall-return insert wrote back true<TAB>1<TAB>2<TAB>3 and true<TAB>3<TAB>1<TAB>2<TAB>4, a pcall-return partial mutation before the inner error persisted printing false<TAB>9<TAB>1<TAB>2, an equal-content return and a fresh-copy return stayed copy-local printing true<TAB>3<TAB>1<TAB>2, and a field as the inner protected argument sorted writing back true<TAB>1<TAB>2<TAB>3, and at 0.2.50 a pcall-field-argument program printed exactly 1<TAB>2<TAB>3 from local t = {3, 1, 2} local ok = pcall(function(x) local box = {v = x} local ok2, y = pcall(function(z) return z end, box.v) table.sort(y) end, t) print(t[1], t[2], t[3]), a nested field path, a field assignment and a direct sort inside the inner function wrote back true<TAB>1<TAB>2<TAB>3, a field-argument partial mutation before the inner error persisted printing true<TAB>9<TAB>1<TAB>2, a wrong-field argument, an equal-content field value and a tracked-root field argument stayed copy-local printing true<TAB>3<TAB>1<TAB>2, while the third computer stayed unchanged, and at 0.2.51 a pcall-nested-call-argument program printed exactly 1<TAB>2<TAB>3 from local t = {3, 1, 2} local function id(y) return y end pcall(function(x) local ok2, y = pcall(function(z) return z end, id(x)) table.sort(y) end, t) print(t[1], t[2], t[3]), a double nest and a direct sort inside the inner function wrote back true<TAB>1<TAB>2<TAB>3, a nested-call-argument partial mutation before the inner error persisted printing true<TAB>9<TAB>1<TAB>2, an equal-content nested-call argument, a fresh-copy nested return and a truncation-first-fresh nested multi-return stayed copy-local printing true<TAB>3<TAB>1<TAB>2, while the third computer stayed unchanged, and at 0.2.52 a pcall-direct-argument program printed exactly 1<TAB>2<TAB>3 from local t = {3, 1, 2} local function id(y) return y end pcall(function(x) pcall(table.sort, id(x)) end, t) print(t[1], t[2], t[3]), a double nest and a helper-return sort and insert wrote back true<TAB>1<TAB>2<TAB>3 and true<TAB>3<TAB>1<TAB>2<TAB>4, a direct-argument sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, an equal-content table, a fresh-copy return and a truncation-first-fresh pick stayed copy-local printing true<TAB>3<TAB>1<TAB>2, while the third computer stayed unchanged, and at 0.2.53 a pcall-nested-second program printed exactly true<TAB>1<TAB>2<TAB>3 from local function two(y) return {9}, y end local t = {3, 1, 2} local ok = pcall(function(x) local ok2 = pcall(function(a, b) table.sort(b) end, two(x)) end, t) print(ok, t[1], t[2], t[3]), a receiver and helper-return sort wrote back the same true<TAB>1<TAB>2<TAB>3, an insert through the second parameter printed true<TAB>4<TAB>3<TAB>1<TAB>2<TAB>9, a nested-second sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and sorting through the fresh first parameter, a fresh second value and an equal-content second value stayed copy-local printing true<TAB>3<TAB>1<TAB>2, while the third computer stayed unchanged, and at 0.2.54 a pcall-method-argument program printed exactly true<TAB>1<TAB>2<TAB>3 from local obj = {} function obj:two(y) return {9}, y end local t = {3, 1, 2} local ok = pcall(function(x) local ok2 = pcall(function(a, b) table.sort(b) end, obj:two(x)) end, t) print(ok, t[1], t[2], t[3]), a receiver and helper-return sort wrote back the same true<TAB>1<TAB>2<TAB>3, an insert through the second parameter printed true<TAB>4<TAB>3<TAB>1<TAB>2<TAB>9, a method-argument sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and sorting through the fresh first parameter, a fresh second value and an equal-content second value stayed copy-local printing true<TAB>3<TAB>1<TAB>2, while the third computer stayed unchanged, and at 0.2.55 a pcall-method-builtin program printed exactly true<TAB>1<TAB>2<TAB>3 from local obj = {} function obj:id(y) return y end local t = {3, 1, 2} local ok = pcall(function(x) pcall(table.sort, obj:id(x)) end, t) print(ok, t[1], t[2], t[3]), a helper-return sort wrote back the same true<TAB>1<TAB>2<TAB>3, an insert through a method target printed true<TAB>3<TAB>1<TAB>2<TAB>4, a method-builtin sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and a fresh method return and an equal-content method argument stayed copy-local printing true<TAB>3<TAB>1<TAB>2, while the third computer stayed unchanged, and at 0.2.56 a pcall-vararg-method program printed exactly true<TAB>1<TAB>2<TAB>3 from local obj = {} function obj:id(...) return ... end local t = {3, 1, 2} local ok = pcall(function(x) pcall(table.sort, obj:id(x)) end, t) print(ok, t[1], t[2], t[3]), a helper-receives sort wrote back the same true<TAB>1<TAB>2<TAB>3, an insert through a vararg method target printed true<TAB>3<TAB>1<TAB>2<TAB>4, a vararg-method sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and a fresh vararg return and an equal-content vararg argument stayed copy-local printing true<TAB>3<TAB>1<TAB>2, while the third computer stayed unchanged, and at 0.2.57 a pcall-vararg-direct program printed exactly true<TAB>1<TAB>2<TAB>3 from local function idv(...) return ... end local t = {3, 1, 2} local ok = pcall(function(x) pcall(table.sort, idv(x)) end, t) print(ok, t[1], t[2], t[3]), a helper-forward sort wrote back the same true<TAB>1<TAB>2<TAB>3, an insert through a plain vararg identity printed true<TAB>3<TAB>1<TAB>2<TAB>4, a vararg-direct sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and a fresh vararg return and an equal-content vararg argument stayed copy-local printing true<TAB>3<TAB>1<TAB>2, while the third computer stayed unchanged, and at 0.2.58 a pcall-pick program printed exactly true<TAB>1<TAB>2<TAB>3 from local obj = {} function obj:pick(...) local a, b = ... return b end local t = {3, 1, 2} local ok = pcall(function(x) pcall(table.sort, obj:pick(9, x)) end, t) print(ok, t[1], t[2], t[3]), a plain pick wrote back the same true<TAB>1<TAB>2<TAB>3, an insert through a picked local printed true<TAB>3<TAB>1<TAB>2<TAB>4, a pick sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and a fresh second pack value and a rebound picked local stayed copy-local printing true<TAB>3<TAB>1<TAB>2, while the third computer stayed unchanged, and at 0.2.59 a pcall-call-index program printed exactly true<TAB>1<TAB>2<TAB>3 from local function wrap(y) return {y} end local t = {3, 1, 2} local ok = pcall(function(x) pcall(table.sort, wrap(x)[1]) end, t) print(ok, t[1], t[2], t[3]), a helper-return sort wrote back the same true<TAB>1<TAB>2<TAB>3, an insert through an indexed target printed true<TAB>3<TAB>1<TAB>2<TAB>4, a call-index sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and a fresh element and a computed key stayed copy-local printing true<TAB>3<TAB>1<TAB>2, and at 0.2.60 a pcall-field-return program printed exactly true<TAB>1<TAB>2<TAB>3 from local t = {3, 1, 2} local ok = pcall(function(x) local box = {v = x} local function get() return box end pcall(table.sort, get().v) end, t) print(ok, t[1], t[2], t[3]), a helper-return sort wrote back the same true<TAB>1<TAB>2<TAB>3, an insert through the field return printed true<TAB>3<TAB>1<TAB>2<TAB>4, a field-return sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and a fresh field and a computed key stayed copy-local printing true<TAB>3<TAB>1<TAB>2, and at 0.2.61 a pcall-deep-field-return program printed exactly true<TAB>1<TAB>2<TAB>3 from local t = {3, 1, 2} local ok = pcall(function(x) local box = {w = {v = x}} local function get() return box end pcall(table.sort, get().w.v) end, t) print(ok, t[1], t[2], t[3]), a helper-return sort wrote back the same true<TAB>1<TAB>2<TAB>3, an insert through the deep field return printed true<TAB>3<TAB>1<TAB>2<TAB>4, a deep-field-return sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and a fresh inner field and a computed inner key stayed copy-local printing true<TAB>3<TAB>1<TAB>2, and at 0.2.63 a pcall-helper-field program printed exactly true<TAB>1<TAB>2<TAB>3 from local function get(b) return b.v end local t = {3, 1, 2} local ok = pcall(function(x) local box = {v = x} local y = get(box) table.sort(y) end, t) print(ok, t[1], t[2], t[3]), a helper-return sort on the second parameter wrote back the same true<TAB>1<TAB>2<TAB>3, an insert through the helper-returned field printed true<TAB>3<TAB>1<TAB>2<TAB>4, a helper-return-field sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and a fresh field, a rebound field, an equal-content unregistered twin and a computed argument stayed copy-local printing true<TAB>3<TAB>1<TAB>2, and at 0.2.64 a pcall-whole-root program printed exactly true<TAB>1<TAB>2<TAB>3 from local function whole(b) return b end local t = {3, 1, 2} local ok = pcall(function(x) local box = {v = x} local y = whole(box) table.sort(y.v) end, t) print(ok, t[1], t[2], t[3]), an assignment receiver wrote back the same true<TAB>1<TAB>2<TAB>3, an insert through the receiving local's field printed true<TAB>3<TAB>1<TAB>2<TAB>4, a whole-root sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and a fresh field and an equal-content twin stayed copy-local printing true<TAB>3<TAB>1<TAB>2, and at 0.2.65 a pcall-chain-return program printed exactly true<TAB>1<TAB>2<TAB>3 from local function w(b) return b end local function o(b) return w(b) end local t = {3, 1, 2} local ok = pcall(function(x) local box = {v = x} local y = o(box) table.sort(y.v) end, t) print(ok, t[1], t[2], t[3]), an assignment receiver wrote back the same true<TAB>1<TAB>2<TAB>3, an insert through the forwarded field printed true<TAB>3<TAB>1<TAB>2<TAB>4, a chain-return sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and an equal-content twin and a value before the forwarding call stayed copy-local printing true<TAB>3<TAB>1<TAB>2, and at 0.2.66 a pcall-computed-key program printed exactly true<TAB>1<TAB>2<TAB>3 from local function whole(b) return b end local t = {3, 1, 2} local ok = pcall(function(x) local box = {v = x} local y = whole(box) local k = \"v\" table.sort(y[k]) end, t) print(ok, t[1], t[2], t[3]), an insert through the computed key printed true<TAB>3<TAB>1<TAB>2<TAB>4, a computed-key sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, an assignment receiver wrote back the same true<TAB>1<TAB>2<TAB>3, a call-returned key adopted the same true<TAB>1<TAB>2<TAB>3, and a differing key stayed copy-local printing true<TAB>3<TAB>1<TAB>2, while the third computer stayed unchanged, and at 0.2.70 a pcall-method-second program printed exactly true<TAB>1<TAB>2<TAB>3 from local t={3,1,2} local ok=pcall(function(x) local o={v=x} o.pair=function(self) return {9}, self.v end pcall(function(a,b) table.sort(b) end, o:pair()) end,t) print(ok,t[1],t[2],t[3]), an insert through the second parameter printed true<TAB>3<TAB>1<TAB>2<TAB>4, a method-second sort before an error persisted printing false<TAB>1<TAB>2<TAB>3, and a rebound second parameter and an equal-content twin stayed copy-local printing true<TAB>3<TAB>1<TAB>2, while the third computer stayed unchanged, and at 0.2.87 a metamethod-local alias of a field expression wrote through the field path printing exactly 1 from print(box.v.b) after t.a.b=1, through an alias chain, a deep field path, a field assignment and a field return of a field alias, while an equal-content twin field, a rebound field alias and a call-local field alias stayed copy-local, while the third computer stayed unchanged"
