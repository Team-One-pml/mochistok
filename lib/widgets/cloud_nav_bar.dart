import 'package:flutter/material.dart';
import 'package:mochi_stok/core/theme.dart';

// Memotong bagian atas bar menjadi gelombang awan kecil.
// Sisi kiri/kanan rata sampai ujung layar supaya tidak ada celah putih.
class _CloudTopClipper extends CustomClipper<Path> {
  const _CloudTopClipper({this.bumps = 10, this.top = 7});

  final int bumps; // jumlah awan di tepi atas
  final double top; // tinggi gelombang

  @override
  Path getClip(Size size) {
    final seg = size.width / bumps;
    final path = Path()..moveTo(0, top);
    for (var i = 1; i <= bumps; i++) {
      path.arcToPoint(
        Offset(seg * i, top),
        radius: Radius.circular(seg * 0.75),
        clockwise: true,
      );
    }
    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant _CloudTopClipper old) =>
      old.bumps != bumps || old.top != top;
}

class CloudNavBar extends StatelessWidget {
  const CloudNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.destinations,
    this.labelBehavior = NavigationDestinationLabelBehavior.alwaysShow,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<NavigationDestination> destinations;
  final NavigationDestinationLabelBehavior labelBehavior;

  static const Color _bg = Color(0xFFE4D8F8);

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const _CloudTopClipper(),
      child: Container(
        color: _bg,
        padding: const EdgeInsets.only(top: 7),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            height: 64,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            indicatorColor: Colors.white,
            overlayColor: WidgetStatePropertyAll(
              MochiTheme.expiry.withValues(alpha: 0.10),
            ),
            iconTheme: WidgetStateProperty.resolveWith(
              (s) => IconThemeData(
                color: s.contains(WidgetState.selected)
                    ? MochiTheme.expiry
                    : MochiTheme.expiry.withValues(alpha: 0.75),
              ),
            ),
            // Tulisan dipertebal dan dibuat lebih gelap supaya jelas terbaca.
            labelTextStyle: WidgetStateProperty.resolveWith(
              (s) => TextStyle(
                fontSize: 12,
                fontWeight: s.contains(WidgetState.selected)
                    ? FontWeight.w900
                    : FontWeight.w700,
                color: s.contains(WidgetState.selected)
                    ? MochiTheme.expiry
                    : MochiTheme.expiry.withValues(alpha: 0.85),
              ),
            ),
          ),
          child: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: onSelected,
            labelBehavior: labelBehavior,
            destinations: destinations,
          ),
        ),
      ),
    );
  }
}
