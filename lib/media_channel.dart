import 'dart:typed_data';

import 'package:flutter/services.dart';

/// Bridge to MainActivity.kt (MediaStore).
class MediaChannel {
  static const _c = MethodChannel('swipclean/media');

  /// Every photo and video, from a single MediaStore query.
  static Future<List<MediaRow>> listMedia() async {
    final v = (await _c.invokeMethod<Int64List>('listMedia'))!;
    return [
      for (var i = 0; i < v.length; i += 9)
        MediaRow(
          id: v[i],
          video: v[i + 1] == 1,
          takenMillis: v[i + 2],
          addedSeconds: v[i + 3],
          modifiedSeconds: v[i + 4],
          durationMillis: v[i + 5],
          width: v[i + 6],
          height: v[i + 7],
          orientation: v[i + 8],
        ),
    ];
  }

  static Future<Map<String, int>> sizes(List<String> ids) async =>
      (await _c.invokeMapMethod<String, int>('sizes', {'ids': ids})) ?? {};

  /// [action] is trash, restore or delete. Android shows its own confirmation;
  /// returns false when the user declines.
  static Future<bool> request(
    String action,
    List<({String id, bool video})> items,
  ) async =>
      (await _c.invokeMethod<bool>('request', {
        'action': action,
        'ids': [for (final i in items) i.id],
        'videos': [for (final i in items) i.video],
      })) ??
      false;

  static Future<List<({String id, bool video, int size})>> listTrash() async {
    final rows = await _c.invokeListMethod<Map>('listTrash') ?? [];
    return [
      for (final r in rows)
        (
          id: r['id'] as String,
          video: r['video'] as bool,
          size: r['size'] as int,
        ),
    ];
  }

  static Future<Uint8List?> thumbnail(String id, bool video) =>
      _c.invokeMethod<Uint8List>('thumbnail', {'id': id, 'video': video});
}

class MediaRow {
  const MediaRow({
    required this.id,
    required this.video,
    required this.takenMillis,
    required this.addedSeconds,
    required this.modifiedSeconds,
    required this.durationMillis,
    required this.width,
    required this.height,
    required this.orientation,
  });
  final int id, takenMillis, addedSeconds, modifiedSeconds, durationMillis;
  final int width, height, orientation;
  final bool video;
}
