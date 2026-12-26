import 'package:flutter/services.dart';
import 'package:rive/rive.dart' as rive;

/// Share the decoded file, never an artboard instance, between readers.
abstract final class VarnamalaArt {
  static Future<rive.File>? _file;
  static Future<rive.File> load() => _file ??= _decode();

  static Future<rive.File> _decode() async {
    try {
      final (_, bytes) = await (
        rive.RiveNative.init(),
        rootBundle.load('assets/rive/story_cast.riv'),
      ).wait;
      final file = await rive.File.decode(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        riveFactory: rive.Factory.flutter,
      );
      if (file == null) throw StateError('Unreadable Varnamala art');
      return file;
    } catch (_) {
      _file = null;
      rethrow;
    }
  }
}
