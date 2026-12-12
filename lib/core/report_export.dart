import 'dart:convert';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:mochi_stok/models/stock_record.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Satu baris laporan yang siap diekspor (pencatatan + nama kategorinya).
class ReportRow {
  const ReportRow(this.record, this.category);

  final StockRecord record;
  final String category;
}

String _two(int n) => n.toString().padLeft(2, '0');

String _waktu(DateTime t) =>
    '${t.year}-${_two(t.month)}-${_two(t.day)} ${_two(t.hour)}:${_two(t.minute)}';

String _arah(StockDirection d) =>
    d == StockDirection.masuk ? 'Masuk' : 'Keluar';

String _pdfText(String text) =>
    text.replaceAll('\u2013', '-').replaceAll('\u2014', '-');

// 12.0 -> "12", 0.8 -> "0,8"
String _angka(double v) {
  final rounded = (v * 100).round() / 100;
  if (rounded == rounded.roundToDouble()) return rounded.toInt().toString();
  return rounded.toString().replaceAll('.', ',');
}

String _csvCell(String v) => '"${v.replaceAll('"', '""')}"';

Future<String?> _saveReportFile({
  required String fileName,
  required Uint8List bytes,
  required String extension,
  required MimeType mimeType,
}) {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return FileSaver.instance.saveToDownloads(
      name: fileName,
      bytes: bytes,
      fileExtension: extension,
      mimeType: mimeType,
      subfolder: 'Mochi Stock',
    );
  }

  return FileSaver.instance.saveFile(
    name: fileName,
    bytes: bytes,
    fileExtension: extension,
    mimeType: mimeType,
  );
}

/// Ekspor ke CSV. Pemisah titik koma (;) dan BOM UTF-8 supaya langsung
/// terbaca rapi di Excel berbahasa Indonesia.
Future<String?> exportReportCsv({
  required List<ReportRow> rows,
  required String fileName,
}) async {
  final buffer = StringBuffer()
    ..writeln('Waktu;Item;Kategori;Arah;Jumlah;Satuan;Sisa stok;Catatan');
  for (final row in rows) {
    final r = row.record;
    buffer.writeln(
      [
        _csvCell(_waktu(r.time)),
        _csvCell(r.itemName),
        _csvCell(row.category),
        _csvCell(_arah(r.direction)),
        _angka(r.quantity),
        _csvCell(r.unit),
        _angka(r.stockAfter),
        _csvCell(r.note),
      ].join(';'),
    );
  }

  final bytes = Uint8List.fromList(utf8.encode('\uFEFF$buffer'));
  return _saveReportFile(
    fileName: fileName,
    bytes: bytes,
    extension: 'csv',
    mimeType: MimeType.csv,
  );
}

/// Ekspor ke PDF: ringkasan + tabel pencatatan sesuai filter yang aktif.
Future<String?> exportReportPdf({
  required List<ReportRow> rows,
  required String filterLabel,
  required String fileName,
}) async {
  final bytes = await buildReportPdfBytes(rows: rows, filterLabel: filterLabel);
  return _saveReportFile(
    fileName: fileName,
    bytes: bytes,
    extension: 'pdf',
    mimeType: MimeType.pdf,
  );
}

