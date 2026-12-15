import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../library.dart';
import '../media_channel.dart';
import '../theme.dart';

typedef _Item = ({String id, bool video, int size});

/// Android's trash: restore items, or erase them to get the space back.
class TrashScreen extends StatefulWidget {
  const TrashScreen({super.key, required this.library});
  final Library library;

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends State<TrashScreen> {
  List<_Item>? _items;
  final _selected = <String>{};
  final _thumbs = <String, Future<Uint8List?>>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await MediaChannel.listTrash();
    if (!mounted) return;
    setState(() {
      _items = items;
      _selected.retainAll({for (final i in items) i.id});
    });
  }

  /// With no selection, actions apply to the whole trash.
  List<_Item> get _target => _selected.isEmpty
      ? _items!
      : _items!.where((i) => _selected.contains(i.id)).toList();

  Future<void> _run(String action) async {
    final target = _target;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      var ok = true;
      for (var i = 0; ok && i < target.length; i += 500) {
        final chunk = target.skip(i).take(500).toList();
        ok = await MediaChannel.request(action, [
          for (final c in chunk) (id: c.id, video: c.video),
        ]);
        if (ok && action == 'restore') {
          await widget.library.restored([
            for (final c in chunk) (id: c.id, size: c.size),
          ]);
        }
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.failed('$e'))));
    }
    _selected.clear();
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final empty = items == null || items.isEmpty;
    final bytes = empty ? 0 : _target.fold(0, (s, i) => s + i.size);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.trash)),
      body: items == null
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
          ? Center(
              child: Text(
                context.l10n.trashEmpty,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(6),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: items.length,
              itemBuilder: (context, i) => _cell(items[i]),
            ),
      bottomNavigationBar: empty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _selected.isEmpty
                          ? context.l10n.trashHint
                          : context.l10n.selectedCount(_selected.length),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () => _run('restore'),
                            child: Text(
                              _selected.isEmpty
                                  ? context.l10n.restoreAll
                                  : context.l10n.restore,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: dropColor,
                            ),
                            onPressed: () => _run('delete'),
                            child: Text(
                              context.l10n.erase(context.formatSize(bytes)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _cell(_Item item) {
    final selected = _selected.contains(item.id);
    return GestureDetector(
      onTap: () => setState(() {
        if (!_selected.remove(item.id)) _selected.add(item.id);
      }),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            FutureBuilder(
              future: _thumbs[item.id] ??= MediaChannel.thumbnail(
                item.id,
                item.video,
              ),
              builder: (context, snap) => snap.data == null
                  ? ColoredBox(
                      color: Colors.black12,
                      child: Icon(item.video ? Icons.videocam : Icons.image),
                    )
                  : Image.memory(snap.data!, fit: BoxFit.cover),
            ),
            if (selected)
              const ColoredBox(
                color: Colors.black45,
                child: Icon(Icons.check_circle, color: Colors.white, size: 40),
              ),
          ],
        ),
      ),
    );
  }
}
