import 'package:flutter/material.dart';
import 'package:mochi_stok/core/theme.dart';
import 'package:mochi_stok/data/inventory_store.dart';
import 'package:mochi_stok/features/auth/login_page.dart';
import 'package:flutter/gestures.dart';

void main() {
  // InventoryScope dipasang di paling atas supaya semua halaman
  // (Beranda, Item, Stok, Riwayat) memakai data yang sama.
  runApp(InventoryScope(store: InventoryStore(), child: const MochiStokApp()));
}

class MochiStokApp extends StatelessWidget {
  const MochiStokApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scrollBehavior: AppScrollBehavior(),
      title: 'Mochi Stock',
      debugShowCheckedModeBanner: false,
      theme: MochiTheme.light,
      home: const LoginPage(),
    );
  }
}

// Izinkan geser dengan mouse/touchpad di web dan desktop.
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}
