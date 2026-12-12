import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mochi_stok/core/download_notifications.dart';
import 'package:mochi_stok/core/report_export.dart';
import 'package:mochi_stok/core/theme.dart';
import 'package:mochi_stok/data/inventory_store.dart';
import 'package:mochi_stok/models/stock_record.dart';
import 'package:mochi_stok/widgets/app_notice.dart';
import 'package:mochi_stok/widgets/mochi_card.dart';
import 'package:mochi_stok/widgets/page_header.dart';
import 'package:mochi_stok/widgets/stock_widgets.dart';
import 'package:mochi_stok/features/reports/report_chart.dart';

enum _ExportFormat { pdf, csv }

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  final _search = TextEditingController();
  String _query = '';
  late DateTimeRange _dateRange = _currentMonthRange();
  StockDirection? _direction; // null = semua arah
  int? _categoryId; // null = semua kategori

  static DateTimeRange _currentMonthRange() {
    final now = DateTime.now();
    return DateTimeRange(
      start: DateTime(now.year, now.month),
      end: DateTime(now.year, now.month, now.day),
    );
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String _formatDate(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year}';
  }

  String get _dateRangeLabel =>
      '${_formatDate(_dateRange.start)} – ${_formatDate(_dateRange.end)}';

  bool get _hasFilter =>
      _dateOnly(_dateRange.start) != _dateOnly(_currentMonthRange().start) ||
      _dateOnly(_dateRange.end) != _dateOnly(_currentMonthRange().end) ||
      _direction != null ||
      _categoryId != null ||
      _query.isNotEmpty;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _resetFilters() {
    _search.clear();
    setState(() {
      _query = '';
      _dateRange = _currentMonthRange();
      _direction = null;
      _categoryId = null;
    });
  }

  Future<void> _selectDateRange() async {
    final now = DateTime.now();
    final today = _dateOnly(now);
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _dateRange,
      firstDate: DateTime(2000),
      lastDate: today,
      initialEntryMode: DatePickerEntryMode.calendar,
      helpText: 'Pilih rentang tanggal',
      cancelText: 'Batal',
      confirmText: 'Terapkan',
      saveText: 'Terapkan',
    );
    if (picked == null || !mounted) return;

    setState(() {
      _dateRange = DateTimeRange(
        start: _dateOnly(picked.start),
        end: _dateOnly(picked.end),
      );
    });
  }

  bool _inPeriod(DateTime t) {
    final date = _dateOnly(t);
    return !date.isBefore(_dateRange.start) && !date.isAfter(_dateRange.end);
  }

  List<StockRecord> _filter(InventoryStore store) {
    return store.history.where((r) {
      if (!_inPeriod(r.time)) return false;
      if (_direction != null && r.direction != _direction) return false;
      if (_categoryId != null) {
        final item = store.findById(r.itemId);
        if (item == null || item.categoryId != _categoryId) return false;
      }
      if (_query.isNotEmpty &&
          !r.itemName.toLowerCase().contains(_query) &&
          !r.note.toLowerCase().contains(_query)) {
        return false;
      }
      return true;
    }).toList();
  }

  String _categoryNameById(InventoryStore store, int? id) {
    for (final c in store.categories) {
      if (c.id == id) return c.name;
    }
    return '-';
  }

  String _filterLabel(InventoryStore store) {
    final parts = <String>['Periode $_dateRangeLabel'];
    if (_direction != null) {
      parts.add(
        'Arah ${_direction == StockDirection.masuk ? 'Masuk' : 'Keluar'}',
      );
    }
    if (_categoryId != null) {
      parts.add('Kategori ${_categoryNameById(store, _categoryId)}');
    }
    if (_query.isNotEmpty) parts.add('Pencarian "$_query"');
    return parts.join(', ');
  }

  String _stamp() {
    final n = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${n.year}${two(n.month)}${two(n.day)}';
  }

  Future<void> _export(_ExportFormat format, InventoryStore store) async {
    final rows = [
      for (final r in _filter(store))
        ReportRow(
          r,
          _categoryNameById(store, store.findById(r.itemId)?.categoryId),
        ),
    ];
    final fileName = 'laporan-mochi-stock-${_stamp()}';
    final formatLabel = format == _ExportFormat.pdf ? 'PDF' : 'CSV';
    late final String location;
    try {
      final savedLocation = format == _ExportFormat.pdf
          ? await exportReportPdf(
              rows: rows,
              filterLabel: _filterLabel(store),
              fileName: fileName,
            )
          : await exportReportCsv(rows: rows, fileName: fileName);
      if (savedLocation == null ||
          savedLocation.startsWith('Something went wrong')) {
        throw StateError('File tidak berhasil disimpan.');
      }
      location = savedLocation;
    } catch (error) {
      if (!mounted) return;
      AppNotice.show(
        context,
        'Gagal mengekspor laporan: $error',
        error: true,
        duration: const Duration(seconds: 5),
      );
      return;
    }

    if (!mounted) return;
    if (!DownloadNotifications.supportsNotifications) {
      AppNotice.show(context, 'Laporan $formatLabel berhasil diekspor.');
      return;
    }

    void openFile() {
      unawaited(DownloadNotifications.openFile(location));
    }

    try {
      final notificationShown = await DownloadNotifications.showFileReady(
        format: formatLabel,
        fileLocation: location,
      );
      if (!mounted) return;
      AppNotice.show(
        context,
        notificationShown
            ? 'Laporan $formatLabel tersimpan. Ketuk notifikasi sistem untuk membuka.'
            : 'Laporan $formatLabel tersimpan, tetapi izin notifikasi belum aktif.',
        error: !notificationShown,
        actionLabel: 'Buka',
        onAction: openFile,
        duration: const Duration(seconds: 5),
      );
    } catch (error) {
      if (!mounted) return;
      AppNotice.show(
        context,
        'Laporan tersimpan, tetapi notifikasi gagal ditampilkan: $error',
        error: true,
        actionLabel: 'Buka',
        onAction: openFile,
        duration: const Duration(seconds: 5),
      );
    }
  }

  void _openExportSheet(InventoryStore store, int count) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ekspor laporan',
                style: TextStyle(
                  color: MochiTheme.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$count pencatatan sesuai filter yang aktif',
                style: const TextStyle(color: MochiTheme.muted, fontSize: 12),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.picture_as_pdf_outlined),
                title: const Text('PDF'),
                subtitle: const Text('Untuk dicetak atau dibagikan'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _export(_ExportFormat.pdf, store);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.table_chart_outlined),
                title: const Text('CSV'),
                subtitle: const Text(
                  'Untuk dibuka di Excel atau Google Sheets',
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _export(_ExportFormat.csv, store);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = InventoryScope.of(context);
    final filtered = _filter(store);

    final totalMasuk = filtered
        .where((r) => r.direction == StockDirection.masuk)
        .length;
    final totalKeluar = filtered
        .where((r) => r.direction == StockDirection.keluar)
        .length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          // Judul + tombol ekspor
          PageHeader(
            title: 'Laporan',
            subtitle: 'Tren & riwayat stok',
            icon: Icons.bar_chart_rounded,
            brandArt: true,
            trailing: FilledButton.icon(
              onPressed: () => _openExportSheet(store, filtered.length),
              icon: const Icon(Icons.file_download_outlined, size: 16),
              label: const Text('Ekspor'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFEDE7E3),
                foregroundColor: MochiTheme.ink,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Pencarian
          TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onChanged: (value) =>
                setState(() => _query = value.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Cari bahan / catatan',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 10),

          // Rentang tanggal
          Tooltip(
            message: 'Pilih rentang tanggal',
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const ValueKey('report-date-range-filter'),
                onPressed: _selectDateRange,
                icon: const Icon(Icons.calendar_month_outlined, size: 18),
                label: Text(
                  _dateRangeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  minimumSize: const Size.fromHeight(48),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  foregroundColor: MochiTheme.ink,
                  side: const BorderSide(color: MochiTheme.outline),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Arah dan kategori
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<StockDirection?>(
                  key: ValueKey('arah-${_direction?.name}'),
                  initialValue: _direction,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    labelText: 'Arah',
                  ),
                  items: const [
                    DropdownMenuItem<StockDirection?>(
                      value: null,
                      child: Text('Semua', style: TextStyle(fontSize: 12)),
                    ),
                    DropdownMenuItem<StockDirection?>(
                      value: StockDirection.masuk,
                      child: Text('Masuk', style: TextStyle(fontSize: 12)),
                    ),
                    DropdownMenuItem<StockDirection?>(
                      value: StockDirection.keluar,
                      child: Text('Keluar', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                  onChanged: (val) => setState(() => _direction = val),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<int?>(
                  key: ValueKey('kategori-$_categoryId'),
                  initialValue: _categoryId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    labelText: 'Kategori',
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Semua', style: TextStyle(fontSize: 12)),
                    ),
                    for (final cat in store.categories)
                      DropdownMenuItem<int?>(
                        value: cat.id,
                        child: Text(
                          cat.name,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                  onChanged: (val) => setState(() => _categoryId = val),
                ),
              ),
            ],
          ),
          if (_hasFilter)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _resetFilters,
                icon: const Icon(Icons.restart_alt, size: 16),
                label: const Text('Reset'),
                style: TextButton.styleFrom(
                  foregroundColor: MochiTheme.muted,
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.arrow_downward,
                  color: MochiTheme.chartIn,
                  label: 'Stok masuk',
                  value: totalMasuk,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  icon: Icons.arrow_upward,
                  color: MochiTheme.chartOut,
                  label: 'Stok keluar',
                  value: totalKeluar,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Grafik
          ReportChart(records: _filter(store), range: _dateRange),
          const SizedBox(height: 20),

          // Riwayat
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 8),
            child: Row(
              children: [
                const Text(
                  'Riwayat',
                  style: TextStyle(
                    color: MochiTheme.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  '${filtered.length} pencatatan',
                  style: const TextStyle(color: MochiTheme.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          MochiCard(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
            child: filtered.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 30),
                    child: Center(
                      child: Text(
                        store.history.isEmpty
                            ? 'Belum ada pencatatan stok.'
                            : 'Tidak ada pencatatan pada filter ini.',
                        style: const TextStyle(
                          color: MochiTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: withDividers([
                      for (final record in filtered)
                        HistoryTile(
                          record: record,
                          item: store.findById(record.itemId),
                        ),
                    ]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MochiTheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: const TextStyle(color: MochiTheme.muted, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$value',
                  style: TextStyle(
                    color: color,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const TextSpan(
                  text: ' transaksi',
                  style: TextStyle(color: MochiTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
