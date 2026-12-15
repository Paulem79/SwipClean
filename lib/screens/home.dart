import 'package:flutter/material.dart';
import 'package:photo_manager/photo_manager.dart';

import '../l10n/l10n.dart';
import '../library.dart';
import '../logic.dart';
import '../theme.dart';
import 'review.dart';
import 'swipe.dart';
import 'trash.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.library});
  final Library library;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  Library get lib => widget.library;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    lib.load(ask: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // New photos, or the permission changed while we were away.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) lib.load();
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  Future<void> _open(String title, List<AssetEntity> items) async {
    if (items.every(lib.decided)) {
      if (items.any((a) => lib.marked.contains(a.id))) {
        _push(ReviewScreen(library: lib, title: title, items: items));
        return;
      }
      final again = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.l10n.alreadySorted(title)),
          content: Text(context.l10n.sortAgainQuestion),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.no),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(context.l10n.sortAgain),
            ),
          ],
        ),
      );
      if (again != true) return;
      lib.reset(items);
    }
    if (mounted) _push(SwipeScreen(library: lib, title: title, items: items));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: lib,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text(
            'SwipClean',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
          ),
          actions: [
            if (lib.streak > 0)
              Center(
                child: Text(
                  '🔥 ${lib.streak}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            IconButton(
              tooltip: context.l10n.trash,
              icon: const Icon(Icons.auto_delete_outlined),
              onPressed: () => _push(TrashScreen(library: lib)),
            ),
          ],
        ),
        body: _body(),
        bottomNavigationBar: _pendingBar(),
      ),
    );
  }

  Widget? _pendingBar() {
    final pending = lib.markedAssets;
    if (pending.isEmpty) return null;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: dropColor),
          icon: const Icon(Icons.delete_sweep),
          label: Text(context.l10n.pendingReview(pending.length)),
          onPressed: () => _push(
            ReviewScreen(
              library: lib,
              title: context.l10n.toDelete,
              items: pending,
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    if (lib.loading) return const Center(child: CircularProgressIndicator());
    if (!lib.permission.hasAccess) {
      return _Message(
        emoji: '🔒',
        text: context.l10n.needAccess,
        button: context.l10n.openSettings,
        onPressed: PhotoManager.openSetting,
      );
    }
    if (lib.assets.isEmpty) {
      return _Message(
        emoji: '🌵',
        text: context.l10n.noPhotos,
        button: context.l10n.refresh,
        onPressed: lib.load,
      );
    }
    final now = DateTime.now();
    final today = onThisDay(lib.assets, dateOf, now);
    final latest = recent(lib.assets, dateOf, now);
    return RefreshIndicator(
      onRefresh: lib.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (lib.permission == PermissionState.limited)
            Card(
              color: Colors.amber.shade100,
              child: ListTile(
                title: Text(context.l10n.limitedTitle),
                subtitle: Text(context.l10n.limitedSubtitle),
                onTap: PhotoManager.openSetting,
              ),
            ),
          if (lib.totalDeleted > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                context.l10n.thrownSoFar(
                  lib.totalDeleted,
                  context.formatSize(lib.totalBytes),
                ),
                style: const TextStyle(color: ink, fontWeight: FontWeight.w600),
              ),
            ),
          if (today.isNotEmpty)
            _tile(context.l10n.onThisDay, today, const [coral, violet], '🕰️'),
          if (latest.isNotEmpty)
            _tile(context.l10n.recents, latest.reversed.toList(), const [
              Color(0xFF12A594),
              Color(0xFF3B82F6),
            ], '📥'),
          for (final (i, m) in lib.months.indexed)
            _tile(
              context.monthLabel(m.year, m.month),
              m.items,
              List.filled(2, monthColors[i % monthColors.length]),
              null,
            ),
        ],
      ),
    );
  }

  Widget _tile(
    String title,
    List<AssetEntity> items,
    List<Color> colors,
    String? emoji,
  ) {
    final done = items.where(lib.decided).length;
    final finished = done == items.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: finished ? 0.5 : 1,
        child: Material(
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(gradient: LinearGradient(colors: colors)),
            child: InkWell(
              onTap: () => _open(title, items),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.w900,
                              decoration: finished
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: Colors.white,
                              decorationThickness: 3,
                            ),
                          ),
                          Text(
                            done == 0
                                ? context.l10n.fileCount(items.length)
                                : context.l10n.sortedProgress(
                                    done,
                                    items.length,
                                  ),
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    if (finished)
                      const Icon(Icons.check_circle, color: Colors.white)
                    else if (done > 0)
                      SizedBox.square(
                        dimension: 28,
                        child: CircularProgressIndicator(
                          value: done / items.length,
                          color: Colors.white,
                          backgroundColor: Colors.white24,
                          strokeWidth: 5,
                        ),
                      )
                    else if (emoji != null)
                      Text(emoji, style: const TextStyle(fontSize: 28)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.emoji,
    required this.text,
    required this.button,
    required this.onPressed,
  });
  final String emoji, text, button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17),
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: onPressed, child: Text(button)),
        ],
      ),
    ),
  );
}
