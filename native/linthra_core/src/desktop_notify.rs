//! The "now playing" desktop notification on Linux: what it says
//! (`nowPlayingNotification`), when one goes out (`TrackChangeNotifier`), and
//! how it is delivered (`DBusDesktopNotifier`), all in
//! lib/core/services/notifications/. Dart keeps the bus, the timer and the
//! files; the rules are here.

use crate::dart_str::trim;
use crate::mpris::Track;

/// The title a track with no title of its own gets.
pub const UNKNOWN_TITLE: &str = "Unknown track";

/// The notification's title and body for a track: its trimmed title (or
/// [UNKNOWN_TITLE]), and its artist and album, each only when known.
pub fn content(title: &str, artist: Option<&str>, album: Option<&str>) -> (String, String) {
    let title = trim(title);
    let title = if title.is_empty() {
        UNKNOWN_TITLE
    } else {
        title
    };
    let body: Vec<&str> = [artist, album]
        .into_iter()
        .flatten()
        .filter(|part| !part.is_empty())
        .collect();
    (title.to_string(), body.join(" \u{2022} "))
}

/// What may become the notification's image, by its scheme.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Image {
    /// A local file a notification server can read.
    Use,
    /// Never: a `content:` URI nothing on Linux opens, and a web URL that
    /// may carry a token and that the server would fetch itself.
    Refuse,
    /// An app-internal reference: the cached copy's file, if there is one.
    Cached,
}

pub fn image(scheme: &str) -> Image {
    match scheme.to_ascii_lowercase().as_str() {
        "file" => Image::Use,
        "content" | "http" | "https" => Image::Refuse,
        _ => Image::Cached,
    }
}

/// The default shortest gap between two notifications. Skipping through a
/// playlist otherwise stacks one per track.
pub const MIN_INTERVAL_US: i64 = 5_000_000;

/// When the notifier asks for a notification: on every state while a song
/// is playing. `token` names the song for Dart, which keeps the track.
#[derive(Clone, Debug, PartialEq)]
pub struct Pacer {
    min_interval_us: i64,
    announced: Option<Track>,
    last_at_us: Option<i64>,
    pending: Option<(Track, i64)>,
    timer: bool,
}

/// What to do after a state or a timer.
#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct Step {
    /// Show the notification for the song with this token.
    pub announce: Option<i64>,
    /// Cancel the timer that is waiting.
    pub cancel_timer: bool,
    /// Start a timer that fires after this long.
    pub arm_timer_us: Option<i64>,
}

impl Default for Pacer {
    fn default() -> Self {
        Pacer::new(MIN_INTERVAL_US)
    }
}

impl Pacer {
    pub fn new(min_interval_us: i64) -> Pacer {
        Pacer {
            min_interval_us,
            announced: None,
            last_at_us: None,
            pending: None,
            timer: false,
        }
    }

    /// A new playback state at `now_us` on a monotonic clock. `track` is
    /// the current song, if any, and `playing` whether it is playing (or
    /// stalled with sound wanted). `enabled` is the setting.
    pub fn on_state(
        &mut self,
        supported: bool,
        track: Option<(Track, i64)>,
        playing: bool,
        enabled: bool,
        now_us: i64,
    ) -> Step {
        if !supported {
            return Step::default();
        }
        // A pending song that is no longer the one playing is dropped; one
        // that still is follows its newest copy.
        if let Some((pending, _)) = &self.pending {
            self.pending = match &track {
                Some(current) if playing && pending.same_song(&current.0) => Some(current.clone()),
                _ => None,
            };
        }
        let Some(track) = track else {
            return Step::default();
        };
        if !playing {
            return Step::default();
        }
        if self
            .announced
            .as_ref()
            .is_some_and(|announced| announced.same_song(&track.0))
        {
            self.announced = Some(track.0);
            return Step::default();
        }
        if !enabled {
            // Turned off: the song counts as told, so turning the setting
            // back on mid-song doesn't announce it late.
            self.announced = Some(track.0);
            return Step::default();
        }
        // A clock that went backwards counts as a full interval.
        let since = match self.last_at_us {
            Some(last) if now_us >= last => now_us - last,
            _ => self.min_interval_us,
        };
        if since >= self.min_interval_us {
            return self.announce(track, now_us);
        }
        self.pending = Some(track);
        if self.timer {
            return Step::default();
        }
        self.timer = true;
        Step {
            arm_timer_us: Some(self.min_interval_us - since),
            ..Step::default()
        }
    }

