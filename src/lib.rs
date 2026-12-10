//! CC: Tweaked for Horizon — the computer block family, its block entity, the terminal it draws
//! and the four `/computercraft` usages.
//!
//! CC: Tweaked's computer is a Lua 5.2 machine (`data/computercraft/lua/bios.lua` and a ROM
//! of 104 files). The port runs a documented **subset**, kept in [`runtime`] with its tests;
//! [`commands`] owns the command surface and the JSON readout, [`family`] the three blocks that
//! are computers, [`screen`] the geometry of the drawn terminal. This file is the glue: one
//! `BlockEntityPart` for the computers and one `impl Hooks` for the registration and the
//! commands.
//!
//! What each part of the old bundle became, and what the pinned API cannot express, is in
//! `notes.md` §"Migration to the SDK format".
use std::sync::{Mutex, OnceLock};

use mod_api::{
    BlockEntityEvent, BlockEntityPart, BlockEntitySubmitEvent, BlockEntityTickEvent,
    BlockEntityTicksEvent, BlockEntityUpdateTagEvent, BlockPart, BlockState, Capability,
    ClientHost, Command, CommandArgumentValue, Compound, Direction, Flow, Hooks, LevelHost,
    LevelRef, LevelSide, PayloadId, Registrar, RegistrationContext, RunModCommandEvent, ServerHost,
    StateForPlacementEvent, Tag, Text, ToClient,
};

pub mod commands;
pub mod drive;
pub mod events;
pub mod family;
pub mod modem;
pub mod modem_net;
pub mod monitor;
pub mod peripheral;
pub mod printer;
pub mod relay;
pub mod runtime;
pub mod screen;
pub mod speaker;

/// The computer's block entity's type, declared in code: the client sees this id, as it did
/// upstream. One type covers the whole family (`family::PATHS`).
pub const ENTITY: &str = "computercraft:computer";
/// The program a fresh computer runs: there is no ROM in this slice, so it reports the
/// version the ROM's `os.version()` answers and how to load one
/// (`data/computercraft/lua/bios.lua:38-40`).
const DEFAULT_PROGRAM: &str =
    "print(\"CraftOS 1.9\") print(\"no ROM: see\") print(\"/computercraft\")";
/// The terminal's ink: vanilla's sign-text grey, 0xRRGGBB (the API's text colour).
const TERMINAL_INK: u32 = 0x00d8_d8d8;

/// The registered clientbound channel a modem packet travels on (play, version `"1"`).
pub const MODEM_CHANNEL: &str = "computercraft:modem";

/// The modem token, kept from registration so a transmitter can send on it.
static MODEM_DOWNLINK: OnceLock<ToClient<modem_net::ModemPacket>> = OnceLock::new();

/// Every receiver the last `modemsend` found, kept so a later command could read it back.
fn last_send() -> &'static Mutex<Vec<[i32; 3]>> {
    static LAST: OnceLock<Mutex<Vec<[i32; 3]>>> = OnceLock::new();
    LAST.get_or_init(|| Mutex::new(Vec::new()))
}

/// What a computer keeps in its saved compound: the program, the terminal it printed and
/// the two flags the tick and the commands act on.
#[derive(Debug, Clone, PartialEq)]
struct Computer {
    program: String,
    buffer: Vec<String>,
    running: bool,
    powered: bool,
    /// The events a modem packet delivered to this program, in arrival order. Kept whole
    /// for the program invocation: a resume replays the chunk over this prefix.
    events: Vec<events::Event>,
    /// The filter a suspended program is waiting on (`Some(None)` waits for any event), or
    /// `None` when it is not suspended.
    waiting: Option<Option<String>>,
    /// Where the suspended scan stopped: a matching event at or after here resumes it.
    wait_cursor: usize,
}

impl Computer {
    /// A freshly placed computer: the boot program, an empty terminal, powered on.
    fn fresh() -> Self {
        Self {
            program: DEFAULT_PROGRAM.to_owned(),
            buffer: Vec::new(),
            running: false,
            powered: true,
            events: Vec::new(),
            waiting: None,
            wait_cursor: 0,
        }
    }

    /// The computer in `nbt`, with the defaults for anything a saved computer lacks (an
    /// older save, or a client's copy before the first tag arrives).
    fn read(nbt: &Compound) -> Self {
        let program = match nbt.get(&"Program".into()) {
            Some(Tag::String(text)) => text.to_string_lossy(),
            _ => DEFAULT_PROGRAM.to_owned(),
        };
        let buffer = match nbt.get(&"Buffer".into()) {
            Some(Tag::List(entries)) => entries
                .iter()
                .filter_map(|entry| match entry {
                    Tag::String(text) => Some(text.to_string_lossy()),
                    _ => None,
                })
                .collect(),
            _ => Vec::new(),
        };
        let flag = |name: &str, default: bool| match nbt.get(&name.into()) {
            Some(Tag::Byte(value)) => *value != 0,
            _ => default,
        };
        let events = match nbt.get(&"Events".into()) {
            Some(Tag::List(entries)) => entries.iter().filter_map(decode_event).collect(),
            _ => Vec::new(),
        };
        let waiting = match nbt.get(&"Waiting".into()) {
            Some(Tag::Byte(1)) => Some(None),
            Some(Tag::Byte(2)) => Some(Some(match nbt.get(&"WaitFilter".into()) {
                Some(Tag::String(text)) => text.to_string_lossy(),
                _ => String::new(),
            })),
            _ => None,
        };
        let wait_cursor = match nbt.get(&"WaitCursor".into()) {
            Some(Tag::Int(value)) => (*value).max(0) as usize,
            _ => 0,
        };
        Self {
            program,
            buffer,
            running: flag("Running", false),
            powered: flag("Powered", true),
            events,
            waiting,
            wait_cursor,
        }
    }

    /// Writes the whole computer into `nbt`, the saved compound the tick and the commands
    /// read back.
    fn write(&self, nbt: &mut Compound) {
        nbt.insert("Program".into(), Tag::String(self.program.as_str().into()));
        nbt.insert(
            "Buffer".into(),
            Tag::List(
                self.buffer
                    .iter()
                    .map(|line| Tag::String(line.as_str().into()))
                    .collect(),
            ),
        );
        nbt.insert("Running".into(), Tag::Byte(i8::from(self.running)));
        nbt.insert("Powered".into(), Tag::Byte(i8::from(self.powered)));
        nbt.insert(
            "Events".into(),
            Tag::List(self.events.iter().map(encode_event).collect()),
        );
        let (waiting, filter) = match &self.waiting {
            None => (0, String::new()),
            Some(None) => (1, String::new()),
            Some(Some(name)) => (2, name.clone()),
        };
        nbt.insert("Waiting".into(), Tag::Byte(waiting));
        nbt.insert("WaitFilter".into(), Tag::String(filter.as_str().into()));
        nbt.insert(
            "WaitCursor".into(),
            Tag::Int(i32::try_from(self.wait_cursor).unwrap_or(i32::MAX)),
        );
    }

