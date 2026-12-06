import 'package:flutter/material.dart';

import '../../core/repositories/local_store_write_exception.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_context.dart';

/// Runs [change], something the listener just did to their favourites or
/// playlists, and says so through [messenger] when the device refused to save
/// it. Returns what [change] returned, or null when it was refused.
///
/// A refused change is left undone by the repository, so without this
/// the tap would look like it did nothing. [failureMessage] replaces the
/// generic message when part of the action already was saved (a playlist
/// created, then its songs refused). Any other error is not this one's to
/// explain and is rethrown.
Future<T?> saveOrReport<T>(
  ScaffoldMessengerState? messenger,
  Future<T> Function() change, {
  String? failureMessage,
}) async {
  try {
    return await change();
  } on LocalStoreWriteException catch (error) {
    if (messenger != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            failureMessage ??
                unsavedChangeMessage(messenger.context.l10n, error.area),
          ),
        ),
      );
    }
    return null;
  }
}

/// What the listener is told when a change to [area] could not be saved.
String unsavedChangeMessage(AppLocalizations l10n, LocalStoreArea area) =>
    switch (area) {
      LocalStoreArea.favorites => l10n.unsavedFavorite,
      LocalStoreArea.playlists => l10n.unsavedPlaylistChange,
      LocalStoreArea.playHistory => l10n.unsavedPlayHistory,
      LocalStoreArea.libraryAdded => l10n.unsavedLibraryAdded,
      LocalStoreArea.trackMoves => l10n.unsavedTrackMoves,
    };
