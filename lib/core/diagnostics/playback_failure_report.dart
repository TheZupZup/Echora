import 'package:flutter/foundation.dart';

import '../../../l10n/app_localizations.dart';
import '../models/playback_failure.dart';
import '../services/playback_source_label.dart';
import '../sources/source_availability.dart';
import 'linux_playback_diagnostics.dart';

/// What the details of a playback failure say, in fixed wording picked from
/// what the controller classified: the kind, the cause when known, the source
/// the track belongs to and what the last check of that source found.
///
/// Nothing here quotes an error. Every sentence is a constant chosen by a
/// switch, with at most a source's safe display name put in, so the details
/// can't carry a URL, a token, a path or a raw exception even if the failure's
/// cause came from one. And nothing here guesses: a cause Linthra doesn't know
/// gives the general wording for the kind, never a likelier-sounding one, and
/// audio that wouldn't decode is never called a damaged file.
@immutable
class PlaybackFailureDetails {
  const PlaybackFailureDetails({
    required this.failure,
    this.sourceId,
    this.availability,
    this.runtimeProblem,
  });

  final PlaybackFailure failure;

  /// The provider the failed track belongs to (`MusicProvider.sourceId`),
  /// when known.
  final String? sourceId;

  /// What the last check of that source found, for the sources Linthra checks
  /// (Jellyfin today). Null when there is no such answer.
  final SourceAvailability? availability;

  /// What stopped the Linux audio runtime, when that is what failed and
  /// Linthra knows which part.
  final LinuxPlaybackRuntimeProblem? runtimeProblem;

  /// The source's display name ("Jellyfin", "Local music"), or null when the
  /// track's source isn't known.
  String? get sourceName {
    final String? id = sourceId;
    if (id == null) return null;
    final String name = PlaybackSourceLabel.forSourceId(id);
    return name == PlaybackSourceLabel.unknown ? null : name;
  }

  /// "your Jellyfin server", or "the server" when the source isn't known.
  String _server(AppLocalizations l10n) {
    final String? name = sourceName;
    return name == null || sourceId == 'local'
        ? l10n.diagnosticsServer
        : l10n.diagnosticsServer2(name);
  }

  /// A short name for the problem.
  String title(AppLocalizations l10n) => switch (failure.kind) {
        PlaybackFailureKind.temporarySource => switch (failure.cause) {
            PlaybackFailureCause.serverUnreachable =>
              l10n.diagnosticsServerUnreachable,
            PlaybackFailureCause.connectionDropped =>
              l10n.diagnosticsConnectionDropped,
            PlaybackFailureCause.serverReturnedWebPage =>
              l10n.diagnosticsServerSentWebPage,
            PlaybackFailureCause.invalidStream ||
            PlaybackFailureCause.streamUnavailable =>
              l10n.diagnosticsStreamAvailable,
            _ => l10n.diagnosticsServerConnectionProblem,
          },
        PlaybackFailureKind.localFileUnavailable =>
          l10n.diagnosticsLocalFileUnavailable,
        PlaybackFailureKind.sourceSignInRequired =>
          l10n.diagnosticsSignRequired,
        PlaybackFailureKind.unplayableMedia =>
          failure.cause == PlaybackFailureCause.audioNotDecoded
              ? l10n.diagnosticsAudioCouldnDecoded
              : l10n.diagnosticsTrackPlayed,
        PlaybackFailureKind.playbackEngineUnavailable =>
          l10n.diagnosticsAudioEngineUnavailable,
      };

