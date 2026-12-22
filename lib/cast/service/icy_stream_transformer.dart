import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

/// A [StreamTransformer] that strips interleaved ICY metadata blocks (every
/// [metaInt] audio bytes) from an HTTP radio stream, yielding pure audio bytes
/// while invoking [onIcyTitle] whenever a non-empty `StreamTitle` is parsed.
class IcyStreamTransformer extends StreamTransformerBase<List<int>, List<int>> {
  const IcyStreamTransformer({required this.metaInt, required this.onIcyTitle});

  static final _icyStreamTitleRegex = RegExp(r"StreamTitle='(.*?)';");

  final int metaInt;
  final void Function(String title) onIcyTitle;

  @override
  Stream<List<int>> bind(Stream<List<int>> stream) async* {
    var audioRemaining = metaInt;
    var readingLengthByte = false;
    var metaRemaining = 0;
    final metaBytes = <int>[];

    await for (final chunk in stream) {
      final data = chunk is Uint8List ? chunk : Uint8List.fromList(chunk);
      var offset = 0;

      while (offset < data.length) {
        if (readingLengthByte) {
          metaRemaining = data[offset] * 16;
          offset += 1;
          readingLengthByte = false;
          metaBytes.clear();
          if (metaRemaining == 0) {
            audioRemaining = metaInt;
          }
          continue;
        }

        if (metaRemaining > 0) {
          final take = (data.length - offset) < metaRemaining
              ? (data.length - offset)
              : metaRemaining;
          metaBytes.addAll(Uint8List.sublistView(data, offset, offset + take));
          offset += take;
          metaRemaining -= take;
          if (metaRemaining == 0) {
            final raw = utf8.decode(metaBytes, allowMalformed: true);
            final match = _icyStreamTitleRegex.firstMatch(raw);
            final title = match?.group(1)?.trim();
            if (title != null && title.isNotEmpty) {
              onIcyTitle(title);
            }
            audioRemaining = metaInt;
          }
          continue;
        }

        final take = (data.length - offset) < audioRemaining
            ? (data.length - offset)
            : audioRemaining;
        yield Uint8List.sublistView(data, offset, offset + take);
        offset += take;
        audioRemaining -= take;
        if (audioRemaining == 0) {
          readingLengthByte = true;
        }
      }
    }
  }
}