    /// What clients get of the computer (`BlockEntity.getUpdateTag`): the terminal and the
    /// power flag, so the screen draws what the server ran.
    fn client_tag(&self) -> Compound {
        let mut tag = Compound::new();
        tag.insert(
            "Buffer".into(),
            Tag::List(
                self.buffer
                    .iter()
                    .map(|line| Tag::String(line.as_str().into()))
                    .collect(),
            ),
        );
        tag.insert("Powered".into(), Tag::Byte(i8::from(self.powered)));
        tag
    }
}

/// How deep a saved table may nest before decoding stops: a queued event is
/// written by this package, and a hand-edited save must not recurse unbounded.
const MAX_SAVED_TABLE_DEPTH: usize = 64;

/// One Lua value as a saved compound: its kind in `t`, its payload in `v` (a
/// number's bits in a `Long`, so no formatting round-trip can change it; a table
/// is a list of `{k, v}` compounds, key order deterministic). The scalar shapes
/// are the pre-table ones, so a save written before tables still decodes.
fn encode_value(value: &runtime::LuaValue) -> Compound {
    let mut arg = Compound::new();
    match value {
        runtime::LuaValue::Nil => {
            arg.insert("t".into(), Tag::String("z".into()));
        }
        runtime::LuaValue::Bool(flag) => {
            arg.insert("t".into(), Tag::String("b".into()));
            arg.insert("v".into(), Tag::Byte(i8::from(*flag)));
        }
        runtime::LuaValue::Number(number) => {
            arg.insert("t".into(), Tag::String("n".into()));
            arg.insert("v".into(), Tag::Long(number.to_bits() as i64));
        }
        runtime::LuaValue::Str(text) => {
            arg.insert("t".into(), Tag::String("s".into()));
            arg.insert("v".into(), Tag::String(text.as_str().into()));
        }
        runtime::LuaValue::Table(_) => {
            arg.insert("t".into(), Tag::String("t".into()));
            let entries = value
                .entries()
                .iter()
                .map(|(key, entry)| {
                    let mut saved = Compound::new();
                    saved.insert("k".into(), Tag::Compound(encode_value(key)));
                    saved.insert("v".into(), Tag::Compound(encode_value(entry)));
                    Tag::Compound(saved)
                })
                .collect();
            arg.insert("v".into(), Tag::List(entries));
        }
    }
    arg
}

/// The Lua value in a saved `encode_value` compound (`nil` for anything else).
fn decode_value(tag: &Tag, depth: usize) -> runtime::LuaValue {
    let Tag::Compound(arg) = tag else {
        return runtime::LuaValue::Nil;
    };
    let kind = match arg.get(&"t".into()) {
        Some(Tag::String(text)) => text.to_string_lossy(),
        _ => return runtime::LuaValue::Nil,
    };
    match (kind.as_str(), arg.get(&"v".into())) {
        ("n", Some(Tag::Long(bits))) => runtime::LuaValue::Number(f64::from_bits(*bits as u64)),
        ("s", Some(Tag::String(text))) => runtime::LuaValue::Str(text.to_string_lossy()),
        ("b", Some(Tag::Byte(flag))) => runtime::LuaValue::Bool(*flag != 0),
        ("t", Some(Tag::List(entries))) if depth < MAX_SAVED_TABLE_DEPTH => {
            let pairs: Vec<(runtime::LuaValue, runtime::LuaValue)> = entries
                .iter()
                .filter_map(|entry| {
                    let Tag::Compound(saved) = entry else {
                        return None;
                    };
                    Some((
                        decode_value(saved.get(&"k".into())?, depth + 1),
                        decode_value(saved.get(&"v".into())?, depth + 1),
                    ))
                })
                .collect();
            runtime::LuaValue::table(pairs).unwrap_or(runtime::LuaValue::Nil)
        }
        _ => runtime::LuaValue::Nil,
    }
}

/// One queued event as a saved compound: its name, and each argument encoded by
/// [`encode_value`].
fn encode_event(event: &events::Event) -> Tag {
    let args = event
        .args
        .iter()
        .map(|value| Tag::Compound(encode_value(value)))
        .collect();
    let mut saved = Compound::new();
    saved.insert("Name".into(), Tag::String(event.name.as_str().into()));
    saved.insert("Args".into(), Tag::List(args));
    Tag::Compound(saved)
}

/// The queued event in `tag`, or `None` when it is not one of this package's compounds.
fn decode_event(tag: &Tag) -> Option<events::Event> {
    let Tag::Compound(saved) = tag else {
        return None;
    };
    let name = match saved.get(&"Name".into()) {
        Some(Tag::String(text)) => text.to_string_lossy(),
        _ => return None,
    };
    let mut args = Vec::new();
    if let Some(Tag::List(entries)) = saved.get(&"Args".into()) {
        for entry in entries {
            if matches!(entry, Tag::Compound(_)) {
                args.push(decode_value(entry, 0));
            }
        }
    }
    Some(events::Event { name, args })
}

/// The computer's block entity: created for `computercraft:computer_normal`, ticked by the
/// server, sent to clients as its terminal, and drawn on its front face.
struct ComputerPart;

#[mod_api::horizon_part]
impl BlockPart for ComputerPart {
    /// `AbstractComputerBlock.getStateForPlacement`: the placed computer faces the player.
    /// A block entity Part is registered as a block Part for its blocks too, which is where
    /// a block moment like this one is asked.
    fn state_for_placement(
        &self,
        host: &dyn LevelHost,
        event: &mut StateForPlacementEvent<'_>,
    ) -> Option<Option<BlockState>> {
        if host
            .state_block(event.state)
            .is_none_or(|block| !family::is_computer(block))
        {
            return None;
        }
        let facing = runtime::facing_for_placement(event.context.yaw);
        let placed = host.state_with_property(event.state, "facing", facing)?;
        Some(Some(placed))
    }
}

#[mod_api::horizon_part]
impl BlockEntityPart for ComputerPart {
    /// `EntityBlock.newBlockEntity`: a computer block gets this port's entity, holding the
    /// boot program. On a client this creates the copy the server's tag is merged into.
    fn block_entity(
        &self,
        _level: LevelSide,
        _event: &mut BlockEntityEvent<'_>,
    ) -> Option<Compound> {
        let mut nbt = Compound::new();
        Computer::fresh().write(&mut nbt);
        Some(nbt)
    }

