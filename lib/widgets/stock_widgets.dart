import 'package:flutter/material.dart';
import 'package:mochi_stok/core/format.dart';
import 'package:mochi_stok/core/theme.dart';
import 'package:mochi_stok/widgets/ingredient_illustration.dart';
import 'package:mochi_stok/models/item.dart';
import 'package:mochi_stok/models/stock_record.dart';

// Pill kecil berwarna (Aman / Menipis / Habis / Masuk / Keluar).
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// Pill status stok: warnanya mengikuti status item.
class StockStatusPill extends StatelessWidget {
  const StockStatusPill(this.status, {super.key});

  final StockStatus status;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (status) {
      StockStatus.aman => (MochiTheme.ink, MochiTheme.successSoft),
      StockStatus.menipis => (MochiTheme.ink, MochiTheme.honeySoft),
      StockStatus.habis => (MochiTheme.ink, MochiTheme.expirySoft),
    };
    return StatusPill(label: status.label, foreground: fg, background: bg);
  }
}

// Pill kadaluarsa berwarna ungu muda: "Kadaluarsa" bila sudah lewat, atau sisa harinya.
class ExpiryPill extends StatelessWidget {
  const ExpiryPill(this.item, {super.key});

  final Item item;

  @override
  Widget build(BuildContext context) {
    final days = item.daysToExpiry;
    if (days == null) return const SizedBox.shrink();
    final label = days < 0
        ? 'Kadaluarsa'
        : days == 0
        ? 'Kadaluarsa hari ini'
        : 'Exp $days hari';
    return StatusPill(
      label: label,
      foreground: MochiTheme.expiry,
      background: MochiTheme.expirySoft,
    );
  }
}

// Satu baris item: nama, kategori, batas minimum, jumlah stok, status, dan bar stok.
class ItemTile extends StatelessWidget {
  const ItemTile({
    super.key,
    required this.item,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final Item item;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final stockColor = switch (item.status) {
      StockStatus.aman => MochiTheme.chartSafe,
      StockStatus.menipis => MochiTheme.chartLow,
      StockStatus.habis => MochiTheme.chartOut,
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 11),
        child: Column(
          children: [
            Row(
              children: [
                IngredientIllustration(
                  item: item,
                  categoryName: item.categoryName,
                  size: 42,
                ),
                const SizedBox(width: 10),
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
                        '${item.categoryName} · Min ${formatQuantity(item.minimum, item.unit)}',
                        style: const TextStyle(
                          color: MochiTheme.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatQuantity(item.stock, item.unit),
                      style: TextStyle(
                        color: MochiTheme.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    StockStatusPill(item.status),
                    if (item.kadaluarsa || item.segeraKadaluarsa) ...[
                      const SizedBox(height: 3),
                      ExpiryPill(item),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: item.progress,
                      minHeight: 4,
                      backgroundColor: MochiTheme.border,
                      valueColor: AlwaysStoppedAnimation(stockColor),
                    ),
                  ),
                ),
                IconButton(
                  key: ValueKey('edit-item-${item.id}'),
                  tooltip: 'Edit ${item.name}',
                  onPressed: onEdit,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                ),
                IconButton(
                  key: ValueKey('delete-item-${item.id}'),
                  tooltip: 'Hapus ${item.name}',
                  onPressed: onDelete,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                  color: MochiTheme.expiry,
                  icon: const Icon(Icons.delete_outline, size: 18),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Satu baris riwayat pencatatan: arah (masuk/keluar), nama item, waktu, jumlah, dan sisa stok setelahnya.
class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.record, this.item});

  final StockRecord record;
  final Item? item;

  @override
  Widget build(BuildContext context) {
    final isMasuk = record.direction == StockDirection.masuk;
    final qtyPrefix = isMasuk ? '+' : '-';
    final qtyColor = isMasuk ? MochiTheme.chartIn : MochiTheme.chartOut;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isMasuk ? const Color(0xFFF2F5F0) : const Color(0xFFF5F1ED),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          IngredientIllustration(
            item: item,
            itemName: record.itemName,
            categoryName: item?.categoryName ?? '',
            illustrationKey: 'history-illustration-${record.id}',
            size: 38,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.itemName,
                  style: const TextStyle(
                    color: MochiTheme.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatDateTime(record.time) +
                      (record.note.isNotEmpty ? ' · ${record.note}' : ''),
                  style: const TextStyle(color: MochiTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$qtyPrefix${formatQuantity(record.quantity, record.unit)}',
                style: TextStyle(
                  color: qtyColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Sisa: ${formatQuantity(record.stockAfter, record.unit)}',
                style: const TextStyle(color: MochiTheme.muted, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