  /// What Linthra knows about what happened, beyond the panel's own message.
  String explanation(AppLocalizations l10n) => switch (failure.kind) {
        PlaybackFailureKind.temporarySource => switch (failure.cause) {
            PlaybackFailureCause.serverUnreachable =>
              l10n.diagnosticsLinthraCouldnReach(_server(l10n)),
            PlaybackFailureCause.connectionDropped =>
              l10n.diagnosticsConnectionDroppedTrackPlaying(_server(l10n)),
            PlaybackFailureCause.serverReturnedWebPage =>
              l10n.diagnosticsServerAnsweredWebPageInsteadOfAudio(
                _capitalized(_server(l10n)),
              ),
            PlaybackFailureCause.invalidStream =>
              l10n.diagnosticsServerAnsweredNotAudioCouldPlay(
                _capitalized(_server(l10n)),
              ),
            PlaybackFailureCause.streamUnavailable =>
              l10n.diagnosticsServerNoStreamForTrack(
                _capitalized(_server(l10n)),
              ),
            PlaybackFailureCause.unrecognized =>
              l10n.diagnosticsPlaybackStoppedLinthraCouldnTellWhy,
            _ => l10n.diagnosticsLinthraCouldnGetTrack(_server(l10n)),
          },
        PlaybackFailureKind.localFileUnavailable =>
          l10n.diagnosticsFileIsnWhereLibraryReadMay,
        PlaybackFailureKind.sourceSignInRequired => switch (failure.cause) {
            PlaybackFailureCause.notSignedIn =>
              l10n.diagnosticsAccountSigned(_server(l10n)),
            _ => l10n.diagnosticsServerTurnedSignInDown(
                _capitalized(_server(l10n)),
              ),
          },
        PlaybackFailureKind.unplayableMedia =>
          l10n.diagnosticsAudioEngineCouldnPlayTrackAudio,
        PlaybackFailureKind.playbackEngineUnavailable =>
          l10n.diagnosticsAudioEngineMachineIsnWorkingTrack,
      };

  /// What the last check of the track's source found, when Linthra has one.
  /// Null when there's nothing known to say.
  String? sourceState(AppLocalizations l10n) {
    final String? name = sourceName;
    final SourceAvailability? state = availability;
    if (name == null || state == null) return null;
    return switch (state) {
      SourceAvailability.available =>
        l10n.diagnosticsAccountSetServerAnsweredLastCheck(name),
      SourceAvailability.unreachable =>
        l10n.diagnosticsAccountStillSetLastCheckCouldn(name),
      SourceAvailability.authenticationError =>
        l10n.diagnosticsAccountStillSetServerTurnedSign(name),
      SourceAvailability.notConfigured => l10n.diagnosticsAccountSet(name),
      SourceAvailability.checking => null,
    };
  }

  /// What Linthra already did about it, when that shows in the failure.
  /// Null when there's nothing to say.
  String? attempted(AppLocalizations l10n) {
    final PlaybackFailureKind kind = failure.kind;
    if (!kind.isWorthRetrying || kind.isEngineFailure || failure.canRetry) {
      return null;
    }
    return l10n.diagnosticsLinthraTriedTrackManyTimesRetry;
  }

  /// What the listener can do next.
  String nextStep(AppLocalizations l10n) => switch (failure.kind) {
        PlaybackFailureKind.temporarySource => switch (failure.cause) {
            PlaybackFailureCause.serverReturnedWebPage =>
              l10n.diagnosticsSignPageProxyFrontServerAnswers,
            PlaybackFailureCause.invalidStream ||
            PlaybackFailureCause.streamUnavailable =>
              l10n.diagnosticsTryMomentPlayAnotherCopySong,
            _ => l10n.diagnosticsCheckDeviceConnectionServerTry,
          },
        PlaybackFailureKind.localFileUnavailable =>
          l10n.diagnosticsReconnectDrivePutFileBack,
        PlaybackFailureKind.sourceSignInRequired => switch (failure.cause) {
            PlaybackFailureCause.notSignedIn => l10n
                .diagnosticsSignSettings(sourceName ?? l10n.diagnosticsServer),
            _ => l10n.diagnosticsSignSettingsContinue(
                sourceName ?? l10n.diagnosticsServer,
              ),
          },
        PlaybackFailureKind.unplayableMedia =>
          l10n.diagnosticsPlayAnotherCopySongOfferedSkip,
        PlaybackFailureKind.playbackEngineUnavailable => switch (
              runtimeProblem) {
            LinuxPlaybackRuntimeProblem.libraryMissing =>
              l10n.diagnosticsInstallLibmpvDistributionTry,
            LinuxPlaybackRuntimeProblem.libraryUnloadable =>
              l10n.diagnosticsLibmpvCouldnLoadedReinstallDistributionTry,
            LinuxPlaybackRuntimeProblem.libraryIncompatible =>
              l10n.diagnosticsLibmpvMachineDoesnMatchBuildLinthra,
            LinuxPlaybackRuntimeProblem.backendInitializationFailed =>
              l10n.diagnosticsLibmpvLoadedAudioBackendDidnStart,
            null => l10n.diagnosticsAudioRuntimeMachineLibmpvNeedsAttention,
          },
      };