    /// `EntityBlock.getTicker`: the computer ticks.
    fn block_entity_ticks(&self, _host: &dyn mod_api::Host, event: &mut BlockEntityTicksEvent<'_>) {
        event.ticks = true;
    }

    /// One server tick: a powered computer that has not run its program yet runs it now —
    /// with its neighbours answering `peripheral.*` — keeps the terminal, lights `state=on` and
    /// pushes both to clients.
    fn block_entity_tick(&self, host: &mut dyn ServerHost, event: &mut BlockEntityTickEvent<'_>) {
        let mut computer = Computer::read(&event.entity.nbt);
        if !computer.powered {
            return;
        }
        if computer.running && computer.waiting.is_none() {
            return;
        }
        // The resume gate (the brief's stop condition, answered): a suspended program whose
        // queue has not gained a matching event does not run at all this tick, so a
        // `pullEvent` that never receives cannot wedge the server tick. A run that does
        // happen is bounded by `RUN_STEP_LIMIT` like every other run — a per-tick resume,
        // not a step budget shared across ticks.
        if let Some(filter) = &computer.waiting
            && !events::ready_to_run(&computer.events, computer.wait_cursor, filter.as_deref())
        {
            return;
        }
        let mut terminal = runtime::Terminal::new(runtime::TERM_WIDTH, runtime::TERM_LINES);
        let outcome = match in_place_level(host) {
            Some(level) => {
                let facing = facing_at(host, level, event.pos);
                let mut world = Lookup {
                    host: &mut *host,
                    level,
                    pos: event.pos,
                    facing,
                };
                runtime::run_events_with(
                    &computer.program,
                    &mut terminal,
                    &mut world,
                    &computer.events,
                )
            }
            // The level is not in place (a parked level): the program still runs, and every side
            // then reaches no peripheral, which is what the lookup answers without a level.
            None => runtime::run_events_with(
                &computer.program,
                &mut terminal,
                &mut runtime::NoPeripherals,
                &computer.events,
            ),
        };
        if let Err(error) = &outcome {
            terminal.write_line(&format!("error: {error}"));
        }
        computer.buffer = terminal.lines().to_vec();
        computer.running = true;
        match outcome {
            Ok(runtime::Outcome::Done) => {
                computer.waiting = None;
                computer.wait_cursor = 0;
            }
            Ok(runtime::Outcome::Awaiting { filter, cursor }) => {
                computer.waiting = Some(filter);
                computer.wait_cursor = cursor;
            }
            Err(_) => {
                computer.waiting = None;
                computer.wait_cursor = 0;
            }
        }
        computer.write(&mut event.entity.nbt);
        let _ = host.set_block_property(event.pos, "state", "on");
        // `Level.sendBlockUpdated`: a client's copy of the block entity only gets a new tag
        // when its block changes, so the terminal is pushed explicitly.
        host.block_entity_sync(event.pos);
        // The artefact's `ModemState` lives on the modem block, not the computer, so the channel
        // set is mirrored onto the modem beside this computer: a modem asked through the
        // read-only capability can then answer `isOpen` from a neighbour it may write for.
        mirror_channels(host, event.pos, &modem::channels_in(&event.entity.nbt));
    }

    /// `BlockEntity.getUpdateTag`: clients get the terminal, so the screen draws what the
    /// server ran.
    fn block_entity_update_tag(
        &self,
        event: &mut BlockEntityUpdateTagEvent<'_>,
    ) -> Option<Compound> {
        Some(Computer::read(&event.entity.nbt).client_tag())
    }

    /// `BlockEntityRenderer.submit`: the terminal's lines, drawn on the block's `facing`
    /// face with the font atlas.
    fn block_entity_submit(&self, host: &dyn ClientHost, event: &mut BlockEntitySubmitEvent<'_>) {
        let lines = Computer::read(&event.entity.nbt).buffer;
        if lines.is_empty() {
            return;
        }
        // The API reads a *position's* state property (`level_block_property`), not a
        // `BlockState`'s, so the state's own string is parsed (a tested helper:
        // `screen::facing_of`).
        let state = host.block_state_string(event.state);
        let facing = state
            .as_deref()
            .and_then(screen::facing_of)
            .unwrap_or("north");
        let (origin, degrees) = screen::pose(facing);
        event.draw.push();
        event.draw.translate(origin);
        event
            .draw
            .rotate_about([0.0, 1.0, 0.0], degrees, [0.0, 0.0, 0.0]);
        event
            .draw
            .scale([screen::FONT_SCALE, -screen::FONT_SCALE, screen::FONT_SCALE]);
        for (index, line) in lines.iter().enumerate() {
            let _ = event.draw.text(
                &Text::literal(line.as_str()),
                screen::line_origin(index),
                TERMINAL_INK,
                true,
                None,
            );
        }
        event.draw.pop();
    }
}

/// The monitor blocks answer the same capability the computer asks through. The pure rules live in
/// [`monitor`]; this is the pinned trait's thin adapter, as the harness's is in [`peripheral`].
impl peripheral::Peripheral for monitor::Monitor {
    fn peripheral_type(&self) -> String {
        monitor::Monitor::peripheral_type(self)
    }

    fn methods(&self) -> Vec<String> {
        monitor::Monitor::methods(self)
    }

    fn call(
        &self,
        _host: &mut dyn ServerHost,
        _at: [i32; 3],
        method: &str,
        arguments: &[runtime::LuaValue],
    ) -> Option<Result<runtime::LuaValue, String>> {
        self.answer(method, arguments)
    }
}

/// The disk drive answers the same capability the computer asks through. The pure rules live in
/// [`drive`]; this is the pinned trait's thin adapter, as the monitor's and the probe's are.
impl peripheral::Peripheral for drive::Drive {
    fn peripheral_type(&self) -> String {
        drive::Drive::peripheral_type(self)
    }

    fn methods(&self) -> Vec<String> {
        drive::Drive::methods(self)
    }

    fn call(
        &self,
        _host: &mut dyn ServerHost,
        _at: [i32; 3],
        method: &str,
        arguments: &[runtime::LuaValue],
    ) -> Option<Result<runtime::LuaValue, String>> {
        self.answer(method, arguments)
    }
}

/// The speaker block answers the same capability the computer asks through. The pure rules live in
/// [`speaker`]; this is the pinned trait's thin adapter, as the other answering blocks' are.
impl peripheral::Peripheral for speaker::Speaker {
    fn peripheral_type(&self) -> String {
        speaker::Speaker::peripheral_type(self)
    }

    fn methods(&self) -> Vec<String> {
        speaker::Speaker::methods(self)
    }

    fn call(
        &self,
        _host: &mut dyn ServerHost,
        _at: [i32; 3],
        method: &str,
        arguments: &[runtime::LuaValue],
    ) -> Option<Result<runtime::LuaValue, String>> {
        self.answer(method, arguments)
    }
}

