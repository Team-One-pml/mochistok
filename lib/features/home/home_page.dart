import 'package:flutter/material.dart';
import 'package:mochi_stok/core/format.dart';
import 'package:mochi_stok/core/theme.dart';
import 'package:mochi_stok/data/inventory_store.dart';
import 'package:mochi_stok/models/item.dart';
import 'package:mochi_stok/models/stock_record.dart';
import 'package:mochi_stok/widgets/mochi_card.dart';
import 'package:mochi_stok/widgets/ingredient_illustration.dart';
import 'package:mochi_stok/widgets/page_header.dart';
import 'package:mochi_stok/widgets/stock_widgets.dart';
import 'package:mochi_stok/features/home/stock_condition_chart.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.onRestock});

  final ValueChanged<Item>? onRestock;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _showAllItems = false;

  @override
  Widget build(BuildContext context) {
    // Data diambil dari store, jadi otomatis ikut berubah saat stok dicatat.
    final store = InventoryScope.of(context);
    final lowItems = store.lowStockItems;
    final expiring = store.expiringItems;
    final summaryCategories = store.categories.take(3).toList();

    // Tiap bahan dihitung sekali: kadaluarsa > menipis > aman.
    final lowIds = lowItems.map((e) => e.id).toSet();
    var aman = 0, menipis = 0, kadaluarsa = 0;
    for (final item in store.items) {
      if (item.kadaluarsa || item.segeraKadaluarsa) {
        kadaluarsa++;
      } else if (lowIds.contains(item.id)) {
        menipis++;
      } else {
        aman++;
      }
    }

    // SafeArea mencegah konten tertutup status bar; ListView membuat halaman bisa digulir.
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          PageHeader(
            title: 'Halo, Admin',
            subtitle: formatDateLong(DateTime.now()),
            icon: Icons.storefront_outlined,
            brandArt: true,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (
                var index = 0;
                index < summaryCategories.length;
                index++
              ) ...[
                if (index > 0) const SizedBox(width: 10),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final category = summaryCategories[index];
                      final categoryItems = store.items
                          .where((item) => item.categoryId == category.id)
                          .toList();
                      return _SummaryCard(
                        title: category.name,
                        count: '${categoryItems.length} jenis',
                        categoryName: category.name,
                        sampleItem: categoryItems.isEmpty
                            ? null
                            : categoryItems.first,
                        illustrationKey: 'category-illustration-${category.id}',
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          StockConditionChart(
            aman: aman,
            menipis: menipis,
            kadaluarsa: kadaluarsa,
          ),
          const SizedBox(height: 12),
          _InventoryMovementTable(
            items: store.items,
            history: store.history,
            onItemTap: widget.onRestock,
            showAllItems: _showAllItems,
            onToggleShowAll: () {
              setState(() => _showAllItems = !_showAllItems);
            },
          ),
          if (expiring.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: MochiTheme.expirySoft,
                border: Border.all(
                  color: MochiTheme.expiry.withValues(alpha: 0.25),
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Segera kadaluarsa',
                    style: TextStyle(
                      color: MochiTheme.expiry,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Divider(
                    color: MochiTheme.expiry.withValues(alpha: 0.2),
                    height: 8,
                  ),
                  ...withDividers([
                    for (final item in expiring) _ExpiryTile(item: item),
                  ]),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Kartu ringkasan dipisahkan menjadi widget agar bisa digunakan ulang dengan isi berbeda.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.count,
    required this.categoryName,
    required this.sampleItem,
    required this.illustrationKey,
  });

  final String title;
  final String count;
  final String categoryName;
  final Item? sampleItem;
  final String illustrationKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: MochiTheme.outline),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: MochiTheme.ink.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IngredientIllustration(
            item: sampleItem,
            categoryName: categoryName,
            size: 44,
            illustrationKey: illustrationKey,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: MochiTheme.ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                count,
                style: const TextStyle(
                  color: MochiTheme.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InventoryMovementTable extends StatelessWidget {
  const _InventoryMovementTable({
    required this.items,
    required this.history,
    required this.showAllItems,
    required this.onToggleShowAll,
    this.onItemTap,
  });

  final List<Item> items;
  final List<StockRecord> history;
  final bool showAllItems;
  final VoidCallback onToggleShowAll;
  final ValueChanged<Item>? onItemTap;

  @override
  Widget build(BuildContext context) {
    final totals = <int, _MovementTotals>{};
    for (final record in history) {
      final itemTotals = totals.putIfAbsent(record.itemId, _MovementTotals.new);
      if (record.direction == StockDirection.masuk) {
        itemTotals.masuk += record.quantity;
      } else {
        itemTotals.keluar += record.quantity;
      }
    }

    final visibleItems = showAllItems ? items : items.take(5).toList();
    return MochiCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pergerakan stok',
            style: TextStyle(
              color: MochiTheme.ink,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const _MovementTableHeader(),
          const Divider(color: MochiTheme.outline, height: 8),
          if (visibleItems.isEmpty)
            const _EmptyNote('Belum ada bahan baku.')
          else
            for (var index = 0; index < visibleItems.length; index++) ...[
              _MovementTableRow(
                item: visibleItems[index],
                totals: totals[visibleItems[index].id],
                onTap: onItemTap == null
                    ? null
                    : () => onItemTap!(visibleItems[index]),
              ),
              if (index < visibleItems.length - 1)
                const Divider(color: MochiTheme.outline, height: 1),
            ],
          if (items.length > 5)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onToggleShowAll,
                style: TextButton.styleFrom(
                  foregroundColor: MochiTheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  showAllItems ? 'Tampilkan lebih sedikit' : 'Semua bahan',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MovementTotals {
  double masuk = 0;
  double keluar = 0;
}

class _MovementTableHeader extends StatelessWidget {
  const _MovementTableHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          flex: 6,
          child: Text(
            'Nama bahan',
            style: TextStyle(
              color: MochiTheme.muted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (final label in const ['Stok\nmasuk', 'Stok\nkeluar'])
          Expanded(
            flex: 2,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: MochiTheme.muted,
                fontSize: 9,
                height: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        const Expanded(
          flex: 3,
          child: Text(
            'Status',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: MochiTheme.muted,
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _MovementTableRow extends StatelessWidget {
  const _MovementTableRow({
    required this.item,
    required this.totals,
    this.onTap,
  });

  final Item item;
  final _MovementTotals? totals;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (label, color) = item.kadaluarsa
        ? ('Kadaluarsa', MochiTheme.expiry)
        : item.segeraKadaluarsa
        ? ('Segera exp', MochiTheme.expiry)
        : switch (item.status) {
            StockStatus.aman => ('Aman', MochiTheme.success),
            StockStatus.menipis => ('Menipis', MochiTheme.chartLow),
            StockStatus.habis => ('Habis', MochiTheme.chartOut),
          };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Row(
                children: [
                  IngredientIllustration(
                    item: item,
                    categoryName: item.categoryName,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: MochiTheme.ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          item.unit,
                          style: const TextStyle(
                            color: MochiTheme.muted,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                totals == null ? '—' : formatNumber(totals!.masuk),
                key: ValueKey('movement-in-${item.id}'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: MochiTheme.ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                totals == null ? '—' : formatNumber(totals!.keluar),
                key: ValueKey('movement-out-${item.id}'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: MochiTheme.ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: MochiTheme.ink,
                        fontSize: 8,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Satu baris bahan yang kadaluarsa / segera kadaluarsa.
class _ExpiryTile extends StatelessWidget {
  const _ExpiryTile({required this.item});

  final Item item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 11),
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
                  '${item.categoryName} · Kadaluarsa ${item.expiryLabel}',
                  style: const TextStyle(color: MochiTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          ExpiryPill(item),
        ],
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(color: MochiTheme.muted, fontSize: 12),
        ),
      ),
    );
  }
}
