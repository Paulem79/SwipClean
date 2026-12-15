import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../l10n/l10n.dart';
import '../library.dart';
import '../media_channel.dart';
import '../theme.dart';
import 'success.dart';

/// A last check before moving things to the trash.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({
    super.key,
    required this.library,
    required this.title,
    required this.items,
  });
  final Library library;
  final String title;
  final List<AssetEntity> items;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late final List<AssetEntity> _marked = widget.items
      .where((a) => widget.library.marked.contains(a.id))
      .toList();
  late final Set<String> _selected = {for (final a in _marked) a.id};
  final _thumbs = <String, Future<Uint8List?>>{};
  Map<String, int> _sizes = {};
  bool _working = false;

  @override
  void initState() {
    super.initState();
    MediaChannel.sizes([for (final a in _marked) a.id]).then((s) {
      if (mounted) setState(() => _sizes = s);
    });
  }

  int get _bytes => _selected.fold(0, (sum, id) => sum + (_sizes[id] ?? 0));

  void _toggle(AssetEntity a) {
    final delete = !_selected.remove(a.id);
    if (delete) _selected.add(a.id);
    widget.library.decide(a, delete: delete);
    setState(() {});
  }

  Future<void> _trash() async {
    setState(() => _working = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final l10n = context.l10n;
    try {
      final result = await widget.library.trash(
        _marked.where((a) => _selected.contains(a.id)).toList(),
        _sizes,
      );
      if (result.count > 0 && mounted) {
        navigator.pushReplacement(
          MaterialPageRoute(
            builder: (_) => SuccessScreen(
              library: widget.library,
              count: result.count,
              bytes: result.bytes,
            ),
          ),
        );
        return;
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.failed('$e'))));
    }
    if (mounted) setState(() => _working = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: _marked.isEmpty
          ? Center(
              child: Text(
                context.l10n.nothingToDelete,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(context.l10n.lastLook),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                        ),
                    itemCount: _marked.length,
                    itemBuilder: (context, i) => _cell(_marked[i]),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: _marked.isEmpty
              ? FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(context.l10n.backHome),
                )
              : FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: dropColor),
                  onPressed: _working || _selected.isEmpty ? null : _trash,
                  child: Text(
                    _working
                        ? context.l10n.oneMoment
                        : context.l10n.deleteSelection(
                            _selected.length,
                            context.formatSize(_bytes),
                          ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _cell(AssetEntity a) {
    final selected = _selected.contains(a.id);
    final thumb = _thumbs[a.id] ??= a.thumbnailDataWithSize(
      const ThumbnailSize.square(320),
    );
    return GestureDetector(
      onTap: _working ? null : () => _toggle(a),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            FutureBuilder(
              future: thumb,
              builder: (context, snap) => snap.data == null
                  ? const ColoredBox(color: Colors.black12)
                  : Image.memory(snap.data!, fit: BoxFit.cover),
            ),
            if (!selected) const ColoredBox(color: Colors.black38),
            if (isVideo(a))
              const Positioned(
                left: 6,
                top: 6,
                child: Icon(Icons.videocam, color: Colors.white),
              ),
            Positioned(
              right: 6,
              bottom: 6,
              child: CircleAvatar(
                radius: 14,
                backgroundColor: selected ? dropColor : keepColor,
                child: Icon(
                  selected ? Icons.delete : Icons.favorite,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