/// The printer block answers the same capability the computer asks through. The pure rules live in
/// [`printer`]; this is the pinned trait's thin adapter, as the other answering blocks' are.
impl peripheral::Peripheral for printer::Printer {
    fn peripheral_type(&self) -> String {
        printer::Printer::peripheral_type(self)
    }

    fn methods(&self) -> Vec<String> {
        printer::Printer::methods(self)
    }

    fn call(
        &self,
        _host: &mut dyn ServerHost,
        _at: [i32; 3],
        method: &str,
        arguments: &[runtime::LuaValue],
    ) -> Option<Result<runtime::LuaValue, String>> {
        self.answer(method, arguments)
    }
}

/// The redstone relay block answers the same capability the computer asks through. The pure rules
/// live in [`relay`]; this is the pinned trait's thin adapter, as the other answering blocks' are.
impl peripheral::Peripheral for relay::Relay {
    fn peripheral_type(&self) -> String {
        relay::Relay::peripheral_type(self)
    }

    fn methods(&self) -> Vec<String> {
        relay::Relay::methods(self)
    }

    fn call(
        &self,
        _host: &mut dyn ServerHost,
        _at: [i32; 3],
        method: &str,
        arguments: &[runtime::LuaValue],
    ) -> Option<Result<runtime::LuaValue, String>> {
        self.answer(method, arguments)
    }
}

/// The four modem blocks answer the same capability the computer asks through. The pure rules
/// live in [`modem`]; this is the pinned trait's thin adapter, as the other answering blocks' are.
impl peripheral::Peripheral for modem::Modem {
    fn peripheral_type(&self) -> String {
        modem::Modem::peripheral_type(self)
    }

    fn methods(&self) -> Vec<String> {
        modem::Modem::methods(self)
    }

    /// A modem's methods are answered over its **computer's** saved channel list: the pin hands
    /// the handler out read-only, so the modem reads the computer beside it. A modem standing
    /// beside no computer holds no channel and says so.
    fn call(
        &self,
        host: &mut dyn ServerHost,
        at: [i32; 3],
        method: &str,
        arguments: &[runtime::LuaValue],
    ) -> Option<Result<runtime::LuaValue, String>> {
        if computer_beside(host, at).is_none() {
            return modem::Modem::with_channels(self.wireless, Vec::new())
                .answer(method, arguments);
        }
        // A modem's channels are the set mirrored from its computer, in the modem's own saved
        // compound: the pin hands this handler out read-only and inside a tick, when the
        // computer's own entity is out of the world and cannot be read.
        let levels = host.levels().list_levels();
        let channels = levels
            .iter()
            .find_map(|level| {
                Some(modem::channels_in(
                    &host.block_entity(*level, at)?.data(host)?,
                ))
            })
            .unwrap_or_default();
        modem::Modem::with_channels(self.wireless, channels).answer(method, arguments)
    }
}

/// The mod: no settings, only the two hooks and the Part's registration.
#[derive(Default)]
struct Mod;

#[mod_api::horizon_mod]
impl Hooks for Mod {
    /// Once, at startup: declare the computers' block entity type over the whole family, attach the
    /// Part to it, and let the probe block answer the peripheral key.
    fn register(&self, r: &mut dyn Registrar, _context: &RegistrationContext) {
        let kind = r
            .block_entity_type("computer")
            .blocks(&family::PATHS)
            .build();
        r.block_entity_part(&kind, ComputerPart)
            .expect("computercraft: the computer Part attaches to the type declared beside it");
        // The four modem blocks answer `isOpen` from a channel set their adjacent computer keeps
        // on them: they carry a block entity of this package too, so a computer's tick can write
        // a neighbour's saved compound (its own is out of the world for that tick).
        let _modem = r.block_entity_type("modem").blocks(&modem::PATHS).build();
        let harness = r.block_key(peripheral::HARNESS_BLOCK);
        r.block_capability(
            &peripheral::PERIPHERAL,
            &harness,
            |_host, _at, _state, _entity| Some(Box::new(peripheral::Harness)),
        );
        // The two upstream monitors are real answering peripherals, not just the probe: a
        // computer asks the same key and both report the one type the artefact documents.
        for (id, advanced) in [(monitor::MONITORS[0], false), (monitor::MONITORS[1], true)] {
            let block = r.block_key(id);
            r.block_capability(
                &peripheral::PERIPHERAL,
                &block,
                move |_host, _at, _state, _entity| Some(Box::new(monitor::Monitor::new(advanced))),
            );
        }
        // The jar's disk drive is a real answering peripheral too. The artefact's `state` property
        // (`empty`/`full`/`invalid`) is upstream's disk-present signal, so the provider reads the
        // neighbour's own state and hands the pure `Drive` the presence flag; the six-side lookup
        // and the 16-column wrap are the ones already proved for the probe and the monitors.
        let drive_block = r.block_key(drive::DRIVE_BLOCK);
        r.block_capability(
            &peripheral::PERIPHERAL,
            &drive_block,
            |host, _at, state, _entity| {
                let present = host
                    .block_state_string(state)
                    .is_some_and(|text| text.contains("state=full"));
                Some(Box::new(drive::Drive::new(present)))
            },
        );
        // The jar's speaker is a real answering peripheral too. The artefact's own block state is
        // only `facing`, so the provider needs no world read: it hands the pure `Speaker`, whose
        // only answer is the artefact's type (`getType`). Every sound method is blocked(lua-disk-media)
        // and `getVolume`/`setVolume` are not artefact methods, so none is carried.
        let speaker_block = r.block_key(speaker::SPEAKER_BLOCK);
        r.block_capability(
            &peripheral::PERIPHERAL,
            &speaker_block,
            |_host, _at, _state, _entity| Some(Box::new(speaker::Speaker::new())),
        );
        // The jar's printer is a real answering peripheral too. Its block state only describes the
        // two paper trays (`top`/`bottom`) and the facing, so the provider needs no world read: it
        // hands the pure `Printer`, whose one answer is the artefact's type. Every ink/paper/page
        // method is blocked(lua-item-surface), and `startPrint`/`getPaper` are not artefact methods.
        let printer_block = r.block_key(printer::PRINTER_BLOCK);
        r.block_capability(
            &peripheral::PERIPHERAL,
            &printer_block,
            |_host, _at, _state, _entity| Some(Box::new(printer::Printer::new())),
        );
        // The jar's redstone relay is a real answering peripheral too. Its block state is only
        // `facing`, so the provider needs no world read: it hands the pure `Relay`, whose one
        // answer is the artefact's `redstone_relay` type (javap's own string constant). The ten
        // inherited redstone methods take a `ComputerSide` this shared handler is never told,
        // so they are blocked(no-computer-side-redstone-access) and none is carried.
        let relay_block = r.block_key(relay::RELAY_BLOCK);
        r.block_capability(
            &peripheral::PERIPHERAL,
            &relay_block,
            |_host, _at, _state, _entity| Some(Box::new(relay::Relay::new())),
        );
        // The jar's four modem blocks are the same answering peripheral. `javap -c -p
        // ModemPeripheral.class` gives every one the literal type `modem`; the artefact's
        // `isWireless()` answer is a fact of which block is seen, so the provider hands the pure
        // `Modem` that flag. The five channel/network methods need a `PacketNetwork` and the
        // `modem_message` event queue, so they are blocked(no-modem-network-events), not invented.
        // A cable answers only with a modem attached (the jar's `modem` property is not `none`),
        // as in `CableBlockEntity.getPeripheral(Direction)`.
        for block in modem::BLOCKS {
            let key = r.block_key(block);
            let wireless = modem::is_wireless_block(block);
            let cable = block == modem::CABLE;
            r.block_capability(
                &peripheral::PERIPHERAL,
                &key,
                move |host, _at, state, _entity| {
                    if cable
                        && !host.block_state_string(state).is_some_and(|text| {
                            // The last property carries the state string's closing `]`.
                            text.split(',')
                                .find_map(|property| property.strip_prefix("modem="))
                                .is_some_and(|value| value.trim_end_matches(']') != "none")
                        })
                    {
                        return None;
                    }
                    Some(Box::new(modem::Modem::new(wireless)))
                },
            );
        }
        // 0.2.11: the modem network's clientbound channel. One typed declaration carries a
        // `ModemPacket` to every player's client (play, version "1"); the client hook below
        // applies the same routing rule the server command reports. A transport that cannot be
        // negotiated does not stop the computer from loading: the channel is `optional()`, so a
        // peer without it just receives nothing, and `modemsend` still answers the routing.
        let mut payloads = r.payload_handlers();
        let mut view = payloads.registrar("1");
        let _ = &mut view;
        let token = view
            .optional()
            .play_to_client_typed::<modem_net::ModemPacket>(
                PayloadId(MODEM_CHANNEL.to_owned()),
                |_packet, _context| Ok(()),
            );
        let _ = MODEM_DOWNLINK.set(token);
    }

