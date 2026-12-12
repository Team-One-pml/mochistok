import 'package:flutter/material.dart';
import 'package:mochi_stok/core/theme.dart';
import 'package:mochi_stok/features/profile/profile_menu.dart';
import 'package:mochi_stok/features/notifications/notification_button.dart';

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon,
    this.trailing,
    this.brandArt = false,
  });

  final String title;
  final String subtitle;
  // Ikon opsional di kiri judul.
  final IconData? icon;
  // Widget opsional di kanan (misalnya tombol aksi), sebelum titik 3.
  final Widget? trailing;
  final bool brandArt;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Row(
        children: [
          if (icon != null || brandArt) ...[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: MochiTheme.softPink,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: MochiTheme.primary.withValues(alpha: 0.10),
                ),
              ),
              child: brandArt
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Container(
                        color: MochiTheme.honeySoft,
                        child: Transform.scale(
                          scale: 1.35,
                          alignment: Alignment.topCenter,
                          child: Image.asset(
                            key: const ValueKey('page-header-mochi-art'),
                            'assets/images/mochi_madu_logo.png',
                            fit: BoxFit.contain,
                            semanticLabel: 'Mochi Madiun',
                          ),
                        ),
                      ),
                    )
                  : Icon(icon!, color: MochiTheme.muted, size: 22),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: MochiTheme.ink,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: MochiTheme.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          const SizedBox(width: 4),
          const NotificationButton(),
          const SizedBox(width: 4),
          const ProfileMenuButton(),
        ],
      ),
    );
  }
}
