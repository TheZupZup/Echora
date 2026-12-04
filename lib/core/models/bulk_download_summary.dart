import 'package:flutter/foundation.dart';

import '../../l10n/app_localizations.dart';
import '../repositories/download_repository.dart';

/// The state of one "Download all" batch: an album or a playlist the user
/// deliberately asked to take offline.
///
/// The same type is emitted while the batch runs (with [running] true, as live
/// progress) and once it finishes. [completed] is the honest live signal: how
/// many of the batch's tracks the download repository has finished working
/// through so far. [downloaded] and [failed] are meaningful only on the final
/// summary: they are counted once, at the end, from the repository's own record
/// of what is actually available offline, rather than inferred from the request
/// calls.
///
/// Security note: every field is a plain count, a flag, or the collection name
/// the user just tapped, never a URL, token, or file path, so a summary is safe
/// to show verbatim.
@immutable
class BulkDownloadSummary {
  const BulkDownloadSummary({
    required this.label,
    required this.total,
    this.alreadyOffline = 0,
    this.completed = 0,
    this.offlineNow = 0,
    this.downloaded = 0,
    this.waitingForNetwork = 0,
    this.waitingReason,
    this.failed = 0,
    this.cacheRefused = 0,
    this.evictedExisting = 0,
    this.running = false,
    this.canceled = false,
    this.outOfSpace = false,
  });

  /// What the user asked to download ("Abbey Road"), for the progress line.
  final String label;

  /// Unique tracks in the batch, after duplicates were collapsed.
  final int total;

  /// Tracks that already had an offline copy before the batch started. They are
  /// never re-requested, so asking for the album again neither re-fetches nor
  /// endangers what is already downloaded.
  final int alreadyOffline;

  /// How many of the [requested] tracks the repository has finished with, in any
  /// way. The live "12 of 30" number.
  final int completed;

  /// How many of the batch's tracks have an offline copy when it ends, read
  /// from the repository rather than added up from the requests: a track that
  /// was already offline but got evicted to make room for another is no longer
  /// counted here. Final summary only.
  final int offlineNow;

  /// Tracks this batch newly made available offline. Final summary only.
  final int downloaded;

  /// Tracks the network policy queued rather than downloaded (mobile data not
  /// allowed, or offline). They stay queued for a retry, exactly as a single
  /// queued track does.
  final int waitingForNetwork;

  /// Why the network policy held tracks back, taken from the first request it
  /// queued, so the batch can repeat the same friendly, secret-free explanation
  /// a single queued track gets. Null when nothing was held back.
  final DownloadRequestOutcome? waitingReason;

  /// Tracks that were requested but ended with neither an offline copy nor a
  /// network wait: the partial failures. Each keeps the repository's `failed`
  /// status, so the Downloads screen offers it a retry. Final summary only.
  final int failed;

  /// Downloads that existed before this batch and no longer do: the cache limit
  /// evicted them (least-recently-played and unpinned first) to make room. Never
  /// includes anything the user pinned with "Keep offline". Worth telling the
  /// user about, since they asked for one thing and lost another.
  final int evictedExisting;

  /// Tracks the cache could not fit even after evicting everything safe to
  /// remove, usually because the track is larger than the whole free-able
  /// cache. Counted apart from [failed]: nothing went wrong fetching them,
  /// there is simply no room to keep them. Final summary only.
  final int cacheRefused;

  /// True while the batch is still working through its tracks.
  final bool running;

  /// True when the batch was stopped before it reached the end.
  final bool canceled;

  /// True when the cache limit stopped the batch early: several tracks in a row
  /// would not fit, so the remaining ones were never requested rather than
  /// downloaded and thrown away.
  final bool outOfSpace;

  /// How many tracks the batch actually asks the repository for.
  int get requested => total - alreadyOffline;

  /// Requested tracks the batch produced nothing for because it stopped early:
  /// the ones it never reached, plus (when [outOfSpace]) the one the full cache
  /// refused. Zero for a batch that ran to the end.
  int get notAttempted => requested - completed;