    /// The four usages. `load`'s program is its last, greedy argument, so it can hold spaces
    /// (a chat line cannot hold a newline: separate statements with `;`).
    fn register_commands(
        &self,
        _host: &mut dyn ServerHost,
        event: &mut mod_api::RegisterCommandsEvent<'_>,
    ) {
        for (usage, level) in commands::usages() {
            event.commands.push(Command::op(usage, level));
        }
    }

    /// A player ran one of our usages: the server parsed it, so the arguments are typed and
    /// the permission check is done. Answer it and take it.
    fn run_mod_command(
        &self,
        host: &mut dyn ServerHost,
        event: &mut RunModCommandEvent<'_>,
    ) -> Flow {
        let invocation = event.command;
        if invocation.literals.first().map(String::as_str) != Some("computercraft") {
            return Flow::Continue;
        }
        let sub = invocation.literals.get(1).map_or("", String::as_str);
        let program = match invocation.argument("program") {
            Some(CommandArgumentValue::String(text)) => Some(text.as_str()),
            _ => None,
        };
        let switch = match invocation.argument("switch") {
            Some(CommandArgumentValue::String(word)) => Some(word.as_str()),
            _ => None,
        };
        let channel = match invocation.argument("channel") {
            Some(CommandArgumentValue::Integer(value)) => Some(value.to_string()),
            _ => None,
        };
        let side = match invocation.argument("side") {
            Some(CommandArgumentValue::String(word)) => Some(word.as_str()),
            _ => None,
        };
        let message = match invocation.argument("message") {
            Some(CommandArgumentValue::String(text)) => Some(text.as_str()),
            _ => None,
        };
        let asked = commands::asked(sub, program, switch, channel.as_deref(), side, message);
        let action = match asked {
            commands::Asked::Do(action) => action,
            commands::Asked::Refused(hint) => {
                let _ = host.commands().feedback(Text::literal(hint));
                return Flow::Cancel;
            }
            commands::Asked::Unknown => {
                let _ = host.commands().feedback(Text::literal(format!(
                    "Unknown usage: /computercraft {sub}"
                )));
                return Flow::Cancel;
            }
        };
        let Some(at) = invocation.argument("pos").and_then(|value| match value {
            CommandArgumentValue::BlockPos(at) => Some(*at),
            _ => None,
        }) else {
            let _ = host
                .commands()
                .feedback(Text::literal("Usage: /computercraft <usage> <x> <y> <z>"));
            return Flow::Cancel;
        };
        act(host, invocation.dimension, action, at);
        Flow::Cancel
    }
}

/// Runs one answered command against the computer at `at` in `dimension`, answering the
/// player through the command's own feedback channel.
/// `on_modem_packet`, the receiving half, on the server: every computer that heard `packet` (the
/// same [`modem_net::route`] the command reports) shows the artefact's `modem_message` line on its
/// terminal, in its saved `Buffer`, and every player sees it because the growing terminal is
/// pushed to clients like any other change. The clientbound payload carries the same packet, so a
/// client's own copy could draw it too; the buffer is where `/computercraft screen` reads it.
fn receive(
    host: &mut dyn ServerHost,
    level: LevelRef,
    heard: &[([i32; 3], f64)],
    packet: &modem_net::ModemPacket,
) {
    for (at, distance) in heard {
        let Some(entity) = host.block_entity(level, *at) else {
            continue;
        };
        let Some(data) = entity.data(host) else {
            continue;
        };
        let mut computer = Computer::read(&data);
        // The packet is always queued for the program: a suspended `os.pullEvent` resumes
        // on the next tick and prints the arguments itself. The 0.2.11 terminal line is
        // written only when no program is waiting, so a program that hears the packet
        // shows exactly what it printed, and one that does not keeps 0.2.11's line.
        events::enqueue(
            &mut computer.events,
            events::Event::modem_message(
                packet.channel,
                packet.reply_channel,
                &packet.message,
                *distance,
            ),
        );
        if computer.waiting.is_none() {
            for line in modem::message_lines(packet, *distance) {
                computer.buffer.push(line);
            }
            // A terminal holds its own rows: the artefact scrolls an older line off the top and the
            // run's own terminal (and `print`) keeps its lines, so the packet never erases them.
            let rows = computer.buffer.len().max(runtime::TERM_LINES);
            let overflow = computer.buffer.len().saturating_sub(rows);
            if overflow > 0 {
                computer.buffer.drain(..overflow);
            }
        }
        let mut saved = data;
        computer.write(&mut saved);
        let _ = entity.merge_data(host, saved);
        host.block_entity_sync(*at);
    }
}

