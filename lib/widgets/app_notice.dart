import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mochi_stok/core/theme.dart';

class AppNotice {
  static OverlayEntry? _entry;
  static Timer? _timer;

  static void show(
    BuildContext context,
    String message, {
    bool error = false,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 3),
  }) {
    _timer?.cancel();
    _entry?.remove();

    late final OverlayEntry entry;
    void dismiss() {
      if (_entry != entry) return;
      _timer?.cancel();
      entry.remove();
      _entry = null;
      _timer = null;
    }

    entry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: SafeArea(
          child: Center(
            child: Material(
              key: const ValueKey('app-notice'),
              color: Colors.transparent,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: error ? MochiTheme.expirySoft : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color:
                          (error ? MochiTheme.chartOut : MochiTheme.chartSafe)
                              .withValues(alpha: 0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: MochiTheme.ink.withValues(alpha: 0.16),
                        blurRadius: 28,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        error
                            ? Icons.error_rounded
                            : Icons.check_circle_rounded,
                        color: error
                            ? MochiTheme.chartOut
                            : MochiTheme.chartSafe,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          message,
                          style: const TextStyle(
                            color: MochiTheme.ink,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (actionLabel != null && onAction != null) ...[
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () {
                            dismiss();
                            onAction();
                          },
                          child: Text(actionLabel),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    _entry = entry;
    Overlay.of(context, rootOverlay: true).insert(entry);
    _timer = Timer(duration, dismiss);
  }
}