  BulkDownloadSummary copyWith({
    int? alreadyOffline,
    int? completed,
    int? offlineNow,
    int? downloaded,
    int? waitingForNetwork,
    DownloadRequestOutcome? waitingReason,
    int? failed,
    int? cacheRefused,
    int? evictedExisting,
    bool? running,
    bool? canceled,
    bool? outOfSpace,
  }) {
    return BulkDownloadSummary(
      label: label,
      total: total,
      alreadyOffline: alreadyOffline ?? this.alreadyOffline,
      completed: completed ?? this.completed,
      offlineNow: offlineNow ?? this.offlineNow,
      downloaded: downloaded ?? this.downloaded,
      waitingForNetwork: waitingForNetwork ?? this.waitingForNetwork,
      waitingReason: waitingReason ?? this.waitingReason,
      failed: failed ?? this.failed,
      cacheRefused: cacheRefused ?? this.cacheRefused,
      evictedExisting: evictedExisting ?? this.evictedExisting,
      running: running ?? this.running,
      canceled: canceled ?? this.canceled,
      outOfSpace: outOfSpace ?? this.outOfSpace,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BulkDownloadSummary &&
          other.label == label &&
          other.total == total &&
          other.alreadyOffline == alreadyOffline &&
          other.completed == completed &&
          other.offlineNow == offlineNow &&
          other.downloaded == downloaded &&
          other.waitingForNetwork == waitingForNetwork &&
          other.waitingReason == waitingReason &&
          other.failed == failed &&
          other.cacheRefused == cacheRefused &&
          other.evictedExisting == evictedExisting &&
          other.running == running &&
          other.canceled == canceled &&
          other.outOfSpace == outOfSpace);

  @override
  int get hashCode => Object.hash(
        label,
        total,
        alreadyOffline,
        completed,
        offlineNow,
        downloaded,
        waitingForNetwork,
        waitingReason,
        failed,
        cacheRefused,
        evictedExisting,
        running,
        canceled,
        outOfSpace,
      );
}

/// The one friendly, secret-free line that tells the user how a batch ended.
///
/// Lives next to the summary (not in a widget) so the wording is written once,
/// unit-tested without pumping a screen, and identical wherever a batch is
/// reported. It reuses [DownloadRequestOutcomeMessage.blockedMessage] for the
/// network cases, so a queued album explains itself exactly as a queued track
/// does. Like the summary itself it can only ever carry counts and the
/// collection name, never a URL, token, or path.
extension BulkDownloadSummaryMessage on BulkDownloadSummary {
  String completionMessage(AppLocalizations l10n) {
    if (total == 0) return l10n.coreNothingDownload;
    if (requested == 0) {
      return l10n.coreEverySongAvailableOffline(label);
    }
    // Held back before anything downloaded: lead with the reason, which is the
    // only thing the user can act on.
    if (downloaded == 0 && failed == 0 && waitingForNetwork > 0) {
      final String queued =
          l10n.core1SongQueued(label, waitingForNetwork, waitingForNetwork);
      final String advice = _waitingAdvice(l10n);
      return advice.isEmpty ? queued : '$queued $advice';
    }
    if (outOfSpace) {
      return l10n.coreNoSpaceForRest(
        _progressSentence(l10n),
        _evictionNote(l10n),
      );
    }
    if (canceled) {
      return l10n.coreStoppedSummary(
          _progressSentence(l10n), _evictionNote(l10n));
    }
    if (offlineNow == total) {
      final String done = total == 1
          ? l10n.coreAvailableOffline(label)
          : l10n.coreSongsAvailableOffline(total, label);
      return '$done${_evictionNote(l10n)}';
    }
    final StringBuffer buffer = StringBuffer(_progressSentence(l10n));
    if (waitingForNetwork > 0) {
      buffer.write(l10n.core1QueuedLater(waitingForNetwork, waitingForNetwork));
    }
    if (failed > 0) {
      buffer.write(l10n.core1FailedRetryDownloads(failed, failed));
    }
    buffer.write(_cacheRefusedNote(l10n));
    buffer.write(_evictionNote(l10n));
    return buffer.toString();
  }

  String _progressSentence(AppLocalizations l10n) =>
      l10n.coreDownloadedSongs(offlineNow, total, label);

  /// What the user can do about a batch the network policy held back.
  ///
  /// The Wi-Fi case reuses the repository's own wording, which points at the
  /// setting that unblocks it. The offline case says what happens on its own:
  /// the repository asks again for every held download when the connection
  /// comes back, the batch's tracks included.
  String _waitingAdvice(AppLocalizations l10n) {
    switch (waitingReason) {
      case null:
      case DownloadRequestOutcome.started:
        return '';
      case DownloadRequestOutcome.waitingForWifi:
        return DownloadRequestOutcome.waitingForWifi.blockedMessage(l10n) ?? '';
      case DownloadRequestOutcome.waitingForConnection:
        return l10n.coreOfflineStartLater(waitingForNetwork);
    }
  }

  /// Names the tracks that simply would not fit, so "downloaded 9 of 10" does
  /// not read as an unexplained failure.
  String _cacheRefusedNote(AppLocalizations l10n) {
    if (cacheRefused <= 0) return '';
    return l10n.core1TooLargeForCacheLimit(cacheRefused, cacheRefused);
  }

  /// Says so when the cache limit had to evict earlier downloads to fit this
  /// batch, rather than letting the user discover it themselves.
  String _evictionNote(AppLocalizations l10n) {
    if (evictedExisting <= 0) return '';
    return l10n.core1EarlierDownloadRemovedStayUnder(
      evictedExisting,
      evictedExisting,
    );
  }
}
