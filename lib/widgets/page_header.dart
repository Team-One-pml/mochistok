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
  });

  final String title;
  final String subtitle;
  // Ikon opsional di kiri judul.
  final IconData? icon;
  // Widget opsional di kanan (misalnya tombol aksi), sebelum titik 3.
  final Widget? trailing;

  // Samakan dengan padding halaman: kiri/kanan 20, atas 18.
  static const double _sidePad = 20;
  static const double _topPad = 18;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Pita ungu muda selebar layar di belakang banner.
        Positioned(
          left: -_sidePad,
          right: -_sidePad,
          top: -_topPad,
          bottom: -8,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              color: MochiTheme.expirySoft,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [MochiTheme.softPink, Color(0xFFFFF3F6)],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                // Lingkaran dekoratif
                const Positioned(
                  right: -22,
                  top: -26,
                  child: _Bubble(size: 92, alpha: 0.5),
                ),
                const Positioned(
                  right: 44,
                  bottom: -32,
                  child: _Bubble(size: 60, alpha: 0.35),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      if (icon != null) ...[
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            icon,
                            color: MochiTheme.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: MochiTheme.ink,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                color: MochiTheme.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: 8),
                        trailing!,
                      ],
                      const SizedBox(width: 8),
                      const NotificationButton(),
                      const SizedBox(width: 8),
                      // Titik 3 selalu ada di setiap halaman.
                      const ProfileMenuButton(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    );
  }
}
