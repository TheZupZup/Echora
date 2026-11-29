//! Paging through a server's listing, the rule Jellyfin's and Plex's share:
//! after each page, where the next one starts, or that the listing is over.
//!
//! * The listing stops on the server's own total, or, without one, on a
//!   short page.
//! * A library that shrank between two pages (a scan on the server removed
//!   items) moved everything after them up, so as many items as were removed
//!   crossed the page boundary unread: the next page steps back over them.
//!   Read again, an item is kept once.
//! * A page with nothing in it while the server's total says there are more
//!   is a listing cut short: returned, the part read would replace the whole
//!   catalog.

use std::collections::HashSet;

/// What follows a page.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Next {
    /// The page starting here.
    Fetch(u64),
    Done,
    /// Cut short of the server's own total.
    Short,
}

/// Where a listing is.
#[derive(Debug, Clone)]
pub struct Pager {
    page_size: u32,
    start: u64,
    previous_total: Option<i64>,
    listed: HashSet<String>,
}

impl Pager {
    pub fn new(page_size: u32) -> Self {
        Pager {
            page_size: page_size.max(1),
            start: 0,
            previous_total: None,
            listed: HashSet::new(),
        }
    }

    /// Where the next page starts.
    pub fn start(&self) -> u64 {
        self.start
    }

    pub fn page_size(&self) -> u32 {
        self.page_size
    }

    /// A page read: how many entries it had (`received`, the unusable ones
    /// included; none or less means an empty page), the server's `total`
    /// when it gave one, and the usable items' ids. Which of those to keep
    /// (one already listed isn't kept again), and what follows.
    pub fn page(&mut self, received: i64, total: Option<i64>, ids: &[String]) -> (Vec<bool>, Next) {
        let keep = ids
            .iter()
            .map(|id| self.listed.insert(id.clone()))
            .collect();
        let Ok(received) = u64::try_from(received) else {
            return (keep, self.empty(total));
        };
        if received == 0 {
            return (keep, self.empty(total));
        }
        let page_start = self.start;
        self.start = self.start.saturating_add(received);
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
        (
            keep,
            if finished {
                Next::Done
            } else {
                Next::Fetch(self.start)
            },
        )
    }

    /// An empty page: the end, unless it came after part of a listing the
    /// server's total says is longer.
    fn empty(&self, total: Option<i64>) -> Next {
        let short = total.is_some_and(|total| {
            self.start > 0 && i64::try_from(self.start).is_ok_and(|s| s < total)
        });
        if short {
            Next::Short
        } else {
            Next::Done
        }
    }
}
