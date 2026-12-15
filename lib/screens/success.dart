import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../library.dart';
import '../theme.dart';
import 'trash.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({
    super.key,
    required this.library,
    required this.count,
    required this.bytes,
  });
  final Library library;
  final int count, bytes;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (context, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: const Text(
                  '🎉',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 96),
                ),
              ),
              Text(
                context.l10n.wellDone,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  color: violet,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${context.l10n.fileCount(count)} · ${context.formatSize(bytes)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(context.l10n.trashInfo, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Text(
                context.l10n.sinceStart(
                  context.l10n.fileCount(library.totalDeleted),
                  context.formatSize(library.totalBytes),
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              OutlinedButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TrashScreen(library: library),
                  ),
                ),
                child: Text(context.l10n.seeTrash),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                child: Text(context.l10n.backHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
