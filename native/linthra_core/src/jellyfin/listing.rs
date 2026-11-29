//! Listing a whole kind of item (tracks, albums, artists) page by page, as a
//! state machine: it says which page to ask for next, and is told what came
//! back. Dart makes the requests (`HttpJellyfinClient.fetchItems`), as it did
//! when the listing was written there (test/fixtures/jellyfin_flow_cases.txt).
//!
//! * A page that fails in passing (no connection, a server error, a timeout,
//!   a rate limit) is asked for again, after a backoff that doubles each
//!   time, up to the attempts allowed. Any other failure ends the listing:
//!   the caller keeps the catalog it has rather than commit part of one.
//! * The listing stops on the server's own total, or, without one, on a
//!   short page.
//! * A library that shrank between two pages (a scan on the server removed
//!   items) moved everything after them up, so as many items as were removed
//!   crossed the page boundary unread: the listing steps back over them.
//!   Read again, an item is listed once.
//! * A page that comes back empty, or without a list, while the server's
//!   total says there are more, ends the listing as a failure: returned, the
//!   part read would replace the whole catalog.
//! * A page cap stops a server that ignores paging from looping forever.

use std::collections::HashSet;

use super::verdict::{self, Call, Problem, Refusal};

/// What the listing asks for next.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Step {
    /// The page at `start`, `limit` items. `attempt` counts from 1; on a
    /// retry, wait `wait_ms` first when it is set.
    Fetch {
        start: u64,
        limit: u32,
        attempt: u32,
        wait_ms: Option<u32>,
    },
    /// Read the answer that just came.
    Read,
    /// The listing failed.
    Fail(Refusal),
    /// The listing is over; `capped` when it stopped at the page cap after
    /// `pages` pages.
    Done { capped: bool, pages: u32 },
}

/// A listing in progress.
#[derive(Debug, Clone)]
pub struct Listing {
    page_size: u32,
    max_pages: u32,
    max_attempts: u32,
    backoff_ms: u32,
    start: u64,
    page: u32,
    attempt: u32,
    previous_total: Option<i64>,
    listed: HashSet<String>,
}

impl Listing {
    pub fn new(page_size: u32, max_pages: u32, max_attempts: u32, backoff_ms: u32) -> Self {
        Listing {
            page_size: page_size.max(1),
            max_pages,
            max_attempts: max_attempts.max(1),
            backoff_ms,
            start: 0,
            page: 0,
            attempt: 1,
            previous_total: None,
            listed: HashSet::new(),
        }
    }

    /// The first page.
    pub fn start(&mut self) -> Step {
        self.next_page()
    }

    /// The page's request failed before an answer came.
    pub fn transport_failed(&mut self) -> Step {
        self.retry().unwrap_or(Step::Fail(Refusal {
            problem: Problem::NotReachable,
            status: None,
        }))
    }

    /// An answer came with `status`.
    pub fn answered(&mut self, status: u16) -> Step {
        if verdict::retryable(status) {
            if let Some(step) = self.retry() {
                return step;
            }
        }
        match verdict::status(Call::Plain, status) {
            Ok(_) => Step::Read,
            Err(refusal) => Step::Fail(refusal),
        }
    }

    /// The page read: whether it had a list of items (`listed`), how many
    /// entries it had (`received`, the unusable ones included), the server's
    /// `total` when it gave one, and the usable items' ids. Returns which of
    /// those ids to keep (one already listed isn't kept again), and the next
    /// step.
    pub fn page_read(
        &mut self,
        listed: bool,
        received: u64,
        total: Option<i64>,
        ids: &[String],
    ) -> (Vec<bool>, Step) {
        let short = self.short(total);
        if !listed {
            return (
                vec![false; ids.len()],
                short.unwrap_or_else(|| self.done(false)),
            );
        }
        let keep = ids
            .iter()
            .map(|id| self.listed.insert(id.clone()))
            .collect();
        if received == 0 {
            return (keep, short.unwrap_or_else(|| self.done(false)));
        }
        let page_start = self.start;
        self.start += received;
        if let (Some(previous), Some(now)) = (self.previous_total, total) {
            if now < previous {
                let removed = u64::try_from(previous - now).unwrap_or(u64::MAX);
                self.start = page_start.saturating_sub(removed);
            }
        }
        self.previous_total = total.or(self.previous_total);
        let finished = match total {
            Some(total) => i64::try_from(self.start).map_or(true, |s| s >= total),
            None => received < u64::from(self.page_size),
        };
        let next = if finished {
            self.done(false)
        } else {
            self.next_page()
        };
        (keep, next)
    }

    /// The failure for a listing that stopped short of the server's own
    /// total, after part of it was read.
    fn short(&self, total: Option<i64>) -> Option<Step> {
        let total = total?;
        let started = i64::try_from(self.start).ok()?;
        (self.start > 0 && started < total).then_some(Step::Fail(Refusal {
            problem: Problem::UnsupportedResponse,
            status: None,
        }))
    }

