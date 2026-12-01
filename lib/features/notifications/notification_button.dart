import 'package:flutter/material.dart';
import 'package:mochi_stok/core/alert_settings.dart';
import 'package:mochi_stok/core/format.dart';
import 'package:mochi_stok/core/restock_nav.dart';
import 'package:mochi_stok/core/theme.dart';
import 'package:mochi_stok/data/inventory_store.dart';
import 'package:mochi_stok/models/item.dart';
import 'package:mochi_stok/widgets/stock_widgets.dart';

// Ikon lonceng + angka merah. Diketuk: muncul daftar peringatan.
class NotificationButton extends StatefulWidget {
  const NotificationButton({super.key});

  @override
  State<NotificationButton> createState() => _NotificationButtonState();
}

class _NotificationButtonState extends State<NotificationButton> {
  @override
  void initState() {
    super.initState();
    AlertSettings.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    final store = InventoryScope.of(context);

    return ListenableBuilder(
      listenable: AlertSettings.instance,
      builder: (context, _) {
        final s = AlertSettings.instance;
        // Jenis peringatan yang dimatikan di Pengaturan tidak ditampilkan.
        final low = s.lowStock ? store.lowStockItems.toList() : <Item>[];
        final expiring = s.expiry ? store.expiringItems.toList() : <Item>[];
        final count = low.length + expiring.length;

        return GestureDetector(
          onTap: () => _open(context, expiring, low, !s.lowStock && !s.expiry),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: MochiTheme.expirySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: MochiTheme.expiry,
                  size: 21,
                ),
              ),
              if (count > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 18),
                    height: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: MochiTheme.primary,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      count > 9 ? '9+' : '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _open(
    BuildContext context,
    List<Item> expiring,
    List<Item> low,
    bool allOff,
  ) {
    final total = expiring.length + low.length;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        // Ketuk baris: tutup daftar lalu buka tab Stok untuk bahan itu.
        void goRestock(Item item) {
          Navigator.of(ctx).pop();
          RestockNav.open(item.id);
        }

        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.75,
            ),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Notifikasi',
                        style: TextStyle(
                          color: MochiTheme.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '$total peringatan',
                      style: const TextStyle(
                        color: MochiTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ketuk salah satu untuk langsung mencatat stok.',
                  style: TextStyle(color: MochiTheme.muted, fontSize: 11),
                ),
                const SizedBox(height: 14),
                if (total == 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: Center(
                      child: Text(
                        allOff
                            ? 'Semua peringatan dimatikan di Pengaturan.'
                            : 'Tidak ada peringatan. Semua stok aman.',
                        style: const TextStyle(
                          color: MochiTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                if (expiring.isNotEmpty) ...[
                  const _SectionTitle('Kadaluarsa', MochiTheme.expiry),
                  for (final item in expiring)
                    _AlertTile(
                      item: item,
                      background: const Color(0xFFF5EFFC),
                      detail:
                          '${item.categoryName} · Kadaluarsa ${item.expiryLabel}',
                      pill: ExpiryPill(item),
                      onTap: () => goRestock(item),
                    ),
                ],
                if (low.isNotEmpty) ...[
                  const _SectionTitle('Stok menipis', MochiTheme.primary),
                  for (final item in low)
                    _AlertTile(
                      item: item,
                      background: const Color(0xFFFFF3F6),
                      detail:
                          'Sisa ${formatQuantity(item.stock, item.unit)} · minimum ${formatQuantity(item.minimum, item.unit)}',
                      pill: StockStatusPill(item.status),
                      onTap: () => goRestock(item),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({
    required this.item,
    required this.background,
    required this.detail,
    required this.pill,
    required this.onTap,
  });

  final Item item;
  final Color background;
  final String detail;
  final Widget pill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          color: MochiTheme.ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        style: const TextStyle(
                          color: MochiTheme.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                pill,
                const SizedBox(width: 2),
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: MochiTheme.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