fn act(
    host: &mut dyn ServerHost,
    dimension: mod_api::DimensionKey,
    action: commands::Action,
    at: [i32; 3],
) {
    let Some(name) = dimension.id(host) else {
        let _ = host
            .commands()
            .feedback(Text::literal("That dimension could not be read."));
        return;
    };
    let Some(level) = host.level(&name) else {
        let _ = host
            .commands()
            .feedback(Text::literal("That dimension is not loaded."));
        return;
    };
    let Some((block, entity)) = computer_at(host, dimension, at) else {
        let _ = host.commands().feedback(Text::literal(format!(
            "No computer at {},{},{}.",
            at[0], at[1], at[2]
        )));
        return;
    };

    let Some(data) = entity.data(host) else {
        let _ = host
            .commands()
            .feedback(Text::literal("That computer could not be read."));
        return;
    };
    let mut computer = Computer::read(&data);
    let mut wrote = data.clone();
    let answer = match &action {
        commands::Action::Screen => commands::screen_json(
            &block,
            at,
            computer.powered,
            computer.running,
            &computer.buffer,
        ),
        commands::Action::Load { program } => {
            computer.program.clone_from(program);
            computer.buffer.clear();
            computer.running = false;
            computer.events.clear();
            computer.waiting = None;
            computer.wait_cursor = 0;
            "Program loaded; it runs on the next tick.".to_owned()
        }
        commands::Action::Run => {
            computer.buffer.clear();
            computer.running = false;
            computer.events.clear();
            computer.waiting = None;
            computer.wait_cursor = 0;
            "Running again.".to_owned()
        }
        commands::Action::RunProgram { program } => {
            computer.program.clone_from(program);
            computer.buffer.clear();
            computer.running = false;
            computer.events.clear();
            computer.waiting = None;
            computer.wait_cursor = 0;
            "Program loaded and running; the terminal updates on the next tick.".to_owned()
        }
        commands::Action::Power { on } => {
            computer.powered = *on;
            computer.buffer.clear();
            computer.running = false;
            computer.events.clear();
            computer.waiting = None;
            computer.wait_cursor = 0;
            if *on {
                "Computer powered on.".to_owned()
            } else {
                "Computer powered off.".to_owned()
            }
        }
        commands::Action::ModemOpen { .. } | commands::Action::ModemClose { .. } => {
            let Some((method, channel, number)) = commands::channel_request(&action) else {
                let _ = host
                    .commands()
                    .feedback(Text::literal("That channel could not be read."));
                return;
            };
            // The sending computer's own modem stands beside it: its channel set lives there
            // (mirrored), not in the computer's compound.
            let sending_levels = host.levels().list_levels();
            let owned: Vec<i32> = Direction::ALL
                .iter()
                .filter_map(|direction| {
                    let normal = direction.normal();
                    let beside = [at[0] + normal[0], at[1] + normal[1], at[2] + normal[2]];
                    sending_levels.iter().find_map(|level| {
                        let block = level.block(host, beside)?;
                        modem::is_modem(&block.id(host)).then_some(())?;
                        host.block_entity(*level, beside)
                            .and_then(|entity| entity.data(host))
                            .map(|data| modem::channels_in(&data))
                    })
                })
                .flatten()
                .collect();
            let mut modem = modem::Modem::with_channels(false, owned);
            match modem.apply(method, &[runtime::LuaValue::Number(channel)]) {
                Some(Ok(_)) => {
                    modem::write_channels(&mut wrote, &modem.channels);
                    // The artefact keeps the channel on the modem: the change is mirrored now, so
                    // the modem answers `isOpen` before the computer's next tick.
                    mirror_channels(host, at, &modem.channels);
                    let open: Vec<String> = modem.channels.iter().map(i32::to_string).collect();
                    format!(
                        "Modem channel {number} {}; open: [{}].",
                        if method == "open" { "opened" } else { "closed" },
                        open.join(", ")
                    )
                }
                Some(Err(message)) => message,
                None => "That channel could not be read.".to_owned(),
            }
        }
        commands::Action::ModemSend {
            side,
            channel,
            message,
        } => modem_send(
            host,
            level,
            at,
            &data,
            &ModemSend {
                side,
                channel: *channel,
                message,
            },
        ),
    };
    if matches!(
        action,
        commands::Action::Load { .. }
            | commands::Action::Run
            | commands::Action::RunProgram { .. }
            | commands::Action::Power { .. }
    ) {
        computer.write(&mut wrote);
    }
    if wrote != data {
        // `merge_data` writes the compound and sends the block update, so the new terminal
        // reaches clients the way a changed block does upstream.
        let _ = entity.merge_data(host, wrote);
    }
    if matches!(action, commands::Action::Power { .. }) {
        // Off while it boots: the tick that runs the program lights it again.
        let _ = host.set_block_property(at, "state", "off");
        host.block_entity_sync(at);
    }
    let _ = host.commands().feedback(Text::literal(answer));
}

/// Writes the computer's channel set onto every modem block beside it, under
/// [`modem::CHANNELS_KEY`]. The artefact keeps its `ModemState` on the modem, so the modem is what
/// `isOpen` answers from: it is a block entity this package owns, written after the computer's own
/// tick has run (the computer's live entity is out of the world during that tick).
fn mirror_channels(host: &mut dyn ServerHost, computer: [i32; 3], channels: &[i32]) {
    let levels = host.levels().list_levels();
    for direction in Direction::ALL {
        let normal = direction.normal();
        let at = [
            computer[0] + normal[0],
            computer[1] + normal[1],
            computer[2] + normal[2],
        ];
        for level in &levels {
            let Some(block) = level.block(host, at) else {
                continue;
            };
            if !modem::is_modem(&block.id(host)) {
                continue;
            }
            // The pin refuses a block entity at a position that was not declared for it, so the
            // modem family is registered as one entity type beside the computer's: a neighbour's
            // entity is a different object and is read and written normally during a tick.
            if let Some(entity) = host.block_entity(*level, at) {
                let Some(mut data) = entity.data(host) else {
                    continue;
                };
                if modem::channels_in(&data) == channels {
                    continue;
                }
                modem::write_channels(&mut data, channels);
                let _ = entity.merge_data(host, data);
            }
        }
    }
}

