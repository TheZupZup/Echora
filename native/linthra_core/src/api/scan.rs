//! The local scan, for Dart: `NativeAudioFileScanner`
//! (lib/core/sources/local/native_audio_file_scanner.dart),
//! `NativeLocalFileStatReader` (lib/core/sources/local/native_file_reads.dart)
//! and `LocalMusicSource` (lib/core/sources/local/local_music_source.dart)
//! call these.

use std::sync::Arc;
use std::time::Duration;

use crate::scan::files::{self, Files, SystemFiles};
use crate::scan::listing;
use crate::scan::walk::{walk, Fault, Lister, SystemLister, Walk, WalkFailure};

/// What walking a folder found, or why it couldn't.
pub struct FolderWalk {
    /// Every file found, in walk order (`listFiles`' answer).
    pub paths: Vec<String>,
    /// Subfolders that couldn't be listed and were skipped.
    pub unreadable: Vec<String>,
    /// Entries whose name isn't UTF-8 and names nothing as text.
    pub unopenable: Vec<String>,
    /// Set when the walk failed; then the lists above mean nothing.
    pub failure: Option<WalkFault>,
}

/// Why a walk failed, for Dart to classify into a `LocalRootFault`.
pub struct WalkFault {
    /// The folder went away (or stopped answering) during the walk, rather
    /// than failing to open at all.
    pub interrupted: bool,
    /// It stopped answering for the whole stall limit.
    pub stalled: bool,
    /// The errno, when the system gave one.
    pub errno: Option<i32>,
}

/// Walks `folder` for `NativeAudioFileScanner.listFiles` (see
/// `scan::walk`), waiting at most `stall_limit_ms` for each next entry.
///
/// A panic in the walk reads as a folder that stopped answering: Dart then
/// reports it unavailable and keeps every track it already has, as for a NAS
/// that dropped, rather than taking an empty or partial list for the truth.
pub async fn walk_folder(folder: String, stall_limit_ms: u32) -> FolderWalk {
    let limit = Duration::from_millis(stall_limit_ms as u64);
    walk_folder_with(&folder, limit, Arc::new(SystemLister))
}

fn walk_folder_with(folder: &str, limit: Duration, lister: Arc<dyn Lister>) -> FolderWalk {
    crate::ffi::fail_safe(
        || folder_walk(walk(folder, limit, lister)),
        || failed_walk(false, Fault::Stalled),
    )
}

fn folder_walk(walked: Result<Walk, WalkFailure>) -> FolderWalk {
    match walked {
        Ok(found) => FolderWalk {
            paths: found.paths,
            unreadable: found.unreadable,
            unopenable: found.unopenable,
            failure: None,
        },
        Err(WalkFailure::Root(fault)) => failed_walk(false, fault),
        Err(WalkFailure::Interrupted(fault)) => failed_walk(true, fault),
    }
}

fn failed_walk(interrupted: bool, fault: Fault) -> FolderWalk {
    let (stalled, errno) = match fault {
        Fault::Stalled => (true, None),
        Fault::Io(errno) => (false, errno),
    };
    FolderWalk {
        paths: Vec::new(),
        unreadable: Vec::new(),
        unopenable: Vec::new(),
        failure: Some(WalkFault {
            interrupted,
            stalled,
            errno,
        }),
    }
}

/// A file's size and last-modified time (`LocalFileStamp`).
pub struct FileStamp {
    pub size_bytes: i64,
    pub modified_at_ms: i64,
}

/// The stamp of the file at `path`, or `None` when it isn't a file, can't be
/// stat'ed, or the `stat` takes longer than `stall_limit_ms`. A panic reads
/// as a `stat` that failed: the scan then asks [`is_file_gone`] before it
/// drops anything.
pub async fn stamp_file(path: String, stall_limit_ms: u32) -> Option<FileStamp> {
    let limit = Duration::from_millis(stall_limit_ms as u64);
    stamp_file_with(Arc::new(SystemFiles), &path, limit)
}

fn stamp_file_with(files: Arc<dyn Files>, path: &str, limit: Duration) -> Option<FileStamp> {
    crate::ffi::fail_safe(|| files::stamp(files, path, limit).map(file_stamp), || None)
}

/// [`stamp_file`] for each of `paths`, in order, in one call. A `stat` that
/// takes longer than `stall_limit_ms` ends the list, with `None` for its
/// path; the caller asks for the rest one by one. A panic answers an empty
/// list, so the caller asks for every path one by one.
pub async fn stamp_files(paths: Vec<String>, stall_limit_ms: u32) -> Vec<Option<FileStamp>> {
    let limit = Duration::from_millis(stall_limit_ms as u64);
    stamp_files_with(Arc::new(SystemFiles), paths, limit)
}

fn stamp_files_with(
    files: Arc<dyn Files>,
    paths: Vec<String>,
    limit: Duration,
) -> Vec<Option<FileStamp>> {
    crate::ffi::fail_safe(
        || {
            files::stamps(files, paths, limit)
                .into_iter()
                .map(|stamp| stamp.map(file_stamp))
                .collect()
        },
        Vec::new,
    )
}

fn file_stamp(stamp: files::Stamp) -> FileStamp {
    FileStamp {
        size_bytes: stamp.size,
        modified_at_ms: stamp.modified_ms,
    }
}

/// Whether `path`, inside the selected folder `root`, is gone: the nearest
/// folder on the way up to `root` that can be listed answers without it.
/// A panic answers not gone: a track is never dropped on a guess.
pub async fn is_file_gone(path: String, root: String, stall_limit_ms: u32) -> bool {
    let limit = Duration::from_millis(stall_limit_ms as u64);
    is_file_gone_with(Arc::new(SystemFiles), &path, &root, limit)
}

