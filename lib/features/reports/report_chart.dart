import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:mochi_stok/core/theme.dart';
import 'package:mochi_stok/models/stock_record.dart';
import 'package:mochi_stok/widgets/mochi_card.dart';

// Rentang tanggal yang ditampilkan di grafik.
enum ReportChartRange { week, twoWeeks, month }

// Grafik batang: jumlah transaksi masuk (hijau) dan keluar (pink) per hari.
class ReportChart extends StatelessWidget {
  const ReportChart({super.key, required this.records, required this.range});

  final List<StockRecord> records;
  final ReportChartRange range;

  static const _weekday = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  static const _short = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String _fmt(DateTime d) => '${d.day} ${_short[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final (start, days) = switch (range) {
      ReportChartRange.week => (today.subtract(const Duration(days: 6)), 7),
      ReportChartRange.twoWeeks => (
        today.subtract(const Duration(days: 13)),
        14,
      ),
      ReportChartRange.month => (DateTime(now.year, now.month, 1), now.day),
    };

    final subtitle = range == ReportChartRange.month
        ? '${_months[now.month - 1]} ${now.year}'
        : '${_fmt(start)} – ${_fmt(today)}';

    // Hitung transaksi per hari.
    final masuk = List<int>.filled(days, 0);
    final keluar = List<int>.filled(days, 0);
    final startUtc = DateTime.utc(start.year, start.month, start.day);
    for (final r in records) {
      final d = DateTime.utc(r.time.year, r.time.month, r.time.day);
      final i = d.difference(startUtc).inDays;
      if (i < 0 || i >= days) continue;
      if (r.direction == StockDirection.masuk) {
        masuk[i]++;
      } else {
        keluar[i]++;
      }
    }

    var maxCount = 0;
    for (var i = 0; i < days; i++) {
      if (masuk[i] > maxCount) maxCount = masuk[i];
      if (keluar[i] > maxCount) maxCount = keluar[i];
    }
    final interval = (((maxCount < 3 ? 3 : maxCount) + 1) / 4).ceilToDouble();
    final maxY = interval * 4;

    final isWeek = days <= 7;
    final rodWidth = isWeek ? 16.0 : 9.0;
    const slot = 28.0; // lebar per hari untuk rentang panjang

    const labelStyle = TextStyle(color: MochiTheme.muted, fontSize: 10);

    return MochiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Stok masuk & keluar',
            style: TextStyle(
              color: MochiTheme.ink,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              color: MochiTheme.expiry,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, c) {
              final width = isWeek
                  ? c.maxWidth
                  : math.max(c.maxWidth, days * slot);
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true, // mulai dari hari terbaru
                child: SizedBox(
                  width: width,
                  height: 190,
                  child: BarChart(
                    BarChartData(
                      maxY: maxY,
                      alignment: BarChartAlignment.spaceAround,
                      borderData: FlBorderData(show: false),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: interval,
                        getDrawingHorizontalLine: (_) => FlLine(
                          color: MochiTheme.border.withValues(alpha: 0.5),
                          strokeWidth: 1,
                        ),
                      ),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (_) => MochiTheme.ink,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final d = start.add(Duration(days: group.x));
                            final nama = rodIndex == 0 ? 'Masuk' : 'Keluar';
                            return BarTooltipItem(
                              '${_fmt(d)}\n$nama: ${rod.toY.toInt()}',
                              const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 24,
                            interval: interval,
                            getTitlesWidget: (value, meta) => Text(
                              '${value.toInt()}',
                              style: labelStyle,
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: isWeek ? 34 : 22,
                            getTitlesWidget: (value, meta) {
                              final i = value.toInt();
                              if (i < 0 || i >= days) {
                                return const SizedBox.shrink();
                              }
                              final d = start.add(Duration(days: i));
                              final text = isWeek
                                  ? '${_weekday[d.weekday - 1]}\n${d.day}'
                                  : '${d.day}';
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  text,
                                  style: labelStyle,
                                  textAlign: TextAlign.center,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < days; i++)
                          BarChartGroupData(
                            x: i,
                            barsSpace: 2,
                            barRods: [
                              BarChartRodData(
                                toY: masuk[i].toDouble(),
                                color: MochiTheme.success,
                                width: rodWidth,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                              BarChartRodData(
                                toY: keluar[i].toDouble(),
                                color: MochiTheme.primary,
                                width: rodWidth,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              _LegendDot(color: MochiTheme.success, label: 'Masuk'),
              SizedBox(width: 14),
              _LegendDot(color: MochiTheme.primary, label: 'Keluar'),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: MochiTheme.muted, fontSize: 11),
        ),
      ],
    );
  }
}