/// The level a block at `every` is in, and the computer it answers for: the adjacent computer
/// beside a modem block, looked up through its position and the six neighbours.
/// The level a block at `every` is in, and the computer it answers for: the adjacent computer
/// beside a modem block, looked up through its position and the six neighbours.
fn computer_beside(host: &mut dyn ServerHost, at: [i32; 3]) -> Option<(LevelRef, [i32; 3])> {
    for direction in Direction::ALL {
        let normal = direction.normal();
        let neighbour = [at[0] + normal[0], at[1] + normal[1], at[2] + normal[2]];
        for level in host.levels().list_levels() {
            let Some(block) = level.block(host, neighbour) else {
                continue;
            };
            if family::is_computer(&block.id(host)) {
                return Some((level, neighbour));
            }
        }
    }
    None
}

/// The side of a computer at `at` facing `facing` the modem stands on, and that modem, when the
/// block beside it is one of this package's four modem blocks.
fn adjacent_modem(
    host: &mut dyn ServerHost,
    level: LevelRef,
    at: [i32; 3],
    facing: &str,
    side: &str,
) -> Option<(modem::Modem, [i32; 3])> {
    let (position, _normal) = peripheral::neighbour(at, facing, side)?;
    let block = level.block(host, position)?.id(host);
    modem::is_modem(&block).then(|| {
        (
            modem::Modem::with_channels(modem::is_wireless_block(&block), Vec::new()),
            position,
        )
    })
}

/// The three parts of `/computercraft modemsend`, borrowed together so the helper keeps a small
/// signature (the glue already threads `host`, `level`, `at` and the computer's compound).
struct ModemSend<'a> {
    side: &'a str,
    channel: i64,
    message: &'a str,
}

/// `/computercraft modemsend`: transmit `message` on `channel` from the modem on the computer's
/// `side`, through the pin's typed clientbound payload, and say what the pure routing rule says
/// heard it.
///
/// The two halves are both real: the payload route carries the packet to clients (the pin's
/// registered-payload transport, `Queued`), and the routing rule is what decides the answer —
/// each receiving computer shows the artefact's `modem_message` line on its terminal
/// ([`receive`]). A computer with no modem on `side`, a wired modem for a wireless rule, and an
/// unopened channel are all reported, never pretended.
fn modem_send(
    host: &mut dyn ServerHost,
    level: LevelRef,
    at: [i32; 3],
    data: &Compound,
    send: &ModemSend<'_>,
) -> String {
    let ModemSend {
        side,
        channel,
        message,
    } = *send;
    let facing = facing_at(host, level, at);
    let Some((modem, modem_at)) = adjacent_modem(host, level, at, &facing, side) else {
        return format!("No computercraft modem on the computer's {side} side (facing {facing}).");
    };
    let mut sender = modem::Modem::with_channels(modem.wireless, modem::channels_in(data));
    let Some(Ok(_)) = sender.apply("open", &[runtime::LuaValue::Number(channel as f64)]) else {
        return "Invalid channel number".to_owned();
    };
    // The transmitter's channel set is mirrored onto its modem, where `isOpen(pos)` reads it.
    mirror_channels(host, at, &sender.channels);
    let _ = data;
    let packet = modem_net::ModemPacket {
        channel: i32::try_from(channel).unwrap_or(i32::MAX),
        reply_channel: channel
            .checked_add(1)
            .and_then(|next| i32::try_from(next).ok())
            .unwrap_or(i32::MAX),
        message: message.to_owned(),
        origin: modem_at,
        wireless: modem.wireless,
    };
    if !modem_net::is_sendable(&packet) {
        return format!(
            "The message is too long: at most {} bytes.",
            modem_net::MAX_MESSAGE_BYTES
        );
    }
    let transmission = modem_net::Transmission {
        sender: at,
        packet: packet.clone(),
    };
    let mut heard = Vec::new();
    let levels = host.levels().list_levels();
    if let Some(world) = modem_world(host, &levels, level, &transmission, &packet) {
        heard = modem_net::route(&transmission, &world);
    }
    // The receiving half: each computer that the rule says heard the packet shows the
    // `modem_message` line on its terminal, so `/computercraft screen` reads it back.
    receive(host, level, &heard, &packet);
    // The pin's registered-payload send: the same packet crosses to every player's client on
    // `computercraft:modem` (the typed declaration stays the transport of record; a client that
    // has it can draw the line itself, the buffer above is the observable proof).
    if let Some(token) = MODEM_DOWNLINK.get() {
        let level_players = level.online_players(host).unwrap_or_default();
        for player in level_players {
            let _ = token.send(host, player, &packet);
        }
    }
    last_send()
        .lock()
        .map(|mut last| last.extend(heard.iter().map(|(at, _)| *at)))
        .ok();
    if heard.is_empty() {
        // The artefact's own silence, with the reason this slice can measure: a wireless packet
        // is heard by a computer with that channel open on a modem within range.
        let modems = modem_blocks_beside(host, level, at);
        modem_net::silence(&packet, &modems)
    } else {
        let lines: Vec<String> = heard
            .iter()
            .map(|(receiver, distance)| {
                format!(
                    "{},{},{} at {distance:.2} blocks",
                    receiver[0], receiver[1], receiver[2]
                )
            })
            .collect();
        format!(
            "Packet sent on channel {channel}: {} receiver(s): {}.",
            heard.len(),
            lines.join("; ")
        )
    }
}

/// Every computer near the transmission, with the channels it holds: the receivers the pure rule
/// decides over. A computer is "near" when it stands in the levels player-loaded chunks the
/// sender's position reaches ([`modem_net::WIRELESS_RANGE`] blocks), which is the same set the
/// artefact's wireless network samples; a wired packet considers the same set.
fn modem_world(
    host: &mut dyn ServerHost,
    levels: &[LevelRef],
    level: LevelRef,
    transmission: &modem_net::Transmission,
    packet: &modem_net::ModemPacket,
) -> Option<std::collections::BTreeMap<[i32; 3], modem_net::ModemState>> {
    use std::collections::BTreeMap;
    let radius = if packet.wireless {
        modem_net::WIRELESS_RANGE as i32
    } else {
        1
    };
    let mut world = BTreeMap::new();
    let origin = transmission.sender;
    for dx in -radius..=radius {
        for dy in -radius..=radius {
            for dz in -radius..=radius {
                let at = [origin[0] + dx, origin[1] + dy, origin[2] + dz];
                // A block-entity read made here, in the sending command, finds nothing; the
                // computer's compound is read from the level that reports it (see `read_at`).
                let (Some(block), Some((read_level, data))) =
                    (level.block(host, at), read_at(host, levels, at))
                else {
                    continue;
                };
                let id = block.id(host);
                if !family::is_computer(&id) {
                    continue;
                }
                let _ = read_level;
                let channels = modem::channels_in(&data);
                if channels.is_empty() {
                    continue;
                }
                // A computer hears on its modems: the nearest modem block decides wired/wireless.
                let wireless = modem_beside(host, level, at);
                world.insert(
                    at,
                    modem_net::ModemState::at(wireless, at).with_channels(channels),
                );
            }
        }
    }
    Some(world)
}

