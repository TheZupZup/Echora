import 'package:flutter/foundation.dart';

import '../../../l10n/app_localizations.dart';
import '../../native/api/audiobookshelf.dart' as rust;
import '../../native/linthra_bridge.dart';
import 'audiobookshelf_api.dart';
import 'audiobookshelf_exception.dart';

export '../../native/api/audiobookshelf.dart' show AbsRead, AbsReply;

/// Reads an Audiobookshelf server's answer in the Rust core
/// (native/linthra_core/src/audiobookshelf/): whatever [what] asks for out
/// of [body], every text field trimmed and a blank one absent. A body that
/// isn't a JSON object is not an Audiobookshelf answer:
/// [AudiobookshelfErrorKind.notAudiobookshelf]. [requestedPage] is the page
/// a listing asked for.
Future<rust.AbsReply> readAudiobookshelfAnswer(
  List<int> body,
  rust.AbsRead what, {
  int requestedPage = 0,
}) async {
  await LinthraBridgeLoader.ensureReady();
  final rust.AbsReply reply = rust.readAudiobookshelf(
    body: body,
    what: what,
    requestedPage: requestedPage,
  );
  if (!reply.isObject) {
    throw AudiobookshelfException.notAudiobookshelf(
        lookupAppLocalizations(PlatformDispatcher.instance.locales.first));
  }
  return reply;
}

/// The server status in a `GET /status` reply, or `null` when nothing in it
/// says this is an Audiobookshelf server.
AudiobookshelfServerStatus? serverStatusOf(rust.AbsReply reply) =>
    reply.isStatus
        ? AudiobookshelfServerStatus(
            serverVersion: reply.serverVersion,
            isInitialized: reply.isInitialized,
          )
        : null;

/// The sign-in in a login or token renewal reply, or `null` without a user
/// id or a token.
AudiobookshelfAuthResult? authResultOf(rust.AbsReply reply) {
  final rust.AbsAuth? a = reply.auth;
  if (a == null) return null;
  return AudiobookshelfAuthResult(
    userId: a.userId,
    accessToken: a.accessToken,
    refreshToken: a.refreshToken,
    userName: a.userName,
    defaultLibraryId: a.defaultLibraryId,
  );
}

List<AudiobookshelfLibraryDto> librariesOf(rust.AbsReply reply) =>
    <AudiobookshelfLibraryDto>[
      for (final rust.AbsLibrary l in reply.libraries)
        AudiobookshelfLibraryDto(
          id: l.id,
          name: l.name,
          mediaType: l.mediaType,
        ),
    ];

/// The page of books in a listing reply.
AudiobookshelfLibraryItemsPage itemsPageOf(rust.AbsReply reply) {
  final rust.AbsItemsPage p = reply.page!;
  return AudiobookshelfLibraryItemsPage(
    items: <AudiobookshelfLibraryItemDto>[
      for (final rust.AbsItem i in p.items)
        AudiobookshelfLibraryItemDto(
          id: i.id,
          title: i.title,
          subtitle: i.subtitle,
          authorName: i.authorName,
          narratorName: i.narratorName,
          seriesName: i.seriesName,
          duration: i.durationMicros == null
              ? null
              : Duration(microseconds: i.durationMicros!),
        ),
    ],
    rawCount: p.rawCount,
    total: p.total,
    page: p.page,
  );
}

/// The friendly error an HTTP status [code] stands for, as the Rust core
/// judges it, or `null` for a 2xx.
AudiobookshelfException? audiobookshelfStatusProblem(int code) =>
    switch (rust.audiobookshelfStatus(code: code)) {
      rust.AbsStatus.ok => null,
      rust.AbsStatus.unauthorized => AudiobookshelfException.unauthorized(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first),
          statusCode: code),
      rust.AbsStatus.serverError => AudiobookshelfException.serverError(
          lookupAppLocalizations(PlatformDispatcher.instance.locales.first),
          code),
      rust.AbsStatus.notAudiobookshelf =>
        AudiobookshelfException.notAudiobookshelf(
            lookupAppLocalizations(PlatformDispatcher.instance.locales.first)),
    };