fn is_file_gone_with(files: Arc<dyn Files>, path: &str, root: &str, limit: Duration) -> bool {
    crate::ffi::fail_safe(|| files::is_gone(files, path, root, limit), || false)
}

/// One track a CUE sheet cuts from a listed audio file.
pub struct SheetCut {
    /// The audio file, as an index into the audio paths given.
    pub audio: u32,
    /// The sheet, as an index into the sheet paths given.
    pub sheet: u32,
    /// The key the catalog may already hold the track under
    /// (`CueTrackUri.forTrack` of the audio path as listed).
    pub uri: String,
    pub number: i64,
    /// The sheet's FILE, joined to its folder and normalized.
    pub file: String,
    pub start_ms: i64,
    pub end_ms: Option<i64>,
    pub title: Option<String>,
    pub performer: Option<String>,
    pub album: Option<String>,
    pub album_performer: Option<String>,
}

/// Reads each of `sheets` (waiting at most `stall_limit_ms` for each) and
/// gives the tracks they cut from `audio`, for `LocalMusicSource._scanFiles`
/// (see `scan::listing::cuts`). A sheet that can't be read cuts nothing, and
/// so does every sheet if the rule panics: the audio then stays listed on
/// its own, never dropped.
pub async fn cut_by_sheets(
    audio: Vec<String>,
    sheets: Vec<String>,
    stall_limit_ms: u32,
) -> Vec<SheetCut> {
    let limit = Duration::from_millis(stall_limit_ms as u64);
    let audio: Vec<&str> = audio.iter().map(String::as_str).collect();
    let sheets: Vec<&str> = sheets.iter().map(String::as_str).collect();
    crate::ffi::fail_safe(
        || listing::read_and_cut(Arc::new(SystemFiles), &audio, &sheets, limit),
        Vec::new,
    )
    .into_iter()
    .map(|cut| SheetCut {
        audio: cut.audio as u32,
        sheet: cut.sheet as u32,
        uri: cut.uri,
        number: cut.track.track.number,
        file: cut.track.track.file,
        start_ms: cut.track.track.start_ms,
        end_ms: cut.track.end_ms,
        title: cut.track.track.title,
        performer: cut.track.track.performer,
        album: cut.track.track.album,
        album_performer: cut.track.track.album_performer,
    })
    .collect()
}

#[cfg(test)]
mod tests {
    //! Fault injection: storage whose every call panics, standing in for a
    //! bounds check a parser missed. The scan must get an answer that loses
    //! nothing, never an unwound panic.

    use std::io;

    use super::*;
    use crate::scan::files::Meta;
    use crate::scan::walk::RawEntry;

    const LIMIT: Duration = Duration::from_secs(5);

    struct Broken;

    impl Lister for Broken {
        fn list(&self, _: &str, _: &mut dyn FnMut(io::Result<RawEntry>) -> bool) -> io::Result<()> {
            panic!("injected: list");
        }
        fn exists(&self, _: &str) -> io::Result<bool> {
            panic!("injected: exists");
        }
    }

    impl Files for Broken {
        fn stat(&self, _: &str) -> io::Result<Meta> {
            panic!("injected: stat");
        }
        fn names(&self, _: &str, _: &mut dyn FnMut(io::Result<Vec<u8>>) -> bool) -> io::Result<()> {
            panic!("injected: names");
        }
        fn read(&self, _: &str) -> io::Result<Vec<u8>> {
            panic!("injected: read");
        }
    }

    #[test]
    fn a_walk_that_panics_reads_as_a_folder_that_stopped_answering() {
        let walked = walk_folder_with("/music", LIMIT, Arc::new(Broken));
        assert!(walked.paths.is_empty());
        let failure = walked.failure.expect("a failure, not an empty folder");
        assert!(failure.stalled);
        assert!(!failure.interrupted);
        assert_eq!(failure.errno, None);
    }

    #[test]
    fn a_stamp_that_panics_reads_as_a_failed_stat() {
        assert!(stamp_file_with(Arc::new(Broken), "/music/a.flac", LIMIT).is_none());
    }

    #[test]
    fn stamps_that_panic_end_the_batch_and_claim_nothing() {
        // The batch ends early, so the caller asks for the rest one by one.
        let paths = vec!["/music/a.flac".to_owned(), "/music/b.flac".to_owned()];
        let stamped = stamp_files_with(Arc::new(Broken), paths, LIMIT);
        assert!(stamped.len() < 2);
        assert!(stamped.iter().all(Option::is_none));
    }

    #[test]
    fn a_gone_check_that_panics_never_drops_the_track() {
        assert!(!is_file_gone_with(
            Arc::new(Broken),
            "/music/a.flac",
            "/music",
            LIMIT
        ));
    }

    #[test]
    fn the_scan_keeps_working_after_a_panic() {
        // The workers a panic took down must not wedge the next call.
        let _ = walk_folder_with("/music", LIMIT, Arc::new(Broken));
        let dir = std::env::temp_dir().join(format!("linthra-rail-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        std::fs::write(dir.join("a.flac"), b"x").unwrap();
        let walked = walk_folder_with(dir.to_str().unwrap(), LIMIT, Arc::new(SystemLister));
        std::fs::remove_dir_all(&dir).unwrap();
        assert!(walked.failure.is_none());
        assert_eq!(walked.paths.len(), 1);
        let stamped = stamp_files_with(Arc::new(SystemFiles), vec!["/nonexistent".into()], LIMIT);
        assert_eq!(stamped.len(), 1);
    }
}
