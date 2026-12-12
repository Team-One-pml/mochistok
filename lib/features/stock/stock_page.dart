import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mochi_stok/widgets/app_notice.dart';
import 'package:mochi_stok/core/format.dart';
import 'package:mochi_stok/core/theme.dart';
import 'package:mochi_stok/data/inventory_store.dart';
import 'package:mochi_stok/models/item.dart';
import 'package:mochi_stok/models/stock_record.dart';
import 'package:mochi_stok/widgets/form_widgets.dart';
import 'package:mochi_stok/widgets/ingredient_illustration.dart';
import 'package:mochi_stok/widgets/mochi_card.dart';
import 'package:mochi_stok/widgets/page_header.dart';
import 'package:mochi_stok/widgets/stock_widgets.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key, this.initialItemId, this.onSaved});

  // Item yang langsung terpilih (dipakai saat datang dari "Perlu diisi ulang").
  final int? initialItemId;
  // Dipanggil setelah stok berhasil dicatat (Shell kembali ke Beranda).
  final VoidCallback? onSaved;

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  final _qty = TextEditingController();
  final _note = TextEditingController();
  int? _itemId;
  StockDirection _direction = StockDirection.masuk;
  String? _error;

  @override
  void initState() {
    super.initState();
    _itemId = widget.initialItemId;
  }

  @override
  void dispose() {
    _qty.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit(InventoryStore store, Item item) {
    final quantity = parseNumber(_qty.text);
    if (quantity == null || quantity <= 0) {
      setState(() => _error = 'Isi jumlah dengan angka lebih dari 0.');
      return;
    }

    final error = store.recordStock(
      itemId: item.id,
      direction: _direction,
      quantity: quantity,
      note: _note.text,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    // Ambil status terbaru setelah stok berubah untuk pesan peringatan.
    final updated = store.findById(item.id);
    final isLowOrCritical =
        updated != null && updated.status != StockStatus.aman;

    setState(() {
      _error = null;
      _qty.clear();
      _note.clear();
    });

    AppNotice.show(
      context,
      isLowOrCritical
          ? 'Perhatian: Stok ${item.name} kini tersisa ${formatQuantity(updated.stock, updated.unit)} (${updated.status.label.toUpperCase()})!'
          : '${_direction.label} ${formatQuantity(quantity, item.unit)} ${item.name} berhasil disimpan.',
      error: isLowOrCritical,
      duration: Duration(seconds: isLowOrCritical ? 4 : 2),
    );

    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final store = InventoryScope.of(context);
    final items = store.items;
    final selected =
        store.findById(_itemId) ?? (items.isEmpty ? null : items.first);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const PageHeader(
            title: 'Catat stok',
            subtitle: 'Stok masuk / keluar',
            icon: Icons.swap_horiz_rounded,
            brandArt: true,
          ),
          const SizedBox(height: 14),
          if (selected == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'Belum ada bahan baku. Tambah bahan dulu di tab Bahan Baku.',
                  style: TextStyle(color: MochiTheme.muted, fontSize: 12),
                ),
              ),
            )
          else
            ..._buildForm(store, items, selected),
        ],
      ),
    );
  }

  List<Widget> _buildForm(
    InventoryStore store,
    List<Item> items,
    Item selected,
  ) {
    // Pratinjau stok setelah pencatatan.
    final qty = parseNumber(_qty.text);
    final after = qty == null
        ? selected.stock
        : (_direction == StockDirection.masuk
              ? selected.stock + qty
              : selected.stock - qty);
    // Deteksi apakah stok setelah transaksi ini akan menjadi habis / menipis / mendekati minimum
    final isDepleted = after <= 0;
    final isLow = after > 0 && after < selected.minimum;
    final isNearMinimum =
        after >= selected.minimum && after <= (selected.minimum * 1.25);
    final afterColor = isDepleted
        ? MochiTheme.chartOut
        : isLow
        ? MochiTheme.chartLow
        : MochiTheme.ink;
    final attentionColor = isDepleted
        ? MochiTheme.chartOut
        : MochiTheme.chartLow;
    final attentionBackground = isDepleted
        ? MochiTheme.expirySoft
        : MochiTheme.honeySoft;
    final afterProgress = selected.minimum <= 0
        ? 1.0
        : (after / (selected.minimum * 2)).clamp(0.0, 1.0);

    return [
      MochiSegmented<StockDirection>(
        options: {
          for (final d in StockDirection.values)
            d: 'Stok ${d.label.toLowerCase()}',
        },
        value: _direction,
        onChanged: (d) => setState(() {
          _direction = d;
          _error = null;
        }),
      ),
      const SizedBox(height: 14),
      const FieldLabel('Bahan Baku', color: MochiTheme.ink),
      DropdownButtonFormField<int>(
        initialValue: selected.id,
        isExpanded: true,
        decoration: const InputDecoration(),
        items: [
          for (final item in items)
            DropdownMenuItem(
              value: item.id,
              child: Row(
                children: [
                  IngredientIllustration(
                    item: item,
                    categoryName: item.categoryName,
                    size: 32,
                    illustrationKey: 'stock-option-${item.id}',
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${item.name} (${item.categoryName})',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
        ],
        onChanged: (id) {
          if (id == null) return;
          setState(() {
            _itemId = id;
            _error = null;
          });
        },
      ),
      const SizedBox(height: 12),
      MochiCard(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        child: Row(
          children: [
            IngredientIllustration(
              item: selected,
              categoryName: selected.categoryName,
              size: 42,
              illustrationKey: 'stock-selected-${selected.id}',
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Stok sekarang',
                    style: TextStyle(color: MochiTheme.muted, fontSize: 11),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatQuantity(selected.stock, selected.unit),
                    style: const TextStyle(
                      color: MochiTheme.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            StockStatusPill(selected.status),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldLabel('Jumlah (${selected.unit})', color: MochiTheme.ink),
                TextField(
                  controller: _qty,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  onChanged: (_) => setState(() => _error = null),
                  decoration: const InputDecoration(hintText: '0'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FieldLabel('Stok setelah', color: MochiTheme.ink),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: (isDepleted || isLow || isNearMinimum)
                          ? attentionColor
                          : MochiTheme.outline,
                      width: (isDepleted || isLow || isNearMinimum) ? 1.5 : 1,
                    ),
                    color: (isDepleted || isLow || isNearMinimum)
                        ? attentionBackground
                        : Colors.white,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    formatNumber(after),
                    style: TextStyle(
                      color: afterColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: _StockLevelBar(
              label: 'Sekarang',
              value: selected.progress,
              color: switch (selected.status) {
                StockStatus.aman => MochiTheme.chartSafe,
                StockStatus.menipis => MochiTheme.chartLow,
                StockStatus.habis => MochiTheme.chartOut,
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StockLevelBar(
              label: 'Sesudah',
              value: afterProgress,
              color: isDepleted
                  ? MochiTheme.chartOut
                  : isLow
                  ? MochiTheme.chartLow
                  : MochiTheme.chartSafe,
            ),
          ),
        ],
      ),
      // REAL-TIME WARNING BANNER JIKA STOK MENIPIS / MENDEKATI MINIMUM
      if (_direction == StockDirection.keluar &&
          (isDepleted || isLow || isNearMinimum)) ...[
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: attentionBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: attentionColor.withValues(alpha: 0.35)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: attentionColor,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isDepleted
                      ? 'Stok akan habis setelah transaksi.'
                      : (isLow
                            ? 'Sisa stok di bawah batas minimum.'
                            : 'Stok hampir mencapai batas minimum.'),
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: attentionColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 12),
      const FieldLabel('Catatan', color: MochiTheme.ink),
      TextField(
        controller: _note,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          hintText: _direction == StockDirection.masuk
              ? 'Contoh: pasokan supplier baru'
              : 'Contoh: dipakai untuk adonan kloter 1',
        ),
      ),
      if (_error != null) ...[
        const SizedBox(height: 10),
        Text(
          _error!,
          style: const TextStyle(
            color: MochiTheme.chartOut,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
      const SizedBox(height: 18),
      FilledButton(
        onPressed: () => _submit(store, selected),
        child: Text(
          _direction == StockDirection.masuk
              ? 'Simpan stok masuk'
              : 'Simpan stok keluar',
        ),
      ),
    ];
  }
}

class _StockLevelBar extends StatelessWidget {
  const _StockLevelBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: MochiTheme.muted,
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 6,
            backgroundColor: MochiTheme.border,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}