/// A block entity's compound at `at`, read from whichever open level reports one: the same entity
/// can be addressable from more than one level handle, and the sending command must not assume
/// the first answers.
fn read_at(
    host: &mut dyn ServerHost,
    levels: &[LevelRef],
    at: [i32; 3],
) -> Option<(LevelRef, Compound)> {
    for level in levels {
        if let Some(data) = host
            .block_entity(*level, at)
            .and_then(|entity| entity.data(host))
        {
            return Some((*level, data));
        }
    }
    None
}

/// Whether each of the six sides of the computer at `at` holds one of this package's modem
/// blocks, as the silence message names them.
fn modem_blocks_beside(host: &mut dyn ServerHost, level: LevelRef, at: [i32; 3]) -> Vec<String> {
    Direction::ALL
        .iter()
        .filter_map(|direction| {
            let normal = direction.normal();
            let beside = [at[0] + normal[0], at[1] + normal[1], at[2] + normal[2]];
            let id = level.block(host, beside)?.id(host);
            modem::is_modem(&id).then_some(id)
        })
        .collect()
}

/// Whether the computer at `at` has a wireless modem beside it (any of its six neighbours with a
/// wireless modem block counts).
fn modem_beside(host: &mut dyn ServerHost, level: LevelRef, at: [i32; 3]) -> bool {
    Direction::ALL.iter().any(|direction| {
        let normal = direction.normal();
        let neighbour = [at[0] + normal[0], at[1] + normal[1], at[2] + normal[2]];
        level
            .block(host, neighbour)
            .is_some_and(|block| modem::is_wireless_block(&block.id(host)))
    })
}

/// The computer at `at`, with the block it is: a vanilla block entity or another mod's is
/// refused before its data is read.
fn computer_at(
    host: &mut dyn ServerHost,
    dimension: mod_api::DimensionKey,
    at: [i32; 3],
) -> Option<(String, mod_api::BlockEntityRef)> {
    let name = dimension.id(host)?;
    let level = host.level(&name)?;
    let block = level.block(host, at)?;
    let id = block.id(host).to_string();
    if !family::is_computer(&id) {
        return None;
    }
    let entity = host.block_entity(level, at)?;
    Some((id, entity))
}

// ---------------------------------------------------------------------------
// The peripheral lookup a running program performs
// ---------------------------------------------------------------------------

/// The level a computer is in, for a tick that is given no level: the one `in_place` names (the
/// levels the game is acting on, after parked ones), the same helper `bigreactors` and
/// `pneumaticcraft` use. A tick fires for one level, so the first level in place is that one.
fn in_place_level(host: &dyn ServerHost) -> Option<LevelRef> {
    host.levels()
        .list_levels()
        .into_iter()
        .find(|level| level.in_place(host))
}

/// The `facing` of the computer at `pos`, read from its block state: the API reads a *position's*
/// property, and this glue has the state string (`screen::facing_of` is the tested parser).
fn facing_at(host: &dyn ServerHost, level: LevelRef, pos: [i32; 3]) -> String {
    level
        .block_state(host, pos)
        .and_then(|state| host.block_state_string(state))
        .as_deref()
        .and_then(screen::facing_of)
        .unwrap_or("north")
        .to_owned()
}

/// The [`Direction`] a normal is, for the capability lookup's `side`.
fn direction_of(normal: [i32; 3]) -> Option<Direction> {
    Direction::ALL
        .into_iter()
        .find(|direction| direction.normal() == normal)
}

/// The world a running program sees: the six blocks beside the computer, asked for
/// `computercraft:peripheral`.
struct Lookup<'a> {
    host: &'a mut dyn ServerHost,
    level: LevelRef,
    pos: [i32; 3],
    facing: String,
}

impl Lookup<'_> {
    /// The peripheral `side` reaches, asked through the face of it the computer touches (a
    /// neighbour is reached from the side that looks back at us, as a pipe asks a tank).
    fn peripheral(&mut self, side: &str) -> Option<Capability<dyn peripheral::Peripheral>> {
        self.neighbour_block(side)
            .and_then(|(at, capability)| capability.map(|found| (at, found)))
            .map(|(_, found)| found)
    }

    /// The peripheral `side` reaches, with the block position it stood at.
    fn neighbour_block(&mut self, side: &str) -> Option<(BlockPos, FoundPeripheral)> {
        let (at, normal) = peripheral::neighbour(self.pos, &self.facing, side)?;
        let direction = direction_of(normal)?;
        Some((
            at,
            self.level.capability(
                &mut *self.host,
                &peripheral::PERIPHERAL,
                at,
                Some(direction.opposite()),
            ),
        ))
    }
}

/// A block position in the world a program looks out at.
type BlockPos = [i32; 3];

/// What the capability lookup answered at one neighbour: a peripheral, or nothing that answers.
type FoundPeripheral = Option<Capability<dyn peripheral::Peripheral>>;

impl runtime::World for Lookup<'_> {
    fn peripheral_type(&mut self, side: &str) -> Option<String> {
        self.peripheral(side).map(|found| found.peripheral_type())
    }

    fn peripheral_methods(&mut self, side: &str) -> Option<Vec<String>> {
        self.peripheral(side).map(|found| found.methods())
    }

    fn peripheral_call(
        &mut self,
        side: &str,
        method: &str,
        arguments: &[runtime::LuaValue],
    ) -> Result<runtime::LuaValue, String> {
        let Some((at, Some(found))) = self.neighbour_block(side) else {
            return Ok(runtime::LuaValue::Nil);
        };
        found
            .call(&mut *self.host, at, method, arguments)
            .unwrap_or_else(|| {
                Err(format!(
                    "attempt to call a nil value (method '{method}' of {})",
                    found.peripheral_type()
                ))
            })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_table_argument_survives_the_saved_event_encoding() {
        let table = runtime::LuaValue::array(vec![
            runtime::LuaValue::Number(1.0),
            runtime::LuaValue::Str("x".to_owned()),
        ]);
        let event = events::Event {
            name: "rednet_message".to_owned(),
            args: vec![table, runtime::LuaValue::Number(2.0)],
        };
        assert_eq!(decode_event(&encode_event(&event)), Some(event));
    }

    #[test]
    fn scalar_arguments_keep_their_saved_encoding() {
        // The pre-table shapes (`t`/`v` compounds) decode back to the same scalars.
        let event = events::Event::modem_message(65_536, 65_537, "hello", 3.0);
        assert_eq!(decode_event(&encode_event(&event)), Some(event));
    }
}
