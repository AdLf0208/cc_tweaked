//! The monitor family: the two upstream blocks that *answer* `computercraft:peripheral`.
//!
//! Pure: no host, no world. [`Monitor`] is the answering peripheral; `lib.rs` implements the
//! pinned [`Peripheral`](crate::peripheral::Peripheral) trait over it and registers the two blocks.
//! Everything here is read from the artefact's own shipped data (`rom/help/monitors.txt`,
//! `rom/programs/monitor.lua`, the blockstates and the recipes) — see `FINDINGS.md`.
//!
//! Upstream's Lua checks `peripheral.getType(side) == "monitor"` for both variants. This port
//! namespaces every type it answers (the probe answers `computercraft:harness`), so the monitor
//! answers `computercraft:monitor`; the one-block terminal's 16-column wrap is unchanged.

use crate::runtime::{LuaValue, TERM_LINES, TERM_WIDTH, Terminal};

/// The type name both monitors answer (`rom/help/monitors.txt`).
pub const MONITOR_TYPE: &str = "computercraft:monitor";

/// The two monitor blocks, by id.
pub const MONITORS: [&str; 2] = [
    "computercraft:monitor_normal",
    "computercraft:monitor_advanced",
];

/// The same two, by registrar path.
pub const PATHS: [&str; 2] = ["monitor_normal", "monitor_advanced"];

/// The methods the artefact lists, in the order `rom/help/monitors.txt` gives them, with
/// `setTextScale` (accepted by `rom/programs/monitor.lua`) appended.
pub const METHODS: [&str; 17] = [
    "write",
    "blit",
    "clear",
    "clearLine",
    "getCursorPos",
    "setCursorPos",
    "setCursorBlink",
    "isColor",
    "setTextColor",
    "setBackgroundColor",
    "getTextColor",
    "getBackgroundColor",
    "getSize",
    "scroll",
    "setPaletteColor",
    "getPaletteColor",
    "setTextScale",
];

/// Whether `block` (a block id) is one of this port's monitors.
#[must_use]
pub fn is_monitor(block: &str) -> bool {
    MONITORS.contains(&block)
}

/// The registrar path of `block`, when it is one of this port's monitors.
#[must_use]
pub fn path(block: &str) -> Option<&'static str> {
    MONITORS
        .iter()
        .position(|member| *member == block)
        .map(|index| PATHS[index])
}

/// The answer a monitor block gives through `computercraft:peripheral`.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Monitor {
    /// Whether this is the advanced (colour) monitor: only it answers `isColor` true upstream.
    pub advanced: bool,
}

impl Monitor {
    /// A normal (`false`) or advanced (`true`) monitor's answer.
    #[must_use]
    pub fn new(advanced: bool) -> Self {
        Self { advanced }
    }

    /// Both variants answer the same type; `rom/help/monitors.txt` does not distinguish them.
    #[must_use]
    pub fn peripheral_type(&self) -> String {
        MONITOR_TYPE.to_owned()
    }

    /// The artefact's method list, as Lua strings.
    #[must_use]
    pub fn methods(&self) -> Vec<String> {
        METHODS.iter().map(|name| (*name).to_owned()).collect()
    }

    /// The methods answerable without a mutable terminal, Lua tables or an event queue. The rest
    /// are named (so `peripheral.getNames` is faithful) but refuse with a Lua-style error naming
    /// the surface they need, rather than silently answering `nil`.
    #[must_use]
    pub fn answer(&self, method: &str, arguments: &[LuaValue]) -> Option<Result<LuaValue, String>> {
        match method {
            "isColor" => Some(Ok(LuaValue::Bool(self.advanced))),
            // No tables in the subset: the size arrives as one tab-separated line, as getNames
            // does for the method list.
            "getSize" => Some(Ok(LuaValue::Str(format!("{TERM_WIDTH}\t{TERM_LINES}")))),
            "getTextScale" => Some(Ok(LuaValue::Number(1.0))),
            // `rom/programs/monitor.lua` accepts a scale from 0.5 to 5; the subset can at least
            // validate the number even though there is no display to rescale yet.
            "setTextScale" => Some(match arguments.first() {
                Some(LuaValue::Number(scale)) if (0.5..=5.0).contains(scale) => Ok(LuaValue::Nil),
                _ => Err("Invalid scale (setTextScale wants a number from 0.5 to 5)".to_owned()),
            }),
            "write" | "blit" | "clear" | "clearLine" | "getCursorPos" | "setCursorPos"
            | "setCursorBlink" | "setTextColor" | "setBackgroundColor" | "getTextColor"
            | "getBackgroundColor" | "scroll" | "setPaletteColor" | "getPaletteColor" => Some(Err(
                format!("monitor method {method} needs the Lua terminal surface"),
            )),
            _ => None,
        }
    }
}