    fn announce(&mut self, (track, token): (Track, i64), now_us: i64) -> Step {
        self.announced = Some(track);
        self.last_at_us = Some(now_us);
        self.pending = None;
        let cancel_timer = std::mem::replace(&mut self.timer, false);
        Step {
            announce: Some(token),
            cancel_timer,
            arm_timer_us: None,
        }
    }

    /// The timer fired at `now_us`: the song that waited goes out, unless it
    /// was told meanwhile or the setting is off.
    pub fn on_timer(&mut self, enabled: bool, now_us: i64) -> Step {
        self.timer = false;
        let Some(track) = self.pending.take() else {
            return Step::default();
        };
        if self
            .announced
            .as_ref()
            .is_some_and(|announced| announced.same_song(&track.0))
            || !enabled
        {
            self.announced = Some(track.0);
            return Step::default();
        }
        self.announce(track, now_us)
    }

    /// Disposed: nothing waits any more.
    pub fn dispose(&mut self) -> Step {
        self.pending = None;
        let cancel_timer = std::mem::replace(&mut self.timer, false);
        Step {
            cancel_timer,
            ..Step::default()
        }
    }
}

/// How a notification reaches the desktop: the XDG portal (works inside the
/// Flatpak sandbox), or a notification daemon on the session bus.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Route {
    Portal,
    Freedesktop,
}

/// How one attempt went.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Outcome {
    Delivered,
    /// Refused or failed: try the next route.
    Refused,
    /// No answer in time: the bus is wedged, so stop and start over next
    /// time on a fresh connection.
    TimedOut,
}

/// The largest cover sent inline to the portal. Covers in Linthra's caches
/// are small already; this is the backstop for an unexpectedly large one.
pub const MAX_IMAGE_BYTES: i64 = 512 * 1024;

/// Which route worked last, the portal's version and the daemon's id for
/// the notification it shows, so each new one replaces the last.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct Delivery {
    transport: Option<Route>,
    portal_version: Option<u32>,
    replaces_id: u32,
}

impl Delivery {
    /// The routes to try, the one that worked last first.
    pub fn routes(&self) -> Vec<Route> {
        match self.transport {
            None | Some(Route::Portal) => vec![Route::Portal, Route::Freedesktop],
            Some(Route::Freedesktop) => vec![Route::Freedesktop, Route::Portal],
        }
    }

    pub fn transport(&self) -> Option<Route> {
        self.transport
    }

    /// The portal's version, if it was read already.
    pub fn portal_version(&self) -> Option<u32> {
        self.portal_version
    }

    /// The version read from the portal: a `u` (or a variant holding one);
    /// anything else, or no answer, reads as no portal and is asked again
    /// next time.
    pub fn read_portal_version(&mut self, version: Option<u32>) -> u32 {
        match version {
            Some(v) => *self.portal_version.insert(v),
            None => 0,
        }
    }

    /// Whether the portal can take a notification at all (version 1), and
    /// an inline icon (version 2).
    pub fn portal_takes(version: u32) -> (bool, bool) {
        (version >= 1, version >= 2)
    }

    /// The id a daemon's `Notify` must replace.
    pub fn replaces_id(&self) -> u32 {
        self.replaces_id
    }

    /// The id a daemon answered with, when it answered with one.
    pub fn notified(&mut self, id: Option<u32>) {
        if let Some(id) = id {
            self.replaces_id = id;
        }
    }

    /// One attempt on `route` went `outcome`. Returns whether to try the
    /// next route; on a timeout the connection is to be dropped.
    pub fn attempted(&mut self, route: Route, outcome: Outcome) -> bool {
        match outcome {
            Outcome::Delivered => {
                self.transport = Some(route);
                false
            }
            Outcome::Refused => true,
            Outcome::TimedOut => {
                self.transport = None;
                false
            }
        }
    }

    /// Every route refused.
    pub fn exhausted(&mut self) {
        self.transport = None;
    }
}

/// The daemon reads the body as markup: escape what it would read as tags.
pub fn escape_body(body: &str) -> String {
    body.replace('&', "&amp;")
        .replace('<', "&lt;")
        .replace('>', "&gt;")
}

/// Whether a cover of `size` bytes is small enough to send inline.
pub fn image_fits(size: i64) -> bool {
    size <= MAX_IMAGE_BYTES
}

#[cfg(test)]
mod tests;