Future<Uint8List> buildReportPdfBytes({
  required List<ReportRow> rows,
  required String filterLabel,
}) async {
  final masuk = rows
      .where((r) => r.record.direction == StockDirection.masuk)
      .length;
  final keluar = rows
      .where((r) => r.record.direction == StockDirection.keluar)
      .length;

  const accent = PdfColor.fromInt(0xFFE9365B);
  const ink = PdfColor.fromInt(0xFF382A30);
  const muted = PdfColor.fromInt(0xFF817278);
  const line = PdfColor.fromInt(0xFFE9E2E0);
  const pale = PdfColor.fromInt(0xFFFFF4F5);

  final doc = pw.Document();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a5.landscape,
      margin: const pw.EdgeInsets.fromLTRB(26, 22, 26, 22),
      build: (context) => [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Expanded(
              child: pw.Text(
                'Laporan Mochi Stock',
                style: pw.TextStyle(
                  color: ink,
                  fontSize: 17,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Text(
              'Dicetak ${_waktu(DateTime.now())}',
              style: const pw.TextStyle(color: muted, fontSize: 8),
            ),
          ],
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          'Filter: ${_pdfText(filterLabel)}',
          style: const pw.TextStyle(color: muted, fontSize: 8.5),
        ),
        pw.SizedBox(height: 9),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: pw.BoxDecoration(
            color: pale,
            border: pw.Border.all(color: line, width: 0.6),
            borderRadius: pw.BorderRadius.circular(7),
          ),
          child: pw.Row(
            children: [
              pw.Expanded(
                child: _pdfSummaryItem(
                  'STOK MASUK',
                  '$masuk transaksi',
                  ink,
                  accent,
                ),
              ),
              pw.Container(width: 0.6, height: 24, color: line),
              pw.Expanded(
                child: _pdfSummaryItem(
                  'STOK KELUAR',
                  '$keluar transaksi',
                  ink,
                  accent,
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Expanded(
              child: pw.Text(
                'Riwayat transaksi',
                style: pw.TextStyle(
                  color: ink,
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.Text(
              '${rows.length} transaksi',
              style: const pw.TextStyle(color: muted, fontSize: 8),
            ),
          ],
        ),
        pw.SizedBox(height: 4),
        if (rows.isEmpty)
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(9),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Text(
              'Tidak ada pencatatan pada filter ini.',
              style: const pw.TextStyle(color: muted, fontSize: 8.5),
            ),
          )
        else
          pw.TableHelper.fromTextArray(
            headers: [
              'Waktu',
              'Bahan',
              'Kategori',
              'Arah',
              'Jumlah',
              'Catatan',
            ],
            data: [
              for (final row in rows)
                [
                  _waktu(row.record.time),
                  _pdfText(row.record.itemName),
                  _pdfText(row.category),
                  _arah(row.record.direction),
                  '${_angka(row.record.quantity)} ${row.record.unit}',
                  row.record.note.isEmpty ? '-' : _pdfText(row.record.note),
                ],
            ],
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: const pw.TextStyle(color: ink, fontSize: 8),
            headerDecoration: const pw.BoxDecoration(color: accent),
            rowDecoration: const pw.BoxDecoration(color: PdfColors.white),
            oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
            border: const pw.TableBorder(
              bottom: pw.BorderSide(color: line, width: 0.6),
              horizontalInside: pw.BorderSide(color: line, width: 0.4),
            ),
            columnWidths: const {
              0: pw.FixedColumnWidth(88),
              1: pw.FlexColumnWidth(1.6),
              2: pw.FlexColumnWidth(1.3),
              3: pw.FixedColumnWidth(48),
              4: pw.FixedColumnWidth(65),
              5: pw.FlexColumnWidth(1.7),
            },
            headerPadding: const pw.EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 5,
            ),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 4,
            ),
            cellAlignments: const {
              3: pw.Alignment.center,
              4: pw.Alignment.centerRight,
            },
            headerAlignments: const {
              3: pw.Alignment.center,
              4: pw.Alignment.centerRight,
            },
            cellAlignment: pw.Alignment.centerLeft,
          ),
      ],
    ),
  );

  return doc.save();
}

pw.Widget _pdfSummaryItem(
  String label,
  String value,
  PdfColor ink,
  PdfColor accent,
) => pw.Row(
  children: [
    pw.Container(
      width: 3,
      height: 24,
      decoration: pw.BoxDecoration(
        color: accent,
        borderRadius: pw.BorderRadius.circular(2),
      ),
    ),
    pw.SizedBox(width: 7),
    pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 7),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(
            color: ink,
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
      ],
    ),
  ],
);
