import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mochi_stok/core/report_export.dart';

void main() {
  test('builds a compact landscape PDF for an empty report', () async {
    final bytes = await buildReportPdfBytes(
      rows: const [],
      filterLabel: 'Periode 01/12/2026 – 08/12/2026',
    );
    final contents = latin1.decode(bytes);
    final mediaBox = RegExp(
      r'/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)\s*\]',
    ).firstMatch(contents);

    expect(contents, startsWith('%PDF-'));
    expect(mediaBox, isNotNull);
    expect(double.parse(mediaBox!.group(1)!), greaterThan(590));
    expect(double.parse(mediaBox.group(2)!), lessThan(430));
  });
}
