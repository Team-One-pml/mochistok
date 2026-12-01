import 'package:flutter/material.dart';
import 'package:mochi_stok/core/format.dart';
import 'package:mochi_stok/core/theme.dart';
import 'package:mochi_stok/data/inventory_store.dart';
import 'package:mochi_stok/models/item.dart';
import 'package:mochi_stok/widgets/stock_widgets.dart';

// Ikon lonceng + angka merah. Diketuk: muncul daftar peringatan.
class NotificationButton extends StatelessWidget {
  const NotificationButton({super.key});

  @override
  Widget build(BuildContext context) {
    final store = InventoryScope.of(context);
    final count = store.lowStockItems.length + store.expiringItems.length;

    return GestureDetector(
      onTap: () => _open(context, store),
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
  }

  void _open(BuildContext context, InventoryStore store) {
    final expiring = store.expiringItems;
    final low = store.lowStockItems;
    final total = expiring.length + low.length;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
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
              const SizedBox(height: 14),
              if (total == 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 30),
                  child: Center(
                    child: Text(
                      'Tidak ada peringatan. Semua stok aman.',
                      style: TextStyle(color: MochiTheme.muted, fontSize: 12),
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
                  ),
              ],
            ],
          ),
        ),
      ),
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
  });

  final Item item;
  final Color background;
  final String detail;
  final Widget pill;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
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
                  style: const TextStyle(color: MochiTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          pill,
        ],
      ),
    );
  }
}
