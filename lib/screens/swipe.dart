import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import '../l10n/l10n.dart';
import '../library.dart';
import '../theme.dart';
import 'review.dart';

class SwipeScreen extends StatefulWidget {
  const SwipeScreen({
    super.key,
    required this.library,
    required this.title,
    required this.items,
  });
  final Library library;
  final String title;
  final List<AssetEntity> items;

  @override
  State<SwipeScreen> createState() => _SwipeScreenState();
}

class _SwipeScreenState extends State<SwipeScreen>
    with SingleTickerProviderStateMixin {
  late final List<AssetEntity> _queue = widget.items
      .where((a) => !widget.library.decided(a))
      .toList();
  int _index = 0;
  Offset _drag = Offset.zero;
  bool _flying = false;
  final _images = <String, Future<Uint8List?>>{};

  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  Animation<Offset>? _move;

  @override
  void initState() {
    super.initState();
    _anim.addListener(() => setState(() => _drag = _move!.value));
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<Uint8List?> _image(AssetEntity a) => _images.putIfAbsent(
    a.id,
    () => a.thumbnailDataWithSize(const ThumbnailSize(1440, 1440), quality: 92),
  );

  Future<void> _animateTo(Offset target) async {
    _move = Tween(
      begin: _drag,
      end: target,
    ).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOut));
    await _anim.forward(from: 0);
  }

  Future<void> _decide(bool delete) async {
    if (_flying || _index >= _queue.length) return;
    _flying = true;
    HapticFeedback.lightImpact();
    final width = MediaQuery.sizeOf(context).width;
    await _animateTo(Offset(delete ? -width * 1.4 : width * 1.4, _drag.dy));
    if (!mounted) return;
    widget.library.decide(_queue[_index], delete: delete);
    setState(() {
      _index++;
      _drag = Offset.zero;
      _flying = false;
      // Only nearby images stay in memory.
      final near = {
        for (final a in _queue.skip(max(0, _index - 2)).take(5)) a.id,
      };
      _images.removeWhere((id, _) => !near.contains(id));
    });
    if (_index >= _queue.length) _finish();
  }

  void _finish() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ReviewScreen(
          library: widget.library,
          title: widget.title,
          items: widget.items,
        ),
      ),
    );
  }

  void _undo() {
    if (_flying || _index == 0) return;
    setState(() {
      _index--;
      widget.library.undo(_queue[_index]);
      _drag = Offset.zero;
    });
  }

  Future<void> _share() async {
    final file = await _queue[_index].file;
    if (file == null) return;
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.items.length;
    final done = widget.items.where(widget.library.decided).length;
    final left = _index < _queue.length;
    final d = left ? dateOf(_queue[_index]) : null;
    return Scaffold(
      backgroundColor: night,
      appBar: AppBar(
        backgroundColor: night,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            if (d != null)
              Text(
                context.shortDate(d),
                style: const TextStyle(fontSize: 13, color: Colors.white60),
              ),
          ],
        ),
        actions: [
          Center(
            child: Text(
              '${min(done + 1, total)}/$total',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: context.l10n.undo,
            onPressed: _index == 0 ? null : _undo,
            color: Colors.white,
            disabledColor: Colors.white24,
            icon: const Icon(Icons.undo),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: done / total,
              color: violet,
              backgroundColor: Colors.white10,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_index + 1 < _queue.length)
                      _card(_queue[_index + 1], active: false),
                    if (left) _draggable(_queue[_index]),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: _button(
                      context.l10n.delete,
                      Icons.close,
                      dropColor,
                      () => _decide(true),
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.share,
                    color: Colors.white,
                    onPressed: left ? _share : null,
                    icon: const Icon(Icons.ios_share),
                  ),
                  Expanded(
                    child: _button(
                      context.l10n.keep,
                      Icons.favorite,
                      keepColor,
                      () => _decide(false),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _button(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: night,
    ),
    onPressed: onPressed,
    icon: Icon(icon),
    label: Text(label),
  );

  Widget _card(AssetEntity a, {bool active = true}) => _MediaCard(
    key: GlobalObjectKey(a),
    asset: a,
    image: _image(a),
    active: active,
  );

  Widget _draggable(AssetEntity a) {
    final width = MediaQuery.sizeOf(context).width;
    final strength = (_drag.dx / (width * 0.25)).clamp(-1.0, 1.0);
    return GestureDetector(
      key: ValueKey('drag-${a.id}'),
      onPanStart: (_) => _anim.stop(),
      onPanUpdate: (e) {
        if (!_flying) setState(() => _drag += e.delta);
      },
      onPanEnd: (e) {
        final vx = e.velocity.pixelsPerSecond.dx;
        if (_drag.dx > width * 0.25 || vx > 900 && _drag.dx > 0) {
          _decide(false);
        } else if (_drag.dx < -width * 0.25 || vx < -900 && _drag.dx < 0) {
          _decide(true);
        } else {
          _animateTo(Offset.zero);
        }
      },
      child: Transform.translate(
        offset: _drag,
        child: Transform.rotate(
          angle: _drag.dx / width * 0.25,
          child: Stack(
            fit: StackFit.expand,
            children: [
              _card(a),
              if (strength > 0)
                _stamp(
                  context.l10n.stampKeep,
                  keepColor,
                  strength,
                  Alignment.topLeft,
                ),
              if (strength < 0)
                _stamp(
                  context.l10n.stampDelete,
                  dropColor,
                  -strength,
                  Alignment.topRight,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stamp(String text, Color color, double opacity, Alignment where) =>
      IgnorePointer(
        child: Align(
          alignment: where,
          child: Opacity(
            opacity: opacity,
            child: Transform.rotate(
              angle: where == Alignment.topLeft ? -0.25 : 0.25,
              child: Container(
                margin: const EdgeInsets.all(28),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  border: Border.all(color: color, width: 5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    color: color,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// A photo, or a video that plays on tap.
class _MediaCard extends StatefulWidget {
  const _MediaCard({
    super.key,
    required this.asset,
    required this.image,
    required this.active,
  });
  final bool active;
  final AssetEntity asset;
  final Future<Uint8List?> image;

  @override
  State<_MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<_MediaCard> {
  VideoPlayerController? _video;
  bool _opening = false;

  Future<void> _toggle() async {
    if (_opening) return;
    var video = _video;
    if (video == null) {
      setState(() => _opening = true);
      try {
        final url = await widget.asset.getMediaUrl();
        if (url == null || !mounted) return;
        video = _video = VideoPlayerController.contentUri(Uri.parse(url));
        await video.initialize();
        await video.setLooping(true);
      } catch (_) {
        _video?.dispose();
        _video = null;
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.l10n.playbackFailed)));
        }
        return;
      } finally {
        if (mounted) setState(() => _opening = false);
      }
    }
    if (!mounted || !widget.active) return;
    video.value.isPlaying ? await video.pause() : await video.play();
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(_MediaCard old) {
    super.didUpdateWidget(old);
    if (!widget.active) _video?.pause();
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;
    final playing = video?.value.isPlaying ?? false;
    final length = widget.asset.videoDuration;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: const Color(0xFF241E36),
        child: GestureDetector(
          onTap: isVideo(widget.asset) ? _toggle : null,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (video != null && video.value.isInitialized)
                Center(
                  child: AspectRatio(
                    aspectRatio: video.value.aspectRatio,
                    child: VideoPlayer(video),
                  ),
                )
              else
                FutureBuilder(
                  future: widget.image,
                  builder: (context, snap) {
                    if (snap.data != null) {
                      return Image.memory(
                        snap.data!,
                        fit: BoxFit.contain,
                        gaplessPlayback: true,
                      );
                    }
                    if (snap.connectionState == ConnectionState.done) {
                      return Center(
                        child: Text(
                          context.l10n.previewUnavailable,
                          style: const TextStyle(color: Colors.white60),
                        ),
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              if (_opening) const Center(child: CircularProgressIndicator()),
              if (isVideo(widget.asset) && !playing && !_opening) ...[
                const Center(
                  child: Icon(
                    Icons.play_circle_fill,
                    size: 76,
                    color: Colors.white70,
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Chip(
                    label: Text(
                      context.l10n.videoLabel(
                        '${length.inMinutes}:'
                        '${(length.inSeconds % 60).toString().padLeft(2, '0')}',
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
