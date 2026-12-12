import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:mochi_stok/core/theme.dart';

// Donut kondisi stok memakai warna sage, pasir, dan taupe yang lembut.
class StockConditionChart extends StatelessWidget {
  const StockConditionChart({
    super.key,
    required this.aman,
    required this.menipis,
    required this.kadaluarsa,
  });

  final int aman;
  final int menipis;
  final int kadaluarsa;

  @override
  Widget build(BuildContext context) {
    final total = aman + menipis + kadaluarsa;

    final parts = <_Part>[
      _Part('Aman', aman, MochiTheme.chartSafe),
      _Part('Menipis', menipis, MochiTheme.chartLow),
      _Part('Kadaluarsa', kadaluarsa, MochiTheme.chartExpired),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: MochiTheme.outline),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A26332F),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: total == 0 ? 0 : 3,
                    centerSpaceRadius: 40,
                    startDegreeOffset: -90,
                    sections: total == 0
                        // Belum ada bahan: tampilkan cincin abu-abu.
                        ? [
                            PieChartSectionData(
                              value: 1,
                              color: MochiTheme.border,
                              radius: 16,
                              showTitle: false,
                            ),
                          ]
                        : [
                            for (final p in parts)
                              if (p.value > 0)
                                PieChartSectionData(
                                  value: p.value.toDouble(),
                                  color: p.color,
                                  radius: 16,
                                  showTitle: false,
                                ),
                          ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$total',
                      style: const TextStyle(
                        color: MochiTheme.ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'bahan',
                      style: TextStyle(color: MochiTheme.muted, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kondisi stok',
                  style: TextStyle(
                    color: MochiTheme.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                for (final p in parts) _LegendRow(part: p),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Part {
  const _Part(this.label, this.value, this.color);

  final String label;
  final int value;
  final Color color;
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.part});

  final _Part part;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: part.color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              part.label,
              style: const TextStyle(color: MochiTheme.muted, fontSize: 12),
            ),
          ),
          Text(
            '${part.value}',
            style: const TextStyle(
              color: MochiTheme.ink,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
