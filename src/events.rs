//! The computer's event queue: the events a running program can pull with `os.pullEvent`.
//!
//! Pure: no host, no world. A program's run is **resumed by deterministic replay** (see
//! `runtime::run_events_with`): the queue is the program's only stateful input, so re-running
//! the chunk with the same event prefix reaches the same suspended `pullEvent` with the same
//! scopes. The tick only re-runs a waiting program when [`ready_to_run`] says a matching
//! event has arrived since it suspended, so a program that never receives cannot wedge the
//! tick — that (a per-tick resume) plus the run's own step budget is the bounding mechanism.

use crate::runtime::LuaValue;

/// How many events one program invocation keeps. The queue is replayed from its head on every
/// resume, so it is bounded like every other buffer this port keeps; enqueuing past the bound
/// drops the oldest event (a recorded deviation from upstream's larger queue).
pub const MAX_EVENTS: usize = 64;

/// The event a modem packet delivers to a program that holds its channel open.
pub const MODEM_MESSAGE: &str = "modem_message";

/// One queued event: its name and the arguments `os.pullEvent` returns after the name.
#[derive(Debug, Clone, PartialEq)]
pub struct Event {
    /// The event's name (`modem_message`).
    pub name: String,
    /// The event's arguments, in the order `os.pullEvent` returns them.
    pub args: Vec<LuaValue>,
}

impl Event {
    /// The `modem_message` a packet delivers: the artefact's arguments are
    /// `event, side, channel, replyChannel, message, distance`, and this port's
    /// per-computer `side` is the receiver's own modem side, which the router does not
    /// carry, so the arguments are `channel, replyChannel, message, distance` — exactly
    /// the values the terminal line and `print(c, m)` in the brief's program read.
    #[must_use]
    pub fn modem_message(channel: i32, reply_channel: i32, message: &str, distance: f64) -> Self {
        Self {
            name: MODEM_MESSAGE.to_owned(),
            args: vec![
                LuaValue::Number(f64::from(channel)),
                LuaValue::Number(f64::from(reply_channel)),
                LuaValue::Str(message.to_owned()),
                LuaValue::Number(distance),
            ],
        }
    }

    /// Whether this event is the one `filter` asks for (`None` asks for any event).
    #[must_use]
    pub fn matches(&self, filter: Option<&str>) -> bool {
        filter.is_none_or(|asked| asked == self.name)
    }

    /// Every value `os.pullEvent` returns for this event: its name first, then its arguments
    /// — the Lua multiple return `local t,c,r,m = os.pullEvent('modem_message')` binds.
    #[must_use]
    pub fn values(&self) -> Vec<LuaValue> {
        let mut values = Vec::with_capacity(self.args.len() + 1);
        values.push(LuaValue::Str(self.name.clone()));
        values.extend(self.args.iter().cloned());
        values
    }
}

/// Pulls the first event at or after `cursor` that `filter` matches (`None` matches any):
/// the event, and the cursor just past it. Events the filter does not match stay queued for
/// a later pull that asks for them; `None` when no queued event matches yet.
#[must_use]
pub fn pull(events: &[Event], cursor: usize, filter: Option<&str>) -> Option<(usize, Event)> {
    let at = events
        .iter()
        .skip(cursor)
        .position(|event| event.matches(filter))?
        + cursor;
    Some((at + 1, events[at].clone()))
}

/// Whether a program suspended at `cursor` asking for `filter` may run again: a matching
/// event stands in the queue at or after the place it suspended. A waiting program whose
/// queue has not grown does not run at all, which is what bounds the tick.
#[must_use]
pub fn ready_to_run(events: &[Event], cursor: usize, filter: Option<&str>) -> bool {
    events
        .iter()
        .skip(cursor)
        .any(|event| event.matches(filter))
}

/// Adds `event` to the queue, dropping the oldest when the queue is at [`MAX_EVENTS`].
pub fn enqueue(events: &mut Vec<Event>, event: Event) {
    if events.len() >= MAX_EVENTS {
        events.remove(0);
    }
    events.push(event);
}

#[cfg(test)]
mod tests {
    use super::*;

    fn modem() -> Event {
        Event::modem_message(65_536, 65_537, "hello", 3.0)
    }

    #[test]
    fn a_modem_message_carries_the_artefacts_arguments() {
        let event = modem();
        assert_eq!(event.name, MODEM_MESSAGE);
        assert_eq!(
            event.args,
            [
                LuaValue::Number(65_536.0),
                LuaValue::Number(65_537.0),
                LuaValue::Str("hello".to_owned()),
                LuaValue::Number(3.0),
            ]
        );
        assert_eq!(
            event.values(),
            [
                LuaValue::Str(MODEM_MESSAGE.to_owned()),
                LuaValue::Number(65_536.0),
                LuaValue::Number(65_537.0),
                LuaValue::Str("hello".to_owned()),
                LuaValue::Number(3.0),
            ]
        );
    }

    #[test]
    fn pull_returns_the_first_match_and_leaves_the_rest_queued() {
        let timer = Event {
            name: "timer".to_owned(),
            args: vec![LuaValue::Number(1.0)],
        };
        let events = vec![timer, modem()];
        let (cursor, event) = pull(&events, 0, Some(MODEM_MESSAGE)).expect("the modem event");
        assert_eq!(event.name, MODEM_MESSAGE);
        assert_eq!(cursor, 2);
        // The unmatched timer is still there for a pull that asks for any event.
        let (cursor, event) = pull(&events, 0, None).expect("any event");
        assert_eq!(event.name, "timer");
        assert_eq!(cursor, 1);
        assert_eq!(pull(&events, 2, None), None);
        assert_eq!(pull(&events, 0, Some("disk")), None);
    }

    #[test]
    fn a_waiting_program_is_ready_only_once_a_match_arrives_after_it_suspended() {
        let events = vec![modem()];
        // Suspended past the modem event already consumed: not ready on the same queue.
        assert!(!ready_to_run(&events, 1, Some(MODEM_MESSAGE)));
        assert!(ready_to_run(&events, 0, Some(MODEM_MESSAGE)));
        // A later arrival of the asked-for kind makes it ready; another kind does not.
        let mut events = events;
        enqueue(
            &mut events,
            Event {
                name: "timer".to_owned(),
                args: Vec::new(),
            },
        );
        assert!(!ready_to_run(&events, 1, Some(MODEM_MESSAGE)));
        enqueue(&mut events, modem());
        assert!(ready_to_run(&events, 1, Some(MODEM_MESSAGE)));
    }

    #[test]
    fn the_queue_is_bounded_and_drops_the_oldest() {
        let mut events = Vec::new();
        for index in 0..(MAX_EVENTS + 2) {
            enqueue(
                &mut events,
                Event {
                    name: format!("e{index}"),
                    args: Vec::new(),
                },
            );
        }
        assert_eq!(events.len(), MAX_EVENTS);
        assert_eq!(events[0].name, "e2");
    }
}
