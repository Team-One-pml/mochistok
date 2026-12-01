import 'package:flutter/material.dart';
import 'package:mochi_stok/core/theme.dart';

// Bar bawah pink: datar, sudut atas melengkung.
// (Nama class dipertahankan agar main_shell.dart tidak perlu diubah.)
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

  // Pink agak pekat untuk latar bar.
  static const Color _bg = Color(0xFFF9A3B6);
  // Warna tab yang tidak dipilih (cokelat tua kemerahan agar terbaca di pink).
  static const Color _inactive = Color(0xFF5B1D2E);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            height: 66,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            indicatorColor: Colors.white,
            overlayColor: WidgetStatePropertyAll(
              Colors.white.withValues(alpha: 0.25),
            ),
            iconTheme: WidgetStateProperty.resolveWith(
              (s) => IconThemeData(
                color: s.contains(WidgetState.selected)
                    ? MochiTheme.primary
                    : _inactive,
              ),
            ),
            labelTextStyle: WidgetStateProperty.resolveWith(
              (s) => TextStyle(
                fontSize: 12,
                fontWeight: s.contains(WidgetState.selected)
                    ? FontWeight.w900
                    : FontWeight.w700,
                color: s.contains(WidgetState.selected)
                    ? MochiTheme.primary
                    : _inactive,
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
