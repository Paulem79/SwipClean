import 'package:flutter/foundation.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'logic.dart';
import 'media_channel.dart';

bool isVideo(AssetEntity a) => a.type == AssetType.video;
DateTime dateOf(AssetEntity a) => a.createDateTime;

AssetEntity _asset(MediaRow r) => AssetEntity(
  id: '${r.id}',
  typeInt: (r.video ? AssetType.video : AssetType.image).index,
  width: r.width,
  height: r.height,
  orientation: r.orientation,
  duration: r.durationMillis ~/ 1000,
  createDateSecond: mediaDateSeconds(
    r.takenMillis,
    r.addedSeconds,
    r.modifiedSeconds,
  ),
  modifiedDateSecond: r.modifiedSeconds,
);

/// The phone's photos plus sorting decisions (saved after every gesture).
class Library extends ChangeNotifier {
  Library(this._prefs)
    : kept = {...?_prefs.getStringList('kept')},
      marked = {...?_prefs.getStringList('marked')};

  final SharedPreferences _prefs;
  final Set<String> kept;
  final Set<String> marked;

  List<AssetEntity> assets = [];
  List<Month<AssetEntity>> months = [];
  PermissionState permission = PermissionState.notDetermined;
  bool loading = true;
  Future<void>? _loading;
  bool _again = false;

  int get totalDeleted => _prefs.getInt('deleted') ?? 0;
  int get totalBytes => _prefs.getInt('bytes') ?? 0;

  /// The streak drops to zero when a day is skipped.
  int get streak {
    final last = DateTime.tryParse(_prefs.getString('lastDay') ?? '');
    if (last == null) return 0;
    final alive = nextStreak(2, last, DateTime.now()) > 1;
    return alive ? _prefs.getInt('streak') ?? 0 : 0;
  }

  /// Reloads the library. A call made while loading triggers one more pass.
  /// [ask] shows the permission prompt.
  Future<void> load({bool ask = false}) {
    if (_loading != null) {
      _again = true;
      return _loading!;
    }
    return _loading = () async {
      try {
        do {
          _again = false;
          await _read(ask);
        } while (_again);
      } finally {
        _loading = null;
        loading = false;
        notifyListeners();
      }
    }();
  }

  Future<void> _read(bool ask) async {
    permission = ask
        ? await PhotoManager.requestPermissionExtend()
        : await PhotoManager.getPermissionState(
            requestOption: const PermissionRequestOption(),
          );
    if (!permission.hasAccess) {
      assets = [];
      months = [];
      return;
    }
    final all = [for (final r in await MediaChannel.listMedia()) _asset(r)]
      ..sort((a, b) => b.createDateSecond!.compareTo(a.createDateSecond!));
    assets = all;
    months = groupByMonth(all, dateOf);
  }

  bool decided(AssetEntity a) => kept.contains(a.id) || marked.contains(a.id);

  List<AssetEntity> get markedAssets =>
      assets.where((a) => marked.contains(a.id)).toList();

  void decide(AssetEntity a, {required bool delete}) {
    (delete ? marked : kept).add(a.id);
    (delete ? kept : marked).remove(a.id);
    final now = DateTime.now();
    final last = DateTime.tryParse(_prefs.getString('lastDay') ?? '');
    _prefs.setInt(
      'streak',
      nextStreak(_prefs.getInt('streak') ?? 0, last, now),
    );
    _prefs.setString('lastDay', now.toIso8601String());
    _save();
  }

  void undo(AssetEntity a) {
    kept.remove(a.id);
    marked.remove(a.id);
    _save();
  }

  /// Forgets the decisions so a group can be sorted again.
  void reset(Iterable<AssetEntity> items) {
    for (final a in items) {
      kept.remove(a.id);
      marked.remove(a.id);
    }
    _save();
  }

  /// Moves items to Android's trash, in chunks (Android caps the size of one
  /// request). Stops if the system dialog is declined.
  Future<({int count, int bytes})> trash(
    List<AssetEntity> items,
    Map<String, int> sizes,
  ) async {
    var count = 0, bytes = 0;
    for (var i = 0; i < items.length; i += 500) {
      final chunk = items.skip(i).take(500).toList();
      final ok = await MediaChannel.request('trash', [
        for (final a in chunk) (id: a.id, video: isVideo(a)),
      ]);
      if (!ok) break;
      for (final a in chunk) {
        marked.remove(a.id);
        kept.remove(a.id);
        bytes += sizes[a.id] ?? 0;
      }
      count += chunk.length;
    }
    if (count > 0) {
      await _prefs.setInt('deleted', totalDeleted + count);
      await _prefs.setInt('bytes', totalBytes + bytes);
      _save();
      await load();
    }
    return (count: count, bytes: bytes);
  }

  /// Called after items are restored from the trash.
  Future<void> restored(List<({String id, int size})> items) async {
    var bytes = totalBytes;
    for (final i in items) {
      kept.add(i.id);
      bytes -= i.size;
    }
    final count = totalDeleted - items.length;
    await _prefs.setInt('deleted', count < 0 ? 0 : count);
    await _prefs.setInt('bytes', bytes < 0 ? 0 : bytes);
    _save();
    await load();
  }

  void _save() {
    _prefs.setStringList('kept', kept.toList());
    _prefs.setStringList('marked', marked.toList());
    notifyListeners();
  }
}