  static String _capitalized(String text) =>
      text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

/// Everything the copyable report of a playback failure is rendered from.
///
/// Display-safe by construction, like `AppDiagnosticsData`: enums, flags,
/// counts, fixed labels and a hashed track id. There is no field for the
/// failure's message, the track's title or uri, a server address, a path, or
/// anything quoted from an error.
@immutable
class PlaybackFailureReportData {
  const PlaybackFailureReportData({
    required this.details,
    required this.appVersion,
    this.platform,
    this.androidVersion,
    this.androidSdkInt,
    this.sourceStatus,
    this.playbackStatus,
    this.trackIdHash,
    this.platformAudioFormats,
    this.flacDecoding,
  });

  final PlaybackFailureDetails details;
  final String appVersion;

  /// The host platform's name (`linux`, `android`).
  final String? platform;

  final String? androidVersion;
  final int? androidSdkInt;

  /// The settings' own status line for the track's source, as the app
  /// diagnostics render it (`configured (server unreachable)`, `selected`).
  final String? sourceStatus;

  /// The playback status's enum name.
  final String? playbackStatus;

  /// `PlaybackDiagnostics.redactId` of the failed track's id.
  final String? trackIdHash;

  /// The formats the platform decodes, when known (Android).
  final List<String>? platformAudioFormats;

  /// Which FLAC decoders the device has, when known (Android).
  final String? flacDecoding;
}

/// The compact block "Copy diagnostics" puts on the clipboard, for pasting
/// into an issue.
abstract final class PlaybackFailureReport {
  static String render(AppLocalizations l10n, PlaybackFailureReportData data) {
    final PlaybackFailure failure = data.details.failure;
    final List<String> offered = <String>[
      for (final PlaybackRecoveryAction action in failure.actions)
        switch (action) {
          PlaybackRecoveryAction.retry => 'retry',
          PlaybackRecoveryAction.tryAnotherSource => 'another source',
          PlaybackRecoveryAction.skip => 'skip',
        },
    ];
    final String? source = data.details.sourceName;
    final LinuxPlaybackRuntimeProblem? runtime = data.details.runtimeProblem;
    return <String>[
      l10n.diagnosticsLinthraPlaybackFailure,
      l10n.jellyfinAppVersion(data.appVersion),
      if (_has(data.platform)) l10n.diagnosticsPlatform(data.platform!),
      if (_has(data.androidVersion))
        l10n.diagnosticsAndroidVersion(data.androidVersion!),
      if (data.androidSdkInt != null)
        l10n.diagnosticsAndroidSdk(data.androidSdkInt!),
      l10n.diagnosticsFailureKind(failure.kind.name),
      l10n.diagnosticsCause(failure.cause?.name ?? l10n.coreUnknown),
      if (source != null) l10n.playerSource(source),
      if (source != null && _has(data.sourceStatus))
        l10n.diagnosticsStatus(source, data.sourceStatus!),
      if (data.details.availability != null)
        l10n.diagnosticsLastSourceCheck(data.details.availability!.name),
      if (_has(data.playbackStatus))
        l10n.diagnosticsPlaybackState(data.playbackStatus!),
      if (_has(data.trackIdHash)) l10n.diagnosticsTrackHash(data.trackIdHash!),
      l10n.diagnosticsOffered(
        offered.isEmpty ? l10n.coreNothing : offered.join(', '),
      ),
      if (runtime != null) l10n.diagnosticsLinuxAudioRuntime(runtime.label),
      if (data.platformAudioFormats != null)
        l10n.diagnosticsPlatformAudioDecodersDataPlatformaudioformatsIsempty(
          data.platformAudioFormats!.isEmpty
              ? l10n.coreNone
              : data.platformAudioFormats!.join(', '),
        ),
      if (_has(data.flacDecoding))
        l10n.diagnosticsFlacDecoding(data.flacDecoding!),
    ].join('\n');
  }

  static bool _has(String? value) => value != null && value.isNotEmpty;
}
