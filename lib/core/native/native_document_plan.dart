import 'dart:convert';
import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'linthra_core_ffi.dart';

/// One document of an Android listing, as the plan reads it.
typedef NativeListedDocument = ({
  String uri,
  String name,
  String? relativePath,
  String? mimeType,
});

/// One CUE sheet the SAF walk decoded, as the plan reads it.
typedef NativeListedSheet = ({String relativePath, String contents});

/// One track of the listing: [document] on its own when [cue] is null,
/// otherwise the track [cue] describes, cut from [document] by sheet
/// [sheet].
typedef NativeDocumentEntry = ({
  int document,
  int? sheet,
  NativeDocumentCue? cue,
});

/// A CUE track as the sheet holds it, times in milliseconds.
typedef NativeDocumentCue = ({
  int number,
  int startMs,
  int? endMs,
  String? title,
  String? performer,
  String? album,
  String? albumPerformer,
});

/// Which tracks an Android listing gives, in the Rust core
/// (native/linthra_core/src/scan/documents.rs), for
/// `LocalMusicSource._scanDocuments`.
///
/// A rule that panics gets Rust's safe answer (every audio document on its
/// own, no sheet splitting anything), so this throws only when that panicked
/// too.
abstract final class NativeDocumentPlan {
  /// The tracks of [documents] and [sheets], in scan order. With
  /// [splitBySheets] (a SAF tree) a sheet cuts the audio it names into
  /// tracks; without it (MediaStore) audio documents are only filtered.
  ///
  /// Text with an unpaired surrogate (which UTF-8 cannot carry) is read as
  /// if it held U+FFFD there.
  static List<NativeDocumentEntry> plan({
    required List<NativeListedDocument> documents,
    required List<NativeListedSheet> sheets,
    required bool splitBySheets,
  }) {
    final List<String?> texts = <String?>[
      for (final NativeListedDocument d in documents) ...<String?>[
        d.uri,
        d.name,
        d.relativePath,
        d.mimeType,
      ],
      for (final NativeListedSheet s in sheets) ...<String?>[
        s.relativePath,
        s.contents,
      ],
    ];
    final BytesBuilder buffer = BytesBuilder(copy: false);
    return using((Arena arena) {
      final Pointer<Int64> bounds = arena<Int64>(2 * texts.length + 1);
      for (int i = 0; i < texts.length; i++) {
        final String? text = texts[i];
        bounds[2 * i] = buffer.length;
        if (text == null) {
          bounds[2 * i + 1] = -1;
          continue;
        }
        final Uint8List bytes = utf8.encode(text);
        bounds[2 * i + 1] = bytes.length;
        buffer.add(bytes);
      }
      final Uint8List all = buffer.takeBytes();
      final Pointer<Uint8> input = arena<Uint8>(all.length + 1);
      input.asTypedList(all.length).setAll(0, all);
      final Pointer<LinthraDocumentPlan> plan = linthraDocumentPlan(
        input,
        all.length,
        bounds,
        documents.length,
        sheets.length,
        splitBySheets,
      );
      if (plan == nullptr) {
        throw StateError('linthra_document_plan gave no answer');
      }
      try {
        final Pointer<Int64> fields =
            arena<Int64>(LinthraDocuments.entryFields);
        final Pointer<Size> length = arena<Size>();
        String? field(int i, int which) {
          final Pointer<Uint8> text =
              linthraDocumentCueField(plan, i, which, length);
          if (text == nullptr) return null;
          return length.value == 0
              ? ''
              : utf8.decode(text.asTypedList(length.value));
        }

        final int count = linthraDocumentPlanCount(plan);
        return <NativeDocumentEntry>[
          for (int i = 0; i < count; i++)
            if (linthraDocumentEntry(plan, i, fields))
              (
                document: fields[0],
                sheet: fields[1] < 0 ? null : fields[1],
                cue: fields[1] < 0
                    ? null
                    : (
                        number: fields[2],
                        startMs: fields[3],
                        endMs: fields[4] == 0 ? null : fields[5],
                        title: field(i, LinthraCueField.title),
                        performer: field(i, LinthraCueField.performer),
                        album: field(i, LinthraCueField.album),
                        albumPerformer:
                            field(i, LinthraCueField.albumPerformer),
                      ),
              ),
        ];
      } finally {
        linthraDocumentPlanFree(plan);
      }
    });
  }
}