    fn next_page(&mut self) -> Step {
        if self.page >= self.max_pages {
            return self.done(true);
        }
        self.page += 1;
        self.attempt = 1;
        self.fetch(None)
    }

    /// The same page again, if an attempt is left.
    fn retry(&mut self) -> Option<Step> {
        if self.attempt >= self.max_attempts {
            return None;
        }
        self.attempt += 1;
        let wait = (self.backoff_ms > 0).then(|| {
            // 1, 2, 4… times the base, for attempts 2, 3, 4…
            let factor = 1u32.checked_shl(self.attempt - 2).unwrap_or(u32::MAX);
            self.backoff_ms.saturating_mul(factor)
        });
        Some(self.fetch(wait))
    }

    fn fetch(&self, wait_ms: Option<u32>) -> Step {
        Step::Fetch {
            start: self.start,
            limit: self.page_size,
            attempt: self.attempt,
            wait_ms,
        }
    }

    fn done(&self, capped: bool) -> Step {
        Step::Done {
            capped,
            pages: self.page,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn fetch(start: u64, attempt: u32, wait_ms: Option<u32>) -> Step {
        Step::Fetch {
            start,
            limit: 2,
            attempt,
            wait_ms,
        }
    }

    fn ids(names: &[&str]) -> Vec<String> {
        names.iter().map(|s| s.to_string()).collect()
    }

    #[test]
    fn pages_until_the_total_and_steps_back_when_the_library_shrinks() {
        let mut l = Listing::new(2, 10, 1, 0);
        assert_eq!(l.start(), fetch(0, 1, None));
        assert_eq!(l.answered(200), Step::Read);
        let (keep, next) = l.page_read(true, 2, Some(5), &ids(&["a", "b"]));
        assert_eq!((keep, next), (vec![true, true], fetch(2, 1, None)));
        // One item removed before this page: step back over it.
        l.answered(200);
        let (keep, next) = l.page_read(true, 2, Some(4), &ids(&["d", "e"]));
        assert_eq!((keep, next), (vec![true, true], fetch(1, 1, None)));
        l.answered(200);
        let (keep, next) = l.page_read(true, 2, Some(4), &ids(&["b", "d"]));
        assert_eq!(keep, vec![false, false]);
        assert_eq!(next, fetch(3, 1, None));
    }

    #[test]
    fn a_failure_in_passing_is_retried_with_a_doubling_backoff() {
        let mut l = Listing::new(2, 10, 4, 400);
        l.start();
        assert_eq!(l.transport_failed(), fetch(0, 2, Some(400)));
        assert_eq!(l.answered(503), fetch(0, 3, Some(800)));
        assert_eq!(l.answered(429), fetch(0, 4, Some(1600)));
        assert_eq!(
            l.answered(503),
            Step::Fail(Refusal {
                problem: Problem::ServerError,
                status: Some(503)
            })
        );
        let mut l = Listing::new(2, 10, 1, 400);
        l.start();
        assert!(
            matches!(l.transport_failed(), Step::Fail(r) if r.problem == Problem::NotReachable)
        );
    }

    #[test]
    fn a_request_timeout_is_retried_like_a_server_error() {
        let mut l = Listing::new(2, 10, 2, 0);
        l.start();
        assert_eq!(l.answered(408), fetch(0, 2, None));
        assert_eq!(
            l.answered(404).clone(),
            Step::Fail(Refusal {
                problem: Problem::NotJellyfin,
                status: None
            })
        );
    }

    #[test]
    fn a_page_without_a_total_keeps_the_last_one_for_the_step_back() {
        let mut l = Listing::new(2, 10, 1, 0);
        l.start();
        l.answered(200);
        l.page_read(true, 2, Some(9), &ids(&["a", "b"]));
        l.answered(200);
        // No total on this page: the 9 still stands…
        let (_, next) = l.page_read(true, 2, None, &ids(&["c", "d"]));
        assert_eq!(next, fetch(4, 1, None));
        l.answered(200);
        // …so a total of 8 now is one item removed: step back over it.
        let (_, next) = l.page_read(true, 2, Some(8), &ids(&["e", "f"]));
        assert_eq!(next, fetch(3, 1, None));
    }

    #[test]
    fn a_listing_that_stops_short_of_its_total_fails() {
        let mut l = Listing::new(2, 10, 1, 0);
        l.start();
        l.answered(200);
        l.page_read(true, 2, Some(6), &ids(&["a", "b"]));
        l.answered(200);
        let (_, next) = l.page_read(true, 0, Some(6), &[]);
        assert!(matches!(next, Step::Fail(r) if r.problem == Problem::UnsupportedResponse));
    }

    #[test]
    fn the_page_cap_stops_a_server_that_ignores_paging() {
        let mut l = Listing::new(2, 1, 1, 0);
        l.start();
        l.answered(200);
        let (_, next) = l.page_read(true, 2, None, &ids(&["a", "b"]));
        assert_eq!(
            next,
            Step::Done {
                capped: true,
                pages: 1
            }
        );
    }
}
