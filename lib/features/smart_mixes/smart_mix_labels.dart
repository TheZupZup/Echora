import '../../core/models/smart_playlist.dart';
import '../../l10n/app_localizations.dart';

/// The name a smart mix is shown under, in the app's language.
///
/// The model keeps its English copy for places with no localizations (the
/// Android Auto browse tree); every screen asks here instead.
String smartMixTitle(AppLocalizations l10n, SmartPlaylistKind kind) =>
    switch (kind) {
      SmartPlaylistKind.recentlyAdded => l10n.mixRecentlyAddedTitle,
      SmartPlaylistKind.recentlyPlayed => l10n.mixRecentlyPlayedTitle,
      SmartPlaylistKind.mostPlayed => l10n.mixMostPlayedTitle,
      SmartPlaylistKind.favorites => l10n.mixFavoritesTitle,
      SmartPlaylistKind.downloaded => l10n.mixDownloadedTitle,
      SmartPlaylistKind.random => l10n.mixRandomTitle,
      SmartPlaylistKind.neverPlayed => l10n.mixNeverPlayedTitle,
    };

/// The one-line description under a smart mix's name.
String smartMixDescription(AppLocalizations l10n, SmartPlaylistKind kind) =>
    switch (kind) {
      SmartPlaylistKind.recentlyAdded => l10n.mixRecentlyAddedDescription,
      SmartPlaylistKind.recentlyPlayed => l10n.mixRecentlyPlayedDescription,
      SmartPlaylistKind.mostPlayed => l10n.mixMostPlayedDescription,
      SmartPlaylistKind.favorites => l10n.mixFavoritesDescription,
      SmartPlaylistKind.downloaded => l10n.mixDownloadedDescription,
      SmartPlaylistKind.random => l10n.mixRandomDescription,
      SmartPlaylistKind.neverPlayed => l10n.mixNeverPlayedDescription,
    };

/// Why a mix is empty, so the screen explains itself instead of looking broken.
String smartMixEmptyHint(AppLocalizations l10n, SmartPlaylistKind kind) =>
    switch (kind) {
      SmartPlaylistKind.recentlyAdded => l10n.mixRecentlyAddedEmptyHint,
      SmartPlaylistKind.recentlyPlayed => l10n.mixRecentlyPlayedEmptyHint,
      SmartPlaylistKind.mostPlayed => l10n.mixMostPlayedEmptyHint,
      SmartPlaylistKind.favorites => l10n.mixFavoritesEmptyHint,
      SmartPlaylistKind.downloaded => l10n.mixDownloadedEmptyHint,
      SmartPlaylistKind.random => l10n.mixRandomEmptyHint,
      SmartPlaylistKind.neverPlayed => l10n.mixNeverPlayedEmptyHint,
    };