/// The exact lines the one-block terminal shows when a program prints the monitor type.
#[must_use]
pub fn wrapped_type() -> Vec<String> {
    let mut terminal = Terminal::new(TERM_WIDTH, TERM_LINES);
    terminal.write_line(MONITOR_TYPE);
    terminal.lines().to_vec()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn both_upstream_monitors_are_members_and_a_vanilla_block_is_not() {
        for block in MONITORS {
            assert!(is_monitor(block), "{block}");
        }
        assert_eq!(MONITORS.len(), 2, "the jar ships two monitor blocks");
        for block in [
            "computercraft:computer_normal",
            "computercraft:peripheral_harness",
            "minecraft:stone",
            "",
        ] {
            assert!(!is_monitor(block), "{block}");
        }
    }

    #[test]
    fn the_two_spellings_line_up() {
        for (index, path_name) in PATHS.iter().enumerate() {
            assert_eq!(MONITORS[index], format!("computercraft:{path_name}"));
            assert_eq!(path(MONITORS[index]), Some(*path_name));
        }
        assert_eq!(path("minecraft:stone"), None);
    }

    #[test]
    fn both_monitors_answer_the_same_type() {
        // The artefact's `monitor` program and help both use one type for both variants.
        for advanced in [false, true] {
            assert_eq!(Monitor::new(advanced).peripheral_type(), MONITOR_TYPE);
        }
        assert_eq!(MONITOR_TYPE, "computercraft:monitor");
    }

    #[test]
    fn the_type_wraps_at_the_one_block_terminals_width() {
        // The assertion the in-game leg reads through `/computercraft screen`: 21 characters split
        // at column 16, exactly as the port's Terminal wraps every printed line.
        assert_eq!(wrapped_type(), ["computercraft:mo", "nitor"]);
    }

    #[test]
    fn the_method_list_is_the_artefacts() {
        assert_eq!(
            Monitor::new(false).methods(),
            [
                "write",
                "blit",
                "clear",
                "clearLine",
                "getCursorPos",
                "setCursorPos",
                "setCursorBlink",
                "isColor",
                "setTextColor",
                "setBackgroundColor",
                "getTextColor",
                "getBackgroundColor",
                "getSize",
                "scroll",
                "setPaletteColor",
                "getPaletteColor",
                "setTextScale",
            ]
        );
    }

    #[test]
    fn the_terminal_free_methods_answer_and_the_others_name_their_gap() {
        let normal = Monitor::new(false);
        let advanced = Monitor::new(true);
        assert_eq!(
            normal.answer("isColor", &[]),
            Some(Ok(LuaValue::Bool(false)))
        );
        assert_eq!(
            advanced.answer("isColor", &[]),
            Some(Ok(LuaValue::Bool(true)))
        );
        // No tables in the subset: the size is one tab-separated line, like getNames.
        assert_eq!(
            normal.answer("getSize", &[]),
            Some(Ok(LuaValue::Str(format!("{TERM_WIDTH}\t{TERM_LINES}"))))
        );
        assert_eq!(
            normal.answer("getTextScale", &[]),
            Some(Ok(LuaValue::Number(1.0)))
        );
        // The scale range is the one `rom/programs/monitor.lua` checks before calling.
        assert_eq!(
            normal.answer("setTextScale", &[LuaValue::Number(2.0)]),
            Some(Ok(LuaValue::Nil))
        );
        assert!(matches!(
            normal.answer("setTextScale", &[LuaValue::Number(6.0)]),
            Some(Err(_))
        ));
        assert_eq!(
            normal.answer("write", &[]),
            Some(Err(
                "monitor method write needs the Lua terminal surface".to_owned()
            ))
        );
        assert_eq!(normal.answer("explode", &[]), None);
    }
}
