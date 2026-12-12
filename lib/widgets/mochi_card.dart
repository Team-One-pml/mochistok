import 'package:flutter/material.dart';
import 'package:mochi_stok/core/theme.dart';

// Kartu dengan bentuk lembut untuk bagian utama di seluruh halaman.
class MochiCard extends StatelessWidget {
  const MochiCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(14, 12, 14, 10),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: MochiTheme.outline),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D382A30),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

// Menyisipkan garis pemisah di antara baris, tanpa garis setelah baris terakhir.
List<Widget> withDividers(List<Widget> children) => [
  for (var i = 0; i < children.length; i++) ...[
    children[i],
    if (i < children.length - 1)
      const Divider(color: MochiTheme.border, height: 1, thickness: 0.6),
  ],
];
